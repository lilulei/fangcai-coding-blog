<template>
  <div class="mask" data-test="agent-panel" @click.self="$emit('close')">
    <aside class="panel" role="dialog" aria-label="解题助手智能体">
      <header>
        <b>解题助手智能体</b>
        <button type="button" class="close" aria-label="关闭解题助手" data-test="agent-close" @click="$emit('close')">&gt;</button>
      </header>
      <el-alert v-if="hint" type="warning" :closable="false" show-icon class="hint" data-test="agent-hint" :title="hint"/>
      <div ref="scroller" class="stream">
        <div v-if="!messages.length && !pending" class="welcome">
          <span>解题智能体</span>
          <h3>结合当前题目讲解思路，或生成一道同类练习</h3>
          <p>点「解题思路」或「模拟题」只会把问题填进输入框。确认后再发送，才会请求模型。</p>
        </div>
        <article v-for="m in messages" :key="m.id" :class="['msg', m.role]" data-test="agent-msg">
          <div class="meta">
            <b>{{ m.role === 'user' ? '我' : '解题智能体' }}</b>
            <small>{{ timeText(m.time) }}</small>
          </div>
          <MarkdownView v-if="m.role === 'assistant'" :id="'agent-md-' + m.id" :content="m.content"/>
          <p v-else class="plain">{{ m.content }}</p>
          <div class="acts">
            <button type="button" :data-test="m.role === 'user' ? 'copy-user' : 'copy-reply'" @click="copy(m.content, false)">复制</button>
            <button type="button" :data-test="m.role === 'user' ? 'copy-user-md' : 'copy-reply-md'" @click="copy(m.content, true)">复制 Markdown</button>
            <button v-if="m.role === 'assistant'" type="button" data-test="fav-reply" @click="toggleFav(m)">{{ m.favorited ? '已收藏' : '收藏' }}</button>
          </div>
        </article>
        <template v-if="pending">
          <article class="msg user">
            <div class="meta"><b>我</b></div>
            <p class="plain">{{ pending }}</p>
          </article>
          <article class="msg assistant">
            <div class="meta"><b>解题智能体</b></div>
            <p class="plain muted">正在生成…</p>
          </article>
        </template>
      </div>
      <p class="context" data-test="agent-context">
        <b>解题智能体</b>
        <span>上下文：试卷：{{ context.paper }} | 题号：第{{ context.no }}题 | 题型：{{ context.type }} | {{ context.choice }} | 状态：{{ context.state }}</span>
      </p>
      <div class="composer">
        <el-input v-model="input" type="textarea" :autosize="{minRows: 2, maxRows: 5}" maxlength="4000"
                  data-test="agent-input" aria-label="给解题智能体发送消息"
                  placeholder="给解题智能体发送消息（最多4000字输入）"
                  @keydown.ctrl.enter.prevent="send" @keydown.meta.enter.prevent="send"/>
        <div class="bar">
          <div class="quick">
            <button type="button" data-test="fill-explain" @click="fill('讲解该题')">解题思路</button>
            <button type="button" data-test="fill-similar" @click="fill('生成模拟题')">模拟题</button>
          </div>
          <div class="send">
            <small>Ctrl+Enter</small>
            <button type="button" class="go" data-test="agent-send" :disabled="sending || !input.trim()" @click="send">发送</button>
          </div>
        </div>
      </div>
    </aside>
  </div>
</template>

<script setup>
import {nextTick, onMounted, ref, watch} from 'vue'
import {ElMessage} from 'element-plus'
import {aiApi} from '@/api/studioApi.js'
import communityApi from '@/api/communityApi.js'
import MarkdownView from '@/views/bootcamp/MarkdownView.vue'

const props = defineProps({
  context: {type: Object, required: true},
  recordId: {type: Number, required: true},
  questionId: {type: Number, required: true},
})
defineEmits(['close'])

const input = ref('')
const messages = ref([])
const pending = ref('')
const sending = ref(false)
const hint = ref('')
const chatId = ref(null)
const skillId = ref(null)
const ready = ref(false)
const scroller = ref()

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
  }))
}

onMounted(loadStatus)
watch(() => props.questionId, () => scrollDown())

const fill = (text) => {
  input.value = text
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
  input.value = ''
  scrollDown()
  try {
    const chat = await aiApi.send({
      chatId: chatId.value,
      skillId: chatId.value ? null : skillId.value,
      content,
      recordId: props.recordId,
      questionId: props.questionId,
    })
    chatId.value = chat.id
    const list = (chat.messages || []).map(m => ({...m, favorited: false}))
    await markFavorites(list)
    messages.value = list
    pending.value = ''
    hint.value = ''
  } catch (e) {
    pending.value = ''
    input.value = content
    hint.value = e.message || '发送失败，请稍后重试'
    ElMessage.warning(hint.value)
  } finally {
    sending.value = false
    scrollDown()
  }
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
.mask { position: fixed; inset: 64px 0 0; z-index: 40; background: rgba(20, 24, 32, .45); display: flex; justify-content: flex-end; }
.panel { width: min(520px, 100vw); height: 100%; background: #fff; display: flex; flex-direction: column; box-shadow: -8px 0 24px rgba(0,0,0,.08); }
header { display: flex; justify-content: space-between; align-items: center; padding: 16px 18px; border-bottom: 1px solid #ebeef5; }
.close { border: 0; background: none; font-size: 22px; color: #909399; cursor: pointer; }
.hint { margin: 12px 16px 0; }
.stream { flex: 1; overflow: auto; padding: 16px 18px; }
.welcome span { display: inline-block; padding: 2px 8px; border-radius: 999px; background: #ecf5ff; color: #409eff; font-size: 12px; }
.welcome h3 { margin: 10px 0 8px; font-size: 20px; }
.welcome p { color: #606266; line-height: 1.6; }
.msg { margin-bottom: 16px; }
.msg.user { padding: 10px 12px; border-radius: 10px; background: #f4f8ff; }
.meta { display: flex; gap: 8px; align-items: baseline; margin-bottom: 6px; color: #909399; }
.meta b { color: #303133; }
.plain { margin: 0; white-space: pre-wrap; line-height: 1.6; }
.muted { color: #909399; }
.acts { display: flex; justify-content: flex-end; gap: 10px; margin-top: 6px; }
.acts button { border: 0; background: none; color: #409eff; cursor: pointer; font-size: 13px; }
.context { margin: 0; padding: 8px 16px; border-top: 1px solid #ebeef5; color: #606266; font-size: 12px; line-height: 1.5; }
.context b { color: #409eff; margin-right: 8px; }
.composer { padding: 10px 16px 16px; border-top: 1px solid #f2f3f5; }
.bar { display: flex; justify-content: space-between; align-items: center; gap: 8px; margin-top: 8px; }
.quick { display: flex; gap: 8px; }
.quick button { border: 1px solid #f3d19e; background: #fdf6ec; color: #e6a23c; border-radius: 999px; padding: 4px 10px; cursor: pointer; }
.send { display: flex; align-items: center; gap: 8px; color: #c0c4cc; font-size: 12px; }
.go { width: 36px; height: 36px; border: 0; border-radius: 50%; background: #e6a23c; color: #fff; cursor: pointer; }
.go:disabled { opacity: .5; cursor: not-allowed; }
</style>
