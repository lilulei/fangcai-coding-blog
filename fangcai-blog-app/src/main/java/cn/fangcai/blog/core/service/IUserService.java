package cn.fangcai.blog.core.service;


import cn.fangcai.blog.core.model.req.UserEditReq;
import cn.fangcai.blog.core.model.req.UserLoginReq;
import cn.fangcai.blog.core.model.req.UserPageReq;
import cn.fangcai.blog.core.model.res.UserRes;
import cn.fangcai.common.model.dto.FcPageRes;

import java.util.List;

/**
 * <p>
 * 用户表 服务类
 * </p>
 *
 * @author MouFangCai
 * @since 2023-03-21
 */
public interface IUserService {

    UserRes getById(Integer userId);

    UserRes getByLoginName(String loginName);

    UserRes loginByName(UserLoginReq loginReq);

    UserRes loginByWxCode(String wxCode);

    UserRes register(String loginName, String wxOpenId, String password);

    /**
     * 给默认账号补上超级管理员和未过期会员。已有角色不重复插入，已有更长的会员期不改短。
     */
    void ensureDefaultAdminAccess(String loginName);

    Boolean editUser(UserEditReq uptReq);

    // 新增分页查询用户方法
    FcPageRes<UserRes> pageUser(UserPageReq pageReq);

    // 新增更新用户状态方法
    Boolean uptUserStatus(Integer userId, Boolean enabled);

    List<Integer> listRoleIds(Integer userId);

    Boolean saveRoles(Integer userId, List<Integer> roleIds);

    Boolean resetPassword(Integer userId, String password);
}
