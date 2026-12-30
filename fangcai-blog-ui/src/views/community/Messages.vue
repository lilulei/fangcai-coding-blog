<template>
  <CommunityShell :loading="loading" :error="error" plain @retry="load()">
    <div v-if="data" class="sheet">
      <div v-if="data.records.length || unread || type" class="tools">
        <el-radio-group v-model="type" size="small" @change="go(1)">
          <el-radio-button :value="0">全部</el-radio-button>
          <el-radio-button v-for="(name, k) in MESSAGE_TYPES" :key="k" :value="Number(k)">{{ name }}</el-radio-button>
        </el-radio-group>
        <el-checkbox v-model="unread" @change="go(1)">只看未读</el-checkbox>
        <el-button size="small" :disabled="!unreadCount" @click="readAll">全部已读</el-button>
      </div>
      <div v-if="!data.records.length" class="empty">
        <el-icon :size="36" color="#409eff"><Bell/></el-icon>
        <h2>还没有新消息</h2>
        <p>暂无消息</p>
        <p>留言回复、打卡评论和批阅结果会出现在这里。</p>
      </div>
      <article v-for="m in data.records" :key="m.id" :class="['msg', {unread: !m.read}]" data-test="message">
        <button class="msg-head" :aria-expanded="openId === m.id" @click="toggle(m)">
          <span class="dot"/>
          <span class="cm-main">
            <span class="cm-title">{{ m.title }}</span>
            <span class="cm-meta bc-muted">
              <el-tag size="small" :type="m.type === 2 ? 'warning' : 'info'">{{ MESSAGE_TYPES[m.type] }}</el-tag>
              {{ shortTime(m.time) }}
            </span>
          </span>
          <el-icon><ArrowUp v-if="openId === m.id"/><ArrowDown v-else/></el-icon>
        </button>
        <div v-if="openId === m.id" class="msg-body">
          <p class="cm-text">{{ m.content || '（无正文）' }}</p>
          <div class="bc-actions">
            <el-button v-if="m.link" size="small" type="primary" @click="$router.push(m.link)">查看详情</el-button>
            <el-button size="small" @click="remove(m)">删除</el-button>
          </div>
        </div>
      </article>
      <el-pagination v-if="data.total > PAGE_SIZE" class="cm-pager" layout="prev, pager, next"
                     :current-page="page" :page-size="PAGE_SIZE" :total="data.total" @current-change="go"/>
    </div>
  </CommunityShell>
</template>

<script setup>
import {ref} from 'vue'
import {ElMessage} from 'element-plus'
import {ArrowDown, ArrowUp, Bell} from '@element-plus/icons-vue'
import communityApi from '@/api/communityApi.js'
import {refreshUnread, unreadCount} from '@/stores/unreadStore.js'
import CommunityShell from './CommunityShell.vue'
import {attempt, confirmAction, MESSAGE_TYPES, shortTime, useAuthReload, useLoader} from './useCommunity.js'

const PAGE_SIZE = 10
const page = ref(1)
const type = ref(0)
const unread = ref(false)
const openId = ref(null)

const {data, loading, error, load} = useLoader(() =>
    communityApi.messages({type: type.value || undefined, unread: unread.value, page: page.value, pageSize: PAGE_SIZE}))
useAuthReload(() => {
  page.value = 1
  load()
})

const go = (p) => {
  page.value = p
  openId.value = null
  return load({keep: true})
}

const toggle = async (m) => {
  openId.value = openId.value === m.id ? null : m.id
  if (openId.value && !m.read && await attempt(() => communityApi.read(m.id))) {
    m.read = true
    refreshUnread()
  }
}

const readAll = async () => {
  if (await attempt(() => communityApi.readAll())) {
    ElMessage.success('已全部标为已读')
    refreshUnread()
    go(unread.value ? 1 : page.value)
  }
}

const remove = async (m) => {
  if (!await confirmAction('确定删除这条站内信吗？')) return
  if (await attempt(() => communityApi.deleteMessage(m.id))) {
    ElMessage.success('已删除')
    refreshUnread()
    go(data.value.records.length === 1 && page.value > 1 ? page.value - 1 : page.value)
  }
}
</script>

<style scoped>
.sheet { box-sizing: border-box; max-width: 520px; margin: 28px auto 0; background: #fff; border-radius: 12px; min-height: 168px; padding: 28px 24px 20px; }
.tools { display: flex; flex-wrap: wrap; gap: 10px; align-items: center; margin-bottom: 12px; }
.empty { padding: 28px 16px 24px; text-align: center; color: #8492a6; }
.empty h2 { margin: 16px 0 8px; color: #303133; font-size: 18px; }
.empty p { margin: 4px 0; font-size: 13px; }
.msg { border-bottom: 1px solid #f0f2f5; }
.msg-head { display: flex; align-items: center; gap: 12px; width: 100%; padding: 14px 8px; border: none; background: none; color: #606266; font: inherit; text-align: left; cursor: pointer; }
.msg-head:hover { background: #fef8f2; }
.dot { width: 8px; height: 8px; flex-shrink: 0; border-radius: 50%; }
.unread .dot { background: #f56c6c; }
.unread .cm-title { color: #1f2d3d; font-weight: 700; }
.msg-body { padding: 0 8px 16px 28px; }
</style>
