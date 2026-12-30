import axiosInst from "./axiosInst.js";

// 页面加载类请求由页面内的错误状态展示，不再弹全局提示
const quiet = {silent: true}
const pub = '/bootcamp/public'
const study = '/bootcamp/study'
const adminBc = '/admin/bootcamp'
const adminCard = '/admin/learn-card'

const crud = (base) => ({
    page: (req) => axiosInst.post(`${base}/page`, req, quiet),
    add: (req) => axiosInst.post(base, req),
    edit: (req) => axiosInst.put(base, req),
    status: (id, status) => axiosInst.put(`${base}/status/${id}/${status}`),
    remove: (id) => axiosInst.del(`${base}/${id}`),
})

export const adminBootcampApi = {
    ...crud(adminBc),
    courseOptions: () => axiosInst.get(`${adminBc}/course-options`),
}

export const adminLearnCardApi = {
    ...crud(adminCard),
    bootcampOptions: () => axiosInst.get(`${adminCard}/bootcamp-options`),
    articleOptions: (bootcampId) => axiosInst.get(`${adminCard}/article-options/${bootcampId}`),
}

export default {
    list: () => axiosInst.get(`${pub}/list`, {}, quiet),
    detail: (id) => axiosInst.get(`${pub}/${id}`, {}, quiet),
    cards: (id, params = {}) => axiosInst.get(`${pub}/${id}/cards`, params, quiet),
    todayCards: (id) => axiosInst.get(`${pub}/${id}/today-cards`, {}, quiet),
    tutorial: (id) => axiosInst.get(`${pub}/${id}/tutorial`, {}, quiet),
    cardDetail: (id) => axiosInst.get(`${pub}/card/${id}`, {}, quiet),
    // 正文沿用文章公开接口，阅读限制由后端统一处理
    article: (id) => axiosInst.get(`/article/public/${id}`, {}, quiet),

    join: (id) => axiosInst.post(`${study}/${id}/join`),
    markLearned: (cardId, learned) => axiosInst.put(`${study}/card/${cardId}/learned/${learned}`),
    markArticleLearned: (cardId, articleId, learned) => axiosInst.put(`${study}/card/${cardId}/article/${articleId}/learned/${learned}`),
    startCard: (cardId) => axiosInst.post(`${study}/card/${cardId}/start`, {}, quiet),
    studyTime: (id, seconds) => axiosInst.post(`${study}/${id}/study-time`, {seconds}, quiet),
    learnStats: (id) => axiosInst.get(`${study}/${id}/learn-stats`, {}, quiet),
    punchStats: (id) => axiosInst.get(`${study}/${id}/punch-stats`, {}, quiet),
    punchFeed: (id, mine) => axiosInst.get(`${study}/${id}/punch-feed`, {mine}, quiet),
    punch: (id, note) => axiosInst.post(`${study}/${id}/punch`, {note}),
    ankiStats: (id) => axiosInst.get(`${study}/${id}/anki-stats`, {}, quiet),
    ankiQueue: (id, params) => axiosInst.get(`${study}/${id}/anki-queue`, params, quiet),
    review: (ankiCardId, rating) => axiosInst.post(`${study}/anki-review`, {ankiCardId, rating}),
}
