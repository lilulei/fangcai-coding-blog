/**
 * 尚未实现的模块的占位路由，避免导航和首页入口进入 404。
 * 在 router/modules/ 中注册相同 path 后，这里对应的占位会自动失效。
 */
const placeholder = (path, title, navKey) => ({
    path,
    name: `placeholder:${path}`,
    component: () => import('@/views/ComingSoon.vue'),
    meta: {title, navKey, placeholder: true}
})

export default [
    placeholder('/bootcamps', '训练营', '/bootcamps'),
    placeholder('/daily-practice', '每日刷题', '/papers'),
]
