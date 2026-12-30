<template>
  <BasePage :showRightSidebar="false">
    <template #main-content>
      <div class="bc-page" v-loading="loading">
        <div v-if="error" class="bc-panel">
          <el-result icon="warning" title="加载失败" :sub-title="error">
            <template #extra>
              <el-button type="primary" @click="$emit('retry')">重试</el-button>
              <el-button v-if="$route.path !== '/bootcamps'" @click="$router.push('/bootcamps')">返回训练营列表</el-button>
            </template>
          </el-result>
        </div>
        <slot v-else-if="!loading"/>
      </div>
    </template>
  </BasePage>
</template>

<script setup>
import './bootcamp.css'

defineProps({loading: Boolean, error: String})
defineEmits(['retry'])
</script>
