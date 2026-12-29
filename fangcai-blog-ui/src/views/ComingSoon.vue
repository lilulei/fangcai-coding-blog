<template>
  <BasePage :showRightSidebar="false">
    <template v-slot:main-content>
      <div class="coming-soon">
        <el-result icon="info" :title="`${route.meta.title || '该功能'}即将上线`" sub-title="功能正在建设中，敬请期待">
          <template #extra>
            <el-button type="primary" @click="router.push('/')">返回首页</el-button>
          </template>
        </el-result>
      </div>
    </template>
  </BasePage>
</template>

<script setup>
import {useRoute, useRouter} from 'vue-router'

const route = useRoute()
const router = useRouter()
</script>

<style scoped>
.coming-soon {
  display: flex;
  align-items: center;
  justify-content: center;
  min-height: 75vh;
  margin: 10px 0 20px;
  background: #fff;
  border-radius: 10px;
}
</style>
