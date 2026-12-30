/**
 * 站点基础路由。
 *
 * 扩展方式：在本目录新建一个 <模块名>.js，默认导出同样结构的对象，会被自动加载。
 * 若新路由与 router/placeholders.js 中的占位路由 path 相同，占位路由会自动让位。
 *
 * 模块字段：
 *   order        模块排序，越小越靠前（默认 100）
 *   routes       前台路由
 *   adminRoutes  后台路由，path 以 /admin/ 开头；自动要求登录，并生成后台侧边菜单
 *
 * meta 字段：
 *   title         页面标题，也是后台菜单和面包屑的文字
 *   requiresAuth  需要登录（前台路由使用，后台路由默认开启）
 *   authCode      需要的权限码，与后端 @FcCheckAuth 一致；数组表示满足任意一个
 *   navKey        前台路由高亮哪个顶部导航，例如 '/bootcamps'
 *   icon          后台菜单图标，填 @element-plus/icons-vue 中的组件名
 *   menuGroup     后台菜单分组名，同组的菜单收进一个子菜单
 *   groupIcon     后台菜单分组图标
 *   hideInMenu    不在后台菜单中显示（如详情页）
 *   activeMenu    hideInMenu 时要高亮的菜单 path
 */
export default {
    order: 0,
    routes: [
        {
            path: '/',
            name: 'home',
            component: () => import('@/views/Home.vue')
        },
        {
            path: '/courses',
            name: 'courses',
            component: () => import('@/views/CourseList.vue')
        },
        {
            path: '/website',
            name: 'website',
            component: () => import('@/views/FcWebsite.vue')
        },
        {
            path: '/papers',
            name: 'papers',
            component: () => import('@/views/PaperList.vue')
        },
        {
            path: '/paperDetail/:id/:questionId?',
            name: 'paperDetail',
            component: () => import('@/views/PaperDetail.vue'),
            meta: {navKey: '/papers'}
        },
        {
            path: '/course/:id/:articleId?',
            name: 'course',
            component: () => import('@/views/Course.vue'),
            meta: {navKey: '/courses'}
        },
        {
            path: '/article/:id',
            name: 'article',
            component: () => import('@/views/Article.vue')
        },
        {
            path: '/editArticle',
            name: 'editArticle',
            component: () => import('@/views/EditArticle.vue'),
            meta: {title: '编辑文章', requiresAuth: true, authCode: ['article:add', 'article:edit']}
        },
    ],
    adminRoutes: [
        {
            path: '/admin/article',
            name: 'adminArticle',
            component: () => import('@/views/admin/AdminArticle.vue'),
            meta: {title: '文章管理', authCode: 'article:page', icon: 'Document'}
        },
        {
            path: '/admin/course',
            name: 'adminCourse',
            component: () => import('@/views/admin/AdminCourse.vue'),
            meta: {title: '教程管理', authCode: 'course:page', icon: 'Menu'}
        },
        {
            path: '/admin/website',
            name: 'adminWebSite',
            component: () => import('@/views/admin/AdminWebsite.vue'),
            meta: {title: '友链管理', authCode: 'website:page', icon: 'Connection'}
        },
        {
            path: '/admin/logs',
            name: 'adminLogs',
            component: () => import('@/views/admin/AdminLogs.vue'),
            meta: {title: '用户日志', authCode: 'logRecord:page', icon: 'Tickets'}
        },
        {
            path: '/admin/paperQue',
            name: 'adminQPaperQuestion',
            component: () => import('@/views/admin/AdminPaperQuestion.vue'),
            meta: {title: '题库管理', authCode: 'paper:query', icon: 'Files'}
        },
        {
            path: '/admin/user',
            name: 'adminUser',
            component: () => import('@/views/admin/AdminUser.vue'),
            meta: {title: '用户列表', authCode: 'user:page', menuGroup: '用户管理', groupIcon: 'User'}
        },
        {
            path: '/admin/role',
            name: 'adminRole',
            component: () => import('@/views/admin/AdminRole.vue'),
            meta: {title: '角色管理', authCode: 'role:page', menuGroup: '用户管理', groupIcon: 'User'}
        },
    ]
}
