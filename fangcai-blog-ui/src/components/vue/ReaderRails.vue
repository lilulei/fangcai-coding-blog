<template>
  <button type="button" class="rail left" data-test="rail-left"
          :aria-label="leftOpen ? '隐藏左侧' : '展开左侧'"
          :style="leftStyle" @click="$emit('toggleLeft')">{{ leftOpen ? '‹' : '›' }}</button>
  <button type="button" class="rail right" data-test="rail-right"
          :aria-label="rightOpen ? '隐藏右侧' : '展开右侧'"
          :style="rightStyle" @click="$emit('toggleRight')">{{ rightOpen ? '›' : '‹' }}</button>
</template>

<script setup>
import {onBeforeUnmount, onMounted, ref, watch} from 'vue'

const props = defineProps({
  leftOpen: {type: Boolean, default: true},
  rightOpen: {type: Boolean, default: true},
  anchor: {type: String, default: '.reader-main'},
})
defineEmits(['toggleLeft', 'toggleRight'])

const leftStyle = ref({})
const rightStyle = ref({})

const place = () => {
  const main = document.querySelector(props.anchor)
  if (!main) return
  const box = main.getBoundingClientRect()
  leftStyle.value = {left: `${Math.max(8, box.left - 14)}px`}
  rightStyle.value = {left: `${Math.min(window.innerWidth - 36, box.right - 14)}px`}
}

onMounted(() => {
  place()
  window.addEventListener('resize', place)
  window.addEventListener('scroll', place, {passive: true})
})
onBeforeUnmount(() => {
  window.removeEventListener('resize', place)
  window.removeEventListener('scroll', place)
})
watch(() => [props.leftOpen, props.rightOpen], () => requestAnimationFrame(place))
</script>

<style scoped>
.rail {
  position: fixed;
  top: 50%;
  z-index: 18;
  width: 28px;
  height: 28px;
  margin-top: -14px;
  border: 1px solid #e4e7ed;
  border-radius: 50%;
  background: #fff;
  color: #909399;
  box-shadow: 0 1px 4px rgba(0, 0, 0, 0.12);
  cursor: pointer;
  line-height: 26px;
  padding: 0;
  font-size: 16px;
}
.rail:hover { color: #409eff; border-color: #c6e2ff; }
@media (max-width: 1100px) {
  .rail { display: none; }
}
</style>
