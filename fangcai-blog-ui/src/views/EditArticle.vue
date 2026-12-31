<template>
  <BasePage :showRightSidebar="false">
    <template v-slot:main-content>
      <el-form :model="article" class="article-meta" label-width="92px">
        <el-form-item label="文章标题">
          <el-input v-model="article.title" data-test="article-title" placeholder="请输入文章标题"/>
        </el-form-item>
        <el-form-item label="文章摘要">
          <el-input type="textarea" v-model="article.summary" :rows="3" data-test="article-summary"/>
          <el-button type="primary" link @click="extractSummary">从内容提取摘要</el-button>
        </el-form-item>
        <div class="meta-grid">
          <el-form-item label="文章头图">
            <el-input v-model="article.picture" placeholder="选填，图片地址"/>
          </el-form-item>
          <el-form-item label="文章模板">
            <el-select v-model="article.templateId" placeholder="请选择文章模板" :clearable="true">
              <el-option
                  v-for="template in templates"
                  :key="template.id"
                  :label="template.title"
                  :value="template.id"
              />
            </el-select>
          </el-form-item>
          <el-form-item label="考试科目">
            <el-select v-model="article.examSubject" placeholder="未归属" clearable data-test="article-subject">
              <el-option v-for="name in EXAM_SUBJECTS" :key="name" :label="name" :value="name"/>
            </el-select>
          </el-form-item>
          <el-form-item label="限制类型">
            <el-select v-model="article.limitType" placeholder="请选择限制类型">
              <el-option label="不限制" :value="0"/>
              <el-option label="需登录" :value="1"/>
              <el-option label="需VIP" :value="2"/>
            </el-select>
          </el-form-item>
          <el-form-item label="免限比例">
            <el-input-number v-model="article.readLimitRatio" :min="0" :max="99" :step="5"/>
            <span class="hint">%（仅对需限制的文章有效）</span>
          </el-form-item>
          <el-form-item label="是否发布">
            <el-select v-model="article.status" placeholder="请选择状态" data-test="article-status">
              <el-option label="不发布" :value="0"/>
              <el-option label="发布" :value="1"/>
            </el-select>
          </el-form-item>
          <el-form-item label="顺序号">
            <el-input-number v-model="article.orderNum" :min="1" data-test="article-order"/>
          </el-form-item>
          <el-form-item v-if="article.id > 0" label="创建时间">
            <el-input :model-value="article.createTime" disabled/>
          </el-form-item>
          <el-form-item v-if="article.id > 0" label="阅读数">
            <el-input :model-value="String(article.readCt ?? 0)" disabled/>
          </el-form-item>
        </div>
      </el-form>

      <Teleport to="body" :disabled="!mdDto.pageFullscreen">
      <div class="article-editor" :class="{expanded: mdDto.pageFullscreen}">
        <div class="article-tools">
          <el-button data-test="expand-md" @click="mdDto.pageFullscreen = !mdDto.pageFullscreen">
            {{ mdDto.pageFullscreen ? '退出放大' : '放大编辑' }}
          </el-button>
          <el-button data-test="import-doc" :loading="importing" @click="picker.click()">导入文档</el-button>
          <el-button type="primary" data-test="save-article" :loading="saving" @click="saveArticle">保存</el-button>
          <span class="hint">正文按 Markdown 保存和预览。可导入 PDF、Word、TXT 或 Markdown，转换后写入正文。</span>
          <input ref="picker" type="file" hidden accept=".pdf,.doc,.docx,.txt,.md,.markdown"
                 data-test="import-doc-input" @change="importDoc"/>
        </div>
        <MdInsertBar v-model="article.contentMd"/>
        <MdEditor v-model="article.contentMd"
                  :theme="mdDto.theme"
                  :preview="mdDto.preview"
                  :footers="mdFooters"
                  @onUploadImg="uploadMarkdownImages"
                  @onHtmlChanged="onHtmlChanged"
                  :style="{height: mdDto.pageFullscreen ? 'calc(100vh - 120px)' : '750px'}"
                  @save="saveArticle"
        />
        <p class="word-count" data-test="md-word-count">字数：{{ (article.contentMd || '').length }}</p>
      </div>
      </Teleport>
    </template>
  </BasePage>
</template>

<script setup>
import {onMounted, reactive, ref} from 'vue';
import {MdEditor} from 'md-editor-v3';
import 'md-editor-v3/lib/style.css';
import {ElMessage} from 'element-plus';
import apiService from "@/api/apiService.js";
import {useRoute, useRouter} from "vue-router";
import articleApi from "@/api/articleApi.js";
import {adminMediaApi, mediaUrl} from '@/api/communityApi.js'
import {mdFooters, uploadMarkdownImages} from '@/components/vue/mdUpload.js'
import MdInsertBar from '@/components/vue/MdInsertBar.vue'
import {loadMediaLimits, overLimitMessage} from '@/components/vue/mediaLimits.js'
import {EXAM_SUBJECTS} from '@/constants/examSubjects.js'

const route = useRoute();
const router = useRouter();
const importing = ref(false);
const saving = ref(false);
const picker = ref();

const mdDto = ref({
  theme: 'light',
  pageFullscreen: false,
  preview: true,
});

const article = reactive({
  id: -99,
  title: '',
  summary: '',
  picture: '',
  content: '',
  status: 0,
  orderNum: 999,
  templateId: null,
  readLimitRatio: null,
  limitType: 0,
  examSubject: '',
  contentMd: '',
  createTime: '',
  updateTime: '',
  readCt: 0,
})
const templates = ref([]);

const pageArticleTemplates = async () => {
  const pageArticleTemplates = await apiService.pageArticleTemplates({
    page: 1,
    pageSize: 50,
  });
  templates.value = pageArticleTemplates.records;
}

const extractSummary = () => {
  article.summary = (article.contentMd || '').substring(0, 300);
  ElMessage.success('摘要已从文章内容中提取');
};

const appendMarkdown = (chunk) => {
  const cur = article.contentMd || ''
  const gap = cur && !cur.endsWith('\n') ? '\n\n' : (cur ? '\n' : '')
  article.contentMd = cur + gap + chunk + '\n'
}

const importDoc = async (e) => {
  const picked = e.target.files?.[0]
  e.target.value = ''
  if (!picked) return
  importing.value = true
  try {
    const over = overLimitMessage(picked, await loadMediaLimits())
    if (over) {
      ElMessage.error(over)
      return
    }
    const saved = await adminMediaApi.convert(picked)
    const url = mediaUrl(saved.file?.url)
    const body = (saved.markdown || '').trim()
    appendMarkdown(`${body}\n\n[${picked.name}](${url})`)
    if (!article.title) {
      article.title = picked.name.replace(/\.[^.]+$/, '')
    }
    ElMessage.success('文档已转换成 Markdown 并写入正文')
  } catch (err) {
    ElMessage.error(err.message || '文档导入失败')
  } finally {
    importing.value = false
  }
}

const saveArticle = async () => {
  if (!(article.title || '').trim()) {
    ElMessage.error('请填写文章标题')
    return
  }
  saving.value = true
  try {
    article.editContent = true;
    article.examSubject = article.examSubject || '';
    if (article.id > 0) {
      article.id = await articleApi.editArticle(article);
    } else {
      article.id = await articleApi.addArticle(article);
      if (article.id > 0) {
        await router.replace({name: 'editArticle', query: {id: article.id}})
      }
    }
    if (article.id > 0) {
      ElMessage.success('文章保存成功！');
    }
  } finally {
    saving.value = false
  }
};

const onHtmlChanged = () => {
};

onMounted(async () => {
  pageArticleTemplates();
  if (route.query.id === undefined || route.query.id === null) {
    return;
  }
  const newArticle = await articleApi.getArticle(route.query.id);
  Object.assign(article, newArticle);
});
</script>

<style scoped>
.article-meta {
  margin-bottom: 12px;
  padding: 12px 12px 0;
  background: #fff;
  border: 1px solid #ebeef5;
}
.meta-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
  gap: 0 12px;
}
.article-editor.expanded {
  position: fixed;
  inset: 0;
  z-index: 4000;
  background: #fff;
  padding: 12px 16px;
  overflow: auto;
}
.article-tools {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 8px;
  margin: 0 0 10px;
}
.hint {
  color: #909399;
  font-size: 12px;
  margin-left: 8px;
}
.word-count {
  margin: 8px 0 0;
  color: #606266;
  font-size: 13px;
}
</style>
