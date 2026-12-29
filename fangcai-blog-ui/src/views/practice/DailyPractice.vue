<template>
  <PracticeShell :loading="loading" :error="error" @retry="load()">
    <template v-if="data">
      <div class="bc-panel bc-head">
        <div>
          <h2>每日一练</h2>
          <span class="bc-muted">{{ data.date }} · 已连续完成 <b data-test="streak">{{ data.streakDays }}</b> 天</span>
        </div>
        <CatePicker :model-value="data.cateId" :cates="data.cates"
                    @update:model-value="id => router.replace(withCate('/daily-practice', id))"/>
      </div>
      <PracticeSession v-if="data.detail" :detail="data.detail" @finished="refreshStreak">
        <template #done>
          <el-button type="primary" @click="router.push(withCate('/error-questions', data.cateId))">查看错题</el-button>
        </template>
      </PracticeSession>
      <div v-else class="bc-panel">
        <el-empty :description="data.cateId ? '该科目暂无可练习的选择题' : '暂无可练习的选择题'">
          <el-button v-if="data.cateId" type="primary" @click="router.replace('/daily-practice')">练习全部科目</el-button>
          <el-button v-else @click="router.push('/papers')">返回试卷列表</el-button>
        </el-empty>
      </div>
    </template>
  </PracticeShell>
</template>

<script setup>
import {useRoute, useRouter} from 'vue-router'
import practiceApi from '@/api/practiceApi.js'
import PracticeShell from './PracticeShell.vue'
import PracticeSession from './PracticeSession.vue'
import CatePicker from './CatePicker.vue'
import {queryId, useAuthReload, useLoader, withCate} from './usePractice.js'

const route = useRoute()
const router = useRouter()

const {data, loading, error, load} = useLoader(async () => {
  const cateId = queryId(route.query.cateId)
  const [cates, daily] = await Promise.all([practiceApi.cates(), practiceApi.daily(cateId)])
  return {...daily, cates}
})
useAuthReload(load, () => [route.query.cateId])

const refreshStreak = async () => {
  const target = data.value
  const fresh = await practiceApi.daily(target.cateId ?? undefined).catch(() => null)
  if (fresh && target === data.value) target.streakDays = fresh.streakDays
}
</script>
