<template>
  <div>
    <div class="toolbar">
      <el-input v-model="crud.query.keyword" placeholder="搜索名称" clearable class="w220"
                @keyup.enter="crud.search" @clear="crud.search"/>
      <slot name="filters" :query="crud.query" :search="crud.search"/>
      <el-select v-model="crud.query.status" placeholder="全部状态" clearable class="w140" @change="crud.search">
        <el-option label="已发布" :value="1"/>
        <el-option label="未发布" :value="0"/>
      </el-select>
      <el-button @click="crud.search">查询</el-button>
      <el-button v-if="can(`${code}:add`)" type="primary" @click="open()">新增{{ label }}</el-button>
    </div>
    <el-alert v-if="crud.error.value" type="error" :closable="false" class="gap">
      <template #title>{{ crud.error.value }} <el-button link type="primary" @click="crud.reload">重试</el-button></template>
    </el-alert>
    <el-table v-loading="crud.loading.value" :data="crud.data.value?.records || []" :empty-text="`暂无${label}`" border>
      <el-table-column prop="id" label="ID" width="70"/>
      <el-table-column prop="title" label="名称" min-width="150"/>
      <slot name="columns"/>
      <el-table-column prop="orderNum" label="排序" width="80"/>
      <el-table-column label="状态" width="120">
        <template #default="{row}">
          <el-tag :type="row.status === 1 ? 'success' : 'info'">{{ row.status === 1 ? '已发布' : '未发布' }}</el-tag>
          <slot name="status" :row="row"/>
        </template>
      </el-table-column>
      <el-table-column label="操作" width="180" fixed="right">
        <template #default="{row}">
          <el-button v-if="can(`${code}:edit`)" link type="primary" @click="open(row)">编辑</el-button>
          <el-button v-if="can(`${code}:status`)" link :type="row.status === 1 ? 'warning' : 'success'"
                     @click="crud.toggle(row)">{{ row.status === 1 ? '下线' : '发布' }}</el-button>
          <el-button v-if="can(`${code}:del`)" link type="danger" @click="crud.remove(row)">删除</el-button>
        </template>
      </el-table-column>
    </el-table>
    <el-pagination class="pager" layout="total, prev, pager, next" :total="crud.data.value?.total || 0"
                   v-model:current-page="crud.query.page" :page-size="crud.query.pageSize" @current-change="crud.reload"/>

    <el-dialog v-model="crud.visible.value" :title="(crud.form.value.id ? '编辑' : '新增') + label"
               width="min(600px, 94vw)" :close-on-click-modal="false">
      <el-form :ref="el => crud.formRef.value = el" :model="crud.form.value" :rules="allRules" label-width="110px">
        <el-form-item label="名称" prop="title"><el-input v-model="crud.form.value.title" maxlength="64"/></el-form-item>
        <slot name="fields" :form="crud.form.value"/>
        <el-form-item label="说明" prop="description">
          <el-input v-model="crud.form.value.description" maxlength="200"/>
        </el-form-item>
        <el-form-item label="排序" prop="orderNum">
          <el-input-number v-model="crud.form.value.orderNum" :min="0" :max="99999" :value-on-clear="999"/>
          <span class="hint inline">数字越小越靠前</span>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="crud.visible.value = false">取消</el-button>
        <el-button type="primary" :loading="crud.saving.value" @click="crud.save">保存</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import {onMounted} from 'vue'
import {userContextStore} from '@/stores/UserContextStore.js'
import {required, useAdminCrud} from '@/views/bootcamp/useAdminCrud.js'

const props = defineProps({
  api: Object, code: String, label: String, blank: Function, rules: {type: Object, default: () => ({})},
  deleteHint: {type: String, default: ''}, query: Object, beforeOpen: Function,
})
const can = userContextStore().hasAuthCode
const allRules = {title: required('请输入名称'), ...props.rules}
const crud = useAdminCrud(props.api, {label: props.label, deleteHint: props.deleteHint, query: props.query,
  blank: () => ({title: '', description: '', orderNum: 999, ...props.blank()})})
const open = (row) => {
  props.beforeOpen?.()
  crud.open(row)
}
onMounted(crud.reload)
</script>

<style scoped src="../bootcamp/admin.css"></style>
