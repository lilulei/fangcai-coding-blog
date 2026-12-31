const navKey = '/bootcamps'

export default {
    order: 20,
    routes: [
        {
            path: '/bootcamps',
            name: 'bootcamps',
            component: () => import('@/views/bootcamp/BootcampList.vue'),
            meta: {title: '训练营', navKey, requiresAuth: true}
        },
        {
            path: '/bootcamp/:id',
            name: 'bootcamp',
            component: () => import('@/views/bootcamp/BootcampHome.vue'),
            meta: {title: '训练营首页', navKey, requiresAuth: true}
        },
        {
            path: '/bootcamp/:id/tutorial/:articleId?',
            name: 'bootcampTutorial',
            component: () => import('@/views/bootcamp/BootcampTutorial.vue'),
            meta: {title: '训练营教程', navKey, requiresAuth: true}
        },
        {
            path: '/learn-card/:id/:articleId?',
            name: 'learnCard',
            component: () => import('@/views/bootcamp/LearnCardDetail.vue'),
            meta: {title: '知识卡片', navKey, requiresAuth: true}
        },
        {
            path: '/anki-review',
            name: 'ankiReview',
            component: () => import('@/views/bootcamp/AnkiReview.vue'),
            meta: {title: 'Anki 复习', navKey, requiresAuth: true}
        },
        {
            path: '/learn-community',
            name: 'learnCommunity',
            component: () => import('@/views/bootcamp/PunchFeed.vue'),
            meta: {title: '打卡动态', navKey, requiresAuth: true}
        },
    ],
    adminRoutes: [
        {
            path: '/admin/bootcamp',
            name: 'adminBootcamp',
            component: () => import('@/views/admin/AdminBootcamp.vue'),
            meta: {title: '训练营管理', authCode: 'bootcamp:page', icon: 'Flag'}
        },
        {
            path: '/admin/learn-card',
            name: 'adminLearnCard',
            component: () => import('@/views/admin/AdminLearnCard.vue'),
            meta: {title: '知识卡片管理', authCode: 'learnCard:page', icon: 'Postcard'}
        },
    ]
}
