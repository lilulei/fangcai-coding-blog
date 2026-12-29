<template>
  <el-dialog v-model="visible" title="题型与选项" width="min(640px, 94vw)" :close-on-click-modal="false">
    <el-form label-width="80px" @submit.prevent>
      <el-form-item label="题目">{{ form.name }}</el-form-item>
      <el-form-item label="题型">
        <el-radio-group v-model="form.questionType" @change="onTypeChange">
          <el-radio-button v-for="(name, key) in TYPE_NAMES" :key="key" :value="Number(key)">{{ name }}</el-radio-button>
        </el-radio-group>
      </el-form-item>
      <el-form-item v-if="isChoice(form.questionType)" label="选项">
        <div class="opts">
          <div class="hint">勾选左侧作为正确答案{{ form.questionType === 2 ? '（至少两项）' : '' }}</div>
          <div v-for="(o, i) in form.options" :key="o.uid" class="opt">
            <el-checkbox :model-value="o.correct" @change="v => setCorrect(o, v)">{{ optionKey(i) }}</el-checkbox>
            <el-input v-model="o.text" maxlength="500" :placeholder="`选项 ${optionKey(i)}`"/>
            <el-button link type="danger" :disabled="form.options.length <= 2"
                       @click="form.options.splice(i, 1)">删除</el-button>
          </div>
          <el-button :disabled="form.options.length >= 8" @click="form.options.push(opt())">添加选项</el-button>
        </div>
      </el-form-item>
      <el-form-item label="加入试卷">
        <el-select v-model="form.paperId" clearable filterable placeholder="可选，加入后前台才能练习">
          <el-option-group v-for="g in groups" :key="g.cateId" :label="g.cateName">
            <el-option v-for="p in g.paperList" :key="p.id" :value="p.id"
                       :label="p.status === 1 ? p.name : `${p.name}（未发布）`"/>
          </el-option-group>
        </el-select>
      </el-form-item>
    </el-form>
    <template #footer>
      <el-button @click="visible = false">取消</el-button>
      <el-button type="primary" :loading="saving" @click="save">保存</el-button>
    </template>
  </el-dialog>
</template>

<script setup>
import {ref} from 'vue'
import {ElMessage} from 'element-plus'
import paperAdminApi from '@/api/paperAdminApi.js'
import {practiceAdminApi} from '@/api/practiceApi.js'
import {isChoice, optionKey, splitKeys, TYPE_NAMES} from './usePractice.js'

const emit = defineEmits(['saved'])
const visible = ref(false)
const saving = ref(false)
const form = ref({options: []})
const groups = ref([])
let uid = 0
const opt = (text = '', correct = false) => ({uid: ++uid, text, correct})

const open = async (id, paperId) => {
  const [q, g] = await Promise.all([practiceAdminApi.question(id), paperAdminApi.listAllByCate('')])
  const keys = splitKeys(q.choiceAnswer)
  groups.value = g
  form.value = {
    id: q.id, name: q.name, questionType: q.questionType || 0, paperId: paperId || null,
    options: (q.options || []).map((t, i) => opt(t, keys.includes(optionKey(i)))),
  }
  visible.value = true
}

const onTypeChange = (type) => {
  if (isChoice(type) && !form.value.options.length) form.value.options = [opt(), opt(), opt(), opt()]
  if (type === 1) form.value.options.filter(o => o.correct).slice(1).forEach(o => o.correct = false)
}

const setCorrect = (o, v) => {
  if (v && form.value.questionType === 1) form.value.options.forEach(x => x.correct = false)
  o.correct = v
}

const save = async () => {
  const f = form.value
  const choice = isChoice(f.questionType)
  saving.value = true
  try {
    await practiceAdminApi.saveChoice({
      id: f.id,
      questionType: f.questionType,
      options: choice ? f.options.map(o => o.text) : null,
      choiceAnswer: choice ? f.options.map((o, i) => o.correct ? optionKey(i) : null).filter(Boolean).join(',') : null,
      paperId: f.paperId || null,
    })
    ElMessage.success('保存成功')
    visible.value = false
    emit('saved')
  } catch (e) {
    // 校验错误由请求拦截器展示
  } finally {
    saving.value = false
  }
}

defineExpose({open})
</script>

<style scoped>
.opts {
  width: 100%;
}

.hint {
  color: #909399;
  font-size: 13px;
}

.opt {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-bottom: 8px;
}
</style>
