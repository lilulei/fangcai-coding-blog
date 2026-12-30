import {ElMessageBox} from 'element-plus'

export {isValidId, percent, useLoader} from '@/views/bootcamp/useBootcamp.js'
export {useAuthReload} from '@/views/practice/usePractice.js'

export const TARGET = {article: 1, card: 2, question: 3, chat: 4, message: 5}
export const TARGET_NAMES = {1: '文章', 2: '知识卡片', 3: '题目', 4: 'AI会话', 5: 'AI回复'}
export const COMMENT_STATUS = {0: ['待审核', 'warning'], 1: ['已公开', 'success'], 2: ['已隐藏', 'info']}
export const MESSAGE_TYPES = {1: '系统通知', 2: '评论回复'}
export const POINT_RULES = {
    checkin: '每日签到', punch: '训练营打卡', learn_card: '学完知识卡片',
    daily_practice: '完成每日一练', comment: '发表评论', ai_chat: 'AI 对话',
}

export const confirmAction = (message, okText = '删除') =>
    ElMessageBox.confirm(message, '操作确认', {type: 'warning', confirmButtonText: okText, cancelButtonText: '取消'})
        .then(() => true, () => false)

/** 执行写操作；失败提示由请求拦截器展示 */
export async function attempt(action) {
    try {
        await action()
        return true
    } catch (e) {
        return false
    }
}

export const shortTime = (t) => (t || '').slice(0, 16)
