<template>
  <MdPreview class="bc-md" :editorId="id" :modelValue="shown" :codeFoldable="false"
             noMermaid noKatex noHighlight noImgZoomIn :sanitize="sanitize"/>
</template>

<script setup>
import {computed} from 'vue'
import {MdPreview} from 'md-editor-v3'
import 'md-editor-v3/lib/preview.css'
import {readingMarkdown} from '@/components/js/readingMarkdown.js'

const props = defineProps({id: {type: String, required: true}, content: String})
const shown = computed(() => readingMarkdown(props.content || ''))

const BLOCKED = 'script,style,iframe,frame,object,embed,form,link,meta,base,svg,math'

// 去掉可执行脚本的标签和属性
const sanitize = (html) => {
  const tpl = document.createElement('template')
  tpl.innerHTML = html
  tpl.content.querySelectorAll(BLOCKED).forEach(el => el.remove())
  tpl.content.querySelectorAll('*').forEach(el => {
    for (const {name, value} of [...el.attributes]) {
      const attr = name.toLowerCase()
      const url = value.replace(/[\s\u0000-\u001f]/g, '').toLowerCase()
      if (attr.startsWith('on') || attr === 'srcdoc' || attr === 'style'
          || (['href', 'src', 'xlink:href', 'action', 'formaction'].includes(attr)
              && /^(javascript|vbscript|data:text)/.test(url))) {
        el.removeAttribute(name)
      }
    }
  })
  return tpl.innerHTML
}
</script>

<style scoped>
.bc-md :deep(.md-editor-preview-wrapper) {
  padding: 0;
}

.bc-md :deep(.md-editor-preview) {
  font-size: 15px;
  overflow-wrap: anywhere;
}
.bc-md :deep(.md-player),
.bc-md :deep(.md-pdf) {
  width: 100%;
  max-width: 100%;
}
.bc-md :deep(.md-video) {
  display: block;
  width: 100%;
  height: auto;
  max-height: none;
  aspect-ratio: 16 / 9;
  background: #000;
  object-fit: contain;
}
.bc-md :deep(.md-mindmap) {
  margin: 0 0 16px;
}
</style>
