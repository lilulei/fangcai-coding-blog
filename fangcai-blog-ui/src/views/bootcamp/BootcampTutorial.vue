<template>
  <BootcampShell :loading="loading" :error="error" @retry="load()">
    <template v-if="data">
      <div v-if="!articles.length" class="bc-panel">
        <el-empty description="该训练营暂无教程内容"/>
      </div>
      <div v-else class="reader-page" :class="{ 'left-collapsed': !sideOpen, 'right-collapsed': !tocOpen }">
        <aside v-show="sideOpen" class="reader-side" data-test="tutorial-side">
          <div class="side-head">
            <div class="reader-cover"/>
            <div>
              <h3>{{ data.tutorial.bootcampTitle }}</h3>
              <div class="switch">
                <el-button size="small" @click="$router.push(`/bootcamp/${route.params.id}`)">卡片视图</el-button>
                <el-button size="small" type="primary">教程视图</el-button>
              </div>
            </div>
          </div>
          <button type="button" class="fold" data-test="collapse-catalog" @click="sideOpen = false">收起目录</button>
          <div class="course-progress">
            <span>教程进度</span>
            <b>{{ Math.max(index, 0) + 1 }}/{{ articles.length }}</b>
            <div class="bar"><i :style="{width: progressWidth}"/></div>
          </div>
          <div class="catalog-tools">
            <span>教程目录</span>
            <button type="button" data-test="catalog-fold" @click="openAll = !openAll">{{ openAll ? '收起全部' : '展开全部' }}</button>
            <button type="button" :class="{on: picked}" @click="picked = true">精选</button>
            <button type="button" :class="{on: !picked}" @click="picked = false">全部</button>
          </div>
          <div v-for="(group, gi) in groups" :key="group.name" class="group">
            <button type="button" class="group-title" @click="toggleGroup(group.name)">{{ group.open ? '▾' : '▸' }} {{ gi + 1 }}. {{ group.name }}</button>
            <template v-if="group.open">
              <div v-for="a in group.items" :key="a.id" class="lecture">
                <router-link :to="link(a.id)" :class="['catalog-item', {active: a.id === current?.id}]">
                  <span>{{ a.title }}</span>
                  <i v-if="a.limitType === 2" class="vip-chip">VIP</i>
                  <i v-else-if="a.limitType === 1" class="vip-chip">限免</i>
                </router-link>
                <router-link v-for="c in cardsOf(a.id)" :key="c.id" :to="`/learn-card/${c.id}?campId=${route.params.id}`"
                             class="catalog-item child">
                  <span>{{ c.title }}</span>
                </router-link>
              </div>
            </template>
          </div>
        </aside>
        <article id="bootcamp-tutorial-main" class="reader-main" :class="themeClass" v-loading="articleLoading">
          <el-result v-if="!current" icon="warning" sub-title="这篇文章不在当前训练营的教程中">
            <template #extra>
              <el-button type="primary" @click="router.replace(link(articles[0].id))">查看第一篇</el-button>
            </template>
          </el-result>
          <el-result v-else-if="articleError" icon="warning" :sub-title="articleError">
            <template #extra><el-button @click="loadArticle()">重试</el-button></template>
          </el-result>
          <template v-else-if="article">
            <h1>{{ current.title }}</h1>
            <div class="reader-meta">
              <span>发布于 {{ (article.createTime || '').slice(0, 10) }}</span>
              <span>阅读：{{ article.readCt || 0 }}</span>
              <span>预计：{{ readMinutes }} 分钟</span>
              <ReaderTheme/>
              <span>提问：{{ askCount }}</span>
              <ReaderFav :fav="fav" @toggle="toggleFav"/>
            </div>
            <AudioBar :src="audioUrl" :title="current.title" kind="音频" always/>
            <div v-if="article.summary" class="study-note" data-test="study-note">
              <b>学习说明：</b>
              <p>{{ article.summary }}</p>
            </div>
            <div id="bootcamp-tutorial-preview">
              <MarkdownView id="bootcamp-tutorial-md" :content="article.contentMd"/>
            </div>
            <el-alert v-if="article.contendIsEnd === false" type="warning" :closable="false" class="limit">
              <template #title>
                <template v-if="!userStore.isLogin()">
                  登录后可继续阅读 <el-button link type="primary" @click="userStore.openLoginDialog()">去登录</el-button>
                </template>
                <template v-else>开通 VIP 后可阅读全文，可点击右上角头像兑换</template>
              </template>
            </el-alert>
            <nav class="reader-pager">
              <router-link v-if="articles[index - 1]" :to="link(articles[index - 1].id)">
                ← {{ articles[index - 1].title }}
              </router-link>
              <span v-else>已是第一篇</span>
              <router-link v-if="articles[index + 1]" :to="link(articles[index + 1].id)">
                {{ articles[index + 1].title }} →
              </router-link>
              <span v-else>已是最后一篇</span>
            </nav>
            <InteractionPanel v-if="current && article" :type="1" :target-id="current.id"/>
          </template>
        </article>
        <ArticleToc v-show="tocOpen" root="bootcamp-tutorial-preview" :content="readingMd"/>
        <ReaderRails anchor="#bootcamp-tutorial-main" :left-open="sideOpen" :right-open="tocOpen"
                     @toggle-left="sideOpen = !sideOpen" @toggle-right="tocOpen = !tocOpen"/>
      </div>
      <AiFloat :article-id="current?.id || null" :prompt="current ? `请讲解教程：${current.title}` : ''"/>
    </template>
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
import AudioBar from '@/components/vue/AudioBar.vue'
import AiFloat from '@/components/vue/AiFloat.vue'
import ReaderRails from '@/components/vue/ReaderRails.vue'
import ReaderTheme from '@/components/vue/ReaderTheme.vue'
import ReaderFav from '@/components/vue/ReaderFav.vue'
import {useReaderTheme} from './useReaderTheme.js'
import {useStudyTimer} from './useStudyTimer.js'
import {isValidId, useLoader, useReload} from './useBootcamp.js'
import {readingMarkdown} from '@/components/js/readingMarkdown.js'
import '@/components/css/reader.css'

const route = useRoute()
const router = useRouter()
const openAll = ref(true)
const picked = ref(false)
const {themeClass} = useReaderTheme()
const fav = ref(false)
const askCount = ref(0)
const sideOpen = ref(typeof window === 'undefined' ? true : window.innerWidth > 1100)
const tocOpen = ref(typeof window === 'undefined' ? true : window.innerWidth > 1100)
const cards = ref([])
const groupOpen = ref({})
const link = (articleId) => `/bootcamp/${route.params.id}/tutorial/${articleId}`

const {data, loading, error, load} = useLoader(async () => {
  const id = route.params.id
  if (!isValidId(id)) throw new Error('训练营不存在或未发布')
  const tutorial = await bootcampApi.tutorial(id)
  const page = await bootcampApi.cards(id, {page: 1, pageSize: 50}).catch(() => ({records: []}))
  cards.value = page.records || page || []
  return {tutorial}
})
const userStore = useReload(load, () => [route.params.id])
useStudyTimer(() => userStore.isLogin() ? data.value?.tutorial.bootcampId : null)

const articles = computed(() => data.value?.tutorial.articles || [])
const visible = computed(() => picked.value ? articles.value.filter(a => a.limitType !== 2) : articles.value)
const groups = computed(() => {
  const map = new Map()
  for (const a of visible.value) {
    const card = cards.value.find(c => c.articleId === a.id)
    const name = card?.category || '教程'
    if (!map.has(name)) map.set(name, {name, open: openAll.value && groupOpen.value[name] !== false, items: []})
    map.get(name).items.push(a)
  }
  return [...map.values()]
})
const toggleGroup = (name) => {
  groupOpen.value = {...groupOpen.value, [name]: groupOpen.value[name] === false}
}
const cardsOf = (articleId) => cards.value.filter(c => c.articleId === articleId)
const index = computed(() => route.params.articleId
    ? articles.value.findIndex(a => String(a.id) === route.params.articleId)
    : (articles.value.length ? 0 : -1))
const current = computed(() => articles.value[index.value])
const audioUrl = computed(() => cards.value.find(c => c.articleId === current.value?.id)?.audioUrl || '')
const readingMd = computed(() => readingMarkdown(article.value?.contentMd || ''))
const readMinutes = computed(() => Math.max(1, Math.round((article.value?.contentMd || '').length / 400)))
const progressWidth = computed(() => articles.value.length ? `${Math.round(((Math.max(index.value, 0) + 1) / articles.value.length) * 100)}%` : '0%')

const {data: article, loading: articleLoading, error: articleError, load: loadArticle} = useLoader(() =>
    current.value ? bootcampApi.article(current.value.id) : null)
watch([data, () => current.value?.id], async () => {
  window.scrollTo(0, 0)
  await loadArticle()
  fav.value = false
  askCount.value = 0
  if (current.value) {
    const info = await communityApi.interaction(1, current.value.id).catch(() => null)
    fav.value = !!info?.favorited
    askCount.value = info?.total || 0
  }
})

const toggleFav = async () => {
  if (!userStore.isLogin()) return userStore.openLoginDialog()
  const next = !fav.value
  fav.value = next
  try {
    await communityApi.favorite(1, current.value.id, next)
    ElMessage.success(next ? '已收藏' : '已取消收藏')
  } catch (e) {
    fav.value = !next
  }
}
</script>

<style scoped>
.switch { display: flex; gap: 8px; }
.fold { margin: 0 0 8px; border: 0; background: none; color: #409eff; cursor: pointer; padding: 0; }
.course-progress { display: grid; grid-template-columns: 1fr auto; gap: 6px 8px; align-items: center; margin: 8px 0 12px; font-size: 12px; color: #909399; }
.course-progress .bar { grid-column: 1 / -1; height: 6px; border-radius: 99px; background: #ebeef5; }
.course-progress .bar i { display: block; height: 100%; border-radius: 99px; background: #409eff; }
.group-title { width: 100%; margin: 6px 0; border: 0; background: none; text-align: left; color: #303133; cursor: pointer; font-weight: 600; }
.theme { border: 0; background: none; color: #409eff; cursor: pointer; }
.limit { margin-top: 16px; }
.catalog-item.child { padding-left: 18px; font-size: 12px; }
.study-note { margin: 0 0 16px; padding: 12px 16px; border-radius: 8px; background: #fff5ec; color: #606266; }
.study-note p { margin: 6px 0 0; line-height: 1.6; }
</style>
