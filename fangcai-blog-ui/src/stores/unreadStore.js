import {ref} from 'vue'
import communityApi from '@/api/communityApi.js'

/** 顶栏和个人中心共用的未读站内信数 */
export const unreadCount = ref(0)
let seq = 0

export async function refreshUnread(loggedIn = true) {
    const current = ++seq
    if (!loggedIn) {
        unreadCount.value = 0
        return
    }
    try {
        const n = await communityApi.unread()
        if (current === seq) unreadCount.value = n || 0
    } catch (e) {
        // 角标加载失败不影响页面
    }
}
