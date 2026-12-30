const page = (path, name, title, component) => ({path, name, component, meta: {title, requiresAuth: true}})
const admin = (path, name, title, authCode, icon, component) => ({path, name, component, meta: {title, authCode, icon}})

export default {
    order: 40,
    routes: [
        page('/user-profile', 'userProfile', '个人中心', () => import('@/views/community/UserProfile.vue')),
        page('/messages', 'messages', '站内信', () => import('@/views/community/Messages.vue')),
        page('/normal-points', 'normalPoints', '我的积分', () => import('@/views/community/NormalPoints.vue')),
        page('/points-records', 'pointsRecords', '积分记录', () => import('@/views/community/PointsRecords.vue')),
        page('/mind-map', 'mindMap', '思维导图', () => import('@/views/community/MindMapList.vue')),
        page('/mind-map/:id', 'mindMapEditor', '编辑思维导图', () => import('@/views/community/MindMapEditor.vue')),
    ],
    adminRoutes: [
        admin('/admin/comment', 'adminComment', '评论管理', 'comment:page', 'ChatDotRound',
            () => import('@/views/admin/AdminComment.vue')),
        admin('/admin/knowledge-category', 'adminKnowledgeCategory', '知识分类管理', 'knowledgeCate:page', 'Collection',
            () => import('@/views/admin/AdminKnowledgeCategory.vue')),
        admin('/admin/media', 'adminMedia', '文件和视频管理', 'media:page', 'Picture',
            () => import('@/views/admin/AdminMedia.vue')),
        admin('/admin/site-config', 'adminSiteConfig', '通用配置', 'siteConfig:page', 'Setting',
            () => import('@/views/admin/AdminSiteConfig.vue')),
    ]
}
