<template>
  <BasePage :showRightSidebar="false">
    <template #main-content>
      <div :class="['bc-page cm-wrap', {wide, 'ua-theme': plain}]" v-loading="loading">
        <nav v-if="!plain" class="cm-nav" aria-label="学习工具导航">
          <router-link v-for="item in links" :key="item.path" :to="item.path" :class="{active: active === item.path}">
            <el-icon><component :is="item.icon"/></el-icon>
            {{ item.title }}
          </router-link>
        </nav>
        <div v-if="error" class="bc-panel">
          <el-result icon="warning" title="加载失败" :sub-title="error">
            <template #extra>
              <el-button type="primary" @click="$emit('retry')">重试</el-button>
              <el-button @click="$router.push(back || '/')">{{ back ? '返回' : '返回首页' }}</el-button>
            </template>
          </el-result>
        </div>
        <slot v-else-if="!loading"/>
      </div>
    </template>
  </BasePage>
</template>

<script setup>
import {computed} from 'vue'
import {useRoute} from 'vue-router'
import '@/views/bootcamp/bootcamp.css'
import '@/views/community/community.css'
import './studio.css'
import '@/components/css/ui-align.css'

defineProps({loading: Boolean, error: String, wide: Boolean, plain: Boolean, back: String})
defineEmits(['retry'])

const links = [
  {path: '/thesis', title: '我的论文', icon: 'EditPen'},
  {path: '/thesis/projects', title: '项目背景', icon: 'Briefcase'},
  {path: '/thesis/reviews', title: '批阅记录', icon: 'Finished'},
  {path: '/ai-chat', title: 'AI 助手', icon: 'MagicStick'},
  {path: '/poster', title: '海报生成', icon: 'Picture'},
]
const route = useRoute()
const active = computed(() => links.some(l => l.path === route.path) ? route.path : '/' + route.path.split('/')[1])
</script>
