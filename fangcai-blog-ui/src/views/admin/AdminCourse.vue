<template>
  <AdminBasePage>
    <template v-slot:main-content>
      <div class="toolbar">
        <el-input
            style="width: 300px"
            size="large"
            v-model="courseSearchStr"
            clearable
            placeholder="根据名称搜索"
            :prefix-icon="Search"
            @input="loadCourses(1)"
        />
        <div class="button-group">
          <el-button type="primary" icon="Plus" data-test="course-add" @click="openEditor(null)">新增教程</el-button>
        </div>
      </div>

      <el-table :header-row-style="headerRowStyle"
                :row-style="rowStyle"
                :data="courses"
                style="width: 100%"
                :border="true"
                size="large">
        <el-table-column fixed align="center" prop="title" label="教程名称" width="350">
          <template #default="scope">
            <el-link type="primary" :underline="false" @click="viewCourse(scope.row.id)" target="_blank">
              {{ scope.row.title }}
            </el-link>
          </template>
        </el-table-column>
        <el-table-column align="center" prop="picture" label="封面" width="150">
          <template #default="scope">
            <el-image
                :src="pictureSrc(scope.row.picture)"
                alt="封面预览"
                class="cover-preview"
                fit="scale-down"
            />
          </template>
        </el-table-column>
        <el-table-column align="center" prop="id" label="主键" width="80"/>
        <el-table-column align="center" prop="readCt" label="阅读数" width="80"/>
        <el-table-column align="center" prop="createTime" label="创建时间"/>
        <el-table-column align="center" prop="orderNum" label="顺序号" width="80"/>
        <el-table-column align="center" label="发布状态" width="100">
          <template #default="scope">
            <el-switch
                v-model="scope.row.status"
                :active-value="1"
                :inactive-value="0"
                :active-action-icon="View"
                :inactive-action-icon="Hide"
                @change="uptStatus(scope.row)"
            />
          </template>
        </el-table-column>
        <el-table-column align="center" fixed="right" label="操作" min-width="130">
          <template #default="scope">
            <el-button link type="primary" data-test="course-edit" @click="openEditor(scope.row)">编辑</el-button>
            <el-button link type="danger" data-test="course-delete" @click="deleteCourse(scope.row.id)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>
      <el-pagination
          class="pagination-right"
          @current-change="loadCourses"
          @size-change="changeCoursePageSize"
          size="large"
          :current-page="currentPage"
          :page-size="pageSize"
          :page-sizes="[10, 20, 50]"
          layout="total, sizes, prev, pager, next"
          :total="totalArticles"
      />
    </template>
  </AdminBasePage>

  <el-drawer
      :title="course.id == null ? '新增教程' : '编辑教程'"
      :model-value="courseDrawerVisible"
      direction="rtl"
      :show-close="false"
      :destroy-on-close="true"
      data-test="course-editor"
      @close="closeEditor"
      size="72%">
    <el-form :model="course" ref="editForm" label-width="70px">
      <el-form-item v-if="course.id != null" label="主键">
        <el-input :model-value="String(course.id)" disabled data-test="course-id"/>
      </el-form-item>
      <el-form-item label="封面">
        <PictureUpload
            v-model="course.picture"
            preview-alt="封面预览"
            upload-test="course-picture-upload"
            input-test="course-picture-input"
            value-test="course-picture"
        />
      </el-form-item>
      <el-form-item label="教程名">
        <el-input v-model="course.title" data-test="course-title"></el-input>
      </el-form-item>
      <el-form-item label="视频地址">
        <el-input v-model="course.videoUrl"></el-input>
      </el-form-item>
      <el-form-item label="摘要">
        <el-input type="textarea" v-model="course.summary" :rows="4"></el-input>
      </el-form-item>
      <el-form-item label="状态">
        <el-select v-model="course.status" placeholder="请选择状态" data-test="course-status">
          <el-option label="未发布" :value="0"></el-option>
          <el-option label="已发布" :value="1"></el-option>
        </el-select>
      </el-form-item>
      <el-form-item label="顺序号">
        <el-input-number v-model="course.orderNum" :min="1" data-test="course-order"/>
      </el-form-item>
      <el-form-item v-if="course.id != null" label="创建时间">
        <el-date-picker v-model="course.createTime" type="datetime" disabled></el-date-picker>
      </el-form-item>
      <el-form-item label="阅读数">
        <el-input-number v-model="course.readCt" :min="0" data-test="course-read-ct"/>
      </el-form-item>
    </el-form>
    <div class="editor-actions">
      <el-button @click="closeEditor">取消</el-button>
      <el-button type="primary" data-test="course-save" @click="saveCourse">保存</el-button>
    </div>

    <div v-if="course.id != null" class="article-panel" data-test="course-articles">
      <div class="toolbar">
        <p>关联文章 {{ detailTotal }} 篇</p>
        <div class="button-group">
          <el-badge :value="selectedDataList.length" :show-zero="false" :max="999">
            <el-button type="danger" icon="delete" @click="delCourseArticle" :disabled="selectedDataList.length === 0">
              移除文章
            </el-button>
          </el-badge>
          <el-button type="primary" icon="Plus" data-test="course-add-article" @click="toAddCourseArticle">添加文章</el-button>
        </div>
      </div>
      <el-table
          :data="courseDetails"
          style="width: 100%"
          size="large"
          :border="true"
          @selection-change="handleSelectChange"
      >
        <el-table-column type="selection" width="55" align="center"/>
        <el-table-column fixed align="center" prop="articleTitle" label="文章标题" min-width="220">
          <template #default="scope">
            <el-link type="primary" :underline="false" @click="viewArticle(scope.row.articleId)" target="_blank">
              {{ scope.row.articleTitle }}
            </el-link>
          </template>
        </el-table-column>
        <el-table-column prop="articleId" label="文章ID" width="80" align="center"/>
        <el-table-column prop="articleAlias" label="文章别名" align="center">
          <template #default="scope">
            <el-input v-model="scope.row.articleAlias" placeholder="编辑别名" @change="editCourseArticle(scope.row)"/>
          </template>
        </el-table-column>
        <el-table-column prop="orderNum" label="顺序号" width="100" align="center">
          <template #default="scope">
            <el-input v-model="scope.row.orderNum" @change="editCourseArticle(scope.row)"/>
          </template>
        </el-table-column>
        <el-table-column prop="createTime" label="添加时间" width="180" align="center"/>
      </el-table>
    </div>
    <p v-else class="article-hint">保存教程后，可在这里关联文章。</p>
  </el-drawer>

  <el-drawer
      title="选择你需要添加到教程的文章列表"
      :model-value="addCourseArticleDrawerVisible"
      size="40%"
      :show-close="false"
      :destroy-on-close="true"
      @close="addCourseArticleDrawerVisible=false;selectedDataList=[]"
  >
    <div class="toolbar">
      <p>文章总数：{{ allArticles.length }}</p>
      <div class="button-group">
        <el-input
            style="width: 200px"
            size=""
            v-model="titleQueryStr"
            clearable
            placeholder="根据名称搜索"
            :prefix-icon="Search"
            @input="loadArticlesByQuery(titleQueryStr)"
        />
        <el-badge :value="selectedDataList.length" :show-zero="false">
          <el-button type="primary" data-test="course-confirm-articles" @click="addSelectedArticles" :disabled="selectedDataList.length ===0">确定添加
          </el-button>
        </el-badge>
        <el-button @click="addCourseArticleDrawerVisible = false">取消</el-button>
      </div>
    </div>
    <el-table
        :data="allArticles"
        style="width: 100%"
        size="large"
        :border="true"
        @selection-change="handleSelectChange"
    >
      <el-table-column type="selection" width="55" align="center"/>
      <el-table-column prop="id" label="文章ID" width="100" align="center"/>
      <el-table-column prop="title" label="标题" align="center"/>
      <el-table-column prop="status" label="发布状态" width="100" align="center">
        <template #default="scope">
          <el-tag v-if="scope.row.status === 1" type="success">已发布</el-tag>
          <el-tag v-else type="info">未发布</el-tag>
        </template>
      </el-table-column>
    </el-table>
  </el-drawer>
</template>

<script setup>
import {onMounted, ref} from 'vue';
import {useRouter} from 'vue-router';
import apiService from '@/api/apiService';
import {ElMessage, ElMessageBox} from "element-plus";
import {Hide, Search, View} from "@element-plus/icons-vue";
import articleApi from "@/api/articleApi.js";
import PictureUpload from "@/components/vue/PictureUpload.vue";
import {pictureSrc} from "@/api/communityApi.js";

const currentPage = ref(1);
const totalArticles = ref(0);
const pageSize = ref(10);
const courseSearchStr = ref('');

const router = useRouter();
const courses = ref([]);
const courseDrawerVisible = ref(false)
const blankCourse = () => ({
  id: null,
  title: '',
  picture: '',
  videoUrl: '',
  summary: '',
  status: 0,
  orderNum: 999,
  createTime: '',
  readCt: 0
})
const course = ref(blankCourse())
const courseDetails = ref([]);
const detailTotal = ref(0);

const loadCourses = async (page = 1) => {
  currentPage.value = page;
  const trimmedQuery = courseSearchStr.value.trim();
  const pageCourse = await apiService.pageCourse({
    page: currentPage.value,
    pageSize: pageSize.value,
    title: trimmedQuery
  });
  courses.value = [];
  totalArticles.value = pageCourse.total;
  courses.value.push(...pageCourse.records);
}
const changeCoursePageSize = (size) => {
  pageSize.value = size;
  loadCourses(1);
}

const viewCourse = (id) => {
  const routeUrl = router.resolve({name: 'course', params: {id: id}}).href;
  window.open(routeUrl, '_blank');
}

const closeEditor = () => {
  courseDrawerVisible.value = false
  course.value = blankCourse()
  courseDetails.value = []
  detailTotal.value = 0
  selectedDataList.value = []
}

const openEditor = async (row) => {
  selectedDataList.value = []
  if (!row) {
    course.value = blankCourse()
    courseDetails.value = []
    detailTotal.value = 0
    courseDrawerVisible.value = true
    return
  }
  const courseDetail = await apiService.getCourse(row.id)
  course.value = {...blankCourse(), ...courseDetail}
  courseDetails.value = courseDetail.details || []
  detailTotal.value = courseDetails.value.length
  courseDrawerVisible.value = true
}

const loadCourseArticles = async (courseId) => {
  const courseDetail = await apiService.getCourse(courseId)
  course.value = {...course.value, ...courseDetail}
  courseDetails.value = courseDetail.details || []
  detailTotal.value = courseDetails.value.length
}

const saveCourse = async () => {
  let courseId = 0;
  if (course.value.id == null) {
    courseId = await apiService.addCourse(course.value);
  } else {
    courseId = await apiService.editCourse(course.value);
  }
  if (courseId > 0) {
    ElMessage.success('教程保存成功！');
    await loadCourses(currentPage.value);
    await loadCourseArticles(courseId);
  }
}

const uptStatus = async (row) => {
  await apiService.editCourse(row);
  ElMessage.success('发布状态更新成功！');
}

const deleteCourse = async (id) => {
  ElMessageBox.confirm(
      '确定要删除该教程吗？',
      '删除确认',
      {
        confirmButtonText: '删除',
        cancelButtonText: '取消',
        type: 'warning',
        center: true,
      }
  ).then(() => {
    apiService.deleteCourse(id).then((isSuccess) => {
      if (isSuccess) {
        ElMessage({
          type: 'success',
          message: '教程删除成功!',
        });
        loadCourses();
      } else {
        ElMessage({
          type: 'error',
          message: '教程删除失败!',
        });
      }
    })
  })
}

const viewArticle = (id) => {
  const routeUrl = router.resolve({name: 'article', params: {id}}).href;
  window.open(routeUrl, '_blank');
}

const editCourseArticle = async (row) => {
  const courseDetailId = await apiService.editCourseDetail(row);
  if (courseDetailId > 0) {
    ElMessage.success('教程文章信息更新成功！');
  }
  await loadCourseArticles(row.courseId);
}

const delCourseArticle = async () => {
  ElMessageBox.confirm(
      '确定要移除所有选中的文章吗？',
      '移除确认',
      {
        confirmButtonText: '确认',
        cancelButtonText: '取消',
        type: 'warning',
        center: true,
      }
  ).then(() => {
    const delDetailIds = selectedDataList.value.map(courseDetail => courseDetail.id)
    apiService.delCourseDetail(delDetailIds).then((isSuccess) => {
      if (isSuccess) {
        ElMessage({
          type: 'success',
          message: '文章移除成功!',
        });
        loadCourseArticles(course.value.id);
      } else {
        ElMessage({
          type: 'error',
          message: '文章移除失败!',
        });
      }
    })
  })
}

const addCourseArticleDrawerVisible = ref(false);
const selectedDataList = ref([]);
const allArticles = ref([]);
const titleQueryStr = ref("")

const loadArticlesByQuery = async (titleQueryStr) => {
  allArticles.value = [];
  const pagePublicArticle = await articleApi.pageArticle({
    title: titleQueryStr,
    page: 1,
    pageSize: 1000,
    excludeCourseId: course.value.id,
  });
  allArticles.value.push(...pagePublicArticle.records);
};

const handleSelectChange = (selected) => {
  selectedDataList.value = selected;
};

const addSelectedArticles = async () => {
  try {
    let addCourseDetails = [];
    selectedDataList.value.forEach(article => {
      addCourseDetails.push({
        courseId: course.value.id,
        articleId: article.id,
        articleAlias: article.title,
        orderNum: 999
      });
    });
    await apiService.addCourseDetail(addCourseDetails);
    await loadCourseArticles(course.value.id);
  } finally {
    selectedDataList.value = [];
    addCourseArticleDrawerVisible.value = false;
  }
};

const toAddCourseArticle = () => {
  loadArticlesByQuery("");
  selectedDataList.value = []
  addCourseArticleDrawerVisible.value = true;
};

onMounted(() => {
  loadCourses();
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
  display: flex;
  justify-content: flex-end;
  width: 100%;
  background-color: white;
}

.cover-preview {
  padding-top: 5px;
  display: block;
  width: 120px;
  height: 100px;
  object-fit: scale-down;
}

.editor-actions {
  text-align: center;
  margin: 12px 0 24px;
}

.article-panel {
  border-top: 1px solid #ebeef5;
  padding-top: 16px;
}

.article-hint {
  color: #909399;
  margin-top: 8px;
}
</style>
