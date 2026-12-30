<template>
  <BootcampShell :loading="loading" :error="error" @retry="load()">
    <template v-if="data">
      <router-link :to="`/bootcamp/${route.params.id}`" class="bc-back">← 返回 {{ data.tutorial.bootcampTitle }}</router-link>
      <div v-if="!articles.length" class="bc-panel">
        <el-empty description="该训练营暂无教程内容"/>
      </div>
      <div v-else class="layout">
        <nav class="bc-panel toc" aria-label="教程目录">
          <h3>{{ data.tutorial.courseTitle }}</h3>
          <router-link v-for="a in articles" :key="a.id" :to="link(a.id)"
                       :class="['toc-item', {active: a.id === current?.id}]">{{ a.title }}</router-link>
        </nav>
        <div class="content">
          <article class="bc-panel" v-loading="articleLoading">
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
              <MarkdownView id="bootcamp-tutorial-preview" :content="article.contentMd"/>
              <el-alert v-if="article.contendIsEnd === false" type="warning" :closable="false" class="limit">
                <template #title>
                  <template v-if="!userStore.isLogin()">
                    登录后可继续阅读 <el-button link type="primary" @click="userStore.openLoginDialog()">去登录</el-button>
                  </template>
                  <template v-else>开通 VIP 后可阅读全文，可点击右上角头像兑换</template>
                </template>
              </el-alert>
              <div class="pager">
                <router-link v-if="articles[index - 1]" :to="link(articles[index - 1].id)" class="bc-link">
                  ← {{ articles[index - 1].title }}
                </router-link>
                <span v-else/>
                <router-link v-if="articles[index + 1]" :to="link(articles[index + 1].id)" class="bc-link">
                  {{ articles[index + 1].title }} →
                </router-link>
              </div>
            </template>
          </article>
          <section v-if="related.length" class="bc-panel">
            <div class="bc-head"><h3>本节知识卡片</h3></div>
            <router-link v-for="c in related" :key="c.id" :to="`/learn-card/${c.id}`" class="row bc-link">
              <span>{{ c.title }}</span>
              <el-tag :type="c.learned ? 'success' : 'info'" size="small">{{ c.learned ? '已学完' : '未学完' }}</el-tag>
            </router-link>
          </section>
          <InteractionPanel v-if="current && article" :type="1" :target-id="current.id"/>
        </div>
      </div>
    </template>
  </BootcampShell>
</template>

<script setup>
import {computed, watch} from 'vue'
import {useRoute, useRouter} from 'vue-router'
import bootcampApi from '@/api/bootcampApi.js'
import BootcampShell from './BootcampShell.vue'
import MarkdownView from './MarkdownView.vue'
import InteractionPanel from '@/views/community/InteractionPanel.vue'
import {useStudyTimer} from './useStudyTimer.js'
import {isValidId, useLoader, useReload} from './useBootcamp.js'

const route = useRoute()
const router = useRouter()
const link = (articleId) => `/bootcamp/${route.params.id}/tutorial/${articleId}`

const {data, loading, error, load} = useLoader(async () => {
  const id = route.params.id
  if (!isValidId(id)) throw new Error('训练营不存在或未发布')
  const [tutorial, cards] = await Promise.all([bootcampApi.tutorial(id), bootcampApi.cards(id)])
  return {tutorial, cards}
})
const userStore = useReload(load, () => [route.params.id])
useStudyTimer(() => userStore.isLogin() ? data.value?.tutorial.bootcampId : null)

const articles = computed(() => data.value?.tutorial.articles || [])
const index = computed(() => route.params.articleId
    ? articles.value.findIndex(a => String(a.id) === route.params.articleId)
    : (articles.value.length ? 0 : -1))
const current = computed(() => articles.value[index.value])
const related = computed(() => current.value ? data.value.cards.filter(c => c.articleId === current.value.id) : [])

const {data: article, loading: articleLoading, error: articleError, load: loadArticle} = useLoader(() =>
    current.value ? bootcampApi.article(current.value.id) : null)
watch([data, () => current.value?.id], () => {
  window.scrollTo(0, 0)
  loadArticle()
})
</script>

<style scoped>
.layout {
  display: grid;
  grid-template-columns: 260px minmax(0, 1fr);
  gap: 16px;
  align-items: start;
}

.toc h3 {
  margin-bottom: 12px;
}

.toc-item {
  display: block;
  padding: 10px;
  border-radius: 6px;
  color: #606266;
  font-size: 14px;
  text-decoration: none;
}

.toc-item:hover, .toc-item.active {
  color: #f07c16;
  background: #fff5ec;
}

.content > article {
  min-height: 200px;
}

h1 {
  margin: 0 0 20px;
  font-size: 24px;
}

.limit {
  margin-top: 16px;
}

.pager {
  display: flex;
  justify-content: space-between;
  gap: 16px;
  margin-top: 24px;
  padding-top: 16px;
  border-top: 1px solid #f0f2f5;
  font-size: 14px;
}

.row {
  display: flex;
  justify-content: space-between;
  gap: 12px;
  padding: 10px 4px;
  border-top: 1px solid #f0f2f5;
  font-size: 14px;
}

@media (max-width: 768px) {
  .layout {
    grid-template-columns: minmax(0, 1fr);
    gap: 0;
  }
}
</style>
