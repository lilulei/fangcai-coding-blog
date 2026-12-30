/**
 * 尚未实现的模块的占位路由，避免导航和首页入口进入 404。
 * 在 router/modules/ 中注册相同 path 后，这里对应的占位会自动失效。
 * 目前没有待实现的入口。需要时按 [path, title, navKey] 填入 entries。
 */
const entries = []

export default entries.map(([path, title, navKey]) => ({
    path,
    name: `placeholder:${path}`,
    component: () => import('@/views/ComingSoon.vue'),
    meta: {title, navKey, placeholder: true}
}))
