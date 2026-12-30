<template>
  <CommunityShell :loading="loading" :error="error" plain @retry="load()">
    <template v-if="me">
      <section class="sheet">
        <el-tabs :model-value="tab" @tab-change="t => $router.replace({query: {tab: t}})">
          <el-tab-pane label="个人信息" name="info"/>
          <el-tab-pane label="我的收藏" name="favorites"/>
          <el-tab-pane label="我的评论" name="comments"/>
        </el-tabs>

        <div v-if="tab === 'info'" class="info">
          <aside class="card profile-card">
            <el-avatar :size="64" :src="me.avatar || undefined" class="cm-avatar">{{ me.avatarStr }}</el-avatar>
            <h2>{{ me.nickName }}</h2>
            <el-tag v-if="me.vip" type="warning" effect="plain">VIP</el-tag>
            <p v-if="me.vip">权益有效期至 {{ me.vipEndTime.slice(0, 10) }}</p>
            <p v-else class="bc-muted">普通学员</p>
            <el-button type="danger" plain @click="logout">退出登录</el-button>
            <el-button @click="$router.push({path: '/poster', query: {type: 'card'}})">生成名片</el-button>
          </aside>
          <div class="main">
            <section class="block">
              <h3>基础资料</h3>
              <p class="bc-muted">更新你的基础资料，用于站点内展示。</p>
              <el-form label-position="top" class="pair">
                <el-form-item label="昵称"><el-input v-model="form.nickName" maxlength="32" show-word-limit/></el-form-item>
                <el-form-item label="头像文字"><el-input v-model="form.avatarStr" maxlength="32" show-word-limit/></el-form-item>
              </el-form>
              <el-form-item label="个人简介">
                <el-input v-model="form.bio" type="textarea" :rows="2" maxlength="200" show-word-limit/>
              </el-form-item>
              <el-button type="primary" :loading="saving" @click="save">保存更改</el-button>
            </section>
            <div class="split">
              <section class="block">
                <div class="bc-head">
                  <h3>积分账户</h3>
                  <router-link to="/points-records?type=normal" class="bc-link">积分明细</router-link>
                </div>
                <div class="points">
                  <div><span>普通积分</span><strong>{{ me.balance }}</strong></div>
                  <div><span>AI 积分</span><strong>{{ me.aiPoints }}</strong></div>
                </div>
                <router-link to="/daily-practice" class="bc-link">去每日一练获取积分</router-link>
              </section>
              <section class="block">
                <h3>权益兑换</h3>
                <p class="bc-muted">输入兑换码，开通或延长训练营与 AI 权益。</p>
                <div class="redeem">
                  <el-input v-model="vipToken" placeholder="请输入兑换码" aria-label="兑换码" @keyup.enter="exchange"/>
                  <el-button type="primary" :disabled="!vipToken.trim()" :loading="saving" @click="exchange">立即兑换</el-button>
                </div>
              </section>
            </div>
            <section class="block extras">
              <h3>学习记录</h3>
              <router-link v-for="s in stats" :key="s.label" :to="s.to">
                <strong>{{ s.value }}</strong><span>{{ s.label }}</span>
              </router-link>
            </section>
          </div>
        </div>

        <div v-else>
          <div v-if="tab === 'favorites'" class="fav-tabs" role="tablist">
            <button v-for="t in favTabs" :key="t.type" type="button" :class="{active: type === t.type}"
                    @click="setType(t.type)">{{ t.label }}</button>
          </div>
          <div v-loading="listLoading" class="list">
            <el-result v-if="listError" icon="warning" :sub-title="listError">
              <template #extra><el-button @click="loadList()">重试</el-button></template>
            </el-result>
            <template v-else-if="list">
              <el-empty v-if="!list.records.length" :description="list.tab === 'favorites' ? '暂无收藏记录' : '暂无评论'"/>
              <template v-if="list.tab === 'favorites'">
                <div v-for="f in list.records" :key="`${f.targetType}-${f.targetId}`" class="cm-row" data-test="favorite-item">
                  <div class="cm-main">
                    <router-link v-if="f.link" :to="f.link" class="cm-title bc-link">{{ f.title }}</router-link>
                    <span v-else class="cm-title bc-muted">内容已下线</span>
                    <span class="cm-meta bc-muted">{{ TARGET_NAMES[f.targetType] }} · 收藏于 {{ shortTime(f.time) }}</span>
                  </div>
                  <el-button size="small" @click="unfavorite(f)">取消收藏</el-button>
                </div>
              </template>
              <template v-else>
                <div v-for="c in list.records" :key="c.id" class="cm-row" data-test="my-comment">
                  <div class="cm-main">
                    <p class="cm-text">{{ c.content }}</p>
                    <span class="cm-meta bc-muted">
                      <el-tag size="small" type="info">{{ TARGET_NAMES[c.targetType] }}</el-tag>
                      <router-link v-if="c.link" :to="c.link" class="bc-link">{{ c.title }}</router-link>
                      <span v-else>内容已下线</span>
                      <span>{{ shortTime(c.time) }}</span>
                    </span>
                  </div>
                  <el-button size="small" @click="removeComment(c)">删除</el-button>
                </div>
              </template>
              <el-pagination v-if="list.total > PAGE_SIZE" class="cm-pager" layout="prev, pager, next"
                             :current-page="page" :page-size="PAGE_SIZE" :total="list.total" @current-change="go"/>
            </template>
          </div>
        </div>
      </section>
    </template>
  </CommunityShell>
</template>

<script setup>
import {computed, ref, watch} from 'vue'
import {useRoute, useRouter} from 'vue-router'
import {ElMessage} from 'element-plus'
import communityApi from '@/api/communityApi.js'
import userApi from '@/api/userApi.js'
import CommunityShell from './CommunityShell.vue'
import {attempt, confirmAction, shortTime, TARGET, TARGET_NAMES, useAuthReload, useLoader} from './useCommunity.js'
import {needsLogin} from '@/router/registry.js'

const PAGE_SIZE = 10
const route = useRoute()
const router = useRouter()
const tab = computed(() => ['favorites', 'comments'].includes(route.query.tab) ? route.query.tab : 'info')
const type = ref(TARGET.article)
const page = ref(1)
const form = ref({nickName: '', avatarStr: '', bio: ''})
const vipToken = ref('')
const saving = ref(false)
const favTabs = [
  {type: TARGET.article, label: '文章'},
  {type: TARGET.question, label: '题目'},
  {type: TARGET.card, label: '知识卡片'},
  {type: TARGET.chat, label: 'AI会话'},
]

const {data: me, loading, error, load} = useLoader(async () => {
  const p = await communityApi.profile()
  form.value = {nickName: p.nickName, avatarStr: p.avatarStr, bio: p.bio || ''}
  return p
})
const {data: list, loading: listLoading, error: listError, load: loadList} = useLoader(async () => {
  if (tab.value === 'info') return null
  const current = tab.value
  const params = {page: page.value, pageSize: PAGE_SIZE}
  const res = current === 'comments' ? await communityApi.myComments(params)
      : await communityApi.myFavorites({...params, type: type.value})
  return {...res, tab: current}
})
const userStore = useAuthReload(() => {
  page.value = 1
  load()
  loadList()
})
watch(tab, () => {
  if (route.name !== 'userProfile') return
  page.value = 1
  loadList()
})
watch(() => [userStore.userContext.nickName, userStore.userContext.avatarStr, userStore.userContext.vipEndTime], () => {
  if (me.value && userStore.isLogin()) load({keep: true})
})

const stats = computed(() => {
  const m = me.value
  return [
    {label: '未读消息', value: m.unreadMessages, to: '/messages'},
    {label: '思维导图', value: m.mindMaps, to: '/mind-map'},
    {label: '已学卡片', value: m.learnedCards, to: '/bootcamps?forceList=1'},
    {label: '打卡天数', value: m.punchDays, to: '/bootcamps?forceList=1'},
    {label: '累计答题', value: m.answeredQuestions, to: '/paper/records'},
  ]
})
const setType = (t) => {
  type.value = t
  go(1)
}
const go = (p) => {
  page.value = p
  return loadList({keep: true})
}
const afterRemove = async () => {
  await Promise.all([load({keep: true}), go(list.value.records.length === 1 && page.value > 1 ? page.value - 1 : page.value)])
}
const unfavorite = async (f) => {
  if (await attempt(() => communityApi.favorite(f.targetType, f.targetId, false))) {
    ElMessage.success('已取消收藏')
    afterRemove()
  }
}
const removeComment = async (c) => {
  if (!await confirmAction('确定删除这条评论吗？其下的回复会一并删除。')) return
  if (await attempt(() => communityApi.deleteComment(c.id))) {
    ElMessage.success('已删除')
    afterRemove()
  }
}
const save = async () => {
  if (!form.value.nickName.trim() || !form.value.avatarStr.trim()) {
    ElMessage.warning('请填写昵称和头像文字')
    return
  }
  saving.value = true
  if (await attempt(() => communityApi.saveProfile(form.value))) {
    ElMessage.success('资料已保存')
    await Promise.all([userStore.initContext(), load({keep: true})])
  }
  saving.value = false
}
const exchange = async () => {
  const token = vipToken.value.trim()
  if (!token || saving.value) return
  saving.value = true
  if (await attempt(() => userApi.exchangeVip(encodeURIComponent(token)))) {
    vipToken.value = ''
    ElMessage.success('兑换成功')
    await Promise.all([userStore.initContext(), load({keep: true})])
  }
  saving.value = false
}
const logout = async () => {
  await userStore.logout()
  ElMessage.success('已退出登录')
  if (needsLogin(route)) router.replace('/')
}
</script>

<style scoped>
.sheet { background: #fff; border-radius: 12px; padding: 8px 24px 28px; }
.info { display: grid; grid-template-columns: 260px minmax(0, 1fr); gap: 24px; }
.profile-card { display: flex; flex-direction: column; align-items: center; gap: 10px; padding: 24px 16px; background: linear-gradient(180deg, #f4f7fc, #fff); border-radius: 12px; text-align: center; }
.profile-card h2 { margin: 0; font-size: 18px; }
.block { margin-bottom: 18px; }
.block h3 { margin: 0 0 6px; font-size: 16px; }
.pair { display: grid; grid-template-columns: 1fr 1fr; gap: 0 16px; }
.split { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; }
.points { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; margin: 12px 0; }
.points div { padding: 12px; border-radius: 8px; background: #f7f9fc; }
.points span { display: block; color: #8492a6; font-size: 12px; }
.points strong { font-size: 26px; color: #111827; }
.redeem { display: flex; gap: 8px; margin-top: 10px; }
.extras { display: grid; grid-template-columns: repeat(5, 1fr); gap: 8px; }
.extras h3 { grid-column: 1 / -1; }
.extras a { padding: 10px 4px; text-align: center; color: inherit; text-decoration: none; }
.extras strong { display: block; color: #f07c16; font-size: 20px; }
.fav-tabs { display: flex; gap: 18px; margin: 8px 0 16px; }
.fav-tabs button { border: 0; background: none; color: #606266; cursor: pointer; padding: 6px 0; }
.fav-tabs button.active { color: #409eff; border-bottom: 2px solid #409eff; }
.list { min-height: 180px; }
@media (max-width: 800px) {
  .info, .pair, .split, .extras { grid-template-columns: 1fr; }
}
</style>
