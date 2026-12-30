<template>
  <BasePage :showRightSidebar="false">
    <template #main-content>
      <div class="bc-page pr-wrap ua-theme" v-loading="loading">
        <nav v-if="crumb" class="crumb">
          <router-link to="/papers">题库列表</router-link>
          <span>&gt; {{ crumb }}</span>
        </nav>
        <nav v-else-if="!plain" class="pr-nav" aria-label="刷题导航">
          <router-link to="/papers">← 软考真题</router-link>
          <router-link to="/daily-practice">每日一练</router-link>
          <router-link to="/error-questions">错题记录</router-link>
          <router-link to="/paper/records">刷题记录</router-link>
        </nav>
        <div v-if="error" class="bc-panel">
          <el-result icon="warning" title="加载失败" :sub-title="error">
            <template #extra>
              <el-button type="primary" @click="$emit('retry')">重试</el-button>
              <el-button @click="$router.push('/papers')">返回试卷列表</el-button>
            </template>
          </el-result>
        </div>
        <slot v-else-if="!loading"/>
      </div>
    </template>
  </BasePage>
</template>

<script setup>
import '@/views/bootcamp/bootcamp.css'
import '@/components/css/ui-align.css'
import './practice.css'

defineProps({loading: Boolean, error: String, plain: Boolean, crumb: String})
defineEmits(['retry'])
</script>

<style scoped>
.crumb { margin: 8px 0 16px; color: #909399; font-size: 13px; }
.crumb a { color: #409eff; text-decoration: none; margin-right: 6px; }
</style>
