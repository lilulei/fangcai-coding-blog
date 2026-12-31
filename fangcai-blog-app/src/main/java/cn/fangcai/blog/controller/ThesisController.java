package cn.fangcai.blog.controller;

import cn.fangcai.blog.core.model.req.studio.StudioReq;
import cn.fangcai.blog.core.model.res.studio.StudioRes;
import cn.fangcai.blog.core.service.impl.*;
import cn.fangcai.common.model.dto.FcPageRes;
import cn.fangcai.common.model.dto.FcResult;
import cn.fangcai.starter.auth.FcAuthContext;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 个人论文接口，需要登录。所有读写都限定在当前登录用户。
 */
@RestController
@RequestMapping("/thesis")
@Tag(name = "论文")
@RequiredArgsConstructor
public class ThesisController {

    private final ThesisService theses;
    private final ThesisColumnService columns;

    private static Integer me() {
        return FcAuthContext.getUserIdAsInt();
    }

    @Operation(summary = "论文专栏，未配置时为空")
    @GetMapping("/column")
    public FcResult<StudioRes.Option> column() {
        return FcResult.SUCCESS(columns.column());
    }

    @Operation(summary = "我的项目")
    @GetMapping("/projects")
    public FcResult<List<StudioRes.Project>> thesesProjects() {
        return FcResult.SUCCESS(theses.projects(me()));
    }

    @Operation(summary = "新建项目")
    @PostMapping("/projects")
    public FcResult<Integer> thesesCreateProject(@RequestBody @Validated StudioReq.ProjectSave req) {
        return FcResult.SUCCESS(theses.createProject(req, me()));
    }

    @Operation(summary = "编辑项目")
    @PutMapping("/projects")
    public FcResult<Integer> thesesUpdateProject(@RequestBody @Validated StudioReq.ProjectSave req) {
        return FcResult.SUCCESS(theses.updateProject(req, me()));
    }

    @Operation(summary = "删除项目")
    @DeleteMapping("/projects/{id}")
    public FcResult<Boolean> thesesDeleteProject(@PathVariable Integer id) {
        theses.deleteProject(id, me());
        return FcResult.SUCCESS(true);
    }

    @Operation(summary = "论文统计")
    @GetMapping("/stats")
    public FcResult<StudioRes.ThesisStats> thesesStats() {
        return FcResult.SUCCESS(theses.stats(me()));
    }

    @Operation(summary = "我的论文")
    @GetMapping("/list")
    public FcResult<FcPageRes<StudioRes.ThesisItem>> thesesList(@RequestParam(required = false) Integer status,
            @RequestParam(required = false) String keyword, @RequestParam(required = false) Integer page,
            @RequestParam(required = false) Integer pageSize) {
        return FcResult.SUCCESS(theses.list(me(), status, keyword, page, pageSize));
    }

    @Operation(summary = "论文详情")
    @GetMapping("/{id}")
    public FcResult<StudioRes.ThesisDetail> thesesDetail(@PathVariable Integer id) {
        return FcResult.SUCCESS(theses.detail(id, me()));
    }

    @Operation(summary = "新建论文")
    @PostMapping()
    public FcResult<Integer> thesesCreate(@RequestBody @Validated StudioReq.ThesisSave req) {
        return FcResult.SUCCESS(theses.create(req, me()));
    }

    @Operation(summary = "保存草稿")
    @PutMapping()
    public FcResult<Integer> thesesUpdate(@RequestBody @Validated StudioReq.ThesisSave req) {
        return FcResult.SUCCESS(theses.update(req, me()));
    }

    @Operation(summary = "提交批阅")
    @PutMapping("/{id}/submit")
    public FcResult<Boolean> thesesSubmit(@PathVariable Integer id) {
        theses.submit(id, me());
        return FcResult.SUCCESS(true);
    }

    @Operation(summary = "撤回或重新修改")
    @PutMapping("/{id}/reopen")
    public FcResult<Boolean> thesesReopen(@PathVariable Integer id) {
        theses.reopen(id, me());
        return FcResult.SUCCESS(true);
    }

    @Operation(summary = "删除论文")
    @DeleteMapping("/{id}")
    public FcResult<Boolean> thesesDelete(@PathVariable Integer id) {
        theses.delete(id, me());
        return FcResult.SUCCESS(true);
    }
}
