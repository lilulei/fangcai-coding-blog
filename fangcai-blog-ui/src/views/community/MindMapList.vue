<template>
  <CommunityShell :loading="loading" :error="error" @retry="load()">
    <div v-if="data" class="bc-panel">
      <div class="bc-head">
        <h2>我的思维导图 <span class="bc-muted">仅自己可见</span></h2>
        <div class="bc-actions">
          <el-input v-model="keyword" placeholder="搜索标题" clearable maxlength="100" class="search"
                    @keyup.enter="go(1)" @clear="go(1)"/>
          <el-button @click="go(1)">搜索</el-button>
          <el-button type="primary" @click="openCreate">新建导图</el-button>
        </div>
      </div>
      <div class="cates">
        <el-check-tag :checked="cate === -1" @change="pick(-1)">全部</el-check-tag>
        <el-check-tag v-for="c in data.cates" :key="c.id" :checked="cate === c.id" :title="c.description"
                      @change="pick(c.id)">{{ c.title }}</el-check-tag>
        <el-check-tag :checked="cate === 0" @change="pick(0)">未分类</el-check-tag>
      </div>

      <el-empty v-if="!data.list.records.length" :description="filtered ? '没有符合条件的思维导图' : '还没有思维导图'">
        <el-button v-if="filtered" @click="reset">查看全部</el-button>
        <el-button v-else type="primary" @click="openCreate">创建第一张导图</el-button>
      </el-empty>
      <div class="grid">
        <article v-for="m in data.list.records" :key="m.id" class="card" data-test="mind-map">
          <router-link :to="`/mind-map/${m.id}`" class="cover" :aria-label="`打开 ${m.title}`">
            <el-icon :size="40"><Share/></el-icon>
          </router-link>
          <div class="info">
            <router-link :to="`/mind-map/${m.id}`" class="cm-title bc-link">{{ m.title }}</router-link>
            <div class="cm-meta bc-muted">
              <el-tag size="small" :type="m.categoryId ? 'warning' : 'info'">{{ m.categoryName || '未分类' }}</el-tag>
              {{ m.nodeCount }} 个节点
            </div>
            <div class="foot bc-muted">
              <span>{{ shortTime(m.editTime) }}</span>
              <el-button link type="danger" size="small" @click="remove(m)">删除</el-button>
            </div>
          </div>
        </article>
      </div>
      <el-pagination v-if="data.list.total > PAGE_SIZE" class="cm-pager" layout="prev, pager, next"
                     :current-page="page" :page-size="PAGE_SIZE" :total="data.list.total" @current-change="go"/>

      <el-dialog v-model="visible" title="新建思维导图" width="min(440px, 94vw)">
        <el-form label-width="80px" @submit.prevent="create">
          <el-form-item label="标题" required>
            <el-input v-model="form.title" maxlength="100" placeholder="例如：操作系统复习提纲"/>
          </el-form-item>
          <el-form-item label="知识分类">
            <el-select v-model="form.categoryId" placeholder="未分类" clearable>
              <el-option v-for="c in data.cates" :key="c.id" :label="c.title" :value="c.id"/>
            </el-select>
          </el-form-item>
        </el-form>
        <template #footer>
          <el-button @click="visible = false">取消</el-button>
          <el-button type="primary" :disabled="!form.title.trim()" :loading="saving" @click="create">创建</el-button>
        </template>
      </el-dialog>
    </div>
  </CommunityShell>
</template>

<script setup>
import {ref} from 'vue'
import {useRouter} from 'vue-router'
import {ElMessage} from 'element-plus'
import communityApi from '@/api/communityApi.js'
import CommunityShell from './CommunityShell.vue'
import {attempt, confirmAction, shortTime, useAuthReload, useLoader} from './useCommunity.js'

const PAGE_SIZE = 9
const router = useRouter()
const page = ref(1)
const cate = ref(-1)
const keyword = ref('')
const filtered = ref(false)
const visible = ref(false)
const saving = ref(false)
const form = ref({title: '', categoryId: null})

const {data, loading, error, load} = useLoader(async () => {
  const kw = keyword.value.trim()
  const [cates, list] = await Promise.all([communityApi.categories(), communityApi.mindMaps({
    categoryId: cate.value < 0 ? undefined : cate.value, keyword: kw || undefined,
    page: page.value, pageSize: PAGE_SIZE,
  })])
  filtered.value = cate.value >= 0 || !!kw
  return {cates, list}
})
useAuthReload(() => load())

const go = (p) => {
  page.value = p
  load({keep: true})
}
const pick = (id) => {
  cate.value = id
  go(1)
}
const reset = () => {
  keyword.value = ''
  pick(-1)
}
const openCreate = () => {
  form.value = {title: '', categoryId: cate.value > 0 ? cate.value : null}
  visible.value = true
}
const create = async () => {
  const title = form.value.title.trim()
  if (!title || saving.value) return
  saving.value = true
  await attempt(async () => {
    const id = await communityApi.createMindMap({
      title, categoryId: form.value.categoryId || null,
      root: {text: title, collapsed: false, children: [{text: '分支主题', collapsed: false, children: []}]},
    })
    router.push(`/mind-map/${id}`)
  })
  saving.value = false
}
const remove = async (m) => {
  if (!await confirmAction(`确定删除思维导图「${m.title}」吗？`)) return
  if (await attempt(() => communityApi.deleteMindMap(m.id))) {
    ElMessage.success('已删除')
    go(data.value.list.records.length === 1 && page.value > 1 ? page.value - 1 : page.value)
  }
}
</script>

<style scoped>
.search {
  width: 200px;
}

.cates {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  margin-bottom: 18px;
}

.grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(240px, 1fr));
  gap: 16px;
}

.card {
  border: 1px solid #e8eaee;
  border-radius: 10px;
  overflow: hidden;
  display: flex;
  flex-direction: column;
}

.card:hover {
  border-color: #f5a35c;
}

.cover {
  display: flex;
  align-items: center;
  justify-content: center;
  height: 96px;
  background: linear-gradient(135deg, #fff5ec, #fde3cb);
  color: #f07c16;
}

.info {
  flex: 1;
  display: flex;
  flex-direction: column;
  gap: 10px;
  padding: 14px;
}

.foot {
  margin-top: auto;
  display: flex;
  justify-content: space-between;
  align-items: center;
}
</style>
