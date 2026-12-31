package cn.fangcai.blog.controller;

import cn.fangcai.blog.core.model.req.bootcamp.BootcampReq;
import cn.fangcai.blog.core.model.res.bootcamp.BootcampRes;
import cn.fangcai.blog.core.service.impl.BootcampService;
import cn.fangcai.common.model.dto.FcResult;
import cn.fangcai.starter.auth.FcAuthContext;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

/**
 * 个人学习接口，需要登录。所有读写都限定在当前登录用户。
 */
@RestController
@RequestMapping("/bootcamp/study")
@Tag(name = "训练营 学习")
@RequiredArgsConstructor
public class BootcampStudyController {

    private final BootcampService bootcampService;

    private static Integer me() {
        return FcAuthContext.getUserIdAsInt();
    }

    @Operation(summary = "加入训练营（已关闭，绑定只能由管理员操作）")
    @PostMapping("/{id}/join")
    public FcResult<Boolean> join(@PathVariable Integer id) {
        bootcampService.join(id, me());
        return FcResult.SUCCESS(true);
    }

    @Operation(summary = "标记卡片是否学完")
    @PutMapping("/card/{cardId}/learned/{learned}")
    public FcResult<Boolean> markLearned(@PathVariable Integer cardId, @PathVariable Boolean learned) {
        bootcampService.markLearned(cardId, me(), learned);
        return FcResult.SUCCESS(learned);
    }

    @Operation(summary = "标记卡片里的一篇文章是否学完")
    @PutMapping("/card/{cardId}/article/{articleId}/learned/{learned}")
    public FcResult<Boolean> markArticleLearned(@PathVariable Integer cardId, @PathVariable Integer articleId,
                                                @PathVariable Boolean learned) {
        bootcampService.markArticleLearned(cardId, articleId, me(), learned);
        return FcResult.SUCCESS(learned);
    }

    @Operation(summary = "开始学习卡片")
    @PostMapping("/card/{cardId}/start")
    public FcResult<Boolean> startCard(@PathVariable Integer cardId) {
        bootcampService.startCard(cardId, me());
        return FcResult.SUCCESS(true);
    }

    @Operation(summary = "上报学习时长")
    @PostMapping("/{id}/study-time")
    public FcResult<Boolean> addStudyTime(@PathVariable Integer id, @RequestBody @Validated BootcampReq.StudyTime req) {
        bootcampService.addStudyTime(id, me(), req.getSeconds());
        return FcResult.SUCCESS(true);
    }

    @Operation(summary = "学习统计")
    @GetMapping("/{id}/learn-stats")
    public FcResult<BootcampRes.LearnStats> learnStats(@PathVariable Integer id) {
        return FcResult.SUCCESS(bootcampService.learnStats(id, me()));
    }

    @Operation(summary = "打卡统计与记录")
    @GetMapping("/{id}/punch-stats")
    public FcResult<BootcampRes.PunchStats> punchStats(@PathVariable Integer id) {
        return FcResult.SUCCESS(bootcampService.punchStats(id, me()));
    }

    @Operation(summary = "打卡动态")
    @GetMapping("/{id}/punch-feed")
    public FcResult<BootcampRes.PunchFeed> punchFeed(@PathVariable Integer id,
                                                     @RequestParam(defaultValue = "false") boolean mine) {
        return FcResult.SUCCESS(bootcampService.punchFeed(id, me(), mine));
    }

    @Operation(summary = "今日打卡")
    @PostMapping("/{id}/punch")
    public FcResult<BootcampRes.PunchStats> punch(@PathVariable Integer id,
                                                  @RequestBody @Validated BootcampReq.Punch req) {
        return FcResult.SUCCESS(bootcampService.punch(id, me(), req.getNote()));
    }

    @Operation(summary = "Anki 统计")
    @GetMapping("/{id}/anki-stats")
    public FcResult<BootcampRes.AnkiStats> ankiStats(@PathVariable Integer id) {
        return FcResult.SUCCESS(bootcampService.ankiStats(id, me()));
    }

    @Operation(summary = "Anki 待复习队列")
    @GetMapping("/{id}/anki-queue")
    public FcResult<BootcampRes.AnkiQueue> ankiQueue(@PathVariable Integer id,
                                                    @RequestParam(required = false) Integer learnCardId,
                                                    @RequestParam(required = false) String examSubject) {
        return FcResult.SUCCESS(bootcampService.ankiQueue(id, me(), learnCardId, examSubject));
    }

    @Operation(summary = "提交 Anki 复习评分")
    @PostMapping("/anki-review")
    public FcResult<BootcampRes.AnkiResult> review(@RequestBody @Validated BootcampReq.AnkiReview req) {
        return FcResult.SUCCESS(bootcampService.review(req.getAnkiCardId(), me(), req.getRating()));
    }
}
