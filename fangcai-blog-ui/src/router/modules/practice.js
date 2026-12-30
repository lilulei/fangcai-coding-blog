const navKey = '/papers'

export default {
    order: 30,
    routes: [
        {
            path: '/daily-practice',
            name: 'dailyPractice',
            component: () => import('@/views/practice/DailyPractice.vue'),
            meta: {title: '每日一练', navKey, requiresAuth: true}
        },
        {
            path: '/error-questions',
            name: 'errorQuestions',
            component: () => import('@/views/practice/ErrorQuestions.vue'),
            meta: {title: '错题记录', navKey, requiresAuth: true}
        },
        {
            path: '/paper/records',
            name: 'paperRecords',
            component: () => import('@/views/practice/PracticeRecords.vue'),
            meta: {title: '刷题记录', navKey, requiresAuth: true}
        },
        {
            path: '/paper/records/:id',
            name: 'paperRecordDetail',
            component: () => import('@/views/practice/PracticeRecordDetail.vue'),
            meta: {title: '刷题记录详情', navKey, requiresAuth: true}
        },
    ],
}
