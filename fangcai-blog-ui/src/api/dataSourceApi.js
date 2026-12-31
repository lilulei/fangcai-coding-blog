import axios from 'axios'
import axiosInst from './axiosInst.js'

const quiet = {silent: true}

export const dataSourceApi = {
    list: () => axiosInst.get('/admin/data-source', {}, quiet),
    save: (req) => axiosInst.post('/admin/data-source', req),
    remove: (id) => axiosInst.del(`/admin/data-source/${id}`),
    records: (req) => axiosInst.post('/admin/data-source/records', req, quiet),
    async exportFile(code) {
        const base = axiosInst.axiosInst.defaults.baseURL || '/api'
        const res = await axios.get(`${base}/admin/data-source/export`, {
            params: {code, t: Date.now()},
            responseType: 'blob',
            withCredentials: true,
            timeout: 180000,
            headers: {'Cache-Control': 'no-cache'},
        })
        const blob = res.data
        const text = await blob.text()
        let payload
        try {
            payload = JSON.parse(text)
        } catch (e) {
            throw new Error('导出失败')
        }
        if (!payload || payload.live !== true || !payload.tables || !payload.counts) {
            throw new Error(payload?.message || '导出失败')
        }
        const header = res.headers['content-disposition'] || ''
        const matched = /filename\*=UTF-8''([^;]+)|filename="([^"]+)"/.exec(header)
        const filename = decodeURIComponent(matched?.[1] || matched?.[2] || `qiuyu-${code}.json`)
        const fileBlob = new Blob([text], {type: 'application/json;charset=UTF-8'})
        const url = URL.createObjectURL(fileBlob)
        const a = document.createElement('a')
        a.href = url
        a.download = filename
        a.click()
        URL.revokeObjectURL(url)
        return filename
    },
}
