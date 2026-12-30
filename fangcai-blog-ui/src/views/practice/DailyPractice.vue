<template>
  <PracticeShell :loading="loading" :error="error" plain @retry="load()">
    <template v-if="session">
      <div class="bc-panel bc-head">
        <h2>每日一练</h2>
        <el-button @click="session = null; load()">返回</el-button>
      </div>
      <PracticeSession v-if="session.detail" :detail="session.detail" @finished="load()">
        <template #done>
          <el-button type="primary" @click="router.push(withCate('/error-questions', session.cateId))">查看错题</el-button>
        </template>
      </PracticeSession>
    </template>
    <template v-else-if="data">
      <div class="hero">
        <div>
          <h2>每日一练 {{ data.date }} <small>{{ data.weekday }}</small></h2>
          <p class="status">{{ statusText }}</p>
          <p class="hint">{{ data.status === 'preparing' ? '试卷就绪后会出现在这里。' : '可以开始今天的练习，或从下方记录继续。' }}</p>
        </div>
        <CatePicker :model-value="data.cateId" :cates="cates"
                    @update:model-value="id => router.replace(withCate('/daily-practice', id))"/>
      </div>
      <div class="stats">
        <div><small>可用积分</small><strong>{{ data.balance }}</strong></div>
        <div><small>累计打卡</small><strong>{{ data.punchDays }}次</strong></div>
        <div><small>平均正确率</small><strong>{{ data.avgAccuracy == null ? '—' : data.avgAccuracy + '%' }}</strong></div>
      </div>
      <div v-if="data.status === 'pending' || data.status === 'doing'" class="start">
        <el-button type="primary" @click="start">{{ data.status === 'doing' ? '继续练习' : '开始练习' }}</el-button>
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
              <td>{{ STATUS[h.status] || h.status }}</td>
              <td>{{ h.firstAccuracy == null ? '—' : h.firstAccuracy + '%' }}</td>
              <td>{{ h.finishTime || '—' }}</td>
              <td>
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
import PracticeSession from './PracticeSession.vue'
import CatePicker from './CatePicker.vue'
import {queryId, useAuthReload, useLoader, withCate} from './usePractice.js'

const STATUS = {preparing: '准备中', pending: '待开始', doing: '进行中', done: '已完成'}
const route = useRoute()
const router = useRouter()
const month = ref('')
const session = ref(null)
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
const actionText = (h) => h.status === 'done' ? '查看练习' : h.status === 'doing' ? '继续练习' : '开始练习'
const start = async () => {
  session.value = await practiceApi.daily(data.value.cateId ?? undefined)
}
const act = async (h) => {
  if (h.recordId && h.status === 'done') {
    router.push(`/paper/records/${h.recordId}`)
    return
  }
  if (h.date === data.value.date) await start()
}
</script>

<style scoped>
.hero, .stats, .history { margin-bottom: 16px; padding: 18px; border-radius: 10px; background: #fff; }
.hero { display: flex; justify-content: space-between; gap: 12px; }
.hero h2 { margin: 0 0 8px; }
.hero small { color: #909399; font-weight: 400; }
.status { margin: 0; font-size: 18px; }
.hint { color: #909399; font-size: 13px; }
.stats { display: grid; grid-template-columns: repeat(3, 1fr); text-align: center; }
.stats small { display: block; color: #909399; }
.stats strong { font-size: 22px; }
.start { margin-bottom: 16px; }
.head { display: flex; justify-content: space-between; align-items: center; margin-bottom: 12px; }
table { width: 100%; border-collapse: collapse; font-size: 13px; }
th, td { padding: 10px 6px; border-bottom: 1px solid #f0f2f5; text-align: left; }
@media (max-width: 700px) { .stats { grid-template-columns: 1fr; } }
</style>
