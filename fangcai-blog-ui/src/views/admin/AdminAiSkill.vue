<template>
  <AdminBasePage>
    <template #main-content>
      <AdminCrudTable :api="adminAiSkillApi" code="aiSkill" label="技能" :rules="rules" :before-open="loadOptions"
                      delete-hint="使用该技能的历史对话将无法继续。"
                      :blank="() => ({promptId: null, modelId: null, placeholder: ''})">
        <template #columns>
          <el-table-column label="Prompt" min-width="130"><template #default="{row}">{{ row.promptName || '—' }}</template></el-table-column>
          <el-table-column label="模型" min-width="130"><template #default="{row}">{{ row.modelId ? (row.modelName || '—') : '用户自选' }}</template></el-table-column>
          <el-table-column label="说明" min-width="180" show-overflow-tooltip><template #default="{row}">{{ row.description || '—' }}</template></el-table-column>
        </template>
        <template #status="{row}">
          <div v-if="row.status === 1 && !row.available" class="warn">依赖项未发布</div>
        </template>
        <template #fields="{form}">
          <el-form-item label="Prompt" prop="promptId">
            <el-select v-model="form.promptId" placeholder="选择对话场景的 Prompt" no-data-text="请先创建对话场景的 Prompt">
              <el-option v-for="o in options.prompts" :key="o.id" :label="o.title" :value="o.id"/>
            </el-select>
          </el-form-item>
          <el-form-item label="指定模型" prop="modelId">
            <el-select v-model="form.modelId" clearable placeholder="由用户自选">
              <el-option v-for="o in options.models" :key="o.id" :label="o.title" :value="o.id"/>
            </el-select>
          </el-form-item>
          <el-form-item label="输入提示" prop="placeholder">
            <el-input v-model="form.placeholder" maxlength="200" placeholder="显示在输入框中的引导语"/>
          </el-form-item>
        </template>
      </AdminCrudTable>
    </template>
  </AdminBasePage>
</template>

<script setup>
import {ref} from 'vue'
import {adminAiSkillApi} from '@/api/studioApi.js'
import AdminCrudTable from '@/views/studio/AdminCrudTable.vue'
import {attempt} from '@/views/studio/useStudio.js'

const rules = {promptId: [{required: true, message: '请选择 Prompt', trigger: 'change'}]}
const options = ref({prompts: [], models: []})
const loadOptions = () => attempt(async () => options.value = await adminAiSkillApi.options())
</script>

<style scoped>
.warn {
  color: #e6a23c;
  font-size: 12px;
}
</style>
