<template>
  <StudioShell :loading="loading" :error="error" wide back="/ai-chat" @retry="load()">
    <template v-if="status">
      <el-alert v-if="!status.ready" class="notice" type="warning" :closable="false" show-icon data-test="ai-unconfigured"
                :title="status.configured ? '暂无可用的 AI 模型' : 'AI 服务尚未配置'">
        {{ status.configured ? '管理员发布模型后即可开始对话。' : '站点管理员还没有接入模型服务，暂时不能发送消息。你仍可以浏览技能和查看历史对话。' }}
        <router-link v-if="userStore.hasAuthCode('aiModel:page')" to="/admin/ai-model" class="link">前往模型配置</router-link>
      </el-alert>

      <div class="layout">
        <aside class="bc-panel side">
          <el-button type="primary" plain class="new" :disabled="sending" @click="open()">＋ 新对话</el-button>
          <p v-if="!chats.length" class="bc-muted empty">暂无历史对话</p>
          <div v-for="c in chats" :key="c.id" :class="['item', {active: chat?.id === c.id}]" data-test="chat-item">
            <button type="button" class="pick" :disabled="sending" @click="open(c.id)">
              <span>{{ c.title }}</span><small>{{ shortTime(c.lastTime) }}</small>
            </button>
            <el-button link type="danger" :disabled="sending" :aria-label="`删除对话 ${c.title}`" @click="remove(c)">
              <el-icon><Delete/></el-icon>
            </el-button>
          </div>
        </aside>

        <section class="bc-panel main">
          <div class="bc-head">
            <h2>{{ chat ? chat.title : 'AI 助手' }}
              <el-tag v-if="chat && chat.skillId" size="small" type="warning">{{ skill?.title || '技能已下线' }}</el-tag>
            </h2>
            <div class="bc-actions">
              <span v-if="status.ready" class="bc-muted">今日 {{ status.usedToday }} / {{ status.dailyLimit }}</span>
              <el-select v-if="status.models.length" :model-value="skill?.modelId || modelId" class="cm-filter"
                         aria-label="选择模型" :disabled="!!skill?.modelId || sending" @change="v => modelId = v">
                <el-option v-for="m in status.models" :key="m.id" :label="m.title" :value="m.id"/>
              </el-select>
            </div>
          </div>

          <div ref="scroller" class="stream">
            <div v-if="!chat && !pending" class="welcome">
              <p class="bc-muted">{{ status.skills.length ? '选择一个技能，或直接提问' : '暂无可用技能，可以直接提问' }}</p>
              <div class="skills">
                <button v-for="s in status.skills" :key="s.id" type="button" data-test="skill"
                        :class="{active: skillId === s.id}" :aria-pressed="skillId === s.id"
                        @click="skillId = skillId === s.id ? null : s.id">
                  <b>{{ s.title }}</b><small>{{ s.description }}</small>
                </button>
              </div>
            </div>
            <div v-for="m in chat?.messages || []" :key="m.id" :class="['msg', m.role]" data-test="chat-msg">
              <p class="cm-text">{{ m.content }}</p>
            </div>
            <template v-if="pending">
              <div class="msg user"><p class="cm-text">{{ pending }}</p></div>
              <div class="msg assistant"><p class="cm-text bc-muted">正在思考…</p></div>
            </template>
          </div>

          <el-alert v-if="sendError" type="error" :title="sendError" class="notice" @close="sendError = ''"/>
          <div class="composer">
            <el-input v-model="input" type="textarea" :autosize="{minRows: 2, maxRows: 6}" maxlength="4000"
                      aria-label="消息内容" :disabled="!!blocked || sending"
                      :placeholder="blocked || skill?.placeholder || '输入你的问题，Enter 发送，Shift+Enter 换行'"
                      @keydown.enter.exact="onEnter"/>
            <el-button type="primary" :disabled="!!blocked || !input.trim()" :loading="sending" @click="send">发送</el-button>
          </div>
        </section>
      </div>
    </template>
  </StudioShell>
</template>

<script setup>
import {computed, nextTick, ref} from 'vue'
import {useRoute, useRouter} from 'vue-router'
import {ElMessage} from 'element-plus'
import {aiApi} from '@/api/studioApi.js'
import StudioShell from './StudioShell.vue'
import {attempt, confirmAction, isValidId, shortTime, useAuthReload, useLoader} from './useStudio.js'

const route = useRoute()
const router = useRouter()
const status = ref(null)
const chats = ref([])
const chat = ref(null)
const skillId = ref(null)
const modelId = ref(null)
const input = ref('')
const pending = ref('')
const sending = ref(false)
const sendError = ref('')
const scroller = ref()

const skill = computed(() => status.value?.skills.find(s => s.id === (chat.value ? chat.value.skillId : skillId.value)))
const blocked = computed(() => {
  const s = status.value
  if (!s.configured) return 'AI 服务尚未配置，暂时无法发送消息'
  if (!s.ready) return '暂无可用的 AI 模型'
  if (chat.value?.skillId && !skill.value) return '该技能已下线，请新建对话'
  if (s.usedToday >= s.dailyLimit) return '今天的对话额度已用完'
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
  return true
})
const userStore = useAuthReload(() => {
  // 新对话发出首条消息后只同步地址，不重新加载
  if (chat.value && String(chat.value.id) === route.params.id) return
  load({keep: !!status.value && !error.value})
}, () => [route.params.id])

const open = (id) => {
  skillId.value = null
  input.value = ''
  router.push(id ? `/ai-chat/${id}` : '/ai-chat')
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
  input.value = ''
  scrollDown()
  try {
    const c = await aiApi.send({chatId: chat.value?.id ?? null, skillId: chat.value ? null : skillId.value,
      modelId: modelId.value, content})
    pending.value = ''
    status.value.usedToday++
    apply(c)
    chats.value = [{id: c.id, title: c.title, lastTime: c.messages.at(-1)?.time}, ...chats.value.filter(x => x.id !== c.id)]
    if (route.name === 'aiChat' && route.params.id !== String(c.id)) router.replace(`/ai-chat/${c.id}`)
  } catch (e) {
    pending.value = ''
    input.value = content
    sendError.value = e.message || '发送失败，请稍后重试'
  } finally {
    sending.value = false
  }
}
const remove = async (c) => {
  if (!await confirmAction(`确定删除对话「${c.title}」吗？`)) return
  if (await attempt(() => aiApi.remove(c.id))) {
    ElMessage.success('已删除')
    chats.value = chats.value.filter(x => x.id !== c.id)
    if (chat.value?.id === c.id) open()
  }
}
</script>

<style scoped>
.notice {
  margin-bottom: 12px;
}

.link {
  color: #d96a0b;
  margin-left: 6px;
}

.layout {
  display: grid;
  grid-template-columns: 240px minmax(0, 1fr);
  gap: 16px;
}

.side {
  padding: 14px;
  max-height: 640px;
  overflow: auto;
}

.new {
  width: 100%;
  margin-bottom: 12px;
}

.empty {
  text-align: center;
}

.item {
  display: flex;
  align-items: center;
  padding: 4px 8px;
  border-radius: 8px;
}

.item.active, .item:hover {
  background: #fef2e8;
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
  border-color: #f07c16;
  background: #fef2e8;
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

.composer {
  display: flex;
  align-items: flex-end;
  gap: 10px;
}

@media (max-width: 768px) {
  .layout {
    grid-template-columns: minmax(0, 1fr);
  }

  .side {
    max-height: 200px;
    margin-bottom: 0;
  }

  .main {
    height: 520px;
  }
}
</style>
