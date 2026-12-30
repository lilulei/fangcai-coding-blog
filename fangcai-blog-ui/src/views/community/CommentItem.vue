<template>
  <div class="item" data-test="comment">
    <el-avatar :size="small ? 28 : 36" :src="comment.author.avatar || undefined" class="cm-avatar">
      {{ (comment.author.avatarStr || comment.author.nickName).slice(0, 2) }}
    </el-avatar>
    <div class="body">
      <div class="cm-meta">
        <b>{{ comment.author.nickName }}</b>
        <span v-if="comment.replyToName" class="bc-muted">回复 @{{ comment.replyToName }}</span>
        <el-tag v-if="comment.pending" size="small" type="warning">审核中，仅自己可见</el-tag>
      </div>
      <p class="cm-text">{{ comment.content }}</p>
      <div class="cm-meta bc-muted">
        <span>{{ shortTime(comment.postTime) }}</span>
        <el-button v-if="canReply && !comment.pending" link size="small" @click="$emit('reply', comment)">回复</el-button>
        <el-button v-if="comment.mine" link size="small" type="danger" @click="$emit('remove', comment)">删除</el-button>
      </div>
      <slot/>
    </div>
  </div>
</template>

<script setup>
import {shortTime} from './useCommunity.js'

defineProps({comment: Object, canReply: Boolean, small: Boolean})
defineEmits(['reply', 'remove'])
</script>

<style scoped>
.item {
  display: flex;
  gap: 12px;
  padding-top: 16px;
}

.body {
  flex: 1;
  min-width: 0;
  display: flex;
  flex-direction: column;
  gap: 4px;
}

b {
  font-size: 14px;
  overflow-wrap: anywhere;
}

.cm-meta .el-button {
  margin-left: 0;
}
</style>
