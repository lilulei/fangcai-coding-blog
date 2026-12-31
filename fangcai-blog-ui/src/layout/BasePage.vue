<template>
  <!-- 头部容器 -->
  <header class="header-container">
    <div class="header-wrapper">
      <!-- 左侧 Logo 和标题 -->
      <div class="header-left" @click="selectNavigate('/')">
        <img src="/logo.jpg" alt="网站Logo" class="header-logo"/>
        <h1 class="header-title">秋雨coding</h1>
      </div>

      <!-- 导航栏（桌面端） -->
      <el-menu
          v-if="!isMobile"
          :default-active="activeIndex"
          mode="horizontal"
          :ellipsis="false"
          @select="selectNavigate"
          class="main-nav"
          style="--el-menu-active-color: #ff8721;"
      >
        <el-menu-item v-for="item in navItems" :key="item.path" :index="item.path">{{ item.title }}</el-menu-item>
      </el-menu>

      <!-- 导航栏（手机端） -->
      <el-dropdown v-else class="mobile-nav" trigger="click">
        <el-button text class="mobile-nav-button">
          导航
        </el-button>
        <template #dropdown>
          <el-dropdown-menu>
            <el-dropdown-item v-for="item in navItems" :key="item.path" @click="selectNavigate(item.path)">
              {{ item.title }}
            </el-dropdown-item>
          </el-dropdown-menu>
        </template>
      </el-dropdown>

      <!-- 中央 副标题 -->
      <div class="header-center">
        <p class="header-subtitle">From Zero To Hero！</p>
      </div>

      <!-- 右侧 用户信息 -->
      <div class="header-right">
        <div class="right-item" @click="openSearch" @keyup.ctrl.k="openSearch">
          <el-input
              style="width: 96px"
              size="small"
              placeholder="搜索 ctrl+k"
              :suffix-icon="Search"
          />
        </div>
        <el-button class="right-item " v-if="!userStore.isLogin()" type="primary" @click="handleAvatarClick">登录
        </el-button>
        <router-link v-if="userStore.isLogin()" to="/messages" class="right-item message-entry"
                     title="站内信" aria-label="站内信">
          <el-badge :value="unreadCount" :hidden="!unreadCount" :max="99">
            <el-icon :size="22"><Bell/></el-icon>
          </el-badge>
        </router-link>
        <div class="avatar-container right-item" v-if="userStore.isLogin()" @click="handleAvatarClick">
          <div class="avatar-nickname-container">
            <div class="avatar-nickname-container">
              <el-avatar
                  :src="userStore.userContext.avatar"
                  class="user-avatar"
              >
                {{ userStore.userContext.avatarStr }}
              </el-avatar>
              <span v-if="userStore.userContext.isVip" class="vip-badge">VIP</span>
            </div>
            <span class="user-nickname">{{ userStore.userContext.nickName }}</span>
          </div>

        </div>
      </div>
    </div>
  </header>

  <aside class="layout-container page-content">
    <div class="layout-content-container">
      <el-row :gutter="10" :justify="'center'">
        <!-- 左侧边栏-->
        <el-col :xs="0" :sm="showLeftSidebar ? 4 : 0">
          <!-- 第二板块：动态内容 -->
          <div class="left-sidebar-dynamic">
            <slot name="left-sidebar-dynamic"></slot>
          </div>
        </el-col>
        <!-- 主要内容-->
        <el-col :xs="24" :sm="showRightSidebar && showLeftSidebar ? 15 :
         showRightSidebar || showLeftSidebar? 19:24">
          <slot name="main-content"></slot>
        </el-col>
        <!--右侧边栏-->
        <el-col :xs="0" :sm="showRightSidebar?5:0">
          <!-- 第一板块：固定内容 -->
          <div class="right-sidebar-top">
            <slot name="right-top-sidebar-dynamic">
              <h4>{{ fixedTitle }}</h4>
              <img :src="qrCodeUrl" alt="QR Code" class="qr-code"/>
            </slot>
          </div>
          <!-- 第二板块：动态内容 -->
          <div class="right-sidebar-dynamic">
            <slot name="right-sidebar-dynamic">
              <!-- 第二板块：默认内容 -->
              <div class="advertising-class">
                <h4 class="title-class">开源啦！点击图片即可直达</h4>
                <img src="/blog_msg.png" alt="QR Code" @click="clickAdvertise" class="qr-code"
                     style="border-radius: 5px"/>
                <p>QQ交流群：1092166080</p>
                <p>微信交流群，扫码即可</p>
              </div>
            </slot>
          </div>
        </el-col>
      </el-row>
    </div>
  </aside>

  <footer class="footer-container">
    <p>{{ year }} © 秋雨coding. All rights reserved. <a
        href="https://beian.miit.gov.cn"
        target="_blank"
        rel="noopener noreferrer"
    >
      [渝ICP备2023005465号-1]
    </a>
      <a href="https://beian.mps.gov.cn/#/query/webSearch?code=50022702001130" rel="noreferrer" target="_blank">
        [渝公网安备50022702001130]</a>
    </p>
  </footer>


  <!--  搜索对话框-->
  <el-dialog v-model="showSearchDialog" class="search-dialog-class" width="min(560px, 92vw)" align-center
             :show-close="false" @opened="focusSearch">
    <div class="search-tabs">
      <button type="button" :class="{active: searchMode === 'keyword'}" @click="setSearchMode('keyword')">关键词</button>
      <button type="button" :class="{active: searchMode === 'semantic'}" @click="setSearchMode('semantic')">语义</button>
    </div>
    <el-input
        ref="searchInput"
        class="search-input"
        clearable
        v-model="searchStr"
        placeholder="请输入搜索内容"
        :prefix-icon="Search"
        @input="performSearch"
    />
    <p v-if="!searchStr.trim()" class="search-hint">输入关键词或一句描述开始搜索</p>
    <div v-else-if="searchResults.length">
      <p v-for="(item, index) in searchResults"
         :key="index"
         class="search-result"
         @click="viewArticle(item)"
      >
        {{ index + 1 }}. {{ item.title }}</p>
    </div>
    <p v-else class="search-hint">没有搜索结果...</p>
  </el-dialog>

  <!-- 登录弹窗 -->
  <el-dialog v-model="showLoginDialog" title="登录享受更多权益" class="login-dialog-class" :close-on-click-modal="false"
  >
    <!-- Tab Navigation for Different Login Options -->
    <el-tabs type="card">
      <el-tab-pane label="微信登录">
        <!-- 微信二维码部分 -->
        <div style="text-align: center;">
          <component :is="DevWxLoginPanel" v-if="devWxLoginEnabled" @code="code => loginForm.wxCode = code"/>
          <template v-else>
            <p>微信扫码，关注公众号</p>
            <img :src="qrCodeUrl" alt="微信二维码" style="width: 180px; height: 180px;">
            <p>扫码后输入 <span style="color: red; font-weight: bold; font-size: 18px;">666 </span> 获取验证码</p>
          </template>
          <div style="display: flex; justify-content: center; ">
            <el-input style="width: 120px; height: 35px; margin-right: 10px;"
                      v-model="loginForm.wxCode" placeholder="输入验证码" @keydown.enter="loginByWxCode"></el-input>
            <el-button style="margin: auto 0; height: 30px;" type="primary" :loading="loggingIn" @click="loginByWxCode">登录</el-button>
          </div>
        </div>
      </el-tab-pane>

      <el-tab-pane label="账号登录">
        <!-- 用户名和密码表单 -->
        <el-form :model="loginForm" @submit.prevent>
          <!-- 用户名 -->
          <el-form-item label="账号：">
            <el-input v-model="loginForm.loginName" placeholder="输入用户名" @keydown.enter="loginByName"></el-input>
          </el-form-item>

          <!-- 密码 -->
          <el-form-item label="密码：">
            <el-input type="password" v-model="loginForm.password" placeholder="输入密码"
                      @keydown.enter="loginByName"></el-input>
          </el-form-item>
          <!-- 登录按钮 -->
          <div style="display: flex">
            <el-button style="margin: 5px auto;width: 250px;" type="primary" :loading="loggingIn" @click="loginByName">登录</el-button>
          </div>
        </el-form>
      </el-tab-pane>
    </el-tabs>

    <!-- 用户协议和隐私政策 -->
    <div style="text-align: center; margin-top: 20px;">
      登录即同意
      <el-link href="user-agreement" target="_blank">用户协议</el-link>
      和
      <el-link href="privacy-policy" target="_blank">隐私政策</el-link>
    </div>
  </el-dialog>

  <!-- 编辑用户昵称和头像弹窗 -->
  <el-dialog v-model="showEditUserDialog" title="个人信息" class="login-dialog-class" :close-on-click-modal="false">

    <!-- 头像部分 -->
    <div style="text-align: center; margin-bottom: 20px;">
      <!-- 头像预览 -->
      <div class="avatar-container" style="margin: 0 auto;">
        <el-avatar
            :src="uptUser.avatar"
            class="user-avatar"
        >
          {{ uptUser.avatarStr }}
        </el-avatar>
        <span v-if="userStore.userContext.isVip" class="vip-badge">VIP</span>
      </div>
    </div>

    <nav class="user-entries" aria-label="个人入口">
      <button v-for="item in userEntries" :key="item.path" type="button" @click="goUserEntry(item.path)">
        <el-icon :size="20"><component :is="item.icon"/></el-icon>
        <span>{{ item.title }}</span>
      </button>
    </nav>

    <!-- 昵称部分 -->
    <el-form label-width="100px">
      <!-- 用户ID显示（只读） -->
      <el-form-item label="UID：">
        <el-text style="min-width: 200px; margin-left: 12px">{{ userStore.userContext.id }}</el-text>
      </el-form-item>
      <el-form-item label="昵称：">
        <el-input v-model="uptUser.nickName" placeholder="请输入昵称" style="max-width: 300px;"></el-input>
      </el-form-item>
      <el-form-item label="头像文字：">
        <el-input v-model="uptUser.avatarStr" placeholder="请输入头像文字" style="max-width: 300px;"></el-input>
      </el-form-item>

      <!-- VIP信息显示（只读） -->
      <el-form-item label="会员状态：">
        <div style="display: flex; align-items: center;">
          <el-tag v-if="userStore.userContext.isVip" type="warning" effect="plain">VIP会员</el-tag>
          <el-tag v-else type="info" effect="plain">普通用户</el-tag>
          <span v-if="userStore.userContext.vipEndTime" style="margin-left: 50px; font-size: 13px; color: #909399;">
            到期时间: {{ formatVipEndTime(userStore.userContext.vipEndTime) }}
          </span>
        </div>
      </el-form-item>

      <!-- VIP兑换 -->
      <el-form-item label="VIP兑换：">
        <div style="display: flex; align-items: center;">
          <el-input v-model="vipToken" placeholder="请输入兑换码"
                    style="max-width: 200px; margin-right: 10px;"></el-input>
          <el-button type="warning" @click="exchangeVipToken">兑换</el-button>
        </div>
      </el-form-item>
    </el-form>

    <!-- 操作按钮 -->
    <div style="text-align: center; margin-top: 20px;">
      <el-button type="danger" plain @click="logout">退出登录</el-button>
      <el-button v-if="adminPath" @click="goAdmin">进入后台</el-button>
      <el-button @click="showEditUserDialog = false">取消</el-button>
      <el-button type="primary" @click="toEditUser()">保存</el-button>
    </div>
  </el-dialog>

  <StudyDock/>
</template>

<script setup>
import {computed, defineAsyncComponent, defineProps, nextTick, onBeforeUnmount, onMounted, reactive, ref, watch} from "vue";
import {useRoute, useRouter} from "vue-router";
import {ElMessage} from "element-plus";
import {Search} from "@element-plus/icons-vue";
import {userContextStore} from "@/stores/UserContextStore.js";
import userApi from "@/api/userApi.js";
import articleApi from "@/api/articleApi.js";
import {useMobile} from "@/components/js/UseMobile.js";
import {navItems, userEntries} from "@/router/navigation.js";
import {refreshUnread, unreadCount} from "@/stores/unreadStore.js";
import {firstAdminPath, needsLogin} from "@/router/registry.js";
import StudyDock from "@/components/vue/StudyDock.vue";

// 本地微信登录测试面板只在开发环境加载，生产构建中不包含
const DevWxLoginPanel = import.meta.env.DEV
    ? defineAsyncComponent(() => import("@/components/vue/DevWxLoginPanel.vue"))
    : null;

// 定义props
const basePageProps = defineProps({
  showRightSidebar: {
    type: Boolean,
    default: true
  },
  showLeftSidebar: {
    type: Boolean,
    default: false
  },
  fixedTitle: {
    type: String,
    default: '扫码关注，链接作者'
  },
  qrCodeUrl: {
    type: String,
    default: "/public_wechat.jpg",
  },
  showLoginEvent: {
    type: Boolean,
    default: false
  }
});

const userStore = userContextStore();

// 路由相关逻辑
const router = useRouter();
const route = useRoute();
const activeIndex = computed(() => route.meta.navKey || route.path);
const adminPath = computed(() => firstAdminPath(userStore));

// 登录弹窗状态放在 store 中，路由守卫和接口拦截器都能打开
const showLoginDialog = computed({
  get: () => userStore.showLoginDialog,
  set: (visible) => visible ? userStore.openLoginDialog() : userStore.closeLoginDialog()
});
const loggingIn = ref(false);
const devWxLoginEnabled = ref(false);

// 七项导航在较窄的桌面窗口放不下，提前切换为下拉菜单
const {isMobile} = useMobile(1080);


const loginForm = reactive({
  loginName: "",
  password: "",
  wxCode: ""
});

const showEditUserDialog = ref(false)
const uptUser = ref({
  nickName: "",
  avatarStr: ""
});

const vipToken = ref("");

const toEditUser = async () => {
  const isOk = await userApi.editUser(uptUser.value);
  if (isOk) {
    ElMessage.success("保存成功！");
    showEditUserDialog.value = false;
    userStore.initContext();
  }
}

const exchangeVipToken = async () => {
  if (!vipToken.value) {
    ElMessage.warning("请输入兑换码");
    return;
  }
  try {
    const isOk = await userApi.exchangeVip(vipToken.value);
    if (isOk) {
      ElMessage.success("VIP兑换成功！");
      userStore.initContext();
    }
  } finally {
    vipToken.value = "";
  }

}

// 格式化VIP到期时间
const formatVipEndTime = (timeStr) => {
  if (!timeStr) return '未设置';
  try {
    const date = new Date(timeStr);
    return date.toLocaleDateString('zh-CN', {year: 'numeric', month: '2-digit', day: '2-digit'});
  } catch (e) {
    return timeStr;
  }
}


const clickAdvertise = () => {
  window.open("https://gitee.com/fangcaicoding/fangcai-coding-blog", '_blank');
}

const year = new Date().getFullYear();
const showSearchDialog = ref(false);
const searchStr = ref('');
const searchResults = ref([]);
const searchInput = ref(null);
const searchMode = ref('keyword');

const focusSearch = () => {
  nextTick(() => searchInput.value?.focus());
};

const openSearch = () => {
  showSearchDialog.value = true;
  focusSearch();
};

const setSearchMode = (mode) => {
  searchMode.value = mode;
  performSearch();
};

const performSearch = async () => {
  const trimmedQuery = searchStr.value.trim();
  if (!trimmedQuery) {
    searchResults.value = [];
    return;
  }
  const req = {page: 1, pageSize: 50, title: trimmedQuery};
  if (searchMode.value === 'semantic') req.summary = trimmedQuery;
  const pagePublicArticle = await articleApi.pagePublicArticle(req);
  searchResults.value = pagePublicArticle.records;
};

const viewArticle = (article) => {
  showSearchDialog.value = false
  // 使用 vue-router 跳转到文章详情页
  if (article.courseId) {
    router.push({name: 'course', params: {id: article.courseId, articleId: article.id}})
  } else {
    router.push({name: 'article', params: {id: article.id}})
  }
}


// 监听父组件期望打开登录对话框的事件
watch(() => basePageProps.showLoginEvent, () => userStore.openLoginDialog())

if (import.meta.env.DEV) {
  watch(showLoginDialog, async (visible) => {
    if (!visible) return;
    try {
      devWxLoginEnabled.value = (await (await import("@/api/devWxLoginApi.js")).default.isEnabled()) === true;
    } catch (e) {
      devWxLoginEnabled.value = false;
    }
  }, {immediate: true})
}

const logout = async () => {
  showEditUserDialog.value = false;
  await userStore.logout();
  ElMessage.success("已退出登录");
  if (needsLogin(route)) {
    router.replace('/');
  }
};

watch(() => userStore.userContext.id, (id) => refreshUnread(id > 0), {immediate: true});

const goUserEntry = (path) => {
  showEditUserDialog.value = false;
  router.push(path);
};

const goAdmin = () => {
  showEditUserDialog.value = false;
  router.push(adminPath.value);
};

// 点击头像时触发的事件
const handleAvatarClick = () => {
  // 未登录时弹出登录对话框
  if (!userStore.isLogin()) {
    userStore.openLoginDialog();
  } else {
    // 初始化编辑用户信息
    uptUser.value = {
      avatarStr: userStore.userContext.avatarStr,
      nickName: userStore.userContext.nickName,
      avatar: userStore.userContext.avatar
    };
    showEditUserDialog.value = true;
  }
};

const emit = defineEmits(["loginSuccess"])

const doLogin = async (request) => {
  if (loggingIn.value) return;
  loggingIn.value = true;
  try {
    const userRes = await request();
    const redirect = userStore.loginRedirect;
    userStore.login(userRes)
    userStore.closeLoginDialog();
    loginForm.password = "";
    loginForm.wxCode = "";
    ElMessage.success("登录成功！");
    if (redirect) {
      router.push(redirect);
    } else {
      emit("loginSuccess");
    }
  } catch (e) {
    // 错误提示由请求拦截器统一展示
  } finally {
    loggingIn.value = false;
  }
};

// 登录逻辑
const loginByWxCode = () => doLogin(() => userApi.loginByWxCode({
  wxCode: loginForm.wxCode.trim()
}));

// 登录逻辑
const loginByName = () => doLogin(() => userApi.loginByName({
  loginName: loginForm.loginName,
  password: loginForm.password
}));

// 导航栏选择逻辑
const selectNavigate = (key) => {
  router.push(navItems.find(i => i.path === key)?.to || key);
};


onMounted(() => {
  console.log("mounted")
  // 在全局监听键盘事件
  window.addEventListener('keydown', handleKeydown);
})
onBeforeUnmount(() => {
  window.removeEventListener('keydown', handleKeydown);
})
const handleKeydown = (event) => {
  // 监听 ctrl+k 打开搜索框
  if (event.key === 'k' && event.ctrlKey) {
    // 阻止默认行为，例如浏览器的快捷键
    event.preventDefault();
    openSearch();
  }
}

</script>


<style scoped>
.message-entry {
  display: inline-flex;
  align-items: center;
  color: #606266;
}

.message-entry:hover {
  color: #ff8721;
}

.user-entries {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 8px;
  margin-bottom: 20px;
}

.user-entries button {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 6px;
  padding: 10px 4px;
  border: 1px solid #ebeef5;
  border-radius: 8px;
  background: #fafafa;
  color: #303133;
  font-size: 13px;
  cursor: pointer;
}

.user-entries button:hover {
  border-color: #ff8721;
  color: #ff8721;
}

@media (max-width: 768px) {
  /* 手机端空间有限，站内信从头像弹窗进入 */
  .message-entry {
    display: none;
  }
}

.header-left,
.header-title,
.main-nav {
  flex-shrink: 0;
  white-space: nowrap;
}

.main-nav .el-menu-item {
  padding: 0 14px;
}

.main-nav {
  padding-left: 20px;
}

.header-right {
  flex-shrink: 0;
}

.header-center {
  min-width: 0;
  padding-left: 32px;
  overflow: hidden;
  text-align: center;
}

@media (max-width: 1280px) {
  .header-center {
    visibility: hidden;
    padding-left: 0;
  }
}

@media (min-width: 769px) and (max-width: 1320px) {
  .header-center {
    display: block;
  }
}

@media (min-width: 769px) and (max-width: 1420px) {
  .header-wrapper {
    padding: 0 16px;
    box-sizing: border-box;
  }
}

@media (max-width: 768px) {
  .header-wrapper {
    max-width: none;
    padding: 0 10px;
    box-sizing: border-box;
  }

  .header-logo {
    width: 32px;
    height: 32px;
    margin-right: 6px;
  }

  .mobile-nav-button {
    padding: 8px;
  }

  .header-right {
    min-width: 0;
  }

  .right-item {
    margin-left: 6px;
  }

  .right-item .el-input {
    width: 110px !important;
  }
}

@media (min-width: 769px) and (max-width: 1200px) {
  .main-nav {
    padding-left: 10px;
  }

  .main-nav .el-menu-item {
    padding: 0 10px;
  }

  .right-item {
    margin-left: 10px;
  }
}

.avatar-container {
  position: relative;
  display: inline-block;
  cursor: pointer;
}

.avatar-nickname-container {
  display: flex;
  align-items: center;
  position: relative;
}

.search-tabs {
  display: flex;
  gap: 8px;
  margin-bottom: 12px;
}

.search-tabs button {
  border: 0;
  border-radius: 4px;
  background: #f2f3f5;
  padding: 4px 10px;
  color: #606266;
  cursor: pointer;
}

.search-tabs button.active {
  color: #fff;
  background: #409eff;
}

.search-hint {
  margin: 16px 0 0;
  color: #909399;
  font-size: 13px;
}

.user-nickname {
  margin-left: 8px;
  max-width: 80px;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
  font-size: 12px;
  font-weight: lighter;
}

.vip-badge {
  position: absolute;
  bottom: -5px;
  right: -5px;
  background-color: black;
  color: goldenrod;
  font-size: 8px;
  font-weight: bold;
  padding: 2px 4px;
  border-radius: 8px;
  box-shadow: 0 2px 4px rgba(0, 0, 0, 0.2);
  z-index: 1;
}
</style>
