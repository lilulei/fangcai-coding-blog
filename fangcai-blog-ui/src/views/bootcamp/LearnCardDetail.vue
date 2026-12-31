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
        <div v-for="(a, i) in detailList" :key="a.id" class="catalog-item"
             :class="{active: a.id === selectedId}">
          <button type="button" class="catalog-open" data-test="card-article" @click="openArticle(a.id)">
            <span>{{ i + 1 }} {{ a.title }}</span>
            <small data-test="article-progress">{{ a.readPercent ?? 0 }}%</small>
            <i v-if="a.limitType === 2" class="vip-chip">VIP</i>
            <i v-else-if="a.limitType === 1" class="vip-chip">限免</i>
          </button>
          <button type="button" class="mark-article" data-test="mark-article"
                  :disabled="saving" @click="markArticle(a)">
            {{ a.learned ? '已学完' : '标为已学完' }}
          </button>
        </div>
        <p v-if="!detailList.length" class="side-empty">本卡片暂无关联文章</p>
        <el-button class="full done-btn" data-test="mark-learned" :loading="saving" @click="mark(!card.learned)">
          {{ card.learned ? '已学完' : '我已学完' }}
        </el-button>
        <p class="side-note" data-test="card-progress">卡片进度 {{ card.readPercent }}%</p>
        <p class="side-note">{{ unreadNote }}</p>
        <el-button class="full" data-test="start-quiz" :disabled="!card.paperId" @click="startQuiz">{{ card.paperId ? '开始做题' : '暂无题目' }}</el-button>
        <section class="anki-box" data-test="anki-box">
          <div class="anki-head">
            <span>Anki</span>
            <button v-if="card.ankiCardId" type="button" data-test="anki-btn" @click="openAnki">{{ card.ankiStatus || '开始复习' }}</button>
          </div>
          <p v-if="card.ankiCardId" class="anki-front" data-test="anki-front">{{ card.ankiFront }}</p>
          <p v-else class="anki-empty" data-test="anki-empty">暂无</p>
        </section>
        <el-button class="full" text data-test="back-camp" @click="$router.push(`/bootcamp/${card.bootcampId}`)">返回训练营</el-button>
      </aside>
      <article id="learn-card-main" class="reader-main" :class="themeClass">
        <h1>{{ readingTitle }}</h1>
        <div class="reader-meta">
          <span v-if="card.planDate">发布于 {{ card.planDate }}</span>
          <span>阅读：{{ readingReadCt }}</span>
          <span v-if="card.estMinutes">预计：{{ card.estMinutes }} 分钟</span>
          <ReaderTheme/>
          <span>提问：{{ askCount }}</span>
          <ReaderFav :fav="fav" @toggle="toggleFav"/>
        </div>
        <AudioBar :src="card.audioUrl" :title="readingTitle"/>
        <p v-if="readingSummary" class="summary">{{ readingSummary }}</p>
        <MarkdownView id="learn-card-preview" :content="readingContent"/>
        <el-alert v-if="article && article.contendIsEnd === false" type="warning" :closable="false" class="limit">
          <template #title>
            <template v-if="!userStore.isLogin()">
              登录后可继续阅读 <el-button link type="primary" @click="userStore.openLoginDialog()">去登录</el-button>
            </template>
            <template v-else>开通 VIP 后可阅读全文</template>
          </template>
        </el-alert>
        <nav class="reader-pager">
          <router-link v-if="card.prev" :to="`/learn-card/${card.prev.id}?campId=${card.bootcampId}`">← {{ card.prev.title }}</router-link>
          <span v-else>已是第一篇</span>
          <router-link v-if="card.next" :to="`/learn-card/${card.next.id}?campId=${card.bootcampId}`">{{ card.next.title }} →</router-link>
          <span v-else>已是最后一篇</span>
        </nav>
        <InteractionPanel :type="2" :target-id="card.id"/>
      </article>
      <ArticleToc v-show="tocOpen" root="learn-card-preview" :content="readingMarkdown(readingContent)"/>
      <ReaderRails anchor="#learn-card-main" :left-open="sideOpen" :right-open="tocOpen"
                   @toggle-left="sideOpen = !sideOpen" @toggle-right="tocOpen = !tocOpen"/>
      <AiFloat :learn-card-id="card.id" :article-id="selectedId" :prompt="`请讲解知识卡片：${card.title}`"/>
    </div>
  </BootcampShell>
</template>

<script setup>
import {computed, ref, watch} from 'vue'
import {useRoute, useRouter} from 'vue-router'
import {ElMessage} from 'element-plus'
import bootcampApi from '@/api/bootcampApi.js'
import communityApi from '@/api/communityApi.js'
import BootcampShell from './BootcampShell.vue'
import MarkdownView from './MarkdownView.vue'
import InteractionPanel from '@/views/community/InteractionPanel.vue'
import ArticleToc from '@/components/vue/ArticleToc.vue'
import {readingMarkdown} from '@/components/js/readingMarkdown.js'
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
const selectedId = computed(() => {
  const want = Number(route.params.articleId)
  if (detailList.value.some(a => a.id === want)) return want
  return detailList.value[0]?.id || null
})
const article = ref(null)
const readingTitle = computed(() => article.value?.title || card.value?.title || '')
const readingSummary = computed(() => article.value?.summary || card.value?.summary || '')
const readingContent = computed(() => {
  if (article.value) return article.value.contentMd || ''
  if (!detailList.value.length) return '这张卡片还没有关联文章。请在后台关联文章后再阅读。'
  return ''
})
const readingReadCt = computed(() => article.value?.readCt ?? card.value?.articleReadCt ?? '—')
const openArticle = (articleId) => {
  router.replace({path: `/learn-card/${card.value.id}/${articleId}`, query: route.query})
}
watch([() => card.value?.id, selectedId], async () => {
  article.value = null
  if (!selectedId.value) return
  article.value = await bootcampApi.article(selectedId.value).catch(() => null)
  if (card.value && !route.params.articleId) {
    router.replace({path: `/learn-card/${card.value.id}/${selectedId.value}`, query: route.query})
  }
})
const unreadNote = computed(() => {
  const left = (card.value?.siblings || []).filter(c => !c.learned).length
  return left ? `还有 ${left} 张卡片未学完` : '本训练营卡片都已学完'
})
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
const markArticle = async (articleItem) => {
  if (!userStore.isLogin()) return userStore.openLoginDialog()
  saving.value = true
  try {
    const learned = !articleItem.learned
    await bootcampApi.markArticleLearned(card.value.id, articleItem.id, learned)
    ElMessage.success(learned ? '这一篇已标记学完' : '已取消这一篇的学完标记')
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
.anki-box { margin-top: 10px; padding: 10px; border: 1px solid #ebeef5; border-radius: 8px; background: #fafafa; }
.anki-head { display: flex; justify-content: space-between; align-items: center; gap: 8px; font-size: 13px; color: #606266; }
.anki-head button { border: 0; background: none; color: #409eff; cursor: pointer; padding: 0; }
.anki-front { margin: 8px 0 0; color: #303133; font-size: 13px; line-height: 1.5; }
.anki-empty { margin: 8px 0 0; color: #909399; font-size: 13px; }
.summary { margin: 0 0 16px; padding: 12px 16px; background: #fff5ec; border-radius: 8px; color: #606266; }
.theme { border: 0; background: none; color: #409eff; cursor: pointer; }
.catalog-item { display: grid; grid-template-columns: 1fr auto; gap: 6px; align-items: center; width: 100%; padding: 4px 0; }
.catalog-item.active { background: #f5f7fa; }
.catalog-open { width: 100%; border: 0; background: none; text-align: left; cursor: pointer; padding: 0; }
.mark-article { border: 0; background: none; color: #f07c16; cursor: pointer; font-size: 12px; padding: 0; white-space: nowrap; }
.mark-article:disabled { color: #c0c4cc; cursor: default; }
.limit { margin: 12px 0; }
</style>
