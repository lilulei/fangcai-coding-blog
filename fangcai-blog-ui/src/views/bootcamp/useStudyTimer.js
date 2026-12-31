import {onBeforeUnmount, watch} from 'vue'
import bootcampApi from '@/api/bootcampApi.js'

const REPORT_EVERY = 30
const IDLE_LIMIT = 5 * 60 * 1000
const EVENTS = ['pointermove', 'pointerdown', 'keydown', 'scroll', 'touchstart']

/**
 * 统计学习时长：只在页面可见且最近 5 分钟内有操作时计时，每 30 秒和离开页面时上报。
 * @param target 返回要计时的训练营 ID，返回空值时暂停
 */
export function useStudyTimer(target) {
    let camp = null
    let seconds = 0
    let lastActive = Date.now()
    const touch = () => lastActive = Date.now()
    const flush = () => {
        if (camp && seconds > 0) bootcampApi.studyTime(camp, Math.min(60, seconds)).catch(() => {})
        seconds = 0
    }
    const timer = setInterval(() => {
        if (!camp || document.visibilityState !== 'visible' || Date.now() - lastActive > IDLE_LIMIT) return
        if (++seconds >= REPORT_EVERY) flush()
    }, 1000)
    const onHide = () => document.visibilityState === 'hidden' && flush()

    watch(target, (id) => {
        if ((id || null) === camp) return
        flush()
        camp = id || null
        touch()
    }, {immediate: true})
    EVENTS.forEach(e => window.addEventListener(e, touch, {passive: true}))
    document.addEventListener('visibilitychange', onHide)
    onBeforeUnmount(() => {
        flush()
        clearInterval(timer)
        EVENTS.forEach(e => window.removeEventListener(e, touch))
        document.removeEventListener('visibilitychange', onHide)
    })
}
