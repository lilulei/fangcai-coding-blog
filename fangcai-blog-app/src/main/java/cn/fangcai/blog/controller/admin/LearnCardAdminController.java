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
@RequestMapping("/admin/learn-card")
@Tag(name = "知识卡片管理")
@FcCheckAuth(values = {"learnCard:page"})
@RequiredArgsConstructor
public class LearnCardAdminController {

    private final BootcampAdminService adminService;

    @Operation(summary = "分页查询知识卡片")
    @PostMapping("/page")
    @FcCheckAuth(values = {"learnCard:page"})
    public FcResult<FcPageRes<BootcampRes.AdminCard>> page(@RequestBody @Validated BootcampReq.AdminPage req) {
        return FcResult.SUCCESS(adminService.pageCard(req));
    }

    @Operation(summary = "可选的训练营")
    @GetMapping("/bootcamp-options")
    @FcCheckAuth(values = {"learnCard:page"})
    public FcResult<List<BootcampRes.Option>> bootcampOptions() {
        return FcResult.SUCCESS(adminService.bootcampOptions());
    }

    @Operation(summary = "可关联的教程文章")
    @GetMapping("/article-options/{bootcampId}")
    @FcCheckAuth(values = {"learnCard:page"})
    public FcResult<List<BootcampRes.Option>> articleOptions(@PathVariable Integer bootcampId) {
        return FcResult.SUCCESS(adminService.articleOptions(bootcampId));
    }

    @Operation(summary = "新增知识卡片")
    @PostMapping
    @FcCheckAuth(values = {"learnCard:add"})
    public FcResult<Integer> add(@RequestBody @Validated BootcampReq.LearnCardSave req) {
        return FcResult.SUCCESS(adminService.addCard(req));
    }

    @Operation(summary = "编辑知识卡片")
    @PutMapping
    @FcCheckAuth(values = {"learnCard:edit"})
    public FcResult<Integer> edit(@RequestBody @Validated BootcampReq.LearnCardSave req) {
        return FcResult.SUCCESS(adminService.editCard(req));
    }

    @Operation(summary = "发布或下线知识卡片")
    @PutMapping("/status/{id}/{status}")
    @FcCheckAuth(values = {"learnCard:status"})
    public FcResult<Boolean> status(@PathVariable Integer id, @PathVariable Integer status) {
        adminService.updateCardStatus(id, status);
        return FcResult.SUCCESS(true);
    }

    @Operation(summary = "删除知识卡片")
    @DeleteMapping("/{id}")
    @FcCheckAuth(values = {"learnCard:del"})
    public FcResult<Boolean> delete(@PathVariable Integer id) {
        adminService.deleteCard(id);
        return FcResult.SUCCESS(true);
    }
}
