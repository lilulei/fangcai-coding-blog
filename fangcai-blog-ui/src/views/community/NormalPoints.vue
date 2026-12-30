<template>
  <CommunityShell :loading="loading" :error="error" @retry="load()">
    <template v-if="data">
      <section class="bc-panel hero">
        <div class="hero-main">
          <div class="label">累计积分</div>
          <div class="total" data-test="points-total">{{ data.total }}</div>
          <div class="level">{{ data.levelName }}</div>
          <template v-if="data.nextLevelPoints">
            <el-progress :percentage="percent(data.total, data.nextLevelPoints)" :show-text="false" color="#fff"/>
            <div class="label">再获得 {{ data.nextLevelPoints - data.total }} 积分升级</div>
          </template>
          <div v-else class="label">已达到最高等级</div>
        </div>
        <div class="hero-side">
          <div class="nums">
            <div><strong data-test="points-balance">{{ data.balance }}</strong><span>可用积分</span></div>
            <div><strong>{{ data.today }}</strong><span>今日获得</span></div>
            <div><strong>{{ data.checkinStreak }}</strong><span>连续签到（天）</span></div>
          </div>
          <el-button size="large" round :disabled="data.checkedIn || !checkinRule.points" :loading="signing" @click="checkin">
            {{ data.checkedIn ? '今日已签到' : checkinRule.points ? `签到领 ${checkinRule.points} 积分` : '签到暂未开放' }}
          </el-button>
        </div>
      </section>

      <section class="bc-panel">
        <div class="bc-head"><h2>赚取积分</h2><span class="bc-muted">完成任务后自动发放</span></div>
        <el-empty v-if="!tasks.length" :image-size="60" description="暂无开放的积分任务"/>
        <div v-for="r in tasks" :key="r.code" class="cm-row">
          <div class="cm-main">
            <span class="cm-title">{{ r.name }} <span class="cm-plus">+{{ r.points }}</span></span>
            <span class="bc-muted">{{ r.description }} · 今日 {{ r.todayCount }}/{{ r.dailyLimit }}</span>
          </div>
          <el-tag v-if="r.todayCount >= r.dailyLimit" type="success">今日已完成</el-tag>
          <el-button v-else @click="$router.push(TASK_LINKS[r.code])">去完成</el-button>
        </div>
      </section>

      <section class="bc-panel">
        <div class="bc-head">
          <h2>最近记录</h2>
          <router-link to="/points-records" class="more">全部积分记录 →</router-link>
        </div>
        <el-empty v-if="!data.recent.length" :image-size="60" description="暂无积分记录"/>
        <div v-for="r in data.recent" :key="r.id" class="cm-row">
          <div class="cm-main">
            <span class="cm-title">{{ r.ruleName }}</span>
            <span class="bc-muted">{{ r.remark }} · {{ shortTime(r.time) }}</span>
          </div>
          <span :class="['cm-plus', {minus: r.points < 0}]">{{ r.points < 0 ? r.points : `+${r.points}` }}</span>
        </div>
      </section>
    </template>
  </CommunityShell>
</template>

<script setup>
import {computed, ref} from 'vue'
import {ElMessage} from 'element-plus'
import communityApi from '@/api/communityApi.js'
import {refreshUnread} from '@/stores/unreadStore.js'
import CommunityShell from './CommunityShell.vue'
import {attempt, percent, shortTime, useAuthReload, useLoader} from './useCommunity.js'

const TASK_LINKS = {punch: '/bootcamps', learn_card: '/bootcamps', daily_practice: '/daily-practice', comment: '/'}
const signing = ref(false)
const {data, loading, error, load} = useLoader(() => communityApi.points())
useAuthReload(() => load())

const checkinRule = computed(() => data.value.rules.find(r => r.code === 'checkin'))
const tasks = computed(() => data.value.rules.filter(r => r.code !== 'checkin' && r.points > 0))

const checkin = async () => {
  signing.value = true
  await attempt(async () => ElMessage.success(`签到成功，积分 +${await communityApi.checkin()}`))
  refreshUnread()
  await load({keep: true})
  signing.value = false
}
</script>

<style scoped>
.hero {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  justify-content: space-between;
  gap: 24px;
  padding: 28px;
  border: none;
  color: #fff;
  background: linear-gradient(120deg, #f07c16, #f6a54a);
}

.hero-main {
  flex: 1 1 280px;
  max-width: 420px;
  display: flex;
  flex-direction: column;
  gap: 6px;
}

.hero :deep(.el-progress-bar__outer) {
  background: rgba(255, 255, 255, .3);
}

.label, .nums span {
  font-size: 13px;
  opacity: .92;
}

.total {
  font-size: 44px;
  font-weight: 700;
  line-height: 1.1;
}

.level {
  align-self: flex-start;
  margin-bottom: 6px;
  padding: 2px 10px;
  border-radius: 12px;
  background: rgba(255, 255, 255, .22);
  font-size: 13px;
}

.hero-side {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 16px;
}

.hero-side .el-button {
  color: #d96a0b;
  font-weight: 600;
}

.nums {
  display: flex;
  gap: 32px;
  text-align: center;
}

.nums strong {
  display: block;
  font-size: 24px;
}

.more {
  color: #f07c16;
  font-size: 14px;
  text-decoration: none;
}
</style>
