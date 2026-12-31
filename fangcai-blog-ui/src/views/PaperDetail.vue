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
      <section class="paper-card" data-test="paper-card">
        <header class="paper-head">
          <h3>{{ paperDetail.name }} · 第{{ currentIndex + 1 }}题</h3>
          <button type="button" class="fav" data-test="fav-question" @click="toggleFavorite">
            {{ favorited ? '已收藏' : '收藏' }}
          </button>
        </header>
        <div class="info-row">
          <span class="info-label">试卷信息：</span>
          <em>{{ activeExamMode === 1 ? '考试模式' : '练习模式' }}</em>
          <em>{{ paperDetail.paperCateName || PAPER_TYPES[paperDetail.paperType] || '题库' }}</em>
          <em>总题数：{{ paperDetail.questionList.length }}</em>
          <em>已答：{{ record?.answeredCount || 0 }}</em>
          <em>正确：{{ record?.correctCount || 0 }}</em>
        </div>
        <div class="info-row second">
          <span class="info-label">本题信息：</span>
          <em>{{ TYPE_NAMES[cardQuestion.questionType] || '题目' }}</em>
          <em v-if="currentKnowledge">{{ currentKnowledge }}</em>
          <em>{{ currentAnswer ? '已作答' : '未作答' }}</em>
          <em v-if="!userCtx.isLogin()">登录后可以作答</em>
          <em v-else-if="practiceError">进度加载失败</em>
        </div>
        <div v-if="questionError" class="bar-muted">
          {{ questionError }} <el-button link type="primary" @click="reloadPage">重试</el-button>
        </div>
        <template v-else-if="questionDetail.id">
          <div class="stem">
            <MdPreview
                :editorId="questionDetailMdId"
                :modelValue="questionDetail.intro || questionDetail.name"
                :codeFoldable="false"
            />
          </div>
          <QuestionCard v-if="choice || canAnswer" class="answer-card" :question="cardQuestion"
                        :answer="currentAnswer?.answer" :submitting="submitting"
                        :readonly="choice && !canAnswer" :locked-hint="lockedHint"
                        hide-head hide-name hide-intro :auto-submit="choice && cardQuestion.questionType === 1"
                        @submit="submitAnswer"/>
          <div v-if="!choice" class="essay-actions">
            <el-button :type="canAnswer ? 'default' : 'primary'" @click="handleShowAnswer">
              {{ showAnswer ? '隐藏答案' : '查看答案' }}
            </el-button>
          </div>
          <div v-if="showAnswer" class="answer-section" data-test="answer-section">
            <div class="tab-switch">
              <el-tag :type="activeTab === 'answer' ? 'primary' : 'info'" class="tab-item" @click="activeTab = 'answer'">参考答案</el-tag>
              <el-tag :type="activeTab === 'analysis' ? 'primary' : 'info'" class="tab-item" data-test="deep-analysis" @click="handleShowAnalysis()">深度解析</el-tag>
            </div>
            <MdPreview v-if="activeTab === 'answer'" :editorId="questionAnswerMdId" :modelValue="questionDetail.answer" :codeFoldable="false"/>
            <MdPreview v-if="activeTab === 'analysis'" :editorId="questionAnalysisMdId" :modelValue="questionDetail.analysis" :codeFoldable="false"/>
          </div>
        </template>

        <div v-if="questionDetail.id && !questionError" class="helper" data-test="paper-helper">
          <div class="helper-copy">
            <span class="helper-icon" aria-hidden="true">AI</span>
            <div>
              <b>解题助手智能体</b>
              <p>结合当前题目讲解思路，或生成一道同类练习。</p>
            </div>
          </div>
          <el-button type="primary" round data-test="ask-agent" @click="openAgent">去分析</el-button>
        </div>

        <footer class="paper-foot">
          <div class="foot-tools">
            <el-popover placement="top-start" :width="260" trigger="click">
              <p class="help-text">先选择选项或写下答案。单选题点选项即提交。需要讲解时点「去分析」，快捷按钮只填入问题，发送后才请求模型。</p>
              <template #reference>
                <button type="button" class="icon-btn" aria-label="帮助" data-test="paper-help">?</button>
              </template>
            </el-popover>
            <el-popover placement="top-start" :width="240" trigger="click">
              <div class="settings">
                <el-button size="small" @click="router.push({path: '/paper/records', query: {paperId: paperDetail.id}})">本卷记录</el-button>
                <el-button v-if="finished" size="small" type="primary" @click="resetPractice">再练一次</el-button>
                <el-button v-if="finished && record" size="small" @click="router.push(`/paper/records/${record.id}`)">回看本轮</el-button>
                <el-button v-if="userCtx.hasAuthCode('question:edit')" size="small" data-test="question-edit"
                           @click="router.push({path: '/admin/paperQue', query: {edit: selectedQuestionId}})">编辑</el-button>
              </div>
              <template #reference>
                <button type="button" class="icon-btn" aria-label="设置" data-test="paper-settings">⚙</button>
              </template>
            </el-popover>
          </div>
          <div class="foot-nav">
            <el-button :disabled="currentIndex <= 0" @click="step(-1)">上一题</el-button>
            <el-button type="primary" :disabled="currentIndex >= paperDetail.questionList.length - 1" @click="step(1)">下一题</el-button>
          </div>
        </footer>
      </section>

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
        <div class="sheet-grid">
          <button
              v-for="(question, index) in paperDetail.questionList"
              :key="question.id"
              type="button"
              class="sheet-num"
              :class="[{ active: question.id === selectedQuestionId }, sheetClass(question.id)]"
              @click="handleQuestionChange(question.id)"
          >
            {{ index + 1 }}
          </button>
        </div>
      </el-drawer>
      </template>

      <DailyAgentPanel v-if="questionDetail.id" :open="agentOpen" :record-id="record?.id || null"
                       :paper-id="paperDetail.id" :question-id="questionDetail.id"
                       :context="agentContext" @close="agentOpen = false"/>
    </template>

    <template v-slot:right-top-sidebar-dynamic>
      <div v-show="!agentOpen" class="wx-placeholder" data-test="wx-placeholder">
        <p>扫码关注，链接作者</p>
        <img src="/public_wechat.jpg" alt="本地微信占位"/>
      </div>
    </template>

    <template v-slot:right-sidebar-dynamic>
      <div v-if="paperDetail.questionList.length" v-show="!agentOpen" class="answer-sheet" data-test="answer-sheet">
        <div class="sheet-head">
          <b>答题卡</b>
          <el-button type="primary" size="small" data-test="submit-paper"
                     :disabled="!record || finished || submitting" @click="finishRound">交卷</el-button>
        </div>
        <div class="sheet-grid">
          <button
              v-for="item in sheetItems"
              :key="item.id"
              type="button"
              class="sheet-num"
              :class="[{ active: item.id === selectedQuestionId }, sheetClass(item.id)]"
              @click="handleQuestionChange(item.id)"
          >
            {{ item.no }}
          </button>
        </div>
        <div class="sheet-pager" data-test="sheet-pager">
          <button type="button" :disabled="sheetPage <= 1" @click="sheetPage--">‹</button>
          <span>{{ sheetPage }}</span>
          <button type="button" :disabled="sheetPage >= sheetPages" @click="sheetPage++">›</button>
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
import QuestionCard from "@/views/practice/QuestionCard.vue";
import DailyAgentPanel from '@/views/practice/DailyAgentPanel.vue'
import communityApi from "@/api/communityApi.js";
import {ElMessage} from "element-plus";
import {isChoice, isValidId, PAPER_TYPES, RESULT_CLASS, TYPE_NAMES} from "@/views/practice/usePractice.js";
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
const practiceItems = ref({});
const practiceReady = ref(false);
const practiceError = ref(false);
const submitting = ref(false);
const agentOpen = ref(false);
const favorited = ref(false);
const sheetPage = ref(1);
const SHEET_SIZE = 15;
let practiceSeq = 0;
let pageSeq = 0;

const currentAnswer = computed(() => answers.value[questionDetail.value.id]);
const examMode = computed(() => Number(route.query.examMode) === 1 ? 1 : 0);
const activeExamMode = computed(() => record.value ? (record.value.examMode === 1 ? 1 : 0) : examMode.value);
const answerRevealed = computed(() => {
  const answer = currentAnswer.value?.answer;
  return !!answer && answer.result !== 3;
});
const currentKnowledge = computed(() => questionDetail.value.knowledgePoint || practiceItems.value[questionDetail.value.id]?.knowledgePoint || '');
const sheetPages = computed(() => Math.max(1, Math.ceil((paperDetail.value.questionList.length || 0) / SHEET_SIZE)));
const sheetItems = computed(() => {
  const start = (sheetPage.value - 1) * SHEET_SIZE;
  return paperDetail.value.questionList.slice(start, start + SHEET_SIZE).map((q, i) => ({id: q.id, no: start + i + 1}));
});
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
  practiceItems.value = {};
};

const loadFavorite = async () => {
  favorited.value = false;
  const id = questionDetail.value.id;
  if (!id) return;
  const info = await communityApi.interaction(3, id).catch(() => null);
  if (questionDetail.value.id === id) favorited.value = !!info?.favorited;
};

const toggleFavorite = async () => {
  if (!userCtx.isLogin()) return userCtx.openLoginDialog();
  const id = questionDetail.value.id;
  if (!id) return;
  const next = !favorited.value;
  await communityApi.favorite(3, id, next);
  favorited.value = next;
  ElMessage.success(next ? '已收藏' : '已取消收藏');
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
      practiceItems.value = Object.fromEntries(detail.items.map(i => [i.questionId, i]));
      answers.value = Object.fromEntries(detail.items.filter(i => i.answer).map(i => [i.questionId, i]));
    }
    practiceReady.value = true;
  } catch (e) {
    if (seq === practiceSeq) practiceError.value = true;
  }
};

watch(() => [paperDetail.value.id, userCtx.userContext.id], loadPractice);
watch(() => questionDetail.value.id, loadFavorite);
watch(() => [practiceReady.value, currentAnswer.value?.answer, record.value?.examMode, record.value?.status], () => {
  revealPracticeAnalysis();
});
watch(currentIndex, (i) => {
  if (i >= 0) sheetPage.value = Math.floor(i / SHEET_SIZE) + 1;
});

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
    practiceItems.value = {...practiceItems.value, [q.questionId]: {...(practiceItems.value[q.questionId] || {}), questionId: q.questionId, questionType: q.questionType, options: q.options, answer: res.answer}};
    await revealPracticeAnalysis();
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

const revealedAnswer = () => {
  const answer = currentAnswer.value?.answer;
  return answer && answer.result !== 3 ? answer : null;
};

const applyRevealedAnswer = () => {
  const revealed = revealedAnswer();
  const target = questionDetail.value;
  if (!revealed || !target.id) return false;
  if (revealed.correctAnswer) target.answer = revealed.correctAnswer;
  if (revealed.analysis) target.analysis = revealed.analysis;
  return true;
};

const revealPracticeAnalysis = async () => {
  if (activeExamMode.value === 1 && !finished.value) return;
  if (!answerRevealed.value || !questionDetail.value.id) return;
  applyRevealedAnswer();
  showAnswer.value = true;
  await handleShowAnalysis();
};

const handleShowAnswer = async () => {
  if (!showAnswer.value) {
    // 首次点击时加载答案数据
    if (!await loadAnswerData()) return;
  }
  showAnswer.value = !showAnswer.value;
};
const loadAnswerData = async () => {
  const target = questionDetail.value;
  if (applyRevealedAnswer() && target.answer) return true;
  if (!target.answer) {
    const res = await paperApi.getQuestionAnswer(target.id).catch(() => null);
    if (!res || target !== questionDetail.value) return false;
    target.answer = res.answer ? res.answer : "暂无参考答案，秋雨正在努力更新中....";
    target.analysis = "";
  }
  return true;
};

const handleShowAnalysis = async () => {
  activeTab.value = 'analysis';
  const target = questionDetail.value;
  if (applyRevealedAnswer() && target.analysis) return;
  if (!target.analysis) {
    const res = await paperApi.getQuestionAnalysis(target.id).catch(() => null);
    if (target !== questionDetail.value) return;
    target.analysis = res?.analysis ? res.analysis : "暂无解析内容，秋雨正在努力更新中....";
  }
}

const handleQuestionChange = (questionId) => {
  showAnswerSheetDrawer.value = false; // 切换题目时隐藏答题卡抽屉
  if (questionId === selectedQuestionId.value) return;
  // 更新路由参数，由下方的监听加载题目
  router.replace({name: 'paperDetail', params: {id: route.params.id, questionId: questionId}, query: route.query});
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
      await revealPracticeAnalysis();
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
.paper-card {
  background: #fff;
  border-radius: 10px;
  padding: 18px 20px 14px;
  box-shadow: 0 1px 4px rgba(0, 0, 0, 0.04);
}

.paper-head {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  gap: 12px;
}

.paper-head h3 {
  margin: 0;
  font-size: 20px;
  line-height: 1.4;
}

.fav {
  border: 0;
  background: none;
  color: #409eff;
  cursor: pointer;
  white-space: nowrap;
  padding: 4px 0;
}

.info-row {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 8px;
  margin-top: 12px;
  padding: 8px 10px;
  border-radius: 6px;
  background: #f4f8ff;
  color: #606266;
  font-size: 13px;
}

.info-row.second {
  margin-top: 8px;
  background: #f3faf4;
}

.info-label {
  color: #409eff;
}

.info-row em {
  font-style: normal;
  padding: 2px 8px;
  border-radius: 999px;
  background: #fff;
}

.stem {
  margin: 16px 0 8px;
}

.stem :deep(.md-editor) {
  background: transparent;
}

.answer-card {
  margin: 8px 0 4px;
}

.essay-actions {
  margin: 8px 0;
}

.answer-section {
  margin-top: 12px;
}

.tab-switch {
  margin-bottom: 12px;
  display: flex;
  gap: 8px;
}

.tab-item {
  cursor: pointer;
}

.helper {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 12px;
  margin: 16px 0 0;
  padding: 12px 14px;
  border-radius: 8px;
  background: #f5f8ff;
}

.helper-copy {
  display: flex;
  align-items: center;
  gap: 10px;
  min-width: 0;
}

.helper-icon {
  flex: 0 0 32px;
  height: 32px;
  border-radius: 8px;
  background: #ecf5ff;
  color: #409eff;
  font-size: 12px;
  font-weight: 700;
  display: flex;
  align-items: center;
  justify-content: center;
}

.helper p {
  margin: 4px 0 0;
  color: #909399;
  font-size: 12px;
}

.paper-foot {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 12px;
  margin-top: 14px;
}

.foot-tools, .foot-nav, .settings {
  display: flex;
  align-items: center;
  gap: 8px;
}

.settings {
  flex-direction: column;
  align-items: stretch;
}

.settings .el-button + .el-button, .foot-nav .el-button + .el-button {
  margin-left: 0;
}

.icon-btn {
  width: 28px;
  height: 28px;
  border: 1px solid #dcdfe6;
  border-radius: 50%;
  background: #fff;
  color: #909399;
  cursor: pointer;
}

.help-text {
  margin: 0;
  color: #606266;
  font-size: 13px;
  line-height: 1.6;
}

.bar-muted {
  color: #8492a6;
  margin-top: 12px;
}

.wx-placeholder p {
  margin: 0 0 8px;
  font-size: 14px;
}

.wx-placeholder img {
  width: 90%;
}

.answer-sheet {
  padding: 12px 4px 8px;
}

.sheet-head {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 12px;
}

.sheet-grid {
  display: grid;
  grid-template-columns: repeat(5, 1fr);
  gap: 8px;
}

.sheet-num {
  height: 34px;
  border: 1px solid #dcdfe6;
  border-radius: 4px;
  background: #fff;
  cursor: pointer;
}

.sheet-num.right, .sheet-num.done {
  background: #ecf5ff;
  border-color: #b3d8ff;
}

.sheet-num.wrong {
  background: #fef0f0;
  border-color: #fbc4c4;
}

.sheet-num.active {
  border-color: #409eff;
  color: #409eff;
  box-shadow: 0 0 0 1px #409eff inset;
}

.sheet-pager {
  display: flex;
  justify-content: center;
  align-items: center;
  gap: 10px;
  margin-top: 12px;
}

.sheet-pager button {
  border: 0;
  background: none;
  color: #409eff;
  cursor: pointer;
  font-size: 18px;
}

.sheet-pager button:disabled {
  color: #c0c4cc;
  cursor: default;
}

.mobile-answer-sheet-button {
  position: fixed;
  bottom: 80px;
  right: 10px;
  z-index: 1000;
  width: 50px;
  padding: 5px;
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

@media (max-width: 768px) {
  .paper-foot {
    padding-bottom: 44px;
  }
}
</style>