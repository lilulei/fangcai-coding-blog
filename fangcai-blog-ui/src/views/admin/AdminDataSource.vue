<template>
  <AdminBasePage>
    <template #main-content>
      <p class="hint">来源分开标记：站点同步用来源站编码，界面手动新增标「新增」，自己造的测试数据标「假数据」，模型写入标「AI生成」。导出只下载到本机，不会推到远程。</p>

      <div class="toolbar">
        <el-button v-if="can('dataSource:edit')" type="primary" @click="openSite()">新增站点来源</el-button>
        <el-button @click="reloadAll">刷新</el-button>
      </div>

      <el-alert v-if="sourceError" type="error" :closable="false" class="gap">
        <template #title>{{ sourceError }} <el-button link type="primary" @click="loadSources">重试</el-button></template>
      </el-alert>
      <el-table v-loading="sourceLoading" :data="sources" border empty-text="暂无来源" data-test="source-table">
        <el-table-column prop="code" label="编码" width="140"/>
        <el-table-column prop="name" label="名称" min-width="140"/>
        <el-table-column label="类型" width="110">
          <template #default="{row}">{{ kindName(row.kind) }}</template>
        </el-table-column>
        <el-table-column prop="recordCount" label="条数" width="80"/>
        <el-table-column label="站点" min-width="180">
          <template #default="{row}">{{ row.siteUrl || '—' }}</template>
        </el-table-column>
        <el-table-column label="操作" width="260" fixed="right">
          <template #default="{row}">
            <el-button link type="primary" :data-test="'filter-' + row.code" @click="filterSource(row.code)">筛选</el-button>
            <el-button v-if="can('dataSource:export')" link type="success" :data-test="'export-' + row.code" @click="exportSource(row)">导出</el-button>
            <el-button v-if="can('dataSource:edit') && row.kind === 'site'" link type="primary" @click="openSite(row)">编辑</el-button>
            <el-button v-if="can('dataSource:edit') && row.kind === 'site' && !row.builtin" link type="danger" @click="removeSite(row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>

      <div class="toolbar records-bar">
        <el-select v-model="query.source" placeholder="全部来源" clearable class="w180" data-test="source-filter" @change="search">
          <el-option v-for="s in sources" :key="s.code" :label="s.name + '（' + s.code + '）'" :value="s.code"/>
          <el-option label="未标记" value="__empty"/>
        </el-select>
        <el-select v-model="query.table" placeholder="全部类型" clearable class="w160" @change="search">
          <el-option v-for="t in tables" :key="t.value" :label="t.label" :value="t.value"/>
        </el-select>
        <el-input v-model="query.keyword" placeholder="按标题筛选" clearable class="w220" @keyup.enter="search" @clear="search"/>
        <el-button @click="search">查询</el-button>
        <el-button v-if="query.source && query.source !== '__empty' && can('dataSource:export')" type="success"
                   data-test="export-current" @click="exportSource({code: query.source, name: query.source})">导出当前来源</el-button>
      </div>

      <el-alert v-if="recordError" type="error" :closable="false" class="gap">
        <template #title>{{ recordError }} <el-button link type="primary" @click="loadRecords">重试</el-button></template>
      </el-alert>
      <el-table v-loading="recordLoading" :data="records?.records || []" border empty-text="该来源下暂无数据" data-test="record-table">
        <el-table-column prop="tableName" label="类型" width="110"/>
        <el-table-column prop="id" label="ID" width="80"/>
        <el-table-column prop="title" label="标题" min-width="240" show-overflow-tooltip/>
        <el-table-column label="来源" width="140">
          <template #default="{row}">{{ sourceName(row.dataSource) }}</template>
        </el-table-column>
      </el-table>
      <el-pagination class="pager" layout="total, prev, pager, next" :total="records?.total || 0"
                     v-model:current-page="query.page" :page-size="query.pageSize" @current-change="loadRecords"/>

      <el-dialog v-model="visible" :title="form.id ? '编辑站点来源' : '新增站点来源'" width="520px" :close-on-click-modal="false">
        <el-form ref="formRef" :model="form" :rules="rules" label-width="90px">
          <el-form-item label="编码" prop="code">
            <el-input v-model.trim="form.code" maxlength="32" :disabled="!!form.id" placeholder="例如 a 或 b"/>
          </el-form-item>
          <el-form-item label="名称" prop="name"><el-input v-model.trim="form.name" maxlength="64"/></el-form-item>
          <el-form-item label="站点地址"><el-input v-model.trim="form.siteUrl" maxlength="255" placeholder="可选"/></el-form-item>
          <el-form-item label="说明"><el-input v-model.trim="form.remark" maxlength="200"/></el-form-item>
        </el-form>
        <template #footer>
          <el-button @click="visible = false">取消</el-button>
          <el-button type="primary" :loading="saving" @click="saveSite">保存</el-button>
        </template>
      </el-dialog>
    </template>
  </AdminBasePage>
</template>

<script setup>
import {onMounted, reactive, ref} from 'vue'
import {ElMessage, ElMessageBox} from 'element-plus'
import {dataSourceApi} from '@/api/dataSourceApi.js'
import {userContextStore} from '@/stores/UserContextStore.js'

const can = userContextStore().hasAuthCode
const sources = ref([])
const sourceLoading = ref(false)
const sourceError = ref('')
const records = ref(null)
const recordLoading = ref(false)
const recordError = ref('')
const query = reactive({page: 1, pageSize: 10, source: '', table: '', keyword: ''})
const tables = [
  {value: 'article', label: '文章'}, {value: 'course', label: '教程'}, {value: 'website', label: '友链'},
  {value: 'paper_cate', label: '科目'}, {value: 'paper', label: '试卷'}, {value: 'question', label: '题目'},
  {value: 'bootcamp', label: '训练营'}, {value: 'learn_card', label: '知识卡片'}, {value: 'anki_card', label: 'Anki'},
  {value: 'knowledge_category', label: '知识分类'}, {value: 'ai_grading', label: 'AI 阅卷'},
]
const kindName = (kind) => ({site: '站点同步', manual: '新增', fake: '假数据', ai: 'AI生成'}[kind] || kind)
const sourceName = (code) => sources.value.find(s => s.code === code)?.name || code || '未标记'

const loadSources = async () => {
  sourceLoading.value = true
  sourceError.value = ''
  try {
    sources.value = await dataSourceApi.list()
  } catch (e) {
    sourceError.value = e.message || '来源列表加载失败'
  } finally {
    sourceLoading.value = false
  }
}
const loadRecords = async () => {
  recordLoading.value = true
  recordError.value = ''
  try {
    records.value = await dataSourceApi.records({...query})
  } catch (e) {
    recordError.value = e.message || '记录加载失败'
  } finally {
    recordLoading.value = false
  }
}
const reloadAll = () => {
  loadSources()
  loadRecords()
}
const search = () => {
  query.page = 1
  loadRecords()
}
const filterSource = (code) => {
  query.source = code
  search()
}
const exportSource = async (row) => {
  try {
    const filename = await dataSourceApi.exportFile(row.code)
    ElMessage.success(`已下载 ${filename}，文件只保存在本机`)
  } catch (e) {
    ElMessage.error(e.message || '导出失败')
  }
}

const visible = ref(false)
const saving = ref(false)
const formRef = ref()
const form = reactive({id: null, code: '', name: '', siteUrl: '', remark: '', orderNum: 100})
const rules = {
  code: [{required: true, message: '请输入来源编码', trigger: 'blur'}],
  name: [{required: true, message: '请输入来源名称', trigger: 'blur'}],
}
const openSite = (row) => {
  Object.assign(form, row ? {id: row.id, code: row.code, name: row.name, siteUrl: row.siteUrl || '', remark: row.remark || '', orderNum: row.orderNum || 100}
      : {id: null, code: '', name: '', siteUrl: '', remark: '', orderNum: 100})
  visible.value = true
}
const saveSite = async () => {
  await formRef.value.validate()
  saving.value = true
  try {
    await dataSourceApi.save({...form})
    ElMessage.success('来源已保存')
    visible.value = false
    reloadAll()
  } finally {
    saving.value = false
  }
}
const removeSite = async (row) => {
  await ElMessageBox.confirm(`删除站点来源「${row.name}」？`, '操作确认', {type: 'warning'})
  await dataSourceApi.remove(row.id)
  ElMessage.success('已删除')
  reloadAll()
}

onMounted(reloadAll)
</script>

<style scoped src="../bootcamp/admin.css"></style>
<style scoped>
.records-bar { margin-top: 20px; }
.w160 { width: 160px; }
.w180 { width: 180px; }
</style>
