<template>
  <BootcampShell :loading="loading" :error="error" @retry="load()">
    <template v-if="data">
      <section class="bc-panel hero">
        <div class="hero-main">
          <div class="bc-actions">
            <h1>{{ camp.title }}</h1>
            <el-tag v-if="camp.joined" type="success">已加入</el-tag>
          </div>
          <p class="hero-summary">{{ camp.summary || '暂无简介' }}</p>
          <div class="bc-actions">
            <el-button v-if="!camp.joined" type="primary" :loading="joining" @click="join">加入训练营</el-button>
            <el-dropdown trigger="click" @command="id => router.push(`/bootcamp/${id}`)">
              <el-button>切换训练营<el-icon class="el-icon--right"><ArrowDown/></el-icon></el-button>
              <template #dropdown>
                <el-dropdown-menu>
                  <el-dropdown-item v-for="b in data.all" :key="b.id" :command="b.id" :disabled="b.id === camp.id">
                    {{ b.title }}
                  </el-dropdown-item>
                </el-dropdown-menu>
              </template>
            </el-dropdown>
            <el-button @click="router.push({path: '/anki-review', query: {bootcampId: camp.id}})">Anki 复习</el-button>
            <el-button @click="openPunch">打卡记录</el-button>
            <el-button @click="router.push({path: '/poster', query: {type: 'bootcamp', id: camp.id}})">生成海报</el-button>
            <el-button v-if="data.tutorial.articles.length" @click="router.push(`/bootcamp/${camp.id}/tutorial`)">
              训练营教程
            </el-button>
          </div>
        </div>
        <div class="countdown" data-test="countdown">
          <div class="bc-muted">考试倒计时</div>
          <template v-if="hasExam">
            <div v-if="camp.examDaysLeft > 0" class="days"><strong>{{ camp.examDaysLeft }}</strong> 天</div>
            <div v-else class="days-text">{{ countdownText(camp.examDaysLeft) }}</div>
            <div class="bc-muted">{{ camp.examName || '考试' }} · {{ camp.examDate }}</div>
          </template>
          <div v-else class="days-text">暂未设置</div>
        </div>
      </section>

      <div class="columns">
        <main>
          <section class="bc-panel" data-test="today">
            <div class="bc-head">
              <h2>今日卡片</h2>
              <span class="bc-muted">已完成 {{ todayDone }} / {{ data.today.length }}</span>
            </div>
            <el-empty v-if="!data.today.length" :image-size="60"
                      :description="camp.cardCount ? '全部卡片都已学完，去 Anki 复习巩固一下吧' : '今天没有待学的卡片'"/>
            <router-link v-for="c in data.today" :key="c.id" :to="`/learn-card/${c.id}`" class="row bc-link">
              <span>{{ c.title }}</span>
              <el-tag :type="c.learned ? 'success' : 'warning'" size="small">{{ c.learned ? '已学完' : '去学习' }}</el-tag>
            </router-link>
          </section>

          <section class="bc-panel" data-test="cards">
            <div class="bc-head">
              <h2>知识卡片</h2>
              <el-radio-group v-model="view" aria-label="视图切换">
                <el-radio-button value="card">卡片视图</el-radio-button>
                <el-radio-button value="tutorial">教程视图</el-radio-button>
              </el-radio-group>
            </div>
            <div class="bc-head">
              <el-radio-group v-model="filter" aria-label="学习状态" @change="loadCards({keep: true})">
                <el-radio-button value="unlearned">未学完</el-radio-button>
                <el-radio-button value="learned">已学完</el-radio-button>
                <el-radio-button value="all">全部</el-radio-button>
              </el-radio-group>
              <el-input v-model="keyword" class="search" placeholder="搜索知识卡片" aria-label="搜索知识卡片"
                        maxlength="100" clearable :prefix-icon="Search" @input="debouncedSearch"/>
            </div>

            <div v-loading="cardsLoading" class="cards-body">
              <el-result v-if="cardsError" icon="warning" :sub-title="cardsError">
                <template #extra><el-button @click="loadCards()">重试</el-button></template>
              </el-result>
              <template v-else-if="cards">
                <template v-if="view === 'card'">
                  <el-empty v-if="!cards.length" :image-size="80" :description="emptyText"/>
                  <div v-else class="grid">
                    <router-link v-for="c in cards" :key="c.id" :to="`/learn-card/${c.id}`" class="card">
                      <strong>{{ c.title }}</strong>
                      <p>{{ c.summary || '暂无摘要' }}</p>
                      <el-tag :type="c.learned ? 'success' : 'info'" size="small">{{ c.learned ? '已学完' : '未学完' }}</el-tag>
                    </router-link>
                  </div>
                </template>
                <template v-else>
                  <el-empty v-if="!groups.length" :image-size="80"
                            :description="filtered ? emptyText : '该训练营暂无教程内容'"/>
                  <div v-for="g in groups" :key="g.id ?? 'other'" class="group">
                    <div class="bc-head group-head">
                      <h3>{{ g.title }}</h3>
                      <router-link v-if="g.id" :to="`/bootcamp/${camp.id}/tutorial/${g.id}`" class="read">阅读教程 →</router-link>
                    </div>
                    <router-link v-for="c in g.cards" :key="c.id" :to="`/learn-card/${c.id}`" class="row bc-link">
                      <span>{{ c.title }}</span>
                      <el-tag :type="c.learned ? 'success' : 'info'" size="small">{{ c.learned ? '已学完' : '未学完' }}</el-tag>
                    </router-link>
                    <div v-if="!g.cards.length" class="bc-muted">本节暂无关联卡片</div>
                  </div>
                </template>
              </template>
            </div>
          </section>
        </main>

        <aside>
          <section class="bc-panel" data-test="learn-stats">
            <div class="bc-head"><h3>学习统计</h3></div>
            <template v-if="data.learn">
              <el-progress class="bar" :percentage="data.learn.percent" :stroke-width="10"/>
              <div class="bc-stats">
                <div><strong>{{ data.learn.learned }}</strong><span>已学完</span></div>
                <div><strong>{{ data.learn.unlearned }}</strong><span>未学完</span></div>
                <div><strong>{{ data.learn.learnedToday }}</strong><span>今日学完</span></div>
              </div>
            </template>
            <div v-else class="guest">
              <p class="bc-muted">共 {{ camp.cardCount }} 张卡片，登录后记录学习进度</p>
              <el-button size="small" @click="userStore.openLoginDialog()">登录查看</el-button>
            </div>
          </section>

          <section class="bc-panel" data-test="anki-stats">
            <div class="bc-head"><h3>Anki 统计</h3></div>
            <template v-if="data.anki">
              <p v-if="!data.anki.total" class="bc-muted">该训练营暂无 Anki 卡片</p>
              <div v-else class="bc-stats">
                <div><strong>{{ data.anki.dueCount }}</strong><span>待复习</span></div>
                <div><strong>{{ data.anki.newCount }}</strong><span>新卡片</span></div>
                <div><strong>{{ data.anki.reviewedToday }}</strong><span>今日已复习</span></div>
                <div><strong>{{ data.anki.learningCount }}</strong><span>学习中</span></div>
                <div><strong>{{ data.anki.masteredCount }}</strong><span>已掌握</span></div>
                <div><strong>{{ data.anki.total }}</strong><span>总数</span></div>
              </div>
            </template>
            <p v-else class="bc-muted">登录后查看复习进度</p>
          </section>

          <section v-if="data.punch" class="bc-panel" data-test="punch-stats">
            <div class="bc-head"><h3>打卡统计</h3></div>
            <div class="bc-stats bar">
              <div><strong>{{ data.punch.totalDays }}</strong><span>累计天数</span></div>
              <div><strong>{{ data.punch.currentStreak }}</strong><span>连续天数</span></div>
              <div><strong>{{ data.punch.longestStreak }}</strong><span>最长连续</span></div>
            </div>
            <el-button class="full" :type="data.punch.punchedToday ? 'success' : 'primary'"
                       :plain="data.punch.punchedToday" @click="openPunch">
              {{ data.punch.punchedToday ? '今日已打卡' : '去打卡' }}
            </el-button>
          </section>
        </aside>
      </div>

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
    </template>
  </BootcampShell>
</template>

<script setup>
import {computed, onBeforeUnmount, ref} from 'vue'
import {useRoute, useRouter} from 'vue-router'
import {ElMessage} from 'element-plus'
import {Search} from '@element-plus/icons-vue'
import bootcampApi from '@/api/bootcampApi.js'
import BootcampShell from './BootcampShell.vue'
import {countdownText, isValidId, useLoader, useReload} from './useBootcamp.js'

const route = useRoute()
const router = useRouter()
const filter = ref('all')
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
  const [all, today, tutorial, learn, anki, punch] = await Promise.all([
    bootcampApi.list(), bootcampApi.todayCards(id), bootcampApi.tutorial(id),
    mine(bootcampApi.learnStats), mine(bootcampApi.ankiStats), mine(bootcampApi.punchStats),
  ])
  return {camp, all, today, tutorial, learn, anki, punch}
})

const {data: cards, loading: cardsLoading, error: cardsError, load: loadCards} = useLoader(() =>
    bootcampApi.cards(route.params.id, {filter: filter.value, keyword: keyword.value.trim()}))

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
    filter.value = 'all'
    keyword.value = ''
  }
  load()
  if (isValidId(route.params.id)) loadCards()
}, () => [route.params.id])

const camp = computed(() => data.value.camp)
const hasExam = computed(() => camp.value.examDaysLeft !== null && camp.value.examDaysLeft !== undefined)
const todayDone = computed(() => data.value.today.filter(c => c.learned).length)
const filtered = computed(() => filter.value !== 'all' || keyword.value.trim() !== '')
const emptyText = computed(() => {
  if (keyword.value.trim()) return '没有找到匹配的知识卡片'
  if (!camp.value.cardCount) return '该训练营暂无知识卡片'
  if (filter.value === 'learned') return userStore.isLogin() ? '还没有学完的卡片' : '登录后查看已学完的卡片'
  return filter.value === 'unlearned' ? '太棒了，所有卡片都已学完' : '该训练营暂无知识卡片'
})

const groups = computed(() => {
  const list = cards.value || []
  const result = data.value.tutorial.articles
      .map(a => ({...a, cards: list.filter(c => c.articleId === a.id)}))
      .filter(g => g.cards.length || !filtered.value)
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
.hero {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 24px;
}

.hero h1 {
  margin: 0;
  font-size: 24px;
}

.hero-summary {
  color: #606266;
  line-height: 1.7;
  margin: 12px 0 18px;
}

.countdown {
  flex-shrink: 0;
  min-width: 190px;
  padding: 16px 20px;
  border-radius: 10px;
  background: #fff5ec;
  text-align: center;
}

.days {
  color: #f07c16;
}

.days strong {
  font-size: 40px;
  line-height: 1.4;
}

.days-text {
  margin: 14px 0;
  font-size: 20px;
  font-weight: 600;
  color: #f07c16;
}

.columns {
  display: grid;
  grid-template-columns: minmax(0, 1fr) 320px;
  gap: 16px;
}

.row {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 12px;
  padding: 10px 4px;
  border-top: 1px solid #f0f2f5;
  font-size: 14px;
}

.search {
  width: 260px;
  max-width: 100%;
}

.cards-body {
  min-height: 160px;
}

.grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(220px, 1fr));
  gap: 12px;
}

.card {
  display: flex;
  flex-direction: column;
  align-items: flex-start;
  padding: 14px;
  border: 1px solid #e8eaee;
  border-radius: 8px;
  color: inherit;
  text-decoration: none;
  overflow-wrap: anywhere;
}

.card:hover {
  border-color: #f07c16;
}

.card p {
  flex: 1;
  margin: 8px 0 12px;
  color: #8492a6;
  font-size: 13px;
  line-height: 1.6;
}

.group {
  padding: 14px;
  margin-bottom: 12px;
  border: 1px solid #e8eaee;
  border-radius: 8px;
}

.group-head {
  margin-bottom: 10px;
}

.group-head h3 {
  font-size: 15px;
}

.read {
  color: #f07c16;
  font-size: 14px;
  text-decoration: none;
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
    gap: 0;
  }

  .hero {
    flex-direction: column;
    align-items: stretch;
  }
}
</style>
