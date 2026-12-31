<template>
  <AdminBasePage>
    <template #main-content>
      <div class="toolbar">
        <el-input v-model="query.keyword" placeholder="搜索文件名" clearable class="w220"
                  @keyup.enter="search" @clear="search"/>
        <el-select v-model="query.kind" placeholder="全部类型" clearable class="w140" @change="search">
          <el-option label="图片" value="image"/>
          <el-option label="PDF" value="pdf"/>
          <el-option label="Word" value="word"/>
          <el-option label="文本" value="text"/>
          <el-option label="视频" value="video"/>
        </el-select>
        <el-button @click="search">查询</el-button>
        <template v-if="can('media:add')">
          <el-button type="primary" :loading="uploading" @click="picker.click()">上传文件</el-button>
          <input ref="picker" type="file" hidden multiple
                 accept=".png,.jpg,.jpeg,.gif,.webp,.pdf,.doc,.docx,.txt,.md,.markdown,.mp4,.webm"
                 data-test="media-input" @change="upload"/>
        </template>
      </div>
      <p class="hint">支持 PNG、JPG、GIF、WebP 图片、PDF、Word、TXT、Markdown、MP4 和 WebM。{{ limitHint }}引用数量来自文章和试题的保存记录。</p>

      <el-alert v-if="error" type="error" :closable="false" class="gap">
        <template #title>{{ error }} <el-button link type="primary" @click="reload">重试</el-button></template>
      </el-alert>
      <el-table v-loading="loading" :data="data?.records || []" empty-text="暂无文件或视频" border>
        <el-table-column label="预览" width="110">
          <template #default="{row}">
            <el-image v-if="isImage(row)" :src="mediaUrl(row.url)" fit="cover" class="thumb"
                      :preview-src-list="[mediaUrl(row.url)]" preview-teleported/>
            <el-tag v-else-if="isVideo(row)" type="warning">视频</el-tag>
            <el-tag v-else-if="isWord(row)" type="success">Word</el-tag>
            <el-tag v-else-if="isText(row)" type="info">文本</el-tag>
            <el-tag v-else type="danger">PDF</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="name" label="名称" min-width="180"/>
        <el-table-column prop="contentType" label="类型" width="140"/>
        <el-table-column label="存储方式" width="110">
          <template #default="{row}">{{ storageLabel(row.storageType) }}</template>
        </el-table-column>
        <el-table-column label="引用数量" width="100">
          <template #default="{row}">
            <span data-test="media-ref-count">{{ row.refCount ?? 0 }}</span>
          </template>
        </el-table-column>
        <el-table-column label="大小" width="100">
          <template #default="{row}">{{ size(row.size) }}</template>
        </el-table-column>
        <el-table-column prop="uploader" label="上传人" width="120"/>
        <el-table-column prop="time" label="上传时间" width="170"/>
        <el-table-column label="操作" width="300" fixed="right">
          <template #default="{row}">
            <el-button link type="primary" data-test="media-ref-list" @click="openDetail(row)">引用清单</el-button>
            <el-button link type="primary" @click="copy(row)">复制链接</el-button>
            <a class="open" :href="mediaUrl(row.url)" target="_blank" rel="noopener">{{ isImage(row) ? '打开' : '下载' }}</a>
            <el-button v-if="can('media:del')" link type="danger" data-test="media-delete" @click="remove(row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>
      <el-pagination class="pager" layout="total, prev, pager, next" :total="data?.total || 0"
                     v-model:current-page="query.page" :page-size="query.pageSize" @current-change="reload"/>
    </template>
  </AdminBasePage>

  <el-drawer v-model="detailVisible" title="引用清单" size="520px" data-test="media-detail">
    <template v-if="detail">
      <p><strong>{{ detail.name }}</strong></p>
      <p>引用数量：<span data-test="media-detail-count">{{ detail.refCount ?? 0 }}</span></p>
      <el-table :data="detail.refs || []" empty-text="0" border size="small">
        <el-table-column label="引用方" width="90">
          <template #default="{row}">{{ ownerLabel(row.ownerType) }}</template>
        </el-table-column>
        <el-table-column label="标题" min-width="180">
          <template #default="{row}">{{ row.ownerTitle || '—' }}</template>
        </el-table-column>
        <el-table-column label="引用位置" width="110">
          <template #default="{row}">{{ fieldLabel(row.field) }}</template>
        </el-table-column>
      </el-table>
    </template>
  </el-drawer>
</template>

<script setup>
import {onMounted, reactive, ref} from 'vue'
import {ElMessage, ElMessageBox} from 'element-plus'
import useClipboard from 'vue-clipboard3'
import {adminMediaApi, mediaUrl} from '@/api/communityApi.js'
import {limitLabel, loadMediaLimits, overLimitMessage} from '@/components/vue/mediaLimits.js'
import {userContextStore} from '@/stores/UserContextStore.js'
import {useLoader} from '@/views/bootcamp/useBootcamp.js'
import {attempt} from '@/views/community/useCommunity.js'

const can = userContextStore().hasAuthCode
const limits = ref(null)
const limitHint = ref('')
const {toClipboard} = useClipboard()
const picker = ref()
const uploading = ref(false)
const query = reactive({page: 1, pageSize: 10, keyword: '', kind: ''})
const {data, loading, error, load} = useLoader(() => adminMediaApi.page({
  ...query,
  kind: query.kind || null,
}))
const reload = () => load({keep: true})
const search = () => {
  query.page = 1
  reload()
}
onMounted(async () => {
  reload()
  try {
    limits.value = await loadMediaLimits()
    limitHint.value = `图片、PDF 和 Word 不超过 ${limitLabel(limits.value.maxFileSize)}，视频不超过 ${limitLabel(limits.value.maxVideoSize)}。`
  } catch (e) {
    limitHint.value = ''
  }
})

const detailVisible = ref(false)
const detail = ref(null)

const isImage = (row) => (row.contentType || '').startsWith('image/')
const isVideo = (row) => (row.contentType || '').startsWith('video/')
const isWord = (row) => /msword|wordprocessingml/i.test(row.contentType || '')
const isText = (row) => /text\/(plain|markdown)/i.test(row.contentType || '')
const size = (n) => n < 1024 ? `${n} B` : n < 1048576 ? `${(n / 1024).toFixed(1)} KB` : `${(n / 1048576).toFixed(2)} MB`
const storageLabel = (t) => t === 'minio' ? 'MinIO' : t === 'oss' ? 'OSS' : '本地磁盘'
const ownerLabel = (t) => t === 'question' ? '试题' : t === 'learn_card' ? '知识卡片' : t === 'bootcamp' ? '训练营' : '文章'
const fieldLabel = (f) => ({contentMd: '正文', content: '正文', picture: '头图', intro: '问题', answer: '参考答案', analysis: '解析'}[f] || f)

const openDetail = async (row) => {
  const data = await adminMediaApi.detail(row.id)
  detail.value = {
    ...data,
    refCount: data?.refCount ?? 0,
    refs: data?.refs || [],
  }
  detailVisible.value = true
}

const upload = async (e) => {
  const files = [...e.target.files]
  e.target.value = ''
  uploading.value = true
  let ok = 0
  for (const f of files) {
    if (!limits.value) {
      try {
        limits.value = await loadMediaLimits()
      } catch (e) {
        ElMessage.error('无法读取上传大小上限')
        break
      }
    }
    const over = overLimitMessage(f, limits.value)
    if (!/\.(png|jpe?g|gif|webp|pdf|docx?|txt|md|markdown|mp4|webm)$/i.test(f.name)) {
      ElMessage.error(`${f.name}：不支持的文件类型`)
    } else if (over) {
      ElMessage.error(`${f.name}：${over}`)
    } else if (await attempt(() => adminMediaApi.upload(f))) {
      ok++
    }
  }
  uploading.value = false
  if (ok) {
    ElMessage.success(`已上传 ${ok} 个文件`)
    search()
  }
}

const copy = async (row) => {
  if (await attempt(() => toClipboard(mediaUrl(row.url)))) ElMessage.success('链接已复制')
  else ElMessage.error('复制失败')
}

const remove = async (row) => {
  const count = Number(row.refCount || 0)
  if (count > 0) {
    await ElMessageBox.alert(`「${row.name}」仍被 ${count} 处引用，不能删除。`, '无法删除', {
      type: 'warning', confirmButtonText: '知道了',
    }).catch(() => {})
    return
  }
  try {
    await ElMessageBox.confirm(
        `「${row.name}」当前引用数量为 0。删除后会从数据库标记删除，并物理删除${storageLabel(row.storageType)}上的文件。这是危险操作，确定删除吗？`,
        '删除确认',
        {type: 'warning', confirmButtonText: '确认删除', cancelButtonText: '取消'})
    await adminMediaApi.remove(row.id)
    ElMessage.success('已删除')
    if ((data.value?.records || []).length === 1 && query.page > 1) query.page--
    reload()
  } catch (e) {
    // 取消或请求失败
  }
}
</script>

<style scoped src="../bootcamp/admin.css"></style>
<style scoped>
.thumb {
  width: 72px;
  height: 48px;
  border-radius: 4px;
  display: block;
}

.open {
  margin: 0 12px;
  color: var(--el-color-primary);
  text-decoration: none;
}
</style>
