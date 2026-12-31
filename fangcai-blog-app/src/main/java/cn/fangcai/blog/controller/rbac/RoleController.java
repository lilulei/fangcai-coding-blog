package cn.fangcai.blog.controller.rbac;

import cn.fangcai.blog.core.model.req.RoleMenuSaveReq;
import cn.fangcai.blog.core.model.req.RoleSaveReq;
import cn.fangcai.blog.core.model.res.RoleRes;
import cn.fangcai.blog.core.service.IRoleService;
import cn.fangcai.common.model.dto.FcResult;
import cn.fangcai.starter.auth.ano.FcCheckAuth;
import cn.fangcai.starter.log.ano.FcLog;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

/**
 * <p>
 * 角色信息（带角色权限关系） 前端控制器
 * </p>
 *
 * @author MouFangCai
 * @since 2024-10-25
 */
@RestController
@RequestMapping("/role")
@Tag(name = "角色管理")
public class RoleController {


    @Autowired
    private IRoleService roleService;

    @GetMapping("/list")
    @Operation(summary = "角色列表")
    @FcCheckAuth(values = {"role:page", "user:page"}, type = FcCheckAuth.Type.OR)
    @FcLog(desc = "查询角色列表", actionType = FcLog.ActionType.SELECT)
    public FcResult<List<RoleRes>> list() {
        return FcResult.SUCCESS(roleService.listAll());
    }

    @PostMapping
    @Operation(summary = "新增角色")
    @FcCheckAuth(values = "role:add")
    @FcLog(desc = "新增角色", actionType = FcLog.ActionType.INSERT)
    public FcResult<Integer> add(@RequestBody @Validated RoleSaveReq req) {
        req.setId(null);
        return FcResult.SUCCESS(roleService.save(req));
    }

    @PutMapping
    @Operation(summary = "编辑角色")
    @FcCheckAuth(values = "role:edit")
    @FcLog(desc = "编辑角色", actionType = FcLog.ActionType.UPDATE)
    public FcResult<Integer> edit(@RequestBody @Validated RoleSaveReq req) {
        return FcResult.SUCCESS(roleService.save(req));
    }

    @PutMapping("/status/{id}/{enabled}")
    @Operation(summary = "启用或停用角色")
    @FcCheckAuth(values = "role:edit")
    @FcLog(desc = "修改角色状态", actionType = FcLog.ActionType.UPDATE)
    public FcResult<Boolean> status(@PathVariable Integer id, @PathVariable Boolean enabled) {
        return FcResult.SUCCESS(roleService.uptStatus(id, enabled));
    }

    @GetMapping("/{id}/menus")
    @Operation(summary = "查询角色已选菜单")
    @FcCheckAuth(values = "role:page")
    @FcLog(desc = "查询角色菜单", actionType = FcLog.ActionType.SELECT)
    public FcResult<List<Integer>> menus(@PathVariable Integer id) {
        return FcResult.SUCCESS(roleService.listMenuIds(id));
    }

    @PutMapping("/{id}/menus")
    @Operation(summary = "保存角色菜单权限")
    @FcCheckAuth(values = "role:edit")
    @FcLog(desc = "保存角色菜单", actionType = FcLog.ActionType.UPDATE)
    public FcResult<Boolean> saveMenus(@PathVariable Integer id, @RequestBody @Validated RoleMenuSaveReq req) {
        return FcResult.SUCCESS(roleService.saveMenus(id, req.getMenuIds()));
    }

    @DeleteMapping("/{id}")
    @Operation(summary = "删除角色")
    @FcCheckAuth(values = "role:del")
    @FcLog(desc = "删除角色", actionType = FcLog.ActionType.DELETE)
    public FcResult<Boolean> delById(@PathVariable Integer id) {
        return FcResult.SUCCESS(roleService.delById(id));
    }
}
