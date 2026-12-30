<template>
  <aside class="toc" aria-label="本文目录">
    <div class="toc-head">
      <b>本文目录</b>
      <button type="button" class="link" @click="folded = !folded">{{ folded ? '展开' : '收起' }}</button>
    </div>
    <nav v-show="!folded">
      <a v-for="h in headings" :key="h.id" :href="'#' + h.id" :class="['item', {active: h.id === current, sub: h.level > 2}]"
         @click.prevent="jump(h.id)">{{ h.text }}</a>
      <p v-if="!headings.length" class="empty">暂无目录</p>
    </nav>
  </aside>
</template>

<script setup>
import {nextTick, onBeforeUnmount, ref, watch} from 'vue'

const props = defineProps({root: {type: String, default: ''}, content: String})
const headings = ref([])
const current = ref('')
const folded = ref(false)

const slug = (text, i) => `h-${i}-${text.replace(/\s+/g, '-').slice(0, 24)}`

const scan = async () => {
  await nextTick()
  const root = props.root ? document.getElementById(props.root) : document
  const nodes = [...(root || document).querySelectorAll('h1,h2,h3,h4')]
  headings.value = nodes.map((el, i) => {
    if (!el.id) el.id = slug(el.textContent || `heading-${i}`, i)
    return {id: el.id, text: (el.textContent || '').trim(), level: Number(el.tagName.slice(1))}
  }).filter(h => h.text)
  current.value = headings.value[0]?.id || ''
}

const jump = (id) => {
  current.value = id
  document.getElementById(id)?.scrollIntoView({behavior: 'smooth', block: 'start'})
}

const onScroll = () => {
  const hit = headings.value.findLast?.(h => {
    const el = document.getElementById(h.id)
    return el && el.getBoundingClientRect().top < 140
  })
  if (hit) current.value = hit.id
}

watch(() => props.content, scan, {immediate: true})
window.addEventListener('scroll', onScroll, {passive: true})
onBeforeUnmount(() => window.removeEventListener('scroll', onScroll))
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
.item {
  display: block;
  padding: 6px 4px;
  color: #606266;
  font-size: 13px;
  text-decoration: none;
  line-height: 1.4;
}
.item.sub { padding-left: 14px; }
.item.active, .item:hover { color: #f07c16; }
.empty { margin: 8px 0 0; color: #a8abb2; font-size: 12px; }
</style>
