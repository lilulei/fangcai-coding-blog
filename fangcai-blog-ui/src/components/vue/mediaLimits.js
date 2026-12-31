import {adminMediaApi} from '@/api/communityApi.js'

let pending

/** 从后端读取图片、PDF、Word 和视频的上传上限，单位字节 */
export function loadMediaLimits() {
    if (!pending) {
        pending = adminMediaApi.limits().catch((err) => {
            pending = null
            throw err
        })
    }
    return pending
}

export function limitLabel(bytes) {
    const n = Number(bytes) || 0
    if (n > 0 && n % (1024 * 1024) === 0) return `${n / (1024 * 1024)}MB`
    if (n > 0 && n % 1024 === 0) return `${n / 1024}KB`
    return `${n}B`
}

/** 超过后端上限时返回提示，否则返回空字符串 */
export function overLimitMessage(file, limits) {
    if (!file || !limits) return ''
    const video = /\.(mp4|webm)$/i.test(file.name) || (file.type || '').startsWith('video/')
    const max = video ? limits.maxVideoSize : limits.maxFileSize
    if (file.size > max) {
        return `${video ? '视频' : '文件'}不能超过 ${limitLabel(max)}`
    }
    return ''
}
