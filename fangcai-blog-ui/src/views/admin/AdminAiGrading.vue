<template>
  <AdminBasePage>
    <template #main-content>
      <el-alert v-if="opts && !opts.configured" type="warning" :closable="false" show-icon class="gap" data-test="ai-unconfigured"
                title="AI 服务尚未配置，暂时不能生成新的阅卷建议。已有的建议仍可审核。"/>
      <div class="toolbar">
        <el-input v-model="query.keyword" placeholder="搜索论文题目" clearable class="w220" @keyup.enter="search" @clear="search"/>
        <el-select v-model="query.status" placeholder="全部状态" clearable class="w140" @change="search">
          <el-option v-for="(s, k) in GRADING_STATUS" :key="k" :label="s[0]" :value="Number(k)"/>
        </el-select>
        <el-button @click="search">查询</el-button>
        <el-button v-if="can('aiGrading:generate')" type="primary" :disabled="!opts?.configured" @click="openGen()">生成阅卷建议</el-button>
      </div>
      <el-alert v-if="error" type="error" :closable="false" class="gap">
        <template #title>{{ error }} <el-button link type="primary" @click="reload">重试</el-button></template>
      </el-alert>
      <el-table v-loading="loading" :data="data?.records || []" empty-text="暂无阅卷建议" border>
        <el-table-column prop="id" label="ID" width="70"/>
        <el-table-column label="论文" min-width="220"><template #default="{row}">{{ row.thesisTitle || '（稿件已撤回或删除）' }}</template></el-table-column>
        <el-table-column label="作者" width="110"><template #default="{row}">{{ row.author || '—' }}</template></el-table-column>
        <el-table-column prop="modelName" label="模型" width="140"/>
        <el-table-column prop="suggestedScore" label="AI 建议分" width="100"/>
        <el-table-column label="最终得分" width="90"><template #default="{row}">{{ row.finalScore ?? '—' }}</template></el-table-column>
        <el-table-column label="状态" width="100">
          <template #default="{row}"><el-tag :type="GRADING_STATUS[row.status][1]">{{ GRADING_STATUS[row.status][0] }}</el-tag></template>
        </el-table-column>
        <el-table-column label="生成时间" width="160"><template #default="{row}">{{ shortTime(row.generateTime) }}</template></el-table-column>
        <el-table-column label="操作" width="90" fixed="right">
          <template #default="{row}">
            <el-button link type="primary" @click="open(row.id)">{{ row.status === 0 && can('aiGrading:audit') ? '审核' : '查看' }}</el-button>
          </template>
        </el-table-column>
      </el-table>
      <el-pagination class="pager" layout="total, prev, pager, next" :total="data?.total || 0"
                     v-model:current-page="query.page" :page-size="query.pageSize" @current-change="reload"/>

      <el-dialog v-model="genVisible" title="生成阅卷建议" width="min(520px, 94vw)" :close-on-click-modal="false" :show-close="!generating">
        <el-form v-if="opts" label-width="90px">
          <el-form-item label="论文" required>
            <el-select v-model="gen.thesisId" filterable placeholder="选择待批阅的论文" no-data-text="没有可生成建议的待批阅论文">
              <el-option v-for="o in opts.theses" :key="o.id" :label="o.title" :value="o.id"/>
            </el-select>
          </el-form-item>
          <el-form-item label="模型" required>
            <el-select v-model="gen.modelId" placeholder="选择模型" no-data-text="暂无已发布的模型">
              <el-option v-for="o in opts.models" :key="o.id" :label="o.title" :value="o.id"/>
            </el-select>
          </el-form-item>
          <el-form-item label="评审标准">
            <el-select v-model="gen.promptId" clearable placeholder="默认评审标准">
              <el-option v-for="o in opts.prompts" :key="o.id" :label="o.title" :value="o.id"/>
            </el-select>
          </el-form-item>
          <p class="hint">论文的题目、摘要和正文会发送给模型服务。生成的建议需人工审核后才对作者可见。</p>
        </el-form>
        <template #footer>
          <el-button :disabled="generating" @click="genVisible = false">取消</el-button>
          <el-button type="primary" :disabled="!gen.thesisId || !gen.modelId" :loading="generating" @click="generate">生成</el-button>
        </template>
      </el-dialog>

      <el-drawer v-model="visible" :title="g?.thesisTitle || '阅卷建议'" size="min(800px, 100vw)" :close-on-click-modal="false">
        <div v-if="g" class="st-stack">
          <section class="st-box">
            <h4>AI 建议：{{ g.suggestedScore }} / 100
              <el-tag size="small" :type="GRADING_STATUS[g.status][1]">{{ GRADING_STATUS[g.status][0] }}</el-tag></h4>
            <p class="cm-text">{{ g.suggestedComment }}</p>
            <div class="cm-meta bc-muted">{{ g.modelName }} · {{ g.promptName }} · {{ shortTime(g.generateTime) }}</div>
          </section>
          <section v-if="g.status === 1" class="st-box st-review">
            <h4>最终结果：{{ g.finalScore }} / 100</h4>
            <p class="cm-text">{{ g.finalComment }}</p>
          </section>
          <div v-if="g.auditTime" class="cm-text bc-muted">
            {{ g.auditor || '管理员' }} 审核于 {{ shortTime(g.auditTime) }}{{ g.auditNote ? `：${g.auditNote}` : '' }}
          </div>

          <el-form v-if="g.status === 0 && can('aiGrading:audit')" label-position="top" class="audit">
            <template v-if="can('thesis:review')">
              <el-form-item label="最终得分（0-100）" required>
                <el-input-number v-model="form.score" :min="0" :max="100" :precision="0"/>
              </el-form-item>
              <el-form-item label="最终评语" required>
                <el-input v-model="form.comment" type="textarea" :rows="5" maxlength="3000" show-word-limit/>
              </el-form-item>
            </template>
            <el-form-item label="审核备注（仅后台可见，驳回时必填）">
              <el-input v-model="form.note" maxlength="500"/>
            </el-form-item>
            <el-button v-if="can('thesis:review')" type="primary" :disabled="form.score == null || !form.comment.trim()"
                       :loading="saving" @click="approve">通过并发布</el-button>
            <el-button type="danger" plain :disabled="saving" @click="reject">驳回</el-button>
          </el-form>

          <ThesisBody v-if="detail.thesis" :thesis="detail.thesis"/>
          <el-empty v-else description="对应的稿件已被撤回、删除或重新提交"/>
        </div>
      </el-drawer>
    </template>
  </AdminBasePage>
</template>

<script setup>
import {computed, onMounted, reactive, ref} from 'vue'
import {useRoute, useRouter} from 'vue-router'
import {ElMessage} from 'element-plus'
import {adminAiGradingApi as api} from '@/api/studioApi.js'
import {userContextStore} from '@/stores/UserContextStore.js'
import ThesisBody from '@/views/studio/ThesisBody.vue'
import {attempt, confirmAction, GRADING_STATUS, shortTime, useLoader} from '@/views/studio/useStudio.js'

const route = useRoute()
const router = useRouter()
const can = userContextStore().hasAuthCode
const query = reactive({page: 1, pageSize: 10, keyword: '', status: null})
const opts = ref(null)
const {data, loading, error, load} = useLoader(async () => {
  const status = query.status === '' || query.status === undefined ? null : query.status
  const [list, o] = await Promise.all([api.page({...query, status}), api.options()])
  opts.value = o
  return list
})
const reload = () => load({keep: true})
const search = () => {
  query.page = 1
  reload()
}

const genVisible = ref(false)
const generating = ref(false)
const gen = ref({})
const openGen = (thesisId = null) => {
  gen.value = {thesisId, modelId: opts.value.models[0]?.id ?? null, promptId: opts.value.prompts[0]?.id ?? null}
  genVisible.value = true
}
const generate = async () => {
  generating.value = true
  let id
  await attempt(async () => id = await api.generate({...gen.value, promptId: gen.value.promptId || null}))
  generating.value = false
  if (id) {
    genVisible.value = false
    ElMessage.success('已生成阅卷建议')
    reload()
    open(id)
  }
}

onMounted(async () => {
  await reload()
  const tid = Number(route.query.thesisId)
  if (route.query.thesisId) {
    router.replace({query: {}})
    if (opts.value?.configured && can('aiGrading:generate') && opts.value.theses.some(t => t.id === tid)) openGen(tid)
  }
})

const visible = ref(false)
const saving = ref(false)
const detail = ref(null)
const g = computed(() => detail.value?.grading)
const form = ref({score: null, comment: '', note: ''})
const open = (id) => attempt(async () => {
  detail.value = await api.detail(id)
  form.value = {score: g.value.suggestedScore, comment: g.value.suggestedComment, note: ''}
  visible.value = true
})
const finish = async (action, msg) => {
  saving.value = true
  if (await attempt(action)) {
    ElMessage.success(msg)
    visible.value = false
  }
  saving.value = false
  reload()
}
const approve = async () => {
  if (await confirmAction('通过后将作为批阅结果发布，并通知作者。确定吗？', '发布')) {
    finish(() => api.approve({id: g.value.id, ...form.value}), '已发布批阅结果')
  }
}
const reject = () => {
  if (!form.value.note.trim()) return ElMessage.warning('请在审核备注中填写驳回原因')
  finish(() => api.reject({id: g.value.id, note: form.value.note}), '已驳回')
}
</script>

<style scoped src="../bootcamp/admin.css"></style>
