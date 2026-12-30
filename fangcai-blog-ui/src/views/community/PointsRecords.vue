<template>
  <CommunityShell :loading="loading" :error="error" back="/normal-points" @retry="load()">
    <div v-if="data" class="bc-panel">
      <div class="bc-head">
        <h2>积分记录 <span class="bc-muted">共 {{ data.total }} 条</span></h2>
        <div class="bc-actions">
          <el-select v-model="rule" class="cm-filter" aria-label="积分类型" @change="go(1)">
            <el-option label="全部类型" value="all"/>
            <el-option v-for="(name, k) in POINT_RULES" :key="k" :label="name" :value="k"/>
          </el-select>
          <el-button @click="$router.push('/normal-points')">返回我的积分</el-button>
        </div>
      </div>
      <el-empty v-if="!data.records.length" description="暂无积分记录">
        <el-button type="primary" @click="$router.push('/normal-points')">去赚积分</el-button>
      </el-empty>
      <div v-for="r in data.records" :key="r.id" class="cm-row" data-test="points-record">
        <div class="cm-main">
          <span class="cm-title">{{ r.ruleName }}</span>
          <span class="bc-muted">{{ r.remark }}</span>
          <span class="bc-muted">{{ r.time }}</span>
        </div>
        <span :class="['cm-plus amount', {minus: r.points < 0}]">{{ r.points < 0 ? r.points : `+${r.points}` }}</span>
      </div>
      <el-pagination v-if="data.total > PAGE_SIZE" class="cm-pager" layout="prev, pager, next"
                     :current-page="page" :page-size="PAGE_SIZE" :total="data.total" @current-change="go"/>
    </div>
  </CommunityShell>
</template>

<script setup>
import {ref} from 'vue'
import communityApi from '@/api/communityApi.js'
import CommunityShell from './CommunityShell.vue'
import {POINT_RULES, useAuthReload, useLoader} from './useCommunity.js'

const PAGE_SIZE = 10
const page = ref(1)
const rule = ref('all')
const {data, loading, error, load} = useLoader(() => communityApi.pointsRecords({
  rule: rule.value === 'all' ? undefined : rule.value, page: page.value, pageSize: PAGE_SIZE,
}))
useAuthReload(() => {
  page.value = 1
  load()
})
const go = (p) => {
  page.value = p
  load({keep: true})
}
</script>

<style scoped>
.amount {
  font-size: 18px;
}
</style>
