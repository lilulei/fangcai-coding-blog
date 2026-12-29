<template>
  <StudioShell :loading="loading" :error="error" @retry="load()">
    <template v-if="data">
      <div class="st-stats">
        <div><strong>{{ data.stats.reviewed }}</strong><span>已批阅</span></div>
        <div><strong>{{ data.stats.avgScore ?? '—' }}</strong><span>平均分</span></div>
        <div><strong>{{ data.stats.bestScore ?? '—' }}</strong><span>最高分</span></div>
        <div><strong>{{ data.stats.submitted }}</strong><span>等待批阅</span></div>
      </div>
      <div class="bc-panel">
        <div class="bc-head"><h2>批阅记录</h2></div>
        <el-empty v-if="!data.list.records.length"
                  :description="data.stats.submitted ? '论文正在等待批阅，完成后会通过站内信通知你' : '还没有批阅记录，提交论文后可在这里查看结果'">
          <el-button type="primary" @click="$router.push('/thesis')">去我的论文</el-button>
        </el-empty>
        <div v-for="t in data.list.records" :key="t.id" class="cm-row" data-test="review-item">
          <div class="cm-main">
            <router-link :to="`/thesis/${t.id}`" class="cm-title bc-link">{{ t.title }}</router-link>
            <p class="cm-text">{{ t.reviewComment }}</p>
            <div class="cm-meta bc-muted">
              <span v-if="t.projectName">{{ t.projectName }}</span>
              <span>批阅于 {{ shortTime(t.reviewTime) }}</span>
            </div>
          </div>
          <span class="st-score">{{ t.score }}<small> / 100</small></span>
        </div>
        <el-pagination v-if="data.list.total > PAGE_SIZE" class="cm-pager" layout="prev, pager, next"
                       :current-page="page" :page-size="PAGE_SIZE" :total="data.list.total" @current-change="go"/>
      </div>
    </template>
  </StudioShell>
</template>

<script setup>
import {ref} from 'vue'
import {thesisApi} from '@/api/studioApi.js'
import StudioShell from './StudioShell.vue'
import {shortTime, useAuthReload, useLoader} from './useStudio.js'

const PAGE_SIZE = 10
const page = ref(1)
const {data, loading, error, load} = useLoader(async () => {
  const [stats, list] = await Promise.all([thesisApi.stats(), thesisApi.list({status: 2, page: page.value, pageSize: PAGE_SIZE})])
  return {stats, list}
})
useAuthReload(() => load())
const go = (p) => {
  page.value = p
  load({keep: true})
}
</script>
