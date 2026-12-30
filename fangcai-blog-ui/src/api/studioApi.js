import axiosInst from "./axiosInst.js";

// 页面加载类请求由页面内的错误状态展示，不再弹全局提示
const quiet = {silent: true}
// 略长于后端调用模型的 90 秒超时
const slow = {timeout: 100000}

const crud = (base) => ({
    page: (req) => axiosInst.post(`${base}/page`, req, quiet),
    add: (req) => axiosInst.post(base, req),
    edit: (req) => axiosInst.put(base, req),
    status: (id, status) => axiosInst.put(`${base}/status/${id}/${status}`),
    remove: (id) => axiosInst.del(`${base}/${id}`),
})

export const adminThesisApi = {
    page: (req) => axiosInst.post('/admin/thesis/page', req, quiet),
    detail: (id) => axiosInst.get(`/admin/thesis/${id}`),
    column: () => axiosInst.get('/admin/thesis/column'),
    saveColumn: (courseId) => axiosInst.put('/admin/thesis/column', {courseId}),
    review: (req) => axiosInst.put('/admin/thesis/review', req),
}

export const adminAiModelApi = {
    ...crud('/admin/ai-model'),
    service: () => axiosInst.get('/admin/ai-model/service', {}, quiet),
}
export const adminAiPromptApi = crud('/admin/ai-prompt')
export const adminAiSkillApi = {
    ...crud('/admin/ai-skill'),
    options: () => axiosInst.get('/admin/ai-skill/options'),
}
export const adminAiGradingApi = {
    page: (req) => axiosInst.post('/admin/ai-grading/page', req, quiet),
    options: () => axiosInst.get('/admin/ai-grading/options', {}, quiet),
    detail: (id) => axiosInst.get(`/admin/ai-grading/${id}`),
    generate: (req) => axiosInst.post('/admin/ai-grading/generate', req, slow),
    approve: (req) => axiosInst.put('/admin/ai-grading/approve', req),
    reject: (req) => axiosInst.put('/admin/ai-grading/reject', req),
}

export const thesisApi = {
    projects: () => axiosInst.get('/thesis/projects', {}, quiet),
    createProject: (req) => axiosInst.post('/thesis/projects', req),
    updateProject: (req) => axiosInst.put('/thesis/projects', req),
    deleteProject: (id) => axiosInst.del(`/thesis/projects/${id}`),
    column: () => axiosInst.get('/thesis/column', {}, quiet),
    stats: () => axiosInst.get('/thesis/stats', {}, quiet),
    list: (params) => axiosInst.get('/thesis/list', params, quiet),
    detail: (id) => axiosInst.get(`/thesis/${id}`, {}, quiet),
    create: (req) => axiosInst.post('/thesis', req),
    update: (req) => axiosInst.put('/thesis', req),
    submit: (id) => axiosInst.put(`/thesis/${id}/submit`),
    reopen: (id) => axiosInst.put(`/thesis/${id}/reopen`),
    remove: (id) => axiosInst.del(`/thesis/${id}`),
}

export const posterCourses = () => axiosInst.post('/article/public/course/page', {page: 1, pageSize: 50}, quiet)

export const aiApi = {
    status: () => axiosInst.get('/ai/status', {}, quiet),
    usage: (params) => axiosInst.get('/ai/usage', params, quiet),
    chats: () => axiosInst.get('/ai/chats', {}, quiet),
    chat: (id) => axiosInst.get(`/ai/chats/${id}`, {}, quiet),
    send: (req) => axiosInst.post('/ai/chats/send', req, {...slow, ...quiet}),
    remove: (id) => axiosInst.del(`/ai/chats/${id}`),
}
