<template>
  <BasePage :showRightSidebar="false">
    <template #main-content>
      <div :class="['bc-page cm-wrap ua-theme', {wide}]" v-loading="loading">
        <nav v-if="!plain" class="cm-nav" aria-label="个人中心导航">
          <router-link v-for="item in userEntries" :key="item.path" :to="item.path"
                       :class="{active: active === item.path}">
            <el-icon><component :is="item.icon"/></el-icon>
            {{ item.title }}
            <span v-if="item.path === '/messages' && unreadCount" class="cm-count">{{ unreadCount }}</span>
          </router-link>
        </nav>
        <div v-if="error" class="bc-panel">
          <el-result icon="warning" title="加载失败" :sub-title="error">
            <template #extra>
              <el-button type="primary" @click="$emit('retry')">重试</el-button>
              <el-button v-if="back" @click="$router.push(back)">返回</el-button>
              <el-button v-else @click="$router.push('/')">返回首页</el-button>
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
import {userEntries} from '@/router/navigation.js'
import {unreadCount} from '@/stores/unreadStore.js'
import '@/views/bootcamp/bootcamp.css'
import '@/components/css/ui-align.css'
import './community.css'

defineProps({loading: Boolean, error: String, wide: Boolean, back: String, plain: Boolean})
defineEmits(['retry'])

const route = useRoute()
const active = computed(() => route.path === '/points-records' ? '/normal-points' : '/' + route.path.split('/')[1])
</script>
