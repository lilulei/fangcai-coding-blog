package cn.fangcai.blog.controller;

import cn.fangcai.blog.core.model.res.bootcamp.BootcampRes;
import cn.fangcai.blog.core.service.impl.BootcampService;
import cn.fangcai.common.model.dto.FcResult;
import cn.fangcai.starter.auth.FcAuthContext;
import cn.fangcai.starter.auth.FcAuthUtil;
import cn.fangcai.starter.auth.ano.FcNotCheckLogin;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 训练营公开接口，只返回已发布内容。已登录时附带当前用户自己的学习状态。
 */
@RestController
@RequestMapping("/bootcamp/public")
@Tag(name = "训练营 公开的api")
@FcNotCheckLogin
@RequiredArgsConstructor
public class BootcampPublicController {

    private final BootcampService bootcampService;

    private static Integer viewer() {
        return Boolean.TRUE.equals(FcAuthUtil.isLogin()) ? FcAuthContext.getUserIdAsInt() : null;
    }

    @Operation(summary = "训练营列表")
    @GetMapping("/list")
    public FcResult<List<BootcampRes.Bootcamp>> list() {
        return FcResult.SUCCESS(bootcampService.list(viewer()));
    }

    @Operation(summary = "训练营详情")
    @GetMapping("/{id}")
    public FcResult<BootcampRes.Bootcamp> detail(@PathVariable Integer id) {
        return FcResult.SUCCESS(bootcampService.detail(id, viewer()));
    }

    @Operation(summary = "知识卡片列表")
    @GetMapping("/{id}/cards")
    public FcResult<List<BootcampRes.Card>> cards(@PathVariable Integer id,
                                                  @RequestParam(required = false) String filter,
                                                  @RequestParam(required = false) String keyword) {
        return FcResult.SUCCESS(bootcampService.cards(id, viewer(), filter, keyword));
    }

    @Operation(summary = "今日卡片")
    @GetMapping("/{id}/today-cards")
    public FcResult<List<BootcampRes.Card>> todayCards(@PathVariable Integer id) {
        return FcResult.SUCCESS(bootcampService.todayCards(id, viewer()));
    }

    @Operation(summary = "训练营教程目录")
    @GetMapping("/{id}/tutorial")
    public FcResult<BootcampRes.Tutorial> tutorial(@PathVariable Integer id) {
        return FcResult.SUCCESS(bootcampService.tutorial(id));
    }

    @Operation(summary = "知识卡片详情")
    @GetMapping("/card/{cardId}")
    public FcResult<BootcampRes.CardDetail> cardDetail(@PathVariable Integer cardId) {
        return FcResult.SUCCESS(bootcampService.cardDetail(cardId, viewer()));
    }
}
