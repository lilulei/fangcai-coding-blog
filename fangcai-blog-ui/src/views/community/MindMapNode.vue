<template>
  <div class="mm-branch">
    <div class="mm-self">
      <button :class="['mm-node', `d${Math.min(depth, 3)}`, {selected: ctx.selected.value === node.key}]"
              :style="depth > 1 ? {'--c': color} : null" data-test="mm-node"
              @click="ctx.select(node)" @dblclick="ctx.rename(node)">{{ node.text }}</button>
      <button v-if="node.children.length" class="mm-fold" :aria-label="node.collapsed ? '展开分支' : '收起分支'"
              @click="ctx.fold(node)">{{ node.collapsed ? node.children.length : '−' }}</button>
    </div>
    <div v-if="node.children.length && !node.collapsed" class="mm-children">
      <MindMapNode v-for="(c, i) in node.children" :key="c.key" :node="c" :depth="depth + 1"
                   :color="depth === 1 ? PALETTE[i % PALETTE.length] : color"/>
    </div>
  </div>
</template>

<script>
const PALETTE = ['#f07c16', '#2f9e8f', '#4c7bd9', '#c2549d', '#7a9a2e', '#8a63d2']
</script>

<script setup>
import {inject} from 'vue'

defineProps({node: Object, depth: Number, color: String})
const ctx = inject('mindMap')
</script>

<style scoped>
.mm-branch, .mm-self {
  display: flex;
  align-items: center;
  flex-shrink: 0;
}

.mm-node {
  flex-shrink: 0;
  width: max-content;
  box-sizing: border-box;
  max-width: 220px;
  padding: 7px 14px;
  border: 2px solid var(--c, #f07c16);
  border-radius: 8px;
  background: #fff;
  color: #1f2d3d;
  font: inherit;
  font-size: 14px;
  line-height: 1.4;
  text-align: left;
  overflow-wrap: anywhere;
  cursor: pointer;
}

.mm-node.d1 {
  padding: 12px 22px;
  background: #f07c16;
  color: #fff;
  font-size: 18px;
  font-weight: 700;
}

.mm-node.d2 {
  background: var(--c);
  color: #fff;
  font-weight: 600;
}

.mm-node.selected {
  outline: 3px solid #303133;
  outline-offset: 2px;
}

.mm-fold {
  position: relative;
  z-index: 1;
  min-width: 20px;
  height: 20px;
  margin-left: 4px;
  padding: 0 4px;
  border: 1px solid #c0c4cc;
  border-radius: 10px;
  background: #fff;
  color: #606266;
  font-size: 12px;
  line-height: 1;
  cursor: pointer;
}

.mm-children {
  position: relative;
  padding-left: 16px;
}

.mm-children::before, .mm-children > .mm-branch::before, .mm-children > .mm-branch::after {
  content: '';
  position: absolute;
  background: #c8cdd4;
}

.mm-children::before {
  left: 0;
  top: 50%;
  width: 16px;
  height: 2px;
}

.mm-children > .mm-branch {
  position: relative;
  padding: 6px 0 6px 18px;
}

.mm-children > .mm-branch::before {
  left: 0;
  top: 50%;
  width: 18px;
  height: 2px;
}

.mm-children > .mm-branch::after {
  left: 0;
  top: 0;
  bottom: 0;
  width: 2px;
}

.mm-children > .mm-branch:first-child::after {
  top: 50%;
}

.mm-children > .mm-branch:last-child::after {
  bottom: calc(50% - 2px);
}
</style>
