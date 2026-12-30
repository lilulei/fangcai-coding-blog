<template>
  <AdminBasePage>
    <template #main-content>
      <div class="toolbar">
        <el-select v-model="query.bootcampId" placeholder="全部训练营" clearable filterable class="w220" @change="search">
          <el-option v-for="b in camps" :key="b.id" :label="b.title" :value="b.id"/>
        </el-select>
        <el-input v-model="query.keyword" placeholder="搜索卡片标题" clearable class="w220"
                  @keyup.enter="search" @clear="search"/>
        <el-select v-model="query.status" placeholder="全部状态" clearable class="w140" @change="search">
          <el-option label="已发布" :value="1"/>
          <el-option label="未发布" :value="0"/>
        </el-select>
        <el-button @click="search">查询</el-button>
        <el-button v-if="can('learnCard:add')" type="primary" @click="openForm()">新增知识卡片</el-button>
      </div>

      <el-alert v-if="error" type="error" :closable="false" class="gap">
        <template #title>{{ error }} <el-button link type="primary" @click="reload">重试</el-button></template>
      </el-alert>
      <el-table v-loading="loading" :data="data?.records || []" empty-text="暂无知识卡片" border>
        <el-table-column prop="id" label="ID" width="70"/>
        <el-table-column prop="title" label="标题" min-width="180"/>
        <el-table-column prop="bootcampTitle" label="所属训练营" min-width="180"/>
        <el-table-column prop="summary" label="摘要" min-width="160" show-overflow-tooltip/>
        <el-table-column label="分类" width="110">
          <template #default="{row}">{{ row.category || '未归类' }}</template>
        </el-table-column>
        <el-table-column label="文章" width="70">
          <template #default="{row}">{{ (row.articleIds || (row.articleId ? [row.articleId] : [])).length || '—' }}</template>
        </el-table-column>
        <el-table-column label="计划日期" width="110">
          <template #default="{row}">{{ row.planDate || '—' }}</template>
        </el-table-column>
        <el-table-column label="预计时长" width="90">
          <template #default="{row}">{{ row.estMinutes ? `${row.estMinutes} 分钟` : '—' }}</template>
        </el-table-column>
        <el-table-column label="Anki" width="80">
          <template #default="{row}">{{ row.ankiFront ? '已配置' : '—' }}</template>
        </el-table-column>
        <el-table-column prop="orderNum" label="排序" width="70"/>
        <el-table-column label="状态" width="90">
          <template #default="{row}">
            <el-tag :type="row.status === 1 ? 'success' : 'info'">{{ row.status === 1 ? '已发布' : '未发布' }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="180" fixed="right">
          <template #default="{row}">
            <el-button v-if="can('learnCard:edit')" link type="primary" @click="openForm(row)">编辑</el-button>
            <el-button v-if="can('learnCard:status')" link :type="row.status === 1 ? 'warning' : 'success'"
                       @click="toggle(row)">{{ row.status === 1 ? '下线' : '发布' }}</el-button>
            <el-button v-if="can('learnCard:del')" link type="danger" @click="remove(row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>
      <el-pagination class="pager" layout="total, prev, pager, next" :total="data?.total || 0"
                     v-model:current-page="query.page" :page-size="query.pageSize" @current-change="reload"/>

      <el-dialog v-model="visible" :title="form.id ? '编辑知识卡片' : '新增知识卡片'" width="720px" top="5vh"
                 :close-on-click-modal="false">
        <el-form ref="formRef" :model="form" :rules="rules" label-width="100px">
          <el-form-item label="所属训练营" prop="bootcampId">
            <el-select v-model="form.bootcampId" placeholder="请选择训练营" filterable :disabled="!!form.id"
                       @change="changeCamp">
              <el-option v-for="b in camps" :key="b.id" :label="b.title" :value="b.id"/>
            </el-select>
          </el-form-item>
          <el-form-item label="关联文章" prop="articleIds">
            <el-select v-model="form.articleIds" multiple clearable filterable
                       :placeholder="articles.length ? '可不关联，可多选' : '训练营未关联教程或教程为空'">
              <el-option v-for="a in articles" :key="a.id" :label="a.title" :value="a.id"/>
            </el-select>
          </el-form-item>
          <el-form-item label="标题" prop="title"><el-input v-model="form.title" maxlength="128"/></el-form-item>
          <el-form-item label="摘要" prop="summary"><el-input v-model="form.summary" maxlength="300"/></el-form-item>
          <el-form-item label="分类" prop="category">
            <el-input v-model="form.category" maxlength="32" placeholder="选填，留空显示为“未归类”"/>
          </el-form-item>
          <el-form-item label="计划日期" prop="planDate">
            <el-date-picker v-model="form.planDate" type="date" value-format="YYYY-MM-DD" placeholder="选填"/>
            <span class="hint inline">当天出现在“今日卡片”中</span>
          </el-form-item>
          <el-form-item label="预计时长" prop="estMinutes">
            <el-input-number v-model="form.estMinutes" :min="1" :max="600" :precision="0" :value-on-clear="null"/>
            <span class="hint inline">分钟，选填</span>
          </el-form-item>
          <el-form-item label="正文" prop="content">
            <MdInsertBar v-model="form.content"/>
            <el-input v-model="form.content" type="textarea" :rows="8" maxlength="20000" placeholder="支持 Markdown"/>
          </el-form-item>
          <el-form-item label="排序" prop="orderNum">
            <el-input-number v-model="form.orderNum" :min="0" :max="99999" :value-on-clear="999"/>
            <span class="hint inline">数字越小越靠前</span>
          </el-form-item>
          <el-form-item label="Anki 正面" prop="ankiFront">
            <el-input v-model="form.ankiFront" maxlength="500" placeholder="选填，与背面一起填写后加入间隔复习"/>
          </el-form-item>
          <el-form-item label="Anki 背面" prop="ankiBack">
            <el-input v-model="form.ankiBack" type="textarea" :rows="3" maxlength="5000" placeholder="选填，复习时翻开后显示"/>
          </el-form-item>
          <el-form-item label="考试科目" prop="examSubject">
            <el-select v-model="form.examSubject" placeholder="未归属" clearable>
              <el-option v-for="name in EXAM_SUBJECTS" :key="name" :label="name" :value="name"/>
            </el-select>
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
import {useRoute} from 'vue-router'
import {adminLearnCardApi} from '@/api/bootcampApi.js'
import {userContextStore} from '@/stores/UserContextStore.js'
import {isValidId} from '@/views/bootcamp/useBootcamp.js'
import {required, useAdminCrud} from '@/views/bootcamp/useAdminCrud.js'
import MdInsertBar from '@/components/vue/MdInsertBar.vue'
import {EXAM_SUBJECTS} from '@/constants/examSubjects.js'

const can = userContextStore().hasAuthCode
const initialId = useRoute().query.bootcampId
const camps = ref([])
const articles = ref([])

const {query, data, loading, error, reload, search, formRef, visible, saving, form, open, save, toggle, remove} =
    useAdminCrud(adminLearnCardApi, {
      label: '知识卡片',
      deleteHint: '配套的 Anki 卡片会一并删除。',
      query: {bootcampId: isValidId(initialId) ? Number(initialId) : null},
      blank: () => ({
        bootcampId: null, articleId: null, articleIds: [], title: '', summary: '', content: '',
        category: '', planDate: null, estMinutes: null, orderNum: 999, ankiFront: '', ankiBack: '', examSubject: '',
      }),
    })

const pair = (other, message) => [{
  trigger: 'blur',
  validator: (rule, value, cb) => cb(!value?.trim() && form.value[other]?.trim() ? new Error(message) : undefined),
}]
const rules = {
  bootcampId: [{required: true, message: '请选择所属训练营', trigger: 'change'}],
  title: required('请输入卡片标题'),
  content: required('请输入卡片正文'),
  ankiFront: pair('ankiBack', '请填写 Anki 正面'),
  ankiBack: pair('ankiFront', '请填写 Anki 背面'),
}

const loadArticles = async (bootcampId) => {
  articles.value = []
  if (!bootcampId) return
  try {
    const list = await adminLearnCardApi.articleOptions(bootcampId)
    if (form.value.bootcampId !== bootcampId) return
    articles.value = list
    // 文章已从教程中移除时清掉失效的关联
    const ids = form.value.articleIds?.length ? form.value.articleIds : (form.value.articleId ? [form.value.articleId] : [])
    form.value.articleIds = ids.filter(id => list.some(a => a.id === id))
  } catch (e) {
    // 拦截器已提示
  }
}
const openForm = (row) => {
  open(row)
  if (!row) form.value.bootcampId = query.bootcampId || null
  if (!form.value.articleIds) form.value.articleIds = form.value.articleId ? [form.value.articleId] : []
  loadArticles(form.value.bootcampId)
}
const changeCamp = (id) => {
  form.value.articleId = null
  form.value.articleIds = []
  loadArticles(id)
}

onMounted(() => {
  reload()
  adminLearnCardApi.bootcampOptions().then(list => camps.value = list).catch(() => {})
})
</script>

<style scoped src="../bootcamp/admin.css"></style>
