<template>
  <AdminBasePage>
    <template #main-content>
      <div class="toolbar">
        <el-input v-model="query.keyword" placeholder="搜索论文题目" clearable class="w220" @keyup.enter="search" @clear="search"/>
        <el-select v-model="query.status" placeholder="全部状态" clearable class="w140" @change="search">
          <el-option label="批阅中" :value="1"/>
          <el-option label="已批阅" :value="2"/>
        </el-select>
        <el-button @click="search">查询</el-button>
        <el-button v-if="can('thesis:review')" @click="openColumn">论文专栏设置</el-button>
        <span class="hint tip">这里只显示用户已提交的论文</span>
      </div>
      <el-alert v-if="error" type="error" :closable="false" class="gap">
        <template #title>{{ error }} <el-button link type="primary" @click="reload">重试</el-button></template>
      </el-alert>
      <el-table v-loading="loading" :data="data?.records || []" empty-text="暂无已提交的论文" border>
        <el-table-column prop="id" label="ID" width="70"/>
        <el-table-column prop="title" label="题目" min-width="240"/>
        <el-table-column prop="author" label="作者" width="120"/>
        <el-table-column prop="wordCount" label="字数" width="80"/>
        <el-table-column label="状态" width="190">
          <template #default="{row}">
            <el-tag :type="THESIS_STATUS[row.status][1]">{{ THESIS_STATUS[row.status][0] }}</el-tag>
            <el-tag v-if="row.gradingPending" class="inline">AI 待审核</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="得分" width="80"><template #default="{row}">{{ row.score ?? '—' }}</template></el-table-column>
        <el-table-column label="提交时间" width="160"><template #default="{row}">{{ shortTime(row.submitTime) }}</template></el-table-column>
        <el-table-column label="操作" width="170" fixed="right">
          <template #default="{row}">
            <el-button link type="primary" @click="open(row)">{{ row.status === 1 && can('thesis:review') ? '批阅' : '查看' }}</el-button>
            <el-button v-if="row.status === 1 && can('aiGrading:page') && (row.gradingPending || can('aiGrading:generate'))"
                       link type="warning" @click="$router.push({path: '/admin/ai-grading', query: row.gradingPending ? {} : {thesisId: row.id}})">
              AI 阅卷
            </el-button>
          </template>
        </el-table-column>
      </el-table>
      <el-pagination class="pager" layout="total, prev, pager, next" :total="data?.total || 0"
                     v-model:current-page="query.page" :page-size="query.pageSize" @current-change="reload"/>

      <el-drawer v-model="visible" :title="d?.thesis.title" size="min(760px, 100vw)" :close-on-click-modal="false">
        <div v-if="d" class="st-stack">
          <div class="cm-meta bc-muted">
            <span>作者：{{ d.author }}</span><span>{{ d.thesis.wordCount }} 字</span>
            <span>第 {{ d.thesis.revision }} 次提交 · {{ shortTime(d.thesis.submitTime) }}</span>
          </div>
          <section v-if="d.thesis.review" class="st-box st-review">
            <h4>{{ d.thesis.status === 2 ? '批阅结果' : '上次批阅结果' }}：{{ d.thesis.review.score }} / 100
              <span class="bc-muted">{{ d.reviewer }} · {{ shortTime(d.thesis.review.time) }}</span></h4>
            <p class="cm-text">{{ d.thesis.review.comment }}</p>
          </section>
          <ThesisBody :thesis="d.thesis"/>
          <el-form v-if="editable" label-position="top" class="st-box">
            <el-form-item label="得分（0-100）" required>
              <el-input-number v-model="form.score" :min="0" :max="100" :precision="0"/>
            </el-form-item>
            <el-form-item label="批阅意见" required>
              <el-input v-model="form.comment" type="textarea" :rows="5" maxlength="3000" show-word-limit/>
            </el-form-item>
            <el-button type="primary" :disabled="form.score == null || !form.comment.trim()" :loading="saving" @click="submit">提交批阅结果</el-button>
          </el-form>
        </div>
      </el-drawer>
      <el-dialog v-model="columnVisible" title="论文专栏设置" width="min(480px, 94vw)">
        <p class="hint">选择前台论文页“论文专栏”入口打开的教程。留空或教程未发布时，入口跳转到教程列表。</p>
        <el-select v-model="column.courseId" clearable filterable placeholder="不关联教程" aria-label="论文专栏教程">
          <el-option v-for="c in column.courses" :key="c.id" :label="c.title" :value="c.id"/>
        </el-select>
        <template #footer>
          <el-button @click="columnVisible = false">取消</el-button>
          <el-button type="primary" :loading="saving" @click="saveColumn">保存</el-button>
        </template>
      </el-dialog>
    </template>
  </AdminBasePage>
</template>

<script setup>
import {computed, onMounted, reactive, ref} from 'vue'
import {ElMessage} from 'element-plus'
import {adminThesisApi} from '@/api/studioApi.js'
import {userContextStore} from '@/stores/UserContextStore.js'
import ThesisBody from '@/views/studio/ThesisBody.vue'
import {attempt, confirmAction, shortTime, THESIS_STATUS, useLoader} from '@/views/studio/useStudio.js'

const can = userContextStore().hasAuthCode
const query = reactive({page: 1, pageSize: 10, keyword: '', status: null})
const {data, loading, error, load} = useLoader(() => adminThesisApi.page({...query, status: query.status || null}))
const reload = () => load({keep: true})
const search = () => {
  query.page = 1
  reload()
}
onMounted(reload)

const visible = ref(false)
const saving = ref(false)
const d = ref(null)
const pending = ref(false)
const form = ref({score: null, comment: ''})
const editable = computed(() => d.value?.thesis.status === 1 && can('thesis:review'))
const open = (row) => attempt(async () => {
  d.value = await adminThesisApi.detail(row.id)
  pending.value = row.gradingPending
  form.value = {score: null, comment: ''}
  visible.value = true
})
const submit = async () => {
  const extra = pending.value ? '待审核的 AI 阅卷建议将失效。' : ''
  if (!await confirmAction(`提交后将通过站内信通知作者。${extra}确定提交吗？`, '提交')) return
  saving.value = true
  const ok = await attempt(() => adminThesisApi.review({id: d.value.thesis.id, revision: d.value.thesis.revision, ...form.value}))
  saving.value = false
  if (ok) {
    ElMessage.success('批阅完成')
    visible.value = false
  }
  reload()
}

const columnVisible = ref(false)
const column = ref({courseId: null, courses: []})
const openColumn = () => attempt(async () => {
  column.value = await adminThesisApi.column()
  columnVisible.value = true
})
const saveColumn = async () => {
  saving.value = true
  if (await attempt(() => adminThesisApi.saveColumn(column.value.courseId || null))) {
    ElMessage.success('论文专栏已保存')
    columnVisible.value = false
  }
  saving.value = false
}
</script>

<style scoped src="../bootcamp/admin.css"></style>
<style scoped>
.tip {
  align-self: center;
}
</style>
