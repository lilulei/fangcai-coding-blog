<template>
  <AdminBasePage>
    <template #main-content>
      <div class="toolbar">
        <el-input v-model="query.keyword" placeholder="搜索训练营名称" clearable class="w220"
                  @keyup.enter="search" @clear="search"/>
        <el-select v-model="query.status" placeholder="全部状态" clearable class="w140" @change="search">
          <el-option label="已发布" :value="1"/>
          <el-option label="未发布" :value="0"/>
        </el-select>
        <el-button @click="search">查询</el-button>
        <el-button v-if="can('bootcamp:add')" type="primary" @click="open()">新增训练营</el-button>
      </div>

      <el-alert v-if="error" type="error" :closable="false" class="gap">
        <template #title>{{ error }} <el-button link type="primary" @click="reload">重试</el-button></template>
      </el-alert>
      <el-table v-loading="loading" :data="data?.records || []" empty-text="暂无训练营" border>
        <el-table-column prop="id" label="ID" width="70"/>
        <el-table-column label="主图" width="110">
          <template #default="{row}">
            <el-image v-if="row.picture" :src="pictureSrc(row.picture)" alt="主图" class="cover-thumb" fit="cover"
                      :preview-src-list="[pictureSrc(row.picture)]" preview-teleported/>
            <span v-else class="hint">未设置</span>
          </template>
        </el-table-column>
        <el-table-column prop="title" label="名称" min-width="200"/>
        <el-table-column label="关联教程" min-width="160">
          <template #default="{row}">{{ row.courseTitle || '—' }}</template>
        </el-table-column>
        <el-table-column label="考试日期" width="120">
          <template #default="{row}">{{ row.examDate || '—' }}</template>
        </el-table-column>
        <el-table-column prop="dailyCardCount" label="每日卡片" width="90"/>
        <el-table-column label="卡片数" width="80">
          <template #default="{row}">
            <el-link v-if="can('learnCard:page')" type="primary"
                     @click="$router.push({path: '/admin/learn-card', query: {bootcampId: row.id}})">{{ row.cardCount }}</el-link>
            <span v-else>{{ row.cardCount }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="memberCount" label="学员数" width="80"/>
        <el-table-column prop="orderNum" label="排序" width="70"/>
        <el-table-column label="状态" width="90">
          <template #default="{row}">
            <el-tag :type="row.status === 1 ? 'success' : 'info'">{{ row.status === 1 ? '已发布' : '未发布' }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="180" fixed="right">
          <template #default="{row}">
            <el-button v-if="can('bootcamp:edit')" link type="primary" @click="open(row)">编辑</el-button>
            <el-button v-if="can('bootcamp:status')" link :type="row.status === 1 ? 'warning' : 'success'"
                       @click="toggle(row)">{{ row.status === 1 ? '下线' : '发布' }}</el-button>
            <el-button v-if="can('bootcamp:del')" link type="danger" @click="remove(row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>
      <el-pagination class="pager" layout="total, prev, pager, next" :total="data?.total || 0"
                     v-model:current-page="query.page" :page-size="query.pageSize" @current-change="reload"/>

      <el-dialog v-model="visible" :title="form.id ? '编辑训练营' : '新增训练营'" width="600px" :close-on-click-modal="false">
        <el-form ref="formRef" :model="form" :rules="rules" label-width="100px">
          <el-form-item label="名称" prop="title"><el-input v-model="form.title" maxlength="128"/></el-form-item>
          <el-form-item label="简介" prop="summary">
            <el-input v-model="form.summary" type="textarea" :rows="3" maxlength="500" show-word-limit/>
          </el-form-item>
          <el-form-item label="主图" prop="picture">
            <PictureUpload
                v-model="form.picture"
                preview-alt="训练营主图预览"
                upload-test="bootcamp-picture-upload"
                input-test="bootcamp-picture-input"
                value-test="bootcamp-picture"
            />
          </el-form-item>
          <el-form-item label="关联教程" prop="courseId">
            <el-select v-model="form.courseId" placeholder="不关联" clearable filterable>
              <el-option v-for="c in courses" :key="c.id" :label="c.title" :value="c.id"/>
            </el-select>
            <div v-if="form.id" class="hint">更换教程会解除该训练营下卡片与原教程文章的关联</div>
          </el-form-item>
          <el-form-item label="考试科目" prop="subjectTag">
            <el-select v-model="form.subjectTag" placeholder="未归属" clearable filterable allow-create>
              <el-option v-for="name in EXAM_SUBJECTS" :key="name" :label="name" :value="name"/>
            </el-select>
          </el-form-item>
          <el-form-item label="考试名称" prop="examName"><el-input v-model="form.examName" maxlength="64"/></el-form-item>
          <el-form-item label="考试日期" prop="examDate">
            <el-date-picker v-model="form.examDate" type="date" value-format="YYYY-MM-DD" placeholder="选择日期"/>
          </el-form-item>
          <el-form-item label="每日卡片数" prop="dailyCardCount">
            <el-input-number v-model="form.dailyCardCount" :min="1" :max="50" :value-on-clear="5"/>
            <span class="hint inline">卡片设置了计划日期后按日期安排</span>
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
import {onMounted, ref} from 'vue'
import {adminBootcampApi} from '@/api/bootcampApi.js'
import {pictureSrc} from '@/api/communityApi.js'
import PictureUpload from '@/components/vue/PictureUpload.vue'
import {userContextStore} from '@/stores/UserContextStore.js'
import {required, useAdminCrud} from '@/views/bootcamp/useAdminCrud.js'
import {EXAM_SUBJECTS} from '@/constants/examSubjects.js'

const can = userContextStore().hasAuthCode
const courses = ref([])
const rules = {title: required('请输入训练营名称')}
const {query, data, loading, error, reload, search, formRef, visible, saving, form, open, save, toggle, remove} =
    useAdminCrud(adminBootcampApi, {
      label: '训练营',
      deleteHint: '其下的知识卡片和 Anki 卡片会一并删除。',
      blank: () => ({title: '', summary: '', picture: '', courseId: null, examName: '', examDate: null, dailyCardCount: 5, orderNum: 999, subjectTag: ''}),
    })

onMounted(() => {
  reload()
  adminBootcampApi.courseOptions().then(list => courses.value = list).catch(() => {})
})
</script>

<style scoped src="../bootcamp/admin.css"></style>
<style scoped>
.cover-thumb {
  width: 72px;
  height: 48px;
  border-radius: 4px;
}
</style>
