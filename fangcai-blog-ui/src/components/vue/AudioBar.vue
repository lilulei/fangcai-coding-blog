<template>
  <div v-if="src || always" class="audio-bar" data-test="audio-bar">
    <span>{{ kind }}：{{ title || '本篇讲解' }}</span>
    <button type="button" data-test="audio-play" :disabled="!src" @click="toggle">{{ !src ? '暂无内容' : playing ? '暂停' : '点击播放' }}</button>
    <audio v-if="src" ref="player" :src="src" preload="none" @ended="playing = false" @pause="playing = false" @play="playing = true"/>
  </div>
</template>

<script setup>
import {ref} from 'vue'
import {ElMessage} from 'element-plus'

defineProps({src: String, title: String, kind: {type: String, default: '音频'}, always: Boolean})
const player = ref()
const playing = ref(false)
const toggle = async () => {
  const el = player.value
  if (!el) return
  try {
    if (el.paused) await el.play()
    else el.pause()
  } catch (e) {
    ElMessage.warning('音频暂时无法播放')
  }
}
</script>

<style scoped>
.audio-bar {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 12px;
  margin: 0 0 16px;
  padding: 12px 14px;
  border-radius: 8px;
  background: #2f3542;
  color: #fff;
}
.audio-bar button {
  border: 0;
  border-radius: 999px;
  padding: 6px 12px;
  background: #409eff;
  color: #fff;
  cursor: pointer;
}
audio { display: none; }
</style>
