<template>
  <StudioShell :loading="loading" :error="error" wide plain back="/ai-chat" @retry="load()">
    <template v-if="status">
      <el-alert v-if="!status.ready" class="notice" type="warning" :closable="false" show-icon data-test="ai-unconfigured"
                :title="status.configured ? '暂无可用的 AI 模型' : 'AI 服务尚未配置'">
        {{ status.configured ? '管理员发布模型后即可开始对话。' : '站点管理员还没有接入模型服务，暂时不能发送消息。你仍可以浏览场景和查看历史会话。' }}
        <router-link v-if="userStore.hasAuthCode('aiModel:page')" to="/admin/ai-model" class="link">前往模型配置</router-link>
      </el-alert>

      <div class="layout">
        <aside class="side panel-side">
          <div class="wallet">
            <div class="wallet-row">
              <span>当前可用积分</span>
              <button type="button" class="usage-link" @click="openUsage">消费记录</button>
            </div>
            <strong data-test="ai-balance">{{ status.balance }}</strong>
            <div class="wallet-row">
              <span data-test="ai-cost">{{ costRange }}</span>
              <button type="button" class="new" :disabled="sending" @click="picking = true">新建会话</button>
            </div>
          </div>
          <el-empty v-if="!chats.length" class="no-chats" :image-size="120" description="暂无历史会话"/>
          <div v-else class="history">
            <div v-for="c in chats" :key="c.id" :class="['item', {active: chat?.id === c.id}]" data-test="chat-item">
              <button type="button" class="pick" :disabled="sending" @click="open(c.id)">
                <span>{{ c.title }}</span><small>{{ shortTime(c.lastTime) }}</small>
              </button>
              <el-button link type="danger" :disabled="sending" :aria-label="`删除会话 ${c.title}`" @click="remove(c)">
                <el-icon><Delete/></el-icon>
              </el-button>
            </div>
          </div>
        </aside>

        <section v-if="!chat && !started && !picking" class="landing" data-test="ai-landing">
          <span class="badge">AI</span>
          <h2>还没有可恢复的会话</h2>
          <p>选择一个智能体场景即可开始新的对话。</p>
          <el-button type="primary" @click="picking = true">选择场景开始</el-button>
        </section>
        <section v-else-if="!chat && picking" class="wall" data-test="ai-scenes">
          <h2>选择一个 AI 场景开始新会话</h2>
          <p class="bc-muted">已启用的场景都会展示；必须业务上下文或当前无权限的场景会置灰。</p>
          <p v-if="sceneHint" class="scene-hint" data-test="scene-hint">{{ sceneHint }}</p>
          <div class="scene-grid">
            <button v-for="s in scenes" :key="s.id ?? 'general'" type="button" data-test="skill"
                    :class="{disabled: blockedReason(s)}" @click="choose(s)">
              <AiAgentMark :kind="sceneKind(s)" :label="s.title"/>
              <div class="tags">
                <el-tag size="small" :type="s.accessLevel === 2 ? 'danger' : s.accessLevel === 1 ? 'warning' : 'info'">
                  {{ ACCESS[s.accessLevel] || '登录' }}
                </el-tag>
                <el-tag size="small" :type="s.needContext ? 'warning' : 'success'">
                  {{ s.needContext ? '需上下文' : '可直接新建' }}
                </el-tag>
              </div>
              <small>{{ s.description }}</small>
              <small v-if="s.exampleQuery" class="example">{{ s.exampleQuery }}</small>
              <small v-if="cardHint(s)" class="entry" data-test="scene-entry">{{ cardHint(s) }}</small>
            </button>
          </div>
        </section>

        <section v-else class="bc-panel main">
          <div class="bc-head">
            <h2>{{ chat ? chat.title : (skill?.title || GENERAL.title) }}
              <el-tag v-if="chat" size="small">{{ chat.skillId ? (skill?.title || '场景已下线') : GENERAL.title }}</el-tag>
            </h2>
            <div class="bc-actions">
              <el-button v-if="!chat" link type="primary" :disabled="sending" @click="picking = true">更换场景</el-button>
              <span v-if="status.ready" class="bc-muted">今日 {{ status.usedToday }} / {{ status.dailyLimit }}</span>
              <el-select v-if="status.models.length" :model-value="skill?.modelId || modelId" class="model"
                         aria-label="选择模型" :disabled="!!skill?.modelId || sending" @change="v => modelId = v">
                <el-option v-for="m in status.models" :key="m.id" :label="`${m.title}（${costText(m.pointsCost)}）`" :value="m.id"/>
              </el-select>
            </div>
          </div>

          <div ref="scroller" class="stream">
            <div v-if="!chat && !pending" class="welcome" :class="{'project-welcome': projectScene}">
              <template v-if="projectScene">
                <span class="welcome-tag">秋雨 AI-项目素材智能体</span>
                <h3>没有自己的项目？秋雨AI-助你轻松构建</h3>
                <p>小伙伴，你好呀！</p>
                <p>我是秋雨AI-项目素材智能体，我会根据你已有的项目素材或者给定的项目主题创建高质量的项目素材，便于你后续持续学习！</p>
                <p>在这个场景下，我是单轮对话模式，不记忆历史对话-综合效果更佳！</p>
                <p>我很便宜，每次对话仅消耗5积分，请放心使用~</p>
                <p>输入框底部有秋雨推荐的2个高质量问题哟，可供快捷使用~</p>
                <p>你可以直接将我输出结果复制到你的项目中，保存即可~</p>
              </template>
              <template v-else-if="learnScene">
                <span class="welcome-tag">秋雨 AI-学习智能体</span>
                <h3>技术+业务，秋雨AI 助你高效学习</h3>
                <p>小伙伴，你好呀！</p>
                <p>我是秋雨AI-学习智能体，我会结合你的项目素材和当前文章，讲解技术知识在业务场景中的应用方案与实现细节。</p>
                <p>在这个场景下，我是单轮对话模式，不记忆历史对话-综合效果更佳！</p>
                <p>我很便宜，每次对话仅消耗1积分，请放心使用~</p>
                <p>输入框底部有秋雨推荐的3个高质量问题哟，可供快捷使用~</p>
              </template>
              <template v-else>
                <p>{{ skill?.description || GENERAL.description }}</p>
                <p v-if="model" class="bc-muted">{{ cost ? `本场景每轮扣减 ${cost} 积分，回复成功后才扣减` : '本场景对话免费' }}</p>
              </template>
            </div>
            <div v-for="m in chat?.messages || []" :key="m.id" :class="['msg', m.role]" data-test="chat-msg">
              <div v-if="projectScene" class="msg-meta">
                <b>{{ m.role === 'user' ? '我' : '秋雨 AI 智能体' }}</b>
                <small>{{ shortTime(m.time) }}</small>
              </div>
              <MarkdownView v-if="m.role === 'assistant'" :id="'chat-md-' + m.id" :content="m.content"/>
              <p v-else class="cm-text">{{ m.content }}</p>
              <div v-if="projectScene" class="msg-acts">
                <button type="button" @click="copyText(m.content, false)">复制</button>
                <button type="button" @click="copyText(m.content, true)">复制MD</button>
              </div>
            </div>
            <template v-if="pending">
              <div class="msg user"><p class="cm-text">{{ pending }}</p></div>
              <div class="msg assistant" data-test="chat-stream">
                <p v-if="!streamText" class="cm-text bc-muted">正在思考…</p>
                <MarkdownView v-else id="chat-md-stream" :content="streamText"/>
              </div>
            </template>
          </div>

          <el-alert v-if="sendError" type="error" :title="sendError" class="notice" @close="sendError = ''"/>
          <p v-if="short && !sending" class="bc-muted">
            积分不够了。<router-link to="/normal-points" class="link">去赚取积分</router-link>
          </p>
          <div v-if="projectScene && latestReply" class="result-bar" data-test="project-result-bar">
            <p class="context" data-test="project-context">
              <b>项目素材智能体</b>
              <span>关联信息</span>
              <span>项目：{{ projectName || '未选择' }}</span>
            </p>
            <div class="result-acts">
              <button type="button" data-test="copy-result" @click="copyText(latestReply, false)">复制</button>
              <button type="button" data-test="copy-result-md" @click="copyText(latestReply, true)">复制MD</button>
              <button type="button" data-test="fav-chat" :class="{on: favorited}" @click="onFavorite">
                {{ favorited ? '★ 已收藏' : '☆ 收藏' }}
              </button>
              <button type="button" data-test="fill-project" @click="fillProject">填入我的项目</button>
            </div>
          </div>
          <div v-if="learnScene" class="result-bar" data-test="learn-result-bar">
            <p class="context" data-test="learn-context">
              <b>学习智能体</b>
              <span>关联信息</span>
              <span>文章：{{ articleTitle || '未选择' }}</span>
            </p>
          </div>
          <div class="composer" :class="{'project-composer': projectScene || learnScene}">
            <el-input v-model="input" type="textarea" :autosize="{minRows: 2, maxRows: 6}" maxlength="5000"
                      data-test="chat-input" aria-label="消息内容" :disabled="!!blocked || sending"
                      :placeholder="blocked || ((projectScene || learnScene) ? '给 秋雨 AI 发送消息（最多5000字输入）' : (skill?.placeholder || '输入你的问题，Enter 发送，Shift+Enter 换行'))"
                      @keydown.enter.exact="onEnter" @keydown.ctrl.enter.prevent="send" @keydown.meta.enter.prevent="send"/>
            <div v-if="learnScene" class="project-bar">
              <div class="quick">
                <button type="button" data-test="fill-study-apply" @click="fill(STUDY_APPLY_FILL)">技术在项目中的应用</button>
                <button type="button" data-test="fill-study-knowledge" @click="fill(STUDY_KNOWLEDGE_FILL)">讲解指定的知识点</button>
                <button type="button" data-test="fill-study-case" @click="fill(STUDY_CASE_FILL)">案例模拟题</button>
              </div>
              <div class="send-side">
                <small>{{ input.length }}/5000</small>
                <small>Ctrl+Enter</small>
                <el-button v-if="sending" data-test="chat-stop" @click="stop">停止生成</el-button>
                <button v-else type="button" class="go" data-test="chat-send" :disabled="!!blocked || !input.trim()" @click="send">发送</button>
              </div>
            </div>
            <div v-else-if="projectScene" class="project-bar">
              <div class="quick">
                <button type="button" data-test="fill-no-project" @click="fill(NO_PROJECT_FILL)">我没有项目</button>
                <button type="button" data-test="fill-optimize" @click="fill(OPTIMIZE_FILL)">优化我的项目</button>
              </div>
              <div class="send-side">
                <small>{{ input.length }}/5000</small>
                <small>Ctrl+Enter</small>
                <el-button v-if="sending" data-test="chat-stop" @click="stop">停止生成</el-button>
                <button v-else type="button" class="go" data-test="chat-send" :disabled="!!blocked || !input.trim()" @click="send">发送</button>
              </div>
            </div>
            <template v-else>
              <el-button v-if="sending" data-test="chat-stop" @click="stop">停止生成</el-button>
              <el-button v-else type="primary" :disabled="!!blocked || !input.trim()" @click="send">发送</el-button>
            </template>
          </div>
        </section>
      </div>

      <el-dialog v-model="usageVisible" title="消费记录" width="min(560px, 94vw)">
        <div v-loading="usageLoading" class="usage" data-test="ai-usage">
          <el-result v-if="usageError" icon="warning" :sub-title="usageError">
            <template #extra><el-button @click="loadUsage()">重试</el-button></template>
          </el-result>
          <template v-else-if="usage">
            <el-empty v-if="!usage.records.length" :image-size="80" description="暂无消费记录"/>
            <div v-for="r in usage.records" :key="r.id" class="cm-row">
              <div class="cm-main">
                <span class="cm-title">{{ r.remark }}</span>
                <span class="bc-muted">{{ shortTime(r.time) }}</span>
              </div>
              <span class="cm-plus minus">{{ r.points }}</span>
            </div>
            <el-pagination v-if="usage.total > USAGE_SIZE" class="cm-pager" layout="prev, pager, next"
                           :current-page="usagePage" :page-size="USAGE_SIZE" :total="usage.total" @current-change="goUsage"/>
          </template>
        </div>
      </el-dialog>
      <ProjectMaterialGate v-model="gate"/>
      <AiFavoriteDialog v-model="favOpen" :saving="favSaving" @confirm="confirmFavorite"/>
    </template>
  </StudioShell>
</template>

<script setup>
import {computed, nextTick, ref} from 'vue'
import {useRoute, useRouter} from 'vue-router'
import {ElMessage} from 'element-plus'
import {aiApi, thesisApi} from '@/api/studioApi.js'
import communityApi from '@/api/communityApi.js'
import MarkdownView from '@/views/bootcamp/MarkdownView.vue'
import AiAgentMark from '@/components/vue/AiAgentMark.vue'
import ProjectMaterialGate from '@/components/vue/ProjectMaterialGate.vue'
import AiFavoriteDialog from '@/components/vue/AiFavoriteDialog.vue'
import StudioShell from './StudioShell.vue'
import {attempt, confirmAction, isValidId, shortTime, useAuthReload, useLoader} from './useStudio.js'
import {NO_PROJECT_FILL, OPTIMIZE_FILL, STUDY_APPLY_FILL, STUDY_CASE_FILL, STUDY_KNOWLEDGE_FILL, articleIdOf, loadMaterialsReady, projectIdOf} from './projectMaterials.js'
import {openProjectDock} from './studyDock.js'
import articleApi from '@/api/articleApi.js'

const GENERAL = {id: null, title: '通用聊天', description: '适合自由问答、思路讨论和通用问题咨询。', modelId: null,
  accessLevel: 2, needContext: false, exampleQuery: '你好，我是你的通用聊天助手，你可以随意提问。',
  entryHint: '当前场景需SVIP才可使用', contextKind: 'none', available: true}
const SCENE_ORDER = ['学习智能体', '项目素材智能体', '解题智能体', '论文写作智能体', '论文批注智能体', '通用聊天']
const SCENE_KIND = {
  '学习智能体': 'learn',
  '项目素材智能体': 'project',
  '解题智能体': 'question',
  '论文写作智能体': 'write',
  '论文批注智能体': 'review',
  '通用聊天': 'chat',
}
const ACCESS = {0: '登录', 1: 'VIP', 2: 'SVIP'}
const sceneKind = (s) => SCENE_KIND[s.title] || 'learn'
const USAGE_SIZE = 8
const route = useRoute()
const router = useRouter()
const status = ref(null)
const chats = ref([])
const chat = ref(null)
const started = ref(false)
const picking = ref(false)
const skillId = ref(null)
const modelId = ref(null)
const input = ref('')
const pending = ref('')
const streamText = ref('')
const sending = ref(false)
const sendError = ref('')
const scroller = ref()
let abort = null

const scenes = computed(() => {
  const list = (status.value?.skills || []).filter(s => !String(s.title || '').includes('视频'))
  const named = SCENE_ORDER.map(name => list.find(s => s.title === name)).filter(Boolean)
  return named.length ? named : list
})
const skill = computed(() => status.value?.skills.find(s => s.id === (chat.value ? chat.value.skillId : skillId.value)))
const sceneHint = ref('')
const sceneContext = ref({})
const gate = ref(false)
const projectName = ref('')
const favorited = ref(false)
const favOpen = ref(false)
const favSaving = ref(false)
const projectScene = computed(() => (skill.value?.title || '') === '项目素材智能体')
const learnScene = computed(() => (skill.value?.title || '') === '学习智能体')
const articleTitle = ref('')
const latestReply = computed(() => {
  const list = chat.value?.messages || []
  for (let i = list.length - 1; i >= 0; i--) {
    if (list[i].role === 'assistant') return list[i].content
  }
  return ''
})
const memberOk = (s) => !s.accessLevel || !!status.value?.vip
const blockedReason = (s) => {
  if (s.needContext && !hasContext(s)) return s.entryHint || '请从对应页面进入'
  if (!memberOk(s)) return s.accessLevel >= 2 ? '当前场景需SVIP才可使用' : '当前场景需VIP才可使用'
  return ''
}
const cardHint = (s) => s.needContext ? (s.entryHint || '请从对应页面进入') : (!memberOk(s) ? (s.entryHint || blockedReason(s)) : '')
const hasContext = (s, query = sceneContext.value) => {
  const kind = s.contextKind || (s.needContext ? '' : 'none')
  if (kind === 'article') return !!(query.articleId || query.learnCardId)
  if (kind === 'project') return !!query.projectId
  if (kind === 'question') return !!(query.questionId && (query.recordId || query.paperId))
  if (kind === 'thesis') return !!query.thesisId
  return !s.needContext
}
const readContext = (query) => {
  const num = (v) => {
    const n = Number(v)
    return Number.isInteger(n) && n > 0 ? n : null
  }
  return {
    articleId: num(query.articleId), learnCardId: num(query.learnCardId), projectId: num(query.projectId),
    thesisId: num(query.thesisId), recordId: num(query.recordId), paperId: num(query.paperId), questionId: num(query.questionId),
  }
}
const modelOf = (id) => status.value.models.find(m => m.id === id)
const model = computed(() => modelOf(skill.value?.modelId || modelId.value))
const cost = computed(() => model.value?.pointsCost || 0)
const short = computed(() => status.value.ready && status.value.balance < cost.value)
const costText = (n) => n ? `${n} 积分` : '免费'
const rangeText = computed(() => {
  const {minCost: a, maxCost: b} = status.value
  return a === b ? `${a}` : `${a}~${b}`
})
const costRange = computed(() => {
  if (!status.value.models.length) return '暂无可用模型'
  return status.value.maxCost ? `每轮对话扣减 ${rangeText.value} 分` : '对话免费'
})
const sceneCost = (s) => s.modelId ? `每轮 ${costText(modelOf(s.modelId)?.pointsCost || 0)}`
    : status.value.maxCost ? `每轮 ${rangeText.value} 积分` : '免费'

const blocked = computed(() => {
  const s = status.value
  if (!s.configured) return 'AI 服务尚未配置，暂时无法发送消息'
  if (!s.ready) return '暂无可用的 AI 模型'
  if (chat.value?.skillId && !skill.value) return '该场景已下线，请新建会话'
  if (s.usedToday >= s.dailyLimit) return '今天的对话额度已用完'
  if (short.value) return `积分不足，本轮需要 ${cost.value} 积分`
  return ''
})

const scrollDown = () => nextTick(() => scroller.value && (scroller.value.scrollTop = scroller.value.scrollHeight))
const apply = (c) => {
  chat.value = c
  const models = status.value.models
  modelId.value = models.some(m => m.id === c?.modelId) ? c.modelId : (models[0]?.id ?? null)
  scrollDown()
}

const {loading, error, load} = useLoader(async () => {
  const id = route.params.id
  if (id && !isValidId(id)) throw new Error('对话不存在')
  const [s, list, c] = await Promise.all([aiApi.status(), aiApi.chats(), id ? aiApi.chat(id) : null])
  if (id !== route.params.id) return null
  status.value = s
  chats.value = list
  sendError.value = ''
  apply(c)
  sceneContext.value = readContext(route.query)
  if (c?.contextPayload) {
    const fromChat = projectIdOf(c.contextPayload)
    const fromArticle = articleIdOf(c.contextPayload)
    sceneContext.value = {
      ...sceneContext.value,
      ...(fromChat ? {projectId: fromChat} : {}),
      ...(fromArticle ? {articleId: fromArticle} : {}),
    }
  }
  sceneHint.value = ''
  await refreshProjectMeta()
  if (!id && typeof route.query.q === 'string' && route.query.q.trim()) input.value = route.query.q.trim()
  if (!id && typeof route.query.scene === 'string') {
    const pickedScene = scenes.value.find(s => s.title === route.query.scene)
    if (pickedScene) await choose(pickedScene, true)
  }
  return true
})
const userStore = useAuthReload(() => {
  // 新对话发出首条消息后只同步地址，不重新加载
  if (chat.value && String(chat.value.id) === route.params.id) return
  load({keep: !!status.value && !error.value})
}, () => [route.params.id])

const open = (id) => {
  started.value = false
  skillId.value = null
  input.value = ''
  router.push(id ? `/ai-chat/${id}` : '/ai-chat')
}
const refreshProjectMeta = async () => {
  const id = sceneContext.value.projectId
  if (!id) {
    projectName.value = ''
  } else {
    const list = await thesisApi.projects().catch(() => [])
    projectName.value = list.find(p => p.id === id)?.name || ''
  }
  if (sceneContext.value.articleId) {
    const article = await articleApi.getPublicArticle(sceneContext.value.articleId).catch(() => null)
    articleTitle.value = article?.title || ''
  } else {
    articleTitle.value = ''
  }
  if (chat.value?.id) {
    const info = await communityApi.interaction(4, chat.value.id).catch(() => null)
    favorited.value = !!info?.favorited
  } else {
    favorited.value = false
  }
}
const fill = (text) => {
  input.value = text
}
const copyText = async (text, markdown) => {
  try {
    await navigator.clipboard.writeText(text || '')
    ElMessage.success(markdown ? '已复制 Markdown' : '已复制')
  } catch {
    ElMessage.warning('复制失败，请手动选择文本')
  }
}
const onFavorite = () => {
  if (!chat.value?.id) {
    ElMessage.warning('生成完成后才能收藏')
    return
  }
  if (favorited.value) {
    communityApi.favorite(4, chat.value.id, false).then(() => {
      favorited.value = false
      ElMessage.success('已取消收藏')
    }).catch(e => ElMessage.warning(e.message || '取消收藏失败'))
    return
  }
  favOpen.value = true
}
const fillProject = async () => {
  if (!latestReply.value) return
  openProjectDock({projectId: sceneContext.value.projectId, draft: latestReply.value})
}
const confirmFavorite = async (remark) => {
  if (!chat.value?.id) return
  favSaving.value = true
  try {
    await communityApi.favorite(4, chat.value.id, true, remark)
    favorited.value = true
    favOpen.value = false
    ElMessage.success('已收藏')
  } catch (e) {
    ElMessage.warning(e.message || '收藏失败')
  } finally {
    favSaving.value = false
  }
}
const choose = async (s, fromEntry = false) => {
  if (s.title === '学习智能体') {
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
  }
  const reason = blockedReason(s)
  if (reason) {
    picking.value = true
    sceneHint.value = reason
    ElMessage.warning(reason)
    return
  }
  picking.value = false
  started.value = true
  skillId.value = s.id
  sceneHint.value = ''
  sendError.value = ''
  if (chat.value && !fromEntry) {
    input.value = ''
    apply(null)
    router.push('/ai-chat')
  }
  await refreshProjectMeta()
}
const onEnter = (e) => {
  if (e.isComposing) return
  e.preventDefault()
  send()
}
const send = async () => {
  const content = input.value.trim()
  if (!content || sending.value || blocked.value) return
  sending.value = true
  sendError.value = ''
  pending.value = content
  streamText.value = ''
  input.value = ''
  abort = new AbortController()
  scrollDown()
  const spent = cost.value
  try {
    const c = await aiApi.sendStream({
      chatId: chat.value?.id ?? null,
      skillId: chat.value ? null : skillId.value,
      modelId: modelId.value,
      content,
      articleId: sceneContext.value.articleId,
      learnCardId: sceneContext.value.learnCardId,
      projectId: sceneContext.value.projectId,
      thesisId: sceneContext.value.thesisId,
      recordId: sceneContext.value.recordId,
      paperId: sceneContext.value.paperId,
      questionId: sceneContext.value.questionId,
    }, (text) => {
      streamText.value += text
      scrollDown()
    }, abort.signal)
    pending.value = ''
    streamText.value = ''
    status.value.usedToday++
    if (c.template !== 'study_knowledge_refuse') status.value.balance -= spent
    started.value = false
    apply(c)
    chats.value = [{id: c.id, title: c.title, lastTime: c.messages.at(-1)?.time}, ...chats.value.filter(x => x.id !== c.id)]
    if (c.contextPayload) {
      const fromChat = projectIdOf(c.contextPayload)
      const fromArticle = articleIdOf(c.contextPayload)
      sceneContext.value = {
        ...sceneContext.value,
        ...(fromChat ? {projectId: fromChat} : {}),
        ...(fromArticle ? {articleId: fromArticle} : {}),
      }
    }
    await refreshProjectMeta()
    if (route.name === 'aiChat' && route.params.id !== String(c.id)) router.replace(`/ai-chat/${c.id}`)
  } catch (e) {
    const stopped = e.stopped || e.name === 'AbortError'
    pending.value = ''
    streamText.value = ''
    if (stopped) {
      sendError.value = '已停止生成，本轮未保存。可继续在当前会话提问。'
    } else {
      input.value = content
      sendError.value = e.message || '发送失败，请稍后重试'
    }
  } finally {
    abort = null
    sending.value = false
    aiApi.status().then(s => status.value = s).catch(() => {})
  }
}
const stop = async () => {
  if (!sending.value) return
  abort?.abort()
  await aiApi.stop().catch(() => {})
}
const remove = async (c) => {
  if (!await confirmAction(`确定删除会话「${c.title}」吗？`)) return
  if (await attempt(() => aiApi.remove(c.id))) {
    ElMessage.success('已删除')
    chats.value = chats.value.filter(x => x.id !== c.id)
    if (chat.value?.id === c.id) open()
  }
}

const usageVisible = ref(false)
const usagePage = ref(1)
const {data: usage, loading: usageLoading, error: usageError, load: loadUsage} = useLoader(() =>
    aiApi.usage({page: usagePage.value, pageSize: USAGE_SIZE}))
const openUsage = () => {
  router.push('/points-records?type=ai')
}
const goUsage = (p) => {
  usagePage.value = p
  loadUsage({keep: true})
}
</script>

<style scoped>
.notice {
  margin-bottom: 12px;
}

.link {
  color: #409eff;
  margin-left: 6px;
}

.layout {
  display: grid;
  grid-template-columns: 270px minmax(0, 1fr);
  gap: 24px;
  align-items: start;
}

.panel-side {
  min-height: 0;
  padding: 12px;
  border-radius: 16px;
  background: #fff;
}

.wallet {
  padding: 14px;
  border: 1px solid #dbe7f7;
  border-radius: 16px;
  background: linear-gradient(180deg, #eef4fc, #fafcff);
  box-shadow: 0 8px 20px rgba(64, 120, 200, .08);
  color: #6b7280;
  font-size: 12px;
}

.wallet strong {
  display: block;
  margin: 6px 0 12px;
  color: #111827;
  font-size: 26px;
}

.wallet-row {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 8px;
}

.usage-link {
  padding: 0;
  border: 0;
  background: none;
  color: #3b6fe0;
  font-size: 13px;
  font-weight: 600;
  cursor: pointer;
}

.new {
  flex-shrink: 0;
  padding: 8px 14px;
  border: 1px solid #a9c8f5;
  border-radius: 10px;
  background: #eaf2fe;
  color: #3b82f6;
  font-size: 13px;
  font-weight: 600;
  cursor: pointer;
}

.history {
  max-height: 500px;
  margin-top: 14px;
  overflow: auto;
}

.item {
  display: flex;
  align-items: center;
  padding: 4px 10px;
  border-radius: 8px;
}

.item.active, .item:hover {
  background: #fff;
}

.pick {
  flex: 1;
  min-width: 0;
  padding: 6px 0;
  border: 0;
  background: none;
  text-align: left;
  cursor: pointer;
  color: inherit;
}

.pick span, .pick small {
  display: block;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.pick small, .skills small {
  color: #8492a6;
  font-size: 12px;
}

.skills em {
  color: #409eff;
  font-size: 12px;
  font-style: normal;
}

.model {
  width: 220px;
}

.wall h2 { margin: 0 0 8px; font-size: 18px; }
.scene-grid { display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 16px; margin-top: 16px; }
.scene-grid button {
  display: flex; flex-direction: column; align-items: stretch; gap: 10px; min-height: 280px; padding: 20px 18px 16px;
  border: 1px solid #e5e7eb; border-radius: 22px; background: #fff; text-align: left; cursor: pointer; color: inherit;
  transition: border-color .2s ease, box-shadow .2s ease, transform .2s ease;
}
.scene-grid button:hover { border-color: #c7d2fe; box-shadow: 0 16px 32px #6366f11a; transform: translateY(-2px); }
.scene-grid button.disabled { background: #f8fafc; border-color: #e5e7eb; }
.scene-grid button.disabled:hover { transform: none; box-shadow: none; border-color: #e5e7eb; }
.scene-grid .entry { color: #6b7280; }
.scene-hint { margin: 8px 0 0; color: #e6a23c; font-size: 13px; }
.scene-grid .tags { display: flex; justify-content: center; gap: 6px; }
.scene-grid small, .scene-grid em { color: #4b5563; font-size: 13px; font-style: normal; line-height: 1.65; }
.scene-grid .example { color: #6b7280; }
.landing {
  padding: 22vh 0 80px;
  text-align: center;
}

.badge {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 48px;
  height: 48px;
  border: 1px solid #f8d3b0;
  border-radius: 14px;
  background: #fdf3e9;
  color: #c2570c;
  font-weight: 700;
}

.landing h2 {
  margin: 16px 0 12px;
  font-size: 17px;
  color: #111827;
}

.landing p {
  margin: 0 0 18px;
  color: #6b7280;
  font-size: 13px;
}

.usage {
  min-height: 120px;
}

.main {
  display: flex;
  flex-direction: column;
  height: 640px;
  box-sizing: border-box;
}

.stream {
  flex: 1;
  overflow: auto;
  display: flex;
  flex-direction: column;
  gap: 12px;
  padding: 4px 4px 12px;
}

.welcome {
  margin: auto 0;
  text-align: center;
}

.skills {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(160px, 220px));
  justify-content: center;
  gap: 12px;
}

.skills button {
  display: flex;
  flex-direction: column;
  gap: 6px;
  padding: 14px;
  border: 1px solid #e8eaee;
  border-radius: 10px;
  background: #fff;
  color: inherit;
  text-align: left;
  cursor: pointer;
}

.skills button:hover, .skills button.active {
  border-color: #409eff;
  background: #ecf5ff;
}

.msg {
  max-width: 82%;
  padding: 10px 14px;
  border-radius: 10px;
  background: #f4f5f7;
  align-self: flex-start;
}

.msg.user {
  align-self: flex-end;
  background: #fde8d4;
}

.msg.assistant :deep(.md-editor-preview) {
  font-size: 14px;
}

.composer {
  display: flex;
  align-items: flex-end;
  gap: 10px;
}
.project-composer { display: block; }
.welcome-tag { display: inline-block; padding: 2px 8px; border-radius: 999px; background: #ecf5ff; color: #409eff; font-size: 12px; }
.project-welcome, .welcome { text-align: left; }
.project-welcome h3, .welcome h3 { margin: 10px 0; }
.msg-meta, .msg-acts, .result-bar, .project-bar, .result-acts { display: flex; gap: 8px; align-items: center; }
.msg-acts, .result-acts { justify-content: flex-end; }
.msg-acts button, .result-acts button, .quick button { border: 0; background: none; color: #409eff; cursor: pointer; }
.quick button { border: 1px solid #f3d19e; background: #fdf6ec; color: #e6a23c; border-radius: 999px; padding: 4px 10px; }
.result-bar { justify-content: space-between; padding: 8px 0; border-top: 1px solid #ebeef5; }
.context { margin: 0; color: #606266; font-size: 12px; }
.context b { color: #409eff; margin-right: 8px; }
.project-bar { justify-content: space-between; margin-top: 8px; }
.send-side { display: flex; align-items: center; gap: 8px; color: #c0c4cc; font-size: 12px; }
.go { width: 36px; height: 36px; border: 0; border-radius: 50%; background: #e6a23c; color: #fff; cursor: pointer; }
.result-acts button.on { color: #e6a23c; font-weight: 700; }

@media (max-width: 768px) {
  .layout {
    grid-template-columns: minmax(0, 1fr);
    gap: 12px;
  }

  .history {
    max-height: 150px;
  }

  .no-chats {
    --el-empty-padding: 0;
  }

  .no-chats :deep(.el-empty__image) {
    display: none;
  }

  .scene-grid { grid-template-columns: 1fr; }
  .landing {
    padding: 40px 0;
  }

  .main {
    height: 560px;
  }
}
</style>
