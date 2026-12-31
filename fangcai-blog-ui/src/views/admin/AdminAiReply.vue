<template>
  <AdminBasePage>
    <template #main-content>
      <el-tabs v-model="tab">
        <el-tab-pane label="回复模板" name="template">
          <AdminCrudTable :api="adminAiReplyApi" code="aiReply" label="回复模板" :rules="templateRules"
                          delete-hint="仍被触发规则使用的模板不能删除。"
                          :blank="() => ({code: '', content: ''})">
            <template #columns>
              <el-table-column prop="code" label="编码" width="110"/>
              <el-table-column prop="content" label="模板内容" min-width="280" show-overflow-tooltip/>
            </template>
            <template #fields="{form}">
              <el-form-item label="编码" prop="code">
                <el-input v-model="form.code" maxlength="32" placeholder="例如 explain"/>
              </el-form-item>
              <el-form-item label="模板内容" prop="content">
                <el-input v-model="form.content" type="textarea" :rows="10" maxlength="4000" show-word-limit/>
                <span class="tip">只写回复结构。当前题由服务端按本人练习附上，不要把具体题目写进模板。</span>
              </el-form-item>
            </template>
          </AdminCrudTable>
        </el-tab-pane>
        <el-tab-pane label="触发规则" name="trigger">
          <AdminCrudTable :api="adminAiReplyTriggerApi" code="aiReplyTrigger" label="触发规则" :rules="triggerRules"
                          :before-open="loadOptions"
                          :blank="() => ({templateId: null, matchMode: 'keyword', ruleText: ''})">
            <template #columns>
              <el-table-column prop="templateName" label="回复模板" min-width="120"/>
              <el-table-column label="匹配方式" width="140">
                <template #default="{row}">{{ row.matchMode === 'explain_current' ? '讲解当前题' : '关键字' }}</template>
              </el-table-column>
              <el-table-column prop="ruleText" label="规则" min-width="240" show-overflow-tooltip/>
            </template>
            <template #fields="{form}">
              <el-form-item label="回复模板" prop="templateId">
                <el-select v-model="form.templateId" placeholder="选择回复模板">
                  <el-option v-for="o in options" :key="o.id" :label="o.title" :value="o.id"/>
                </el-select>
              </el-form-item>
              <el-form-item label="匹配方式" prop="matchMode">
                <el-radio-group v-model="form.matchMode">
                  <el-radio value="keyword">关键字</el-radio>
                  <el-radio value="explain_current">讲解当前题</el-radio>
                </el-radio-group>
              </el-form-item>
              <el-form-item label="规则" prop="ruleText">
                <el-input v-model="form.ruleText" type="textarea" :rows="8" maxlength="2000" show-word-limit
                          :placeholder="form.matchMode === 'explain_current' ? explainHint : '填写关键字，例如 讲解该题'"/>
                <span class="tip">{{ form.matchMode === 'explain_current' ? '按行填写说法清单。不要求用户原文和示例句完全一致。' : '用户消息去掉首尾空白后，以该关键字作为明确意图时触发。' }}</span>
              </el-form-item>
            </template>
          </AdminCrudTable>
        </el-tab-pane>
      </el-tabs>
    </template>
  </AdminBasePage>
</template>

<script setup>
import {ref} from 'vue'
import {adminAiReplyApi, adminAiReplyTriggerApi} from '@/api/studioApi.js'
import {required} from '@/views/bootcamp/useAdminCrud.js'
import AdminCrudTable from '@/views/studio/AdminCrudTable.vue'
import {attempt} from '@/views/studio/useStudio.js'

const tab = ref('template')
const options = ref([])
const explainHint = '当前题: 这道题,这题,本题\n讲解请求: 讲解,讲一下,解析\n排除: 模拟题,题库\n单点: 考点是什么\n短请求上限: 16'
const templateRules = {
  code: required('请输入模板编码'),
  content: required('请输入模板内容'),
}
const triggerRules = {
  templateId: [{required: true, message: '请选择回复模板', trigger: 'change'}],
  matchMode: required('请选择匹配方式'),
  ruleText: required('请输入触发规则'),
}
const loadOptions = () => attempt(async () => options.value = await adminAiReplyApi.options())
</script>

<style scoped>
.tip {
  color: #909399;
  font-size: 12px;
}
</style>
