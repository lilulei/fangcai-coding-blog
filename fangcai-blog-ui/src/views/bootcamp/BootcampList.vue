<template>
  <BootcampShell :loading="loading" :error="error" @retry="load()">
    <div class="subject-filters" role="group" aria-label="考试科目">
      <el-button size="small" :type="subject ? '' : 'primary'" @click="subject = ''">全部</el-button>
      <el-button v-for="name in EXAM_SUBJECTS" :key="name" size="small" :type="subject === name ? 'primary' : ''"
                 data-test="camp-subject" @click="subject = name">{{ name }}</el-button>
    </div>
    <div v-if="!visible.length" class="empty">
      <el-empty :description="data?.length ? '这个科目暂时没有训练营' : '暂时没有开放的训练营'"/>
    </div>
    <div v-else class="grid">
      <article v-for="(b, i) in visible" :key="b.id" class="card" data-test="bootcamp-card">
        <img class="cover" :src="coverOf(b, i)" :alt="b.title"/>
        <h3>{{ b.title }}</h3>
        <div class="tags">
          <span v-if="b.examTag">{{ b.examTag }}</span>
          <span v-if="b.subjectTag">{{ b.subjectTag }}</span>
          <span v-if="b.campType">{{ b.campType }}</span>
        </div>
        <div class="row">
          <small>{{ dateText(b) }}</small>
          <button v-if="inProgress(b)" type="button" class="go" data-test="camp-study"
                  @click="$router.push(`/bootcamp/${b.id}`)">立即学习</button>
          <button v-else type="button" class="join" data-test="camp-join"
                  :disabled="joining === b.id" @click="join(b)">加入训练营</button>
        </div>
      </article>
    </div>
  </BootcampShell>
</template>

<script setup>
import {computed, ref} from 'vue'
import {useRoute, useRouter} from 'vue-router'
import {ElMessage} from 'element-plus'
import bootcampApi from '@/api/bootcampApi.js'
import BootcampShell from './BootcampShell.vue'
import {useLoader, useReload} from './useBootcamp.js'
import {EXAM_SUBJECTS} from '@/constants/examSubjects.js'

const fallback = ['/bootcamp-cover-1.png', '/bootcamp-cover-2.png', '/bootcamp-cover-3.png']
const route = useRoute()
const router = useRouter()
const joining = ref(null)
const subject = ref('')
const today = () => {
  const d = new Date()
  const pad = (n) => String(n).padStart(2, '0')
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`
}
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
const coverOf = (b, i) => b.picture || fallback[i % fallback.length]
const inProgress = (b) => !b.startDate || b.startDate <= today()
const visible = computed(() => (data.value || []).filter(b => !subject.value || b.subjectTag === subject.value))
const join = async (b) => {
  if (!userStore.isLogin()) return userStore.openLoginDialog()
  joining.value = b.id
  try {
    await bootcampApi.join(b.id)
    ElMessage.success('已加入训练营')
    router.push(`/bootcamp/${b.id}`)
  } catch (e) {
    // 拦截器已提示
  } finally {
    joining.value = null
  }
}
</script>

<style scoped>
.subject-filters { display: flex; flex-wrap: wrap; gap: 8px; padding: 12px 0 0; }
.grid {
  display: grid;
  grid-template-columns: repeat(4, minmax(0, 1fr));
  gap: 16px;
  padding: 16px 0 24px;
}
.card {
  overflow: hidden;
  border-radius: 8px;
  background: #fff;
  box-shadow: 0 1px 4px rgba(0,0,0,.06);
}
.cover {
  display: block;
  width: 100%;
  height: 132px;
  object-fit: cover;
  background: #eef2f6;
}
.card h3 { margin: 12px 12px 8px; font-size: 15px; font-weight: 600; }
.tags { display: flex; flex-wrap: wrap; gap: 6px; padding: 0 12px; min-height: 22px; }
.tags span {
  padding: 1px 6px;
  border-radius: 3px;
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
.row small { color: #909399; font-size: 12px; }
.go, .join {
  border: 0;
  border-radius: 4px;
  padding: 5px 10px;
  color: #fff;
  font-size: 12px;
  cursor: pointer;
}
.go { background: #67c23a; }
.join { background: #409eff; }
.empty { padding: 40px 0; background: #fff; border-radius: 10px; }
@media (max-width: 1100px) { .grid { grid-template-columns: repeat(2, minmax(0, 1fr)); } }
@media (max-width: 640px) { .grid { grid-template-columns: minmax(0, 1fr); } }
</style>
