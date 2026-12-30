<template>
  <BootcampShell :loading="loading" :error="error" @retry="load()">
    <div v-if="card" class="reader-page" :class="{ 'left-collapsed': !sideOpen, 'right-collapsed': !tocOpen }">
      <aside v-show="sideOpen" class="reader-side" data-test="knowledge-side">
        <div class="side-head">
          <div class="reader-cover"/>
          <div>
            <h2>{{ card.title }}</h2>
            <p class="camp"><span class="cate">{{ card.category || '未归类' }}</span></p>
            <p class="camp">
              <span v-if="card.planDate">发布于 {{ card.planDate }}</span>
              <ReaderFav :fav="fav" @toggle="toggleFav"/>
            </p>
          </div>
        </div>
        <button type="button" class="fold" data-test="collapse-side" @click="sideOpen = false">收起知识详情</button>
        <div class="progress-line">
          <span>知识详解</span>
          <b>已读 {{ card.readPercent }}%</b>
        </div>
        <div class="bar"><i :style="{width: card.readPercent + '%'}"/></div>
        <router-link v-for="(a, i) in detailList" :key="a.id" :to="`/bootcamp/${card.bootcampId}/tutorial/${a.id}`"
                     class="catalog-item" :class="{active: i === 0}">
          <span>{{ i + 1 }} {{ a.title }}</span>
          <small>{{ card.readPercent }}%</small>
          <i v-if="a.limitType === 2" class="vip-chip">VIP</i>
          <i v-else-if="a.limitType === 1" class="vip-chip">限免</i>
        </router-link>
        <p v-if="!detailList.length" class="side-empty">本卡片暂无下属文章，可直接阅读正文</p>
        <el-button class="full done-btn" data-test="mark-learned" :loading="saving" @click="mark(!card.learned)">
          {{ card.learned ? '已学完' : '我已学完' }}
        </el-button>
        <p class="side-note">{{ unreadNote }}</p>
        <div class="pair-actions">
          <el-button data-test="start-quiz" :disabled="!card.paperId" @click="startQuiz">{{ card.paperId ? '开始做题' : '暂无题目' }}</el-button>
          <el-button data-test="anki-btn" @click="openAnki">{{ ankiLabel }}</el-button>
        </div>
        <el-button class="full" text data-test="back-camp" @click="$router.push(`/bootcamp/${card.bootcampId}`)">返回训练营</el-button>
      </aside>
      <article id="learn-card-main" class="reader-main" :class="themeClass">
        <h1>{{ card.title }}</h1>
        <div class="reader-meta">
          <span v-if="card.planDate">发布于 {{ card.planDate }}</span>
          <span>阅读：{{ card.articleReadCt ?? '—' }}</span>
          <span v-if="card.estMinutes">预计：{{ card.estMinutes }} 分钟</span>
          <ReaderTheme/>
          <span>提问：{{ askCount }}</span>
          <ReaderFav :fav="fav" @toggle="toggleFav"/>
        </div>
        <AudioBar :src="card.audioUrl" :title="card.title"/>
        <p v-if="card.summary" class="summary">{{ card.summary }}</p>
        <MarkdownView id="learn-card-preview" :content="card.content"/>
        <nav class="reader-pager">
          <router-link v-if="card.prev" :to="`/learn-card/${card.prev.id}?campId=${card.bootcampId}`">← {{ card.prev.title }}</router-link>
          <span v-else>已是第一篇</span>
          <router-link v-if="card.next" :to="`/learn-card/${card.next.id}?campId=${card.bootcampId}`">{{ card.next.title }} →</router-link>
          <span v-else>已是最后一篇</span>
        </nav>
        <InteractionPanel :type="2" :target-id="card.id"/>
      </article>
      <ArticleToc v-show="tocOpen" root="learn-card-preview" :content="card.content"/>
      <ReaderRails anchor="#learn-card-main" :left-open="sideOpen" :right-open="tocOpen"
                   @toggle-left="sideOpen = !sideOpen" @toggle-right="tocOpen = !tocOpen"/>
      <AiFloat :prompt="`请讲解知识卡片：${card.title}`"/>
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
import AudioBar from '@/components/vue/AudioBar.vue'
import AiFloat from '@/components/vue/AiFloat.vue'
import ReaderRails from '@/components/vue/ReaderRails.vue'
import ReaderTheme from '@/components/vue/ReaderTheme.vue'
import ReaderFav from '@/components/vue/ReaderFav.vue'
import {useReaderTheme} from './useReaderTheme.js'
import {useStudyTimer} from './useStudyTimer.js'
import {isValidId, useLoader, useReload} from './useBootcamp.js'
import '@/components/css/reader.css'

const route = useRoute()
const router = useRouter()
const saving = ref(false)
const {themeClass} = useReaderTheme()
const fav = ref(false)
const askCount = ref(0)
const sideOpen = ref(typeof window === 'undefined' ? true : window.innerWidth > 1100)
const tocOpen = ref(typeof window === 'undefined' ? true : window.innerWidth > 1100)
const {data: card, loading, error, load} = useLoader(async () => {
  if (!isValidId(route.params.id)) throw new Error('知识卡片不存在或未发布')
  const detail = await bootcampApi.cardDetail(route.params.id)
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

const detailList = computed(() => card.value?.articles || [])
const unreadNote = computed(() => {
  const left = (card.value?.siblings || []).filter(c => !c.learned).length
  return left ? `还有 ${left} 张卡片未学完` : '本训练营卡片都已学完'
})
const ankiLabel = computed(() => card.value?.ankiCardId ? (card.value.ankiStatus || '开始复习') : '暂无 Anki')
const mark = async (learned) => {
  if (!userStore.isLogin()) return userStore.openLoginDialog()
  saving.value = true
  try {
    await bootcampApi.markLearned(card.value.id, learned)
    ElMessage.success(learned ? '已标记学完' : '已取消学完标记')
    await load({keep: true})
  } finally {
    saving.value = false
  }
}
const startQuiz = () => {
  if (!card.value.paperId) return ElMessage.info('这张卡片暂无配套题目')
  router.push(`/paperDetail/${card.value.paperId}`)
}
const toggleFav = async () => {
  if (!userStore.isLogin()) return userStore.openLoginDialog()
  const next = !fav.value
  fav.value = next
  try {
    await communityApi.favorite(2, card.value.id, next)
    ElMessage.success(next ? '已收藏' : '已取消收藏')
  } catch (e) {
    fav.value = !next
  }
}
const openAnki = async () => {
  if (!card.value.ankiCardId) return ElMessage.info('这张卡片暂无 Anki')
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
.fold { margin: 0 0 10px; border: 0; background: none; color: #409eff; cursor: pointer; padding: 0; }
.progress-line { display: flex; justify-content: space-between; font-size: 13px; }
.bar { height: 6px; margin: 6px 0 10px; border-radius: 99px; background: #ebeef5; }
.bar i { display: block; height: 100%; border-radius: 99px; background: #409eff; }
.side-empty, .side-note { margin: 8px 0; color: #909399; font-size: 12px; }
.full { width: 100%; margin: 6px 0 0; }
.done-btn { --el-button-bg-color: #f07c16; --el-button-border-color: #f07c16; --el-button-text-color: #fff; --el-button-hover-bg-color: #f39a4a; --el-button-hover-border-color: #f39a4a; --el-button-hover-text-color: #fff; }
.pair-actions { display: flex; gap: 8px; margin-top: 8px; }
.pair-actions .el-button { flex: 1; margin: 0; }
.summary { margin: 0 0 16px; padding: 12px 16px; background: #fff5ec; border-radius: 8px; color: #606266; }
.theme { border: 0; background: none; color: #409eff; cursor: pointer; }
</style>
