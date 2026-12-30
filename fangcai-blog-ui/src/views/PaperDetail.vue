<template>
  <BasePage :showRightSidebar="true">
    <template v-slot:main-content>
      <el-card v-if="pageError">
        <el-result icon="warning" title="加载失败" :sub-title="pageError">
          <template #extra>
            <el-button type="primary" @click="reloadPage">重试</el-button>
            <el-button @click="router.push('/papers')">返回试卷列表</el-button>
          </template>
        </el-result>
      </el-card>
      <el-card v-else-if="paperDetail.id && !paperDetail.questionList.length">
        <el-empty :description="`「${paperDetail.name}」暂时没有题目`">
          <el-button @click="router.push('/papers')">返回试卷列表</el-button>
        </el-empty>
      </el-card>
      <template v-else>
      <!-- 本轮练习进度 -->
      <el-card v-if="paperDetail.id" class="exam-section practice-bar">
        <div class="bar-row">
          <span v-if="!userCtx.isLogin()" class="bar-muted">登录后可以作答并保存刷题记录</span>
          <span v-else-if="practiceError" class="bar-muted">
            作答进度加载失败 <el-button link type="primary" @click="loadPractice">重试</el-button>
          </span>
          <span v-else-if="record" data-test="progress">
            <b>{{ finished ? '本轮已完成' : '本轮进度' }}</b>
            已答 {{ record.answeredCount }}/{{ paperDetail.questionList.length }}，
            答对 {{ record.correctCount }}，答错 {{ record.wrongCount }}
          </span>
          <span v-else class="bar-muted">提交第一道题的答案后开始记录本轮练习</span>
          <span class="bar-actions">
            <el-button v-if="!userCtx.isLogin()" size="small" type="primary" @click="userCtx.openLoginDialog()">登录</el-button>
            <template v-else>
              <el-button v-if="record && !finished" size="small" :disabled="submitting" @click="finishRound">结束本轮</el-button>
              <el-button v-if="finished" size="small" type="primary" @click="resetPractice">再练一次</el-button>
              <el-button v-if="finished" size="small" @click="router.push(`/paper/records/${record.id}`)">回看本轮</el-button>
              <el-button size="small" @click="router.push({path: '/paper/records', query: {paperId: paperDetail.id}})">本卷记录</el-button>
            </template>
          </span>
        </div>
      </el-card>

      <!-- 题目区域 -->
      <el-card class="exam-section" style="position: sticky">
        <div class="paper-info">
          <h3>{{ paperDetail.name }}->{{ questionDetail.name }}
            <el-button v-if="userCtx.hasAuthCode('question:edit')" type="text"
                       style="float: right"
                       @click="editQuestionCallSon(selectedQuestionId,'intro')">编辑问题</el-button>
          </h3>

        </div>
        <div class="exam-intro" :class="{compact: choice || canAnswer}">
          <MdPreview
              :editorId="questionDetailMdId"
              :modelValue="questionDetail.intro"
              :codeFoldable="false"
          />
        </div>
        <div v-if="questionError" class="bar-muted">
          {{ questionError }} <el-button link type="primary" @click="reloadPage">重试</el-button>
        </div>
        <template v-else-if="questionDetail.id">
          <QuestionCard v-if="choice || canAnswer" class="answer-card" :question="cardQuestion"
                        :answer="currentAnswer?.answer" :submitting="submitting"
                        :readonly="choice && !canAnswer" :locked-hint="lockedHint" hide-name hide-intro @submit="submitAnswer"/>
          <div class="answer-header bar-row">
            <span>
              <el-button
                  v-if="!choice"
                  :type="canAnswer ? 'default' : 'primary'"
                  @click="handleShowAnswer"
              >
                {{ showAnswer ? '隐藏答案' : '查看答案' }}
              </el-button>
              <el-button v-if="choice && userCtx.hasAuthCode('question:edit')" link type="primary"
                         @click="editQuestionCallSon(selectedQuestionId,'analysis')">编辑解析</el-button>
            </span>
            <span class="bar-actions">
              <el-button :disabled="currentIndex <= 0" @click="step(-1)">上一题</el-button>
              <el-button :disabled="currentIndex >= paperDetail.questionList.length - 1" @click="step(1)">下一题</el-button>
            </span>
          </div>
        </template>

      </el-card>

      <!-- 答案/解析区域 -->
      <el-card v-if="showAnswer" class="exam-section answer-section">
        <el-button v-if="userCtx.hasAuthCode('question:edit')" type="text"
                   style="float: right" @click="editQuestionCallSon(selectedQuestionId,activeTab)">编辑内容</el-button>

        <div class="tab-switch">
          <el-tag
              :type="activeTab === 'answer' ? 'primary' : 'info'"
              @click="activeTab = 'answer'"
              class="tab-item"
          >
            参考答案
          </el-tag>
          <el-tag
              :type="activeTab === 'analysis' ? 'primary' : 'info'"
              @click="handleShowAnalysis()"
              class="tab-item"
          >
            深度解析
          </el-tag>
        </div>
        <MdPreview
            v-if="activeTab === 'answer'"
            :editorId="questionAnswerMdId"
            :modelValue="questionDetail.answer"
            :codeFoldable="false"
        />
        <MdPreview
            v-if="activeTab === 'analysis'"
            :editorId="questionAnalysisMdId"
            :modelValue="questionDetail.analysis"
            :codeFoldable="false"
        />
      </el-card>

      <div v-if="questionDetail.id && !questionError" class="helper" data-test="paper-helper">
        <div>
          <b>解题助手智能体</b>
          <p>结合当前题目讲解思路，或生成一道同类练习。</p>
        </div>
        <el-button type="primary" round data-test="ask-agent" @click="openAgent">去分析</el-button>
      </div>

      <InteractionPanel v-if="questionDetail.id && !questionError" :type="3" :target-id="questionDetail.id"
                        :hide-comments="choice ? !currentAnswer : !showAnswer && !currentAnswer"/>

      <question-edit ref="editQuestionSonRef"/>

      <!-- 答题卡悬浮按钮（手机端） -->
      <div v-if="isMobile" class="mobile-answer-sheet-button" @click="showAnswerSheetDrawer = true">
        答题卡
      </div>

      <!-- 答题卡抽屉（手机端） -->
      <el-drawer
          v-model="showAnswerSheetDrawer"
          title="答题卡"
          size="60%"
          direction="btt"
          :with-header="true"
          :show-close="false"
      >
        <div class="question-list">
          <div
              v-for="question in paperDetail.questionList"
              :key="question.id"
              class="question-item"
              :class="[{ 'active': question.id === selectedQuestionId }, sheetClass(question.id)]"
              @click="handleQuestionChange(question.id)"
          >
            {{ question.nameAlias }}
          </div>
        </div>
      </el-drawer>
      </template>

      <DailyAgentPanel v-if="questionDetail.id" :open="agentOpen" :record-id="record?.id || null"
                       :paper-id="paperDetail.id" :question-id="questionDetail.id"
                       :context="agentContext" @close="agentOpen = false"/>
    </template>

    <template v-slot:right-top-sidebar-dynamic>
      <slot name="right-sidebar-dynamic">
        <!-- 第一板块：固定内容 -->
        <div class="advertising-class">
          <h4 class="flashing-text">点击图片即可查看详情</h4>
          <img src="/blog_msg.png" alt="" class="qr-code" style="border-radius: 5px"/>
          <p>方才的微信号：fangcaicoding</p>
        </div>
      </slot>
    </template>


    <!-- 右侧边栏（桌面端） -->
    <template v-slot:right-sidebar-dynamic>
      <div v-if="paperDetail.questionList.length" class="catalog-head">
        <span style="color: blue">答题卡：</span>
      </div>
      <div class="question-list">
        <div
            v-for="question in paperDetail.questionList"
            :key="question.id"
            class="question-item"
            :class="[{ 'active': question.id === selectedQuestionId }, sheetClass(question.id)]"
            @click="handleQuestionChange(question.id)"
        >
          {{ question.nameAlias }}
        </div>
      </div>
    </template>


  </BasePage>
</template>

<script setup>
import {computed, ref, watch} from 'vue';
import {useRoute} from "vue-router";
import paperApi from "@/api/paperApi.js";
import practiceApi from "@/api/practiceApi.js";
import {MdPreview} from "md-editor-v3";
import router from "@/router/index.js";
import commonApi from "@/api/commonApi.js";
import {useMobile} from "@/components/js/UseMobile.js";
import 'md-editor-v3/lib/preview.css';
import QuestionEdit from "@/components/vue/QuestionEdit.vue";
import QuestionCard from "@/views/practice/QuestionCard.vue";
import DailyAgentPanel from '@/views/practice/DailyAgentPanel.vue'
import InteractionPanel from '@/views/community/InteractionPanel.vue'
import {isChoice, isValidId, RESULT_CLASS, TYPE_NAMES} from "@/views/practice/usePractice.js";
import '@/views/practice/practice.css';
import {userContextStore} from "@/stores/UserContextStore.js";
const userCtx = userContextStore()
const route = useRoute();

const selectedQuestionId = ref(0);
const showAnswer = ref(false);
const activeTab = ref('answer');
const questionDetailMdId = 'questionDetailMdId-preview-only';
const questionAnswerMdId = 'questionAnswerMdId-preview-only';
const questionAnalysisMdId = 'questionAnalysisMdId-preview-only';

// 试卷详情数据
const emptyPaper = () => ({id: null, name: "正在加载中", questionList: []});
const emptyQuestion = () => ({id: null, name: "加载中", intro: "加载中....", answer: "", analysis: ""});
const paperDetail = ref(emptyPaper());
const questionDetail = ref(emptyQuestion());
const pageError = ref('');
const questionError = ref('');

const showAnswerSheetDrawer = ref(false); // 控制答题卡抽屉的显示
// 判断是否为手机端
const {isMobile} = useMobile();

// 本轮练习
const record = ref(null);
const answers = ref({}); // questionId -> {questionType, options, answer}
const practiceReady = ref(false);
const practiceError = ref(false);
const submitting = ref(false);
const agentOpen = ref(false);
let practiceSeq = 0;
let pageSeq = 0;

const currentAnswer = computed(() => answers.value[questionDetail.value.id]);
const cardQuestion = computed(() => ({
  ...questionDetail.value,
  questionId: questionDetail.value.id,
  questionType: currentAnswer.value?.questionType ?? questionDetail.value.questionType ?? 0,
  options: currentAnswer.value?.options ?? questionDetail.value.options ?? [],
}));
const choice = computed(() => isChoice(cardQuestion.value.questionType));
const finished = computed(() => record.value?.status === 1);
const canAnswer = computed(() => userCtx.isLogin() && practiceReady.value && (!finished.value || !!currentAnswer.value));
const lockedHint = computed(() => !userCtx.isLogin() ? '登录后即可作答'
    : finished.value ? '本轮未作答，点击「再练一次」开始新一轮' : '暂时无法作答');
const currentIndex = computed(() => paperDetail.value.questionList.findIndex(q => q.id === selectedQuestionId.value));
const sheetClass = (id) => answers.value[id] ? RESULT_CLASS[answers.value[id].answer.result] : '';
const agentContext = computed(() => {
  const typeCode = cardQuestion.value.questionType
  const type = TYPE_NAMES[typeCode] || '题目'
  const choice = typeCode === 2 ? '多选' : typeCode === 1 ? '单选' : '问答题'
  const state = finished.value ? '已交卷' : currentAnswer.value ? '已作答' : '未作答'
  return {paper: paperDetail.value.name, no: currentIndex.value + 1, type, choice, state}
})
const openAgent = () => {
  if (!userCtx.isLogin()) {
    userCtx.openLoginDialog()
    return
  }
  agentOpen.value = true
}

const resetPractice = () => {
  record.value = null;
  answers.value = {};
};

const loadPractice = async () => {
  const seq = ++practiceSeq;
  resetPractice();
  practiceReady.value = false;
  practiceError.value = false;
  await userCtx.ensureContext();
  const paperId = paperDetail.value.id;
  if (seq !== practiceSeq || !paperId || !userCtx.isLogin()) return;
  try {
    const detail = await practiceApi.current(paperId);
    if (seq !== practiceSeq) return;
    if (detail) {
      record.value = detail.record;
      answers.value = Object.fromEntries(detail.items.filter(i => i.answer).map(i => [i.questionId, i]));
    }
    practiceReady.value = true;
  } catch (e) {
    if (seq === practiceSeq) practiceError.value = true;
  }
};

watch(() => [paperDetail.value.id, userCtx.userContext.id], loadPractice);

const submitAnswer = async (answer) => {
  if (submitting.value) return;
  submitting.value = true;
  const seq = practiceSeq;
  const q = cardQuestion.value;
  try {
    const res = await practiceApi.answer({
      recordId: record.value?.id,
      paperId: paperDetail.value.id,
      questionId: q.questionId,
      answer,
      examMode: Number(route.query.examMode) === 1 ? 1 : 0,
    });
    if (seq !== practiceSeq) return;
    record.value = res.record;
    answers.value = {...answers.value, [q.questionId]: {questionType: q.questionType, options: q.options, answer: res.answer}};
  } catch (e) {
    // 进度可能已在其他页面变化，重新同步
    if (seq === practiceSeq) await loadPractice();
  } finally {
    submitting.value = false;
  }
};

const finishRound = async () => {
  submitting.value = true;
  const seq = practiceSeq;
  try {
    const res = await practiceApi.finish(record.value.id);
    if (seq === practiceSeq) record.value = res;
  } catch (e) {
    // 错误提示由请求拦截器展示
  } finally {
    submitting.value = false;
  }
};

const handleShowAnswer = async () => {
  if (!showAnswer.value) {
    // 首次点击时加载答案数据
    if (!await loadAnswerData()) return;
  }
  showAnswer.value = !showAnswer.value;
};
// 创建一个 ref 变量，用于引用子组件
const editQuestionSonRef= ref(null);

// 定义调用子组件方法的函数
const editQuestionCallSon = (id,editType) => {
  editQuestionSonRef.value.editQuestion(id,editType);
}

const loadAnswerData = async () => {
  const target = questionDetail.value;
  if (!target.answer) {
    const res = await paperApi.getQuestionAnswer(target.id).catch(() => null);
    if (!res || target !== questionDetail.value) return false;
    target.answer = res.answer ? res.answer : "暂无参考答案，方才正在努力更新中....";
    target.analysis = "";
  }
  return true;
};

const handleShowAnalysis = async () => {
  activeTab.value = 'analysis';
  const target = questionDetail.value;
  if (!target.analysis) {
    const res = await paperApi.getQuestionAnalysis(target.id).catch(() => null);
    target.analysis = res?.analysis ? res.analysis : "暂无解析内容，方才正在努力更新中....";
  }
}

const handleQuestionChange = (questionId) => {
  showAnswerSheetDrawer.value = false; // 切换题目时隐藏答题卡抽屉
  if (questionId === selectedQuestionId.value) return;
  // 更新路由参数，由下方的监听加载题目
  router.replace({name: 'paperDetail', params: {id: route.params.id, questionId: questionId}});
};

const step = (delta) => {
  const next = paperDetail.value.questionList[currentIndex.value + delta];
  if (next) handleQuestionChange(next.id);
};

const flushData = async (idStr, questionId) => {
  const seq = ++pageSeq;
  pageError.value = '';
  questionError.value = '';
  showAnswer.value = false; // 切换题目时隐藏答案
  activeTab.value = 'answer';
  questionDetail.value = emptyQuestion();
  if (!isValidId(idStr)) {
    paperDetail.value = emptyPaper();
    pageError.value = '试卷不存在或未发布';
    return;
  }
  const paperId = Number(idStr);
  if (paperId !== paperDetail.value.id) {
    paperDetail.value = emptyPaper();
    try {
      const detail = await practiceApi.paper(paperId);
      if (seq !== pageSeq) return;
      if (!detail) throw new Error('试卷不存在或未发布');
      paperDetail.value = detail;
    } catch (e) {
      if (seq === pageSeq) pageError.value = e?.message || '加载失败，请稍后重试';
      return;
    }
  }

  const validQuestionId = paperDetail.value.questionList.some(item => item.id === questionId)
      ? questionId
      : paperDetail.value.questionList[0]?.id;

  if (validQuestionId) {
    selectedQuestionId.value = validQuestionId;
    try {
      const q = await practiceApi.question(validQuestionId);
      if (seq !== pageSeq) return;
      if (!q) throw new Error('题目不存在或已下线');
      questionDetail.value = {...q, intro: q.intro || ''};
    } catch (e) {
      if (seq !== pageSeq) return;
      questionDetail.value = {id: null, name: '', intro: ''};
      questionError.value = e?.message || '题目加载失败';
    }
  }
};

const reloadPage = () => flushData(route.params.id, Number(route.params.questionId));

watch(
    () => [route.params.id, route.params.questionId],
    () => {
      if (route.name === 'paperDetail') reloadPage();
    },
    {immediate: true}
);
</script>

<style scoped>
.tab-switch {
  margin-bottom: 16px;
  display: flex;
  gap: 8px;
}

.tab-item {
  cursor: pointer;
  transition: all 0.3s;
}

.question-list {
  margin: 10px 4px;
  display: grid;
  gap: 8px;
  grid-template-columns: repeat(auto-fill, minmax(80px, 1fr));
}

.question-item {
  padding: 8px;
  border: 1px solid #ebeef5;
  border-radius: 4px;
  text-align: center;
  cursor: pointer;
  transition: all 0.3s;

  &:hover {
    background-color: #f5f7fa;
  }

  &.active {
    border-color: #409eff;
    background-color: #ecf5ff;
  }
}

/* 手机端答题卡悬浮按钮 */
.mobile-answer-sheet-button {
  position: fixed;
  bottom: 80px;
  right: 10px;
  z-index: 1000;
  width: 50px;
  padding: 5px 5px;
  font-size: 14px;
  justify-content: center;
  align-items: center;
  display: flex;
  background-color: #409eff;
  color: white;
  border-radius: 20px;
  cursor: pointer;
  box-shadow: 0 2px 10px rgba(0, 0, 0, 0.2);
}

.mobile-answer-sheet-button:hover {
  background-color: #66b1ff;
}

/* 手机端答题卡抽屉 */
:deep(.el-drawer) {
  border-top-left-radius: 10px;
  border-top-right-radius: 10px;
}

:deep(.el-drawer__header) {
  margin-bottom: 10px;
  padding: 16px;
  border-bottom: 1px solid #ebeef5;
}

:deep(.el-drawer__body) {
  padding: 16px;
}

.exam-intro {
  min-height: 480px;
}

.exam-intro.compact {
  min-height: 0;
}

.practice-bar {
  margin-bottom: 12px;
  font-size: 14px;
}

.bar-row {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  justify-content: space-between;
  gap: 10px;
}

.bar-actions {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
}

.bar-actions .el-button + .el-button {
  margin-left: 0;
}

.bar-muted {
  color: #8492a6;
}

.answer-card {
  margin: 8px 0 20px;
}

.answer-section {
  margin-top: 12px;
}

.helper {
  display: flex;
  justify-content: space-between;
  gap: 12px;
  margin: 12px 0;
  padding: 12px 14px;
  border-radius: 8px;
  background: #f5f8ff;
}

.helper p {
  margin: 4px 0 0;
  color: #909399;
  font-size: 12px;
}

@media (max-width: 768px) {
  .answer-header {
    padding-bottom: 44px;
  }
}

.question-item.active {
  outline: 2px solid #409eff;
}
</style>