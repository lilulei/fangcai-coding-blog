<template>
  <CommunityShell :loading="loading" :error="error" plain @retry="load()">
    <div v-if="data" class="sheet">
      <router-link :to="backTo" class="back">← 返回</router-link>
      <div class="head">
        <div class="head-top">
          <div>
            <h1>积分明细</h1>
            <p>每日一练、兑换奖励与使用的记录。</p>
          </div>
          <div class="balance">
            <span>当前余额</span>
            <strong>{{ kind === 2 ? data.aiBalance : data.balance }}</strong>
            <small>{{ kind === 2 ? 'AI 积分' : '普通积分' }}</small>
          </div>
        </div>
        <div class="tabs">
          <button type="button" :class="{active: kind === 1}" @click="setKind(1)"><span>普通积分</span><b>{{ data.balance }}</b></button>
          <button type="button" :class="{active: kind === 2}" @click="setKind(2)"><span>AI 积分</span><b>{{ data.aiBalance }}</b></button>
        </div>
      </div>
      <section class="records">
        <h2>变动记录 <span>{{ records.total }} 条</span></h2>
        <el-empty v-if="!records.records.length" description="暂无积分记录"/>
        <article v-for="r in records.records" :key="r.id" class="row" data-test="points-record">
          <i :class="{minus: r.points < 0}"/>
          <div>
            <b>{{ r.ruleName }}</b>
            <small>{{ (r.time || '').slice(0, 16) }} · {{ r.remark || '积分变动' }}</small>
            <small>变动后余额 {{ r.balanceAfter }} 积分</small>
          </div>
          <em :class="{minus: r.points < 0}">{{ r.points < 0 ? r.points : `+${r.points}` }}</em>
        </article>
        <el-pagination v-if="records.total > PAGE_SIZE" layout="prev, pager, next"
                       :current-page="page" :page-size="PAGE_SIZE" :total="records.total" @current-change="go"/>
      </section>
    </div>
  </CommunityShell>
</template>

<script setup>
import {computed, ref, watch} from 'vue'
import {useRoute, useRouter} from 'vue-router'
import communityApi from '@/api/communityApi.js'
import CommunityShell from './CommunityShell.vue'
import {useAuthReload, useLoader} from './useCommunity.js'

const PAGE_SIZE = 10
const route = useRoute()
const router = useRouter()
const page = ref(1)
const kind = computed(() => route.query.type === 'ai' ? 2 : 1)
const backTo = computed(() => kind.value === 2 ? '/ai-chat' : '/user-profile')
const {data, loading, error, load} = useLoader(async () => {
  const [wallet, records] = await Promise.all([
    communityApi.points(),
    communityApi.pointsRecords({kind: kind.value, page: page.value, pageSize: PAGE_SIZE}),
  ])
  return {...wallet, recordsPage: records}
})
const records = computed(() => data.value?.recordsPage || {records: [], total: 0})
useAuthReload(() => {
  page.value = 1
  load()
})
watch(kind, () => {
  page.value = 1
  load({keep: true})
})
const setKind = (k) => router.replace({query: {type: k === 2 ? 'ai' : 'normal'}})
const go = (p) => {
  page.value = p
  load({keep: true})
}
</script>

<style scoped>
.sheet { max-width: 760px; margin: 0 auto; }
.back { color: #606266; text-decoration: none; font-size: 14px; }
.head { margin: 12px 0 16px; background: #fff; border-radius: 12px; padding: 20px 24px; }
.head-top { display: flex; justify-content: space-between; gap: 16px; }
.head h1 { margin: 0 0 6px; font-size: 22px; }
.head p { margin: 0; color: #8492a6; font-size: 13px; }
.balance { text-align: right; }
.balance span, .balance small { display: block; color: #8492a6; font-size: 12px; }
.balance strong { font-size: 32px; color: #16a34a; }
.tabs { display: flex; gap: 8px; margin-top: 16px; }
.tabs button { display: flex; flex: 1; justify-content: space-between; align-items: center; padding: 10px 14px; border: 0; border-radius: 8px; background: #f7f8fa; cursor: pointer; }
.tabs button.active { background: #f3faf4; color: #16a34a; }
.records { background: #fff; border-radius: 12px; padding: 16px 20px 24px; }
.records h2 { margin: 0 0 12px; font-size: 16px; }
.records h2 span { color: #8492a6; font-weight: 400; font-size: 13px; }
.row { display: grid; grid-template-columns: 10px 1fr auto; gap: 12px; align-items: start; padding: 14px 0; border-bottom: 1px solid #f0f2f5; }
.row i { width: 8px; height: 8px; margin-top: 6px; border-radius: 50%; background: #67c23a; }
.row i.minus { background: #e6a23c; }
.row b, .row small { display: block; }
.row small { color: #8492a6; font-size: 12px; margin-top: 4px; }
.row em { font-style: normal; color: #16a34a; font-weight: 700; }
.row em.minus { color: #e6a23c; }
</style>
