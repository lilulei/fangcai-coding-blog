<template>
  <div class="theme-wrap" data-test="reader-theme" @click.stop>
    <button type="button" class="theme-btn" data-test="theme-open" @click="open = !open">
      主题 {{ theme.color }}
    </button>
    <div v-if="open" class="theme-menu" data-test="theme-menu">
      <div class="cats">
        <button v-for="g in THEME_GROUPS" :key="g.key" type="button" :class="{on: group === g.key}"
                :data-test="'theme-cat-' + g.key" @click="group = g.key">{{ g.label }}</button>
      </div>
      <div class="opts">
        <button v-for="name in current.options" :key="name" type="button"
                :class="{on: theme[group] === name}" :data-test="'theme-opt-' + name"
                @click="choose(name)">{{ name }}</button>
      </div>
    </div>
  </div>
</template>

<script setup>
import {computed, onBeforeUnmount, onMounted, ref} from 'vue'
import {THEME_GROUPS, useReaderTheme} from '@/views/bootcamp/useReaderTheme.js'

const {theme, pick} = useReaderTheme()
const open = ref(false)
const group = ref('color')
const current = computed(() => THEME_GROUPS.find(g => g.key === group.value) || THEME_GROUPS[0])

const choose = (name) => {
  pick(group.value, name)
}

const onDoc = (e) => {
  if (!e.target.closest?.('[data-test=reader-theme]')) open.value = false
}
onMounted(() => document.addEventListener('click', onDoc))
onBeforeUnmount(() => document.removeEventListener('click', onDoc))
</script>

<style scoped>
.theme-wrap { position: relative; display: inline-flex; }
.theme-btn {
  border: 1px solid #dcdfe6;
  border-radius: 4px;
  background: #fff;
  color: #606266;
  cursor: pointer;
  font-size: 12px;
  padding: 2px 8px;
}
.theme-menu {
  position: absolute;
  top: calc(100% + 6px);
  left: 0;
  z-index: 30;
  display: grid;
  grid-template-columns: 72px 108px;
  min-height: 220px;
  border: 1px solid #ebeef5;
  border-radius: 6px;
  background: #fff;
  box-shadow: 0 6px 18px rgba(0, 0, 0, 0.08);
}
.cats, .opts { display: flex; flex-direction: column; padding: 6px 0; }
.cats { border-right: 1px solid #f0f2f5; background: #fafafa; }
.cats button, .opts button {
  border: 0;
  background: none;
  text-align: left;
  padding: 7px 12px;
  color: #606266;
  cursor: pointer;
  font-size: 13px;
}
.cats button.on { color: #409eff; background: #fff; }
.opts button.on {
  margin: 2px 8px;
  padding: 5px 8px;
  border: 1px solid #dcdfe6;
  border-radius: 4px;
  color: #303133;
}
</style>
