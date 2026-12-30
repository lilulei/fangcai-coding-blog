package cn.fangcai.blog.controller.admin;

import cn.fangcai.blog.core.model.req.bootcamp.BootcampReq;
import cn.fangcai.blog.core.model.res.bootcamp.BootcampRes;
import cn.fangcai.blog.core.service.impl.BootcampAdminService;
import cn.fangcai.common.model.dto.FcPageRes;
import cn.fangcai.common.model.dto.FcResult;
import cn.fangcai.starter.auth.ano.FcCheckAuth;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/admin/bootcamp")
@Tag(name = "训练营管理")
@FcCheckAuth(values = {"bootcamp:page"})
@RequiredArgsConstructor
public class BootcampAdminController {

    private final BootcampAdminService adminService;

    @Operation(summary = "分页查询训练营")
    @PostMapping("/page")
    @FcCheckAuth(values = {"bootcamp:page"})
    public FcResult<FcPageRes<BootcampRes.AdminBootcamp>> page(@RequestBody @Validated BootcampReq.AdminPage req) {
        return FcResult.SUCCESS(adminService.pageBootcamp(req));
    }

    @Operation(summary = "可关联的教程")
    @GetMapping("/course-options")
    @FcCheckAuth(values = {"bootcamp:page"})
    public FcResult<List<BootcampRes.Option>> courseOptions() {
        return FcResult.SUCCESS(adminService.courseOptions());
    }

    @Operation(summary = "新增训练营")
    @PostMapping
    @FcCheckAuth(values = {"bootcamp:add"})
    public FcResult<Integer> add(@RequestBody @Validated BootcampReq.BootcampSave req) {
        return FcResult.SUCCESS(adminService.addBootcamp(req));
    }

    @Operation(summary = "编辑训练营")
    @PutMapping
    @FcCheckAuth(values = {"bootcamp:edit"})
    public FcResult<Integer> edit(@RequestBody @Validated BootcampReq.BootcampSave req) {
        return FcResult.SUCCESS(adminService.editBootcamp(req));
    }

    @Operation(summary = "发布或下线训练营")
    @PutMapping("/status/{id}/{status}")
    @FcCheckAuth(values = {"bootcamp:status"})
    public FcResult<Boolean> status(@PathVariable Integer id, @PathVariable Integer status) {
        adminService.updateBootcampStatus(id, status);
        return FcResult.SUCCESS(true);
    }

    @Operation(summary = "删除训练营")
    @DeleteMapping("/{id}")
    @FcCheckAuth(values = {"bootcamp:del"})
    public FcResult<Boolean> delete(@PathVariable Integer id) {
        adminService.deleteBootcamp(id);
        return FcResult.SUCCESS(true);
    }
}
