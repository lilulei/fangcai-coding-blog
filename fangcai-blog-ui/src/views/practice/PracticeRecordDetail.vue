<template>
  <PracticeShell :loading="loading" :error="error" @retry="load()">
    <template v-if="data">
      <router-link to="/paper/records" class="bc-back">← 返回刷题记录</router-link>
      <PracticeReport v-if="record.status === 1" :detail="data" @back="router.push('/paper/records')"/>
      <template v-else>
        <div class="bc-panel">
          <div class="bc-head">
            <div>
              <h2>{{ record.title }}</h2>
              <div class="pr-meta bc-muted sub">
                <el-tag size="small" type="info">{{ MODE_NAMES[record.mode] }}</el-tag>
                <el-tag size="small" type="warning">进行中</el-tag>
                <span>开始于 {{ record.startTime }}</span>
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
        <section v-for="{item, no} in shown" :key="item.questionId" class="bc-panel" data-test="review-item">
          <div class="bc-muted no">第 {{ no }} 题</div>
          <QuestionCard :question="item" :answer="item.answer" readonly/>
        </section>
      </template>
    </template>
  </PracticeShell>
</template>

<script setup>
import {computed} from 'vue'
import {useRoute, useRouter} from 'vue-router'
import practiceApi from '@/api/practiceApi.js'
import PracticeShell from './PracticeShell.vue'
import PracticeReport from './PracticeReport.vue'
import QuestionCard from './QuestionCard.vue'
import {accuracy, MODE_NAMES, requireId, useAuthReload, useLoader, withCate} from './usePractice.js'

const route = useRoute()
const router = useRouter()
const {data, loading, error, load} = useLoader(() => practiceApi.record(requireId(route.params.id)))
useAuthReload(load, () => [route.params.id])

const record = computed(() => data.value.record)
const shown = computed(() => data.value.items.map((item, i) => ({item, no: i + 1})))
const next = computed(() => {
  const r = record.value
  if (r.mode === 1) return {label: '继续作答', to: `/paperDetail/${r.paperId}`}
  if (r.mode === 3) return {label: '继续作答', to: {path: '/error-questions', query: {retry: r.id}}}
  const today = new Date(Date.now() + 8 * 3600 * 1000).toISOString().slice(0, 10)
  return r.startTime.startsWith(today) ? {label: '继续作答', to: withCate('/daily-practice', r.cateId)} : null
})
</script>

<style scoped>
.sub { margin-top: 8px; }
.no { margin-bottom: 10px; }
</style>
