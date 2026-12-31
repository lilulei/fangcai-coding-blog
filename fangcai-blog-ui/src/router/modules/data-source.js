export default {
    order: 45,
    routes: [],
    adminRoutes: [
        {
            path: '/admin/data-source',
            name: 'adminDataSource',
            component: () => import('@/views/admin/AdminDataSource.vue'),
            meta: {title: '数据来源', authCode: 'dataSource:page', icon: 'Coin'},
        },
    ],
}
