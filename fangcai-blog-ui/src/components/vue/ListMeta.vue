<template>
  <div class="item-meta">
    <span>发布于 {{ (time || '').slice(0, 10) }}</span>
    <span class="meta-num" title="浏览数"><el-icon><View/></el-icon>{{ views || 0 }}</span>
    <span class="meta-num" title="评论数" data-test="comment-count"><el-icon><Comment/></el-icon>{{ comments || 0 }}</span>
  </div>
</template>

<script setup>
defineProps({time: String, views: Number, comments: Number})
</script>

<style scoped>
.meta-num {
  display: inline-flex;
  align-items: center;
  gap: 6px;
}
</style>
