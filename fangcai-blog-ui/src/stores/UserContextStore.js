import {reactive, ref} from 'vue'
import {defineStore} from 'pinia'
import userApi from "@/api/userApi.js";

const emptyUser = () => ({
    id: 0,
    loginName: "",
    nickName: "",
    avatar: "",
    avatarStr: "",
    authCodeSet: [],
    isVip: false,
    vipEndTime: "",
})

/*
  定义一个基于 Pinia 的 Store
  第1个参数 web 是 useWebStore 在应用中的唯一标识符(ID)
  第2个参数是 Setup函数 或 Option对象
*/
export const userContextStore = defineStore('userContext', () => {
        //定义一个响应式对象，存储用户信息
        const userContext = reactive(emptyUser())

        // 登录弹窗状态，不持久化
        const showLoginDialog = ref(false)
        // 登录成功后要跳回的站内地址
        const loginRedirect = ref("")

        let initPromise = null
        let inflight = null
        // 每次登录态变化时递增，丢弃过期的 getUser 响应
        let version = 0

        const login = (user) => {
            version++
            if (!user || !user.id) {
                $reset()
                return
            }
            userContext.id = user.id;
            userContext.loginName = user.loginName;
            userContext.nickName = user.nickName;
            userContext.avatar = user.avatar;
            userContext.avatarStr = user.avatarStr;
            userContext.authCodeSet = user.authCodeSet || [];
            userContext.isVip = user.isVip;
            userContext.vipEndTime = user.vipEndTime;
        }
        const isLogin = () => {
            return userContext.id > 0;
        }
        // 判断是否有指定权限；传入数组时满足任意一个即可
        const hasAuthCode = (authCode) => {
            if (!isLogin() || !userContext.authCodeSet || userContext.authCodeSet.length === 0) {
                return false;
            }
            if (Array.isArray(authCode)) {
                return authCode.some(code => userContext.authCodeSet.includes(code));
            }
            return userContext.authCodeSet.includes(authCode);
        }

        const openLoginDialog = (redirect = "") => {
            if (redirect) {
                loginRedirect.value = redirect;
            }
            showLoginDialog.value = true;
        }

        const closeLoginDialog = () => {
            showLoginDialog.value = false;
            loginRedirect.value = "";
        }

        const switchLoginDialog = () => {
            openLoginDialog();
        }

        /**
         * 从后端刷新用户上下文。请求失败时保留现有状态。
         */
        const initContext = () => {
            if (inflight) {
                return inflight
            }
            const startVersion = version
            inflight = userApi.getUserInfo()
                .then(userInfo => {
                    if (startVersion === version) {
                        login(userInfo);
                    }
                })
                .catch(() => {
                })
                .finally(() => {
                    inflight = null
                })
            return inflight
        }

        /**
         * 等待应用启动后的首次登录态校验，供路由守卫使用
         */
        const ensureContext = () => {
            if (!initPromise) {
                initPromise = initContext()
            }
            return initPromise
        }

        const $reset = () => {
            version++
            Object.assign(userContext, emptyUser());
            // 清理本地存储中的持久化内容
            localStorage.removeItem('userContext');
        }

        const logout = async () => {
            try {
                await userApi.logout();
            } catch (e) {
                // 会话已失效时同样清理本地状态
            }
            $reset();
            closeLoginDialog();
        }

        return {
            userContext,
            showLoginDialog,
            loginRedirect,
            login,
            logout,
            initContext,
            ensureContext,
            isLogin,
            $reset,
            openLoginDialog,
            closeLoginDialog,
            switchLoginDialog,
            hasAuthCode
        }
    },
    {
        //持久化存储到 localStorage 中
        persist: {pick: ['userContext']}
    }
)
