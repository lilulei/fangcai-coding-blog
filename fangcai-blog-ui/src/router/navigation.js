/**
 * 前台顶部导航与首页快捷入口。path 需在 router/modules 或 router/placeholders.js 中注册。
 */
export const navItems = [
    {path: '/', title: '首页'},
    {path: '/courses', title: '教程'},
    {path: '/papers', title: '软考真题'},
    {path: '/bootcamps', title: '训练营', to: '/bootcamps?forceList=1'},
    {path: '/thesis', title: '论文写作'},
    {path: '/ai-chat', title: '方才 AI'},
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
    {path: '/bootcamps?forceList=1', title: '训练营', icon: 'Flag', color: '#d9650b', bg: '#fff1e3'},
    {path: '/courses', title: '教程专栏', icon: 'Reading', color: '#4a7fd4', bg: '#eaf1fc'},
    {path: '/papers', title: '软考真题', icon: 'Document', color: '#2f8f8f', bg: '#e6f4f4'},
    {path: '/daily-practice', title: '每日刷题', icon: 'Calendar', color: '#4c9a4c', bg: '#eaf5ea'},
    {path: '/user-profile?tab=favorites', title: '我的收藏', icon: 'StarFilled', color: '#7a5bb5', bg: '#f1ecf9'},
    {path: '/thesis', title: '论文智能体', icon: 'EditPen', color: '#c2506a', bg: '#fbeef1'},
]
