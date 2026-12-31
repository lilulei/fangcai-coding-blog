<template>
  <BootcampShell :loading="loading" :error="error" @retry="start()">
    <div v-if="denied" class="wrap">
      <el-dialog v-model="denied" title="提示" width="min(420px, 92vw)" :show-close="false">
        <p>Anki卡片需通过指定渠道开通，若有需要可联系站点管理员</p>
        <template #footer>
          <el-button type="primary" @click="router.push(backPath)">确定</el-button>
        </template>
      </el-dialog>
    </div>
    <div v-else-if="data" class="wrap">
      <div v-if="!data.camps.length" class="bc-panel">
        <el-empty description="暂时没有可复习的训练营"/>
      </div>
      <template v-else>
        <router-link :to="backPath" class="bc-back">← 返回 {{ data.bootcampTitle }}</router-link>
        <div class="bc-panel">
          <div class="bc-head">
            <h2>间隔复习</h2>
            <el-select :model-value="data.bootcampId" class="picker" aria-label="选择训练营"
                       @change="id => router.replace({path: '/anki-review', query: {bootcampId: id, examSubject: route.query.examSubject}})">
              <el-option v-for="b in data.camps" :key="b.id" :label="b.title" :value="b.id"/>
            </el-select>
            <el-select :model-value="route.query.examSubject || ''" class="picker" clearable placeholder="全部科目"
                       aria-label="考试科目" data-test="anki-subject"
                       @change="name => router.replace({path: '/anki-review', query: {bootcampId: data.bootcampId, examSubject: name || undefined}})">
              <el-option v-for="name in EXAM_SUBJECTS" :key="name" :label="name" :value="name"/>
            </el-select>
          </div>
          <p class="lead">先看正面回忆，再翻开答案，按记忆程度安排下次出现时间。</p>
          <div class="bc-stats stats">
            <div><strong data-test="remaining">{{ queue.length }}</strong><span>本轮剩余</span></div>
            <div><strong>{{ data.learningDue || 0 }}</strong><span>学习中</span></div>
            <div><strong>{{ data.reviewDue || data.stats.dueCount }}</strong><span>待复习</span></div>
            <div><strong>{{ data.newRemaining ?? data.stats.newCount }}</strong><span>新卡剩余</span></div>
            <div><strong>{{ data.stats.reviewedToday }}</strong><span>今日已复习</span></div>
            <div><strong>{{ data.stats.masteredCount }}</strong><span>已掌握</span></div>
            <div><strong>{{ data.stats.masteryRate }}%</strong><span>掌握率</span></div>
          </div>
          <p class="limits bc-muted">今日额度：新卡剩余 {{ data.newRemaining ?? '—' }} / {{ data.newLimit ?? '—' }}，
            复习剩余 {{ data.reviewRemaining ?? '—' }} / {{ data.reviewLimit ?? '—' }}</p>
        </div>

        <section v-if="current" class="bc-panel flash">
          <div class="tags">
            <el-tag :type="queueTag.type">{{ queueTag.label }}</el-tag>
            <span class="bc-muted">{{ reviewed + 1 }} / {{ reviewed + queue.length }}</span>
          </div>
          <small class="side-label">正面</small>
          <h3 class="front">{{ current.front }}</h3>
          <template v-if="revealed">
            <small class="side-label">背面</small>
            <div class="back">{{ current.back }}</div>
            <router-link v-if="current.learnCardId" :to="`/learn-card/${current.learnCardId}?campId=${data.bootcampId}`" class="related">
              查看对应的知识卡片
            </router-link>
            <div class="ratings">
              <el-button v-for="(r, i) in ratings" :key="r.label" :type="r.type" :disabled="submitting"
                         @click="rate(i + 1)">
                <span class="rating">
                  <b>{{ r.label }}</b>
                  <small>{{ intervalText(current.nextIntervals[i]) }}</small>
                </span>
              </el-button>
            </div>
          </template>
          <el-button v-else type="primary" size="large" @click="revealed = true">显示答案</el-button>
        </section>

        <section v-else class="bc-panel">
          <el-empty :description="emptyText">
            <el-button v-if="canContinue" type="primary" @click="start()">继续复习</el-button>
            <el-button @click="router.push(backPath)">返回训练营</el-button>
          </el-empty>
        </section>
      </template>
    </div>
  </BootcampShell>
</template>

<script setup>
import {computed, onBeforeUnmount, onMounted, ref} from 'vue'
import {useRoute, useRouter} from 'vue-router'
import {userContextStore} from '@/stores/UserContextStore.js'
import bootcampApi from '@/api/bootcampApi.js'
import BootcampShell from './BootcampShell.vue'
import {useStudyTimer} from './useStudyTimer.js'
import {isValidId, useLoader, useReload} from './useBootcamp.js'
import {EXAM_SUBJECTS} from '@/constants/examSubjects.js'

const route = useRoute()
const router = useRouter()
const userStore = userContextStore()
const ratings = [
  {label: '重来', type: 'danger'},
  {label: '困难', type: 'warning'},
  {label: '良好', type: 'success'},
  {label: '简单', type: 'info'},
]
const queue = ref([])
const revealed = ref(false)
const submitting = ref(false)
const reviewed = ref(0)
const denied = ref(false)

const {data, loading, error, load} = useLoader(async () => {
  denied.value = false
  const camps = await bootcampApi.list()
  let id = route.query.bootcampId
  if (id === undefined) {
    if (!camps.length) return {camps}
    const recent = camps.filter(c => c.joined).sort((a, b) => String(b.lastActiveTime || '').localeCompare(String(a.lastActiveTime || '')))[0]
    id = (recent || camps[0]).id
  }
  if (!isValidId(id)) throw new Error('训练营不存在或未发布')
  const camp = camps.find(c => String(c.id) === String(id))
  if (camp && camp.ankiAllowed === false) {
    denied.value = true
    return {camps, bootcampId: Number(id), bootcampTitle: camp.title, stats: {dueCount: 0, newCount: 0, reviewedToday: 0, masteredCount: 0, masteryRate: 0, total: 0}, cards: []}
  }
  const learnCardId = isValidId(route.query.learnCardId) ? Number(route.query.learnCardId) : undefined
  try {
    const examSubject = typeof route.query.examSubject === 'string' ? route.query.examSubject : ''
    return {camps, ...(await bootcampApi.ankiQueue(id, {
      ...(learnCardId ? {learnCardId} : {}),
      ...(examSubject ? {examSubject} : {}),
    }))}
  } catch (e) {
    if (String(e?.message || '').includes('指定渠道')) {
      denied.value = true
      return {camps, bootcampId: Number(id), bootcampTitle: camp?.title || '', stats: {dueCount: 0, newCount: 0, reviewedToday: 0, masteredCount: 0, masteryRate: 0, total: 0}, cards: []}
    }
    throw e
  }
})

const start = async () => {
  if (!userStore.isLogin()) return
  await load()
  queue.value = [...(data.value?.cards || [])]
  revealed.value = false
  reviewed.value = 0
}
useReload(start, () => [route.query.bootcampId, route.query.learnCardId, route.query.examSubject])

const current = computed(() => queue.value[0])
const backPath = computed(() => data.value?.bootcampId ? `/bootcamp/${data.value.bootcampId}` : '/bootcamps?forceList=1')
const queueTag = computed(() => {
  const q = current.value?.queue
  if (q === 'learning') return {label: '学习中', type: 'warning'}
  if (q === 'review') return {label: '复习', type: 'success'}
  return {label: '新卡片', type: 'primary'}
})
useStudyTimer(() => current.value && userStore.isLogin() ? data.value?.bootcampId : null)
const canContinue = computed(() => (data.value?.cards || []).length > 0)
const emptyText = computed(() => {
  if (!data.value.stats.total) return '该训练营暂无 Anki 卡片'
  if (canContinue.value) return '本轮复习完成，还有卡片等待复习'
  return reviewed.value ? `复习完成！本轮共作答 ${reviewed.value} 次` : '今天的复习任务已全部完成'
})
const intervalText = (days) => !days ? '今天再看' : `${days} 天后`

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
    bootcampApi.ankiQueue(target.bootcampId).then(q => {
      if (seq !== reviewed.value) return
      target.stats = q.stats
      target.learningDue = q.learningDue
      target.reviewDue = q.reviewDue
      target.newRemaining = q.newRemaining
      target.reviewRemaining = q.reviewRemaining
      target.newLimit = q.newLimit
      target.reviewLimit = q.reviewLimit
    }).catch(() => {})
  } catch (e) {
    if (data.value === target) await start()
  } finally {
    submitting.value = false
  }
}

const onKey = (e) => {
  if (!current.value) return
  if (e.code === 'Space') {
    e.preventDefault()
    if (!revealed.value) revealed.value = true
  }
  if (revealed.value && ['1', '2', '3', '4'].includes(e.key)) rate(Number(e.key))
}
onMounted(() => window.addEventListener('keydown', onKey))
onBeforeUnmount(() => window.removeEventListener('keydown', onKey))
</script>

<style scoped>
.wrap { max-width: 760px; margin: 0 auto; }
.picker { width: 280px; max-width: 100%; }
.lead, .limits { margin: 0 0 12px; font-size: 13px; }
.stats { grid-template-columns: repeat(auto-fit, minmax(80px, 1fr)); }
.flash { display: flex; flex-direction: column; align-items: center; gap: 16px; padding: 36px 24px; text-align: center; }
.tags { display: flex; justify-content: space-between; width: 100%; }
.side-label { color: #909399; }
.front { font-size: 22px; line-height: 1.6; white-space: pre-wrap; overflow-wrap: anywhere; }
.back { width: 100%; padding-top: 20px; border-top: 1px dashed #dcdfe6; font-size: 17px; line-height: 1.8; white-space: pre-wrap; overflow-wrap: anywhere; }
.related { color: #f07c16; font-size: 14px; text-decoration: none; }
.ratings { display: grid; grid-template-columns: repeat(4, 1fr); gap: 10px; width: 100%; }
.ratings .el-button { margin: 0; height: auto; padding: 10px 4px; }
.rating { display: flex; flex-direction: column; gap: 6px; }
@media (max-width: 640px) { .ratings { grid-template-columns: repeat(2, 1fr); } }
</style>
