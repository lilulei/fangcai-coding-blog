import {ElMessage} from 'element-plus'
import {adminMediaApi, mediaUrl} from '@/api/communityApi.js'

/** Markdown 编辑器插图：上传到当前存储，失败时给出原因 */
export async function uploadMarkdownImages(files, callback) {
    const urls = []
    try {
        for (const file of files) {
            const saved = await adminMediaApi.upload(file)
            urls.push({url: mediaUrl(saved.url), alt: file.name, title: file.name})
        }
        callback(urls)
    } catch (e) {
        ElMessage.error(e.message || '图片上传失败')
    }
}

export const mdFooters = ['markdownTotal', '=', 'scrollSwitch']
