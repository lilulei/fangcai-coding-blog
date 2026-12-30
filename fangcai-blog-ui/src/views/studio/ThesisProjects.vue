<template>
  <StudioShell :loading="loading" :error="error" wide plain @retry="load()">
    <div v-if="data" class="editor">
      <div class="top">
        <div>
          <h1>我的项目</h1>
          <p>维护项目功能、业务场景、技术约束和参考资料。便于在论文写作中作为 AI 输入素材，进行有效的学习。</p>
          <small v-if="form.editTime" class="bc-muted">最近更新：{{ shortTime(form.editTime) }}</small>
        </div>
        <div class="bc-actions">
          <el-button @click="$router.push('/thesis')">返回论文写作</el-button>
          <el-button type="primary" :disabled="!form.name.trim()" :loading="saving" @click="save">保存项目</el-button>
        </div>
      </div>

      <section class="helper">
        <div>
          <b>AI 项目素材助手</b>
          <p>先填写项目名称和内容，再把整理后的经历交给论文提纲场景使用。</p>
        </div>
        <el-button type="primary" round @click="goGenerate">去生成</el-button>
      </section>

      <div class="picker" v-if="data.length">
        <el-select :model-value="form.id" placeholder="选择已有项目" clearable @change="select">
          <el-option v-for="p in data" :key="p.id" :label="p.name" :value="p.id"/>
        </el-select>
        <el-button @click="blank">新建项目</el-button>
        <el-button v-if="form.id" type="danger" plain @click="remove">删除</el-button>
      </div>

      <el-form label-position="top">
        <el-form-item label="项目名">
          <el-input v-model="form.name" maxlength="100" show-word-limit/>
        </el-form-item>
        <div class="pair">
          <el-form-item label="担任角色"><el-input v-model="form.roleName" maxlength="64" placeholder="选填"/></el-form-item>
          <el-form-item label="项目周期"><el-input v-model="form.period" maxlength="64" placeholder="选填"/></el-form-item>
        </div>
        <el-form-item>
          <template #label>
            项目内容
            <span class="count">{{ words }} / 3000</span>
          </template>
          <el-radio-group v-model="mode" size="small" class="mode">
            <el-radio-button value="title">标题</el-radio-button>
            <el-radio-button value="edit">正文</el-radio-button>
            <el-radio-button value="preview">预览</el-radio-button>
          </el-radio-group>
          <el-input v-if="mode === 'title'" v-model="form.name" maxlength="100"/>
          <el-input v-else-if="mode === 'edit'" v-model="form.summary" type="textarea" :rows="16" maxlength="3000"
                    placeholder="请填写你的项目功能说明、业务场景说明、关键模块介绍等内容"/>
          <div v-else class="preview">
            <MarkdownView id="thesis-project-preview" :content="form.summary || '暂无内容'"/>
          </div>
        </el-form-item>
      </el-form>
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
const goGenerate = () => router.push('/ai-chat')
</script>

<style scoped>
.editor { background: #fff; border-radius: 12px; padding: 24px; }
.top { display: flex; justify-content: space-between; gap: 16px; align-items: flex-start; }
.top h1 { margin: 0 0 8px; font-size: 22px; }
.top p { margin: 0 0 6px; color: #606266; }
.helper { display: flex; justify-content: space-between; gap: 16px; align-items: center; margin: 20px 0; padding: 16px 18px; border-radius: 12px; background: #eef4ff; }
.helper p { margin: 6px 0 0; color: #606266; font-size: 13px; }
.picker { display: flex; gap: 8px; margin-bottom: 16px; }
.pair { display: grid; grid-template-columns: 1fr 1fr; gap: 0 12px; }
.count { margin-left: 8px; color: #909399; font-weight: 400; }
.mode { margin-bottom: 10px; }
.preview { min-height: 280px; padding: 12px; border: 1px solid #ebeef5; border-radius: 8px; }
@media (max-width: 720px) {
  .top, .helper, .picker, .pair { display: flex; flex-direction: column; }
}
</style>
