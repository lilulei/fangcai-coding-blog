export {attempt, confirmAction, isValidId, shortTime, useAuthReload, useLoader} from '@/views/community/useCommunity.js'

export const THESIS_STATUS = {0: ['编辑中', 'info'], 1: ['批阅中', 'warning'], 2: ['已批阅', 'success']}
export const GRADING_STATUS = {0: ['待审核', 'warning'], 1: ['已通过', 'success'], 2: ['已驳回', 'danger'], 3: ['已失效', 'info']}
export const SCENES = {chat: '对话', grading: '阅卷'}
// 与后端 ThesisService 一致
export const MIN_SUBMIT_WORDS = 100
export const countWords = (s) => Array.from(s || '').filter(c => !/\s/.test(c)).length
