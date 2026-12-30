<template>
  <BootcampShell :loading="loading" :error="error" @retry="start()">
    <div v-if="data" class="wrap">
      <div v-if="!data.camps.length" class="bc-panel">
        <el-empty description="暂时没有可复习的训练营"/>
      </div>
      <template v-else>
        <router-link :to="`/bootcamp/${data.bootcampId}`" class="bc-back">← 返回 {{ data.bootcampTitle }}</router-link>
        <div class="bc-panel">
          <div class="bc-head">
            <h2>Anki 复习</h2>
            <el-select :model-value="data.bootcampId" class="picker" aria-label="选择训练营"
                       @change="id => router.replace({path: '/anki-review', query: {bootcampId: id}})">
              <el-option v-for="b in data.camps" :key="b.id" :label="b.title" :value="b.id"/>
            </el-select>
          </div>
          <div class="bc-stats stats">
            <div><strong data-test="remaining">{{ queue.length }}</strong><span>本轮剩余</span></div>
            <div><strong>{{ data.stats.dueCount }}</strong><span>待复习</span></div>
            <div><strong>{{ data.stats.newCount }}</strong><span>新卡片</span></div>
            <div><strong>{{ data.stats.reviewedToday }}</strong><span>今日已复习</span></div>
            <div><strong>{{ data.stats.masteredCount }}</strong><span>已掌握</span></div>
            <div><strong>{{ data.stats.total }}</strong><span>卡片总数</span></div>
          </div>
        </div>

        <section v-if="current" class="bc-panel flash">
          <el-tag :type="current.newCard ? 'primary' : 'warning'">{{ current.newCard ? '新卡片' : '复习' }}</el-tag>
          <h3 class="front">{{ current.front }}</h3>
          <template v-if="revealed">
            <div class="back">{{ current.back }}</div>
            <router-link v-if="current.learnCardId" :to="`/learn-card/${current.learnCardId}`" class="related">
              查看对应的知识卡片
            </router-link>
            <div class="ratings">
              <el-button v-for="(r, i) in ratings" :key="r.label" :type="r.type" :disabled="submitting"
                         @click="rate(i + 1)">
                <span class="rating">
                  <b>{{ r.label }}</b>
                  <small>{{ current.nextIntervals[i] ? `${current.nextIntervals[i]} 天后` : '稍后再看' }}</small>
                </span>
              </el-button>
            </div>
          </template>
          <el-button v-else type="primary" size="large" @click="revealed = true">显示答案</el-button>
        </section>

        <section v-else class="bc-panel">
          <el-empty :description="emptyText">
            <el-button v-if="data.stats.dueCount + data.stats.newCount > 0" type="primary" @click="start()">继续复习</el-button>
            <el-button @click="router.push(`/bootcamp/${data.bootcampId}`)">返回训练营</el-button>
          </el-empty>
        </section>
      </template>
    </div>
  </BootcampShell>
</template>

<script setup>
import {computed, ref} from 'vue'
import {useRoute, useRouter} from 'vue-router'
import {userContextStore} from '@/stores/UserContextStore.js'
import bootcampApi from '@/api/bootcampApi.js'
import BootcampShell from './BootcampShell.vue'
import {useStudyTimer} from './useStudyTimer.js'
import {isValidId, useLoader, useReload} from './useBootcamp.js'

const route = useRoute()
const router = useRouter()
const userStore = userContextStore()
const ratings = [
  {label: '忘记', type: 'danger'},
  {label: '困难', type: 'warning'},
  {label: '记得', type: 'success'},
  {label: '简单', type: 'info'},
]
const queue = ref([])
const revealed = ref(false)
const submitting = ref(false)
const reviewed = ref(0)

const {data, loading, error, load} = useLoader(async () => {
  const camps = await bootcampApi.list()
  let id = route.query.bootcampId
  if (id === undefined) {
    if (!camps.length) return {camps}
    // 默认进入最近学习的训练营
    const recent = camps.filter(c => c.joined).sort((a, b) => b.lastActiveTime.localeCompare(a.lastActiveTime))[0]
    id = (recent || camps[0]).id
  }
  if (!isValidId(id)) throw new Error('训练营不存在或未发布')
  return {camps, ...(await bootcampApi.ankiQueue(id))}
})

const start = async () => {
  if (!userStore.isLogin()) return
  await load()
  queue.value = [...(data.value?.cards || [])]
  revealed.value = false
  reviewed.value = 0
}
useReload(start, () => [route.query.bootcampId])

const current = computed(() => queue.value[0])
useStudyTimer(() => current.value && userStore.isLogin() ? data.value?.bootcampId : null)
const emptyText = computed(() => {
  if (!data.value.stats.total) return '该训练营暂无 Anki 卡片'
  if (data.value.stats.dueCount + data.value.stats.newCount > 0) return '本轮复习完成，还有卡片等待复习'
  return reviewed.value ? `复习完成！本轮共作答 ${reviewed.value} 次` : '今天的复习任务已全部完成'
})

const rate = async (rating) => {
  if (submitting.value) return
  submitting.value = true
  const target = data.value
  try {
    const res = await bootcampApi.review(current.value.id, rating)
    if (data.value !== target) return
    queue.value.shift()
    if (res.requeued) queue.value.push(res.requeued)
    revealed.value = false
    reviewed.value++
    const seq = reviewed.value
    bootcampApi.ankiStats(target.bootcampId).then(s => {
      if (seq === reviewed.value) target.stats = s
    }).catch(() => {})
  } catch (e) {
    // 卡片状态可能已变化，重新拉取队列
    if (data.value === target) await start()
  } finally {
    submitting.value = false
  }
}
</script>

<style scoped>
.wrap {
  max-width: 760px;
  margin: 0 auto;
}

.picker {
  width: 280px;
  max-width: 100%;
}

.stats {
  grid-template-columns: repeat(auto-fit, minmax(80px, 1fr));
}

.flash {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 20px;
  padding: 36px 24px;
  text-align: center;
}

.front {
  font-size: 22px;
  line-height: 1.6;
  white-space: pre-wrap;
  overflow-wrap: anywhere;
}

.back {
  width: 100%;
  padding-top: 20px;
  border-top: 1px dashed #dcdfe6;
  font-size: 17px;
  line-height: 1.8;
  white-space: pre-wrap;
  overflow-wrap: anywhere;
}

.related {
  color: #f07c16;
  font-size: 14px;
  text-decoration: none;
}

.ratings {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 10px;
  width: 100%;
}

.ratings .el-button {
  margin: 0;
  height: auto;
  padding: 10px 4px;
}

.rating {
  display: flex;
  flex-direction: column;
  gap: 6px;
}
</style>
