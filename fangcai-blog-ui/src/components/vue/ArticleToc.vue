<template>
  <aside class="toc" aria-label="本文目录">
    <div class="toc-head">
      <b>本文目录</b>
      <button type="button" class="link" data-test="toc-fold" @click="folded = !folded">{{ folded ? '展开' : '收起' }}</button>
    </div>
    <nav v-show="!folded">
      <div v-for="node in tree" :key="node.id">
        <div class="row">
          <button v-if="node.children.length" type="button" class="twist" :aria-label="node.open ? '收起下级' : '展开下级'"
                  @click="node.open = !node.open">{{ node.open ? '▾' : '▸' }}</button>
          <a :href="'#' + node.id" :class="['item', {active: node.id === current}]" @click.prevent="jump(node.id)">{{ node.text }}</a>
        </div>
        <div v-if="node.open" class="kids">
          <div v-for="child in node.children" :key="child.id">
            <div class="row sub">
              <button v-if="child.children.length" type="button" class="twist" @click="child.open = !child.open">{{ child.open ? '▾' : '▸' }}</button>
              <a :href="'#' + child.id" :class="['item', {active: child.id === current}]" @click.prevent="jump(child.id)">{{ child.text }}</a>
            </div>
            <a v-for="leaf in child.open ? child.children : []" :key="leaf.id" :href="'#' + leaf.id"
               :class="['item', 'leaf', {active: leaf.id === current}]" @click.prevent="jump(leaf.id)">{{ leaf.text }}</a>
          </div>
        </div>
      </div>
      <p v-if="!headings.length" class="empty">暂无目录</p>
    </nav>
    <button type="button" class="link comment-link" data-test="toc-comments" @click="toComments">去留言</button>
  </aside>
</template>

<script setup>
import {nextTick, onBeforeUnmount, ref, watch} from 'vue'

const props = defineProps({root: {type: String, default: ''}, content: String})
const headings = ref([])
const tree = ref([])
const current = ref('')
const folded = ref(false)

const slug = (text, i) => `h-${i}-${text.replace(/\s+/g, '-').slice(0, 24)}`
let timer = 0
let tries = 0

const buildTree = (list) => {
  const roots = []
  const stack = []
  for (const h of list) {
    const node = {...h, children: [], open: true}
    while (stack.length && stack[stack.length - 1].level >= node.level) stack.pop()
    if (!stack.length) roots.push(node)
    else stack[stack.length - 1].children.push(node)
    stack.push(node)
  }
  return roots
}

const scan = async () => {
  await nextTick()
  const root = props.root ? document.getElementById(props.root) : document
  const nodes = [...(root || document).querySelectorAll('h1,h2,h3,h4')]
  headings.value = nodes.map((el, i) => {
    if (!el.id) el.id = slug(el.textContent || `heading-${i}`, i)
    return {id: el.id, text: (el.textContent || '').trim(), level: Number(el.tagName.slice(1))}
  }).filter(h => h.text)
  tree.value = buildTree(headings.value)
  current.value = headings.value[0]?.id || ''
  if (!headings.value.length && tries < 8) {
    tries += 1
    clearTimeout(timer)
    timer = window.setTimeout(scan, 200)
  }
}

const jump = (id) => {
  current.value = id
  document.getElementById(id)?.scrollIntoView({behavior: 'smooth', block: 'start'})
}
const toComments = () => document.querySelector('[data-test=interaction]')?.scrollIntoView({behavior: 'smooth', block: 'start'})

const onScroll = () => {
  const hit = headings.value.findLast?.(h => {
    const el = document.getElementById(h.id)
    return el && el.getBoundingClientRect().top < 140
  })
  if (hit) current.value = hit.id
}

watch(() => props.content, () => {
  tries = 0
  clearTimeout(timer)
  scan()
}, {immediate: true})
window.addEventListener('scroll', onScroll, {passive: true})
onBeforeUnmount(() => {
  clearTimeout(timer)
  window.removeEventListener('scroll', onScroll)
})
</script>

<style scoped>
.toc {
  padding: 16px 14px;
  border-radius: 10px;
  background: #fff;
  box-shadow: 0 1px 4px rgba(0, 0, 0, .04);
}
.toc-head {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 10px;
  font-size: 14px;
}
.link {
  border: 0;
  background: none;
  color: #409eff;
  cursor: pointer;
  font-size: 12px;
}
.comment-link { display: block; margin: 12px 0 0; padding: 0; }
.row { display: flex; align-items: flex-start; gap: 2px; }
.row.sub { padding-left: 12px; }
.twist { border: 0; background: none; color: #909399; cursor: pointer; padding: 4px 0; }
.item {
  display: block;
  padding: 6px 4px;
  color: #606266;
  font-size: 13px;
  text-decoration: none;
  line-height: 1.4;
}
.item.leaf { padding-left: 28px; }
.item.active, .item:hover { color: #f07c16; }
.empty { margin: 8px 0 0; color: #a8abb2; font-size: 12px; }
</style>
