<template>
  <div class="picture-upload">
    <el-image
        v-if="modelValue"
        :src="pictureSrc(modelValue)"
        :alt="previewAlt"
        class="cover-preview"
        fit="scale-down"
        :preview-src-list="[pictureSrc(modelValue)]"
        :hide-on-click-modal="true"
    />
    <p v-else class="empty">尚未上传图片</p>
    <div class="actions">
      <el-button type="primary" :loading="uploading" :data-test="uploadTest" @click="picker?.click()">
        {{ modelValue ? '更换图片' : '上传图片' }}
      </el-button>
      <el-button v-if="modelValue" data-test="picture-clear" @click="clear">清除</el-button>
    </div>
    <p class="hint">上传 PNG、JPG、GIF 或 WebP。{{ limitHint }}</p>
    <input
        ref="picker"
        type="file"
        hidden
        accept=".png,.jpg,.jpeg,.gif,.webp"
        :data-test="inputTest"
        @change="onPick"
    />
    <input type="hidden" :value="modelValue" :data-test="valueTest"/>
  </div>
</template>

<script setup>
import {onMounted, ref} from 'vue'
import {ElMessage} from 'element-plus'
import {adminMediaApi, pictureSrc} from '@/api/communityApi.js'
import {limitLabel, loadMediaLimits, overLimitMessage} from '@/components/vue/mediaLimits.js'

const props = defineProps({
  modelValue: {type: String, default: ''},
  previewAlt: {type: String, default: '图片预览'},
  uploadTest: {type: String, default: 'picture-upload'},
  inputTest: {type: String, default: 'picture-input'},
  valueTest: {type: String, default: 'picture-value'},
})
const emit = defineEmits(['update:modelValue'])

const picker = ref()
const uploading = ref(false)
const limitHint = ref('')

onMounted(async () => {
  try {
    const limits = await loadMediaLimits()
    limitHint.value = `单张不超过 ${limitLabel(limits.maxFileSize)}。`
  } catch (e) {
    limitHint.value = '大小上限读取失败时，以上传接口校验为准。'
  }
})

const clear = () => emit('update:modelValue', '')

const onPick = async (e) => {
  const picked = e.target.files?.[0]
  e.target.value = ''
  if (!picked) return
  if (!/\.(png|jpe?g|gif|webp)$/i.test(picked.name)) {
    ElMessage.error('只能上传 PNG、JPG、GIF 或 WebP 图片')
    return
  }
  uploading.value = true
  try {
    const over = overLimitMessage(picked, await loadMediaLimits())
    if (over) {
      ElMessage.error(over)
      return
    }
    const saved = await adminMediaApi.upload(picked)
    const url = saved?.url || ''
    if (!url) {
      ElMessage.error('上传成功但没有返回地址')
      return
    }
    if (url.length > 255) {
      ElMessage.error('图片地址超过 255 个字符，无法写入')
      return
    }
    emit('update:modelValue', url)
    ElMessage.success('图片已上传')
  } catch (err) {
    ElMessage.error(err.message || '图片上传失败')
  } finally {
    uploading.value = false
  }
}
</script>

<style scoped>
.picture-upload {
  width: 100%;
}

.cover-preview {
  padding-top: 5px;
  display: block;
  width: 120px;
  height: 100px;
  object-fit: scale-down;
}

.empty {
  margin: 0 0 8px;
  color: #909399;
  font-size: 13px;
}

.actions {
  display: flex;
  gap: 8px;
  margin-top: 8px;
}

.hint {
  margin: 8px 0 0;
  color: #909399;
  font-size: 12px;
}
</style>
