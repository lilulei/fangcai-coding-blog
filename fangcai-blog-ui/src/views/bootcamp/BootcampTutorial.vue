<template>
  <BootcampShell :loading="loading" :error="error" @retry="load()">
    <template v-if="data">
      <div v-if="!articles.length" class="bc-panel">
        <el-empty description="该训练营暂无教程内容"/>
      </div>
      <div v-else class="reader-page">
        <aside class="reader-side">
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
          <div class="course-progress">
            <span>教程进度</span>
            <b>{{ Math.max(index, 0) + 1 }}/{{ articles.length }}</b>
            <div class="bar"><i :style="{width: progressWidth}"/></div>
            <button type="button" class="continue" @click="continueLearn">继续学习</button>
          </div>
          <div class="catalog-tools">
            <span>教程目录</span>
            <button type="button" @click="openAll = !openAll">{{ openAll ? '收起全部' : '展开全部' }}</button>
            <button type="button" :class="{on: picked}" @click="picked = true">精选</button>
            <button type="button" :class="{on: !picked}" @click="picked = false">全部</button>
          </div>
          <router-link v-for="a in shown" :key="a.id" :to="link(a.id)"
                       :class="['catalog-item', {active: a.id === current?.id}]">
            <span>{{ a.title }}</span>
            <i v-if="a.limitType === 2" class="vip-chip">VIP</i>
            <i v-else-if="a.limitType === 1" class="vip-chip">限免</i>
          </router-link>
        </aside>
        <article class="reader-main" v-loading="articleLoading">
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
              <button type="button" class="theme" @click="dark = !dark">主题</button>
              <span>提问：{{ askCount }}</span>
              <button type="button" class="theme" @click="toggleFav">{{ fav ? '已收藏' : '收藏' }}</button>
            </div>
            <div id="bootcamp-tutorial-preview" :class="{dark}">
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
        <ArticleToc root="bootcamp-tutorial-preview" :content="article?.contentMd"/>
      </div>
      <AiFloat/>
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
import AiFloat from '@/components/vue/AiFloat.vue'
import {useStudyTimer} from './useStudyTimer.js'
import {isValidId, useLoader, useReload} from './useBootcamp.js'
import '@/components/css/reader.css'

const route = useRoute()
const router = useRouter()
const openAll = ref(true)
const picked = ref(false)
const dark = ref(false)
const fav = ref(false)
const askCount = ref(0)
const link = (articleId) => `/bootcamp/${route.params.id}/tutorial/${articleId}`

const {data, loading, error, load} = useLoader(async () => {
  const id = route.params.id
  if (!isValidId(id)) throw new Error('训练营不存在或未发布')
  return {tutorial: await bootcampApi.tutorial(id)}
})
const userStore = useReload(load, () => [route.params.id])
useStudyTimer(() => userStore.isLogin() ? data.value?.tutorial.bootcampId : null)

const articles = computed(() => data.value?.tutorial.articles || [])
const visible = computed(() => picked.value ? articles.value.filter(a => a.limitType !== 2) : articles.value)
const shown = computed(() => openAll.value ? visible.value : [])
const index = computed(() => route.params.articleId
    ? articles.value.findIndex(a => String(a.id) === route.params.articleId)
    : (articles.value.length ? 0 : -1))
const current = computed(() => articles.value[index.value])
const readMinutes = computed(() => Math.max(1, Math.round((article.value?.contentMd || '').length / 400)))
const progressWidth = computed(() => articles.value.length ? `${Math.round(((Math.max(index.value, 0) + 1) / articles.value.length) * 100)}%` : '0%')
const continueLearn = () => {
  const next = articles.value[index.value + 1] || articles.value[index.value] || articles.value[0]
  if (next) router.push(link(next.id))
}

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
  await communityApi.favorite(1, current.value.id, next)
  fav.value = next
  ElMessage.success(next ? '已收藏' : '已取消收藏')
}
</script>

<style scoped>
.switch { display: flex; gap: 8px; }
.course-progress { display: grid; grid-template-columns: 1fr auto; gap: 6px 8px; align-items: center; margin: 8px 0 12px; font-size: 12px; color: #909399; }
.course-progress .bar { grid-column: 1 / -1; height: 6px; border-radius: 99px; background: #ebeef5; }
.course-progress .bar i { display: block; height: 100%; border-radius: 99px; background: #409eff; }
.continue { grid-column: 1 / -1; justify-self: start; border: 0; background: none; color: #409eff; cursor: pointer; padding: 0; font-size: 12px; }
.theme { border: 0; background: none; color: #409eff; cursor: pointer; }
.limit { margin-top: 16px; }
.dark { filter: invert(.92) hue-rotate(180deg); }
</style>
