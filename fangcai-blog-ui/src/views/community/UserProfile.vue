<template>
  <CommunityShell :loading="loading" :error="error" @retry="load()">
    <template v-if="me">
      <section class="bc-panel">
        <div class="who">
          <el-avatar :size="72" :src="me.avatar || undefined" class="cm-avatar big">{{ me.avatarStr }}</el-avatar>
          <div class="cm-main">
            <div class="cm-meta">
              <h1>{{ me.nickName }}</h1>
              <el-tag type="warning" effect="plain">{{ me.levelName }}</el-tag>
              <el-tag v-if="me.vip" type="danger" effect="dark">VIP</el-tag>
            </div>
            <p :class="['cm-text', {'bc-muted': !me.bio}]">{{ me.bio || '这个人还没有填写简介' }}</p>
            <div class="cm-meta bc-muted">
              <span>UID {{ me.id }}</span>
              <span>加入于 {{ (me.createTime || '').slice(0, 10) }}</span>
              <span v-if="me.vip">VIP 到期 {{ me.vipEndTime.slice(0, 10) }}</span>
            </div>
          </div>
          <div class="bc-actions">
            <el-button type="primary" @click="openEdit">编辑资料</el-button>
            <el-button @click="vipVisible = true">兑换 VIP</el-button>
            <el-button @click="$router.push({path: '/poster', query: {type: 'card'}})">生成名片</el-button>
          </div>
        </div>
        <div class="stats">
          <router-link v-for="s in stats" :key="s.label" :to="s.to">
            <strong>{{ s.value }}</strong><span>{{ s.label }}</span>
          </router-link>
        </div>
      </section>

      <section class="bc-panel">
        <div class="bc-head">
          <el-radio-group :model-value="tab" @change="t => $router.replace({query: {tab: t}})">
            <el-radio-button value="favorites">我的收藏 ({{ me.favorites }})</el-radio-button>
            <el-radio-button value="comments">我的评论 ({{ me.comments }})</el-radio-button>
          </el-radio-group>
          <el-select v-if="tab === 'favorites'" v-model="type" class="cm-filter" aria-label="收藏类型" @change="go(1)">
            <el-option label="全部类型" :value="0"/>
            <el-option v-for="(name, k) in TARGET_NAMES" :key="k" :label="name" :value="Number(k)"/>
          </el-select>
        </div>

        <div v-loading="listLoading" class="list">
          <el-result v-if="listError" icon="warning" :sub-title="listError">
            <template #extra><el-button @click="loadList()">重试</el-button></template>
          </el-result>
          <template v-else-if="list">
            <el-empty v-if="!list.records.length" :description="list.tab === 'favorites' ? '暂无收藏' : '暂无评论'">
              <el-button @click="$router.push('/')">去看看文章</el-button>
            </el-empty>
            <template v-if="list.tab === 'favorites'">
              <div v-for="f in list.records" :key="`${f.targetType}-${f.targetId}`" class="cm-row" data-test="favorite-item">
                <div class="cm-main">
                  <router-link v-if="f.link" :to="f.link" class="cm-title bc-link">{{ f.title }}</router-link>
                  <span v-else class="cm-title bc-muted">内容已下线</span>
                  <span class="cm-meta bc-muted">
                    <el-tag size="small" type="info">{{ TARGET_NAMES[f.targetType] }}</el-tag>收藏于 {{ shortTime(f.time) }}
                  </span>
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
                    <el-tag v-if="c.status !== 1" size="small" :type="COMMENT_STATUS[c.status][1]">{{ COMMENT_STATUS[c.status][0] }}</el-tag>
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
      </section>

      <el-dialog v-model="editVisible" title="编辑资料" width="min(480px, 94vw)" :close-on-click-modal="false">
        <el-form ref="formRef" :model="form" :rules="rules" label-width="80px">
          <el-form-item label="昵称" prop="nickName"><el-input v-model="form.nickName" maxlength="32"/></el-form-item>
          <el-form-item label="头像文字" prop="avatarStr"><el-input v-model="form.avatarStr" maxlength="32"/></el-form-item>
          <el-form-item label="个人简介" prop="bio">
            <el-input v-model="form.bio" type="textarea" :rows="3" maxlength="200" show-word-limit/>
          </el-form-item>
        </el-form>
        <template #footer>
          <el-button @click="editVisible = false">取消</el-button>
          <el-button type="primary" :loading="saving" @click="save">保存</el-button>
        </template>
      </el-dialog>

      <el-dialog v-model="vipVisible" title="兑换 VIP" width="min(400px, 94vw)">
        <el-input v-model="vipToken" placeholder="请输入兑换码" aria-label="兑换码" @keyup.enter="exchange"/>
        <template #footer>
          <el-button @click="vipVisible = false">取消</el-button>
          <el-button type="warning" :disabled="!vipToken.trim()" :loading="saving" @click="exchange">兑换</el-button>
        </template>
      </el-dialog>
    </template>
  </CommunityShell>
</template>

<script setup>
import {computed, ref, watch} from 'vue'
import {useRoute} from 'vue-router'
import {ElMessage} from 'element-plus'
import communityApi from '@/api/communityApi.js'
import userApi from '@/api/userApi.js'
import {required} from '@/views/bootcamp/useAdminCrud.js'
import CommunityShell from './CommunityShell.vue'
import {attempt, COMMENT_STATUS, confirmAction, shortTime, TARGET_NAMES, useAuthReload, useLoader} from './useCommunity.js'

const PAGE_SIZE = 10
const route = useRoute()
const tab = computed(() => route.query.tab === 'comments' ? 'comments' : 'favorites')
const type = ref(0)
const page = ref(1)

const {data: me, loading, error, load} = useLoader(() => communityApi.profile())
const {data: list, loading: listLoading, error: listError, load: loadList} = useLoader(async () => {
  const current = tab.value
  const params = {page: page.value, pageSize: PAGE_SIZE}
  const res = current === 'comments' ? await communityApi.myComments(params)
      : await communityApi.myFavorites({...params, type: type.value || undefined})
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
// 在头像弹窗里修改资料后同步刷新
watch(() => [userStore.userContext.nickName, userStore.userContext.avatarStr, userStore.userContext.vipEndTime], () => {
  if (me.value && userStore.isLogin()) load({keep: true})
})

const stats = computed(() => {
  const m = me.value
  return [
    {label: '积分', value: m.points, to: '/normal-points'},
    {label: '未读消息', value: m.unreadMessages, to: '/messages'},
    {label: '思维导图', value: m.mindMaps, to: '/mind-map'},
    {label: '已学卡片', value: m.learnedCards, to: '/bootcamps'},
    {label: '打卡天数', value: m.punchDays, to: '/bootcamps'},
    {label: '累计答题', value: m.answeredQuestions, to: '/paper/records'},
  ]
})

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

const editVisible = ref(false)
const vipVisible = ref(false)
const saving = ref(false)
const vipToken = ref('')
const formRef = ref()
const form = ref({})
const rules = {nickName: required('请输入昵称'), avatarStr: required('请输入头像文字')}

const openEdit = () => {
  form.value = {nickName: me.value.nickName, avatarStr: me.value.avatarStr, bio: me.value.bio}
  editVisible.value = true
  formRef.value?.clearValidate()
}
const submit = async (action, done) => {
  if (saving.value) return
  saving.value = true
  if (await attempt(action)) {
    done()
    await Promise.all([userStore.initContext(), load({keep: true})])
  }
  saving.value = false
}
const save = async () => {
  if (!await formRef.value.validate().catch(() => false)) return
  submit(() => communityApi.saveProfile(form.value), () => {
    editVisible.value = false
    ElMessage.success('资料已保存')
  })
}
const exchange = () => {
  const token = vipToken.value.trim()
  if (!token) return
  submit(() => userApi.exchangeVip(encodeURIComponent(token)), () => {
    vipVisible.value = false
    vipToken.value = ''
    ElMessage.success('VIP 兑换成功')
  })
}
</script>

<style scoped>
.who {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 20px;
}

.who .cm-main {
  flex-basis: 240px;
}

.big {
  font-size: 20px;
}

h1 {
  margin: 0;
  font-size: 22px;
  overflow-wrap: anywhere;
}

.stats {
  display: grid;
  grid-template-columns: repeat(6, 1fr);
  gap: 8px;
  margin-top: 20px;
  padding-top: 16px;
  border-top: 1px solid #f0f2f5;
}

.stats a {
  padding: 10px 4px;
  border-radius: 8px;
  text-align: center;
  color: inherit;
  text-decoration: none;
}

.stats a:hover {
  background: #fef8f2;
}

.stats strong {
  display: block;
  font-size: 22px;
  color: #f07c16;
}

.stats span {
  color: #8492a6;
  font-size: 13px;
}

.list {
  min-height: 120px;
}

@media (max-width: 700px) {
  .stats {
    grid-template-columns: repeat(3, 1fr);
  }
}
</style>
