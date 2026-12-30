<template>
  <div class="exam" data-test="daily-exam">
    <div class="exam-main">
      <header class="exam-head">
        <div>
          <button type="button" class="back" @click="$emit('back')">返回</button>
          <h2>{{ record.title }}</h2>
        </div>
        <button type="button" class="fav" data-test="fav-question" @click="toggleFav">{{ fav ? '已收藏' : '收藏' }}</button>
      </header>
      <div class="tags">
        <span>试卷信息：</span>
        <em>{{ record.examMode === 1 ? '考试模式' : '练习模式' }}</em>
        <em>{{ TYPE_NAMES[current?.questionType] || '题目' }}</em>
        <em v-if="current?.knowledgePoint">{{ current.knowledgePoint }}</em>
        <em>总题数：{{ items.length }}</em>
        <em>已答：{{ record.answeredCount }}</em>
        <em v-if="record.examMode !== 1">正确率：{{ accuracy(record) }}</em>
        <button type="button" class="mode" data-test="mode-switch" :disabled="record.answeredCount > 0 || switching" @click="switchMode">
          切换为{{ record.examMode === 1 ? '练习模式' : '考试模式' }}
        </button>
      </div>
      <p class="stem-label">本题作答</p>
      <MarkdownView v-if="current?.intro" id="daily-exam-stem" :content="current.intro"/>
      <p v-else class="stem">{{ current?.name }}</p>
      <div v-if="choice" class="options">
        <button v-for="(text, i) in current.options" :key="i" type="button" class="option"
                :class="optionClass(optionKey(i))" :disabled="submitting || finished" @click="pick(optionKey(i))">
          <b>{{ optionKey(i) }}</b><span>{{ text }}</span>
        </button>
      </div>
      <div v-else class="essay">
        <el-input v-model="essay" type="textarea" :rows="4" :disabled="finished" placeholder="写下你的答案"/>
        <el-button type="primary" :disabled="!essay.trim() || finished" :loading="submitting" @click="save(essay.trim())">保存答案</el-button>
      </div>
      <div v-if="showResult" class="result" data-test="practice-result">
        <b>{{ RESULT_NAMES[current.answer.result] }}</b>
        <p>正确答案：{{ showKeys(current.answer.correctAnswer) }}</p>
        <MarkdownView id="daily-exam-analysis" :content="current.answer.analysis || '本题暂无单独解析。'"/>
      </div>
      <div class="helper">
        <div>
          <b>解题助手智能体</b>
          <p>结合当前题目讲解思路，或生成一道同类练习。</p>
        </div>
        <el-button type="primary" round data-test="ask-agent" @click="agentOpen = true">去分析</el-button>
      </div>
      <div class="nav">
        <el-button :disabled="index === 0" @click="index--">上一题</el-button>
        <el-button :disabled="index >= items.length - 1" type="primary" plain @click="index++">下一题</el-button>
        <el-button type="primary" data-test="submit-paper" :disabled="!record.answeredCount || submitting" @click="submitPaper">交卷</el-button>
      </div>
    </div>
    <aside class="sheet">
      <div class="sheet-head">
        <b>答题卡</b>
        <el-button type="primary" size="small" data-test="submit-paper-side" :disabled="!record.answeredCount" @click="submitPaper">交卷</el-button>
      </div>
      <div class="nums">
        <button v-for="(item, i) in items" :key="item.questionId" type="button"
                :class="{on: !!item.answer, active: i === index}" @click="index = i">{{ i + 1 }}</button>
      </div>
    </aside>
    <DailyAgentPanel v-if="current" :open="agentOpen" :record-id="record.id" :question-id="current.questionId"
                     :context="agentContext" @close="agentOpen = false"/>
  </div>
</template>

<script setup>
import {computed, ref, watch} from 'vue'
import {ElMessage} from 'element-plus'
import practiceApi from '@/api/practiceApi.js'
import communityApi from '@/api/communityApi.js'
import MarkdownView from '@/views/bootcamp/MarkdownView.vue'
import DailyAgentPanel from './DailyAgentPanel.vue'
import {accuracy, isChoice, optionKey, RESULT_NAMES, showKeys, TYPE_NAMES} from './usePractice.js'

const props = defineProps({detail: {type: Object, required: true}})
const emit = defineEmits(['back', 'finished'])
const record = ref(props.detail.record)
const items = ref(props.detail.items.map(i => ({...i})))
const index = ref(Math.max(0, items.value.findIndex(i => !i.answer)))
const submitting = ref(false)
const switching = ref(false)
const fav = ref(false)
const essay = ref('')
const picked = ref([])
const agentOpen = ref(false)

const current = computed(() => items.value[index.value])
const choice = computed(() => current.value && isChoice(current.value.questionType))
const finished = computed(() => record.value.status === 1)
const showResult = computed(() => record.value.examMode !== 1 && current.value?.answer && current.value.answer.result !== 3)
const agentContext = computed(() => {
  const item = current.value
  const type = TYPE_NAMES[item?.questionType] || '题目'
  const choice = item?.questionType === 2 ? '多选' : item?.questionType === 1 ? '单选' : '问答题'
  const state = record.value.status === 1 ? '已交卷' : item?.answer ? '已作答' : '未作答'
  return {paper: record.value.title, no: index.value + 1, type, choice, state}
})

watch(() => props.detail, (d) => {
  record.value = d.record
  items.value = d.items.map(i => ({...i}))
}, {deep: true})

watch(current, async (item) => {
  picked.value = item?.answer?.userAnswer ? item.answer.userAnswer.split(',') : []
  essay.value = item && !isChoice(item.questionType) ? (item.answer?.userAnswer || '') : ''
  fav.value = false
  if (!item) return
  const info = await communityApi.interaction(3, item.questionId).catch(() => null)
  fav.value = !!info?.favorited
}, {immediate: true})

const optionClass = (key) => {
  const on = picked.value.includes(key) || (current.value?.answer?.userAnswer || '').split(',').includes(key)
  if (!showResult.value) return {on}
  if ((current.value.answer.correctAnswer || '').split(',').includes(key)) return {right: true}
  return {wrong: on}
}

const save = async (answer) => {
  if (!current.value || submitting.value || finished.value) return
  submitting.value = true
  try {
    const res = await practiceApi.answer({recordId: record.value.id, questionId: current.value.questionId, answer})
    current.value.answer = res.answer
    record.value = res.record
    picked.value = (res.answer.userAnswer || '').split(',')
  } finally {
    submitting.value = false
  }
}

const pick = async (key) => {
  if (!choice.value || finished.value) return
  if (current.value.questionType === 2) {
    picked.value = picked.value.includes(key) ? picked.value.filter(k => k !== key) : [...picked.value, key]
    if (!picked.value.length) return
    await save([...picked.value].sort().join(','))
    return
  }
  picked.value = [key]
  await save(key)
}

const switchMode = async () => {
  switching.value = true
  try {
    record.value = await practiceApi.examMode(record.value.id, record.value.examMode === 1 ? 0 : 1)
    ElMessage.success(record.value.examMode === 1 ? '已切换为考试模式，交卷后公布对错' : '已切换为练习模式')
  } finally {
    switching.value = false
  }
}

const submitPaper = async () => {
  submitting.value = true
  try {
    await practiceApi.finish(record.value.id)
    emit('finished', record.value.id)
  } finally {
    submitting.value = false
  }
}

const toggleFav = async () => {
  if (!current.value) return
  const next = !fav.value
  await communityApi.favorite(3, current.value.questionId, next)
  fav.value = next
  ElMessage.success(next ? '已收藏' : '已取消收藏')
}

</script>

<style scoped>
.exam { display: grid; grid-template-columns: minmax(0, 1fr) 220px; gap: 16px; align-items: start; }
.exam-main, .sheet { background: #fff; border-radius: 10px; padding: 18px; }
.exam-head { display: flex; justify-content: space-between; gap: 12px; align-items: flex-start; }
.exam-head h2 { margin: 6px 0 0; font-size: 20px; }
.back, .fav, .mode { border: 0; background: none; color: #409eff; cursor: pointer; }
.tags { display: flex; flex-wrap: wrap; gap: 8px; margin: 12px 0; color: #606266; font-size: 13px; }
.tags em { font-style: normal; padding: 2px 8px; border-radius: 999px; background: #f4f4f5; }
.stem-label { color: #909399; font-size: 13px; }
.options { display: grid; gap: 10px; margin-top: 12px; }
.option { display: flex; gap: 10px; align-items: center; width: 100%; padding: 12px; border: 1px solid #ebeef5; border-radius: 8px; background: #fff; text-align: left; cursor: pointer; }
.option.on { border-color: #409eff; background: #ecf5ff; }
.option.right { border-color: #67c23a; background: #f0f9eb; }
.option.wrong { border-color: #f56c6c; background: #fef0f0; }
.helper { display: flex; justify-content: space-between; gap: 12px; margin-top: 18px; padding: 12px 14px; border-radius: 8px; background: #f5f8ff; }
.helper p { margin: 4px 0 0; color: #909399; font-size: 12px; }
.nav { display: flex; justify-content: flex-end; gap: 8px; margin-top: 16px; }
.sheet-head { display: flex; justify-content: space-between; align-items: center; margin-bottom: 12px; }
.nums { display: grid; grid-template-columns: repeat(3, 1fr); gap: 8px; }
.nums button { height: 36px; border: 1px solid #dcdfe6; border-radius: 6px; background: #fff; cursor: pointer; }
.nums button.on { background: #ecf5ff; border-color: #409eff; }
.nums button.active { outline: 2px solid #409eff; }
.result { margin-top: 14px; padding: 12px; border-radius: 8px; background: #f5f7fa; }
.essay { display: grid; gap: 8px; margin-top: 12px; }
@media (max-width: 860px) { .exam { grid-template-columns: 1fr; } }
</style>
