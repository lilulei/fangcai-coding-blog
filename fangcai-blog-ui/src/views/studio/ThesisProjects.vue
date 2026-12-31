<template>
  <StudioShell :loading="loading" :error="error" wide plain @retry="load()">
    <div v-if="data" class="editor">
      <div class="top">
        <div>
          <h1>我的项目</h1>
          <p>维护项目功能、业务场景、技术约束等资料，便于在日常学习中作为 AI 输入数据源，进行高质量的学习。</p>
          <small v-if="form.editTime" class="bc-muted">最近更新：{{ shortTime(form.editTime) }}</small>
        </div>
        <div class="bc-actions">
          <el-button @click="$router.push('/thesis')">返回论文写作</el-button>
          <el-button type="primary" class="purple" :disabled="!form.name.trim()" :loading="saving" @click="save">保存项目</el-button>
        </div>
      </div>

      <section class="helper">
        <div>
          <b>AI 项目素材助手</b>
          <p>先填写项目名称，即可让 AI 协助你从零补全项目数据、业务场景和关键模块，形成可用项目素材。</p>
        </div>
        <el-button type="primary" round class="purple" @click="goGenerate">去生成</el-button>
      </section>

      <div class="name-row">
        <label>项目名</label>
        <el-input v-model="form.name" maxlength="25" placeholder="请输入项目名"/>
        <span class="count">{{ form.name.length }} / 25</span>
      </div>
      <div class="content-head">
        <b>项目内容</b>
        <span class="count">支持 Markdown，建议维护功能说明、业务场景、关键模块与技术上下文。 {{ words }} / 65000</span>
      </div>
      <div class="editor-box">
        <div class="mode">
          <button type="button" @click="mode = 'edit'">标题</button>
          <button type="button" :class="{on: mode === 'edit'}" @click="insertBold">加粗</button>
          <button type="button" :class="{on: mode === 'preview'}" @click="mode = 'preview'">预览</button>
        </div>
            <el-input v-if="mode !== 'preview'" v-model="form.summary" type="textarea" :rows="16" maxlength="65000"
                      placeholder="请维护你的项目功能说明、业务场景说明、关键模块介绍等内容"/>
        <div v-else class="preview">
          <MarkdownView id="thesis-project-preview" :content="form.summary || '暂无内容'"/>
        </div>
      </div>
      <details class="extra">
        <summary>更多项目信息</summary>
        <div class="picker" v-if="data.length">
          <el-select :model-value="form.id" placeholder="选择已有项目" clearable @change="select">
            <el-option v-for="p in data" :key="p.id" :label="p.name" :value="p.id"/>
          </el-select>
          <el-button @click="blank">新建项目</el-button>
          <el-button v-if="form.id" type="danger" plain @click="remove">删除</el-button>
        </div>
        <div class="pair">
          <el-form-item label="担任角色"><el-input v-model="form.roleName" maxlength="64" placeholder="选填"/></el-form-item>
          <el-form-item label="项目周期"><el-input v-model="form.period" maxlength="64" placeholder="选填"/></el-form-item>
        </div>
      </details>
    </div>
  </StudioShell>
</template>

<script setup>
import {computed, ref} from 'vue'
import {useRouter} from 'vue-router'
import {ElMessage} from 'element-plus'
import {thesisApi} from '@/api/studioApi.js'
import StudioShell from './StudioShell.vue'
import MarkdownView from '@/views/bootcamp/MarkdownView.vue'
import {attempt, confirmAction, countWords, shortTime, useAuthReload, useLoader} from './useStudio.js'

const router = useRouter()
const mode = ref('edit')
const saving = ref(false)
const empty = () => ({id: null, name: '', roleName: '', period: '', summary: '', editTime: null})
const form = ref(empty())
const {data, loading, error, load} = useLoader(async () => {
  const list = await thesisApi.projects()
  if (list.length && !form.value.id) form.value = {...list[0]}
  return list
})
useAuthReload(() => load())
const words = computed(() => countWords(form.value.summary))
const insertBold = () => {
  mode.value = 'edit'
  form.value.summary = `${form.value.summary || ''}**加粗文字**`
}
const blank = () => {
  form.value = empty()
  mode.value = 'edit'
}
const select = (id) => {
  const p = data.value.find(x => x.id === id)
  form.value = p ? {...p} : empty()
}
const save = async () => {
  saving.value = true
  const f = form.value
  const ok = await attempt(async () => {
    if (f.id) await thesisApi.updateProject(f)
    else form.value.id = await thesisApi.createProject(f)
  })
  if (ok) {
    ElMessage.success('项目已保存')
    await load({keep: true})
    if (form.value.id) select(form.value.id)
  }
  saving.value = false
}
const remove = async () => {
  if (!form.value.id) return
  if (!await confirmAction(`确定删除项目「${form.value.name}」吗？`)) return
  if (await attempt(() => thesisApi.deleteProject(form.value.id))) {
    ElMessage.success('已删除')
    blank()
    await load({keep: true})
  }
}
const goGenerate = async () => {
  if (!form.value.name.trim()) {
    ElMessage.warning('请先填写项目名')
    return
  }
  if (!form.value.id) {
    saving.value = true
    const ok = await attempt(async () => {
      form.value.id = await thesisApi.createProject(form.value)
    })
    saving.value = false
    if (!ok) return
    await load({keep: true})
  }
  router.push({path: '/ai-chat', query: {scene: '项目素材智能体', projectId: String(form.value.id)}})
}
</script>

<style scoped>
.editor { background: #fff; border-radius: 12px; padding: 24px; }
.purple { --el-button-bg-color: #6d5efc; --el-button-border-color: #6d5efc; --el-button-hover-bg-color: #8578ff; --el-button-hover-border-color: #8578ff; }
.editor :deep(.el-form-item__content) { width: 100%; }
.top { display: flex; justify-content: space-between; gap: 16px; align-items: flex-start; }
.top h1 { margin: 0 0 8px; font-size: 22px; }
.top p { margin: 0 0 6px; color: #606266; }
.helper { display: flex; justify-content: space-between; gap: 16px; align-items: center; margin: 20px 0; padding: 16px 18px; border-radius: 12px; background: #eef4ff; }
.helper p { margin: 6px 0 0; color: #606266; font-size: 13px; }
.picker { display: flex; gap: 8px; margin: 12px 0; }
.pair { display: grid; grid-template-columns: 1fr 1fr; gap: 0 12px; }
.count { color: #909399; font-weight: 400; font-size: 12px; white-space: nowrap; }
.name-row { display: grid; grid-template-columns: auto minmax(0, 1fr) auto; gap: 12px; align-items: center; margin-bottom: 14px; }
.name-row label, .content-head b { color: #303133; font-size: 14px; }
.content-head { display: flex; justify-content: space-between; gap: 12px; align-items: center; margin-bottom: 8px; }
.editor-box { width: 100%; border: 1px solid #ebeef5; border-radius: 8px; overflow: hidden; }
.editor-box :deep(.el-textarea), .editor-box :deep(textarea) { width: 100%; }
.mode { display: flex; gap: 8px; padding: 8px 10px; border-bottom: 1px solid #f0f2f5; background: #fafafa; }
.mode button { border: 0; background: none; color: #606266; cursor: pointer; }
.mode button.on { color: #409eff; }
.preview { min-height: 280px; padding: 12px; }
.extra { margin-top: 8px; color: #909399; font-size: 13px; }
.extra summary { cursor: pointer; }
@media (max-width: 720px) {
  .top, .helper, .picker, .pair { display: flex; flex-direction: column; }
}
</style>
