import {createRouter, createWebHistory} from "vue-router"
import {ElMessage} from "element-plus";
import {userContextStore} from "@/stores/UserContextStore.js";
import {adminRoutes, canAccess, firstAdminPath, frontRoutes, needsLogin, placeholderRoutes} from "./registry.js";


const routes = [
    ...frontRoutes,
    ...placeholderRoutes,
    ...adminRoutes,
    {
        // 后台入口，由守卫跳到第一个有权限的菜单
        path: '/admin',
        name: 'admin',
        component: () => import('@/views/404.vue'),
        meta: {requiresAuth: true, isAdmin: true}
    },
    {
        path: '/404',
        name: '404',
        component: () => import('@/views/404.vue')
    },

    // 添加以下配置来处理所有不存在的路径
    {
        path: '/:pathMatch(.*)*',  // 捕获所有未定义的路由
        redirect: '/404',         // 重定向到首页或你指定的页面
    }

]

const indexRouter = createRouter({
    history: createWebHistory(),
    routes
})

/** 未登录访问受保护页面：回到首页并弹出登录框，登录后跳回原地址 */
export const loginRedirectLocation = (fullPath) => {
    userContextStore().openLoginDialog(fullPath)
    return {path: '/', replace: true}
}

indexRouter.beforeEach(async (to) => {
    if (!needsLogin(to)) {
        return true
    }
    const userStore = userContextStore()
    // 等待后端确认登录态，不直接信任本地缓存
    await userStore.ensureContext()

    if (!userStore.isLogin()) {
        return loginRedirectLocation(to.fullPath)
    }
    if (to.name === 'admin') {
        const target = firstAdminPath(userStore)
        if (target) {
            return {path: target, replace: true}
        }
    } else if (canAccess(to, userStore)) {
        return true
    }
    ElMessage.warning('你还没有访问该页面的权限，已返回首页')
    return {path: '/', replace: true}
})

export default indexRouter
