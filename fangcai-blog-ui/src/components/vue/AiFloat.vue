<template>
  <button type="button" class="ai-float" data-test="ai-float" @click="open">
    <span>AI</span>
    <small>学习智能体</small>
  </button>
</template>

<script setup>
import {useRouter} from 'vue-router'
import {ElMessage} from 'element-plus'
import {aiApi} from '@/api/studioApi.js'

const props = defineProps({
  prompt: {type: String, default: ''},
  articleId: {type: Number, default: null},
  learnCardId: {type: Number, default: null},
})
const router = useRouter()

const open = async () => {
  try {
    const status = await aiApi.status()
    if (!status.ready) {
      ElMessage.warning(status.configured ? '暂无可用的 AI 模型，暂时不能对话' : 'AI 服务尚未配置，暂时不能对话')
    }
  } catch (e) {
    ElMessage.warning(e.message || '暂时无法确认 AI 服务状态')
  }
  const query = {scene: '学习智能体'}
  if (props.articleId) query.articleId = String(props.articleId)
  if (props.learnCardId) query.learnCardId = String(props.learnCardId)
  if (props.prompt) query.q = props.prompt
  router.push({path: '/ai-chat', query})
}
</script>

<style scoped>
.ai-float {
  position: fixed;
  right: 24px;
  bottom: 28px;
  z-index: 20;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 4px;
  width: 76px;
  padding: 10px 8px 8px;
  border: 0;
  border-radius: 18px;
  background: #fff;
  color: #409eff;
  box-shadow: 0 8px 18px rgba(64, 158, 255, .22);
  cursor: pointer;
}
.ai-float span {
  display: inline-flex;
  width: 36px;
  height: 36px;
  align-items: center;
  justify-content: center;
  border-radius: 50%;
  background: #ecf5ff;
  font-weight: 700;
}
.ai-float small { font-size: 11px; color: #606266; }
@media (max-width: 768px) {
  .ai-float { right: 12px; bottom: 16px; }
}
</style>
