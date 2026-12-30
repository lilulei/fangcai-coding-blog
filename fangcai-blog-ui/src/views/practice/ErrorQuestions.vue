<template>
  <PracticeShell :loading="loading" :error="error" @retry="load()">
    <template v-if="data?.retry">
      <div class="bc-panel bc-head">
        <div>
          <h2>{{ data.retry.record.title }}</h2>
          <span class="bc-muted">重练答对后自动标记为已掌握</span>
        </div>
        <el-button @click="backToList">返回错题列表</el-button>
      </div>
      <PracticeSession :detail="data.retry"/>
    </template>

    <template v-else-if="data">
      <div class="bc-panel bc-head">
        <div>
          <h2>错题记录</h2>
          <span class="bc-muted">答错的选择题会自动收录在这里</span>
        </div>
        <div class="bc-actions">
          <CatePicker :model-value="cateId" :cates="data.cates" @update:model-value="changeCate"/>
          <el-button v-if="!mastered && data.page.total" type="primary" :loading="busy" @click="retry()">
            重练错题
          </el-button>
        </div>
      </div>

      <div class="bc-panel">
        <el-radio-group v-model="mastered" class="tabs" @change="reload(1)">
          <el-radio-button :value="false">待复习 {{ data.stats.pendingErrors }}</el-radio-button>
          <el-radio-button :value="true">已掌握 {{ data.stats.masteredErrors }}</el-radio-button>
        </el-radio-group>

        <el-empty v-if="!data.page.records.length"
                  :description="mastered ? '还没有已掌握的错题' : '暂无待复习的错题'">
          <el-button v-if="!mastered" type="primary" @click="router.push(withCate('/daily-practice', cateId))">
            去做每日一练
          </el-button>
        </el-empty>

        <article v-for="e in data.page.records" :key="e.questionId" class="item" data-test="error-item">
          <div class="pr-title">{{ e.name }}</div>
          <div class="pr-meta bc-muted">
            <span>{{ TYPE_NAMES[e.questionType] }}</span>
            <span v-if="e.cateName">{{ e.cateName }}</span>
            <router-link class="bc-link" :to="`/paperDetail/${e.paperId}/${e.questionId}`">{{ e.paperName }}</router-link>
            <span class="pr-wrong">答错 {{ e.wrongCount }} 次</span>
            <span>{{ e.lastWrongTime }}</span>
          </div>
          <div class="bc-actions">
            <el-button size="small" @click="toggle(e.questionId)">
              {{ opened.has(e.questionId) ? '收起解析' : '查看解析' }}
            </el-button>
            <el-button v-if="!e.mastered" size="small" type="primary" plain :disabled="busy"
                       @click="retry(e.questionId)">重练
            </el-button>
            <el-button size="small" :disabled="busy" @click="mark(e)">
              {{ e.mastered ? '移回待复习' : '标记已掌握' }}
            </el-button>
          </div>
          <QuestionCard v-if="opened.has(e.questionId)" :question="e" :answer="asAnswer(e)" hide-name readonly/>
        </article>

        <el-pagination v-if="data.page.total > PAGE_SIZE" class="pr-pager" layout="prev, pager, next"
                       :current-page="page" :page-size="PAGE_SIZE" :total="data.page.total"
                       @current-change="reload"/>
      </div>
    </template>
  </PracticeShell>
</template>

<script setup>
import {ref} from 'vue'
import {useRoute, useRouter} from 'vue-router'
import {ElMessage} from 'element-plus'
import practiceApi from '@/api/practiceApi.js'
import PracticeShell from './PracticeShell.vue'
import PracticeSession from './PracticeSession.vue'
import QuestionCard from './QuestionCard.vue'
import CatePicker from './CatePicker.vue'
import {queryId, requireId, TYPE_NAMES, useAuthReload, useLoader, withCate} from './usePractice.js'

const PAGE_SIZE = 10
const route = useRoute()
const router = useRouter()
const cateId = ref()
const mastered = ref(false)
const page = ref(1)
const busy = ref(false)
const opened = ref(new Set())

const {data, loading, error, load} = useLoader(async () => {
  if (route.query.retry !== undefined) {
    const detail = await practiceApi.record(requireId(route.query.retry))
    if (detail.record.mode !== 3) throw new Error('刷题记录不存在')
    return {retry: detail}
  }
  cateId.value = queryId(route.query.cateId)
  const fetchPage = () => practiceApi.errors({cateId: cateId.value, mastered: mastered.value, page: page.value, pageSize: PAGE_SIZE})
  let [cates, stats, list] = await Promise.all([practiceApi.cates(), practiceApi.stats(cateId.value), fetchPage()])
  if (!list.records.length && page.value > 1) {
    page.value = Math.max(1, Math.ceil(list.total / PAGE_SIZE))
    list = await fetchPage()
  }
  return {cates, stats, page: list}
})
useAuthReload(() => {
  page.value = 1
  load()
}, () => [route.query.cateId, route.query.retry])

const reload = (p) => {
  page.value = p
  opened.value = new Set()
  return load({keep: true})
}
const changeCate = (id) => router.replace(withCate('/error-questions', id))
const backToList = () => router.replace(withCate('/error-questions', cateId.value))
const toggle = (id) => opened.value.has(id) ? opened.value.delete(id) : opened.value.add(id)
const asAnswer = (e) => ({userAnswer: e.lastAnswer, correctAnswer: e.correctAnswer, analysis: e.analysis, result: 0})

const run = async (fn) => {
  if (busy.value) return
  busy.value = true
  try {
    await fn()
  } catch (e) {
    // 错误提示由请求拦截器展示
  } finally {
    busy.value = false
  }
}

const retry = (questionId) => run(async () => {
  const detail = await practiceApi.retry(questionId ? {questionId} : {cateId: cateId.value})
  await router.push({path: '/error-questions', query: {retry: detail.record.id}})
})

const mark = (e) => run(async () => {
  await practiceApi.setMastered(e.questionId, !e.mastered)
  ElMessage.success(e.mastered ? '已移回待复习' : '已标记为掌握')
  await reload(page.value)
})
</script>

<style scoped>
.tabs {
  margin-bottom: 8px;
}

.item {
  display: flex;
  flex-direction: column;
  gap: 10px;
  padding: 18px 0;
  border-bottom: 1px solid #ebeef5;
}

.item:last-of-type {
  border-bottom: none;
}
</style>
