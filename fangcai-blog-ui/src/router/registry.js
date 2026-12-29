import placeholders from './placeholders.js'

const modules = Object.values(import.meta.glob('./modules/*.js', {eager: true, import: 'default'}))
    .sort((a, b) => (a.order ?? 100) - (b.order ?? 100))

export const frontRoutes = modules.flatMap(m => m.routes || [])

export const adminRoutes = modules
    .flatMap(m => m.adminRoutes || [])
    .map(route => ({...route, meta: {...route.meta, requiresAuth: true, isAdmin: true}}))

const registeredPaths = new Set([...frontRoutes, ...adminRoutes].map(route => route.path))
const registeredNames = new Set([...frontRoutes, ...adminRoutes].map(route => route.name))

export const placeholderRoutes = placeholders.filter(
    route => !registeredPaths.has(route.path) && !registeredNames.has(route.name))

export const isAdminPath = (path) => path === '/admin' || path.startsWith('/admin/')

export const needsLogin = (route) =>
    Boolean(route.meta?.requiresAuth || route.meta?.authCode || isAdminPath(route.path))

/**
 * 已登录用户能否访问该路由。
 * 后台路由未声明 authCode 时，至少要求用户拥有一项权限，避免普通用户进入空的后台。
 */
export const canAccess = (route, userStore) => {
    if (!needsLogin(route)) {
        return true
    }
    if (!userStore.isLogin()) {
        return false
    }
    if (route.meta?.authCode) {
        return userStore.hasAuthCode(route.meta.authCode)
    }
    if (route.meta?.isAdmin || isAdminPath(route.path)) {
        return (userStore.userContext.authCodeSet || []).length > 0
    }
    return true
}

const menuRoutes = adminRoutes.filter(route => !route.meta.hideInMenu)

/** 当前用户第一个可访问的后台菜单地址 */
export const firstAdminPath = (userStore) =>
    menuRoutes.find(route => canAccess(route, userStore))?.path || ''

/** 由后台路由生成侧边菜单，只保留当前用户有权限的项 */
export const buildAdminMenus = (userStore) => {
    const menus = []
    const groups = new Map()
    for (const route of menuRoutes) {
        if (!canAccess(route, userStore)) {
            continue
        }
        const {title, icon, menuGroup, groupIcon} = route.meta
        const item = {path: route.path, title: title || route.path, icon: icon || 'Document'}
        if (!menuGroup) {
            menus.push(item)
            continue
        }
        if (!groups.has(menuGroup)) {
            const group = {path: `group:${menuGroup}`, title: menuGroup, icon: groupIcon || icon || 'Menu', children: []}
            groups.set(menuGroup, group)
            menus.push(group)
        }
        groups.get(menuGroup).children.push(item)
    }
    return menus
}
