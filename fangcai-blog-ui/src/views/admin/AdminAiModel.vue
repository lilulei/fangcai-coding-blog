<template>
  <AdminBasePage>
    <template #main-content>
      <el-alert v-if="error" type="error" :closable="false" class="gap">
        <template #title>{{ error }} <el-button link type="primary" @click="load()">重试</el-button></template>
      </el-alert>
      <el-card v-if="s" shadow="never" class="service" data-test="ai-service">
        <div class="top">
          <b>模型服务</b>
          <el-tag :type="s.ready ? 'success' : 'warning'">{{ s.ready ? '可用' : '不可用' }}</el-tag>
          <span class="hint">每人每天最多 {{ s.dailyLimit }} 次对话</span>
        </div>
        <div class="checks">
          <span>模型密钥 <code>FANGCAI_AI_API_KEY</code>
            <el-tag size="small" :type="s.keyConfigured ? 'success' : 'danger'">{{ s.keyConfigured ? '已配置' : '未配置' }}</el-tag></span>
          <span>接口地址 <code>FANGCAI_AI_BASE_URL</code>
            <el-tag size="small" :type="s.urlValid ? 'success' : 'danger'">{{ s.urlValid ? '已配置' : s.urlConfigured ? '格式无效' : '未配置' }}</el-tag></span>
          <span>已发布模型 <el-tag size="small" :type="s.publishedModels ? 'success' : 'danger'">{{ s.publishedModels }} 个</el-tag></span>
        </div>
        <p class="hint">
          密钥和接口地址只从后端服务器的环境变量读取，不在后台录入，也不会返回给浏览器。
          接口需兼容 OpenAI Chat Completions，地址填到 <code>/v1</code> 这一级（例如 <code>https://api.example.com/v1</code>），设置后重启后端生效。
        </p>
      </el-card>

      <AdminCrudTable :api="api" code="aiModel" label="模型" :rules="rules" delete-hint="被技能指定的模型不能删除。"
                      :blank="() => ({modelCode: '', temperature: 0.7, maxTokens: 1024, pointsCost: 1})">
        <template #columns>
          <el-table-column prop="modelCode" label="模型标识" min-width="160"/>
          <el-table-column prop="temperature" label="温度" width="80"/>
          <el-table-column prop="maxTokens" label="最大输出" width="100"/>
          <el-table-column prop="pointsCost" label="每轮积分" width="90"/>
          <el-table-column label="说明" min-width="200" show-overflow-tooltip>
            <template #default="{row}">{{ row.description || '—' }}</template>
          </el-table-column>
        </template>
        <template #fields="{form}">
          <el-form-item label="模型标识" prop="modelCode">
            <el-input v-model.trim="form.modelCode" maxlength="128" placeholder="服务商提供的 model 参数"/>
          </el-form-item>
          <el-form-item label="温度" prop="temperature">
            <el-input-number v-model="form.temperature" :min="0" :max="2" :step="0.1" :precision="2" :value-on-clear="0.7"/>
            <span class="hint inline">越低越稳定</span>
          </el-form-item>
          <el-form-item label="最大输出" prop="maxTokens">
            <el-input-number v-model="form.maxTokens" :min="64" :max="8192" :step="128" :precision="0" :value-on-clear="1024"/>
            <span class="hint inline">token</span>
          </el-form-item>
          <el-form-item label="每轮积分" prop="pointsCost">
            <el-input-number v-model="form.pointsCost" :min="0" :max="1000" :precision="0" :value-on-clear="1"/>
            <span class="hint inline">成功回复后扣减，0 为免费</span>
          </el-form-item>
        </template>
      </AdminCrudTable>
    </template>
  </AdminBasePage>
</template>

<script setup>
import {onMounted} from 'vue'
import {adminAiModelApi} from '@/api/studioApi.js'
import {required} from '@/views/bootcamp/useAdminCrud.js'
import AdminCrudTable from '@/views/studio/AdminCrudTable.vue'
import {useLoader} from '@/views/studio/useStudio.js'

const {data: s, error, load} = useLoader(() => adminAiModelApi.service())
onMounted(() => load())
// 列表每次刷新时同步已发布模型数
const api = {...adminAiModelApi, page: (req) => {
  if (s.value) load({keep: true})
  return adminAiModelApi.page(req)
}}
const rules = {modelCode: [...required('请输入模型标识'),
  {pattern: /^[A-Za-z0-9][A-Za-z0-9._:/@-]*$/, message: '只能包含字母、数字和 . _ : / @ -', trigger: 'blur'}]}
</script>

<style scoped src="../bootcamp/admin.css"></style>
<style scoped>
.service {
  margin-bottom: 16px;
}

.service p {
  margin: 10px 0 0;
}

.top, .checks {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 10px 24px;
  font-size: 14px;
}

.top {
  gap: 10px;
  margin-bottom: 12px;
}

code {
  padding: 1px 4px;
  border-radius: 4px;
  background: #f4f4f5;
}
</style>
