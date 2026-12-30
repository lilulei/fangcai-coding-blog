<template>
  <BootcampShell :loading="loading" :error="error" @retry="load()">
    <div v-if="data" class="feed">
      <div class="main">
        <el-button size="small" @click="$router.push(`/bootcamp/${campId}`)">返回训练营</el-button>
        <div class="tabs">
          <button type="button" :class="{on: !mine}" @click="setMine(false)">全部动态</button>
          <button type="button" :class="{on: mine}" @click="setMine(true)">我的动态</button>
        </div>
        <article v-for="item in data.items" :key="item.id" class="card" data-test="punch-item">
          <div class="who">
            <el-avatar :size="36">{{ item.avatarStr }}</el-avatar>
            <div>
              <b>{{ item.nickName }}</b>
              <small>{{ shortTime(item.time || item.punchDate) }}</small>
            </div>
            <el-button size="small" text type="primary" @click="share(item)">分享</el-button>
          </div>
          <p>{{ item.summary || item.note || '完成了一次学习打卡' }}</p>
          <div v-if="item.cardTitle" class="card-block">
            <div class="card-head">
              <b>{{ item.cardTitle }}</b>
              <span>{{ item.punchDate }}</span>
            </div>
            <div class="meta">
              <span>{{ item.bootcampTitle }}</span>
              <span v-if="item.difficulty">难度：{{ item.difficulty }}</span>
            </div>
            <div class="stats">
              <div><strong>{{ item.firstAccuracy == null ? '—' : item.firstAccuracy + '%' }}</strong><span>首次正确率</span></div>
              <div><strong>{{ item.firstScore || '—' }}</strong><span>首次得分</span></div>
              <div><strong>{{ minutes(item.studySeconds) }}</strong><span>学习时长</span></div>
              <div><strong>{{ item.practiceCount || 0 }}次</strong><span>练习次数</span></div>
            </div>
          </div>
          <div class="foot">
            <span>0 条评论</span>
            <el-button size="small" type="primary" plain @click="comment(item)">查看评论</el-button>
          </div>
        </article>
        <el-empty v-if="!data.items.length" description="还没有打卡动态"/>
        <div class="punch-box">
          <el-input v-model="note" type="textarea" :rows="2" maxlength="200" placeholder="写一句今天的学习心得（选填）"/>
          <el-button type="warning" :loading="punching" @click="punch">提交今日打卡</el-button>
        </div>
      </div>
      <aside class="side">
        <section>
          <h3>打卡排行榜</h3>
          <div v-for="(r, i) in data.ranking" :key="r.userId" class="rank">
            <i :class="'n' + (i + 1)">{{ i + 1 }}</i>
            <el-avatar :size="28">{{ r.avatarStr }}</el-avatar>
            <span>{{ r.nickName }}</span>
            <b>{{ r.times }}次</b>
          </div>
          <p v-if="!data.ranking.length" class="muted">暂无排行</p>
        </section>
        <section>
          <h3>我的学习</h3>
          <div class="mine"><b>{{ data.mine?.learned || 0 }}</b><span>完成卡片</span></div>
          <div class="mine"><b>{{ data.mine?.percent || 0 }}%</b><span>学习进度</span></div>
          <div class="mine"><b>{{ hours(data.mine?.studySeconds) }}</b><span>总时长</span></div>
        </section>
        <section>
          <h3>学习提醒</h3>
          <p class="muted">{{ todayHint }}</p>
        </section>
      </aside>
    </div>
  </BootcampShell>
</template>

<script setup>
import {computed, ref} from 'vue'
import {useRoute, useRouter} from 'vue-router'
import {ElMessage} from 'element-plus'
import bootcampApi from '@/api/bootcampApi.js'
import BootcampShell from './BootcampShell.vue'
import {isValidId, useLoader, useReload} from './useBootcamp.js'
import {shortTime} from '@/views/community/useCommunity.js'

const route = useRoute()
const router = useRouter()
const mine = ref(route.query.mine === '1')
const note = ref('')
const punching = ref(false)
const campId = computed(() => route.query.campId || route.query.bootcampId)

const {data, loading, error, load} = useLoader(async () => {
  const list = await bootcampApi.list()
  const id = isValidId(campId.value) ? Number(campId.value)
      : list.filter(c => c.joined).sort((a, b) => String(b.lastActiveTime || '').localeCompare(String(a.lastActiveTime || '')))[0]?.id
  if (!id) throw new Error('还没有加入训练营')
  if (!campId.value) router.replace({query: {campId: id, mine: mine.value ? '1' : undefined}})
  const [feed, today] = await Promise.all([bootcampApi.punchFeed(id, mine.value), bootcampApi.todayCards(id)])
  return {...feed, today}
})
const todayHint = computed(() => {
  const n = data.value?.today?.length || 0
  return n ? `今日还有 ${n} 张学习卡片，学完后可以打卡。` : '今日暂无学习卡片，可继续复习已学内容。'
})
const userStore = useReload(load, () => [route.query.campId, route.query.mine])

const setMine = (v) => {
  mine.value = v
  router.replace({query: {campId: campId.value, mine: v ? '1' : undefined}})
}
const minutes = (s) => s ? `${(s / 60).toFixed(1)}分钟` : '—'
const hours = (s) => s ? `${(s / 3600).toFixed(1)}h` : '0h'
const share = async (item) => {
  try {
    await navigator.clipboard.writeText(`${location.origin}/learn-community?campId=${campId.value}`)
    ElMessage.success('动态链接已复制')
  } catch (e) {
    ElMessage.info(item.cardTitle || '打卡动态')
  }
}
const comment = (item) => {
  if (item.learnCardId) router.push(`/learn-card/${item.learnCardId}`)
  else ElMessage.info('这条动态暂无评论')
}
const punch = async () => {
  punching.value = true
  try {
    await bootcampApi.punch(Number(campId.value), note.value.trim())
    ElMessage.success('打卡成功')
    await load({keep: true})
  } catch (e) {
    // 拦截器已提示
  } finally {
    punching.value = false
  }
}
</script>

<style scoped>
.feed { display: grid; grid-template-columns: minmax(0, 1fr) 260px; gap: 16px; padding: 12px 0 32px; }
.tabs { display: flex; gap: 16px; margin: 12px 0; }
.tabs button { border: 0; background: none; cursor: pointer; color: #909399; }
.tabs button.on { color: #409eff; border-bottom: 2px solid #409eff; }
.card, .side section, .punch-box { margin-bottom: 12px; padding: 16px; border-radius: 10px; background: #fff; }
.who { display: flex; align-items: center; gap: 10px; }
.who small { display: block; color: #909399; }
.who .el-button { margin-left: auto; }
.card-block { margin-top: 10px; padding: 14px; border-radius: 10px; background: linear-gradient(135deg, #6d5efc, #8b5cf6); color: #fff; }
.card-head, .meta, .stats, .foot { display: flex; justify-content: space-between; gap: 8px; }
.stats { margin-top: 12px; }
.stats div, .mine { text-align: center; }
.stats span, .mine span { display: block; font-size: 12px; opacity: .85; }
.rank { display: flex; align-items: center; gap: 8px; padding: 8px 0; }
.rank b { margin-left: auto; }
.rank i { width: 20px; font-style: normal; font-weight: 700; }
.n1 { color: #f5a623; } .n2 { color: #f08c2e; } .n3 { color: #e6c200; }
.muted { color: #909399; font-size: 13px; }
.punch-box { display: flex; flex-direction: column; gap: 8px; }
.side h3 { margin: 0 0 10px; font-size: 15px; }
@media (max-width: 900px) { .feed { grid-template-columns: minmax(0, 1fr); } }
</style>
