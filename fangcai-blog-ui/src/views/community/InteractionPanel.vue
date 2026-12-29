<template>
  <section class="bc-panel interaction" data-test="interaction" v-loading="loading">
    <div v-if="error" class="state bc-muted">
      评论与收藏加载失败：{{ error }} <el-button link type="primary" @click="load()">重试</el-button>
    </div>
    <template v-else-if="data">
      <div class="bc-head">
        <h3>评论 <span v-if="!data.commentsLocked" class="bc-muted" data-test="comment-total">({{ data.total }})</span></h3>
        <el-button :type="data.favorited ? 'warning' : 'default'" :plain="data.favorited" :loading="starring"
                   :icon="data.favorited ? StarFilled : Star" data-test="favorite" @click="toggleFavorite">
          {{ data.favorited ? '已收藏' : '收藏' }} {{ data.favoriteCount }}
        </el-button>
      </div>

      <p v-if="data.commentsLocked" class="state bc-muted">获得全文阅读权限后可查看和发表评论</p>
      <template v-else>
        <el-alert v-if="!data.commentEnabled" type="info" :closable="false" title="评论功能暂时关闭"/>
        <template v-else>
          <p v-if="data.notice" class="notice">{{ data.notice }}</p>
          <div v-if="!userStore.isLogin()" class="guest">
            <el-button type="primary" plain @click="userStore.openLoginDialog()">登录后参与评论</el-button>
          </div>
          <div v-else>
            <el-input v-model="draft" type="textarea" :rows="3" :maxlength="data.maxLength" show-word-limit
                      placeholder="写下你的想法（纯文本）" aria-label="评论内容"/>
            <div class="submit">
              <el-button type="primary" :disabled="!draft.trim()" :loading="posting && !replyTo" @click="post()">发表评论</el-button>
            </div>
          </div>
        </template>

        <div v-if="collapsed && data.total">
          <el-button link type="primary" class="expand" @click="collapsed = false">
            展开 {{ data.total }} 条评论（可能包含答案）
          </el-button>
        </div>
        <template v-else>
          <el-empty v-if="!data.comments.records.length" :image-size="60" description="还没有评论，来说两句吧"/>
          <CommentItem v-for="c in data.comments.records" :key="c.id" :comment="c" :can-reply="data.commentEnabled"
                       @reply="startReply" @remove="remove">
            <div v-if="c.replies.length || replyRoot === c.id" class="replies">
              <CommentItem v-for="r in c.replies" :key="r.id" :comment="r" small :can-reply="data.commentEnabled"
                           @reply="startReply" @remove="remove"/>
              <div v-if="replyRoot === c.id" class="reply-box">
                <el-input v-model="replyDraft" type="textarea" :rows="2" :maxlength="data.maxLength" show-word-limit
                          :placeholder="`回复 @${replyTo.author.nickName}`" aria-label="回复内容"/>
                <div class="submit">
                  <el-button size="small" @click="cancelReply">取消</el-button>
                  <el-button size="small" type="primary" :disabled="!replyDraft.trim()" :loading="posting"
                             @click="post(replyTo)">发送回复</el-button>
                </div>
              </div>
            </div>
          </CommentItem>
          <el-pagination v-if="data.comments.total > PAGE_SIZE" class="cm-pager" layout="prev, pager, next"
                         :current-page="page" :page-size="PAGE_SIZE" :total="data.comments.total"
                         @current-change="go"/>
        </template>
      </template>
    </template>
  </section>
</template>

<script setup>
import {ref, watch} from 'vue'
import {ElMessage} from 'element-plus'
import {Star, StarFilled} from '@element-plus/icons-vue'
import communityApi from '@/api/communityApi.js'
import {useReload} from '@/views/bootcamp/useBootcamp.js'
import CommentItem from './CommentItem.vue'
import {attempt, confirmAction, useLoader} from './useCommunity.js'
import '@/views/bootcamp/bootcamp.css'
import './community.css'

const PAGE_SIZE = 10
const props = defineProps({
  type: {type: Number, required: true},
  targetId: {type: Number, required: true},
  // 作答前折叠评论，避免剧透
  hideComments: Boolean,
})

const page = ref(1)
const draft = ref('')
const replyDraft = ref('')
const replyTo = ref(null)
const replyRoot = ref(null)
const posting = ref(false)
const starring = ref(false)
const collapsed = ref(props.hideComments)
watch(() => props.hideComments, v => collapsed.value = v)

const {data, loading, error, load} = useLoader(() =>
    communityApi.interaction(props.type, props.targetId, {page: page.value, pageSize: PAGE_SIZE}))

const cancelReply = () => {
  replyTo.value = null
  replyRoot.value = null
  replyDraft.value = ''
}

const userStore = useReload(() => {
  page.value = 1
  draft.value = ''
  collapsed.value = props.hideComments
  cancelReply()
  load()
}, () => [props.type, props.targetId])

const go = (p) => {
  page.value = p
  cancelReply()
  return load({keep: true})
}

const toggleFavorite = async () => {
  if (!userStore.isLogin()) return userStore.openLoginDialog()
  starring.value = true
  const next = !data.value.favorited
  if (await attempt(() => communityApi.favorite(props.type, props.targetId, next))) {
    ElMessage.success(next ? '已收藏，可在个人中心查看' : '已取消收藏')
    await load({keep: true})
  }
  starring.value = false
}

const startReply = (c) => {
  if (!userStore.isLogin()) return userStore.openLoginDialog()
  const root = data.value.comments.records.find(r => r.id === c.id || r.replies.some(x => x.id === c.id))
  replyTo.value = c
  replyRoot.value = root.id
}

const post = async (target) => {
  if (posting.value) return
  posting.value = true
  const id = props.targetId
  await attempt(async () => {
    const res = await communityApi.addComment({
      targetType: props.type, targetId: id, replyToId: target?.id,
      content: target ? replyDraft.value : draft.value,
    })
    ElMessage.success(res.pending ? '评论已提交，审核通过后公开'
        : res.points ? `评论成功，积分 +${res.points}` : '评论成功')
    if (id !== props.targetId) return
    collapsed.value = false
    if (target) {
      cancelReply()
      await load({keep: true})
    } else {
      draft.value = ''
      await go(1)
    }
  })
  posting.value = false
}

const remove = async (c) => {
  const hint = c.replies.length ? '确定删除这条评论吗？其下的回复会一并删除。' : '确定删除这条评论吗？'
  if (!await confirmAction(hint)) return
  if (await attempt(() => communityApi.deleteComment(c.id))) {
    ElMessage.success('已删除')
    const last = page.value > 1 && data.value.comments.records.length === 1 && data.value.comments.records[0].id === c.id
    await go(last ? page.value - 1 : page.value)
  }
}
</script>

<style scoped>
.interaction {
  margin-top: 16px;
  min-height: 60px;
  color: #1f2d3d;
  text-align: left;
}

.state {
  margin: 8px 0;
}

.notice {
  margin: 0 0 10px;
  padding: 8px 12px;
  border-radius: 6px;
  background: #fff5ec;
  color: #8a5a2b;
  font-size: 13px;
  overflow-wrap: anywhere;
}

.guest {
  padding: 18px;
  text-align: center;
  background: #f7f8fa;
  border-radius: 8px;
}

.submit {
  display: flex;
  justify-content: flex-end;
  margin-top: 8px;
}

.expand {
  margin-top: 14px;
}

.replies {
  margin-top: 6px;
  padding: 0 14px 12px;
  background: #f7f8fa;
  border-radius: 8px;
}

.reply-box {
  margin-top: 12px;
}
</style>
