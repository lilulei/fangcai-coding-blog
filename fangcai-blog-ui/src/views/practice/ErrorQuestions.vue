<template>
  <PracticeShell :loading="loading" :error="error" crumb="错题记录" @retry="load()">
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
      <div class="panel">
        <div class="head">
          <div>
            <h2>错题记录</h2>
            <p>累计正确达到 3 次后，会被自动移除</p>
          </div>
          <div class="actions">
            <el-button @click="clearAll">一键清空</el-button>
            <el-button type="primary" :disabled="!data.page.records.length || busy" @click="retry()">生成练习</el-button>
          </div>
        </div>
        <table>
          <thead>
            <tr>
              <th>题目名称</th><th>所属题库</th><th>题目类型</th><th>错误次数</th>
              <th>正确次数</th><th>更新时间</th><th>重要级别</th><th>操作</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="e in data.page.records" :key="e.questionId" data-test="error-item">
              <td>{{ e.name }}</td>
              <td>{{ e.paperName }}</td>
              <td><el-tag size="small" type="info">{{ TYPE_NAMES[e.questionType] }}</el-tag></td>
              <td>{{ e.wrongCount }}</td>
              <td>{{ e.correctCount }}</td>
              <td>{{ e.lastWrongTime }}</td>
              <td>{{ IMPORTANCE[e.importance] || '一般' }}</td>
              <td>
                <el-button link type="primary" @click="toggle(e.questionId)">预览</el-button>
                <el-button link type="danger" :disabled="busy" @click="mark(e)">移除</el-button>
              </td>
            </tr>
          </tbody>
        </table>
        <el-empty v-if="!data.page.records.length" description="暂无错题"/>
        <article v-for="e in data.page.records.filter(x => opened.has(x.questionId))" :key="'p'+e.questionId">
          <QuestionCard :question="e" :answer="asAnswer(e)" hide-name readonly/>
        </article>
        <el-pagination v-if="data.page.total > PAGE_SIZE" layout="total, prev, pager, next, sizes"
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
import {queryId, requireId, TYPE_NAMES, useAuthReload, useLoader, withCate} from './usePractice.js'
import {confirmAction} from '@/views/community/useCommunity.js'

const PAGE_SIZE = 10
const IMPORTANCE = {1: '一般', 2: '重要', 3: '很重要'}
const route = useRoute()
const router = useRouter()
const cateId = ref()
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
  const fetchPage = () => practiceApi.errors({cateId: cateId.value, mastered: false, page: page.value, pageSize: PAGE_SIZE})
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
  await practiceApi.setMastered(e.questionId, true)
  ElMessage.success('已移除')
  await reload(page.value)
})

const clearAll = async () => {
  if (!data.value.page.records.length) return
  if (!await confirmAction('确定清空当前错题吗？清空后可在已掌握中找回。', '清空')) return
  await run(async () => {
    for (const e of data.value.page.records) await practiceApi.setMastered(e.questionId, true)
    ElMessage.success('已清空')
    await reload(1)
  })
}
</script>

<style scoped>
.panel { padding: 18px; border-radius: 10px; background: #fff; }
.head { display: flex; justify-content: space-between; gap: 12px; margin-bottom: 16px; }
.head h2 { margin: 0; }
.head p { margin: 6px 0 0; color: #909399; font-size: 13px; }
table { width: 100%; border-collapse: collapse; font-size: 13px; }
th, td { padding: 10px 6px; border-bottom: 1px solid #f0f2f5; text-align: left; }
</style>
