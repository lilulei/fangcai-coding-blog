<template>
  <BootcampShell :loading="loading" :error="error" @retry="load()">
    <div v-if="card" class="reader-page">
      <aside class="reader-side">
        <div class="side-head">
          <div class="reader-cover"/>
          <div>
            <h2>{{ card.title }}</h2>
            <p class="camp"><span class="cate">{{ card.category || '未归类' }}</span></p>
            <p class="camp">
              <span v-if="card.planDate">发布于 {{ card.planDate }}</span>
              <span>阅读：{{ card.articleReadCt ?? 0 }}</span>
              <span v-if="card.estMinutes">预计：{{ card.estMinutes }} 分钟</span>
            </p>
            <p class="camp">{{ card.bootcampTitle }}</p>
            <div class="switch">
              <el-button size="small" type="primary">卡片视图</el-button>
              <el-button size="small" @click="$router.push(tutorialLink)">教程视图</el-button>
            </div>
          </div>
        </div>
        <div class="catalog-tools">
          <span>教程目录</span>
        </div>
        <div class="catalog-scroll">
          <router-link v-for="a in catalog" :key="'c'+a.id" :to="`/bootcamp/${card.bootcampId}/tutorial/${a.id}`"
                       class="catalog-item">
            <span>{{ a.title }}</span>
            <i v-if="a.limitType === 2" class="vip-chip">VIP</i>
            <i v-else-if="a.limitType === 1" class="vip-chip">限免</i>
          </router-link>
        </div>
        <button type="button" class="explain" @click="scrollMain">知识详解</button>
        <div class="progress">
          <div class="bar"><i :style="{width: card.readPercent + '%'}"/></div>
          <span>已读 {{ card.readPercent }}%</span>
        </div>
        <p class="side-label">文章列表</p>
        <router-link v-for="a in card.articles || []" :key="a.id"
                     :to="`/bootcamp/${card.bootcampId}/tutorial/${a.id}`"
                     class="catalog-item">
          <span>{{ a.title }}</span>
          <small>{{ card.readPercent }}%</small>
          <i v-if="a.limitType === 2" class="vip-chip">VIP</i>
          <i v-else-if="a.limitType === 1" class="vip-chip">限免</i>
        </router-link>
        <p v-if="!(card.articles || []).length" class="side-empty">暂无下属文章</p>
        <el-button class="full checkin" type="success" plain :loading="saving" @click="mark(!card.learned)">
          {{ card.learned ? '已完成学习并打卡' : '完成学习并打卡' }}
        </el-button>
        <div class="pair-actions">
          <el-button @click="redo">重做题目</el-button>
          <el-button @click="openAnki">
            {{ card.ankiStatus }}
            <span v-if="card.ankiDueCount"> · {{ card.ankiDueCount }}</span>
          </el-button>
        </div>
        <el-button class="full" text @click="$router.push(`/bootcamp/${card.bootcampId}`)">返回训练营</el-button>
        <p class="side-label">学习统计</p>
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
          <span>阅读：{{ card.articleReadCt ?? '—' }}</span>
          <span v-if="card.estMinutes">预计：{{ card.estMinutes }} 分钟</span>
          <button type="button" class="theme" @click="dark = !dark">主题</button>
          <span>提问：{{ askCount }}</span>
          <button type="button" class="theme" @click="toggleFav">{{ fav ? '已收藏' : '收藏' }}</button>
        </div>
        <p v-if="card.summary" class="summary">{{ card.summary }}</p>
        <div :class="{dark}">
          <MarkdownView id="learn-card-preview" :content="card.content"/>
        </div>
        <nav class="reader-pager">
          <router-link v-if="card.prev" :to="`/learn-card/${card.prev.id}?campId=${card.bootcampId}`">← {{ card.prev.title }}</router-link>
          <span v-else>已是第一篇</span>
          <router-link v-if="card.next" :to="`/learn-card/${card.next.id}?campId=${card.bootcampId}`">{{ card.next.title }} →</router-link>
          <span v-else>已是最后一篇</span>
        </nav>
        <InteractionPanel :type="2" :target-id="card.id"/>
      </article>
      <ArticleToc root="learn-card-preview" :content="card.content"/>
      <AiFloat/>
    </div>
  </BootcampShell>
</template>

<script setup>
import {computed, ref} from 'vue'
import {useRoute, useRouter} from 'vue-router'
import {ElMessage} from 'element-plus'
import bootcampApi from '@/api/bootcampApi.js'
import communityApi from '@/api/communityApi.js'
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
const dark = ref(false)
const fav = ref(false)
const askCount = ref(0)
const {data: card, loading, error, load} = useLoader(async () => {
  if (!isValidId(route.params.id)) throw new Error('知识卡片不存在或未发布')
  const detail = await bootcampApi.cardDetail(route.params.id)
  const tutorial = await bootcampApi.tutorial(detail.bootcampId).catch(() => ({articles: []}))
  detail.catalog = tutorial.articles || []
  if (userStore.isLogin()) bootcampApi.startCard(detail.id).catch(() => {})
  fav.value = false
  askCount.value = 0
  const info = await communityApi.interaction(2, detail.id).catch(() => null)
  fav.value = !!info?.favorited
  askCount.value = info?.total || 0
  return detail
})
const userStore = useReload(() => {
  window.scrollTo(0, 0)
  load()
}, () => [route.params.id])
useStudyTimer(() => userStore.isLogin() ? card.value?.bootcampId : null)

const minutes = computed(() => card.value?.studySeconds ? `${Math.round(card.value.studySeconds / 60)}分钟` : '0分钟')
const catalog = computed(() => card.value?.catalog || [])
const tutorialLink = computed(() => {
  const first = catalog.value[0]?.id || card.value?.articles?.[0]?.id
  return first ? `/bootcamp/${card.value.bootcampId}/tutorial/${first}` : `/bootcamp/${card.value.bootcampId}/tutorial`
})
const scrollMain = () => document.getElementById('learn-card-main')?.scrollIntoView({behavior: 'smooth'})
const mark = async (learned) => {
  if (!userStore.isLogin()) return userStore.openLoginDialog()
  saving.value = true
  try {
    await bootcampApi.markLearned(card.value.id, learned)
    ElMessage.success(learned ? '已完成学习并打卡' : '已取消学完标记')
    if (learned) router.push({path: '/learn-community', query: {campId: card.value.bootcampId}})
    else await load({keep: true})
  } catch (e) {
    // 拦截器已提示
  } finally {
    saving.value = false
  }
}
const redo = () => ElMessage.info('本卡片暂无配套题目，可继续阅读知识详解')
const toggleFav = async () => {
  if (!userStore.isLogin()) return userStore.openLoginDialog()
  const next = !fav.value
  await communityApi.favorite(2, card.value.id, next)
  fav.value = next
  ElMessage.success(next ? '已收藏' : '已取消收藏')
}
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
.camp { display: flex; flex-wrap: wrap; gap: 6px; margin: 0 0 6px; color: #909399; font-size: 12px; }
.cate { padding: 0 6px; border-radius: 4px; background: #f4f4f5; color: #606266; }
.switch { display: flex; gap: 8px; }
.catalog-scroll { margin-bottom: 8px; }
.explain { width: 100%; margin-bottom: 6px; padding: 6px; border: 0; border-radius: 6px; background: #fff1e3; color: #d9650b; cursor: pointer; }
.progress { margin-bottom: 6px; font-size: 12px; color: #909399; }
.bar { height: 6px; margin-bottom: 4px; border-radius: 99px; background: #ebeef5; }
.bar i { display: block; height: 100%; border-radius: 99px; background: #409eff; }
.side-label { margin: 4px 0 2px; color: #909399; font-size: 12px; }
.side-empty { margin: 0 0 8px; color: #c0c4cc; font-size: 12px; }
.full { width: 100%; margin: 6px 0 0; }
.pair-actions { display: flex; gap: 8px; margin-top: 6px; }
.pair-actions .el-button { flex: 1; margin: 0; }
.stats { display: grid; grid-template-columns: 1fr 1fr; gap: 6px; margin-top: 8px; }
.stats div { padding: 6px; border-radius: 8px; background: #f5f7fa; text-align: center; }
.stats span { display: block; color: #909399; font-size: 12px; }
.summary { margin: 0 0 16px; padding: 12px 16px; background: #fff5ec; border-radius: 8px; color: #606266; }
.theme { border: 0; background: none; color: #409eff; cursor: pointer; }
.dark { filter: invert(.92) hue-rotate(180deg); }
</style>
