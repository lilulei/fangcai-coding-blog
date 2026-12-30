package cn.fangcai.blog.controller.rbac;

import cn.fangcai.blog.core.model.res.MenuRes;
import cn.fangcai.blog.core.service.IMenuService;
import cn.fangcai.common.model.dto.FcResult;
import cn.fangcai.starter.auth.ano.FcCheckAuth;
import cn.fangcai.starter.log.ano.FcLog;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

/**
 * <p>
 * 菜单（权限）列表 前端控制器
 * </p>
 *
 * @author MouFangCai
 * @since 2024-10-25
 */
@RestController
@RequestMapping("/menu")
@Tag(name = "菜单（权限）管理")
public class MenuController {

    @Autowired
    private IMenuService menuService;

    @GetMapping("/list")
    @Operation(summary = "菜单权限列表")
    @FcCheckAuth(values = "role:page")
    @FcLog(desc = "查询菜单权限", actionType = FcLog.ActionType.SELECT)
    public FcResult<List<MenuRes>> list() {
        return FcResult.SUCCESS(menuService.listAll());
    }
}
