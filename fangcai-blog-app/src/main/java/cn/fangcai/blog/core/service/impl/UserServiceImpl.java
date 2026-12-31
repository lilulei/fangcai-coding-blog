package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.config.BlogAppProperties;
import cn.fangcai.blog.consts.BlogErrorCodeEnum;
import cn.fangcai.blog.core.mapper.RoleMapper;
import cn.fangcai.blog.core.mapper.UserMapper;
import cn.fangcai.blog.core.mapper.UserRoleMapper;
import cn.fangcai.blog.core.model.dto.UserAuthDto;
import cn.fangcai.blog.core.model.entity.Role;
import cn.fangcai.blog.core.model.entity.User;
import cn.fangcai.blog.core.model.entity.UserRole;
import cn.fangcai.blog.core.model.req.UserEditReq;
import cn.fangcai.blog.core.model.req.UserLoginReq;
import cn.fangcai.blog.core.model.req.UserPageReq;
import cn.fangcai.blog.core.model.res.UserRes;
import cn.fangcai.blog.core.service.ICacheService;
import cn.fangcai.blog.core.service.IRoleService;
import cn.fangcai.blog.core.service.IUserService;
import cn.fangcai.blog.mapstruct.UserConverter;
import cn.fangcai.blog.uitls.CacheKeyFactory;
import cn.fangcai.common.model.dto.FcPageRes;
import cn.fangcai.common.model.exception.FcBusinessException;
import cn.fangcai.starter.auth.FcAuthContext;
import cn.fangcai.starter.auth.dto.UserAuthInfo;
import cn.fangcai.starter.auth.service.IAuthService;
import cn.fangcai.starter.auth.utils.FcPWDUtil;
import cn.hutool.core.util.RandomUtil;
import cn.hutool.core.util.StrUtil;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import lombok.SneakyThrows;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.stream.Collectors;

/**
 * <p>
 * 用户表 服务实现类
 * </p>
 *
 * @author MouFangCai
 * @since 2023-03-21
 */
@Service
@Slf4j
public class UserServiceImpl implements IUserService, IAuthService {

    private static final int SUPER_ADMIN_ROLE_ID = 1;

    @Autowired
    private UserRepository userRepository;
    @Autowired
    private UserRoleRepository userRoleRepository;
    @Autowired
    private RoleRepository roleRepository;
    @Autowired
    private IRoleService roleService;
    @Autowired
    private ICacheService cacheService;
    @Autowired
    private BlogAppProperties blogAppProperties;

    @Override
    public UserRes getById(Integer userId) {
        User user = userRepository.getById(userId);
        UserRes userRes = UserConverter.INSTANCE.userToRes(user);
        userRes.setAuthCodeSet(this.listAuthCodeById(userId));
        userRes.initVip();
        return userRes;
    }

    @Override
    public UserRes getByLoginName(String loginName) {
        User user = userRepository.lambdaQuery().eq(User::getLoginName, loginName).one();
        return UserConverter.INSTANCE.userToRes(user);
    }

    @Override
    public UserRes loginByName(UserLoginReq loginReq) {
        User user = userRepository.lambdaQuery()
                .select(User::getId, User::getEnabled, User::getPassword)
                .eq(User::getLoginName, loginReq.getLoginName())
                .one();
        if (user == null) {
            throw new FcBusinessException(BlogErrorCodeEnum.LONGIN_NAME_OR_PASS_WORD_ERROR);
        }
        boolean isRight = FcPWDUtil.checkPwd(user.getId().toString(), loginReq.getPassword(), user.getPassword());
        if (!isRight) {
            throw new FcBusinessException(BlogErrorCodeEnum.LONGIN_NAME_OR_PASS_WORD_ERROR);
        }
        if (!user.getEnabled()) {
            throw new FcBusinessException(BlogErrorCodeEnum.USER_UN_ENABLED);
        }
        return this.getById(user.getId());
    }

    @Override
    public UserRes loginByWxCode(String wxCode) {
        String wxOpenId = cacheService.getAndDel(CacheKeyFactory.getWxLoginKey(wxCode));
        if (wxOpenId == null) {
            throw new FcBusinessException(BlogErrorCodeEnum.WX_CODE_EXPIRED);
        }
        User user = userRepository.lambdaQuery()
                .select(User::getId, User::getEnabled)
                .eq(User::getWxOpenId, wxOpenId)
                .one();
        if (user == null) {
            return this.register(wxOpenId, wxOpenId, RandomUtil.randomString(16));
        }
        if (!user.getEnabled()) {
            throw new FcBusinessException(BlogErrorCodeEnum.USER_UN_ENABLED);
        }
        return this.getById(user.getId());
    }

    @Override
    public <T extends UserAuthInfo> T getById(Object userId) {
        if (!(userId instanceof Integer)) {
            return null;
        }
        User user = userRepository.getById((Integer) userId);
        if (user != null && user.getEnabled()) {
            LocalDateTime vipEndTime = user.getVipEndTime();
            Boolean isVip = vipEndTime != null && vipEndTime.isAfter(LocalDateTime.now());
            return (T) new UserAuthDto(true, userId, isVip);
        }
        return (T) new UserAuthDto(false, null, false);
    }

    @Override
    public Set<String> listAuthCodeById(Object userId) {
        if (!(userId instanceof Integer)) {
            return new HashSet<>();
        }
        User user = userRepository.getById((Integer) userId);
        if (user != null && user.getEnabled()) {
            List<Integer> roleIds = userRoleRepository.lambdaQuery()
                    .eq(UserRole::getUserId, user.getId())
                    .list()
                    .stream()
                    .map(UserRole::getRoleId)
                    .toList();
            return roleService.listAuthCode(roleIds);
        }
        return new HashSet<>();
    }


    @Override
    public UserRes register(String loginName, String wxOpenId, String password) {
        if (StrUtil.isBlank(loginName) || StrUtil.isBlank(password) || StrUtil.isBlank(wxOpenId)) {
            log.warn("register 参数不完整，loginName:{}, wxOpenId:{}, password:{}", loginName, wxOpenId, password);
            return null;
        }
        User newUser = new User();
        newUser.setWxOpenId(wxOpenId);
        newUser.setLoginName(loginName);
        newUser.setNickName("你好^~^");
        newUser.setAvatarStr("你好^~^");
        newUser.setPassword("tempStr");
        userRepository.save(newUser);
        userRepository.lambdaUpdate()
                .eq(User::getId, newUser.getId())
                .set(User::getPassword, FcPWDUtil.encrypt(newUser.getId().toString(), password))
                .update();
        // 注册默认角色
        UserRole userRole = new UserRole();
        userRole.setUserId(newUser.getId());
        userRole.setRoleId(blogAppProperties.getDefaultRoleId());
        userRole.setOperator(newUser.getId());
        userRoleRepository.save(userRole);
        return this.getById(newUser.getId());
    }

    @Override
    @Transactional
    public void ensureDefaultAdminAccess(String loginName) {
        if (StrUtil.isBlank(loginName)) {
            return;
        }
        User user = userRepository.lambdaQuery().eq(User::getLoginName, loginName).one();
        if (user == null) {
            return;
        }
        boolean hasSuperAdmin = userRoleRepository.lambdaQuery()
                .eq(UserRole::getUserId, user.getId())
                .eq(UserRole::getRoleId, SUPER_ADMIN_ROLE_ID)
                .exists();
        if (!hasSuperAdmin) {
            UserRole userRole = new UserRole();
            userRole.setUserId(user.getId());
            userRole.setRoleId(SUPER_ADMIN_ROLE_ID);
            userRole.setOperator(user.getId());
            userRoleRepository.save(userRole);
        }
        LocalDateTime now = LocalDateTime.now(ZoneId.of("Asia/Shanghai"));
        // 会员到期时间为空或已过期时补上；仍有效则保持原到期时间，避免把更长的会员期改短。
        if (user.getVipEndTime() == null || !user.getVipEndTime().isAfter(now)) {
            userRepository.lambdaUpdate()
                    .eq(User::getId, user.getId())
                    .set(User::getVipEndTime, now.plusYears(100))
                    .update();
        }
    }

    @Override
    public Boolean editUser(UserEditReq uptReq) {
        return userRepository.lambdaUpdate()
                .set(User::getNickName, uptReq.getNickName())
                .set(User::getAvatarStr, uptReq.getAvatarStr())
                .eq(User::getId, uptReq.getUserId())
                .update();
    }

    @Override
    public FcPageRes<UserRes> pageUser(UserPageReq pageReq) {

        Page<User> page = userRepository.lambdaQuery()
                .eq(Objects.nonNull(pageReq.getEnabled()), User::getEnabled, pageReq.getEnabled())
                .ge(Objects.equals(true, pageReq.getIsVip()), User::getVipEndTime, LocalDateTime.now())
                .and(Objects.equals(false, pageReq.getIsVip()),
                        lqw -> lqw.isNull(User::getVipEndTime).or().lt(User::getVipEndTime, LocalDateTime.now()))
                .like(StrUtil.isNotBlank(pageReq.getUsername()), User::getLoginName, pageReq.getUsername())
                .orderByDesc(User::getId)
                .page(new Page<>(pageReq.getPage(), pageReq.getPageSize()));

        List<UserRes> userResList = UserConverter.INSTANCE.userListToResList(page.getRecords());
        userResList.forEach(UserRes::initVip);
        fillRoles(userResList);
        return new FcPageRes<UserRes>(pageReq)
                .total(page.getTotal())
                .records(userResList);
    }

    @Override
    public Boolean uptUserStatus(Integer userId, Boolean enabled) {
        requireUser(userId);
        return userRepository.lambdaUpdate()
                .set(User::getEnabled, enabled)
                .eq(User::getId, userId)
                .update();
    }

    @Override
    public List<Integer> listRoleIds(Integer userId) {
        requireUser(userId);
        return userRoleRepository.lambdaQuery()
                .eq(UserRole::getUserId, userId)
                .list()
                .stream()
                .map(UserRole::getRoleId)
                .toList();
    }

    @Override
    @Transactional
    public Boolean saveRoles(Integer userId, List<Integer> roleIds) {
        requireUser(userId);
        Set<Integer> wanted = new LinkedHashSet<>();
        if (roleIds != null) {
            wanted.addAll(roleIds.stream().filter(Objects::nonNull).toList());
        }
        if (wanted.isEmpty()) {
            throw new FcBusinessException(BlogErrorCodeEnum.ROLE_REQUIRED);
        }
        List<Role> roles = roleRepository.lambdaQuery().in(Role::getId, wanted).list();
        if (roles.size() != wanted.size()) {
            throw new FcBusinessException(BlogErrorCodeEnum.ROLE_NOT_FOUND);
        }
        List<Integer> current = listRoleIds(userId);
        if (current.contains(SUPER_ADMIN_ROLE_ID) && !wanted.contains(SUPER_ADMIN_ROLE_ID)) {
            long superCount = userRoleRepository.lambdaQuery()
                    .eq(UserRole::getRoleId, SUPER_ADMIN_ROLE_ID)
                    .count();
            if (superCount <= 1) {
                throw new FcBusinessException(BlogErrorCodeEnum.LAST_SUPER_ADMIN);
            }
        }
        List<UserRole> rows = userRoleRepository.lambdaQuery().eq(UserRole::getUserId, userId).list();
        Set<Integer> currentIds = rows.stream().map(UserRole::getRoleId).collect(Collectors.toSet());
        List<Integer> removeIds = rows.stream()
                .filter(row -> !wanted.contains(row.getRoleId()))
                .map(UserRole::getId)
                .toList();
        if (!removeIds.isEmpty()) {
            userRoleRepository.removeByIds(removeIds);
        }
        Integer operator = FcAuthContext.getUserIdAsInt();
        for (Integer roleId : wanted) {
            if (currentIds.contains(roleId)) {
                continue;
            }
            UserRole row = new UserRole();
            row.setUserId(userId);
            row.setRoleId(roleId);
            row.setOperator(operator);
            userRoleRepository.save(row);
        }
        return true;
    }

    @Override
    public Boolean resetPassword(Integer userId, String password) {
        requireUser(userId);
        return userRepository.lambdaUpdate()
                .eq(User::getId, userId)
                .set(User::getPassword, FcPWDUtil.encrypt(userId.toString(), password))
                .update();
    }

    private void fillRoles(List<UserRes> users) {
        if (users == null || users.isEmpty()) {
            return;
        }
        List<Integer> userIds = users.stream().map(UserRes::getId).toList();
        List<UserRole> links = userRoleRepository.lambdaQuery().in(UserRole::getUserId, userIds).list();
        Map<Integer, List<Integer>> roleIdsByUser = new HashMap<>();
        Set<Integer> roleIds = new HashSet<>();
        for (UserRole link : links) {
            roleIdsByUser.computeIfAbsent(link.getUserId(), key -> new ArrayList<>()).add(link.getRoleId());
            roleIds.add(link.getRoleId());
        }
        Map<Integer, String> roleNames = roleIds.isEmpty() ? Map.of() : roleRepository.lambdaQuery()
                .in(Role::getId, roleIds)
                .list()
                .stream()
                .collect(Collectors.toMap(Role::getId, Role::getName));
        for (UserRes user : users) {
            List<Integer> ids = roleIdsByUser.getOrDefault(user.getId(), List.of());
            user.setRoleIds(ids);
            user.setRoleNames(ids.stream().map(id -> roleNames.getOrDefault(id, "角色" + id)).toList());
        }
    }

    private User requireUser(Integer userId) {
        User user = userId == null ? null : userRepository.getById(userId);
        if (user == null) {
            throw new FcBusinessException(BlogErrorCodeEnum.USER_NOT_FOUND);
        }
        return user;
    }


    @Repository
    static class UserRepository extends ServiceImpl<UserMapper, User> {

    }

    @Repository
    static class UserRoleRepository extends ServiceImpl<UserRoleMapper, UserRole> {

    }

    @Repository
    static class RoleRepository extends ServiceImpl<RoleMapper, Role> {

    }
}
