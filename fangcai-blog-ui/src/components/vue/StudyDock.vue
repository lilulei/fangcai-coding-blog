<template>
  <div v-if="studyDock.open" class="dock" data-test="study-dock">
    <aside class="panel" role="dialog" :aria-label="studyDock.mode === 'project' ? '我的项目' : '学习智能体'">
      <header>
        <b>{{ studyDock.mode === 'project' ? '我的项目' : '学习智能体' }}</b>
        <button type="button" class="close" data-test="study-dock-close" aria-label="收起" @click="closeStudyDock">&gt;</button>
      </header>

      <section v-if="studyDock.mode === 'project'" class="project" data-test="project-dock">
        <div class="top">
          <div>
            <h2>我的项目</h2>
            <p>维护项目功能、业务场景、技术约束等资料，便于在日常学习中作为 AI 输入数据源，进行高质量的学习。</p>
            <small v-if="form.editTime" class="muted">最近更新：{{ shortTime(form.editTime) }}</small>
          </div>
          <div class="acts">
            <button type="button" @click="$router.push('/thesis')">返回论文写作</button>
            <button type="button" class="save" data-test="dock-save-project" :disabled="!form.name.trim() || saving" @click="save">保存项目</button>
          </div>
        </div>
        <div class="helper">
          <div>
            <b>AI 项目素材助手</b>
            <p>先填写项目名称，即可让 AI 协助你从零补全项目素材。</p>
          </div>
          <button type="button" class="save" data-test="dock-generate" @click="goGenerate">去生成</button>
        </div>
        <label class="name-row">项目名
          <input v-model="form.name" maxlength="25" data-test="dock-project-name" placeholder="请输入项目名"/>
          <span>{{ form.name.length }} / 25</span>
        </label>
        <div class="content-head">
          <b>项目内容</b>
          <span>{{ words }} / 65000</span>
        </div>
        <textarea v-model="form.summary" maxlength="65000" rows="16" data-test="dock-project-content"
                  placeholder="请维护你的项目功能说明、业务场景说明、关键模块介绍等内容"/>
      </section>

      <section v-else class="learn" data-test="learn-dock">
        <div class="stream">
          <div v-if="!messages.length && !pending" class="welcome">
            <span class="tag">秋雨 AI-学习智能体</span>
            <h3>技术+业务，秋雨AI 助你高效学习</h3>
            <p>小伙伴，你好呀！</p>
            <p>我是秋雨AI-学习智能体，我会结合你的项目素材和当前文章，讲解技术知识在业务场景中的应用方案与实现细节。</p>
            <p>在这个场景下，我是单轮对话模式，不记忆历史对话-综合效果更佳！</p>
            <p>我很便宜，每次对话仅消耗1积分，请放心使用~</p>
            <p>输入框底部有秋雨推荐的3个高质量问题哟，可供快捷使用~</p>
          </div>
          <article v-for="m in messages" :key="m.id" :class="['msg', m.role]" data-test="learn-msg">
            <MarkdownView v-if="m.role === 'assistant'" :id="'dock-md-' + m.id" :content="m.content"/>
            <p v-else>{{ m.content }}</p>
          </article>
          <article v-if="pending" class="msg user"><p>{{ pending }}</p></article>
          <article v-if="pending" class="msg assistant" data-test="learn-stream">
            <p v-if="!streamText" class="muted">正在思考…</p>
            <MarkdownView v-else id="dock-md-stream" :content="streamText"/>
          </article>
        </div>
        <p class="context" data-test="learn-context">
          <b>学习智能体</b>
          <span>关联信息</span>
          <span>文章：{{ articleTitle || '未选择' }}</span>
        </p>
        <p v-if="hint" class="hint" data-test="learn-hint">{{ hint }}</p>
        <div class="composer">
          <textarea v-model="input" maxlength="5000" rows="4" data-test="learn-input"
                    placeholder="给 秋雨 AI 发送消息（最多5000字输入）"
                    @keydown.ctrl.enter.prevent="send" @keydown.meta.enter.prevent="send"/>
          <div class="bar">
            <div class="quick">
              <button type="button" data-test="fill-study-apply" @click="fill(STUDY_APPLY_FILL)">技术在项目中的应用</button>
              <button type="button" data-test="fill-study-knowledge" @click="fill(STUDY_KNOWLEDGE_FILL)">讲解指定的知识点</button>
              <button type="button" data-test="fill-study-case" @click="fill(STUDY_CASE_FILL)">案例模拟题</button>
            </div>
            <div class="send">
              <small>{{ input.length }}/5000</small>
              <small>Ctrl+Enter</small>
              <button v-if="sending" type="button" class="go stop" @click="stop">停</button>
              <button v-else type="button" class="go" data-test="learn-send" :disabled="!input.trim()" @click="send">发送</button>
            </div>
          </div>
        </div>
      </section>
    </aside>
  </div>
</template>

<script setup>
import {computed, ref, watch} from 'vue'
import {useRouter} from 'vue-router'
import {ElMessage} from 'element-plus'
import {aiApi, thesisApi} from '@/api/studioApi.js'
import articleApi from '@/api/articleApi.js'
import bootcampApi from '@/api/bootcampApi.js'
import MarkdownView from '@/views/bootcamp/MarkdownView.vue'
import {closeStudyDock, openProjectDock, studyDock} from '@/views/studio/studyDock.js'
import {STUDY_APPLY_FILL, STUDY_CASE_FILL, STUDY_KNOWLEDGE_FILL} from '@/views/studio/projectMaterials.js'
import {shortTime} from '@/views/studio/useStudio.js'

const router = useRouter()
const form = ref({id: null, name: '', roleName: '', period: '', summary: '', editTime: null})
const saving = ref(false)
const input = ref('')
const messages = ref([])
const pending = ref('')
const streamText = ref('')
const sending = ref(false)
const hint = ref('')
const chatId = ref(null)
const skillId = ref(null)
const articleTitle = ref('')
let abort = null

const words = computed(() => Array.from(form.value.summary || '').filter(c => !/\s/.test(c)).length)

const fill = (text) => {
  input.value = text
}

const loadProject = async () => {
  const list = await thesisApi.projects().catch(() => [])
  const current = list.find(p => p.id === studyDock.projectId) || list[0]
  form.value = current ? {...current} : {id: null, name: '', roleName: '', period: '', summary: '', editTime: null}
  if (studyDock.draft) {
    form.value.summary = studyDock.draft
    studyDock.draft = ''
  }
}

const loadArticle = async () => {
  articleTitle.value = studyDock.articleTitle || ''
  if (articleTitle.value) return
  try {
    if (studyDock.articleId) {
      const article = await articleApi.getPublicArticle(studyDock.articleId)
      articleTitle.value = article?.title || ''
    } else if (studyDock.learnCardId) {
      const card = await bootcampApi.cardDetail(studyDock.learnCardId)
      articleTitle.value = card?.title || ''
    }
  } catch {
    articleTitle.value = ''
  }
}

const loadLearn = async () => {
  await loadArticle()
  try {
    const status = await aiApi.status()
    skillId.value = (status.skills || []).find(s => s.title === '学习智能体')?.id ?? null
    if (!status.configured) hint.value = 'AI 服务尚未配置，暂时不能发送消息'
    else if (!status.ready) hint.value = '暂无可用的 AI 模型，暂时不能发送消息'
    else hint.value = ''
  } catch (e) {
    hint.value = e.message || '暂时无法确认 AI 服务状态'
  }
}

watch(() => [studyDock.open, studyDock.mode], async ([open]) => {
  if (!open) return
  if (studyDock.mode === 'project') await loadProject()
  else await loadLearn()
}, {immediate: true})

const save = async () => {
  saving.value = true
  try {
    if (form.value.id) await thesisApi.updateProject(form.value)
    else form.value.id = await thesisApi.createProject(form.value)
    ElMessage.success('项目已保存')
    await loadProject()
  } catch (e) {
    ElMessage.warning(e.message || '保存失败')
  } finally {
    saving.value = false
  }
}

const goGenerate = async () => {
  if (!form.value.name.trim()) {
    ElMessage.warning('请先填写项目名')
    return
  }
  if (!form.value.id) await save()
  if (!form.value.id) return
  closeStudyDock()
  router.push({path: '/ai-chat', query: {scene: '项目素材智能体', projectId: String(form.value.id)}})
}

const send = async () => {
  const content = input.value.trim()
  if (!content || sending.value) return
  sending.value = true
  pending.value = content
  streamText.value = ''
  input.value = ''
  abort = new AbortController()
  try {
    const chat = await aiApi.sendStream({
      chatId: chatId.value,
      skillId: chatId.value ? null : skillId.value,
      content,
      articleId: studyDock.articleId,
      learnCardId: studyDock.learnCardId,
    }, (text) => {
      streamText.value += text
    }, abort.signal)
    chatId.value = chat.id
    messages.value = chat.messages || []
    pending.value = ''
    streamText.value = ''
    hint.value = ''
  } catch (e) {
    pending.value = ''
    streamText.value = ''
    input.value = content
    hint.value = e.message || '发送失败，请稍后重试'
    ElMessage.warning(hint.value)
  } finally {
    abort = null
    sending.value = false
  }
}

const stop = async () => {
  abort?.abort()
  await aiApi.stop().catch(() => {})
}

defineExpose({openProjectDock})
</script>

<style scoped>
.dock { position: fixed; top: 64px; right: 0; bottom: 0; z-index: 40; width: min(640px, 100vw); }
.panel { height: 100%; background: #fff; display: flex; flex-direction: column; box-shadow: -8px 0 24px rgba(0,0,0,.08); border-left: 1px solid #ebeef5; }
header { display: flex; justify-content: space-between; align-items: center; padding: 14px 18px; border-bottom: 1px solid #ebeef5; }
.close { border: 0; background: none; font-size: 22px; color: #909399; cursor: pointer; }
.project, .learn { flex: 1; min-height: 0; min-width: 0; display: flex; flex-direction: column; padding: 16px 18px; overflow: auto; }
.top { display: flex; flex-direction: column; gap: 12px; }
.top h2 { margin: 0 0 6px; font-size: 22px; }
.top p, .helper p { margin: 0; color: #606266; font-size: 13px; }
.acts, .helper { display: flex; gap: 8px; align-items: center; }
.acts { justify-content: flex-end; }
.acts button, .save { white-space: nowrap; }
.acts button { border: 1px solid #dcdfe6; background: #fff; color: #606266; border-radius: 8px; padding: 8px 12px; cursor: pointer; }
.helper { justify-content: space-between; margin: 16px 0; padding: 12px 14px; border-radius: 12px; background: #eef4ff; }
.acts .save, .helper .save { border: 0; border-radius: 8px; background: #6d5efc; color: #fff; padding: 8px 14px; cursor: pointer; }
.name-row { display: grid; grid-template-columns: auto minmax(0, 1fr) auto; gap: 8px; align-items: center; margin-bottom: 12px; }
.name-row input, textarea { width: 100%; border: 1px solid #dcdfe6; border-radius: 8px; padding: 8px 10px; font: inherit; }
.content-head { display: flex; justify-content: space-between; margin-bottom: 8px; color: #606266; font-size: 13px; }
.stream { flex: 1; overflow: auto; }
.welcome .tag { display: inline-block; padding: 2px 8px; border-radius: 999px; background: #ecf5ff; color: #409eff; font-size: 12px; }
.welcome h3 { margin: 10px 0; }
.welcome p { color: #606266; line-height: 1.7; }
.msg { margin: 10px 0; padding: 10px 12px; border-radius: 10px; background: #f4f5f7; }
.msg.user { background: #fde8d4; }
.context { margin: 8px 0; color: #606266; font-size: 12px; }
.context b { color: #409eff; margin-right: 8px; }
.hint { color: #e6a23c; font-size: 13px; }
.quick { display: flex; flex-wrap: wrap; gap: 8px; }
.quick button { border: 1px solid #f3d19e; background: #fdf6ec; color: #e6a23c; border-radius: 999px; padding: 4px 10px; cursor: pointer; }
.bar { display: flex; justify-content: space-between; gap: 8px; margin-top: 8px; align-items: center; }
.send { display: flex; align-items: center; gap: 8px; color: #c0c4cc; font-size: 12px; }
.go { width: 36px; height: 36px; border: 0; border-radius: 50%; background: #e6a23c; color: #fff; cursor: pointer; }
.go:disabled { opacity: .5; }
.muted { color: #909399; }
</style>
