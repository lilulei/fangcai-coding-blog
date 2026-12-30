import axiosInst from "./axiosInst.js";

const list = () => axiosInst.get("/role/list")
const add = (req) => axiosInst.post("/role", req)
const edit = (req) => axiosInst.put("/role", req)
const uptStatus = (id, enabled) => axiosInst.put(`/role/status/${id}/${enabled}`)
const menus = (id) => axiosInst.get(`/role/${id}/menus`)
const saveMenus = (id, menuIds) => axiosInst.put(`/role/${id}/menus`, {menuIds})
const del = (id) => axiosInst.del(`/role/${id}`)
const menuList = () => axiosInst.get("/menu/list")

export default {
    list,
    add,
    edit,
    uptStatus,
    menus,
    saveMenus,
    del,
    menuList,
}
