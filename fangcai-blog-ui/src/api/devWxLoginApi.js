import axiosInst from "./axiosInst.js";

// 本地开发用的微信登录模拟。只能在 import.meta.env.DEV 分支内动态引入，避免进入生产构建。
const isEnabled = () => {
    return axiosInst.get("/login/devWxLoginEnabled", {}, {silent: true})
}
const getCode = (alias) => {
    return axiosInst.post("/dev/wx-login/code", {alias})
}

export default {
    isEnabled,
    getCode
}
