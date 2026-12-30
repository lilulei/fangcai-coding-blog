<template>
  <BasePage :showRightSidebar="false">
    <template #main-content>
      <div v-if="courseDetail.id" class="reader-page">
        <aside class="reader-side">
          <div class="reader-cover"/>
          <h3>{{ courseDetail.title }}</h3>
          <a v-if="courseDetail.videoUrl" :href="courseDetail.videoUrl" target="_blank" rel="noreferrer">配套视频</a>
          <div class="catalog-tools">
            <span>教程目录</span>
            <button type="button" @click="openAll = true">展开全部</button>
            <button type="button" @click="openAll = false">收起全部</button>
          </div>
          <button v-for="(item, index) in shown" :key="item.id" type="button"
                  :class="['catalog-item', {active: item.articleId === selectedArticleId}]"
                  @click="getArticle(item.articleId)">
            <span>{{ index + 1 }}. {{ item.articleAlias || item.articleTitle }}</span>
            <i v-if="item.limitType === 2" class="vip-chip">VIP</i>
            <i v-else-if="item.limitType === 1" class="vip-chip">限免</i>
          </button>
        </aside>
        <article class="reader-main">
          <h1>{{ article.title }}</h1>
          <div class="reader-meta">
            <span>发布于 {{ (article.createTime || '').slice(0, 10) }}</span>
            <span>阅读：{{ article.readCt || 0 }}</span>
            <span>预计：{{ readMinutes }} 分钟</span>
            <button type="button" class="theme" @click="dark = !dark">主题</button>
            <button type="button" class="theme" @click="toggleFav">{{ fav ? '已收藏' : '收藏' }}</button>
          </div>
          <div id="course-preview" :class="{dark}">
            <MdPreview :editorId="mdId" :modelValue="article.contentMd || ''" :codeFoldable="false"/>
          </div>
          <div v-if="article.contendIsEnd === false" class="limit">
            <p v-if="article.limitType === 2">{{ userStore.isLogin() ? '开通 VIP 后可阅读全文' : '登录后查看 VIP 权限' }}</p>
            <p v-else>登录后可继续阅读</p>
            <el-button v-if="!userStore.isLogin()" type="primary" @click="userStore.openLoginDialog()">去登录</el-button>
          </div>
          <InteractionPanel v-if="selectedArticleId" :type="1" :target-id="selectedArticleId"/>
        </article>
        <ArticleToc root="course-preview" :content="article.contentMd"/>
        <AiFloat/>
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
import {userContextStore} from '@/stores/UserContextStore.js'
import '@/components/css/reader.css'

const route = useRoute()
const userStore = userContextStore()
const selectedArticleId = ref(0)
const openAll = ref(true)
const dark = ref(false)
const fav = ref(false)
const mdId = 'course-reader-preview'
const courseDetail = reactive({id: 0, title: '', picture: '', videoUrl: '', details: []})
const article = reactive({title: '', createTime: '', readCt: 0, contentMd: '', contendIsEnd: true, limitType: 0})
const shown = computed(() => openAll.value ? courseDetail.details : courseDetail.details.slice(0, 8))
const readMinutes = computed(() => Math.max(1, Math.round((article.contentMd || '').length / 400)))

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
  const info = await communityApi.interaction(1, id).catch(() => null)
  fav.value = !!info?.favorited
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
  await communityApi.favorite(1, selectedArticleId.value, next)
  fav.value = next
  ElMessage.success(next ? '已收藏' : '已取消收藏')
}
</script>

<style scoped>
h3 { margin: 0 0 8px; text-align: center; font-size: 15px; }
.theme { border: 0; background: none; color: #409eff; cursor: pointer; }
.limit { margin-top: 16px; }
.dark { filter: invert(.92) hue-rotate(180deg); }
.catalog-item { width: 100%; border: 0; background: none; text-align: left; }
</style>
