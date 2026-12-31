<template>
  <button type="button" class="ai-float" data-test="ai-float" aria-label="打开学习智能体" @click="open">
    <AiAgentMark kind="learn" label="学习智能体" compact/>
  </button>
  <ProjectMaterialGate v-model="gate"/>
</template>

<script setup>
import {ref} from 'vue'
import {ElMessage} from 'element-plus'
import AiAgentMark from '@/components/vue/AiAgentMark.vue'
import ProjectMaterialGate from '@/components/vue/ProjectMaterialGate.vue'
import {loadMaterialsReady} from '@/views/studio/projectMaterials.js'
import {openLearnDock} from '@/views/studio/studyDock.js'
import articleApi from '@/api/articleApi.js'

const props = defineProps({
  prompt: {type: String, default: ''},
  articleId: {type: Number, default: null},
  learnCardId: {type: Number, default: null},
})
const gate = ref(false)

const open = async () => {
  try {
    const {ready} = await loadMaterialsReady()
    if (!ready) {
      gate.value = true
      return
    }
  } catch (e) {
    ElMessage.warning(e.message || '暂时无法确认项目素材')
    return
  }
  let articleTitle = ''
  if (props.articleId) {
    const article = await articleApi.getPublicArticle(props.articleId).catch(() => null)
    articleTitle = article?.title || ''
  }
  openLearnDock({articleId: props.articleId, learnCardId: props.learnCardId, articleTitle})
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
