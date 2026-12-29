<template>
  <StudioShell :loading="loading" :error="error" @retry="load()">
    <template v-if="data">
      <div class="st-stats" data-test="thesis-stats">
        <div><strong>{{ data.stats.drafts }}</strong><span>草稿</span></div>
        <div><strong>{{ data.stats.submitted }}</strong><span>待批阅</span></div>
        <div><strong>{{ data.stats.reviewed }}</strong><span>已批阅</span></div>
        <div><strong>{{ data.stats.avgScore ?? '—' }}</strong><span>平均分</span></div>
      </div>
      <div class="bc-panel">
        <div class="bc-head">
          <el-radio-group v-model="status" @change="go(1)">
            <el-radio-button :value="-1">全部</el-radio-button>
            <el-radio-button v-for="(s, k) in THESIS_STATUS" :key="k" :value="Number(k)">{{ s[0] }}</el-radio-button>
          </el-radio-group>
          <div class="bc-actions">
            <el-input v-model="keyword" placeholder="搜索论文题目" clearable maxlength="100" class="st-search"
                      @keyup.enter="go(1)" @clear="go(1)"/>
            <el-button @click="go(1)">搜索</el-button>
            <el-button type="primary" @click="openCreate()">写论文</el-button>
          </div>
        </div>

        <el-empty v-if="!data.list.records.length" :description="filtered ? '没有符合条件的论文' : '还没有论文，先准备一个项目背景或直接开写'">
          <el-button v-if="filtered" @click="reset">查看全部</el-button>
          <template v-else>
            <el-button @click="$router.push('/thesis/projects')">准备项目背景</el-button>
            <el-button type="primary" @click="openCreate()">开始写第一篇</el-button>
          </template>
        </el-empty>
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
import {ref} from 'vue'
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
  const [stats, list, projects] = await Promise.all([thesisApi.stats(), thesisApi.list({
    status: status.value < 0 ? undefined : status.value, keyword: kw || undefined, page: page.value, pageSize: PAGE_SIZE,
  }), thesisApi.projects()])
  filtered.value = status.value >= 0 || !!kw
  return {stats, list, projects}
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
