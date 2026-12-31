<template>
  <PracticeShell :loading="loading" :error="error" plain @retry="load()">
    <PracticeReport v-if="report" :detail="report" @back="report = null; session = null; load()"/>
    <DailyExam v-else-if="session?.detail" :detail="session.detail" @back="session = null; load()" @finished="openReport"/>
    <template v-else-if="data">
      <div class="hero">
        <div>
          <h2>每日一练 {{ dateText }} <small>{{ data.weekday }}</small> <em class="status-pill">{{ STATUS[data.status] || statusText }}</em></h2>
          <p class="status">{{ statusText }}</p>
          <p class="hint">{{ data.status === 'preparing' ? '试卷就绪后会出现在这里。' : '完成后可在下方查看练习记录，也可以回顾已完成的练习。' }}</p>
        </div>
        <div class="hero-side">
          <CatePicker class="subject-pick" :model-value="data.cateId" :cates="cates"
                      @update:model-value="id => router.replace(withCate('/daily-practice', id))"/>
        </div>
      </div>
      <div class="stats">
        <div><small>可用积分</small><strong>{{ data.balance }}</strong></div>
        <div><small>累计打卡</small><strong>{{ data.punchDays }}次</strong></div>
        <div><small>平均正确率</small><strong>{{ pct(data.avgAccuracy) }}</strong></div>
      </div>
      <section class="history">
        <div class="head">
          <h3>练习记录</h3>
          <el-date-picker v-model="month" type="month" value-format="YYYY-MM" placeholder="选择月份" @change="load()"/>
        </div>
        <table>
          <thead>
            <tr><th>日期</th><th>试卷名</th><th>状态</th><th>首次正确率</th><th>完成时间</th><th>操作</th></tr>
          </thead>
          <tbody>
            <tr v-for="h in data.history" :key="h.date">
              <td>{{ h.date.slice(5) }}</td>
              <td>{{ h.title }}</td>
              <td><span :class="['pill', h.status]">{{ STATUS[h.status] || h.status }}</span></td>
              <td>{{ accuracyText(h) }}</td>
              <td>{{ h.finishTime || '—' }}</td>
              <td>
                <el-button v-if="h.status === 'done'" link type="primary" @click="again(h)">再次练习</el-button>
                <el-button link type="primary" @click="act(h)">{{ actionText(h) }}</el-button>
              </td>
            </tr>
          </tbody>
        </table>
      </section>
    </template>
  </PracticeShell>
</template>

<script setup>
import {computed, ref} from 'vue'
import {useRoute, useRouter} from 'vue-router'
import practiceApi from '@/api/practiceApi.js'
import PracticeShell from './PracticeShell.vue'
import DailyExam from './DailyExam.vue'
import PracticeReport from './PracticeReport.vue'
import CatePicker from './CatePicker.vue'
import {ElMessage} from 'element-plus'
import {queryId, useAuthReload, useLoader, withCate} from './usePractice.js'

const STATUS = {preparing: '准备中', pending: '待开始', doing: '进行中', done: '已完成'}
const route = useRoute()
const router = useRouter()
const month = ref('')
const session = ref(null)
const report = ref(null)
const cates = ref([])

const {data, loading, error, load} = useLoader(async () => {
  const cateId = queryId(route.query.cateId)
  const [list, overview] = await Promise.all([
    practiceApi.cates(),
    practiceApi.dailyOverview({cateId, month: month.value || undefined}),
  ])
  cates.value = list
  return overview
})
useAuthReload(load, () => [route.query.cateId])

const statusText = computed(() => data.value?.status === 'preparing' ? '题目准备中' : STATUS[data.value?.status] || '')
const dateText = computed(() => {
  const d = data.value?.date || ''
  return d ? `${Number(d.slice(5, 7))}月${Number(d.slice(8, 10))}日` : ''
})
const pct = (n) => n == null ? '—' : `${Number(n).toFixed(2)}%`
const accuracyText = (h) => h.firstAccuracy == null ? '—' : `${h.totalCount || 0} 题 · ${pct(h.firstAccuracy)}`
const actionText = (h) => h.status === 'done' ? '查看报告' : h.status === 'doing' ? '继续练习' : '开始练习'
const start = async () => {
  session.value = await practiceApi.daily(data.value.cateId ?? undefined)
  if (session.value?.detail?.record?.status === 1) await openReport(session.value.detail.record.id)
}
const openReport = async (id) => {
  report.value = await practiceApi.record(id)
  session.value = null
}
const act = async (h) => {
  if (h.recordId && h.status === 'done') {
    await openReport(h.recordId)
    return
  }
  if (h.date === data.value.date) await start()
}
const again = async (h) => {
  if (h.date === data.value.date) {
    ElMessage.info('当天练习已经完成，可以查看报告')
    if (h.recordId) await openReport(h.recordId)
  } else ElMessage.info('只能再次练习当天的每日一练')
}
</script>

<style scoped>
.hero, .stats, .history { margin-bottom: 16px; padding: 18px; border-radius: 10px; background: #fff; }
.hero { display: flex; justify-content: space-between; gap: 12px; }
.hero-side { display: flex; flex-direction: column; align-items: flex-end; gap: 8px; }
.subject-pick { width: 148px; }
.subject-pick :deep(.el-select__wrapper) { border-radius: 999px; background: #fff4e8; box-shadow: none; }
.subject-pick :deep(.el-select__placeholder), .subject-pick :deep(.el-select__selected-item) { color: #e6a23c; }
.hero h2 { margin: 0 0 8px; }
.hero small { color: #909399; font-weight: 400; }
.status-pill { margin-left: 6px; padding: 1px 8px; border-radius: 999px; background: #fdf6ec; color: #e6a23c; font-size: 12px; font-style: normal; font-weight: 500; }
.status { margin: 0; font-size: 18px; color: #e6a23c; }
.hint { margin: 6px 0 0; color: #909399; font-size: 13px; }
.stats { display: grid; grid-template-columns: repeat(3, 1fr); text-align: center; }
.stats small { display: block; color: #909399; }
.stats strong { font-size: 22px; }
.head { display: flex; justify-content: space-between; align-items: center; margin-bottom: 12px; }
table { width: 100%; border-collapse: collapse; font-size: 13px; }
th, td { padding: 10px 6px; border-bottom: 1px solid #f0f2f5; text-align: left; }
.pill { padding: 2px 8px; border-radius: 999px; background: #f0f2f5; color: #909399; font-size: 12px; }
.pill.done { background: #f0f9eb; color: #67c23a; }
.pill.doing { background: #fdf6ec; color: #e6a23c; }
@media (max-width: 700px) { .stats { grid-template-columns: 1fr; } }
</style>
