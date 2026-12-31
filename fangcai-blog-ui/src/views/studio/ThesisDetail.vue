<template>
  <StudioShell :loading="loading" :error="error" back="/thesis" @retry="load()">
    <div v-if="doc" class="bc-panel st-stack">
      <div class="bc-head head">
        <div class="bc-actions">
          <el-button @click="$router.push('/thesis')">← 返回</el-button>
          <el-tag :type="THESIS_STATUS[doc.status][1]" data-test="thesis-status">{{ THESIS_STATUS[doc.status][0] }}</el-tag>
          <span class="bc-muted" data-test="save-state">
            {{ words }} 字 · {{ doc.status === 0 ? (dirty ? '有未保存的修改' : '已保存') : `提交于 ${shortTime(doc.submitTime)}` }}
          </span>
        </div>
        <div class="bc-actions">
          <template v-if="doc.status === 0">
            <el-button :disabled="!dirty || busy" @click="save">保存草稿</el-button>
            <el-button type="primary" :loading="busy" @click="submit">提交批阅</el-button>
          </template>
          <el-button v-else :loading="busy" @click="reopen">{{ doc.status === 1 ? '撤回修改' : '修改后重新提交' }}</el-button>
          <el-button data-test="thesis-write-ai" @click="openScene('论文写作智能体')">论文写作智能体</el-button>
          <el-button data-test="thesis-review-ai" @click="openScene('论文批注智能体')">论文批注智能体</el-button>
        </div>
      </div>

      <el-alert v-if="doc.status === 1" type="info" :closable="false" show-icon
                title="论文正在等待批阅，完成后会通过站内信通知你。"/>
      <section v-if="doc.review" class="st-box st-review" data-test="review-box">
        <div class="bc-head head">
          <h4>{{ doc.status === 2 ? '批阅结果' : '上次批阅结果' }} <span class="bc-muted">{{ shortTime(doc.review.time) }}</span></h4>
          <span class="st-score">{{ doc.review.score }}<small> / 100</small></span>
        </div>
        <p class="cm-text">{{ doc.review.comment }}</p>
      </section>

      <el-form v-if="doc.status === 0" label-position="top">
        <el-form-item label="论文题目" required><el-input v-model="form.title" maxlength="128"/></el-form-item>
        <el-form-item label="项目背景">
          <el-select v-model="form.projectId" clearable placeholder="不关联项目" no-data-text="还没有项目背景">
            <el-option v-for="p in projects" :key="p.id" :label="p.name" :value="p.id"/>
          </el-select>
        </el-form-item>
        <el-collapse v-if="project?.summary" class="ref">
          <el-collapse-item title="查看项目背景参考" name="p"><p class="cm-text">{{ project.summary }}</p></el-collapse-item>
        </el-collapse>
        <el-form-item label="摘要">
          <el-input v-model="form.summary" type="textarea" :rows="3" maxlength="1000" show-word-limit/>
        </el-form-item>
        <el-form-item label="正文">
          <el-input v-model="form.content" type="textarea" :autosize="{minRows: 14}" maxlength="20000" show-word-limit
                    :placeholder="`至少 ${MIN_SUBMIT_WORDS} 字可提交批阅`"/>
        </el-form-item>
      </el-form>
      <template v-else>
        <h1>{{ doc.title }}</h1>
        <ThesisBody :thesis="doc"/>
      </template>
    </div>
  </StudioShell>
</template>

<script setup>
import {computed, onBeforeUnmount, onMounted, ref} from 'vue'
import {onBeforeRouteLeave, onBeforeRouteUpdate, useRoute, useRouter} from 'vue-router'
import {ElMessage} from 'element-plus'
import {thesisApi} from '@/api/studioApi.js'
import StudioShell from './StudioShell.vue'
import ThesisBody from './ThesisBody.vue'
import {attempt, confirmAction, countWords, isValidId, MIN_SUBMIT_WORDS, shortTime, THESIS_STATUS, useAuthReload, useLoader} from './useStudio.js'

const route = useRoute()
const router = useRouter()
const doc = ref(null)
const openScene = (scene) => router.push({path: '/ai-chat', query: {scene, thesisId: String(doc.value.id)}})
const form = ref({})
const projects = ref([])
const saved = ref('')
const busy = ref(false)

const payload = () => ({id: doc.value.id, title: form.value.title.trim(), projectId: form.value.projectId || null,
  summary: form.value.summary, content: form.value.content})
const dirty = computed(() => doc.value?.status === 0 && JSON.stringify(payload()) !== saved.value)
const words = computed(() => doc.value.status === 0 ? countWords(form.value.content) : doc.value.wordCount)
const project = computed(() => projects.value.find(p => p.id === form.value.projectId))

const fetchDoc = async () => {
  const id = route.params.id
  if (!isValidId(id)) throw new Error('论文不存在')
  const [d, list] = await Promise.all([thesisApi.detail(id), thesisApi.projects()])
  if (id !== route.params.id) return null
  projects.value = list
  doc.value = d
  form.value = {title: d.title, projectId: d.project?.id ?? null, summary: d.summary, content: d.content}
  saved.value = JSON.stringify(payload())
  return true
}
const {loading, error, load} = useLoader(fetchDoc)
const userStore = useAuthReload(() => {
  doc.value = null
  load()
}, () => [route.params.id])

const persist = async () => {
  if (!dirty.value) return true
  const body = payload()
  if (!body.title) {
    ElMessage.warning('请输入论文题目')
    return false
  }
  const ok = await attempt(() => thesisApi.update(body))
  if (ok) saved.value = JSON.stringify(body)
  return ok
}
const run = async (fn) => {
  if (busy.value) return
  busy.value = true
  await fn()
  busy.value = false
}
const save = () => run(async () => {
  if (dirty.value && await persist()) ElMessage.success('草稿已保存')
})
const submit = async () => {
  if (words.value < MIN_SUBMIT_WORDS) return ElMessage.warning(`正文至少 ${MIN_SUBMIT_WORDS} 字才能提交批阅`)
  if (!await confirmAction('提交后批阅人可以看到这篇论文和关联的项目背景，并可能借助 AI 辅助评审。确定提交吗？', '提交')) return
  await run(async () => {
    if (await persist() && await attempt(() => thesisApi.submit(doc.value.id))) {
      ElMessage.success('已提交批阅')
      await load({keep: true})
    }
  })
}
const reopen = async () => {
  const msg = doc.value.status === 1 ? '撤回后论文回到编辑中，需要重新提交。确定撤回吗？' : '论文将回到编辑中，本次批阅结果会保留供参考。确定修改吗？'
  if (!await confirmAction(msg, '确定')) return
  await run(async () => {
    await attempt(() => thesisApi.reopen(doc.value.id))
    await load({keep: true})
  })
}

const guard = () => !dirty.value || !userStore.isLogin() || confirmAction('有未保存的修改，确定离开吗？', '离开')
onBeforeRouteLeave(guard)
onBeforeRouteUpdate(guard)
const onKey = (e) => {
  if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === 's' && doc.value?.status === 0) {
    e.preventDefault()
    save()
  }
}
const onUnload = (e) => {
  if (dirty.value) e.preventDefault()
}
onMounted(() => {
  window.addEventListener('keydown', onKey)
  window.addEventListener('beforeunload', onUnload)
})
onBeforeUnmount(() => {
  window.removeEventListener('keydown', onKey)
  window.removeEventListener('beforeunload', onUnload)
})
</script>

<style scoped>
.head {
  margin-bottom: 0;
}

h1 {
  margin: 0;
  font-size: 22px;
  overflow-wrap: anywhere;
}

.ref {
  margin: -6px 0 16px;
}
</style>
