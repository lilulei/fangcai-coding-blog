<template>
  <div class="report" data-test="practice-report">
    <h2>{{ record.title }}-答题报告</h2>
    <div class="score-row">
      <div>
        <small>本次得分</small>
        <strong>{{ record.correctCount }}<span>/{{ graded || record.totalCount }}</span></strong>
        <p>得分率 {{ rate }}%</p>
      </div>
      <div class="bar-wrap">
        <div class="bar"><i :style="{width: rate + '%'}"/></div>
        <div class="scale"><span>待提高</span><span>良好</span><span>优秀</span></div>
      </div>
    </div>
    <div class="metrics">
      <div><small>答题用时</small><b>{{ duration }}</b></div>
      <div><small>答对题</small><b class="ok">{{ record.correctCount }}</b></div>
      <div><small>答错题</small><b class="bad">{{ record.wrongCount }}</b></div>
      <div><small>未作答</small><b>{{ unanswered }}</b></div>
    </div>
    <section>
      <div class="legend">
        <b>答题卡</b>
        <span class="ok">答对</span><span class="bad">答错</span><span>未作答</span>
      </div>
      <div class="sheet">
        <button v-for="(item, i) in items" :key="item.questionId" type="button" :class="mark(item)" @click="focus = i">{{ i + 1 }}</button>
      </div>
    </section>
    <div class="split">
      <section>
        <h3>知识点分析</h3>
        <p class="sub">先处理靠前的薄弱点</p>
        <article v-for="row in knowledge" :key="row.name" class="know">
          <div><b>{{ row.name }}</b><span :class="row.rate < 60 ? 'bad' : 'ok'">{{ row.rate }}%</span></div>
          <small>答对 {{ row.correct }} / {{ row.total }} 题</small>
        </article>
        <p v-if="!knowledge.length" class="sub">本次题目还没有知识点标记</p>
      </section>
      <section>
        <h3>下一步重点</h3>
        <ul>
          <li v-for="tip in tips" :key="tip">{{ tip }}</li>
        </ul>
        <el-button type="primary" data-test="ai-analysis" :loading="analyzing" @click="runAi">生成 AI 分析</el-button>
        <el-alert v-if="aiHint" class="hint" type="warning" :closable="false" :title="aiHint" data-test="ai-hint"/>
        <pre v-if="aiText" class="ai-text" data-test="ai-text">{{ aiText }}</pre>
      </section>
    </div>
    <section v-if="showParse" class="parse" data-test="parse-panel">
      <h3>题目解析</h3>
      <article v-for="(item, i) in items" :key="'p'+item.questionId">
        <b>第 {{ i + 1 }} 题 {{ item.name }}</b>
        <p>你的答案：{{ item.answer?.userAnswer || '未作答' }}　正确答案：{{ item.answer?.correctAnswer || '交卷后显示' }}</p>
        <MarkdownView :id="'parse-' + item.questionId" :content="parseText(item)"/>
      </article>
    </section>
    <div class="actions">
      <el-button @click="$emit('back')">返回上一页</el-button>
      <el-button data-test="open-parse" @click="showParse = true">查看解析</el-button>
      <el-button type="primary" @click="share">分享打卡成绩</el-button>
    </div>
    <AiFloat prompt="请根据我刚完成的练习，说明下一步该复习什么"/>
  </div>
</template>

<script setup>
import {computed, ref} from 'vue'
import {ElMessage} from 'element-plus'
import practiceApi from '@/api/practiceApi.js'
import MarkdownView from '@/views/bootcamp/MarkdownView.vue'
import AiFloat from '@/components/vue/AiFloat.vue'

const props = defineProps({detail: {type: Object, required: true}})
defineEmits(['back'])
const showParse = ref(false)
const analyzing = ref(false)
const aiText = ref('')
const aiHint = ref('')
const focus = ref(0)

const record = computed(() => props.detail.record)
const items = computed(() => props.detail.items || [])
const graded = computed(() => (record.value.correctCount || 0) + (record.value.wrongCount || 0))
const unanswered = computed(() => items.value.filter(i => !i.answer).length)
const rate = computed(() => {
  const total = record.value.totalCount || 0
  return total ? Math.round((record.value.correctCount || 0) * 100 / total) : 0
})
const duration = computed(() => {
  const s = record.value.durationSeconds
  if (s == null) return '—'
  const m = Math.floor(s / 60)
  return m ? `${m} 分 ${s % 60} 秒` : `${s} 秒`
})
const knowledge = computed(() => {
  const map = new Map()
  for (const item of items.value) {
    const name = item.knowledgePoint || '未标注知识点'
    const row = map.get(name) || {name, correct: 0, total: 0}
    row.total += 1
    if (item.answer?.result === 1) row.correct += 1
    map.set(name, row)
  }
  return [...map.values()].map(r => ({...r, rate: r.total ? Math.round(r.correct * 100 / r.total) : 0}))
      .sort((a, b) => a.rate - b.rate)
})
const tips = computed(() => {
  const weak = knowledge.value.filter(k => k.rate < 100).slice(0, 3)
  if (!weak.length) return ['本次题目都已答对，可以换一套相近练习巩固。']
  return weak.map(k => `先复习「${k.name}」，这组正确率是 ${k.rate}%。`)
})
const mark = (item) => item.answer?.result === 1 ? 'ok' : item.answer ? 'bad' : ''
const parseText = (item) => item.answer?.analysis || (item.answer?.correctAnswer ? `本题暂无单独解析。参考答案：${item.answer.correctAnswer}` : '本题暂无单独解析。')

const runAi = async () => {
  analyzing.value = true
  aiHint.value = ''
  try {
    const note = await practiceApi.analysis(record.value.id)
    aiText.value = note.content
  } catch (e) {
    aiHint.value = e.message || 'AI 服务尚未配置，暂时无法生成分析'
  } finally {
    analyzing.value = false
  }
}
const share = async () => {
  const text = `${record.value.title}：答对 ${record.value.correctCount} 题，正确率 ${rate.value}%`
  try {
    await navigator.clipboard.writeText(text)
    ElMessage.success('成绩已复制，可以发给同学')
  } catch (e) {
    ElMessage.info(text)
  }
}
</script>

<style scoped>
.report { background: #fff; border-radius: 12px; padding: 22px; }
.report h2 { margin: 0 0 16px; }
.score-row { display: grid; grid-template-columns: 180px 1fr; gap: 16px; align-items: center; }
.score-row strong { font-size: 42px; }
.score-row span { font-size: 16px; color: #909399; }
.bar { height: 10px; border-radius: 99px; background: linear-gradient(90deg, #f56c6c, #e6a23c, #67c23a); }
.bar i { display: block; height: 100%; border-radius: 99px; background: rgba(255,255,255,.35); }
.scale, .legend, .metrics { display: flex; justify-content: space-between; gap: 8px; }
.metrics { margin: 16px 0; }
.metrics div, .know { padding: 10px; border-radius: 8px; background: #f5f7fa; }
.metrics b, .know span { display: block; margin-top: 4px; }
.ok { color: #67c23a; } .bad { color: #f56c6c; }
.sheet { display: flex; flex-wrap: wrap; gap: 8px; margin-top: 8px; }
.sheet button { width: 36px; height: 36px; border: 1px solid #dcdfe6; border-radius: 6px; background: #fff; }
.sheet button.ok { background: #f0f9eb; border-color: #67c23a; }
.sheet button.bad { background: #fef0f0; border-color: #f56c6c; }
.split { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-top: 18px; }
.sub { color: #909399; font-size: 13px; }
.know { margin-bottom: 8px; }
.know div { display: flex; justify-content: space-between; }
.hint, .ai-text { margin-top: 10px; }
.ai-text { white-space: pre-wrap; font-family: inherit; }
.parse { margin-top: 18px; }
.parse article { padding: 10px 0; border-top: 1px solid #f0f2f5; }
.actions { display: flex; justify-content: flex-end; gap: 8px; margin-top: 16px; }
@media (max-width: 800px) { .score-row, .split { grid-template-columns: 1fr; } }
</style>
