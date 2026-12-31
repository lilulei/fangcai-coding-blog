package cn.fangcai.blog.core.service;

import cn.fangcai.blog.core.model.req.RoleSaveReq;
import cn.fangcai.blog.core.model.res.RoleRes;

import java.util.List;
import java.util.Set;

/**
 * <p>
 * 角色信息（带角色权限关系） 服务类
 * </p>
 *
 * @author MouFangCai
 * @since 2024-10-25
 */
public interface IRoleService {

    Boolean delById(Integer id);

    Set<String> listAuthCode(List<Integer> roleIds);

    List<RoleRes> listAll();

    Integer save(RoleSaveReq req);

    Boolean uptStatus(Integer id, Boolean enabled);

    List<Integer> listMenuIds(Integer roleId);

    Boolean saveMenus(Integer roleId, List<Integer> menuIds);
}
