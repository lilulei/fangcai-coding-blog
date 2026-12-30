import axiosInst from "./axiosInst.js";

// 页面加载类请求由页面内的错误状态展示，不再弹全局提示
const quiet = {silent: true}
const base = '/practice'

export const practiceAdminApi = {
    question: (id) => axiosInst.get(`/paper/question/${id}`),
    saveChoice: (req) => axiosInst.put('/paper/question/choice', req),
    saveExamDate: (cateId, examDate) => axiosInst.put(`/paper/cate/${cateId}/exam-date`, {examDate}),
}

export default {
    cates: () => axiosInst.get('/paper/public/cate/all', {}, quiet),
    papers: () => axiosInst.get('/paper/public/list/all', {}, quiet),
    paper: (id) => axiosInst.get(`/paper/public/detail/${id}`, {}, quiet),
    question: (id) => axiosInst.get(`/paper/public/question/${id}`, {}, quiet),

    current: (paperId) => axiosInst.get(`${base}/paper/${paperId}/current`, {}, quiet),
    daily: (cateId) => axiosInst.post(`${base}/daily`, {}, {...quiet, params: {cateId}}),
    answer: (req) => axiosInst.post(`${base}/answer`, req),
    stats: (cateId) => axiosInst.get(`${base}/stats`, {cateId}, quiet),
    records: (params) => axiosInst.get(`${base}/records`, params, quiet),
    record: (id) => axiosInst.get(`${base}/records/${id}`, {}, quiet),
    finish: (id) => axiosInst.post(`${base}/records/${id}/finish`),
    errors: (params) => axiosInst.get(`${base}/errors`, params, quiet),
    setMastered: (questionId, mastered) => axiosInst.put(`${base}/errors/${questionId}/mastered/${mastered}`),
    retry: (req) => axiosInst.post(`${base}/errors/retry`, req),
}
