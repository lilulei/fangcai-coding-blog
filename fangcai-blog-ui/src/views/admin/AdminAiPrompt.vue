<template>
  <AdminBasePage>
    <template #main-content>
      <AdminCrudTable :api="adminAiPromptApi" code="aiPrompt" label=" Prompt" :rules="rules" :query="{scene: ''}"
                      delete-hint="被技能使用的 Prompt 不能删除。" :blank="() => ({scene: 'chat', content: ''})">
        <template #filters="{query, search}">
          <el-select v-model="query.scene" placeholder="全部场景" clearable style="width: 140px" @change="search">
            <el-option v-for="(n, k) in SCENES" :key="k" :label="n" :value="k"/>
          </el-select>
        </template>
        <template #columns>
          <el-table-column label="场景" width="80">
            <template #default="{row}"><el-tag :type="row.scene === 'chat' ? 'primary' : 'warning'">{{ SCENES[row.scene] }}</el-tag></template>
          </el-table-column>
          <el-table-column prop="content" label="提示词" min-width="320" show-overflow-tooltip/>
          <el-table-column prop="skillCount" label="技能数" width="80"/>
        </template>
        <template #fields="{form}">
          <el-form-item label="使用场景" prop="scene">
            <el-radio-group v-model="form.scene">
              <el-radio v-for="(n, k) in SCENES" :key="k" :value="k">{{ n }}</el-radio>
            </el-radio-group>
          </el-form-item>
          <el-form-item label="提示词" prop="content">
            <el-input v-model="form.content" type="textarea" :rows="8" maxlength="4000" show-word-limit/>
            <span class="tip">{{ form.scene === 'grading' ? '只需描述评审标准，输出格式由系统自动附加。' : '作为系统提示词发送给模型，前台用户看不到。' }}</span>
          </el-form-item>
        </template>
      </AdminCrudTable>
    </template>
  </AdminBasePage>
</template>

<script setup>
import {adminAiPromptApi} from '@/api/studioApi.js'
import {required} from '@/views/bootcamp/useAdminCrud.js'
import AdminCrudTable from '@/views/studio/AdminCrudTable.vue'
import {SCENES} from '@/views/studio/useStudio.js'

const rules = {content: required('请输入提示词')}
</script>

<style scoped>
.tip {
  color: #909399;
  font-size: 12px;
}
</style>
