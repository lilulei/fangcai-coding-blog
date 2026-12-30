<template>
  <BootcampShell :loading="loading" :error="error" @retry="load()">
    <div v-if="card" class="reader-page">
      <aside class="reader-side">
        <h2>{{ card.title }}</h2>
        <div class="tags">
          <span>{{ card.category || '未归类' }}</span>
          <span v-if="card.planDate">{{ card.planDate }}</span>
        </div>
        <button type="button" class="explain" @click="scrollMain">知识详解</button>
        <div class="progress">
          <div class="bar"><i :style="{width: card.readPercent + '%'}"/></div>
          <span>已读 {{ card.readPercent }}%</span>
        </div>
        <router-link v-for="c in card.siblings" :key="c.id" :to="`/learn-card/${c.id}?campId=${card.bootcampId}`"
                     :class="['catalog-item', {active: c.id === card.id}]">
          <span>{{ c.title }}</span>
          <small>{{ c.learned ? '100%' : c.started ? '进行中' : '0%' }}</small>
        </router-link>
        <el-button class="full" :type="card.learned ? 'success' : 'warning'" :loading="saving"
                   @click="mark(!card.learned)">
          {{ card.learned ? '已完成学习并打卡' : '标记为已学完' }}
        </el-button>
        <el-button class="full" @click="redo">重做题目</el-button>
        <el-button class="full" @click="openAnki">
          {{ card.ankiStatus }}
          <span v-if="card.ankiDueCount"> · 待复习 {{ card.ankiDueCount }}</span>
        </el-button>
        <el-button class="full" text @click="$router.push(`/bootcamp/${card.bootcampId}`)">返回训练营</el-button>
        <div class="stats">
          <div><strong>{{ card.firstAccuracy == null ? '—' : card.firstAccuracy + '%' }}</strong><span>首次正确率</span></div>
          <div><strong>{{ card.firstScore || '—' }}</strong><span>首次得分</span></div>
          <div><strong>{{ minutes }}</strong><span>学习时长</span></div>
          <div><strong>{{ card.practiceCount }}</strong><span>练习次数</span></div>
        </div>
      </aside>
      <article id="learn-card-main" class="reader-main">
        <h1>{{ card.title }}</h1>
        <div class="reader-meta">
          <span v-if="card.planDate">发布于 {{ card.planDate }}</span>
          <span v-if="card.estMinutes">预计：{{ card.estMinutes }} 分钟</span>
          <span>{{ card.bootcampTitle }}</span>
        </div>
        <p v-if="card.summary" class="summary">{{ card.summary }}</p>
        <MarkdownView id="learn-card-preview" :content="card.content"/>
        <p v-if="card.articleId">
          <router-link :to="`/bootcamp/${card.bootcampId}/tutorial/${card.articleId}`">相关教程：{{ card.articleTitle }} →</router-link>
        </p>
        <nav class="pager">
          <router-link v-if="card.prev" :to="`/learn-card/${card.prev.id}?campId=${card.bootcampId}`">← {{ card.prev.title }}</router-link>
          <span v-else class="bc-muted">已是第一张</span>
          <router-link v-if="card.next" :to="`/learn-card/${card.next.id}?campId=${card.bootcampId}`">{{ card.next.title }} →</router-link>
          <span v-else class="bc-muted">已是最后一张</span>
        </nav>
        <InteractionPanel :type="2" :target-id="card.id"/>
      </article>
      <ArticleToc root="learn-card-main" :content="card.content"/>
      <AiFloat/>
    </div>
  </BootcampShell>
</template>

<script setup>
import {computed, ref} from 'vue'
import {useRoute, useRouter} from 'vue-router'
import {ElMessage} from 'element-plus'
import bootcampApi from '@/api/bootcampApi.js'
import BootcampShell from './BootcampShell.vue'
import MarkdownView from './MarkdownView.vue'
import InteractionPanel from '@/views/community/InteractionPanel.vue'
import ArticleToc from '@/components/vue/ArticleToc.vue'
import AiFloat from '@/components/vue/AiFloat.vue'
import {useStudyTimer} from './useStudyTimer.js'
import {isValidId, useLoader, useReload} from './useBootcamp.js'
import '@/components/css/reader.css'

const route = useRoute()
const router = useRouter()
const saving = ref(false)
const {data: card, loading, error, load} = useLoader(async () => {
  if (!isValidId(route.params.id)) throw new Error('知识卡片不存在或未发布')
  const detail = await bootcampApi.cardDetail(route.params.id)
  if (userStore.isLogin()) bootcampApi.startCard(detail.id).catch(() => {})
  return detail
})
const userStore = useReload(() => {
  window.scrollTo(0, 0)
  load()
}, () => [route.params.id])
useStudyTimer(() => userStore.isLogin() ? card.value?.bootcampId : null)

const minutes = computed(() => card.value?.studySeconds ? `${(card.value.studySeconds / 60).toFixed(1)}分钟` : '0分钟')
const scrollMain = () => document.getElementById('learn-card-main')?.scrollIntoView({behavior: 'smooth'})
const mark = async (learned) => {
  if (!userStore.isLogin()) return userStore.openLoginDialog()
  saving.value = true
  try {
    await bootcampApi.markLearned(card.value.id, learned)
    ElMessage.success(learned ? '已标记为学完' : '已标记为未学完')
    if (learned) router.push({path: '/learn-community', query: {campId: card.value.bootcampId}})
    else await load({keep: true})
  } catch (e) {
    // 拦截器已提示
  } finally {
    saving.value = false
  }
}
const redo = () => ElMessage.info('本卡片暂无配套题目，可继续阅读知识详解')
const openAnki = async () => {
  if (!userStore.isLogin()) return userStore.openLoginDialog()
  try {
    const camp = await bootcampApi.detail(card.value.bootcampId)
    if (camp.ankiAllowed === false) {
      ElMessage.warning('Anki卡片需通过指定渠道开通，若有需要可联系站点管理员')
      return
    }
    router.push({path: '/anki-review', query: {bootcampId: card.value.bootcampId, learnCardId: card.value.id}})
  } catch (e) {
    // 拦截器已提示
  }
}
</script>

<style scoped>
h2 { margin: 0 0 8px; font-size: 16px; }
.tags { display: flex; gap: 6px; margin-bottom: 10px; }
.tags span { padding: 2px 6px; border-radius: 4px; background: #ecf5ff; color: #409eff; font-size: 12px; }
.explain { width: 100%; margin-bottom: 10px; padding: 8px; border: 0; border-radius: 6px; background: #fff1e3; color: #d9650b; cursor: pointer; }
.progress { margin-bottom: 10px; font-size: 12px; color: #909399; }
.bar { height: 6px; margin-bottom: 4px; border-radius: 99px; background: #ebeef5; }
.bar i { display: block; height: 100%; border-radius: 99px; background: #409eff; }
.full { width: 100%; margin: 8px 0 0; }
.stats { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; margin-top: 14px; }
.stats div { padding: 8px; border-radius: 8px; background: #f5f7fa; text-align: center; }
.stats span { display: block; color: #909399; font-size: 12px; }
.summary { margin: 0 0 16px; padding: 12px 16px; background: #fff5ec; border-radius: 8px; color: #606266; }
.pager { display: flex; justify-content: space-between; gap: 16px; margin: 20px 0; font-size: 14px; }
</style>
