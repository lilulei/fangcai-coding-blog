const page = (path, name, title, component, extra = {}) =>
    ({path, name, component, meta: {title, requiresAuth: true, ...extra}})
const navKey = '/thesis'
const ai = (path, name, title, authCode, component) =>
    ({path, name, component, meta: {title, authCode, menuGroup: 'AI 管理', groupIcon: 'MagicStick'}})

export default {
    order: 50,
    routes: [
        page('/thesis', 'thesis', '论文写作', () => import('@/views/studio/ThesisList.vue'), {navKey}),
        page('/thesis/projects', 'thesisProjects', '论文项目', () => import('@/views/studio/ThesisProjects.vue'), {navKey}),
        {path: '/thesis/project', redirect: '/thesis/projects', meta: {requiresAuth: true}},
        page('/thesis/reviews', 'thesisReviews', '批阅记录', () => import('@/views/studio/ThesisReviews.vue'), {navKey}),
        page('/thesis/:id', 'thesisDetail', '论文详情', () => import('@/views/studio/ThesisDetail.vue'), {navKey}),
        page('/ai-chat/:id?', 'aiChat', '秋雨 AI', () => import('@/views/studio/AiChat.vue'), {navKey: '/ai-chat'}),
        {path: '/ai/chat/:id?', redirect: to => ({path: to.params.id ? `/ai-chat/${to.params.id}` : '/ai-chat', query: to.query}), meta: {requiresAuth: true}},
        page('/poster', 'poster', '海报生成', () => import('@/views/studio/PosterMaker.vue')),
    ],
    adminRoutes: [
        {path: '/admin/thesis', name: 'adminThesis', component: () => import('@/views/admin/AdminThesis.vue'),
            meta: {title: '论文批阅', authCode: 'thesis:page', icon: 'EditPen'}},
        ai('/admin/ai-model', 'adminAiModel', '模型配置', 'aiModel:page', () => import('@/views/admin/AdminAiModel.vue')),
        ai('/admin/ai-prompt', 'adminAiPrompt', 'Prompt 管理', 'aiPrompt:page', () => import('@/views/admin/AdminAiPrompt.vue')),
        ai('/admin/ai-skill', 'adminAiSkill', '技能管理', 'aiSkill:page', () => import('@/views/admin/AdminAiSkill.vue')),
        ai('/admin/ai-reply', 'adminAiReply', '回复模板', 'aiReply:page', () => import('@/views/admin/AdminAiReply.vue')),
        ai('/admin/ai-grading', 'adminAiGrading', '阅卷审核', 'aiGrading:page', () => import('@/views/admin/AdminAiGrading.vue')),
    ]
}
