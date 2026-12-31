import axiosInst from "./axiosInst.js";

// 页面加载类请求由页面内的错误状态展示，不再弹全局提示
const quiet = {silent: true}
const base = '/community'
const cate = '/admin/knowledge-category'

export const adminCommentApi = {
    page: (req) => axiosInst.post('/admin/comment/page', req, quiet),
    status: (id, status) => axiosInst.put(`/admin/comment/status/${id}/${status}`),
    remove: (id) => axiosInst.del(`/admin/comment/${id}`),
}

export const adminConfigApi = {
    list: () => axiosInst.get('/admin/site-config', {}, quiet),
    save: (key, value) => axiosInst.put('/admin/site-config', {key, value}),
    reset: (key) => axiosInst.del(`/admin/site-config/${encodeURIComponent(key)}`),
}

export const adminMediaApi = {
    page: (req) => axiosInst.post('/admin/media/page', req, quiet),
    limits: () => axiosInst.get('/admin/media/limits', {}, quiet),
    detail: (id) => axiosInst.get(`/admin/media/${id}`, {}, quiet),
    upload: (file) => {
        const form = new FormData()
        form.append('file', file)
        return axiosInst.post('/admin/media', form, {headers: {'Content-Type': 'multipart/form-data'}, timeout: 60000})
    },
    convert: (file) => {
        const form = new FormData()
        form.append('file', file)
        return axiosInst.post('/admin/media/markdown', form, {headers: {'Content-Type': 'multipart/form-data'}, timeout: 180000})
    },
    remove: (id) => axiosInst.del(`/admin/media/${id}`),
}

export const adminCategoryApi = {
    page: (req) => axiosInst.post(`${cate}/page`, req, quiet),
    add: (req) => axiosInst.post(cate, req),
    edit: (req) => axiosInst.put(cate, req),
    status: (id, status) => axiosInst.put(`${cate}/status/${id}/${status}`),
    remove: (id) => axiosInst.del(`${cate}/${id}`),
}

/** 媒体地址由后端返回站内路径，直连后端时补上后端地址 */
export const mediaUrl = (url) => !url || /^https?:\/\//.test(url) ? (url || '') : (import.meta.env.VITE_API_URL || '') + url

/** 封面和站点图片：上传后的媒体地址走 mediaUrl，站内静态图和外部地址保持原样 */
export const pictureSrc = (url) => {
    if (!url) return ''
    if (url.includes('/community/public/media/')) return mediaUrl(url)
    return url
}

/** 给列表项补上评论数；失败时不影响列表展示 */
export async function fillCommentCounts(kind, list) {
    const ids = list.map(i => i.id).filter(Boolean).slice(0, 50)
    if (!ids.length) return
    const counts = await axiosInst.get(`${base}/public/comment-counts/${kind}`, {ids: ids.join(',')}, quiet).catch(() => ({}))
    list.forEach(i => i.commentCount = counts?.[i.id] || 0)
}

export default {
    interaction: (type, id, params) => axiosInst.get(`${base}/public/interaction/${type}/${id}`, params, quiet),
    addComment: (req) => axiosInst.post(`${base}/comments`, req),
    deleteComment: (id) => axiosInst.del(`${base}/comments/${id}`),
    myComments: (params) => axiosInst.get(`${base}/comments`, params, quiet),
    favorite: (type, id, on, remark) => axiosInst.put(`${base}/favorites/${type}/${id}/${on}`, {},
        remark == null || remark === '' ? {} : {params: {remark}}),
    myFavorites: (params) => axiosInst.get(`${base}/favorites`, params, quiet),

    messages: (params) => axiosInst.get(`${base}/messages`, params, quiet),
    unread: () => axiosInst.get(`${base}/messages/unread`, {}, quiet),
    read: (id) => axiosInst.put(`${base}/messages/${id}/read`),
    readAll: () => axiosInst.put(`${base}/messages/read-all`),
    deleteMessage: (id) => axiosInst.del(`${base}/messages/${id}`),

    points: () => axiosInst.get(`${base}/points`, {}, quiet),
    checkin: () => axiosInst.post(`${base}/points/checkin`),
    pointsRecords: (params) => axiosInst.get(`${base}/points/records`, params, quiet),

    profile: () => axiosInst.get(`${base}/profile`, {}, quiet),
    saveProfile: (req) => axiosInst.put(`${base}/profile`, req),

    categories: () => axiosInst.get(`${base}/categories`, {}, quiet),
    mindMaps: (params) => axiosInst.get(`${base}/mind-maps`, params, quiet),
    mindMap: (id) => axiosInst.get(`${base}/mind-maps/${id}`, {}, quiet),
    createMindMap: (req) => axiosInst.post(`${base}/mind-maps`, req),
    updateMindMap: (req) => axiosInst.put(`${base}/mind-maps`, req),
    deleteMindMap: (id) => axiosInst.del(`${base}/mind-maps/${id}`),
}
