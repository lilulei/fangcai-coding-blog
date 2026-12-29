<template>
  <StudioShell :loading="loading" :error="error" @retry="load()">
    <div v-if="data" class="bc-panel">
      <div class="bc-head">
        <h2>项目背景 <span class="bc-muted">整理可复用的项目经历，仅自己和批阅人可见</span></h2>
        <el-button type="primary" @click="open()">新建项目</el-button>
      </div>
      <el-empty v-if="!data.length" description="还没有项目背景">
        <el-button type="primary" @click="open()">添加第一个项目</el-button>
      </el-empty>
      <div class="grid">
        <article v-for="p in data" :key="p.id" class="card" data-test="project-item">
          <div class="cm-title">{{ p.name }}</div>
          <div class="cm-meta bc-muted">
            <el-tag v-if="p.roleName" size="small" type="warning">{{ p.roleName }}</el-tag>
            <span v-if="p.period">{{ p.period }}</span>
          </div>
          <p :class="['cm-text', 'desc', {'bc-muted': !p.summary}]">{{ p.summary || '暂未填写项目背景' }}</p>
          <div class="cm-meta bc-muted">关联 {{ p.thesisCount }} 篇论文 · {{ shortTime(p.editTime) }}</div>
          <div class="bc-actions">
            <el-button size="small" type="primary" plain @click="$router.push({path: '/thesis', query: {projectId: p.id}})">用它写论文</el-button>
            <el-button size="small" @click="open(p)">编辑</el-button>
            <el-button link type="danger" size="small" @click="remove(p)">删除</el-button>
          </div>
        </article>
      </div>

      <el-dialog v-model="visible" :title="form.id ? '编辑项目' : '新建项目'" width="min(560px, 92vw)" :close-on-click-modal="false">
        <el-form label-position="top">
          <el-form-item label="项目名称" required><el-input v-model="form.name" maxlength="100"/></el-form-item>
          <div class="pair">
            <el-form-item label="担任角色"><el-input v-model="form.roleName" maxlength="64" placeholder="例如：项目经理"/></el-form-item>
            <el-form-item label="项目周期"><el-input v-model="form.period" maxlength="64" placeholder="例如：2025 年 3 月至 9 月"/></el-form-item>
          </div>
          <el-form-item label="项目背景与职责">
            <el-input v-model="form.summary" type="textarea" :rows="7" maxlength="3000" show-word-limit
                      placeholder="项目目标、规模、技术栈和你负责的工作"/>
          </el-form-item>
        </el-form>
        <template #footer>
          <el-button @click="visible = false">取消</el-button>
          <el-button type="primary" :disabled="!form.name.trim()" :loading="saving" @click="save">保存</el-button>
        </template>
      </el-dialog>
    </div>
  </StudioShell>
</template>

<script setup>
import {ref} from 'vue'
import {ElMessage} from 'element-plus'
import {thesisApi} from '@/api/studioApi.js'
import StudioShell from './StudioShell.vue'
import {attempt, confirmAction, shortTime, useAuthReload, useLoader} from './useStudio.js'

const {data, loading, error, load} = useLoader(() => thesisApi.projects())
useAuthReload(() => load())

const visible = ref(false)
const saving = ref(false)
const blank = () => ({id: null, name: '', roleName: '', period: '', summary: ''})
const form = ref(blank())
const open = (p) => {
  form.value = p ? {...p} : blank()
  visible.value = true
}
const save = async () => {
  saving.value = true
  const f = form.value
  if (await attempt(() => f.id ? thesisApi.updateProject(f) : thesisApi.createProject(f))) {
    ElMessage.success('项目已保存')
    visible.value = false
    load({keep: true})
  }
  saving.value = false
}
const remove = async (p) => {
  const hint = p.thesisCount ? `关联的 ${p.thesisCount} 篇论文会保留，但不再关联该项目。` : ''
  if (!await confirmAction(`确定删除项目「${p.name}」吗？${hint}`)) return
  if (await attempt(() => thesisApi.deleteProject(p.id))) {
    ElMessage.success('已删除')
    load({keep: true})
  }
}
</script>

<style scoped>
.grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(min(320px, 100%), 1fr));
  gap: 16px;
}

.card {
  display: flex;
  flex-direction: column;
  gap: 10px;
  padding: 16px;
  border: 1px solid #e8eaee;
  border-radius: 10px;
}

.desc {
  flex: 1;
  max-height: 170px;
  overflow: auto;
}

.pair {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
  gap: 0 12px;
}
</style>
