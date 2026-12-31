import {isValidId, percent, useReload} from '@/views/bootcamp/useBootcamp.js'
import {userContextStore} from '@/stores/UserContextStore.js'

export {countdownText, isValidId, percent, useLoader} from '@/views/bootcamp/useBootcamp.js'

export const PAPER_TYPES = {1: '综合知识', 2: '案例真题', 3: '论文真题', 4: '专题分类'}
export const TYPE_NAMES = {0: '问答题', 1: '单选题', 2: '多选题'}
export const MODE_NAMES = {1: '试卷练习', 2: '每日一练', 3: '错题重练'}
export const RESULT_NAMES = {0: '回答错误', 1: '回答正确', 2: '已提交', 3: '已保存，交卷后公布对错'}
export const RESULT_CLASS = {0: 'wrong', 1: 'right', 2: 'done', 3: 'done'}

export const isChoice = (type) => type === 1 || type === 2
export const optionKey = (i) => String.fromCharCode(65 + i)
export const splitKeys = (s) => s ? s.split(',') : []
export const showKeys = (s) => splitKeys(s).join('、') || '—'

/** 正确率只统计由服务端判分的选择题 */
export const accuracy = (r) => {
    const graded = (r?.correctCount || 0) + (r?.wrongCount || 0)
    return graded ? `${percent(r.correctCount, graded)}%` : '—'
}

/** 读取地址栏中的可选 ID 参数 */
export const queryId = (value, message = '科目不存在') => {
    if (value === undefined || value === '') return undefined
    if (!isValidId(value)) throw new Error(message)
    return Number(value)
}

export const requireId = (value, message = '刷题记录不存在') => {
    if (!isValidId(value)) throw new Error(message)
    return Number(value)
}

export const withCate = (path, cateId) => ({path, query: cateId ? {cateId} : {}})

/** 受保护页面：退出登录后不再发请求 */
export function useAuthReload(load, deps) {
    const userStore = userContextStore()
    return useReload(() => {
        if (userStore.isLogin()) load()
    }, deps)
}
