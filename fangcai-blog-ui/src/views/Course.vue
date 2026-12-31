<template>
  <BasePage :showRightSidebar="false">
    <template #main-content>
      <div v-if="courseDetail.id" class="reader-page" :class="{ 'left-collapsed': !sideOpen, 'right-collapsed': !tocOpen }">
        <aside v-show="sideOpen" class="reader-side">
          <div class="side-head">
            <div class="reader-cover"/>
            <h3>{{ courseDetail.title }}</h3>
          </div>
          <div class="course-progress">
            <span>教程进度</span>
            <b>{{ selectedIndex + 1 }}/{{ courseDetail.details.length }}</b>
            <div class="bar"><i :style="{width: progressWidth}"/></div>
            <button type="button" class="continue" @click="continueLearn">继续学习</button>
          </div>
          <a v-if="courseDetail.videoUrl" :href="courseDetail.videoUrl" target="_blank" rel="noreferrer">配套视频</a>
          <div class="catalog-tools">
            <span>教程目录</span>
            <button type="button" @click="openAll = !openAll">{{ openAll ? '收起全部' : '展开全部' }}</button>
            <button type="button" :class="{on: picked}" @click="picked = true">精选</button>
            <button type="button" :class="{on: !picked}" @click="picked = false">全部</button>
          </div>
          <button v-for="(item, index) in shown" :key="item.id" type="button"
                  :class="['catalog-item', {active: item.articleId === selectedArticleId}]"
                  @click="getArticle(item.articleId)">
            <span>{{ index + 1 }}. {{ item.articleAlias || item.articleTitle }}</span>
            <i v-if="item.limitType === 2" class="vip-chip">VIP</i>
            <i v-else-if="item.limitType === 1" class="vip-chip">限免</i>
          </button>
        </aside>
        <article class="reader-main reader-theme-host" id="course-reader-main" :class="themeClass">
          <h1>{{ article.title }}</h1>
          <div class="reader-meta">
            <span>发布于 {{ (article.createTime || '').slice(0, 10) }}</span>
            <span>阅读：{{ article.readCt || 0 }}</span>
            <span>预计：{{ readMinutes }} 分钟</span>
            <ReaderTheme/>
            <span>提问：{{ askCount }}</span>
            <ReaderFav :fav="fav" @toggle="toggleFav"/>
          </div>
          <div id="course-preview">
            <MdPreview :editorId="mdId" :modelValue="readingMd" :codeFoldable="false"/>
          </div>
          <div v-if="article.contendIsEnd === false" class="limit">
            <p v-if="article.limitType === 2">{{ userStore.isLogin() ? '开通 VIP 后可阅读全文' : '登录后查看 VIP 权限' }}</p>
            <p v-else>登录后可继续阅读</p>
            <el-button v-if="!userStore.isLogin()" type="primary" @click="userStore.openLoginDialog()">去登录</el-button>
          </div>
          <nav class="reader-pager">
            <button v-if="courseDetail.details[selectedIndex - 1]" type="button"
                    @click="getArticle(courseDetail.details[selectedIndex - 1].articleId)">
              ← {{ courseDetail.details[selectedIndex - 1].articleAlias || courseDetail.details[selectedIndex - 1].articleTitle }}
            </button>
            <span v-else>已是第一篇</span>
            <button v-if="courseDetail.details[selectedIndex + 1]" type="button"
                    @click="getArticle(courseDetail.details[selectedIndex + 1].articleId)">
              {{ courseDetail.details[selectedIndex + 1].articleAlias || courseDetail.details[selectedIndex + 1].articleTitle }} →
            </button>
            <span v-else>已是最后一篇</span>
          </nav>
          <InteractionPanel v-if="selectedArticleId" :type="1" :target-id="selectedArticleId"/>
        </article>
        <ArticleToc v-show="tocOpen" root="course-preview" :content="readingMd"/>
        <ReaderRails anchor="#course-reader-main" :left-open="sideOpen" :right-open="tocOpen"
                     @toggle-left="sideOpen = !sideOpen" @toggle-right="tocOpen = !tocOpen"/>
        <AiFloat :article-id="selectedArticleId || null"/>
      </div>
    </template>
  </BasePage>
</template>

<script setup>
import {computed, reactive, ref, watch} from 'vue'
import {useRoute} from 'vue-router'
import {ElMessage} from 'element-plus'
import {MdPreview} from 'md-editor-v3'
import 'md-editor-v3/lib/preview.css'
import apiService from '@/api/apiService.js'
import articleApi from '@/api/articleApi.js'
import communityApi from '@/api/communityApi.js'
import router from '@/router/index.js'
import BasePage from '@/layout/BasePage.vue'
import InteractionPanel from '@/views/community/InteractionPanel.vue'
import ArticleToc from '@/components/vue/ArticleToc.vue'
import AiFloat from '@/components/vue/AiFloat.vue'
import ReaderRails from '@/components/vue/ReaderRails.vue'
import ReaderTheme from '@/components/vue/ReaderTheme.vue'
import ReaderFav from '@/components/vue/ReaderFav.vue'
import {useReaderTheme} from '@/views/bootcamp/useReaderTheme.js'
import {readingMarkdown} from '@/components/js/readingMarkdown.js'
import {userContextStore} from '@/stores/UserContextStore.js'
import '@/components/css/reader.css'

const route = useRoute()
const userStore = userContextStore()
const selectedArticleId = ref(0)
const openAll = ref(true)
const picked = ref(false)
const {themeClass} = useReaderTheme()
const fav = ref(false)
const askCount = ref(0)
const sideOpen = ref(typeof window === 'undefined' ? true : window.innerWidth > 1100)
const tocOpen = ref(typeof window === 'undefined' ? true : window.innerWidth > 1100)
const mdId = 'course-reader-preview'
const courseDetail = reactive({id: 0, title: '', picture: '', videoUrl: '', details: []})
const article = reactive({title: '', createTime: '', readCt: 0, contentMd: '', contendIsEnd: true, limitType: 0})
const visible = computed(() => picked.value ? courseDetail.details.filter(item => item.limitType !== 2) : courseDetail.details)
const shown = computed(() => openAll.value ? visible.value : [])
const readingMd = computed(() => readingMarkdown(article.contentMd || ''))
const readMinutes = computed(() => Math.max(1, Math.round((article.contentMd || '').length / 400)))
const selectedIndex = computed(() => Math.max(0, courseDetail.details.findIndex(item => item.articleId === selectedArticleId.value)))
const progressWidth = computed(() => courseDetail.details.length ? `${Math.round(((selectedIndex.value + 1) / courseDetail.details.length) * 100)}%` : '0%')

const continueLearn = () => {
  const next = courseDetail.details[selectedIndex.value + 1] || courseDetail.details[selectedIndex.value]
  if (next) getArticle(next.articleId)
}

const getArticle = async (articleId) => {
  if (articleId === selectedArticleId.value) return
  selectedArticleId.value = articleId
  await router.replace({name: 'course', params: {id: route.params.id, articleId}})
}

const loadArticle = async (id) => {
  if (!id) return
  const res = await articleApi.getPublicArticle(id)
  Object.assign(article, res)
  fav.value = false
  askCount.value = 0
  const info = await communityApi.interaction(1, id).catch(() => null)
  fav.value = !!info?.favorited
  askCount.value = info?.total || 0
}

const flushData = async (courseId, articleId) => {
  if (courseId !== courseDetail.id) {
    Object.assign(courseDetail, await apiService.getPublicCourse(route.params.id))
  }
  selectedArticleId.value = articleId && courseDetail.details.some(item => item.articleId === articleId)
      ? articleId : courseDetail.details[0]?.articleId
  await loadArticle(selectedArticleId.value)
}

watch(() => ({idStr: route.params.id, articleIdStr: route.params.articleId}),
    ({idStr, articleIdStr}) => flushData(Number(idStr), Number(articleIdStr)),
    {immediate: true})

const toggleFav = async () => {
  if (!userStore.isLogin()) return userStore.openLoginDialog()
  const next = !fav.value
  fav.value = next
  try {
    await communityApi.favorite(1, selectedArticleId.value, next)
    ElMessage.success(next ? '已收藏' : '已取消收藏')
  } catch (e) {
    fav.value = !next
  }
}
</script>

<style scoped>
h3 { margin: 0; font-size: 15px; }
.course-progress { display: grid; grid-template-columns: 1fr auto; gap: 6px; margin: 8px 0 12px; font-size: 12px; color: #909399; }
.course-progress .bar { grid-column: 1 / -1; height: 6px; border-radius: 99px; background: #ebeef5; }
.course-progress .bar i { display: block; height: 100%; border-radius: 99px; background: #409eff; }
.continue { grid-column: 1 / -1; justify-self: start; border: 0; background: none; color: #409eff; cursor: pointer; padding: 0; font-size: 12px; }
.theme { border: 0; background: none; color: #409eff; cursor: pointer; }
.limit { margin-top: 16px; }
.catalog-item { width: 100%; border: 0; background: none; text-align: left; }
</style>
