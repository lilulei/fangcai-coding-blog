<template>
  <PracticeShell :loading="loading" :error="error" crumb="刷题记录" @retry="load()">
    <template v-if="data">
      <div class="filters">
        <label>应用 <el-select v-model="app" disabled placeholder="题库名称" style="width:140px"><el-option label="软考真题" value="paper"/></el-select></label>
        <label>科目
          <el-select :model-value="data.cateId" clearable placeholder="全部" style="width:140px"
                     @change="id => router.replace(withCate('/paper/records', id))">
            <el-option v-for="c in data.cates" :key="c.id" :label="c.name" :value="c.id"/>
          </el-select>
        </label>
        <label>类型
          <el-select v-model="mode" style="width:140px" @change="reload(1)">
            <el-option label="全部" :value="0"/>
            <el-option v-for="(name, key) in MODE_NAMES" :key="key" :label="name" :value="Number(key)"/>
          </el-select>
        </label>
        <label>是否考试
          <el-select v-model="examMode" style="width:120px">
            <el-option label="全部" :value="-1"/>
            <el-option label="练习" :value="0"/>
            <el-option label="考试" :value="1"/>
          </el-select>
        </label>
        <el-button type="primary" @click="reload(1)">查询</el-button>
        <el-button @click="reset">重置</el-button>
      </div>
      <el-empty v-if="!data.list.records.length" description="暂无刷题记录"/>
      <div v-else class="grid">
        <article v-for="r in data.list.records" :key="r.id" class="card" data-test="record-item">
          <div class="top">
            <b>{{ r.title }}</b>
            <el-tag size="small" :type="r.examMode === 1 ? 'danger' : 'info'">{{ r.examMode === 1 ? '考试' : '练习' }}</el-tag>
            <el-tag size="small" :type="r.status === 1 ? 'success' : 'info'">{{ r.status === 1 ? '已完成' : '未完成' }}</el-tag>
          </div>
          <div class="time">作答时间 {{ timeRange(r) }}</div>
          <div class="nums">
            <span>答题 {{ r.answeredCount }}/{{ r.totalCount }}</span>
            <span>得分 {{ r.correctCount || 0 }}/{{ r.totalCount }}</span>
          </div>
          <div class="nums">
            <span>用时 {{ duration(r.durationSeconds) }}</span>
            <span>知识卡片 —</span>
          </div>
          <div class="ops">
            <el-button link type="primary" @click="$router.push(`/paper/records/${r.id}`)">查看</el-button>
            <el-button link type="primary" @click="share(r)">分享</el-button>
          </div>
        </article>
      </div>
      <el-pagination v-if="data.list.total > PAGE_SIZE" class="pager" layout="prev, pager, next"
                     :current-page="page" :page-size="PAGE_SIZE" :total="data.list.total" @current-change="reload"/>
    </template>
  </PracticeShell>
</template>

<script setup>
import {ref} from 'vue'
import {useRoute, useRouter} from 'vue-router'
import {ElMessage} from 'element-plus'
import practiceApi from '@/api/practiceApi.js'
import PracticeShell from './PracticeShell.vue'
import {MODE_NAMES, queryId, useAuthReload, useLoader, withCate} from './usePractice.js'

const PAGE_SIZE = 12
const route = useRoute()
const router = useRouter()
const mode = ref(0)
const examMode = ref(-1)
const app = ref('paper')
const page = ref(1)

const {data, loading, error, load} = useLoader(async () => {
  const cateId = queryId(route.query.cateId)
  const paperId = queryId(route.query.paperId, '试卷不存在')
  const [cates, stats, list] = await Promise.all([
    practiceApi.cates(),
    practiceApi.stats(cateId),
    practiceApi.records({
      cateId, paperId, mode: paperId ? undefined : mode.value || undefined,
      examMode: examMode.value < 0 ? undefined : examMode.value,
      page: page.value, pageSize: PAGE_SIZE,
    }),
  ])
  return {cateId, paperId, cates, stats, list}
})
useAuthReload(() => {
  page.value = 1
  load()
}, () => [route.query.cateId, route.query.paperId])

const reload = (p) => {
  page.value = p
  load({keep: true})
}
const reset = () => {
  mode.value = 0
  examMode.value = -1
  page.value = 1
  router.replace('/paper/records')
}
const duration = (s) => !s ? '—' : `${Math.floor(s / 60)}分${s % 60}秒`
const stamp = (t) => t ? String(t).slice(0, 16) : ''
const timeRange = (r) => {
  const start = stamp(r.startTime)
  const end = stamp(r.finishTime)
  return end && end !== start ? `${start} 至 ${end}` : (start || end || '—')
}
const share = async (r) => {
  try {
    await navigator.clipboard.writeText(`${location.origin}/paper/records/${r.id}`)
    ElMessage.success('记录链接已复制')
  } catch (e) {
    ElMessage.info(r.title)
  }
}
</script>

<style scoped>
.filters { display: flex; flex-wrap: wrap; gap: 10px; align-items: center; margin-bottom: 16px; padding: 14px; border-radius: 10px; background: #fff; }
.grid { display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 12px; }
.card { padding: 14px; border-radius: 10px; background: #fff; }
.top { display: flex; flex-wrap: wrap; gap: 6px; align-items: center; margin-bottom: 8px; }
.time, .nums { display: flex; justify-content: space-between; color: #909399; font-size: 12px; margin-bottom: 6px; }
.ops { display: flex; justify-content: flex-end; gap: 8px; }
.pager { margin-top: 16px; }
@media (max-width: 1100px) { .grid { grid-template-columns: repeat(2, minmax(0, 1fr)); } }
@media (max-width: 640px) { .grid { grid-template-columns: minmax(0, 1fr); } }
</style>
