<template>
  <el-dialog :model-value="modelValue" title="添加收藏 (AI会话)" width="420px" align-center
             data-test="ai-fav-dialog" @close="cancel">
    <div class="row">
      <label for="ai-fav-remark">备注</label>
      <div class="field">
        <el-input id="ai-fav-remark" v-model="remark" type="textarea" :rows="5" maxlength="200"
                  data-test="ai-fav-remark" placeholder="请输入备注（选填，最多200字）"/>
        <small data-test="ai-fav-count">{{ remark.length }} / 200</small>
      </div>
    </div>
    <template #footer>
      <el-button data-test="ai-fav-cancel" @click="cancel">取消</el-button>
      <el-button type="primary" data-test="ai-fav-ok" :loading="saving" @click="ok">确定</el-button>
    </template>
  </el-dialog>
</template>

<script setup>
import {ref, watch} from 'vue'

const props = defineProps({
  modelValue: {type: Boolean, default: false},
  saving: {type: Boolean, default: false},
})
const emit = defineEmits(['update:modelValue', 'confirm'])
const remark = ref('')
watch(() => props.modelValue, (open) => {
  if (open) remark.value = ''
})
const cancel = () => emit('update:modelValue', false)
const ok = () => emit('confirm', remark.value.trim())
</script>

<style scoped>
.row { display: grid; grid-template-columns: auto minmax(0, 1fr); gap: 12px; align-items: start; }
.row label { padding-top: 8px; color: #606266; }
.field { position: relative; }
.field small { display: block; margin-top: 6px; text-align: right; color: #909399; font-size: 12px; }
</style>
