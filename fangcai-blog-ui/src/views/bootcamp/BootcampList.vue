<template>
  <BootcampShell :loading="loading" :error="error" @retry="load()">
    <div class="bc-panel bc-head">
      <div>
        <h2>训练营</h2>
        <span class="bc-muted">按计划学习知识卡片，用间隔复习巩固记忆</span>
      </div>
      <el-button @click="$router.push('/anki-review')">Anki 复习</el-button>
    </div>

    <div v-if="!data?.length" class="bc-panel">
      <el-empty description="暂时没有开放的训练营"/>
    </div>
    <div v-else class="list">
      <router-link v-for="b in data" :key="b.id" :to="`/bootcamp/${b.id}`" class="bc-panel item">
        <div class="bc-head">
          <h3>{{ b.title }}</h3>
          <el-tag v-if="b.joined" type="success">已加入</el-tag>
        </div>
        <p class="summary">{{ b.summary || '暂无简介' }}</p>
        <div class="meta bc-muted">
          <span>{{ b.cardCount }} 张知识卡片</span>
          <span>{{ b.memberCount }} 人在学</span>
          <span v-if="b.examDaysLeft !== null && b.examDaysLeft !== undefined">{{ countdownText(b.examDaysLeft) }}</span>
        </div>
        <div v-if="b.joined" class="progress">
          <span class="bc-muted">已学完 {{ b.learnedCount }} / {{ b.cardCount }}</span>
          <el-progress :percentage="percent(b.learnedCount, b.cardCount)"/>
        </div>
      </router-link>
    </div>
  </BootcampShell>
</template>

<script setup>
import bootcampApi from '@/api/bootcampApi.js'
import BootcampShell from './BootcampShell.vue'
import {countdownText, percent, useLoader, useReload} from './useBootcamp.js'

import {useRoute, useRouter} from 'vue-router'

const route = useRoute()
const router = useRouter()
const {data, loading, error, load} = useLoader(async () => {
  const list = await bootcampApi.list()
  // 从导航进入时直接回到最近学习的训练营
  if (route.query.resume) {
    const recent = list.filter(c => c.joined).sort((a, b) => b.lastActiveTime.localeCompare(a.lastActiveTime))[0]
    if (recent) {
      router.replace(`/bootcamp/${recent.id}`)
      return []
    }
  }
  return list
})
useReload(load)
</script>

<style scoped>
.list {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(min(340px, 100%), 1fr));
  gap: 16px;
}

.item {
  display: block;
  margin: 0;
  color: inherit;
  text-decoration: none;
  transition: border-color .2s;
}

.item:hover {
  border-color: #f07c16;
}

.summary {
  color: #606266;
  font-size: 14px;
  line-height: 1.7;
  min-height: 48px;
}

.meta {
  display: flex;
  flex-wrap: wrap;
  gap: 16px;
}

.progress {
  margin-top: 14px;
}
</style>
