package cn.fangcai.blog.controller.admin;

import cn.fangcai.blog.core.model.req.studio.StudioReq;
import cn.fangcai.blog.core.model.res.studio.StudioRes;
import cn.fangcai.blog.core.service.impl.*;
import cn.fangcai.common.model.dto.FcPageRes;
import cn.fangcai.common.model.dto.FcResult;
import cn.fangcai.starter.auth.FcAuthContext;
import cn.fangcai.starter.auth.ano.FcCheckAuth;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

/**
 * 论文批阅与 AI 管理的后台接口。每个接口都单独声明权限码；通过 AI 阅卷建议会发布批阅结果，因此同时要求批阅权限。
 */
@RestController
@RequestMapping("/admin")
@Tag(name = "论文与 AI 管理")
@RequiredArgsConstructor
public class StudioAdminController {

    private final ThesisService theses;
    private final ThesisColumnService columns;
    private final AiConfigService config;
    private final AiReplyService replies;
    private final AiGradingService gradings;

    private static Integer me() {
        return FcAuthContext.getUserIdAsInt();
    }

    @Operation(summary = "分页查询已提交的论文")
    @PostMapping("/thesis/page")
    @FcCheckAuth(values = {"thesis:page"})
    public FcResult<FcPageRes<StudioRes.AdminThesis>> thesesAdminPage(@RequestBody @Validated StudioReq.AdminPage req) {
        return FcResult.SUCCESS(theses.adminPage(req));
    }

    @Operation(summary = "论文专栏设置")
    @GetMapping("/thesis/column")
    @FcCheckAuth(values = {"thesis:review"})
    public FcResult<StudioRes.ColumnSetting> columnSetting() {
        return FcResult.SUCCESS(columns.setting());
    }

    @Operation(summary = "设置论文专栏")
    @PutMapping("/thesis/column")
    @FcCheckAuth(values = {"thesis:review"})
    public FcResult<Boolean> saveColumn(@RequestBody StudioReq.ColumnSave req) {
        columns.save(req.getCourseId(), me());
        return FcResult.SUCCESS(true);
    }

    @Operation(summary = "查看已提交的论文")
    @GetMapping("/thesis/{id}")
    @FcCheckAuth(values = {"thesis:page"})
    public FcResult<StudioRes.AdminThesisDetail> thesesAdminDetail(@PathVariable Integer id) {
        return FcResult.SUCCESS(theses.adminDetail(id));
    }

    @Operation(summary = "提交批阅结果")
    @PutMapping("/thesis/review")
    @FcCheckAuth(values = {"thesis:review"})
    public FcResult<Boolean> thesesReview(@RequestBody @Validated StudioReq.Review req) {
        theses.review(req, me());
        return FcResult.SUCCESS(true);
    }

    @Operation(summary = "AI 服务配置状态")
    @GetMapping("/ai-model/service")
    @FcCheckAuth(values = {"aiModel:page"})
    public FcResult<StudioRes.AiAdminStatus> configAdminStatus() {
        return FcResult.SUCCESS(config.adminStatus());
    }

    @Operation(summary = "分页查询模型")
    @PostMapping("/ai-model/page")
    @FcCheckAuth(values = {"aiModel:page"})
    public FcResult<FcPageRes<StudioRes.AdminModel>> configModelPage(@RequestBody @Validated StudioReq.AdminPage req) {
        return FcResult.SUCCESS(config.modelPage(req));
    }

    @Operation(summary = "新增模型")
    @PostMapping("/ai-model")
    @FcCheckAuth(values = {"aiModel:add"})
    public FcResult<Integer> configAddModel(@RequestBody @Validated StudioReq.ModelSave req) {
        return FcResult.SUCCESS(config.saveModel(req, true));
    }

    @Operation(summary = "编辑模型")
    @PutMapping("/ai-model")
    @FcCheckAuth(values = {"aiModel:edit"})
    public FcResult<Integer> configEditModel(@RequestBody @Validated StudioReq.ModelSave req) {
        return FcResult.SUCCESS(config.saveModel(req, false));
    }

    @Operation(summary = "发布或下线模型")
    @PutMapping("/ai-model/status/{id}/{status}")
    @FcCheckAuth(values = {"aiModel:status"})
    public FcResult<Boolean> configModelStatus(@PathVariable Integer id, @PathVariable Integer status) {
        config.modelStatus(id, status);
        return FcResult.SUCCESS(true);
    }

    @Operation(summary = "删除模型")
    @DeleteMapping("/ai-model/{id}")
    @FcCheckAuth(values = {"aiModel:del"})
    public FcResult<Boolean> configDeleteModel(@PathVariable Integer id) {
        config.deleteModel(id);
        return FcResult.SUCCESS(true);
    }

    @Operation(summary = "分页查询 Prompt")
    @PostMapping("/ai-prompt/page")
    @FcCheckAuth(values = {"aiPrompt:page"})
    public FcResult<FcPageRes<StudioRes.AdminPrompt>> configPromptPage(@RequestBody @Validated StudioReq.AdminPage req) {
        return FcResult.SUCCESS(config.promptPage(req));
    }

    @Operation(summary = "新增 Prompt")
    @PostMapping("/ai-prompt")
    @FcCheckAuth(values = {"aiPrompt:add"})
    public FcResult<Integer> configAddPrompt(@RequestBody @Validated StudioReq.PromptSave req) {
        return FcResult.SUCCESS(config.savePrompt(req, true));
    }

    @Operation(summary = "编辑 Prompt")
    @PutMapping("/ai-prompt")
    @FcCheckAuth(values = {"aiPrompt:edit"})
    public FcResult<Integer> configEditPrompt(@RequestBody @Validated StudioReq.PromptSave req) {
        return FcResult.SUCCESS(config.savePrompt(req, false));
    }

    @Operation(summary = "发布或下线 Prompt")
    @PutMapping("/ai-prompt/status/{id}/{status}")
    @FcCheckAuth(values = {"aiPrompt:status"})
    public FcResult<Boolean> configPromptStatus(@PathVariable Integer id, @PathVariable Integer status) {
        config.promptStatus(id, status);
        return FcResult.SUCCESS(true);
    }

    @Operation(summary = "删除 Prompt")
    @DeleteMapping("/ai-prompt/{id}")
    @FcCheckAuth(values = {"aiPrompt:del"})
    public FcResult<Boolean> configDeletePrompt(@PathVariable Integer id) {
        config.deletePrompt(id);
        return FcResult.SUCCESS(true);
    }

    @Operation(summary = "分页查询技能")
    @PostMapping("/ai-skill/page")
    @FcCheckAuth(values = {"aiSkill:page"})
    public FcResult<FcPageRes<StudioRes.AdminSkill>> configSkillPage(@RequestBody @Validated StudioReq.AdminPage req) {
        return FcResult.SUCCESS(config.skillPage(req));
    }

    @Operation(summary = "技能可选的 Prompt 和模型")
    @GetMapping("/ai-skill/options")
    @FcCheckAuth(values = {"aiSkill:page"})
    public FcResult<StudioRes.SkillOptions> configSkillOptions() {
        return FcResult.SUCCESS(config.skillOptions());
    }

    @Operation(summary = "新增技能")
    @PostMapping("/ai-skill")
    @FcCheckAuth(values = {"aiSkill:add"})
    public FcResult<Integer> configAddSkill(@RequestBody @Validated StudioReq.SkillSave req) {
        return FcResult.SUCCESS(config.saveSkill(req, true));
    }

    @Operation(summary = "编辑技能")
    @PutMapping("/ai-skill")
    @FcCheckAuth(values = {"aiSkill:edit"})
    public FcResult<Integer> configEditSkill(@RequestBody @Validated StudioReq.SkillSave req) {
        return FcResult.SUCCESS(config.saveSkill(req, false));
    }

    @Operation(summary = "发布或下线技能")
    @PutMapping("/ai-skill/status/{id}/{status}")
    @FcCheckAuth(values = {"aiSkill:status"})
    public FcResult<Boolean> configSkillStatus(@PathVariable Integer id, @PathVariable Integer status) {
        config.skillStatus(id, status);
        return FcResult.SUCCESS(true);
    }

    @Operation(summary = "删除技能")
    @DeleteMapping("/ai-skill/{id}")
    @FcCheckAuth(values = {"aiSkill:del"})
    public FcResult<Boolean> configDeleteSkill(@PathVariable Integer id) {
        config.deleteSkill(id);
        return FcResult.SUCCESS(true);
    }

    @Operation(summary = "分页查询回复模板")
    @PostMapping("/ai-reply/page")
    @FcCheckAuth(values = {"aiReply:page"})
    public FcResult<FcPageRes<StudioRes.AdminReplyTemplate>> replyTemplatePage(@RequestBody @Validated StudioReq.AdminPage req) {
        return FcResult.SUCCESS(replies.templatePage(req));
    }

    @Operation(summary = "新增回复模板")
    @PostMapping("/ai-reply")
    @FcCheckAuth(values = {"aiReply:add"})
    public FcResult<Integer> replyAddTemplate(@RequestBody @Validated StudioReq.ReplyTemplateSave req) {
        return FcResult.SUCCESS(replies.saveTemplate(req, true));
    }

    @Operation(summary = "编辑回复模板")
    @PutMapping("/ai-reply")
    @FcCheckAuth(values = {"aiReply:edit"})
    public FcResult<Integer> replyEditTemplate(@RequestBody @Validated StudioReq.ReplyTemplateSave req) {
        return FcResult.SUCCESS(replies.saveTemplate(req, false));
    }

    @Operation(summary = "发布或下线回复模板")
    @PutMapping("/ai-reply/status/{id}/{status}")
    @FcCheckAuth(values = {"aiReply:status"})
    public FcResult<Boolean> replyTemplateStatus(@PathVariable Integer id, @PathVariable Integer status) {
        replies.templateStatus(id, status);
        return FcResult.SUCCESS(true);
    }

    @Operation(summary = "删除回复模板")
    @DeleteMapping("/ai-reply/{id}")
    @FcCheckAuth(values = {"aiReply:del"})
    public FcResult<Boolean> replyDeleteTemplate(@PathVariable Integer id) {
        replies.deleteTemplate(id);
        return FcResult.SUCCESS(true);
    }

    @Operation(summary = "回复模板选项")
    @GetMapping("/ai-reply/options")
    @FcCheckAuth(values = {"aiReply:page"})
    public FcResult<java.util.List<StudioRes.Option>> replyTemplateOptions() {
        return FcResult.SUCCESS(replies.templateOptions());
    }

    @Operation(summary = "分页查询触发规则")
    @PostMapping("/ai-reply-trigger/page")
    @FcCheckAuth(values = {"aiReply:page"})
    public FcResult<FcPageRes<StudioRes.AdminReplyTrigger>> replyTriggerPage(@RequestBody @Validated StudioReq.AdminPage req) {
        return FcResult.SUCCESS(replies.triggerPage(req));
    }

    @Operation(summary = "新增触发规则")
    @PostMapping("/ai-reply-trigger")
    @FcCheckAuth(values = {"aiReplyTrigger:add"})
    public FcResult<Integer> replyAddTrigger(@RequestBody @Validated StudioReq.ReplyTriggerSave req) {
        return FcResult.SUCCESS(replies.saveTrigger(req, true));
    }

    @Operation(summary = "编辑触发规则")
    @PutMapping("/ai-reply-trigger")
    @FcCheckAuth(values = {"aiReplyTrigger:edit"})
    public FcResult<Integer> replyEditTrigger(@RequestBody @Validated StudioReq.ReplyTriggerSave req) {
        return FcResult.SUCCESS(replies.saveTrigger(req, false));
    }

    @Operation(summary = "发布或下线触发规则")
    @PutMapping("/ai-reply-trigger/status/{id}/{status}")
    @FcCheckAuth(values = {"aiReplyTrigger:status"})
    public FcResult<Boolean> replyTriggerStatus(@PathVariable Integer id, @PathVariable Integer status) {
        replies.triggerStatus(id, status);
        return FcResult.SUCCESS(true);
    }

    @Operation(summary = "删除触发规则")
    @DeleteMapping("/ai-reply-trigger/{id}")
    @FcCheckAuth(values = {"aiReplyTrigger:del"})
    public FcResult<Boolean> replyDeleteTrigger(@PathVariable Integer id) {
        replies.deleteTrigger(id);
        return FcResult.SUCCESS(true);
    }

    @Operation(summary = "分页查询阅卷建议")
    @PostMapping("/ai-grading/page")
    @FcCheckAuth(values = {"aiGrading:page"})
    public FcResult<FcPageRes<StudioRes.Grading>> gradingsList(@RequestBody @Validated StudioReq.AdminPage req) {
        return FcResult.SUCCESS(gradings.list(req));
    }

    @Operation(summary = "生成阅卷建议的可选项")
    @GetMapping("/ai-grading/options")
    @FcCheckAuth(values = {"aiGrading:page"})
    public FcResult<StudioRes.GradingOptions> gradingsOptions() {
        return FcResult.SUCCESS(gradings.options());
    }

    @Operation(summary = "阅卷建议详情")
    @GetMapping("/ai-grading/{id}")
    @FcCheckAuth(values = {"aiGrading:page"})
    public FcResult<StudioRes.GradingDetail> gradingsDetail(@PathVariable Integer id) {
        return FcResult.SUCCESS(gradings.detail(id));
    }

    @Operation(summary = "生成阅卷建议")
    @PostMapping("/ai-grading/generate")
    @FcCheckAuth(values = {"aiGrading:generate"})
    public FcResult<Integer> gradingsGenerate(@RequestBody @Validated StudioReq.GradingGenerate req) {
        return FcResult.SUCCESS(gradings.generate(req, me()));
    }

    @Operation(summary = "通过阅卷建议")
    @PutMapping("/ai-grading/approve")
    @FcCheckAuth(values = {"aiGrading:audit", "thesis:review"})
    public FcResult<Boolean> gradingsApprove(@RequestBody @Validated StudioReq.GradingApprove req) {
        gradings.approve(req, me());
        return FcResult.SUCCESS(true);
    }

    @Operation(summary = "驳回阅卷建议")
    @PutMapping("/ai-grading/reject")
    @FcCheckAuth(values = {"aiGrading:audit"})
    public FcResult<Boolean> gradingsReject(@RequestBody @Validated StudioReq.GradingReject req) {
        gradings.reject(req, me());
        return FcResult.SUCCESS(true);
    }
}
