<template>
  <AdminBasePage>
    <template v-slot:main-content>
      <div class="toolbar">
        <el-input
            style="width: 300px"
            size="large"
            v-model="searchDto.uptQuestionName"
            clearable
            placeholder="根据题目搜索"
            :prefix-icon="Search"
            @input="searchDto.paperId ? showPaperQuestions(1) : loadQuestions(1)"
        />
        <el-select
            v-model="searchDto.examSubject"
            placeholder="考试科目"
            clearable
            style="margin-left: 10px; width: 180px"
            size="large"
            @change="searchDto.paperId ? showPaperQuestions(1) : loadQuestions(1)"
        >
          <el-option v-for="name in EXAM_SUBJECTS" :key="name" :label="name" :value="name"/>
        </el-select>
        <el-select
            v-model="searchDto.cateId"
            placeholder="选择题库分类"
            style="margin-left: 10px; width: 200px"
            size="large"
            @change="listPaperByCateId()"
            :clearable="true"
        >
          <el-option
              v-for="cate in cateList"
              :key="cate.id"
              :label="cate.name"
              :value="cate.id"
          />
        </el-select>
        <el-select
            v-model="searchDto.paperId"
            placeholder="请先选择分类，再选择题库"
            style="margin-left: 10px; width: 250px"
            size="large"
            @change="getPaperDetail()"
            :clearable="true"
        >
          <el-option
              v-for="paper in paperList"
              :key="paper.id"
              :label="paper.name"
              :value="paper.id"
          />
        </el-select>
        <div class="button-group">
          <el-button v-if="userCtx.hasAuthCode('question:edit')" icon="Calendar" @click="examVisible = true">考试日期</el-button>
          <el-button v-if="userCtx.hasAuthCode('question:edit')" icon="CollectionTag" @click="openTypes">试卷类型</el-button>
          <el-button v-if="userCtx.hasAuthCode('question:add') || userCtx.hasAuthCode('question:edit')"
                     type="primary" icon="Plus" data-test="question-add" @click="openEditor()">新增题目</el-button>
        </div>
      </div>

      <el-table :header-row-style="headerRowStyle"
                :row-style="rowStyle"
                :data="questionList"
                style="width: 100%"
                :border="true"
                size="large">
        <el-table-column fixed align="center" prop="name" label="题目名" width="350">
          <template #default="scope">
            <el-link type="primary" :underline="false" @click="viewPaperDetail(scope.row.id)" target="_blank">
              {{ scope.row.name }}
            </el-link>
          </template>
        </el-table-column>
        <el-table-column align="center" prop="nameAlias" label="题目别名" width="150"/>
        <el-table-column align="center" label="题型" width="100">
          <template #default="scope">{{ TYPE_NAMES[scope.row.questionType] || TYPE_NAMES[0] }}</template>
        </el-table-column>
        <el-table-column align="center" prop="id" label="主键" width="80"/>
        <el-table-column align="center" prop="readCt" label="阅读数" width="80"/>
        <el-table-column align="center" prop="createTime" label="创建时间"/>
        <el-table-column align="center" prop="updateTime" label="更新时间"/>
        <el-table-column align="center" fixed="right" label="操作" min-width="140">
          <template #default="scope">
            <el-button v-if="userCtx.hasAuthCode('question:edit')" link type="primary"
                       data-test="question-edit" @click="openEditor(scope.row.id)">编辑</el-button>
            <el-button v-if="userCtx.hasAuthCode('question:edit')" link type="danger"
                       @click="delQuestion(scope.row.id)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>
      <el-pagination
          class="pagination-right"
          @current-change="loadQuestions"
          @size-change="changeQuestionPageSize"
          size="large"
          :current-page="currentPage"
          :page-size="pageSize"
          :page-sizes="[10, 20, 50]"
          layout="total, sizes, prev, pager, next"
          :total="totalQuestion"
      />
    </template>
  </AdminBasePage>

  <el-dialog v-model="editorVisible" :title="form.id ? '编辑题目' : '新增题目'"
             width="min(920px, 96vw)" :close-on-click-modal="false" destroy-on-close
             data-test="question-editor">
    <el-form label-width="88px" @submit.prevent>
      <el-form-item label="题目名" required>
        <el-input v-model="form.name" maxlength="128" data-test="question-name"/>
      </el-form-item>
      <el-form-item label="问题">
        <MdInsertBar v-model="form.intro"/>
        <MdEditor v-model="form.intro" :theme="mdTheme" :preview="true"
                  :footers="mdFooters" @onUploadImg="uploadMarkdownImages" style="height: 280px"/>
      </el-form-item>
      <el-form-item label="题型">
        <el-radio-group v-model="form.questionType" @change="onTypeChange">
          <el-radio-button v-for="(name, key) in TYPE_NAMES" :key="key" :value="Number(key)">{{ name }}</el-radio-button>
        </el-radio-group>
      </el-form-item>
      <el-form-item v-if="isChoice(form.questionType)" label="选项">
        <div class="opts">
          <div class="hint">勾选左侧作为正确答案{{ form.questionType === 2 ? '（至少两项）' : '' }}</div>
          <div v-for="(o, i) in form.options" :key="o.uid" class="opt">
            <el-checkbox :model-value="o.correct" @change="v => setCorrect(o, v)">{{ optionKey(i) }}</el-checkbox>
            <el-input v-model="o.text" maxlength="500" :placeholder="`选项 ${optionKey(i)}`"/>
            <el-button link type="danger" :disabled="form.options.length <= 2"
                       @click="form.options.splice(i, 1)">删除</el-button>
          </div>
          <el-button :disabled="form.options.length >= 8" @click="form.options.push(opt())">添加选项</el-button>
        </div>
      </el-form-item>
      <el-form-item v-else label="参考答案">
        <MdInsertBar v-model="form.answer"/>
        <MdEditor v-model="form.answer" :theme="mdTheme" :preview="true"
                  :footers="mdFooters" @onUploadImg="uploadMarkdownImages" style="height: 220px"/>
      </el-form-item>
      <el-form-item label="解析">
        <MdInsertBar v-model="form.analysis"/>
        <MdEditor v-model="form.analysis" :theme="mdTheme" :preview="true"
                  :footers="mdFooters" @onUploadImg="uploadMarkdownImages" style="height: 220px"/>
      </el-form-item>
      <el-form-item label="考试科目">
        <el-select v-model="form.examSubject" clearable placeholder="未归属">
          <el-option v-for="name in EXAM_SUBJECTS" :key="name" :label="name" :value="name"/>
        </el-select>
      </el-form-item>
      <el-form-item label="加入试卷">
        <el-select v-model="form.paperId" clearable filterable placeholder="可选，加入后前台才能练习">
          <el-option-group v-for="g in paperGroups" :key="g.cateId" :label="g.cateName">
            <el-option v-for="p in g.paperList" :key="p.id" :value="p.id"
                       :label="p.status === 1 ? p.name : `${p.name}（未发布）`"/>
          </el-option-group>
        </el-select>
      </el-form-item>
    </el-form>
    <template #footer>
      <el-button @click="editorVisible = false">取消</el-button>
      <el-button type="primary" :loading="saving" data-test="question-save" @click="saveEditor">保存</el-button>
    </template>
  </el-dialog>

  <el-dialog v-model="typeVisible" title="设置试卷类型" width="min(640px, 94vw)">
    <el-empty v-if="!typeRows.length" description="暂无试卷"/>
    <el-table v-else :data="typeRows" max-height="60vh" data-test="paper-types">
      <el-table-column prop="cateName" label="科目" min-width="130"/>
      <el-table-column prop="name" label="试卷" min-width="200"/>
      <el-table-column label="类型" width="160">
        <template #default="{row}">
          <el-select :model-value="row.paperType || 1" :aria-label="`${row.name} 的类型`" @change="t => saveType(row, t)">
            <el-option v-for="(name, k) in PAPER_TYPES" :key="k" :label="name" :value="Number(k)"/>
          </el-select>
        </template>
      </el-table-column>
    </el-table>
  </el-dialog>

  <el-dialog v-model="examVisible" title="设置考试日期" width="min(480px, 94vw)">
    <el-empty v-if="!cateList.length" description="暂无题库分类"/>
    <el-form v-else label-width="150px">
      <el-form-item v-for="c in cateList" :key="c.id" :label="c.name">
        <el-date-picker :model-value="c.examDate" type="date" value-format="YYYY-MM-DD" placeholder="未设置"
                        @update:model-value="d => saveExamDate(c, d)"/>
      </el-form-item>
    </el-form>
  </el-dialog>
</template>

<script setup>
import {onMounted, ref} from 'vue';
import {useRoute, useRouter} from 'vue-router';
import {ElMessage, ElMessageBox} from "element-plus";
import {Search} from "@element-plus/icons-vue";
import {MdEditor} from "md-editor-v3";
import 'md-editor-v3/lib/style.css';
import paperAdminApi from "@/api/paperAdminApi.js";
import {isChoice, optionKey, PAPER_TYPES, splitKeys, TYPE_NAMES} from "@/views/practice/usePractice.js";
import {practiceAdminApi} from "@/api/practiceApi.js";
import {userContextStore} from "@/stores/UserContextStore.js";
import {mdFooters, uploadMarkdownImages} from '@/components/vue/mdUpload.js'
import MdInsertBar from '@/components/vue/MdInsertBar.vue'
import {EXAM_SUBJECTS} from '@/constants/examSubjects.js'

const userCtx = userContextStore();
const examVisible = ref(false);
const mdTheme = 'light';

const typeVisible = ref(false);
const typeRows = ref([]);
const openTypes = async () => {
  const groups = await practiceAdminApi.allPapers();
  typeRows.value = groups.flatMap(g => g.paperList.map(p => ({...p, cateName: g.cateName})));
  typeVisible.value = true;
}
const saveType = async (row, type) => {
  await practiceAdminApi.savePaperType(row.id, type);
  row.paperType = type;
  ElMessage.success('试卷类型已保存');
}

const saveExamDate = async (cate, date) => {
  await practiceAdminApi.saveExamDate(cate.id, date || null);
  cate.examDate = date || null;
  ElMessage.success('考试日期已保存');
}

const currentPage = ref(1);
const totalQuestion = ref(0);
const pageSize = ref(20);
const paperQuestions = ref([]);

const searchDto = ref({
  cateId: null,
  paperId: null,
  examSubject: '',
  uptQuestionName: ''
});

const cateList = ref([]);
const paperList = ref([]);

const listAllCate = async () => {
  cateList.value = await paperAdminApi.listAllCate();
}
const listPaperByCateId = async () => {
  const res = await paperAdminApi.listAllByCate(searchDto.value.cateId);
  if (res.length > 0) {
    paperList.value = res[0].paperList;
  }
}

const showPaperQuestions = (page = 1) => {
  currentPage.value = page;
  const name = (searchDto.value.uptQuestionName || '').trim();
  const subject = searchDto.value.examSubject || '';
  const rows = paperQuestions.value.filter((q) => {
    if (name && !((q.name || '').includes(name) || (q.nameAlias || '').includes(name))) return false;
    if (subject && q.examSubject !== subject) return false;
    return true;
  });
  totalQuestion.value = rows.length;
  const size = pageSize.value;
  questionList.value = rows.slice((page - 1) * size, page * size);
}

const getPaperDetail = async () => {
  if (!searchDto.value.paperId) {
    paperQuestions.value = [];
    await loadQuestions(1);
    return;
  }
  const res = await paperAdminApi.getPaperDetail(searchDto.value.paperId);
  paperQuestions.value = res?.questionList || [];
  showPaperQuestions(1);
}

const router = useRouter();
const route = useRoute();
const questionList = ref([]);

const editorVisible = ref(false);
const saving = ref(false);
const paperGroups = ref([]);
const form = ref(blankForm());
let uid = 0;
const opt = (text = '', correct = false) => ({uid: ++uid, text, correct});

function blankForm() {
  return {
    id: null,
    name: '',
    intro: '',
    answer: '',
    analysis: '',
    questionType: 0,
    paperId: null,
    examSubject: '',
    options: [],
  };
}

const onTypeChange = (type) => {
  if (isChoice(type) && !form.value.options.length) form.value.options = [opt(), opt(), opt(), opt()];
  if (type === 1) form.value.options.filter(o => o.correct).slice(1).forEach(o => o.correct = false);
}

const setCorrect = (o, v) => {
  if (v && form.value.questionType === 1) form.value.options.forEach(x => x.correct = false);
  o.correct = v;
}

const openEditor = async (id) => {
  paperGroups.value = await paperAdminApi.listAllByCate('');
  if (!id) {
    form.value = blankForm();
    editorVisible.value = true;
    return;
  }
  const q = await practiceAdminApi.question(id);
  const keys = splitKeys(q.choiceAnswer);
  form.value = {
    id: q.id,
    name: q.name || '',
    intro: q.intro || '',
    answer: q.answer || '',
    analysis: q.analysis || '',
    questionType: q.questionType || 0,
    paperId: searchDto.value.paperId || null,
    examSubject: q.examSubject || '',
    options: (q.options || []).map((t, i) => opt(t, keys.includes(optionKey(i)))),
  };
  editorVisible.value = true;
}

const saveEditor = async () => {
  const f = form.value;
  if (!f.name.trim()) {
    ElMessage.error('请填写题目名');
    return;
  }
  const choice = isChoice(f.questionType);
  saving.value = true;
  try {
    await practiceAdminApi.saveFull({
      id: f.id,
      name: f.name.trim(),
      intro: f.intro,
      answer: f.answer,
      analysis: f.analysis,
      questionType: f.questionType,
      options: choice ? f.options.map(o => o.text) : null,
      choiceAnswer: choice ? f.options.map((o, i) => o.correct ? optionKey(i) : null).filter(Boolean).join(',') : null,
      paperId: f.paperId || null,
      examSubject: f.examSubject || '',
    });
    ElMessage.success('保存成功');
    editorVisible.value = false;
    await (searchDto.value.paperId ? getPaperDetail() : loadQuestions(currentPage.value));
  } catch (e) {
    // 校验错误由请求拦截器展示
  } finally {
    saving.value = false;
  }
}

const loadQuestions = async (page = 1) => {
  if (searchDto.value.paperId) {
    if (!paperQuestions.value.length) {
      await getPaperDetail();
      if (page !== 1) showPaperQuestions(page);
      return;
    }
    showPaperQuestions(page);
    return;
  }
  currentPage.value = page;
  const trimmedQuery = searchDto.value.uptQuestionName.trim();
  const pageResult = await paperAdminApi.pageQuestion({
    page: currentPage.value,
    pageSize: pageSize.value,
    name: trimmedQuery,
    examSubject: searchDto.value.examSubject || undefined
  });
  questionList.value = [];
  totalQuestion.value = pageResult.total;
  questionList.value.push(...pageResult.records);
}

const changeQuestionPageSize = (size) => {
  pageSize.value = size;
  loadQuestions(1);
}

const viewPaperDetail = (questionId) => {
  if (!searchDto.value.paperId) {
    ElMessage.error('请先选择题库！');
    return;
  }
  const routeData = router.resolve({
    name: 'paperDetail',
    params: {id: searchDto.value.paperId, questionId: questionId}
  });
  window.open(routeData.href, '_blank');
}

const delQuestion = async (id) => {
  ElMessageBox.confirm(
      '确定要删除该题目吗？',
      '删除确认',
      {
        confirmButtonText: '删除',
        cancelButtonText: '取消',
        type: 'warning',
        center: true,
      }
  ).then(() => {
    paperAdminApi.delQuestion(id).then((isSuccess) => {
      if (isSuccess) {
        ElMessage({
          type: 'success',
          message: '题目删除成功!',
        });
        loadQuestions();
      } else {
        ElMessage({
          type: 'error',
          message: '题目删除失败!',
        });
      }
    })
  })
}

onMounted(async () => {
  await listAllCate();
  await loadQuestions();
  const editId = Number(route.query.edit);
  if (editId) await openEditor(editId);
});

const headerRowStyle = {
  color: '#606266',
  fontWeight: 'bold'
}
const rowStyle = {
  height: '70px'
}
</script>

<style>
.toolbar {
  display: flex;
  align-items: center;
}

.button-group {
  margin-left: auto;
  display: flex;
  gap: 10px;
}

.pagination-right {
  width: 100%;
  background-color: white;
}

.opts {
  width: 100%;
}

.hint {
  color: #909399;
  font-size: 13px;
}

.opt {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-bottom: 8px;
}
</style>
