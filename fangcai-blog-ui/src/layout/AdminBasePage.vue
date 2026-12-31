<template>
  <!-- 页面布局 -->
  <div class="admin-container">
    <!-- 左侧菜单树 -->
    <aside class="admin-sidebar">
      <el-col :span="24">
        <div class="header-left" title="返回首页" @click="router.push('/')">
          <img src="/logo.jpg" alt="网站Logo" class="header-logo"/>
          <h1 class="header-title">秋雨coding</h1>
        </div>
        <!-- 菜单由 router/modules 中的 adminRoutes 生成 -->
        <el-menu
            :default-active="activeIndex"
            @select="handleSelect"
            class="menu-class"
        >
          <template v-for="menu in menus" :key="menu.path">
            <el-sub-menu v-if="menu.children" :index="menu.path">
              <template #title>
                <el-icon>
                  <component :is="menu.icon"/>
                </el-icon>
                <span>{{ menu.title }}</span>
              </template>
              <el-menu-item v-for="child in menu.children" :key="child.path" :index="child.path">
                <span>{{ child.title }}</span>
              </el-menu-item>
            </el-sub-menu>
            <el-menu-item v-else :index="menu.path">
              <el-icon>
                <component :is="menu.icon"/>
              </el-icon>
              <span>{{ menu.title }}</span>
            </el-menu-item>
          </template>
        </el-menu>
      </el-col>
    </aside>

    <!-- 右侧内容区域 -->
    <section class="admin-content">
      <el-breadcrumb separator=">">
        <el-breadcrumb-item>后台</el-breadcrumb-item>
        <el-breadcrumb-item>{{ currentPage }}</el-breadcrumb-item>
      </el-breadcrumb>

      <!-- 滚动内容区域 -->
      <div class="content-area">
        <!-- 将插槽用于动态内容注入 -->
        <slot name="main-content">
        </slot>
      </div>
    </section>
  </div>
</template>

<script setup>
import {computed} from 'vue';
import {useRoute, useRouter} from 'vue-router';
import {buildAdminMenus} from '@/router/registry.js';
import {userContextStore} from '@/stores/UserContextStore.js';

const router = useRouter();
const route = useRoute();
const userStore = userContextStore();

const menus = computed(() => buildAdminMenus(userStore));
const activeIndex = computed(() => route.meta.activeMenu || route.path);
const currentPage = computed(() => route.meta.title || '其他页面');

// 菜单选择处理
const handleSelect = (key) => {
  router.push(key);
};
</script>

<style scoped>
/* 布局样式 */
.admin-container {
  display: flex;
  height: 97vh;
}


/* 居中显示logo与标题 */
.header-left {
  display: flex;
  flex-direction: row;
  align-items: center;
  margin-bottom: 20px;
}

.header-left {
  /* 鼠标样式 */
  cursor: pointer;
  display: flex;
  align-items: center;
}

.header-logo {
  height: 35px;
  width: 35px;
  margin-left: 10px;
  margin-right: 15px;
}

.header-title {
  font-size: 18px;
  color: #08142c;
}

/* 左侧菜单 */
.admin-sidebar {
  width: 240px;
  flex-shrink: 0;
  padding-top: 20px;
  overflow-y: auto;
}

.menu-class {
  --el-menu-active-color: #ff8721;
  --el-menu-text-color: #08142c;
  border-right: none; /* 取消右侧边框 */
}

/* 菜单的文字 */
span {
  font-size: 16px;
}


/* 右侧内容区域 */
.admin-content {
  flex: 1;
  display: flex;
  flex-direction: column;
  padding: 20px;
  overflow: auto;
}

/* 面包屑导航 */
.el-breadcrumb {
  margin-bottom: 20px;
}

/* 内容区域 */
.content-area {
  flex: 1;
  background-color: #fff;
  padding: 20px;
  border-radius: 8px;
  box-shadow: 0 2px 12px rgba(0, 0, 0, 0.1);
  overflow-y: auto; /* 添加垂直滚动 */
}
</style>
