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
export const adminAiReplyApi = {
    ...crud('/admin/ai-reply'),
    options: () => axiosInst.get('/admin/ai-reply/options'),
}
export const adminAiReplyTriggerApi = crud('/admin/ai-reply-trigger')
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
    stop: () => axiosInst.post('/ai/chats/stop', {}, quiet),
    async sendStream(req, onDelta, signal) {
        const api = import.meta.env.VITE_API_PATH || '/api'
        const base = import.meta.env.VITE_API_URL ? import.meta.env.VITE_API_URL + api : api
        const token = localStorage.getItem('token')
        const res = await fetch(`${base}/ai/chats/send-stream`, {
            method: 'POST',
            credentials: 'include',
            headers: {
                'Content-Type': 'application/json',
                Accept: 'text/event-stream',
                ...(token ? {Authorization: `Bearer ${token}`} : {}),
            },
            body: JSON.stringify(req),
            signal,
        })
        if (res.status === 401) throw new Error('请先登录')
        if (!res.ok || !res.body) throw new Error('发送失败，请稍后重试')
        const reader = res.body.getReader()
        const decoder = new TextDecoder()
        let buf = ''
        let chat = null
        let stopped = null
        const take = (block) => {
            const event = (block.match(/^event:\s*(.*)$/m) || [])[1]
            const data = (block.match(/^data:\s*(.*)$/m) || [])[1]
            if (!event || data == null) return
            let payload
            try {
                payload = JSON.parse(data)
            } catch {
                return
            }
            if (event === 'delta' && payload.text) onDelta?.(payload.text)
            if (event === 'done') chat = payload
            if (event === 'stopped') stopped = payload
            if (event === 'error') throw new Error(payload.message || '发送失败，请稍后重试')
        }
        while (true) {
            const {value, done} = await reader.read()
            buf += decoder.decode(value || new Uint8Array(), {stream: !done})
            const parts = buf.split('\n\n')
            buf = parts.pop()
            parts.forEach(take)
            if (done) break
        }
        if (buf.trim()) take(buf)
        if (stopped) {
            const err = new Error(stopped.message || '已停止生成')
            err.stopped = true
            err.partial = stopped.text || ''
            throw err
        }
        if (!chat) throw new Error('发送失败，请稍后重试')
        return chat
    },
    remove: (id) => axiosInst.del(`/ai/chats/${id}`),
}
