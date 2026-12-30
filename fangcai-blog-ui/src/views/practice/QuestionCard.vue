<template>
  <div class="qc">
    <div v-if="!hideHead" class="qc-head">
      <el-tag size="small" :type="question.questionType === 2 ? 'warning' : 'info'">
        {{ TYPE_NAMES[question.questionType] || TYPE_NAMES[0] }}
      </el-tag>
      <span v-if="!hideName" class="qc-name">{{ question.name }}</span>
    </div>
    <MarkdownView v-if="!hideIntro && question.intro" :id="`${uid}-intro`" :content="question.intro"/>

    <div v-if="choice" class="qc-options" :role="multi ? 'group' : 'radiogroup'" aria-label="选项">
      <button v-for="(text, i) in question.options" :key="i" type="button" class="qc-option"
              :class="optionClass(optionKey(i))" :role="multi ? 'checkbox' : 'radio'"
              :aria-checked="selected.includes(optionKey(i))" :disabled="locked"
              @click="toggle(optionKey(i))">
        <span class="qc-key" :class="{square: multi}">{{ optionKey(i) }}</span>
        <span class="qc-text">{{ text }}</span>
      </button>
    </div>
    <el-input v-else-if="!locked" v-model="essay" type="textarea" :rows="5" maxlength="5000" show-word-limit
              placeholder="写下你的答案，提交后可对照参考答案" aria-label="我的答案"/>

    <div v-if="!locked && !(autoSubmit && choice && !multi)" class="qc-submit">
      <el-button type="primary" :disabled="!value" :loading="submitting" @click="$emit('submit', value)">
        提交答案
      </el-button>
      <span v-if="multi" class="qc-muted">多选题需全部选对才算正确</span>
    </div>

    <div v-if="answer" class="qc-result" :class="RESULT_CLASS[answer.result]" data-test="result">
      <div class="qc-verdict">{{ RESULT_NAMES[answer.result] }}</div>
      <template v-if="answer.result === 3">
        <div>我的答案：<b>{{ choice ? showKeys(answer.userAnswer) : answer.userAnswer }}</b></div>
      </template>
      <template v-else-if="choice">
        <div>我的答案：<b>{{ showKeys(answer.userAnswer) }}</b>　正确答案：<b>{{ showKeys(answer.correctAnswer) }}</b></div>
      </template>
      <template v-else>
        <div class="qc-label">我的答案</div>
        <div class="qc-plain">{{ answer.userAnswer }}</div>
        <div class="qc-label">参考答案</div>
        <MarkdownView :id="`${uid}-answer`" :content="answer.correctAnswer || '暂无参考答案'"/>
      </template>
      <template v-if="answer.analysis">
        <div class="qc-label">解析</div>
        <MarkdownView :id="`${uid}-analysis`" :content="answer.analysis"/>
      </template>
    </div>
    <div v-else-if="readonly" class="qc-muted">{{ lockedHint }}</div>
  </div>
</template>

<script setup>
import {computed, ref, watch} from 'vue'
import MarkdownView from '@/views/bootcamp/MarkdownView.vue'
import {isChoice, optionKey, RESULT_CLASS, RESULT_NAMES, showKeys, splitKeys, TYPE_NAMES} from './usePractice.js'

const props = defineProps({
  // {questionId, name, intro, questionType, options}
  question: {type: Object, required: true},
  answer: Object,
  submitting: Boolean,
  readonly: Boolean,
  lockedHint: {type: String, default: '未作答'},
  hideName: Boolean,
  hideIntro: Boolean,
  hideHead: Boolean,
  autoSubmit: Boolean,
  prefix: {type: String, default: 'qc'},
})
const emit = defineEmits(['submit'])

const picked = ref([])
const essay = ref('')
watch(() => props.question.questionId, () => {
  picked.value = []
  essay.value = ''
})

const uid = computed(() => `${props.prefix}-${props.question.questionId}`)
const choice = computed(() => isChoice(props.question.questionType))
const multi = computed(() => props.question.questionType === 2)
const locked = computed(() => props.readonly || (!!props.answer && props.answer.result !== 3))
const selected = computed(() => props.answer ? (choice.value ? splitKeys(props.answer.userAnswer) : []) : picked.value)
const value = computed(() => choice.value ? [...picked.value].sort().join(',') : essay.value.trim())

const toggle = (key) => {
  if (locked.value || props.submitting) return
  if (!multi.value) {
    picked.value = [key]
    if (props.autoSubmit) emit('submit', key)
  } else picked.value = picked.value.includes(key) ? picked.value.filter(k => k !== key) : [...picked.value, key]
}

const optionClass = (key) => {
  const on = selected.value.includes(key)
  if (!props.answer || props.answer.result === 3) return {on}
  if (splitKeys(props.answer.correctAnswer).includes(key)) return {right: true}
  return {wrong: on}
}
</script>

<style scoped>
.qc {
  display: flex;
  flex-direction: column;
  gap: 14px;
  min-width: 0;
}

.qc-head {
  display: flex;
  align-items: baseline;
  gap: 10px;
}

.qc-head .el-tag {
  flex-shrink: 0;
}

.qc-name {
  font-size: 17px;
  font-weight: 600;
  line-height: 1.6;
  overflow-wrap: anywhere;
}

.qc-options {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.qc-option {
  display: flex;
  align-items: flex-start;
  gap: 12px;
  width: 100%;
  padding: 11px 14px;
  border: 1px solid #dcdfe6;
  border-radius: 8px;
  background: #fff;
  color: #303133;
  font-family: inherit;
  font-size: 15px;
  line-height: 26px;
  text-align: left;
  cursor: pointer;
  transition: border-color .15s, background .15s;
}

.qc-option:disabled {
  cursor: default;
}

.qc-option:not(:disabled):hover, .qc-option.on {
  border-color: var(--el-color-primary);
}

.qc-option.on {
  background: var(--el-color-primary-light-9);
}

.qc-key {
  flex: 0 0 26px;
  height: 26px;
  border-radius: 50%;
  background: #f0f2f5;
  text-align: center;
  font-size: 13px;
  font-weight: 600;
}

.qc-key.square {
  border-radius: 6px;
}

.qc-text {
  white-space: pre-wrap;
  overflow-wrap: anywhere;
  min-width: 0;
}

.on .qc-key {
  background: var(--el-color-primary);
  color: #fff;
}

.qc-option.right {
  border-color: #95d475;
  background: #f0f9eb;
}

.qc-option.right .qc-key {
  background: #529b2e;
  color: #fff;
}

.qc-option.wrong {
  border-color: #f89898;
  background: #fef0f0;
}

.qc-option.wrong .qc-key {
  background: #d9480f;
  color: #fff;
}

.qc-submit {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 12px;
}

.qc-muted {
  color: #8492a6;
  font-size: 13px;
}

.qc-result {
  padding: 14px 16px;
  border-radius: 8px;
  border-left: 4px solid #909399;
  background: #f7f8fa;
  font-size: 14px;
  line-height: 1.8;
}

.qc-result :deep(.md-editor) {
  background: transparent;
}

.qc-result.right {
  border-left-color: #529b2e;
}

.qc-result.wrong {
  border-left-color: #d9480f;
}

.qc-verdict {
  font-size: 16px;
  font-weight: 700;
}

.right .qc-verdict {
  color: #3c9a2a;
}

.wrong .qc-verdict {
  color: #c2410c;
}

.qc-label {
  margin-top: 8px;
  font-weight: 600;
  color: #606266;
}

.qc-plain {
  white-space: pre-wrap;
  overflow-wrap: anywhere;
}
</style>
