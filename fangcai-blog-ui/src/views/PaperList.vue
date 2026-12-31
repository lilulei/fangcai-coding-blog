<template>
  <BasePage :showRightSidebar="true">
    <template v-slot:main-content>
      <el-card v-if="loadError" shadow="never">
        <el-result icon="warning" title="加载失败" :sub-title="loadError">
          <template #extra>
            <el-button type="primary" @click="listPublicAll">重试</el-button>
          </template>
        </el-result>
      </el-card>
      <div v-else v-loading="loading" class="paper-main ua-theme">
        <!-- 科目切换与考试倒计时 -->
        <div v-if="allPaperList.length" class="ua-top">
          <div class="subjects" role="group" aria-label="科目切换">
            <button v-for="cate in allPaperList" :key="cate.cateId" type="button"
                    :class="['subject-btn', {active: activeCategory === cate.cateId}]"
                    :aria-pressed="activeCategory === cate.cateId"
                    :title="cate.cateName"
                    @click="changeCategory(cate.cateId)">{{ cate.cateName }}</button>
          </div>
          <span v-if="hasExam" class="ua-pill" data-test="countdown" :title="`考试日期：${activeCate.examDate}`">
            <template v-if="activeCate.examDaysLeft > 0">距离考试仅<b>{{ activeCate.examDaysLeft }}</b>天</template>
            <template v-else>{{ countdownText(activeCate.examDaysLeft) }}</template>
          </span>
        </div>

        <nav class="ua-tiles" aria-label="练习入口">
          <router-link v-for="e in entries" :key="e.path" :to="withCate(e.path, activeCategory)" :class="['ua-tile', e.tone]">
            <b>{{ e.title }}</b>
            <small>{{ e.desc }}</small>
          </router-link>
        </nav>

        <el-empty v-if="!loading && !allPaperList.length" :description="emptyHint">
          <el-button v-if="!userStore.isLogin()" type="primary" @click="userStore.openLoginDialog()">登录</el-button>
        </el-empty>
        <template v-else-if="allPaperList.length">
          <div class="ua-filters types" role="group" aria-label="试卷类型">
            <el-button v-for="(name, k) in PAPER_TYPES" :key="k" :type="paperType === Number(k) ? 'primary' : ''"
                       :aria-pressed="paperType === Number(k)" @click="changeType(Number(k))">{{ name }}</el-button>
          </div>

          <div v-if="!papers.length" class="ua-empty" data-test="papers-empty">
            <el-icon :size="28"><Document/></el-icon>
            <p>暂无{{ PAPER_TYPES[paperType] }}试卷</p>
            <small>可以切换其他类型或科目看看</small>
          </div>
          <div v-else class="ua-grid">
            <!-- cards -->
            <a v-for="p in papers" :key="p.id" href="#" class="ua-card" data-test="paper-card"
               @click.prevent="openPaper(p)">
              <h4 class="site-name" :title="p.name">{{ p.name }}</h4>
              <div class="line">
                <span class="category-tag">{{ PAPER_TYPES[typeOf(p)] }}</span>
                <span>题目数：{{ p.questionTotal || 0 }}</span>
              </div>
              <div class="line">更新于：{{ (p.updateTime || '').slice(0, 10) }}</div>
              <div class="line foot">
                <span>访问数：{{ p.readCt || 0 }}</span>
                <b v-if="active[p.id]" class="resume" :title="`已答 ${active[p.id].answeredCount} / ${active[p.id].totalCount}`">继续刷题</b>
                <b v-else class="start">开始刷题</b>
              </div>
            </a>
          </div>
        </template>
      </div>
      <el-dialog v-model="modeVisible" title="选择刷题模式" width="min(420px, 92vw)" align-center>
        <button type="button" :class="['mode', {on: examMode === 0}]" @click="examMode = 0">
          <span class="mode-icon" aria-hidden="true"><svg viewBox="0 0 24 24" width="22" height="22"><path fill="currentColor" d="M5 5h6v6H5V5zm8 0h6v6h-6V5zM5 13h6v6H5v-6zm8 0h6v6h-6v-6z"/></svg></span>
          <span>
            <b>练习模式</b>
            <small>适合学习，答完一题立即给出答案</small>
          </span>
          <i v-if="examMode === 0" class="mode-check">✓</i>
        </button>
        <button type="button" :class="['mode', {on: examMode === 1}]" @click="examMode = 1">
          <span class="mode-icon" aria-hidden="true"><svg viewBox="0 0 24 24" width="22" height="22"><path fill="currentColor" d="M7 3h7l5 5v13H7V3zm7 1.5V9h4.5L14 4.5zM9 12h8v1.5H9V12zm0 3.5h8V17H9v-1.5z"/></svg></span>
          <span>
            <b>考试模式</b>
            <small>适合自测，交卷后才查看分数和答案</small>
          </span>
          <i v-if="examMode === 1" class="mode-check">✓</i>
        </button>
        <template #footer>
          <div class="mode-foot"><el-button type="primary" @click="startPaper">开始</el-button></div>
        </template>
      </el-dialog>
    </template>
  </BasePage>
</template>

<script setup>
import {computed, onBeforeUnmount, onMounted, ref, watch} from "vue";
import {useRoute} from "vue-router";
import practiceApi from "@/api/practiceApi.js";
import router from "@/router/index.js";
import {userContextStore} from "@/stores/UserContextStore.js";
import {accuracy, countdownText, PAPER_TYPES, withCate} from "@/views/practice/usePractice.js";
import "@/components/css/ui-align.css";

const route = useRoute();
const userStore = userContextStore();
const allPaperList = ref([])
const cateList = ref([])
const activeCategory = ref(null); // 当前选中的科目ID
const paperType = ref(1);
const loading = ref(true);
const loadError = ref('');
const stats = ref(null);
const active = ref({});
const modeVisible = ref(false);
const examMode = ref(0);
const pendingPaper = ref(null);

const typeOf = (p) => PAPER_TYPES[p.paperType] ? p.paperType : 1;
const emptyHint = computed(() => userStore.isLogin()
    ? '当前账号还没有开通训练营。真题页只显示已开通的科目。'
    : '登录后，这里只显示已开通训练营对应的科目。');
const activeCate = computed(() => cateList.value.find(c => c.id === activeCategory.value));
const hasExam = computed(() => activeCate.value?.examDaysLeft !== null && activeCate.value?.examDaysLeft !== undefined);
const catePapers = computed(() => allPaperList.value.find(i => i.cateId === activeCategory.value)?.paperList || []);
const papers = computed(() => catePapers.value.filter(p => typeOf(p) === paperType.value));

const entries = computed(() => [
  {path: '/daily-practice', title: '每日一练', tone: 'ua-orange', desc: '每天练 5 道选择题，积少成多'},
  {path: '/error-questions', title: '错题记录', tone: 'ua-purple',
    desc: stats.value ? `${stats.value.pendingErrors} 道错题待复习` : '登录后查看错题记录'},
  {path: '/paper/records', title: '刷题记录', tone: 'ua-green',
    desc: stats.value ? `已练 ${stats.value.recordCount} 次 · 正确率 ${accuracy(stats.value)}` : '登录后查看刷题历史'},
]);

/** 默认展示第一个有试卷的类型 */
const defaultType = () => Object.keys(PAPER_TYPES).map(Number).find(t => catePapers.value.some(p => typeOf(p) === t)) || 1;

const listPublicAll = async () => {
  loading.value = true;
  loadError.value = '';
  try {
    const [list, cates] = await Promise.all([practiceApi.papers(), practiceApi.cates()]);
    allPaperList.value = list;
    cateList.value = cates;
    const wanted = Number(route.query.cateId);
    activeCategory.value = (list.find(p => p.cateId === wanted) || list[0])?.cateId ?? null;
    const type = Number(route.query.type);
    paperType.value = PAPER_TYPES[type] ? type : defaultType();
  } catch (e) {
    loadError.value = e?.message || '加载失败，请稍后重试';
  } finally {
    loading.value = false;
  }
};

// 继续刷题时直接打开第一道未作答的题
const paperQuery = (p, mode) => ({
  name: 'paperDetail',
  params: {id: p.id, questionId: active.value[p.id]?.nextQuestionId || undefined},
  query: {examMode: mode},
});
const openPaper = (p) => {
  if (active.value[p.id]) {
    router.push(paperQuery(p, 0));
    return;
  }
  if (!userStore.isLogin()) {
    userStore.openLoginDialog();
    return;
  }
  pendingPaper.value = p;
  examMode.value = 0;
  modeVisible.value = true;
};
const startPaper = () => {
  if (!pendingPaper.value) return;
  modeVisible.value = false;
  router.push(paperQuery(pendingPaper.value, examMode.value));
};

const syncQuery = () => router.replace({path: '/papers', query: {cateId: activeCategory.value, type: paperType.value}});
const changeCategory = (cateId) => {
  activeCategory.value = cateId;
  paperType.value = defaultType();
  syncQuery();
};
const changeType = (type) => {
  paperType.value = type;
  syncQuery();
};

let seq = 0;
const loadMine = async () => {
  const current = ++seq;
  if (!userStore.userContext.id) return;
  const [s, list] = await Promise.all([
    practiceApi.stats(activeCategory.value ?? undefined).catch(() => null),
    practiceApi.activePapers().catch(() => []),
  ]);
  if (current !== seq) return;
  stats.value = s;
  active.value = Object.fromEntries((list || []).map(a => [a.paperId, a]));
};
watch(() => userStore.userContext.id, () => {
  listPublicAll();
});
watch(() => [userStore.userContext.id, activeCategory.value], () => {
  stats.value = null;
  active.value = {};
  loadMine();
}, {immediate: true});

// 试卷在新标签页打开，回到列表时刷新进度
const onVisible = () => document.visibilityState === 'visible' && loadMine();
onMounted(() => {
  listPublicAll();
  document.addEventListener('visibilitychange', onVisible);
});
onBeforeUnmount(() => document.removeEventListener('visibilitychange', onVisible));
</script>

<style scoped>
.paper-main {
  min-height: 240px;
  padding: 10px 0 32px;
}

.paper-main .ua-top {
  gap: 10px;
}

.subjects {
  display: inline-flex;
  align-items: stretch;
  border: 1px solid #dcdfe6;
  border-radius: 6px;
  background: #fff;
  box-shadow: 0 1px 2px rgba(0, 0, 0, .03);
  overflow: hidden;
}

.subject-btn {
  height: 30px;
  padding: 0 14px;
  border: 0;
  background: #fff;
  color: #606266;
  font: inherit;
  font-size: 13px;
  line-height: 30px;
  white-space: nowrap;
  cursor: pointer;
  transition: background-color .2s, color .2s;
}

.subject-btn + .subject-btn {
  border-left: 1px solid #e4e7ed;
}

.subject-btn:hover:not(.active) {
  background: #f5f7fa;
  color: #303133;
}

.subject-btn.active {
  background: #409eff;
  color: #fff;
  font-weight: 500;
}

.subject-btn:focus-visible {
  outline: 2px solid #79bbff;
  outline-offset: -2px;
}
.mode {
  display: flex;
  align-items: center;
  gap: 12px;
  width: 100%;
  margin-bottom: 10px;
  padding: 12px;
  border: 1px solid #e4e7ed;
  border-radius: 8px;
  background: #fff;
  text-align: left;
  cursor: pointer;
}
.mode > span:not(.mode-icon) { display: flex; flex-direction: column; gap: 4px; flex: 1; }
.mode.on { border-color: #409eff; background: #f5faff; }
.mode small { color: #909399; }
.mode-icon {
  display: inline-flex !important;
  width: 44px;
  height: 44px;
  align-items: center;
  justify-content: center;
  border-radius: 8px;
  background: #ecf5ff;
  color: #409eff;
  font-weight: 700;
}
.mode-check { width: 18px; height: 18px; border-radius: 50%; background: #409eff; color: #fff; font-style: normal; font-size: 12px; line-height: 18px; text-align: center; }
.mode-foot { text-align: center; }

.types {
  margin-bottom: 22px;
}

.site-name {
  margin: 0 0 18px;
  min-height: 22px;
  font-size: 16px;
  line-height: 1.4;
  color: #333;
  overflow: hidden;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
}

.line {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 6px;
  margin-bottom: 12px;
  font-size: 12px;
  color: #999;
  white-space: nowrap;
}

.foot {
  margin: auto 0 0;
  padding-top: 6px;
}

.category-tag {
  padding: 3px 6px;
  border-radius: 4px;
  background: #f0f2f5;
  color: #ff8721;
}

.start {
  color: #409eff;
}

.resume {
  color: #67c23a;
}

@media (max-width: 1220px) {
  .paper-main {
    padding-left: 12px;
    padding-right: 12px;
  }
}
</style>
