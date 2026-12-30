<template>
  <CommunityShell :loading="loading" :error="error" wide back="/mind-map" @retry="load()">
    <div v-if="doc" class="bc-panel">
      <div class="bc-head">
        <div class="bc-actions">
          <el-button @click="$router.push('/mind-map')">← 返回</el-button>
          <el-input v-model="doc.title" class="title" maxlength="100" aria-label="导图标题" placeholder="导图标题"/>
          <el-select v-model="doc.categoryId" class="cm-filter" placeholder="未分类" clearable aria-label="知识分类">
            <el-option v-for="c in cates" :key="c.id" :label="c.title" :value="c.id"/>
          </el-select>
        </div>
        <div class="bc-actions">
          <span class="bc-muted" data-test="save-state">{{ count }} 个节点 · {{ dirty ? '有未保存的修改' : '已保存' }}</span>
          <el-button type="primary" :disabled="!dirty" :loading="saving" @click="save">保存</el-button>
        </div>
      </div>

      <div class="bc-actions tools">
        <el-button @click="addChild">添加子节点</el-button>
        <el-button :disabled="!current.parent" @click="addSibling">添加同级</el-button>
        <el-button @click="rename(current.node)">重命名</el-button>
        <el-button :disabled="current.index <= 0" @click="move(-1)">上移</el-button>
        <el-button :disabled="!current.parent || current.index >= current.parent.children.length - 1" @click="move(1)">下移</el-button>
        <el-button type="danger" plain :disabled="!current.parent" @click="remove">删除节点</el-button>
        <span class="zoom">
          <el-button :disabled="zoom <= 0.5" aria-label="缩小" @click="setZoom(-0.1)">−</el-button>
          <el-button @click="zoom = 1">{{ Math.round(zoom * 100) }}%</el-button>
          <el-button :disabled="zoom >= 1.6" aria-label="放大" @click="setZoom(0.1)">+</el-button>
        </span>
      </div>

      <div class="canvas">
        <div class="stage" :style="{zoom}">
          <MindMapNode :node="doc.root" :depth="1"/>
        </div>
      </div>
      <p class="bc-muted tip">单击选中节点，双击重命名；选中后按 Tab 添加子节点、Enter 添加同级、Delete 删除，Ctrl+S 保存。</p>
    </div>
  </CommunityShell>
</template>

<script setup>
import {computed, onBeforeUnmount, onMounted, provide, ref} from 'vue'
import {onBeforeRouteLeave, onBeforeRouteUpdate, useRoute} from 'vue-router'
import {ElMessage, ElMessageBox} from 'element-plus'
import communityApi from '@/api/communityApi.js'
import CommunityShell from './CommunityShell.vue'
import MindMapNode from './MindMapNode.vue'
import {attempt, confirmAction, isValidId, useAuthReload, useLoader} from './useCommunity.js'

// 与后端 MindMapTree 的限制一致
const MAX_NODES = 300
const MAX_DEPTH = 10

const route = useRoute()
const doc = ref(null)
const cates = ref([])
const selected = ref(0)
const saved = ref('')
const saving = ref(false)
const zoom = ref(1)
let seq = 0
let asking = false

const withKeys = (n) => ({key: ++seq, text: n.text, collapsed: !!n.collapsed, children: (n.children || []).map(withKeys)})
const strip = (n) => ({text: n.text, collapsed: n.collapsed && n.children.length > 0, children: n.children.map(strip)})
const payload = () => ({id: doc.value.id, title: doc.value.title.trim(), categoryId: doc.value.categoryId || null, root: strip(doc.value.root)})
const dirty = computed(() => !!doc.value && JSON.stringify(payload()) !== saved.value)
const size = (n) => 1 + n.children.reduce((s, c) => s + size(c), 0)
const count = computed(() => size(doc.value.root))

const find = (node, parent = null, index = 0, depth = 1) => {
  if (node.key === selected.value) return {node, parent, index, depth}
  for (let i = 0; i < node.children.length; i++) {
    const hit = find(node.children[i], node, i, depth + 1)
    if (hit) return hit
  }
  return null
}
const current = computed(() => find(doc.value.root) || {node: doc.value.root, parent: null, index: 0, depth: 1})

const {loading, error, load} = useLoader(async () => {
  doc.value = null
  const id = route.params.id
  if (!isValidId(id)) throw new Error('思维导图不存在')
  const [d, list] = await Promise.all([communityApi.mindMap(id), communityApi.categories()])
  if (id !== route.params.id) return null
  cates.value = list
  doc.value = {id: d.id, title: d.title, categoryId: d.categoryId, root: withKeys(d.root)}
  selected.value = doc.value.root.key
  saved.value = JSON.stringify(payload())
  return true
})
const userStore = useAuthReload(() => load(), () => [route.params.id])

const ask = async (title, value = '') => {
  asking = true
  try {
    const res = await ElMessageBox.prompt('', title, {
      inputValue: value, inputPlaceholder: '输入节点文字', confirmButtonText: '确定', cancelButtonText: '取消',
      inputValidator: (v) => {
        const t = (v || '').trim()
        return !t ? '节点文字不能为空' : t.length > 100 ? '节点文字不能超过 100 字' : true
      },
    })
    return res.value.trim()
  } catch (e) {
    return null
  } finally {
    asking = false
  }
}

const insert = async (parent, index, depth) => {
  if (count.value >= MAX_NODES) return ElMessage.warning(`最多 ${MAX_NODES} 个节点`)
  if (depth > MAX_DEPTH) return ElMessage.warning(`最多 ${MAX_DEPTH} 层`)
  const text = await ask('添加节点')
  if (!text) return
  const node = withKeys({text})
  parent.children.splice(index, 0, node)
  parent.collapsed = false
  selected.value = node.key
}
const addChild = () => insert(current.value.node, current.value.node.children.length, current.value.depth + 1)
const addSibling = () => current.value.parent && insert(current.value.parent, current.value.index + 1, current.value.depth)
const rename = async (node) => {
  const text = await ask('重命名节点', node.text)
  if (text) node.text = text
}
const move = (step) => {
  const {parent, index, node} = current.value
  parent.children.splice(index, 1)
  parent.children.splice(index + step, 0, node)
}
const remove = async () => {
  const {parent, index, node} = current.value
  if (!parent) return
  if (node.children.length) {
    asking = true
    const ok = await confirmAction(`删除「${node.text}」及其下 ${size(node) - 1} 个节点？`)
    asking = false
    if (!ok) return
  }
  parent.children.splice(index, 1)
  selected.value = (parent.children[index] || parent.children[index - 1] || parent).key
}
const fold = (node) => {
  node.collapsed = !node.collapsed
  if (node.collapsed) selected.value = node.key
}
const setZoom = (d) => zoom.value = Math.round((zoom.value + d) * 10) / 10
provide('mindMap', {selected, select: (n) => selected.value = n.key, rename, fold})

const save = async () => {
  if (saving.value || !dirty.value) return
  const body = payload()
  if (!body.title) return ElMessage.warning('请输入导图标题')
  saving.value = true
  if (await attempt(() => communityApi.updateMindMap(body))) {
    saved.value = JSON.stringify(body)
    ElMessage.success('导图已保存')
  }
  saving.value = false
}

const guard = () => !dirty.value || !userStore.isLogin()
    || confirmAction('有未保存的修改，确定离开吗？', '离开')
onBeforeRouteLeave(guard)
onBeforeRouteUpdate(guard)

const onKey = (e) => {
  if (!doc.value || asking) return
  if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === 's') {
    e.preventDefault()
    return save()
  }
  // 只在焦点位于节点上时响应快捷键，避免干扰输入框和其他按钮
  if (!e.target.classList?.contains('mm-node')) return
  const action = {Tab: addChild, Enter: addSibling, Delete: remove, F2: () => rename(current.value.node)}[e.key]
  if (action && !e.shiftKey) {
    e.preventDefault()
    action()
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
.title {
  width: 260px;
  max-width: 100%;
}

.tools {
  padding-bottom: 14px;
}

.zoom {
  display: inline-flex;
  margin-left: auto;
}

.canvas {
  overflow: auto;
  min-height: 420px;
  max-height: 70vh;
  border: 1px solid #e8eaee;
  border-radius: 8px;
  background-color: #fafbfc;
  background-image: radial-gradient(#dfe3e8 1px, transparent 1px);
  background-size: 18px 18px;
}

.stage {
  display: inline-block;
  width: max-content;
  padding: 40px;
}

.tip {
  margin: 10px 0 0;
}
</style>
