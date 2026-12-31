import axiosInst from "./axiosInst.js";


const loginByName = (loginReq = {}) => {
    return axiosInst.post("/login/loginByName", loginReq);
}
const loginByWxCode = (loginReq = {}) => {
    return axiosInst.post("/login/loginByWxCode", loginReq);
}
const getUserInfo = () => {
    return axiosInst.get("/login/getUser")
}
const logout = () => {
    return axiosInst.put("/login/logout", {}, {silent: true})
}

const editUser =(editUserReq = {})=>{
    return axiosInst.put("/user/editUser",editUserReq)

}
const exchangeVip = (token) => {
    return axiosInst.put(`/user/exchangeVip/${token}`)
}

const pageUser = (pageReq = {}) => {
    return axiosInst.post("/user/page", pageReq) 
}

const uptUserStatus = (userId, enabled) => {
    return axiosInst.put(`/user/status/${userId}/${enabled}`)
}

const listRoles = (userId) => {
    return axiosInst.get(`/user/${userId}/roles`)
}

const saveRoles = (userId, roleIds) => {
    return axiosInst.put(`/user/${userId}/roles`, {roleIds})
}

const resetPassword = (userId, password) => {
    return axiosInst.put(`/user/${userId}/password`, {password})
}

const bootcampOptions = () => {
    return axiosInst.get('/user/bootcamp-options')
}

const listBootcamps = (userId) => {
    return axiosInst.get(`/user/${userId}/bootcamps`)
}

const saveBootcamps = (userId, bootcampIds) => {
    return axiosInst.put(`/user/${userId}/bootcamps`, {bootcampIds})
}

export default {
    loginByName,
    loginByWxCode,
    getUserInfo,
    logout,
    editUser,
    exchangeVip,
    pageUser,
    uptUserStatus,
    listRoles,
    saveRoles,
    resetPassword,
    bootcampOptions,
    listBootcamps,
    saveBootcamps
}