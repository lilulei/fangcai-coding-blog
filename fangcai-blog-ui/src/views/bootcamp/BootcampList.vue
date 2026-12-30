<template>
  <BootcampShell :loading="loading" :error="error" @retry="load()">
    <div v-if="!data?.length" class="empty">
      <el-empty description="暂时没有开放的训练营"/>
    </div>
    <div v-else class="grid">
      <article v-for="(b, i) in data" :key="b.id" class="card" data-test="bootcamp-card">
        <div class="cover" :style="{background: covers[i % covers.length]}">
          <span>{{ b.campType || '训练营' }}</span>
        </div>
        <h3>{{ b.title }}</h3>
        <div class="tags">
          <span v-if="b.examTag">{{ b.examTag }}</span>
          <span v-if="b.subjectTag">{{ b.subjectTag }}</span>
          <span v-if="b.campType">{{ b.campType }}</span>
        </div>
        <div class="row">
          <small>{{ dateText(b) }}</small>
          <el-button v-if="b.joined" type="success" size="small" @click="$router.push(`/bootcamp/${b.id}`)">立即学习</el-button>
          <el-button v-else type="primary" size="small" :loading="joining === b.id" @click="join(b)">加入训练营</el-button>
        </div>
      </article>
    </div>
    <div class="extra">
      <el-button @click="$router.push('/anki-review')">Anki 复习</el-button>
    </div>
  </BootcampShell>
</template>

<script setup>
import {ref} from 'vue'
import {useRoute, useRouter} from 'vue-router'
import {ElMessage} from 'element-plus'
import bootcampApi from '@/api/bootcampApi.js'
import BootcampShell from './BootcampShell.vue'
import {useLoader, useReload} from './useBootcamp.js'

const covers = [
  'linear-gradient(135deg,#f08a4b,#d94c4c)',
  'linear-gradient(135deg,#4d7fe0,#2f4fa8)',
  'linear-gradient(135deg,#2ea37a,#1d6f86)',
  'linear-gradient(135deg,#7a5bb5,#4b3a8a)',
]
const route = useRoute()
const router = useRouter()
const joining = ref(null)
const {data, loading, error, load} = useLoader(async () => {
  const list = await bootcampApi.list()
  if (route.query.resume && !route.query.forceList) {
    const recent = list.filter(c => c.joined).sort((a, b) => String(b.lastActiveTime || '').localeCompare(String(a.lastActiveTime || '')))[0]
    if (recent) {
      router.replace(`/bootcamp/${recent.id}`)
      return []
    }
  }
  return list
})
const userStore = useReload(load)
const dateText = (b) => b.startDate && b.endDate ? `${b.startDate} ~ ${b.endDate}` : (b.examDate || '日期待定')
const join = async (b) => {
  if (!userStore.isLogin()) return userStore.openLoginDialog()
  joining.value = b.id
  try {
    await bootcampApi.join(b.id)
    ElMessage.success('已加入训练营')
    await load({keep: true})
  } catch (e) {
    // 拦截器已提示
  } finally {
    joining.value = null
  }
}
</script>

<style scoped>
.grid {
  display: grid;
  grid-template-columns: repeat(4, minmax(0, 1fr));
  gap: 16px;
  padding: 16px 0 8px;
}
.card {
  overflow: hidden;
  border-radius: 10px;
  background: #fff;
  box-shadow: 0 1px 4px rgba(0,0,0,.05);
}
.cover {
  display: flex;
  align-items: flex-end;
  height: 120px;
  padding: 12px;
  color: #fff;
  font-weight: 700;
}
.card h3 { margin: 12px 12px 8px; font-size: 15px; }
.tags { display: flex; flex-wrap: wrap; gap: 6px; padding: 0 12px; }
.tags span {
  padding: 2px 6px;
  border-radius: 4px;
  background: #ecf5ff;
  color: #409eff;
  font-size: 12px;
}
.row {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 8px;
  padding: 12px;
}
.row small { color: #909399; }
.extra { margin: 8px 0 24px; }
.empty { padding: 40px 0; background: #fff; border-radius: 10px; }
@media (max-width: 1100px) { .grid { grid-template-columns: repeat(2, minmax(0, 1fr)); } }
@media (max-width: 640px) { .grid { grid-template-columns: minmax(0, 1fr); } }
</style>
