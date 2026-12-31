<template>
  <AdminBasePage>
    <template #main-content>
      <el-alert v-if="error" type="error" :closable="false" class="gap">
        <template #title>{{ error }} <el-button link type="primary" @click="reload">重试</el-button></template>
      </el-alert>
      <div v-loading="loading" class="wrap">
        <section v-for="(items, group) in groups" :key="group" class="group">
          <h3>{{ group }}</h3>
          <el-table :data="items" border>
            <el-table-column label="配置项" min-width="260">
              <template #default="{row}">
                <b>{{ row.name }}</b>
                <el-tag v-if="row.customized" size="small" type="warning" class="inline">已修改</el-tag>
                <div class="hint">{{ row.description }}</div>
              </template>
            </el-table-column>
            <el-table-column label="配置值" min-width="260">
              <template #default="{row}">
                <el-switch v-if="row.type === 'bool'" v-model="row.draft" active-value="true" inactive-value="false"
                           :disabled="!editable" :aria-label="row.name"/>
                <el-input-number v-else-if="row.type === 'int'" v-model="row.draft" :min="row.min" :max="row.max"
                                 :precision="0" :value-on-clear="Number(row.value)" :disabled="!editable" :aria-label="row.name"/>
                <el-input v-else-if="row.secret" v-model="row.draft" type="password" show-password :maxlength="row.max"
                          :placeholder="row.secretSet ? '已配置，留空保存表示不修改' : '尚未配置'"
                          :disabled="!editable" :aria-label="row.name" autocomplete="new-password"/>
                <el-input v-else v-model="row.draft" :maxlength="row.max" show-word-limit :disabled="!editable"
                          :aria-label="row.name"/>
              </template>
            </el-table-column>
            <el-table-column label="默认值" width="110">
              <template #default="{row}">{{ show(row) }}</template>
            </el-table-column>
            <el-table-column v-if="editable" label="操作" width="160">
              <template #default="{row}">
                <el-button link type="primary" :disabled="row.secret ? !String(row.draft || '').trim() : String(row.draft) === row.value" @click="save(row)">保存</el-button>
                <el-button link :disabled="!row.customized" @click="reset(row)">恢复默认</el-button>
              </template>
            </el-table-column>
          </el-table>
        </section>
      </div>
    </template>
  </AdminBasePage>
</template>

<script setup>
import {computed, onMounted} from 'vue'
import {ElMessage} from 'element-plus'
import {adminConfigApi} from '@/api/communityApi.js'
import {userContextStore} from '@/stores/UserContextStore.js'
import {attempt, useLoader} from '@/views/community/useCommunity.js'

const editable = userContextStore().hasAuthCode('siteConfig:edit')
const {data, loading, error, load} = useLoader(async () => (await adminConfigApi.list())
    .map(i => ({...i, draft: i.secret ? '' : (i.type === 'int' ? Number(i.value) : i.value)})))
const reload = () => load({keep: true})
onMounted(reload)

const groups = computed(() => {
  const out = {}
  for (const i of data.value || []) (out[i.group] ||= []).push(i)
  return out
})
const show = (row) => row.secret ? (row.secretSet ? '已配置' : '未配置') : (row.type === 'bool' ? (row.defaultValue === 'true' ? '开启' : '关闭') : (row.defaultValue || '空'))

const apply = async (action, msg) => {
  if (await attempt(action)) {
    ElMessage.success(msg)
    reload()
  }
}
const save = (row) => apply(() => adminConfigApi.save(row.key, String(row.draft)), `「${row.name}」已保存`)
const reset = (row) => apply(() => adminConfigApi.reset(row.key), `「${row.name}」已恢复默认`)
</script>

<style scoped src="../bootcamp/admin.css"></style>
<style scoped>
.wrap {
  min-height: 200px;
}

.group {
  margin-bottom: 24px;
}

h3 {
  margin: 0 0 10px;
  font-size: 16px;
}
</style>
