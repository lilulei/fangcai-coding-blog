<template>
  <el-dialog :model-value="modelValue" title="请先完善项目素材" width="420px" align-center
             data-test="project-material-gate" @close="close">
    <div class="gate">
      <span class="icon" aria-hidden="true">!</span>
      <p>{{ MATERIAL_HINT }}</p>
    </div>
    <template #footer>
      <el-button type="primary" data-test="go-maintain" @click="go">去维护</el-button>
    </template>
  </el-dialog>
</template>

<script setup>
import {MATERIAL_HINT} from '@/views/studio/projectMaterials.js'
import {openProjectDock} from '@/views/studio/studyDock.js'

defineProps({modelValue: {type: Boolean, default: false}})
const emit = defineEmits(['update:modelValue'])
const close = () => emit('update:modelValue', false)
const go = () => {
  close()
  openProjectDock()
}
</script>

<style scoped>
.gate { display: flex; gap: 12px; align-items: flex-start; }
.icon {
  flex: none; width: 22px; height: 22px; border-radius: 50%;
  background: #e6a23c; color: #fff; display: inline-flex; align-items: center; justify-content: center;
  font-weight: 700; font-size: 14px;
}
.gate p { margin: 0; line-height: 1.7; color: #303133; }
</style>
