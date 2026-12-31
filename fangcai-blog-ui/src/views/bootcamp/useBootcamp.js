import {onMounted, ref, watch} from 'vue'
import {userContextStore} from '@/stores/UserContextStore.js'

export const isValidId = (id) => /^[1-9]\d{0,8}$/.test(String(id ?? ''))

export const percent = (done, total) => total ? Math.round(done * 100 / total) : 0

export const monthDay = (d) => {
    const [, m, day] = (d || '').split('-')
    return m ? `${Number(m)}月${Number(day)}日` : ''
}

export const countdownText = (days) => {
    if (days === null || days === undefined) return '未设置考试日期'
    if (days > 0) return `距考试 ${days} 天`
    return days === 0 ? '今天考试' : '考试已结束'
}

/**
 * 加载页面数据，只采用最后一次请求的结果，避免快速切换时旧数据覆盖新数据。
 */
export function useLoader(fetcher) {
    const data = ref(null)
    const loading = ref(true)
    const error = ref('')
    let seq = 0

    const load = async ({keep = false} = {}) => {
        const current = ++seq
        if (!keep) {
            data.value = null
            loading.value = true
        }
        error.value = ''
        try {
            const result = await fetcher()
            if (current === seq) data.value = result
        } catch (e) {
            if (current === seq) error.value = e?.message || '加载失败，请稍后重试'
        } finally {
            if (current === seq) loading.value = false
        }
    }
    return {data, loading, error, load}
}

/** 首次进入、依赖变化以及登录用户变化时重新加载 */
export function useReload(load, deps = () => []) {
    const userStore = userContextStore()
    const ready = ref(false)
    onMounted(async () => {
        await userStore.ensureContext()
        ready.value = true
    })
    watch(() => ready.value ? JSON.stringify([userStore.userContext.id, ...deps()]) : null, (key) => {
        if (key !== null) load()
    })
    return userStore
}
