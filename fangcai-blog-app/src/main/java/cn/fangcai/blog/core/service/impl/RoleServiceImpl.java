package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.consts.BlogErrorCodeEnum;
import cn.fangcai.blog.core.mapper.RoleMapper;
import cn.fangcai.blog.core.mapper.RoleMenuMapper;
import cn.fangcai.blog.core.mapper.UserRoleMapper;
import cn.fangcai.blog.core.model.entity.Menu;
import cn.fangcai.blog.core.model.entity.Role;
import cn.fangcai.blog.core.model.entity.RoleMenu;
import cn.fangcai.blog.core.model.entity.UserRole;
import cn.fangcai.blog.core.model.req.RoleSaveReq;
import cn.fangcai.blog.core.model.res.RoleRes;
import cn.fangcai.blog.core.service.IMenuService;
import cn.fangcai.blog.core.service.IRoleService;
import cn.fangcai.common.model.exception.FcBusinessException;
import cn.fangcai.starter.auth.FcAuthContext;
import cn.hutool.core.collection.CollUtil;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.HashSet;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

/**
 * <p>
 * 角色信息（带角色权限关系） 服务实现类
 * </p>
 *
 * @author MouFangCai
 * @since 2024-10-25
 */
@Service
public class RoleServiceImpl implements IRoleService {

    static final int SUPER_ADMIN_ROLE_ID = 1;
    static final int DEFAULT_ROLE_ID = 2;

    @Autowired
    private RoleRepository roleRepository;
    @Autowired
    private RoleMenuRepository roleMenuRepository;
    @Autowired
    private UserRoleRepository userRoleRepository;
    @Autowired
    private MenuRepository menuRepository;
    @Autowired
    private IMenuService menuService;


    @Override
    @Transactional
    public Boolean delById(Integer id) {
        Role role = requireRole(id);
        if (isBuiltIn(id)) {
            throw new FcBusinessException(BlogErrorCodeEnum.ROLE_PROTECTED);
        }
        long used = userRoleRepository.lambdaQuery().eq(UserRole::getRoleId, id).count();
        if (used > 0) {
            throw new FcBusinessException(BlogErrorCodeEnum.ROLE_IN_USE);
        }
        roleMenuRepository.lambdaUpdate().eq(RoleMenu::getRoleId, id).remove();
        return roleRepository.removeById(role.getId());
    }

    @Override
    public Set<String> listAuthCode(List<Integer> roleIds) {
        if (CollUtil.isEmpty(roleIds)) {
            return new HashSet<>();
        }
        List<Integer> enableRoleIds = roleRepository.lambdaQuery()
                .select(Role::getId)
                .eq(Role::getEnabled, true)
                .in(Role::getId, roleIds)
                .list()
                .stream()
                .map(Role::getId)
                .toList();
        if (CollUtil.isEmpty(enableRoleIds)) {
            return new HashSet<>();
        }
        List<Integer> meunIdList = roleMenuRepository.lambdaQuery()
                .select(RoleMenu::getMenuId)
                .in(RoleMenu::getRoleId, enableRoleIds)
                .list()
                .stream()
                .map(RoleMenu::getMenuId)
                .toList();
        return menuService.listAuthCodeByIds(meunIdList);
    }

    @Override
    public List<RoleRes> listAll() {
        List<Role> roles = roleRepository.lambdaQuery()
                .orderByAsc(Role::getOrderNum)
                .orderByAsc(Role::getId)
                .list();
        Map<Integer, Long> counts = roleMenuRepository.lambdaQuery()
                .select(RoleMenu::getRoleId)
                .list()
                .stream()
                .collect(Collectors.groupingBy(RoleMenu::getRoleId, Collectors.counting()));
        return roles.stream().map(role -> {
            RoleRes res = new RoleRes();
            res.setId(role.getId());
            res.setName(role.getName());
            res.setOrderNum(role.getOrderNum());
            res.setEnabled(role.getEnabled());
            res.setMenuCount(counts.getOrDefault(role.getId(), 0L).intValue());
            res.setBuiltIn(isBuiltIn(role.getId()));
            res.setCreateTime(role.getCreateTime());
            res.setUpdateTime(role.getUpdateTime());
            return res;
        }).toList();
    }

    @Override
    @Transactional
    public Integer save(RoleSaveReq req) {
        String name = req.getName() == null ? "" : req.getName().trim();
        if (name.isEmpty()) {
            throw new FcBusinessException(BlogErrorCodeEnum.ROLE_NAME_DUP);
        }
        Role same = roleRepository.lambdaQuery().eq(Role::getName, name).one();
        if (same != null && (req.getId() == null || !same.getId().equals(req.getId()))) {
            throw new FcBusinessException(BlogErrorCodeEnum.ROLE_NAME_DUP);
        }
        Integer operator = FcAuthContext.getUserIdAsInt();
        if (req.getId() == null) {
            Role role = new Role();
            role.setName(name);
            role.setOrderNum(req.getOrderNum() == null ? 999 : req.getOrderNum());
            role.setEnabled(req.getEnabled() == null || req.getEnabled());
            role.setOperator(operator);
            roleRepository.save(role);
            return role.getId();
        }
        Role role = requireRole(req.getId());
        if (role.getId() == SUPER_ADMIN_ROLE_ID) {
            name = role.getName();
        }
        roleRepository.lambdaUpdate()
                .eq(Role::getId, role.getId())
                .set(Role::getName, name)
                .set(Role::getOrderNum, req.getOrderNum() == null ? role.getOrderNum() : req.getOrderNum())
                .set(Role::getOperator, operator)
                .update();
        return role.getId();
    }

    @Override
    public Boolean uptStatus(Integer id, Boolean enabled) {
        Role role = requireRole(id);
        if (id == SUPER_ADMIN_ROLE_ID && Boolean.FALSE.equals(enabled)) {
            throw new FcBusinessException(BlogErrorCodeEnum.ROLE_PROTECTED);
        }
        return roleRepository.lambdaUpdate()
                .eq(Role::getId, role.getId())
                .set(Role::getEnabled, enabled)
                .set(Role::getOperator, FcAuthContext.getUserIdAsInt())
                .update();
    }

    @Override
    public List<Integer> listMenuIds(Integer roleId) {
        requireRole(roleId);
        return roleMenuRepository.lambdaQuery()
                .eq(RoleMenu::getRoleId, roleId)
                .list()
                .stream()
                .map(RoleMenu::getMenuId)
                .toList();
    }

    @Override
    @Transactional
    public Boolean saveMenus(Integer roleId, List<Integer> menuIds) {
        requireRole(roleId);
        Set<Integer> wanted = new LinkedHashSet<>();
        if (menuIds != null) {
            wanted.addAll(menuIds.stream().filter(id -> id != null).toList());
        }
        if (!wanted.isEmpty()) {
            Set<Integer> valid = menuRepository.lambdaQuery()
                    .select(Menu::getId)
                    .in(Menu::getId, wanted)
                    .list()
                    .stream()
                    .map(Menu::getId)
                    .collect(Collectors.toSet());
            if (valid.size() != wanted.size()) {
                throw new FcBusinessException(BlogErrorCodeEnum.ROLE_NOT_FOUND);
            }
        }
        if (roleId == SUPER_ADMIN_ROLE_ID) {
            Set<Integer> all = menuRepository.lambdaQuery()
                    .select(Menu::getId)
                    .eq(Menu::getEnabled, true)
                    .list()
                    .stream()
                    .map(Menu::getId)
                    .collect(Collectors.toSet());
            if (!wanted.containsAll(all)) {
                throw new FcBusinessException(BlogErrorCodeEnum.ROLE_PROTECTED);
            }
        }
        List<RoleMenu> current = roleMenuRepository.lambdaQuery()
                .eq(RoleMenu::getRoleId, roleId)
                .list();
        Set<Integer> currentIds = current.stream().map(RoleMenu::getMenuId).collect(Collectors.toSet());
        List<Integer> removeIds = current.stream()
                .filter(item -> !wanted.contains(item.getMenuId()))
                .map(RoleMenu::getId)
                .toList();
        if (!removeIds.isEmpty()) {
            roleMenuRepository.removeByIds(removeIds);
        }
        Integer operator = FcAuthContext.getUserIdAsInt();
        for (Integer menuId : wanted) {
            if (currentIds.contains(menuId)) {
                continue;
            }
            RoleMenu row = new RoleMenu();
            row.setRoleId(roleId);
            row.setMenuId(menuId);
            row.setOperator(operator);
            roleMenuRepository.save(row);
        }
        return true;
    }

    private Role requireRole(Integer id) {
        Role role = id == null ? null : roleRepository.getById(id);
        if (role == null) {
            throw new FcBusinessException(BlogErrorCodeEnum.ROLE_NOT_FOUND);
        }
        return role;
    }

    private boolean isBuiltIn(Integer id) {
        return id != null && (id == SUPER_ADMIN_ROLE_ID || id == DEFAULT_ROLE_ID);
    }


    @Repository
    static class RoleRepository extends ServiceImpl<RoleMapper, Role> {

    }

    @Repository
    static class RoleMenuRepository extends ServiceImpl<RoleMenuMapper, RoleMenu> {

    }

    @Repository
    static class UserRoleRepository extends ServiceImpl<UserRoleMapper, UserRole> {

    }

    @Repository
    static class MenuRepository extends ServiceImpl<cn.fangcai.blog.core.mapper.MenuMapper, Menu> {

    }
}
