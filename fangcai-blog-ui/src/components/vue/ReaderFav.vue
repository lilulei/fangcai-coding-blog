<template>
  <button type="button" class="reader-fav" :class="{on: fav}" data-test="reader-fav" @click="$emit('toggle')">
    <svg viewBox="0 0 24 24" aria-hidden="true">
      <path d="M12 3.6l2.4 4.86 5.36.78-3.88 3.78.92 5.34L12 15.84 7.2 18.36l.92-5.34L4.24 9.24l5.36-.78L12 3.6z"
            :fill="fav ? 'currentColor' : 'none'" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/>
    </svg>
    <span>{{ fav ? '已收藏' : '收藏' }}</span>
  </button>
</template>

<script setup>
defineProps({fav: Boolean})
defineEmits(['toggle'])
</script>

<style scoped>
.reader-fav {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  border: 0;
  background: none;
  color: #909399;
  cursor: pointer;
  padding: 0;
  font-size: 13px;
}
.reader-fav svg { width: 15px; height: 15px; }
.reader-fav.on { color: #f0a020; }
</style>
