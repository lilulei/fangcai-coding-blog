<template>
  <div>
    <section class="bc-panel">
      <div class="bc-head">
        <span class="pr-meta">
          <b data-test="progress">已答 {{ record.answeredCount }} / {{ items.length }}</b>
          <span class="pr-right">答对 {{ record.correctCount }}</span>
          <span class="pr-wrong">答错 {{ record.wrongCount }}</span>
        </span>
        <el-button v-if="canFinish" size="small" :disabled="submitting" @click="finish">结束本轮</el-button>
      </div>
      <div class="pr-sheet">
        <button v-for="(item, i) in items" :key="item.questionId" type="button"
                :class="[item.answer && RESULT_CLASS[item.answer.result], {active: i === index}]"
                :aria-label="`第 ${i + 1} 题`" @click="index = i">{{ i + 1 }}
        </button>
      </div>
    </section>

    <section v-if="finished" class="bc-panel bc-head" data-test="summary">
      <div>
        <h3>本轮练习已完成</h3>
        <span class="bc-muted">正确率 {{ accuracy(record) }}<template v-if="record.wrongCount">，答错的题目已记入错题记录</template></span>
      </div>
      <div class="bc-actions">
        <el-button @click="$router.push(`/paper/records/${record.id}`)">回看记录</el-button>
        <slot name="done"/>
      </div>
    </section>

    <section v-if="current" class="bc-panel">
      <QuestionCard :question="current" :answer="current.answer" :submitting="submitting"
                    :readonly="finished" @submit="submit"/>
      <div class="bc-actions nav">
        <el-button :disabled="index === 0" @click="index--">上一题</el-button>
        <el-button :type="current.answer ? 'primary' : 'default'" :disabled="index >= items.length - 1"
                   @click="index++">下一题
        </el-button>
      </div>
    </section>
    <section v-else class="bc-panel">
      <el-empty description="本轮的题目都已下线"/>
    </section>
  </div>
</template>

<script setup>
import {computed, ref, watch} from 'vue'
import practiceApi from '@/api/practiceApi.js'
import QuestionCard from './QuestionCard.vue'
import {accuracy, RESULT_CLASS} from './usePractice.js'

const props = defineProps({detail: {type: Object, required: true}})
const emit = defineEmits(['finished'])

const record = ref(null)
const items = ref([])
const index = ref(0)
const submitting = ref(false)

const apply = (detail, keepIndex = false) => {
  record.value = detail.record
  items.value = detail.items.map(i => ({...i}))
  if (!keepIndex || index.value >= items.value.length) {
    index.value = Math.max(0, items.value.findIndex(i => !i.answer))
  }
}
watch(() => props.detail, d => apply(d), {immediate: true})

const current = computed(() => items.value[index.value])
const finished = computed(() => record.value.status === 1)
const canFinish = computed(() => !finished.value && record.value.mode !== 2 && record.value.answeredCount > 0)

const submit = async (answer) => {
  if (submitting.value) return
  submitting.value = true
  const source = props.detail
  const item = current.value
  try {
    const res = await practiceApi.answer({recordId: record.value.id, questionId: item.questionId, answer})
    if (source !== props.detail) return
    item.answer = res.answer
    record.value = res.record
    if (res.record.status === 1) emit('finished')
  } catch (e) {
    // 可能已在其他页面作答，重新同步进度
    const fresh = await practiceApi.record(source.record.id).catch(() => null)
    if (fresh && source === props.detail) apply(fresh, true)
  } finally {
    submitting.value = false
  }
}

const finish = async () => {
  submitting.value = true
  try {
    record.value = await practiceApi.finish(record.value.id)
    emit('finished')
  } catch (e) {
    // 错误提示由请求拦截器展示
  } finally {
    submitting.value = false
  }
}
</script>

<style scoped>
.nav {
  margin-top: 20px;
  justify-content: flex-end;
}
</style>
