<template>
  <div v-if="open" class="dock" data-test="agent-panel">
    <aside class="panel" role="dialog" aria-label="解题助手智能体">
      <header>
        <b>解题助手智能体</b>
        <div class="head-actions">
          <button type="button" data-test="agent-toc" @click="tocOpen = !tocOpen">打开对话轮次目录</button>
          <button type="button" class="close" aria-label="向右收起解题助手智能体" data-test="agent-close" @click="$emit('close')">&gt;</button>
        </div>
      </header>
      <nav v-if="tocOpen" class="toc" data-test="agent-toc-list">
        <button v-for="(turn, i) in turns" :key="turn.id" type="button" @click="jump(turn.id)">第{{ i + 1 }}轮 · {{ turn.label }}</button>
        <p v-if="!turns.length" class="muted">还没有对话</p>
      </nav>
      <el-alert v-if="hint" type="warning" :closable="false" show-icon class="hint" data-test="agent-hint" :title="hint"/>
      <div ref="scroller" class="stream">
        <div v-if="!messages.length && !pending" class="welcome">
          <span>解题智能体</span>
          <h3>结合当前题目讲解思路，或生成一道同类练习</h3>
          <p>点「解题思路」或「模拟题」只会把问题填进输入框。确认后再发送，才会请求模型。</p>
        </div>
        <article v-for="m in messages" :id="'agent-msg-' + m.id" :key="m.id" :class="['msg', m.role]" data-test="agent-msg">
          <div class="meta">
            <b>{{ m.role === 'user' ? '我' : '解题智能体' }}</b>
            <small>{{ timeText(m.time) }}</small>
            <small v-if="m.role === 'assistant' && m.thinkSeconds" data-test="think-time">思考用时 {{ m.thinkSeconds }} 秒</small>
            <button v-if="m.role === 'assistant'" type="button" class="fold" data-test="fold-reply" @click="m.folded = !m.folded">
              {{ m.folded ? '展开' : '收起' }}
            </button>
          </div>
          <template v-if="m.role !== 'assistant' || !m.folded">
            <MarkdownView v-if="m.role === 'assistant'" :id="'agent-md-' + m.id" :content="m.content"/>
            <p v-else class="plain">{{ m.content }}</p>
          </template>
          <div class="acts">
            <button type="button" :data-test="m.role === 'user' ? 'copy-user' : 'copy-reply'" @click="copy(m.content, false)">复制</button>
            <button type="button" :data-test="m.role === 'user' ? 'copy-user-md' : 'copy-reply-md'" @click="copy(m.content, true)">复制MD</button>
            <button v-if="m.role === 'assistant'" type="button" data-test="fav-reply" @click="toggleFav(m)">{{ m.favorited ? '已收藏' : '收藏' }}</button>
          </div>
        </article>
        <template v-if="pending">
          <article class="msg user">
            <div class="meta"><b>我</b></div>
            <p class="plain">{{ pending }}</p>
          </article>
          <article class="msg assistant" data-test="agent-stream">
            <div class="meta"><b>解题智能体</b></div>
            <p v-if="!streamText" class="plain muted">思考中…</p>
            <MarkdownView v-else id="agent-md-stream" :content="streamText"/>
          </article>
        </template>
      </div>
      <p class="context" data-test="agent-context">
        <b>解题智能体</b>
        <span>关联信息</span>
        <span>上下文：试卷：{{ context.paper }} | 题号：第{{ context.no }}题 | 题型：{{ context.type }} | {{ context.choice }} | 状态：{{ context.state }}</span>
        <span data-test="agent-skill">本次技能：{{ skillLabel }}</span>
      </p>
      <div class="composer">
        <el-input v-model="input" type="textarea" :autosize="{minRows: 2, maxRows: 5}" maxlength="5000"
                  data-test="agent-input" aria-label="给方才 AI 发送消息"
                  placeholder="给 方才 AI 发送消息（最多5000字输入）"
                  @keydown.ctrl.enter.prevent="send" @keydown.meta.enter.prevent="send"/>
        <div class="bar">
          <div class="quick">
            <button type="button" data-test="fill-explain" @click="fill('讲解该题')">解题思路</button>
            <button type="button" data-test="fill-similar" @click="fill('生成模拟题')">模拟题</button>
          </div>
          <div class="send">
            <small data-test="agent-count">{{ input.length }}/5000</small>
            <small>Ctrl+Enter</small>
            <button v-if="sending" type="button" class="go stop" data-test="agent-stop" aria-label="停止生成" @click="stop">停</button>
            <button v-else type="button" class="go" data-test="agent-send" aria-label="发送消息，快捷键 Ctrl+Enter"
                    :disabled="!input.trim()" @click="send">发送</button>
          </div>
        </div>
      </div>
    </aside>
  </div>
</template>

<script setup>
import {computed, nextTick, onMounted, ref, watch} from 'vue'
import {ElMessage} from 'element-plus'
import {aiApi} from '@/api/studioApi.js'
import communityApi from '@/api/communityApi.js'
import MarkdownView from '@/views/bootcamp/MarkdownView.vue'

const props = defineProps({
  open: {type: Boolean, default: true},
  context: {type: Object, required: true},
  recordId: {type: Number, default: null},
  paperId: {type: Number, default: null},
  questionId: {type: Number, required: true},
})
defineEmits(['close'])

const input = ref('')
const messages = ref([])
const pending = ref('')
const streamText = ref('')
const sending = ref(false)
const hint = ref('')
const chatId = ref(null)
const skillId = ref(null)
const ready = ref(false)
const scroller = ref()
const tocOpen = ref(false)
const usedSkill = ref('')
const skillLabel = computed(() => !usedSkill.value ? '尚未发送'
  : usedSkill.value === 'none' ? '未套用模板' : usedSkill.value)
let abort = null
const chatKey = () => `fc-ai-agent:${props.recordId || 0}:${props.paperId || 0}:${props.questionId}`

const turns = computed(() => messages.value.filter(m => m.role === 'user').map(m => ({
  id: m.id,
  label: (m.content || '').slice(0, 12),
})))

const timeText = (value) => {
  if (!value) return ''
  const d = new Date(value)
  if (Number.isNaN(d.getTime())) return String(value).replace('T', ' ').slice(0, 16)
  const pad = (n) => String(n).padStart(2, '0')
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())} ${pad(d.getHours())}:${pad(d.getMinutes())}`
}

const scrollDown = () => nextTick(() => {
  if (scroller.value) scroller.value.scrollTop = scroller.value.scrollHeight
})

const jump = (id) => {
  document.getElementById('agent-msg-' + id)?.scrollIntoView({block: 'start'})
}

const loadStatus = async () => {
  try {
    const status = await aiApi.status()
    ready.value = !!status.ready
    const skill = (status.skills || []).find(s => s.title === '解题智能体')
    skillId.value = skill?.id ?? null
    if (!status.configured) hint.value = 'AI 服务尚未配置，暂时不能发送消息'
    else if (!status.ready) hint.value = '暂无可用的 AI 模型，暂时不能发送消息'
    else hint.value = ''
  } catch (e) {
    ready.value = false
    hint.value = e.message || '暂时无法确认 AI 服务状态'
  }
}

const markFavorites = async (list) => {
  await Promise.all(list.filter(m => m.role === 'assistant').map(async (m) => {
    const info = await communityApi.interaction(5, m.id).catch(() => null)
    m.favorited = !!info?.favorited
    m.folded = false
  }))
}

const restoreChat = async () => {
  const saved = sessionStorage.getItem(chatKey())
  if (!saved) return
  try {
    await applyChat(await aiApi.chat(saved))
  } catch {
    sessionStorage.removeItem(chatKey())
    chatId.value = null
    messages.value = []
  }
}

onMounted(async () => {
  await loadStatus()
  await restoreChat()
})
watch(() => props.questionId, async () => {
  chatId.value = null
  messages.value = []
  pending.value = ''
  streamText.value = ''
  await restoreChat()
  scrollDown()
})
watch(() => props.open, async (open) => {
  if (!open) return
  await loadStatus()
  if (!chatId.value) await restoreChat()
})

const fill = (text) => {
  input.value = text
}

const applyChat = async (chat) => {
  chatId.value = chat.id
  sessionStorage.setItem(chatKey(), String(chat.id))
  const list = (chat.messages || []).map(m => ({...m, favorited: false, folded: false}))
  await markFavorites(list)
  messages.value = list
}

const send = async () => {
  const content = input.value.trim()
  if (!content || sending.value) return
  if (!ready.value) {
    hint.value = hint.value || 'AI 服务尚未配置，暂时不能发送消息'
    ElMessage.warning(hint.value)
    return
  }
  sending.value = true
  pending.value = content
  streamText.value = ''
  input.value = ''
  abort = new AbortController()
  scrollDown()
  const payload = {
    chatId: chatId.value,
    skillId: chatId.value ? null : skillId.value,
    content,
    recordId: props.recordId,
    paperId: props.paperId,
    questionId: props.questionId,
  }
  try {
    const chat = await aiApi.sendStream(payload, (text) => {
      streamText.value += text
      scrollDown()
    }, abort.signal)
    await applyChat(chat)
    usedSkill.value = chat.templateName || chat.template || 'none'
    pending.value = ''
    streamText.value = ''
    hint.value = ''
  } catch (e) {
    const stopped = e.stopped || e.name === 'AbortError'
    pending.value = ''
    streamText.value = ''
    if (stopped) {
      hint.value = '已停止生成，本轮未保存。可继续提问，前文仍会带上。'
    } else {
      input.value = content
      hint.value = e.message || '发送失败，请稍后重试'
    }
    ElMessage.warning(hint.value)
  } finally {
    abort = null
    sending.value = false
    scrollDown()
  }
}

const stop = async () => {
  if (!sending.value) return
  abort?.abort()
  await aiApi.stop().catch(() => {})
}

const copy = async (text, markdown) => {
  try {
    await navigator.clipboard.writeText(text || '')
    ElMessage.success(markdown ? '已复制 Markdown' : '已复制')
  } catch {
    ElMessage.warning('复制失败，请手动选择文本')
  }
}

const toggleFav = async (message) => {
  const next = !message.favorited
  try {
    await communityApi.favorite(5, message.id, next)
    message.favorited = next
    ElMessage.success(next ? '已收藏' : '已取消收藏')
  } catch (e) {
    ElMessage.warning(e.message || '收藏失败')
  }
}
</script>

<style scoped>
.dock { position: fixed; top: 64px; right: 0; bottom: 0; z-index: 40; width: min(560px, 100vw); }
.panel { height: 100%; background: #fff; display: flex; flex-direction: column; box-shadow: -8px 0 24px rgba(0,0,0,.08); border-left: 1px solid #ebeef5; }
header { display: flex; justify-content: space-between; align-items: center; gap: 8px; padding: 16px 18px; border-bottom: 1px solid #ebeef5; }
.head-actions { display: flex; align-items: center; gap: 8px; }
.head-actions button, .fold { border: 0; background: none; color: #409eff; cursor: pointer; font-size: 12px; }
.close { font-size: 22px; color: #909399; }
.toc { display: flex; flex-wrap: wrap; gap: 6px; padding: 8px 16px; border-bottom: 1px solid #f2f3f5; }
.toc button { border: 1px solid #d9ecff; background: #f4f8ff; border-radius: 999px; padding: 2px 8px; cursor: pointer; font-size: 12px; }
.hint { margin: 12px 16px 0; }
.stream { flex: 1; overflow: auto; padding: 16px 18px; }
.welcome span { display: inline-block; padding: 2px 8px; border-radius: 999px; background: #ecf5ff; color: #409eff; font-size: 12px; }
.welcome h3 { margin: 10px 0 8px; font-size: 20px; }
.welcome p { color: #606266; line-height: 1.6; }
.msg { margin-bottom: 16px; }
.msg.user { padding: 10px 12px; border-radius: 10px; background: #f4f8ff; }
.meta { display: flex; flex-wrap: wrap; gap: 8px; align-items: baseline; margin-bottom: 6px; color: #909399; }
.meta b { color: #303133; }
.plain { margin: 0; white-space: pre-wrap; line-height: 1.6; }
.muted { color: #909399; }
.acts { display: flex; justify-content: flex-end; gap: 10px; margin-top: 6px; }
.acts button { border: 0; background: none; color: #409eff; cursor: pointer; font-size: 13px; }
.context { margin: 0; padding: 8px 16px; border-top: 1px solid #ebeef5; color: #606266; font-size: 12px; line-height: 1.5; }
.context b { color: #409eff; margin-right: 8px; }
.context span { margin-right: 8px; }
.composer { padding: 10px 16px 16px; border-top: 1px solid #f2f3f5; }
.bar { display: flex; justify-content: space-between; align-items: center; gap: 8px; margin-top: 8px; }
.quick { display: flex; gap: 8px; }
.quick button { border: 1px solid #f3d19e; background: #fdf6ec; color: #e6a23c; border-radius: 999px; padding: 4px 10px; cursor: pointer; }
.send { display: flex; align-items: center; gap: 8px; color: #c0c4cc; font-size: 12px; }
.go { width: 36px; height: 36px; border: 0; border-radius: 50%; background: #e6a23c; color: #fff; cursor: pointer; }
.go:disabled { opacity: .5; cursor: not-allowed; }
.go.stop { background: #909399; font-size: 12px; }
</style>
