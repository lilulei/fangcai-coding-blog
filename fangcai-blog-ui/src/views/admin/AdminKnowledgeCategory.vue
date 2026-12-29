<template>
  <AdminBasePage>
    <template #main-content>
      <div class="toolbar">
        <el-input v-model="query.keyword" placeholder="搜索分类名称" clearable class="w220"
                  @keyup.enter="search" @clear="search"/>
        <el-select v-model="query.status" placeholder="全部状态" clearable class="w140" @change="search">
          <el-option label="已发布" :value="1"/>
          <el-option label="未发布" :value="0"/>
        </el-select>
        <el-button @click="search">查询</el-button>
        <el-button v-if="can('knowledgeCate:add')" type="primary" @click="open()">新增分类</el-button>
      </div>

      <el-alert v-if="error" type="error" :closable="false" class="gap">
        <template #title>{{ error }} <el-button link type="primary" @click="reload">重试</el-button></template>
      </el-alert>
      <el-table v-loading="loading" :data="data?.records || []" empty-text="暂无知识分类" border>
        <el-table-column prop="id" label="ID" width="70"/>
        <el-table-column prop="title" label="名称" min-width="160"/>
        <el-table-column label="说明" min-width="220">
          <template #default="{row}">{{ row.description || '—' }}</template>
        </el-table-column>
        <el-table-column prop="mindMapCount" label="导图数" width="90"/>
        <el-table-column prop="orderNum" label="排序" width="80"/>
        <el-table-column label="状态" width="90">
          <template #default="{row}">
            <el-tag :type="row.status === 1 ? 'success' : 'info'">{{ row.status === 1 ? '已发布' : '未发布' }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="180" fixed="right">
          <template #default="{row}">
            <el-button v-if="can('knowledgeCate:edit')" link type="primary" @click="open(row)">编辑</el-button>
            <el-button v-if="can('knowledgeCate:status')" link :type="row.status === 1 ? 'warning' : 'success'"
                       @click="toggle(row)">{{ row.status === 1 ? '下线' : '发布' }}</el-button>
            <el-button v-if="can('knowledgeCate:del')" link type="danger" @click="remove(row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>
      <el-pagination class="pager" layout="total, prev, pager, next" :total="data?.total || 0"
                     v-model:current-page="query.page" :page-size="query.pageSize" @current-change="reload"/>

      <el-dialog v-model="visible" :title="form.id ? '编辑知识分类' : '新增知识分类'" width="520px" :close-on-click-modal="false">
        <el-form ref="formRef" :model="form" :rules="rules" label-width="80px">
          <el-form-item label="名称" prop="title"><el-input v-model="form.title" maxlength="64"/></el-form-item>
          <el-form-item label="说明" prop="description">
            <el-input v-model="form.description" type="textarea" :rows="3" maxlength="200" show-word-limit/>
          </el-form-item>
          <el-form-item label="排序" prop="orderNum">
            <el-input-number v-model="form.orderNum" :min="0" :max="99999" :value-on-clear="999"/>
            <span class="hint inline">数字越小越靠前</span>
          </el-form-item>
        </el-form>
        <template #footer>
          <el-button @click="visible = false">取消</el-button>
          <el-button type="primary" :loading="saving" @click="save">保存</el-button>
        </template>
      </el-dialog>
    </template>
  </AdminBasePage>
</template>

<script setup>
import {onMounted} from 'vue'
import {adminCategoryApi} from '@/api/communityApi.js'
import {userContextStore} from '@/stores/UserContextStore.js'
import {required, useAdminCrud} from '@/views/bootcamp/useAdminCrud.js'

const can = userContextStore().hasAuthCode
const rules = {title: required('请输入分类名称')}
const {query, data, loading, error, reload, search, formRef, visible, saving, form, open, save, toggle, remove} =
    useAdminCrud(adminCategoryApi, {
      label: '知识分类', deleteHint: '该分类下的思维导图会变为未分类。',
      blank: () => ({title: '', description: '', orderNum: 999}),
    })
onMounted(reload)
</script>

<style scoped src="../bootcamp/admin.css"></style>
