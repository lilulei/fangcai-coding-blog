<template>
  <AdminBasePage>
    <template v-slot:main-content>
      <!-- 顶部工具栏 -->
      <div class="toolbar">
        <div class="filter-group">
        <el-input
            style="width: 300px"
            size="large"
            v-model="articleQueryReq.title"
            clearable
            placeholder="根据标题搜索"
            :prefix-icon="Search"
        />
        <el-select v-model="articleQueryReq.limitType" placeholder="限制类型" clearable  style="width: 120px">
          <el-option label="不限制" :value="0" />
          <el-option label="需登录" :value="1" />
          <el-option label="需VIP" :value="2" />
        </el-select>
        <el-select v-model="articleQueryReq.examSubject" placeholder="考试科目" clearable style="width: 180px">
          <el-option v-for="name in EXAM_SUBJECTS" :key="name" :label="name" :value="name"/>
        </el-select>
        <el-select v-model="articleQueryReq.status" placeholder="发布状态" clearable  style="width: 120px">
          <el-option label="未发布" :value="0" />
          <el-option label="已发布" :value="1" />
        </el-select>
        <el-select v-model="articleQueryReq.orderField" placeholder="排序字段" style="width: 120px">
          <el-option label="顺序号" :value="0" />
          <el-option label="阅读数" :value="1" />
          <el-option label="创建时间" :value="2" />
        </el-select>
        <el-select v-model="articleQueryReq.isAsc" placeholder="排序方式" style="width: 120px">
          <el-option label="升序" :value="true" />
          <el-option label="降序" :value="false" />
        </el-select>
          <el-button type="primary" icon="Search" @click="loadArticles(1)">搜索</el-button>
          <el-button type="warning" @click="resetSearch">重置</el-button>
      </div>
        <div class="button-group">
          <el-tooltip
              class="box-item"
              effect="light"
              content="基于当前的顺序，重新生成间隔为9的顺序号！"
              placement="left-end"
          >
            <el-button type="success" icon="Sort" @click="initOrderNum">重排序</el-button>
          </el-tooltip>
          <el-button type="primary" icon="Plus" @click="editArticle(null)">新增文章</el-button>
        </div>
      </div>

      <el-table :header-row-style="headerRowStyle"
                :row-style="rowStyle"
                :data="articles"
                style="width: 100%"
                :border="true"
                size="large">
        <el-table-column fixed align="center" prop="title" label="文章标题" width="450">
          <template #default="scope">
            <el-link type="primary" :underline="false" @click="viewArticle(scope.row.id)" target="_blank">
              {{ scope.row.title }}
            </el-link>
          </template>
        </el-table-column>
        <el-table-column align="center" label="考试科目" width="150">
          <template #default="scope">{{ scope.row.examSubject || '未归属' }}</template>
        </el-table-column>
        <el-table-column align="center" prop="id" label="主键" width="80"/>
        <el-table-column align="center" prop="readCt" label="阅读数" width="80"/>
        <el-table-column align="center" prop="createTime" label="创建时间"/>
        <el-table-column align="center" prop="orderNum" label="顺序号" width="80"/>
        <el-table-column align="center" label="限制类型" width="100">
          <template #default="scope">
            <el-tag :type="scope.row.limitType === 0 ? 'success' : scope.row.limitType === 1 ? 'warning' : 'danger'">
              {{ scope.row.limitType === 0 ? '不限制' : scope.row.limitType === 1 ? '需登录' : '需VIP' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column align="center" prop="readLimitRatio" label="免限制比例 %" width="80"/>
        <el-table-column align="center" label="发布状态" width="100">
          <template #default="scope">
            <el-switch
                v-model="scope.row.status"
                :active-value="1"
                :inactive-value="0"
                :active-action-icon="View"
                :inactive-action-icon="Hide"
                @change="uptArticleStatus(scope.row.id, scope.row.status)"
            />
          </template>
        </el-table-column>
        <el-table-column align="center" fixed="right" label="操作" min-width="120">
          <template #default="scope">
            <el-button link type="primary" data-test="article-edit" @click="editArticle(scope.row.id)">编辑</el-button>
            <el-button link type="danger" @click="deleteArticle(scope.row.id)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>
      <el-pagination
          class="pagination-right"
          @current-change="loadArticles"
          @size-change="changeArticlePageSize"
          size="large"
          :current-page="articleQueryReq.page"
          :page-size="articleQueryReq.pageSize"
          :page-sizes="[10, 20, 50]"
          layout="total, sizes, prev, pager, next"
          :total="totalArticles"
      />
    </template>
  </AdminBasePage>
</template>

<script setup>
import {onMounted, ref} from 'vue';
import {useRouter} from 'vue-router';
import {ElMessage, ElMessageBox} from "element-plus";
import {Hide, Search, View} from "@element-plus/icons-vue";
import articleApi from "@/api/articleApi.js";
import {EXAM_SUBJECTS} from "@/constants/examSubjects.js";



const totalArticles = ref(0);

const blankArticleQuery = () => ({
  page: 1,
  pageSize: 10,
  title: '',
  examSubject: '',
  limitType: null,
  status: null,
  orderField: 0,
  isAsc: true
});

const articleQueryReq = ref(blankArticleQuery());

const router = useRouter();
const articles = ref([]);

// 加载文章数据。后端页码从 1 开始，字段名是 page。
const loadArticles = async (page = 1) => {
  articleQueryReq.value.page = page;
  const pagePublicArticle = await articleApi.pageArticle({
    ...articleQueryReq.value,
    title: (articleQueryReq.value.title || '').trim(),
    examSubject: articleQueryReq.value.examSubject || undefined,
  });
  articles.value = [];
  totalArticles.value = pagePublicArticle?.total || 0;
  if (pagePublicArticle && pagePublicArticle.records && pagePublicArticle.records.length > 0) {
    articles.value.push(...pagePublicArticle.records);
  }
}

const changeArticlePageSize = (pageSize) => {
  articleQueryReq.value.pageSize = pageSize;
  loadArticles(1);
}

const resetSearch = () => {
  articleQueryReq.value = blankArticleQuery();
  loadArticles(1);
};
const viewArticle = (id) => {
  // 使用 vue-router 生成url，在新标签页打开文章详情页
  const routeUrl = router.resolve({name: 'article', params: {id}}).href;
  window.open(routeUrl, '_blank');
}


const editArticle = (id) => {
  const query = id ? {id} : {};
  const routeUrl = router.resolve({name: 'editArticle', query}).href;
  window.open(routeUrl, '_blank');
}

const uptArticleStatus = async (id, status) => {
  await articleApi.uptArticleStatus(id, status);
  ElMessage.success('发布状态更新成功！');
}

const initOrderNum = async () => {
  await articleApi.initArticleOrderNum();
  ElMessage.success('顺序号已按当前排序重新生成！');
  await loadArticles();
}

// 删除文章
const deleteArticle = async (id) => {
  ElMessageBox.confirm(
      '确定要删除该文章吗？',
      '删除确认',
      {
        confirmButtonText: '删除',
        cancelButtonText: '取消',
        type: 'warning',
        center: true,
      }
  ).then(() => {
    // 用户确认删除，调用 API 删除文章
    articleApi.deleteArticle(id).then((isSuccess) => {
      if (isSuccess) {
        ElMessage({
          type: 'success',
          message: '文章删除成功!',
        });
        loadArticles();
      } else {
        ElMessage({
          type: 'error',
          message: '文章删除失败!',
        });
      }
    })
  })
}

onMounted(() => {
  loadArticles();
});


const headerRowStyle = {
  color: '#606266', // 设置表头文字颜色
  fontWeight: 'bold' // 设置表头文字加粗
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

.filter-group {
  display: flex;
  gap: 10px;
  align-items: center;
}

.button-group {
  margin-left: auto; /* 将按钮推到最右侧 */
  display: flex;
  gap: 10px; /* 按钮之间的间距 */
}

.pagination-right {
  display: flex;
  justify-content: flex-end; /* 右对齐 */
  width: 100%; /* 确保占满宽度 */
  background-color: white;
}

</style>
