/**
 * 前台顶部导航与首页快捷入口。path 需在 router/modules 或 router/placeholders.js 中注册。
 */
export const navItems = [
    {path: '/', title: '首页'},
    {path: '/courses', title: '教程'},
    {path: '/papers', title: '软考真题'},
    {path: '/bootcamps', title: '训练营'},
    {path: '/website', title: '资源'},
]

/** 登录用户的个人入口，显示在头像弹窗和个人中心 */
export const userEntries = [
    {path: '/user-profile', title: '个人中心', icon: 'User'},
    {path: '/messages', title: '站内信', icon: 'Bell'},
    {path: '/normal-points', title: '我的积分', icon: 'Medal'},
    {path: '/mind-map', title: '思维导图', icon: 'Share'},
    {path: '/thesis', title: '我的论文', icon: 'EditPen'},
    {path: '/ai-chat', title: 'AI 助手', icon: 'MagicStick'},
    {path: '/poster', title: '海报生成', icon: 'Picture'},
]

export const homeEntries = [
    {path: '/bootcamps', title: '训练营', desc: '按计划学习知识卡片', icon: 'Flag'},
    {path: '/courses', title: '教程专栏', desc: '成体系的系列教程', icon: 'Reading'},
    {path: '/papers', title: '软考真题', desc: '按科目练习历年试卷', icon: 'Notebook'},
    {path: '/daily-practice', title: '每日刷题', desc: '每天坚持练几道题', icon: 'Calendar'},
]
