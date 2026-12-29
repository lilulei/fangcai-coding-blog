<template>
  <AdminBasePage>
    <template #main-content>
      <div class="toolbar">
        <el-input v-model="query.keyword" placeholder="搜索文件名" clearable class="w220"
                  @keyup.enter="search" @clear="search"/>
        <el-select v-model="query.kind" placeholder="全部类型" clearable class="w140" @change="search">
          <el-option label="图片" value="image"/>
          <el-option label="PDF" value="pdf"/>
        </el-select>
        <el-button @click="search">查询</el-button>
        <template v-if="can('media:add')">
          <el-button type="primary" :loading="uploading" @click="picker.click()">上传文件</el-button>
          <input ref="picker" type="file" hidden multiple accept=".png,.jpg,.jpeg,.gif,.webp,.pdf"
                 data-test="media-input" @change="upload"/>
        </template>
      </div>
      <p class="hint">支持 PNG、JPG、GIF、WebP 图片和 PDF，单个文件不超过 5MB。复制链接后可填入文章或教程的封面地址。</p>

      <el-alert v-if="error" type="error" :closable="false" class="gap">
        <template #title>{{ error }} <el-button link type="primary" @click="reload">重试</el-button></template>
      </el-alert>
      <el-table v-loading="loading" :data="data?.records || []" empty-text="暂无媒体文件" border>
        <el-table-column label="预览" width="110">
          <template #default="{row}">
            <el-image v-if="isImage(row)" :src="mediaUrl(row.url)" fit="cover" class="thumb"
                      :preview-src-list="[mediaUrl(row.url)]" preview-teleported/>
            <el-tag v-else type="danger">PDF</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="name" label="文件名" min-width="200"/>
        <el-table-column prop="contentType" label="类型" width="140"/>
        <el-table-column label="大小" width="100">
          <template #default="{row}">{{ size(row.size) }}</template>
        </el-table-column>
        <el-table-column prop="uploader" label="上传人" width="120"/>
        <el-table-column prop="time" label="上传时间" width="170"/>
        <el-table-column label="操作" width="200" fixed="right">
          <template #default="{row}">
            <el-button link type="primary" @click="copy(row)">复制链接</el-button>
            <a class="open" :href="mediaUrl(row.url)" target="_blank" rel="noopener">{{ isImage(row) ? '打开' : '下载' }}</a>
            <el-button v-if="can('media:del')" link type="danger" @click="remove({id: row.id, title: row.name})">删除</el-button>
          </template>
        </el-table-column>
      </el-table>
      <el-pagination class="pager" layout="total, prev, pager, next" :total="data?.total || 0"
                     v-model:current-page="query.page" :page-size="query.pageSize" @current-change="reload"/>
    </template>
  </AdminBasePage>
</template>

<script setup>
import {onMounted, ref} from 'vue'
import {ElMessage} from 'element-plus'
import useClipboard from 'vue-clipboard3'
import {adminMediaApi, mediaUrl} from '@/api/communityApi.js'
import {userContextStore} from '@/stores/UserContextStore.js'
import {useAdminCrud} from '@/views/bootcamp/useAdminCrud.js'
import {attempt} from '@/views/community/useCommunity.js'

const MAX_SIZE = 5 * 1024 * 1024
const can = userContextStore().hasAuthCode
const {toClipboard} = useClipboard()
const picker = ref()
const uploading = ref(false)
const {query, data, loading, error, reload, search, remove} = useAdminCrud(adminMediaApi, {
  label: '文件', deleteHint: '引用该文件的页面将无法再显示它。', blank: () => ({}), query: {kind: ''},
})
onMounted(reload)

const isImage = (row) => row.contentType.startsWith('image/')
const size = (n) => n < 1024 ? `${n} B` : n < 1048576 ? `${(n / 1024).toFixed(1)} KB` : `${(n / 1048576).toFixed(2)} MB`

const upload = async (e) => {
  const files = [...e.target.files]
  e.target.value = ''
  uploading.value = true
  let ok = 0
  for (const f of files) {
    // 前端预检只为提前提示，最终以服务端校验为准
    if (!/\.(png|jpe?g|gif|webp|pdf)$/i.test(f.name)) {
      ElMessage.error(`${f.name}：不支持的文件类型`)
    } else if (f.size > MAX_SIZE) {
      ElMessage.error(`${f.name}：文件不能超过 5MB`)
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
