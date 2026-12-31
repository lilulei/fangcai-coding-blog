package cn.fangcai.blog.controller.rbac;


import cn.fangcai.blog.core.model.req.UserBootcampSaveReq;
import cn.fangcai.blog.core.model.req.UserEditReq;
import cn.fangcai.blog.core.model.req.UserPageReq;
import cn.fangcai.blog.core.model.req.UserPasswordResetReq;
import cn.fangcai.blog.core.model.req.UserRoleSaveReq;
import cn.fangcai.blog.core.model.res.UserRes;
import cn.fangcai.blog.core.model.res.bootcamp.BootcampRes;
import cn.fangcai.blog.core.service.IUserService;
import cn.fangcai.blog.core.service.IVipTokenService;
import cn.fangcai.blog.core.service.impl.BootcampAdminService;
import cn.fangcai.common.model.dto.FcPageRes;
import cn.fangcai.common.model.dto.FcResult;
import cn.fangcai.starter.auth.FcAuthContext;
import cn.fangcai.starter.auth.ano.FcCheckAuth;
import cn.fangcai.starter.log.ano.FcLog;
import com.github.xiaoymin.knife4j.annotations.ApiOperationSupport;
import com.github.xiaoymin.knife4j.annotations.ApiSort;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

/**
 * @author MouFangCai
 * @date 2024/12/1 23:05
 * @description
 */
@RestController
@RequestMapping("/user")
@Tag(name = "用户个人管理相关接口")
@ApiSort(value = 1)
public class UserController {

    @Autowired
    private IUserService userService;
    @Autowired
    private IVipTokenService vipTokenService;
    @Autowired
    private BootcampAdminService bootcampAdminService;

    @ApiOperationSupport(order = 19)
    @Operation(summary = "修改自己的信息")
    @PutMapping("editUser")
    @FcLog(desc = "修改用户信息", actionType = FcLog.ActionType.UPDATE)
    public FcResult<Boolean> editUser(@RequestBody @Validated UserEditReq uptReq) {
        uptReq.setUserId(FcAuthContext.getUserIdAsInt());
        return FcResult.SUCCESS( userService.editUser(uptReq));
    }


    @ApiOperationSupport(order = 29)
    @Operation(summary = "兑换vip")
    @PutMapping("exchangeVip/{token}")
    @FcLog(desc = "兑换vip", actionType = FcLog.ActionType.UPDATE)
    public FcResult<Boolean> exchangeVip(@PathVariable String token) {
       return FcResult.SUCCESS(vipTokenService.exchangeVip(FcAuthContext.getUserIdAsInt(), token));
    }

    @ApiOperationSupport(order = 30)
    @Operation(summary = "分页查询用户")
    @PostMapping("/page")
    @FcCheckAuth(values = "user:page")
    @FcLog(desc = "分页查询用户", actionType = FcLog.ActionType.SELECT)
    public FcResult<FcPageRes<UserRes>> pageUser(@RequestBody @Validated UserPageReq pageReq) {
        return FcResult.SUCCESS(userService.pageUser(pageReq));
    }

    @ApiOperationSupport(order = 40)
    @Operation(summary = "启用/禁用用户")
    @FcCheckAuth(values = "user:edit")
    @PutMapping("/status/{userId}/{enabled}")
    @FcLog(desc = "修改用户状态", actionType = FcLog.ActionType.UPDATE)
    public FcResult<Boolean> uptUserStatus(@PathVariable Integer userId, @PathVariable Boolean enabled) {
        return FcResult.SUCCESS(userService.uptUserStatus(userId, enabled));
    }

    @ApiOperationSupport(order = 50)
    @Operation(summary = "查询用户角色")
    @GetMapping("/{userId}/roles")
    @FcCheckAuth(values = "user:page")
    @FcLog(desc = "查询用户角色", actionType = FcLog.ActionType.SELECT)
    public FcResult<java.util.List<Integer>> listRoles(@PathVariable Integer userId) {
        return FcResult.SUCCESS(userService.listRoleIds(userId));
    }

    @ApiOperationSupport(order = 51)
    @Operation(summary = "给用户分配角色")
    @PutMapping("/{userId}/roles")
    @FcCheckAuth(values = "user:assignRole")
    @FcLog(desc = "分配用户角色", actionType = FcLog.ActionType.UPDATE)
    public FcResult<Boolean> saveRoles(@PathVariable Integer userId, @RequestBody @Validated UserRoleSaveReq req) {
        return FcResult.SUCCESS(userService.saveRoles(userId, req.getRoleIds()));
    }

    @ApiOperationSupport(order = 52)
    @Operation(summary = "管理员重置用户密码")
    @PutMapping("/{userId}/password")
    @FcCheckAuth(values = "user:resetPassword")
    @FcLog(desc = "重置用户密码", actionType = FcLog.ActionType.UPDATE)
    public FcResult<Boolean> resetPassword(@PathVariable Integer userId, @RequestBody @Validated UserPasswordResetReq req) {
        return FcResult.SUCCESS(userService.resetPassword(userId, req.getPassword()));
    }

    @ApiOperationSupport(order = 53)
    @Operation(summary = "五个正式训练营选项")
    @GetMapping("/bootcamp-options")
    @FcCheckAuth(values = "user:bindBootcamp")
    @FcLog(desc = "查询可绑定训练营", actionType = FcLog.ActionType.SELECT)
    public FcResult<java.util.List<BootcampRes.Option>> bootcampOptions() {
        return FcResult.SUCCESS(bootcampAdminService.officialCampOptions());
    }

    @ApiOperationSupport(order = 54)
    @Operation(summary = "查询用户已绑定的正式训练营")
    @GetMapping("/{userId}/bootcamps")
    @FcCheckAuth(values = "user:bindBootcamp")
    @FcLog(desc = "查询用户训练营绑定", actionType = FcLog.ActionType.SELECT)
    public FcResult<java.util.List<Integer>> listBootcamps(@PathVariable Integer userId) {
        return FcResult.SUCCESS(bootcampAdminService.listUserOfficialCamps(userId));
    }

    @ApiOperationSupport(order = 55)
    @Operation(summary = "管理员给用户绑定或取消绑定正式训练营")
    @PutMapping("/{userId}/bootcamps")
    @FcCheckAuth(values = "user:bindBootcamp")
    @FcLog(desc = "绑定用户训练营", actionType = FcLog.ActionType.UPDATE)
    public FcResult<Boolean> saveBootcamps(@PathVariable Integer userId, @RequestBody UserBootcampSaveReq req) {
        return FcResult.SUCCESS(bootcampAdminService.saveUserOfficialCamps(userId, req == null ? null : req.getBootcampIds()));
    }
}
