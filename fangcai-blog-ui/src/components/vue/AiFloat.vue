<template>
  <button type="button" class="ai-float" data-test="ai-float" aria-label="打开学习智能体" @click="open">
    <AiAgentMark kind="learn" label="学习智能体" compact/>
  </button>
</template>

<script setup>
import {useRouter} from 'vue-router'
import {ElMessage} from 'element-plus'
import {aiApi} from '@/api/studioApi.js'
import AiAgentMark from '@/components/vue/AiAgentMark.vue'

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
  right: 20px;
  bottom: 82px;
  z-index: 20;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 0;
  border: 0;
  background: transparent;
  cursor: pointer;
  transition: transform .24s ease;
}
.ai-float:hover { transform: translateY(-4px); }
.ai-float:active { transform: scale(.97); }
@media (max-width: 768px) {
  .ai-float { right: 16px; bottom: 70px; }
}
@media (prefers-reduced-motion: reduce) {
  .ai-float { transition: none; }
}
</style>
