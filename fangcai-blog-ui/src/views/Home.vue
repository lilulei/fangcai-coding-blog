<template>
  <BasePage>
    <template v-slot:main-content>
      <nav class="home-entries" aria-label="快捷入口">
        <router-link v-for="entry in homeEntries" :key="entry.path" :to="entry.path" class="home-entry">
          <span class="home-entry-icon" :style="{color: entry.color, background: entry.bg}">
            <el-icon :size="22"><component :is="entry.icon"/></el-icon>
          </span>
          <strong class="home-entry-text">{{ entry.title }}</strong>
          <el-icon class="home-entry-arrow"><ArrowRight/></el-icon>
        </router-link>
      </nav>
      <div class="subject-filters" role="group" aria-label="考试科目">
        <el-button size="small" :type="examSubject ? '' : 'primary'" @click="changeSubject('')">全部</el-button>
        <el-button v-for="name in EXAM_SUBJECTS" :key="name" size="small" :type="examSubject === name ? 'primary' : ''"
                   @click="changeSubject(name)">{{ name }}</el-button>
      </div>
      <div  v-infinite-scroll="loadMoreArticles" :infinite-scroll-disabled="listScrollDisabled"
           infinite-scroll-distance="1">
        <el-row :gutter="20">
          <el-col v-for="article in articles" :key="article.id" class="home-el-col">
            <el-card class="list-card" shadow="hover" @click="viewArticle(article)">
              <h3 class="item-title">{{ article.title }}</h3>
              <p class="item-summary">{{ article.summary }}</p>
              <ListMeta :time="article.createTime" :views="article.readCt" :comments="article.commentCount"/>
            </el-card>
          </el-col>
        </el-row>
        <p class="layout-container" v-if="loading">加载中，请不要着急哟！</p>
        <p class="layout-container flashing-text" v-if="noMore">
          作者还在努力更新中！记得关注微信公众号，接收实时的更新推送！</p>
      </div>
    </template>
  </BasePage>
</template>

<script setup>
import ListMeta from "@/components/vue/ListMeta.vue";
import {fillCommentCounts} from "@/api/communityApi.js";
import {onMounted, ref} from 'vue'
import {useRouter} from 'vue-router'
import {ElMessage} from "element-plus";
import articleApi from "@/api/articleApi.js";
import {homeEntries} from "@/router/navigation.js";
import {EXAM_SUBJECTS} from "@/constants/examSubjects.js";

const router = useRouter()
// 定义响应式数据
const articles = ref([
  {
    id: null,
    courseId: null,
    title: "",
    createTime: "",
    readCt: 100
  }
]);

const loading = ref(false);  // 标记是否正在加载
const noMore = ref(false);
const isInitArticleList = ref(false);
const listScrollDisabled = ref(false);  // 标记是否禁用滚动加载
const currentPage = ref(1);  // 当前加载的页码
const pageSize = 20;  // 每页加载的文章数量
const examSubject = ref('')

onMounted(async () => {
      await loadMoreArticles()
    }
)

const changeSubject = async (name) => {
  examSubject.value = name
  currentPage.value = 1
  noMore.value = false
  listScrollDisabled.value = false
  isInitArticleList.value = false
  await loadMoreArticles()
}

// 加载更多文章的函数
async function loadMoreArticles() {
  if (!isInitArticleList.value) {
    articles.value = []
  }
  // 如果加载被禁用或已经在加载中，直接返回
  if (listScrollDisabled.value || loading.value) return;
  loading.value = true;  // 设置加载状态为true
  try {
    const pagePublicArticle = await articleApi.pagePublicArticle({
      page: currentPage.value,
      pageSize: pageSize,
      examSubject: examSubject.value || undefined,
    });
    noMore.value = true;
    if (pagePublicArticle && pagePublicArticle.records.length > 0) {
      await fillCommentCounts('articles', pagePublicArticle.records);
      articles.value.push(...pagePublicArticle.records);  // 将新加载的文章添加到文章列表中
      noMore.value = pagePublicArticle.total <= currentPage.value * pageSize;
      currentPage.value += 1;  // 页码递增，准备加载下一页
    }
    // 如果没有更多文章了，禁用滚动加载
    if (noMore.value) {
      listScrollDisabled.value = true;
    }
  } catch (e) {
    ElMessage.error("文章列表加载失败，请刷新后再试！");
    listScrollDisabled.value = true;
    noMore.value = true;
  } finally {
    isInitArticleList.value = true;
    loading.value = false;  // 不管成功还是失败，最后都设置加载状态为false
  }
}


const viewArticle = (article) => {
  // 使用 vue-router 跳转到文章详情页
  if (article.courseId) {
    router.push({name: 'course', params: {id: article.courseId, articleId: article.id}})
  } else {
    router.push({name: 'article', params: {id: article.id}})
  }
}


</script>

<style scoped>
.subject-filters {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  margin: 0 0 14px;
}
.home-entries {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 14px;
  margin: 10px 0 16px;
}

.home-entry {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 22px 18px;
  background: #fff;
  border: 1px solid var(--el-border-color-light);
  border-radius: 10px;
  color: #303133;
  text-decoration: none;
  transition: box-shadow .2s, border-color .2s;
}

.home-entry:hover,
.home-entry:focus-visible {
  border-color: #ff8721;
  box-shadow: 0 2px 12px rgba(0, 0, 0, .1);
}

.home-entry:hover strong {
  color: #ff8721;
}

.home-entry-icon {
  display: flex;
  flex-shrink: 0;
  align-items: center;
  justify-content: center;
  width: 42px;
  height: 42px;
  border-radius: 10px;
}

.home-entry-text {
  flex: 1;
  min-width: 0;
  font-size: 15px;
}

.home-entry-arrow {
  color: #c0c4cc;
}

@media (max-width: 900px) {
  .home-entries {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }
}

@media (max-width: 768px) {
  .home-entries {
    gap: 8px;
    margin: 10px 8px;
  }

  .home-entry {
    gap: 8px;
    padding: 12px 10px;
  }

  .home-entry-icon {
    width: 34px;
    height: 34px;
  }
}
</style>
