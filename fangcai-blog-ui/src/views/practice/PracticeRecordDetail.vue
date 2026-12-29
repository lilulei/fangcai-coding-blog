<template>
  <PracticeShell :loading="loading" :error="error" @retry="load()">
    <template v-if="data">
      <router-link to="/paper/records" class="bc-back">← 返回刷题记录</router-link>
      <div class="bc-panel">
        <div class="bc-head">
          <div>
            <h2>{{ record.title }}</h2>
            <div class="pr-meta bc-muted sub">
              <el-tag size="small" type="info">{{ MODE_NAMES[record.mode] }}</el-tag>
              <el-tag size="small" :type="record.status === 1 ? 'success' : 'warning'">
                {{ record.status === 1 ? '已完成' : '进行中' }}
              </el-tag>
              <span>开始于 {{ record.startTime }}</span>
              <span v-if="record.finishTime">完成于 {{ record.finishTime }}</span>
            </div>
          </div>
          <el-button v-if="next" type="primary" @click="router.push(next.to)">{{ next.label }}</el-button>
        </div>
        <div class="bc-stats pr-stats">
          <div><strong>{{ record.answeredCount }}/{{ record.totalCount }}</strong><span>已作答</span></div>
          <div><strong class="pr-right">{{ record.correctCount }}</strong><span>答对</span></div>
          <div><strong class="pr-wrong">{{ record.wrongCount }}</strong><span>答错</span></div>
          <div><strong>{{ accuracy(record) }}</strong><span>正确率</span></div>
        </div>
      </div>

      <el-checkbox v-if="record.wrongCount" v-model="onlyWrong" class="filter">只看错题</el-checkbox>
      <div v-if="!shown.length" class="bc-panel">
        <el-empty description="没有可回看的题目"/>
      </div>
      <section v-for="{item, no} in shown" :key="item.questionId" class="bc-panel" data-test="review-item">
        <div class="bc-muted no">
          第 {{ no }} 题<span v-if="item.answer"> · {{ item.answer.answerTime }}</span>
          <span v-if="!item.available"> · 题目已下线或已调整</span>
        </div>
        <QuestionCard :question="item" :answer="item.answer" readonly/>
      </section>
    </template>
  </PracticeShell>
</template>

<script setup>
import {computed, ref} from 'vue'
import {useRoute, useRouter} from 'vue-router'
import practiceApi from '@/api/practiceApi.js'
import PracticeShell from './PracticeShell.vue'
import QuestionCard from './QuestionCard.vue'
import {accuracy, MODE_NAMES, requireId, useAuthReload, useLoader, withCate} from './usePractice.js'

const route = useRoute()
const router = useRouter()
const onlyWrong = ref(false)

const {data, loading, error, load} = useLoader(() => practiceApi.record(requireId(route.params.id)))
useAuthReload(() => {
  onlyWrong.value = false
  load()
}, () => [route.params.id])

const record = computed(() => data.value.record)
const shown = computed(() => data.value.items.map((item, i) => ({item, no: i + 1}))
    .filter(({item}) => !onlyWrong.value || item.answer?.result === 0))

const next = computed(() => {
  const r = record.value
  const open = r.status === 0
  if (r.mode === 1) {
    if (!data.value.items.some(i => i.available)) return null
    return {label: open ? '继续作答' : '再练一次', to: `/paperDetail/${r.paperId}`}
  }
  if (!open) return null
  if (r.mode === 3) return {label: '继续作答', to: {path: '/error-questions', query: {retry: r.id}}}
  // 往日未完成的每日一练不再继续
  const today = new Date(Date.now() + 8 * 3600 * 1000).toISOString().slice(0, 10)
  return r.startTime.startsWith(today) ? {label: '继续作答', to: withCate('/daily-practice', r.cateId)} : null
})
</script>

<style scoped>
.sub {
  margin-top: 8px;
}

.filter {
  margin-bottom: 10px;
}

.no {
  margin-bottom: 10px;
}
</style>
