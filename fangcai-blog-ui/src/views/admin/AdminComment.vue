<template>
  <AdminBasePage>
    <template #main-content>
      <div class="toolbar">
        <el-input v-model="query.keyword" placeholder="搜索评论内容" clearable class="w220"
                  @keyup.enter="search" @clear="search"/>
        <el-select v-model="query.status" placeholder="全部状态" clearable class="w140" @change="search">
          <el-option v-for="(s, k) in COMMENT_STATUS" :key="k" :label="s[0]" :value="Number(k)"/>
        </el-select>
        <el-select v-model="query.targetType" placeholder="全部类型" clearable class="w140" @change="search">
          <el-option v-for="(name, k) in TARGET_NAMES" :key="k" :label="name" :value="Number(k)"/>
        </el-select>
        <el-button @click="search">查询</el-button>
      </div>

      <el-alert v-if="error" type="error" :closable="false" class="gap">
        <template #title>{{ error }} <el-button link type="primary" @click="reload">重试</el-button></template>
      </el-alert>
      <el-table v-loading="loading" :data="data?.records || []" empty-text="暂无评论" border>
        <el-table-column prop="id" label="ID" width="70"/>
        <el-table-column label="评论内容" min-width="260">
          <template #default="{row}">
            <span v-if="row.reply" class="reply">回复</span>
            <span class="content">{{ row.content }}</span>
          </template>
        </el-table-column>
        <el-table-column label="评论人" width="130">
          <template #default="{row}">{{ row.nickName }}<div class="hint">UID {{ row.userId }}</div></template>
        </el-table-column>
        <el-table-column label="所属内容" min-width="180">
          <template #default="{row}">
            <div class="hint">{{ TARGET_NAMES[row.targetType] }} #{{ row.targetId }}</div>
            <router-link v-if="row.link" class="target" :to="row.link" target="_blank">{{ row.targetTitle }}</router-link>
            <span v-else>已下线</span>
          </template>
        </el-table-column>
        <el-table-column prop="time" label="发表时间" width="170"/>
        <el-table-column label="状态" width="90">
          <template #default="{row}">
            <el-tag disable-transitions :type="COMMENT_STATUS[row.status][1]">{{ COMMENT_STATUS[row.status][0] }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="170" fixed="right">
          <template #default="{row}">
            <template v-if="can('comment:status')">
              <el-button v-if="row.status !== 1" link type="success" @click="setStatus(row, 1)">
                {{ row.status === 0 ? '通过' : '恢复' }}
              </el-button>
              <el-button v-if="row.status !== 2" link type="warning" @click="setStatus(row, 2)">隐藏</el-button>
            </template>
            <el-button v-if="can('comment:del')" link type="danger"
                       @click="remove({id: row.id, title: row.content.slice(0, 20)})">删除</el-button>
          </template>
        </el-table-column>
      </el-table>
      <el-pagination class="pager" layout="total, prev, pager, next" :total="data?.total || 0"
                     v-model:current-page="query.page" :page-size="query.pageSize" @current-change="reload"/>
    </template>
  </AdminBasePage>
</template>

<script setup>
import {onMounted} from 'vue'
import {ElMessage} from 'element-plus'
import {adminCommentApi} from '@/api/communityApi.js'
import {userContextStore} from '@/stores/UserContextStore.js'
import {useAdminCrud} from '@/views/bootcamp/useAdminCrud.js'
import {attempt, COMMENT_STATUS, TARGET_NAMES} from '@/views/community/useCommunity.js'

const can = userContextStore().hasAuthCode
const {query, data, loading, error, reload, search, remove} = useAdminCrud(adminCommentApi, {
  label: '评论', deleteHint: '其下的回复会一并删除，并通知评论人。', blank: () => ({}), query: {targetType: null},
})
onMounted(reload)

const setStatus = async (row, status) => {
  if (await attempt(() => adminCommentApi.status(row.id, status))) {
    ElMessage.success(status === 1 ? '评论已公开' : '评论已隐藏')
    reload()
  }
}
</script>

<style scoped src="../bootcamp/admin.css"></style>
<style scoped>
.content {
  white-space: pre-wrap;
  overflow-wrap: anywhere;
}

.reply {
  margin-right: 6px;
  padding: 1px 6px;
  border-radius: 4px;
  background: #f0f2f5;
  color: #606266;
  font-size: 12px;
}

.target {
  color: #d96a0b;
  text-decoration: none;
}
</style>
