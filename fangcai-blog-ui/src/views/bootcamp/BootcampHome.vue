<template>
  <BootcampShell :loading="loading" :error="error" @retry="load()">
    <div v-if="data" class="columns ua-theme">
      <main>
        <div class="ua-top">
          <h1 :title="camp.summary">{{ camp.title }}</h1>
          <span v-if="hasExam" class="ua-pill" data-test="countdown"
                :title="`${camp.examName || '考试'} · ${camp.examDate}`">
            <template v-if="camp.examDaysLeft > 0">距离考试仅<b>{{ camp.examDaysLeft }}</b>天</template>
            <template v-else>{{ countdownText(camp.examDaysLeft) }}</template>
          </span>
          <div class="bc-actions extra">
            <el-button v-if="!camp.joined" type="primary" size="small" :loading="joining" @click="join">加入训练营</el-button>
            <el-button size="small" @click="router.push({path: '/poster', query: {type: 'bootcamp', id: camp.id}})">生成海报</el-button>
          </div>
        </div>

        <nav class="ua-tiles" aria-label="训练营入口">
          <router-link to="/bootcamps" class="ua-tile ua-orange">
            <b>切换训练营</b><small>返回训练营列表，切换考试科目</small>
          </router-link>
          <router-link :to="{path: '/anki-review', query: {bootcampId: camp.id}}" class="ua-tile ua-purple" data-test="anki-entry">
            <b>Anki复习</b><small>{{ ankiText }}</small>
          </router-link>
          <button type="button" class="ua-tile ua-green" @click="openPunch">
            <b>打卡记录</b><small>{{ punchText }}</small>
          </button>
        </nav>

        <section data-test="cards">
          <div class="toolbar">
            <div class="ua-filters" role="group" aria-label="学习状态">
              <el-button v-for="(name, k) in FILTERS" :key="k" size="small" :type="filter === k ? 'primary' : ''"
                         :aria-pressed="filter === k" @click="setFilter(k)">{{ name }}</el-button>
            </div>
            <el-input v-model="keyword" class="search" placeholder="搜索知识卡片..." aria-label="搜索知识卡片"
                      maxlength="100" clearable :prefix-icon="Search" @input="debouncedSearch"/>
            <div class="ua-filters views" role="group" aria-label="视图切换">
              <el-button v-for="(name, k) in VIEWS" :key="k" size="small" :type="view === k ? 'primary' : ''"
                         :aria-pressed="view === k" @click="view = k">{{ name }}</el-button>
            </div>
          </div>

          <div v-loading="cardsLoading" class="cards-body">
            <el-result v-if="cardsError" icon="warning" :sub-title="cardsError">
              <template #extra><el-button @click="loadCards()">重试</el-button></template>
            </el-result>
            <template v-else-if="cards">
              <template v-if="view === 'card'">
                <el-empty v-if="!cards.length" :image-size="80" :description="emptyText">
                  <el-button v-if="filter !== 'all' && camp.cardCount" @click="setFilter('all')">查看全部卡片</el-button>
                </el-empty>
                <div v-else class="ua-grid">
                  <router-link v-for="c in cards" :key="c.id" :to="`/learn-card/${c.id}`" class="ua-card"
                               :title="c.summary" data-test="learn-card">
                    <strong class="title">{{ c.title }}</strong>
                    <span v-if="c.planDate" class="date">{{ monthDay(c.planDate) }}</span>
                    <div class="meta">
                      <span class="cate">{{ c.category || '未归类' }}</span>
                      <span v-if="c.estMinutes" class="est">预计：{{ c.estMinutes }}分钟</span>
                    </div>
                    <div :class="['state', stateOf(c)]">
                      <span><i/>{{ STATES[stateOf(c)][0] }}</span>
                      <b>{{ STATES[stateOf(c)][1] }}</b>
                    </div>
                  </router-link>
                </div>
              </template>
              <template v-else>
                <el-empty v-if="!groups.length" :image-size="80"
                          :description="keyword.trim() || filter === 'learned' ? emptyText : '该训练营暂无教程内容'"/>
                <div v-for="g in groups" :key="g.id ?? 'other'" class="group">
                  <div class="bc-head group-head">
                    <h3>{{ g.title }}</h3>
                    <router-link v-if="g.id" :to="`/bootcamp/${camp.id}/tutorial/${g.id}`" class="read">阅读教程 →</router-link>
                  </div>
                  <router-link v-for="c in g.cards" :key="c.id" :to="`/learn-card/${c.id}`" class="row bc-link">
                    <span>{{ c.title }}</span>
                    <el-tag :type="STATES[stateOf(c)][2]" size="small">{{ STATES[stateOf(c)][0] }}</el-tag>
                  </router-link>
                  <div v-if="!g.cards.length" class="bc-muted">本节暂无符合条件的卡片</div>
                </div>
              </template>
            </template>
          </div>
        </section>
      </main>

      <aside class="side">
        <section data-test="today">
          <h2><el-icon color="#e8552d"><Calendar/></el-icon>今日卡片</h2>
          <div v-if="!data.today.length" class="today-empty">
            <el-icon :size="26"><EditPen/></el-icon>
            <b>今日暂无学习卡片</b>
            <span>可自行提前学习或复习</span>
          </div>
          <template v-else>
            <div class="bc-muted today-sum">已完成 {{ todayDone }} / {{ data.today.length }}</div>
            <router-link v-for="c in data.today" :key="c.id" :to="`/learn-card/${c.id}`" class="row bc-link">
              <span>{{ c.title }}</span>
              <el-tag :type="c.learned ? 'success' : 'warning'" size="small">{{ c.learned ? '已学完' : '去学习' }}</el-tag>
            </router-link>
          </template>
        </section>

        <section data-test="learn-stats">
          <h2><el-icon color="#409eff"><DataAnalysis/></el-icon>训练营学习统计</h2>
          <template v-if="data.learn">
            <div v-for="s in learnRows" :key="s.label" class="stat" :title="s.tip">
              <span>{{ s.label }}</span><span><strong>{{ s.value }}</strong><small>{{ s.unit }}</small></span>
            </div>
            <el-button class="full" :type="data.punch.punchedToday ? 'success' : 'primary'"
                       :plain="data.punch.punchedToday" @click="openPunch">
              {{ data.punch.punchedToday ? '今日已打卡' : '去打卡' }}
            </el-button>
          </template>
          <div v-else class="guest">
            <p class="bc-muted">共 {{ camp.cardCount }} 张卡片，登录后记录学习进度</p>
            <el-button size="small" @click="userStore.openLoginDialog()">登录查看</el-button>
          </div>
        </section>

        <section v-if="data.anki" data-test="anki-stats">
          <h2><el-icon color="#c2506a"><Collection/></el-icon>Anki统计</h2>
          <div v-for="s in ankiRows" :key="s.label" class="stat" :title="s.tip">
            <span>{{ s.label }}</span><span><strong>{{ s.value }}</strong><small>{{ s.unit }}</small></span>
          </div>
        </section>
        <p class="motto">每天进步一点，时间会给出答案</p>
      </aside>

      <el-dialog v-model="punchVisible" title="打卡记录" width="min(520px, 92vw)">
        <template v-if="data.punch">
          <div class="bc-stats bar">
            <div><strong>{{ data.punch.totalDays }}</strong><span>累计天数</span></div>
            <div><strong>{{ data.punch.currentStreak }}</strong><span>连续天数</span></div>
            <div><strong>{{ data.punch.longestStreak }}</strong><span>最长连续</span></div>
          </div>
          <el-input v-model="note" type="textarea" :rows="2" maxlength="200" show-word-limit
                    placeholder="写一句今天的学习心得（选填）" aria-label="打卡心得"/>
          <el-button class="full punch-btn" type="warning" :loading="punching" @click="punch">
            {{ data.punch.punchedToday ? '更新今日心得' : '今日打卡' }}
          </el-button>
          <el-empty v-if="!data.punch.records.length" :image-size="60" description="还没有打卡记录"/>
          <ul v-else class="records">
            <li v-for="r in data.punch.records" :key="r.punchDate">
              <strong>{{ r.punchDate }}</strong>
              <span :class="{'bc-muted': !r.note}">{{ r.note || '未填写心得' }}</span>
            </li>
          </ul>
        </template>
      </el-dialog>
    </div>
  </BootcampShell>
</template>

<script setup>
import {computed, onBeforeUnmount, ref} from 'vue'
import {useRoute, useRouter} from 'vue-router'
import {ElMessage} from 'element-plus'
import {Search} from '@element-plus/icons-vue'
import bootcampApi from '@/api/bootcampApi.js'
import BootcampShell from './BootcampShell.vue'
import {countdownText, isValidId, monthDay, useLoader, useReload} from './useBootcamp.js'
import '@/components/css/ui-align.css'

const FILTERS = {unlearned: '未学完', learned: '已学完', all: '全部'}
const VIEWS = {card: '卡片视图', tutorial: '教程视图'}
const STATES = {new: ['未开始', '开始学习', 'info'], doing: ['学习中', '继续学习', 'warning'], done: ['已学完', '去复习', 'success']}
const stateOf = (c) => c.learned ? 'done' : c.started ? 'doing' : 'new'

const route = useRoute()
const router = useRouter()
const filter = ref('unlearned')
const view = ref('card')
const keyword = ref('')
const joining = ref(false)
const punchVisible = ref(false)
const punching = ref(false)
const note = ref('')

const {data, loading, error, load} = useLoader(async () => {
  const id = route.params.id
  if (!isValidId(id)) throw new Error('训练营不存在或未发布')
  const camp = await bootcampApi.detail(id)
  const mine = (fn) => userStore.isLogin() ? fn(id) : null
  const [today, tutorial, learn, anki, punch] = await Promise.all([
    bootcampApi.todayCards(id), bootcampApi.tutorial(id),
    mine(bootcampApi.learnStats), mine(bootcampApi.ankiStats), mine(bootcampApi.punchStats),
  ])
  return {camp, today, tutorial, learn, anki, punch}
})

const {data: cards, loading: cardsLoading, error: cardsError, load: loadCards} = useLoader(() =>
    bootcampApi.cards(route.params.id, {filter: filter.value, keyword: keyword.value.trim()}))

const setFilter = (f) => {
  filter.value = f
  loadCards({keep: true})
}
let timer
const debouncedSearch = () => {
  clearTimeout(timer)
  timer = setTimeout(() => loadCards({keep: true}), 300)
}
onBeforeUnmount(() => clearTimeout(timer))

let lastId
const userStore = useReload(() => {
  clearTimeout(timer)
  punchVisible.value = false
  if (lastId !== route.params.id) {
    lastId = route.params.id
    filter.value = 'unlearned'
    keyword.value = ''
  }
  load()
  if (isValidId(route.params.id)) loadCards()
}, () => [route.params.id])

const camp = computed(() => data.value.camp)
const hasExam = computed(() => camp.value.examDaysLeft !== null && camp.value.examDaysLeft !== undefined)
const todayDone = computed(() => data.value.today.filter(c => c.learned).length)
const emptyText = computed(() => {
  if (keyword.value.trim()) return '没有找到匹配的知识卡片'
  if (!camp.value.cardCount) return '该训练营暂无知识卡片'
  if (filter.value === 'learned') return userStore.isLogin() ? '还没有学完的卡片' : '登录后查看已学完的卡片'
  return filter.value === 'unlearned' ? '太棒了，所有卡片都已学完' : '该训练营暂无知识卡片'
})

const ankiText = computed(() => {
  const a = data.value.anki
  if (!a) return '登录后开始间隔复习'
  if (!a.total) return '该训练营暂无 Anki 卡片'
  const left = a.dueCount + a.newCount
  return left ? `今日还有 ${left} 张卡片待复习` : '今日已复习完！明日记得继续哟！'
})
const punchText = computed(() => {
  const p = data.value.punch
  if (!p) return '登录后查看打卡历史记录'
  return p.punchedToday ? '查看您的打卡历史记录' : '今天还没打卡，点这里打卡'
})
const learnRows = computed(() => {
  const {learn: l, punch: p} = data.value
  return [
    {label: '总学习时长', value: Number((l.studySeconds / 3600).toFixed(1)), unit: '小时', tip: `共 ${Math.floor(l.studySeconds / 60)} 分钟`},
    {label: '完成知识卡片', value: l.learned, unit: '张', tip: `共 ${l.total} 张，完成 ${l.percent}%，今日学完 ${l.learnedToday} 张`},
    {label: '累计打卡', value: p.totalDays, unit: '天', tip: `连续 ${p.currentStreak} 天，最长连续 ${p.longestStreak} 天`},
  ]
})
const ankiRows = computed(() => {
  const a = data.value.anki
  return [
    {label: '已学习Anki卡片', value: a.learnedCount, unit: '张', tip: `今日已复习 ${a.reviewedToday} 张`},
    {label: '已掌握Anki卡片', value: a.masteredCount, unit: '张'},
    {label: 'Anki卡片掌握率', value: a.masteryRate, unit: '%', tip: '已掌握 / 已学习'},
    {label: 'Anki卡片学习进度', value: a.progressRate, unit: '%', tip: `已学习 / 总数（共 ${a.total} 张）`},
  ]
})

const groups = computed(() => {
  const list = cards.value || []
  // 默认筛选下仍保留没有卡片的教程章节，保证教程入口可达
  const keepEmpty = filter.value !== 'learned' && !keyword.value.trim()
  const result = data.value.tutorial.articles
      .map(a => ({...a, cards: list.filter(c => c.articleId === a.id)}))
      .filter(g => g.cards.length || keepEmpty)
  const others = list.filter(c => !c.articleId)
  if (others.length) result.push({id: null, title: '未关联教程的卡片', cards: others})
  return result
})

const join = async () => {
  if (!userStore.isLogin()) return userStore.openLoginDialog()
  joining.value = true
  try {
    await bootcampApi.join(camp.value.id)
    ElMessage.success('已加入训练营')
    await load({keep: true})
  } catch (e) {
    // 拦截器已提示
  } finally {
    joining.value = false
  }
}

const openPunch = () => {
  if (!userStore.isLogin() || !data.value.punch) return userStore.openLoginDialog()
  note.value = data.value.punch.punchedToday ? data.value.punch.records[0].note : ''
  punchVisible.value = true
}

const punch = async () => {
  punching.value = true
  const target = data.value
  try {
    const updated = target.punch.punchedToday
    target.punch = await bootcampApi.punch(target.camp.id, note.value.trim())
    target.camp.joined = true
    ElMessage.success(updated ? '心得已更新' : '打卡成功')
  } catch (e) {
    // 拦截器已提示
  } finally {
    punching.value = false
  }
}
</script>

<style scoped>
.columns {
  display: grid;
  grid-template-columns: minmax(0, 1fr) 250px;
  gap: 28px;
  align-items: start;
}

h1 {
  margin: 0;
  font-size: 18px;
}

.extra {
  margin-left: auto;
}

.toolbar {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 10px;
  margin-bottom: 20px;
}

.search {
  width: 180px;
  max-width: 100%;
}

.views {
  margin-left: auto;
}

.cards-body {
  min-height: 160px;
}

.title {
  min-height: 40px;
  margin-bottom: 8px;
  font-size: 14px;
  line-height: 20px;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

.date {
  align-self: flex-start;
  padding: 2px 7px;
  border-radius: 4px;
  background: #ecf5ff;
  color: #409eff;
  font-size: 12px;
}

.meta {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 8px;
  margin: 14px 0 20px;
  font-size: 12px;
}

.est {
  padding: 1px 6px;
  border: 1px solid #e9e9eb;
  border-radius: 4px;
  background: #f4f4f5;
  color: #909399;
  font-size: 11px;
}

.state {
  display: flex;
  justify-content: space-between;
  margin-top: auto;
  font-size: 12px;
}

.state i {
  display: inline-block;
  width: 7px;
  height: 7px;
  margin-right: 10px;
  border-radius: 50%;
  background: #909399;
}

.state b { color: #409eff; }
.state.doing i { background: #409eff; }
.state.doing b { color: #f59a23; }
.state.done i { background: #67c23a; }
.state.done b { color: #67c23a; }

.row {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 10px;
  padding: 10px 4px;
  border-top: 1px solid #f0f2f5;
  font-size: 14px;
  text-align: left;
}

.group {
  padding: 16px;
  margin-bottom: 12px;
  border-radius: 10px;
  background: #fff;
}

.group-head {
  margin-bottom: 10px;
}

.group-head h3 {
  margin: 0;
  font-size: 15px;
}

.read {
  color: #409eff;
  font-size: 14px;
  text-decoration: none;
}

.side {
  padding: 8px 20px 20px;
  border: 1px solid #e4e7ed;
  border-radius: 10px;
  background: #fff;
  text-align: center;
}

.side h2 {
  display: flex;
  justify-content: center;
  align-items: center;
  gap: 4px;
  margin: 24px 0 16px;
  font-size: 14px;
  color: #303133;
}

.side .row {
  font-size: 13px;
}

.today-empty {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 14px;
  padding: 22px 8px 26px;
  border: 1px solid #e4e7ed;
  border-radius: 8px;
  font-size: 12px;
}

.today-empty span {
  color: #a8abb2;
}

.today-sum {
  margin-bottom: 8px;
}

.stat {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 4px;
  margin-bottom: 14px;
  padding: 9px 8px;
  border-left: 3px solid #409eff;
  border-radius: 8px;
  background: #f5f7fa;
  color: #606266;
  font-size: 12px;
  white-space: nowrap;
}

.stat strong {
  color: #409eff;
  font-size: 17px;
}

.stat small {
  margin-left: 3px;
  color: #a8abb2;
}

.motto {
  margin: 26px 0 0;
  color: #a8abb2;
  font-size: 12px;
  font-style: italic;
}

.bar {
  margin-bottom: 16px;
}

.full {
  width: 100%;
}

.punch-btn {
  margin: 12px 0;
}

.records {
  list-style: none;
  margin: 0;
  padding: 0;
  max-height: 300px;
  overflow-y: auto;
}

.records li {
  display: flex;
  gap: 14px;
  padding: 10px 0;
  border-top: 1px solid #f0f2f5;
  overflow-wrap: anywhere;
}

.records strong {
  flex-shrink: 0;
}

@media (max-width: 900px) {
  .columns {
    grid-template-columns: minmax(0, 1fr);
  }

  .views {
    margin-left: 0;
  }

  .title {
    min-height: 0;
  }
}
</style>
