<template>
  <BootcampShell :loading="loading" :error="error" @retry="load()">
    <div v-if="card" class="wrap">
      <router-link :to="`/bootcamp/${card.bootcampId}`" class="bc-back">← 返回 {{ card.bootcampTitle }}</router-link>
      <article class="bc-panel">
        <div class="bc-head">
          <h1>{{ card.title }}</h1>
          <el-tag :type="card.learned ? 'success' : 'info'">{{ card.learned ? '已学完' : '未学完' }}</el-tag>
        </div>
        <div class="bc-actions bc-muted card-meta">
          <span>{{ card.category || '未归类' }}</span>
          <span v-if="card.planDate">计划 {{ card.planDate }}</span>
          <span v-if="card.estMinutes">预计 {{ card.estMinutes }} 分钟</span>
        </div>
        <p v-if="card.summary" class="summary">{{ card.summary }}</p>
        <MarkdownView id="learn-card-preview" :content="card.content"/>

        <p v-if="card.articleId">
          <router-link :to="`/bootcamp/${card.bootcampId}/tutorial/${card.articleId}`" class="related">
            相关教程：{{ card.articleTitle }} →
          </router-link>
        </p>

        <div class="footer bc-actions">
          <el-button v-if="!card.learned" type="primary" :loading="saving" @click="mark(true)">标记为已学完</el-button>
          <template v-else>
            <el-button :loading="saving" @click="mark(false)">标记为未学完</el-button>
            <span class="bc-muted">学完于 {{ card.learnedTime }}</span>
          </template>
        </div>
      </article>
      <nav class="pager">
        <router-link v-if="card.prev" :to="`/learn-card/${card.prev.id}`" class="bc-link">← {{ card.prev.title }}</router-link>
        <span v-else class="bc-muted">已是第一张</span>
        <router-link v-if="card.next" :to="`/learn-card/${card.next.id}`" class="bc-link">{{ card.next.title }} →</router-link>
        <span v-else class="bc-muted">已是最后一张</span>
      </nav>
      <InteractionPanel :type="2" :target-id="card.id"/>
    </div>
  </BootcampShell>
</template>

<script setup>
import {ref} from 'vue'
import {useRoute} from 'vue-router'
import {ElMessage} from 'element-plus'
import bootcampApi from '@/api/bootcampApi.js'
import BootcampShell from './BootcampShell.vue'
import MarkdownView from './MarkdownView.vue'
import InteractionPanel from '@/views/community/InteractionPanel.vue'
import {useStudyTimer} from './useStudyTimer.js'
import {isValidId, useLoader, useReload} from './useBootcamp.js'

const route = useRoute()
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

const mark = async (learned) => {
  if (!userStore.isLogin()) return userStore.openLoginDialog()
  saving.value = true
  try {
    await bootcampApi.markLearned(card.value.id, learned)
    ElMessage.success(learned ? '已标记为学完' : '已标记为未学完')
    await load({keep: true})
  } catch (e) {
    // 拦截器已提示
  } finally {
    saving.value = false
  }
}
</script>

<style scoped>
.card-meta {
  margin-bottom: 12px;
}

.wrap {
  max-width: 860px;
  margin: 0 auto;
}

h1 {
  margin: 0;
  font-size: 24px;
  overflow-wrap: anywhere;
}

.summary {
  margin: 0 0 20px;
  padding: 12px 16px;
  background: #fff5ec;
  border-radius: 8px;
  color: #606266;
}

.related {
  color: #f07c16;
  text-decoration: none;
  font-size: 14px;
}

.footer {
  margin-top: 24px;
  padding-top: 20px;
  border-top: 1px solid #f0f2f5;
}

.pager {
  display: flex;
  justify-content: space-between;
  gap: 16px;
  font-size: 14px;
}
</style>
