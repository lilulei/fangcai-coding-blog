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
            params: {code},
            responseType: 'blob',
            withCredentials: true,
            timeout: 60000,
        })
        const blob = res.data
        const header = res.headers['content-disposition'] || ''
        const matched = /filename\*=UTF-8''([^;]+)|filename="([^"]+)"/.exec(header)
        const filename = decodeURIComponent(matched?.[1] || matched?.[2] || `qiuyu-${code}.json`)
        const url = URL.createObjectURL(blob)
        const a = document.createElement('a')
        a.href = url
        a.download = filename
        a.click()
        URL.revokeObjectURL(url)
        return filename
    },
}
