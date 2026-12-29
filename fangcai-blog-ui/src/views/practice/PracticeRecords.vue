<template>
  <PracticeShell :loading="loading" :error="error" @retry="load()">
    <template v-if="data">
      <div class="bc-panel">
        <div class="bc-head">
          <h2>刷题记录</h2>
          <div class="bc-actions">
            <el-tag v-if="data.paperId" closable size="large" @close="router.replace('/paper/records')">
              仅看：{{ data.list.records[0]?.title || '指定试卷' }}
            </el-tag>
            <template v-else>
              <CatePicker :model-value="data.cateId" :cates="data.cates"
                          @update:model-value="id => router.replace(withCate('/paper/records', id))"/>
              <el-select v-model="mode" class="mode" aria-label="练习方式" @change="reload(1)">
                <el-option label="全部方式" :value="0"/>
                <el-option v-for="(name, key) in MODE_NAMES" :key="key" :label="name" :value="Number(key)"/>
              </el-select>
            </template>
          </div>
        </div>
        <div v-if="!data.paperId" class="bc-stats pr-stats">
          <div><strong data-test="record-count">{{ data.stats.recordCount }}</strong><span>练习次数</span></div>
          <div><strong>{{ data.stats.answeredCount }}</strong><span>累计作答</span></div>
          <div><strong>{{ accuracy(data.stats) }}</strong><span>正确率</span></div>
          <div><strong>{{ data.stats.pendingErrors }}</strong><span>待复习错题</span></div>
        </div>
      </div>

      <div class="bc-panel">
        <el-empty v-if="!data.list.records.length" description="暂无刷题记录">
          <el-button type="primary" @click="router.push(data.paperId ? `/paperDetail/${data.paperId}` : '/papers')">
            去刷题
          </el-button>
        </el-empty>
        <router-link v-for="r in data.list.records" :key="r.id" :to="`/paper/records/${r.id}`"
                     class="row" data-test="record-item">
          <div class="main">
            <div class="pr-title">{{ r.title }}</div>
            <div class="pr-meta bc-muted">
              <el-tag size="small" type="info">{{ MODE_NAMES[r.mode] }}</el-tag>
              <el-tag size="small" :type="r.status === 1 ? 'success' : 'warning'">
                {{ r.status === 1 ? '已完成' : '进行中' }}
              </el-tag>
              <span>{{ r.cateName || '全部科目' }}</span>
              <span>{{ r.lastActiveTime }}</span>
            </div>
          </div>
          <div class="score">
            <b>{{ accuracy(r) }}</b>
            <span class="bc-muted">已答 {{ r.answeredCount }}/{{ r.totalCount }} · 对 {{ r.correctCount }} 错 {{ r.wrongCount }}</span>
          </div>
        </router-link>
        <el-pagination v-if="data.list.total > PAGE_SIZE" class="pr-pager" layout="prev, pager, next"
                       :current-page="page" :page-size="PAGE_SIZE" :total="data.list.total"
                       @current-change="reload"/>
      </div>
    </template>
  </PracticeShell>
</template>

<script setup>
import {ref} from 'vue'
import {useRoute, useRouter} from 'vue-router'
import practiceApi from '@/api/practiceApi.js'
import PracticeShell from './PracticeShell.vue'
import CatePicker from './CatePicker.vue'
import {accuracy, MODE_NAMES, queryId, useAuthReload, useLoader, withCate} from './usePractice.js'

const PAGE_SIZE = 10
const route = useRoute()
const router = useRouter()
const mode = ref(0)
const page = ref(1)

const {data, loading, error, load} = useLoader(async () => {
  const cateId = queryId(route.query.cateId)
  const paperId = queryId(route.query.paperId, '试卷不存在')
  const [cates, stats, list] = await Promise.all([
    practiceApi.cates(),
    practiceApi.stats(cateId),
    practiceApi.records({cateId, paperId, mode: paperId ? undefined : mode.value || undefined,
      page: page.value, pageSize: PAGE_SIZE}),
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
</script>

<style scoped>
.mode {
  width: 130px;
}

.row {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  justify-content: space-between;
  gap: 10px 20px;
  padding: 16px 8px;
  border-bottom: 1px solid #ebeef5;
  color: inherit;
  text-decoration: none;
}

.row:hover {
  background: #fef8f2;
}

.main {
  display: flex;
  flex-direction: column;
  gap: 6px;
  min-width: 0;
}

.score {
  display: flex;
  flex-direction: column;
  align-items: flex-end;
}

.score b {
  font-size: 20px;
}
</style>
