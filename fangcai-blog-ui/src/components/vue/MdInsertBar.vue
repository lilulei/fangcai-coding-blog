<template>
  <div class="md-insert" data-test="md-insert">
    <el-button size="small" data-test="insert-file" @click="pickFile">插入文件</el-button>
    <el-button size="small" data-test="insert-video" @click="pickVideo">插入视频</el-button>
    <el-button size="small" data-test="insert-mindmap" @click="insertMind">插入脑图</el-button>
    <span class="hint">文件和视频上传后写入 Markdown 链接。保存文章或试题时会记下引用。脑图用 mindmap 代码块，阅读页会显示播放器和脑图。</span>
    <input ref="file" type="file" accept="video/mp4,video/webm,.mp4,.webm" hidden @change="onVideo"/>
    <input ref="doc" type="file" accept=".png,.jpg,.jpeg,.gif,.webp,.pdf,.doc,.docx" hidden @change="onDoc"/>
  </div>
</template>

<script setup>
import {ref} from 'vue'
import {ElMessage, ElMessageBox} from 'element-plus'
import {adminMediaApi, mediaUrl} from '@/api/communityApi.js'
import {loadMediaLimits, overLimitMessage} from '@/components/vue/mediaLimits.js'

const props = defineProps({modelValue: {type: String, default: ''}})
const emit = defineEmits(['update:modelValue'])
const file = ref()
const doc = ref()

const append = (chunk) => {
  const cur = props.modelValue || ''
  const gap = cur && !cur.endsWith('\n') ? '\n\n' : (cur ? '\n' : '')
  emit('update:modelValue', cur + gap + chunk + '\n')
}

const insertUploaded = (picked, saved) => {
  const url = mediaUrl(saved.url)
  const name = picked.name.replace(/\.[^.]+$/, '')
  if (/\.(pdf|docx?)$/i.test(picked.name)) append(`[${picked.name}](${url})`)
  else append(`![${name}](${url})`)
}

const pickFile = () => doc.value?.click()

const pickVideo = async () => {
  try {
    await ElMessageBox.confirm('上传本地视频，或填写已有的视频地址。', '插入视频', {
      confirmButtonText: '上传文件',
      cancelButtonText: '填写地址',
      distinguishCancelAndClose: true,
    })
    file.value?.click()
  } catch (action) {
    if (action !== 'cancel') return
    const {value} = await ElMessageBox.prompt('填写 mp4 或 webm 地址', '视频地址', {
      inputPlaceholder: '/sample-reader.mp4',
      inputValidator: (v) => /\.(mp4|webm|ogg)(\?|$)/i.test(v || '') ? true : '请填写视频地址',
    }).catch(() => ({value: ''}))
    if (value) append(`![视频](${value.trim()})`)
  }
}

const onVideo = async (e) => {
  const picked = e.target.files?.[0]
  e.target.value = ''
  if (!picked) return
  try {
    const over = overLimitMessage(picked, await loadMediaLimits())
    if (over) {
      ElMessage.error(over)
      return
    }
    const saved = await adminMediaApi.upload(picked)
    insertUploaded(picked, saved)
    ElMessage.success('视频已插入')
  } catch (err) {
    ElMessage.error(err.message || '视频上传失败')
  }
}

const onDoc = async (e) => {
  const picked = e.target.files?.[0]
  e.target.value = ''
  if (!picked) return
  try {
    const over = overLimitMessage(picked, await loadMediaLimits())
    if (over) {
      ElMessage.error(over)
      return
    }
    const saved = await adminMediaApi.upload(picked)
    insertUploaded(picked, saved)
    ElMessage.success('文件已插入')
  } catch (err) {
    ElMessage.error(err.message || '文件上传失败')
  }
}

const insertMind = () => {
  append('```mindmap\n主题\n  分支一\n  分支二\n```')
}
</script>

<style scoped>
.md-insert { display: flex; flex-wrap: wrap; align-items: center; gap: 8px; margin: 0 0 8px; }
.hint { color: #909399; font-size: 12px; }
</style>
