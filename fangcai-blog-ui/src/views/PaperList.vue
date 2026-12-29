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
      <div v-else v-loading="loading" class="paper-main">
      <!-- 科目切换、考试倒计时与练习入口 -->
      <section class="practice-board">
        <div class="board-top">
          <div>
            <h2 class="board-title">{{ activeCate?.name || '软考真题' }}</h2>
            <div class="countdown" data-test="countdown">
              <template v-if="activeCate?.examDaysLeft > 0">
                距离考试还有 <strong>{{ activeCate.examDaysLeft }}</strong> 天
                <span class="countdown-date">（{{ activeCate.examDate }}）</span>
              </template>
              <template v-else>{{ countdownText(activeCate?.examDaysLeft) }}</template>
            </div>
          </div>
          <div v-if="allPaperList.length" class="category-nav" role="group" aria-label="科目切换">
            <span class="category-label">科目</span>
            <el-button
                v-for="cate in allPaperList"
                :key="cate.cateId"
                :class="{ 'active-btn': activeCategory === cate.cateId }"
                :aria-pressed="activeCategory === cate.cateId"
                @click="changeCategory(cate.cateId)"
            >
              {{ cate.cateName }}
            </el-button>
          </div>
        </div>
        <div class="entries">
          <router-link v-for="e in entries" :key="e.path" :to="e.plain ? e.path : withCate(e.path, activeCategory)" class="entry">
            <el-icon :size="24"><component :is="e.icon"/></el-icon>
            <span class="entry-text">
              <b>{{ e.title }}</b>
              <small>{{ e.desc }}</small>
            </span>
          </router-link>
        </div>
      </section>

      <el-empty v-if="!loading && !allPaperList.length" description="暂时没有发布的试卷"/>

      <!-- 试卷列表 -->
      <el-row :gutter="16" v-for="paperRes in filteredPaperList" :key="paperRes.cateId">
        <el-col
            v-for="paperDetail in paperRes.paperList"
            :key="paperDetail.id"
            :xs="24"
            :sm="12"
            :md="8"
            :lg="6"
        >
          <el-card class="card-content" shadow="hover">
            <div class="card-main" @click="goToPractice(paperDetail)">
              <h4 class="site-name">{{ paperDetail.name }}</h4>
              <div class="meta-info">
                <span class="category-tag">{{ paperRes.cateName }}</span>
                <span class="update-time">更新于：{{ formatDate(paperDetail.updateTime) }}</span>
              </div>

              <div class="footer-info">
                <span class="visit-count">{{ paperDetail.questionTotal || 0 }} 题 · 访问数: {{ paperDetail.readCt }}</span>
                <el-button
                    type="primary"
                    size="small"
                    class="action-btn"
                    text
                    @click.stop="goToPractice(paperDetail)"
                >
                  去刷题
                </el-button>
              </div>
            </div>
          </el-card>
        </el-col>
      </el-row>
      </div>
    </template>
    <template v-slot:right-top-sidebar-dynamic>
      <slot name="right-sidebar-dynamic">
        <!-- 第一板块：固定内容 -->
        <div class="advertising-class">
          <h4 class="">扫码即可联系方才</h4>
          <img src="https://fangcaicoding.cn/oss/fc_private.jpg" alt="QR Code"  class="qr-code"
               style="border-radius: 5px"/>
        </div>
      </slot>
    </template>
    <template v-slot:right-sidebar-dynamic>
      <slot name="right-sidebar-dynamic">
        <!-- 第一板块：固定内容 -->
        <div class="advertising-class">
          <h4 class="flashing-text">助你一次性拿下架构</h4>
          <img src="https://fangcaicoding.cn/oss/rk-v.jpg" alt="QR Code" @click="commonApi.clickToRk()" class="qr-code"
               style="border-radius: 5px"/>
          <p>方才的微信号：fangcaicoding</p>
        </div>
      </slot>
    </template>
  </BasePage>
</template>

<script setup>
import {computed, onMounted, ref, watch} from "vue";
import {useRoute} from "vue-router";
import practiceApi from "@/api/practiceApi.js";
import router from "@/router/index.js";
import commonApi from "@/api/commonApi.js";
import {userContextStore} from "@/stores/UserContextStore.js";
import {accuracy, countdownText, withCate} from "@/views/practice/usePractice.js";

const route = useRoute();
const userStore = userContextStore();
const allPaperList = ref([])
const cateList = ref([])
const activeCategory = ref(null); // 当前选中的科目ID
const loading = ref(true);
const loadError = ref('');
const stats = ref(null);

const activeCate = computed(() => cateList.value.find(c => c.id === activeCategory.value));

const entries = computed(() => [
  {path: '/daily-practice', title: '每日一练', icon: 'Calendar', desc: '每天练 5 道选择题'},
  {path: '/error-questions', title: '错题记录', icon: 'Warning',
    desc: stats.value ? `${stats.value.pendingErrors} 道待复习` : '登录后查看错题'},
  {path: '/paper/records', title: '刷题记录', icon: 'Tickets',
    desc: stats.value ? `已练 ${stats.value.recordCount} 次 · 正确率 ${accuracy(stats.value)}` : '登录后回看记录'},
  {path: '/thesis', title: '论文练习', icon: 'EditPen', desc: '整理项目、写论文并提交批阅', plain: true},
]);

// 获取所有试卷数据
const listPublicAll = async () => {
  loading.value = true;
  loadError.value = '';
  try {
    const [papers, cates] = await Promise.all([practiceApi.papers(), practiceApi.cates()]);
    allPaperList.value = papers;
    cateList.value = cates;
    const wanted = Number(route.query.cateId);
    activeCategory.value = (papers.find(p => p.cateId === wanted) || papers[0])?.cateId ?? null;
  } catch (e) {
    loadError.value = e?.message || '加载失败，请稍后重试';
  } finally {
    loading.value = false;
  }
};

// 点击试卷
const goToPractice = (paperDetail) => {
  // 生成完整路由地址
  const routeData = router.resolve({
    name: 'paperDetail',
    params: {id: paperDetail.id}
  });

  // 新标签页打开
  window.open(routeData.href, '_blank');
};

// 切换科目
const changeCategory = (cateId) => {
  activeCategory.value = cateId;
  router.replace(withCate('/papers', cateId));
};

// 格式化日期
const formatDate = (dateStr) => {
  const date = new Date(dateStr);
  return date.toLocaleString();
};

// 根据当前选中的分类ID过滤试卷列表
const filteredPaperList = computed(() => {
  return allPaperList.value.filter((item) => item.cateId === activeCategory.value);
});

watch(() => [userStore.userContext.id, activeCategory.value], async ([uid, cateId]) => {
  stats.value = null;
  if (!uid) return;
  const res = await practiceApi.stats(cateId ?? undefined).catch(() => null);
  if (uid === userStore.userContext.id && cateId === activeCategory.value) stats.value = res;
}, {immediate: true});

onMounted(listPublicAll);
</script>

<style scoped>
.paper-main {
  min-height: 240px;
}

.practice-board {
  margin-bottom: 20px;
  padding: 20px;
  background: #fff;
  border-radius: 10px;
  box-shadow: 0 0 10px rgba(0, 0, 0, 0.08);
}

.board-top {
  display: flex;
  flex-wrap: wrap;
  justify-content: space-between;
  align-items: flex-start;
  gap: 14px;
  margin-bottom: 18px;
}

.board-title {
  margin: 0 0 6px;
  font-size: 20px;
  color: #303133;
}

.countdown {
  color: #606266;
  font-size: 14px;
}

.countdown strong {
  color: #f07c16;
  font-size: 28px;
  margin: 0 4px;
}

.countdown-date {
  color: #909399;
}

/* 分类导航样式 */
.category-nav {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 8px;
}

.category-nav .el-button + .el-button {
  margin-left: 0;
}

.category-label {
  color: #909399;
  font-size: 14px;
}

.entries {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  gap: 12px;
}

.entry {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 14px 16px;
  border-radius: 8px;
  background: #f5f8fc;
  color: #409eff;
  text-decoration: none;
  transition: background .2s;
}

.entry:hover {
  background: #e8f1fd;
}

.entry-text {
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.entry-text b {
  color: #303133;
}

.entry-text small {
  color: #8492a6;
  font-size: 12px;
}


.active-btn {
  background-color: #409eff !important;
  color: white !important;
}


.site-info h4 {
  font-size: 16px;
}


.site-info a {
  text-decoration: none;
}


.site-name {
  flex: 1;
  margin: 0;
  font-size: 16px;
  color: #333;
  line-height: 1.4;
  overflow: hidden;
  display: -webkit-box;
  -webkit-box-orient: vertical;
  -webkit-line-clamp: 2;
}

.card-content {
  cursor: pointer;
  transition: transform 0.3s;
  border-radius: 10px;
  box-shadow: 0 0 10px rgba(0, 0, 0, 0.1);
  min-height: 120px;
  margin-bottom: 16px;


  &:hover {
    transform: translateY(-8px);
  }

  .card-main {
    display: flex;
    flex-direction: column;
    height: 120px;
  }

  .meta-info {
    display: flex;
    flex-direction: column;
    font-size: 12px;

    .category-tag {
      background: #f0f2f5;
      color: #666;
      border-radius: 4px;
      align-self: flex-start;
    }

    .update-time {
      padding-top: 10px;
      color: #999;
    }
  }


  .footer-info {
    display: flex;
    justify-content: space-between;
    align-items: flex-end;
    margin-top: auto;
    padding-top: 8px;


    .visit-count {
      font-size: 12px;
      color: #999;
    }

    .action-btn {
      padding: 6px 5px;
      position: relative;
      top: 5px;
    }
  }
}
</style>