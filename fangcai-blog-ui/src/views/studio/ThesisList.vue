<template>
  <StudioShell :loading="loading" :error="error" wide plain @retry="load()">
    <template v-if="data">
      <nav class="ua-tiles tiles" aria-label="论文入口">
        <button type="button" class="ua-tile ua-purple" @click="openCreate()">
          <b><el-icon><EditPen/></el-icon> 新增论文</b><small>开始撰写新的论文</small>
        </button>
        <router-link to="/thesis/projects" class="ua-tile ua-blue">
          <b><el-icon><Briefcase/></el-icon> 我的项目</b><small>维护项目功能与业务场景说明</small>
        </router-link>
        <router-link :to="data.column ? `/course/${data.column.id}` : '/courses'" class="ua-tile ua-white" data-test="thesis-column">
          <b><el-icon><Reading/></el-icon> 论文专栏</b>
          <small>{{ data.column ? data.column.title : '浏览教程专栏，积累写作素材' }}</small>
        </router-link>
      </nav>

      <div class="toolbar">
        <div class="ua-filters" role="group" aria-label="论文状态" data-test="thesis-stats">
          <el-button v-for="f in filters" :key="f.value" :type="status === f.value ? 'primary' : ''"
                     :aria-pressed="status === f.value" @click="setStatus(f.value)">
            {{ f.label }}<span v-if="f.count" class="count">{{ f.count }}</span>
          </el-button>
        </div>
        <div class="bc-actions">
          <span v-if="data.stats.avgScore !== null && data.stats.avgScore !== undefined" class="bc-muted">平均 {{ data.stats.avgScore }} 分</span>
          <router-link to="/thesis/reviews" class="reviews">批阅记录</router-link>
          <el-input v-model="keyword" placeholder="搜索论文题目" aria-label="搜索论文题目" clearable maxlength="100"
                    class="st-search" :prefix-icon="Search" @keyup.enter="go(1)" @clear="go(1)"/>
        </div>
      </div>

      <div v-if="!data.list.records.length" class="ua-empty" data-test="thesis-empty">
        <el-icon :size="26"><EditPen/></el-icon>
        <p>暂无相关论文</p>
        <small>{{ filtered ? '换个筛选条件，或创建一篇新论文' : '快去创建你的第一篇论文吧！' }}</small>
        <el-button type="primary" size="small" @click="openCreate()">立即创建</el-button>
        <el-button v-if="filtered" size="small" @click="reset">查看全部</el-button>
      </div>
      <div v-else class="bc-panel">
        <div v-for="t in data.list.records" :key="t.id" class="cm-row" data-test="thesis-item">
          <div class="cm-main">
            <router-link :to="`/thesis/${t.id}`" class="cm-title bc-link">{{ t.title }}</router-link>
            <div class="cm-meta bc-muted">
              <el-tag size="small" :type="THESIS_STATUS[t.status][1]">{{ THESIS_STATUS[t.status][0] }}</el-tag>
              <span v-if="t.projectName">{{ t.projectName }}</span>
              <span>{{ t.wordCount }} 字</span>
              <span>{{ shortTime(t.editTime) }}</span>
            </div>
          </div>
          <div class="bc-actions">
            <span v-if="t.score !== null && t.score !== undefined" class="st-score">{{ t.score }}<small> 分</small></span>
            <el-button size="small" @click="$router.push(`/thesis/${t.id}`)">{{ t.status === 0 ? '继续写' : '查看' }}</el-button>
            <el-button link type="danger" size="small" @click="remove(t)">删除</el-button>
          </div>
        </div>
        <el-pagination v-if="data.list.total > PAGE_SIZE" class="cm-pager" layout="prev, pager, next"
                       :current-page="page" :page-size="PAGE_SIZE" :total="data.list.total" @current-change="go"/>
      </div>

      <el-dialog v-model="visible" title="写一篇新论文" width="min(480px, 92vw)" :close-on-click-modal="false">
        <el-form label-position="top" @submit.prevent="create">
          <el-form-item label="论文题目" required>
            <el-input v-model="form.title" maxlength="128" placeholder="例如：论软件项目的风险管理"/>
          </el-form-item>
          <el-form-item label="项目背景">
            <el-select v-model="form.projectId" clearable placeholder="不关联项目" no-data-text="还没有项目背景">
              <el-option v-for="p in data.projects" :key="p.id" :label="p.name" :value="p.id"/>
            </el-select>
          </el-form-item>
        </el-form>
        <template #footer>
          <el-button @click="visible = false">取消</el-button>
          <el-button type="primary" :disabled="!form.title.trim()" :loading="saving" @click="create">创建</el-button>
        </template>
      </el-dialog>
    </template>
  </StudioShell>
</template>

<script setup>
import {computed, ref} from 'vue'
import {Search} from '@element-plus/icons-vue'
import {useRoute, useRouter} from 'vue-router'
import {ElMessage} from 'element-plus'
import {thesisApi} from '@/api/studioApi.js'
import StudioShell from './StudioShell.vue'
import {attempt, confirmAction, shortTime, THESIS_STATUS, useAuthReload, useLoader} from './useStudio.js'

const PAGE_SIZE = 10
const route = useRoute()
const router = useRouter()
const page = ref(1)
const status = ref(-1)
const keyword = ref('')
const filtered = ref(false)
const visible = ref(false)
const saving = ref(false)
const form = ref({title: '', projectId: null})

const {data, loading, error, load} = useLoader(async () => {
  const kw = keyword.value.trim()
  const [stats, list, projects, column] = await Promise.all([thesisApi.stats(), thesisApi.list({
    status: status.value < 0 ? undefined : status.value, keyword: kw || undefined, page: page.value, pageSize: PAGE_SIZE,
  }), thesisApi.projects(), thesisApi.column().catch(() => null)])
  filtered.value = status.value >= 0 || !!kw
  return {stats, list, projects, column}
})
useAuthReload(async () => {
  await load()
  // 从项目背景页“用它写论文”进入
  const pid = Number(route.query.projectId)
  if (data.value && route.query.projectId) {
    router.replace({query: {}})
    openCreate(data.value.projects.some(p => p.id === pid) ? pid : null)
  }
})

const go = (p) => {
  page.value = p
  load({keep: true})
}
const filters = computed(() => {
  const s = data.value.stats
  const counts = [s.drafts, s.submitted, s.reviewed]
  return [{value: -1, label: '全部'},
    ...Object.entries(THESIS_STATUS).map(([k, v]) => ({value: Number(k), label: v[0], count: counts[k]}))]
})
const setStatus = (v) => {
  status.value = v
  go(1)
}
const reset = () => {
  keyword.value = ''
  status.value = -1
  go(1)
}
const openCreate = (projectId = null) => {
  form.value = {title: '', projectId}
  visible.value = true
}
const create = async () => {
  const title = form.value.title.trim()
  if (!title || saving.value) return
  saving.value = true
  await attempt(async () => {
    const id = await thesisApi.create({title, projectId: form.value.projectId || null})
    router.push(`/thesis/${id}`)
  })
  saving.value = false
}
const remove = async (t) => {
  if (!await confirmAction(`确定删除论文「${t.title}」吗？`)) return
  if (await attempt(() => thesisApi.remove(t.id))) {
    ElMessage.success('已删除')
    go(data.value.list.records.length === 1 && page.value > 1 ? page.value - 1 : page.value)
  }
}
</script>

<style scoped>
.tiles {
  max-width: 870px;
  gap: 12px;
}

.toolbar {
  display: flex;
  flex-wrap: wrap;
  justify-content: space-between;
  align-items: center;
  gap: 12px;
  margin: 20px 0;
}

.count {
  margin-left: 6px;
  opacity: .75;
}

.reviews {
  color: #409eff;
  font-size: 14px;
  text-decoration: none;
}
</style>
