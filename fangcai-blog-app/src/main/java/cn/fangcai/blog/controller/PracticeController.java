package cn.fangcai.blog.controller;

import cn.fangcai.blog.core.model.req.paper.PracticeReq;
import cn.fangcai.blog.core.model.res.paper.PracticeRes;
import cn.fangcai.blog.core.service.impl.PracticeService;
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
 * 个人刷题接口，需要登录。所有读写都限定在当前登录用户。
 */
@RestController
@RequestMapping("/practice")
@Tag(name = "刷题")
@RequiredArgsConstructor
public class PracticeController {

    private final PracticeService practiceService;

    private static Integer me() {
        return FcAuthContext.getUserIdAsInt();
    }

    @Operation(summary = "试卷上进行中的练习")
    @GetMapping("/paper/{paperId}/current")
    public FcResult<PracticeRes.Detail> current(@PathVariable Integer paperId) {
        return FcResult.SUCCESS(practiceService.currentPaperRecord(paperId, me()));
    }

    @Operation(summary = "所有进行中的试卷练习")
    @GetMapping("/papers/active")
    public FcResult<List<PracticeRes.Active>> activePapers() {
        return FcResult.SUCCESS(practiceService.activePapers(me()));
    }

    @Operation(summary = "每日一练首页，不自动出题")
    @GetMapping("/daily")
    public FcResult<PracticeRes.DailyOverview> dailyOverview(@RequestParam(required = false) Integer cateId,
                                                             @RequestParam(required = false) String month) {
        return FcResult.SUCCESS(practiceService.dailyOverview(cateId, me(), month));
    }

    @Operation(summary = "获取或生成今天的每日一练")
    @PostMapping("/daily")
    public FcResult<PracticeRes.Daily> daily(@RequestParam(required = false) Integer cateId) {
        return FcResult.SUCCESS(practiceService.daily(cateId, me()));
    }

    @Operation(summary = "提交答案并由服务端判分")
    @PostMapping("/answer")
    public FcResult<PracticeRes.Answered> answer(@RequestBody @Validated PracticeReq.Answer req) {
        return FcResult.SUCCESS(practiceService.answer(req, me()));
    }

    @Operation(summary = "刷题统计")
    @GetMapping("/stats")
    public FcResult<PracticeRes.Stats> stats(@RequestParam(required = false) Integer cateId) {
        return FcResult.SUCCESS(practiceService.stats(me(), cateId));
    }

    @Operation(summary = "刷题记录列表")
    @GetMapping("/records")
    public FcResult<FcPageRes<PracticeRes.Record>> records(@RequestParam(required = false) Integer mode,
                                                           @RequestParam(required = false) Integer cateId,
                                                           @RequestParam(required = false) Integer paperId,
                                                           @RequestParam(required = false) Integer examMode,
                                                           @RequestParam(required = false) Integer page,
                                                           @RequestParam(required = false) Integer pageSize) {
        return FcResult.SUCCESS(practiceService.pageRecords(me(), mode, cateId, paperId, examMode, page, pageSize));
    }

    @Operation(summary = "刷题记录详情")
    @GetMapping("/records/{id}")
    public FcResult<PracticeRes.Detail> record(@PathVariable Integer id) {
        return FcResult.SUCCESS(practiceService.recordDetail(id, me()));
    }

    @Operation(summary = "结束本轮练习")
    @PostMapping("/records/{id}/finish")
    public FcResult<PracticeRes.Record> finish(@PathVariable Integer id) {
        return FcResult.SUCCESS(practiceService.finish(id, me()));
    }

    @Operation(summary = "尚未作答时切换练习或考试模式")
    @PutMapping("/records/{id}/exam-mode/{examMode}")
    public FcResult<PracticeRes.Record> examMode(@PathVariable Integer id, @PathVariable Integer examMode) {
        return FcResult.SUCCESS(practiceService.setExamMode(id, examMode, me()));
    }

    @Operation(summary = "交卷后生成学习分析")
    @PostMapping("/records/{id}/analysis")
    public FcResult<PracticeRes.AiNote> analysis(@PathVariable Integer id) {
        return FcResult.SUCCESS(practiceService.analyze(id, me()));
    }

    @Operation(summary = "错题列表")
    @GetMapping("/errors")
    public FcResult<FcPageRes<PracticeRes.ErrorItem>> errors(@RequestParam(required = false) Integer cateId,
                                                             @RequestParam(defaultValue = "false") boolean mastered,
                                                             @RequestParam(required = false) Integer page,
                                                             @RequestParam(required = false) Integer pageSize) {
        return FcResult.SUCCESS(practiceService.pageErrors(me(), cateId, mastered, page, pageSize));
    }

    @Operation(summary = "标记错题是否已掌握")
    @PutMapping("/errors/{questionId}/mastered/{mastered}")
    public FcResult<Boolean> mastered(@PathVariable Integer questionId, @PathVariable boolean mastered) {
        practiceService.setMastered(questionId, me(), mastered);
        return FcResult.SUCCESS(mastered);
    }

    @Operation(summary = "开始错题重练")
    @PostMapping("/errors/retry")
    public FcResult<PracticeRes.Detail> retry(@RequestBody PracticeReq.Retry req) {
        return FcResult.SUCCESS(practiceService.retryErrors(req, me()));
    }
}
