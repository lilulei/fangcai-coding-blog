package cn.fangcai.blog.controller;

import cn.fangcai.blog.core.model.req.studio.StudioReq;
import cn.fangcai.blog.core.model.res.community.CommunityRes;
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
 * 个人 AI 对话接口，需要登录。所有读写都限定在当前登录用户。
 */
@RestController
@RequestMapping("/ai")
@Tag(name = "AI 对话")
@RequiredArgsConstructor
public class AiController {

    private final AiChatService chats;

    private static Integer me() {
        return FcAuthContext.getUserIdAsInt();
    }

    @Operation(summary = "AI 服务状态")
    @GetMapping("/status")
    public FcResult<StudioRes.AiStatus> chatsStatus() {
        return FcResult.SUCCESS(chats.status(me()));
    }

    @Operation(summary = "我的 AI 积分消费记录")
    @GetMapping("/usage")
    public FcResult<FcPageRes<CommunityRes.PointsItem>> usage(
            @RequestParam(required = false) Integer page, @RequestParam(required = false) Integer pageSize) {
        return FcResult.SUCCESS(chats.usage(me(), page, pageSize));
    }

    @Operation(summary = "我的对话")
    @GetMapping("/chats")
    public FcResult<List<StudioRes.Chat>> chatsList() {
        return FcResult.SUCCESS(chats.list(me()));
    }

    @Operation(summary = "对话详情")
    @GetMapping("/chats/{id}")
    public FcResult<StudioRes.ChatDetail> chatsDetail(@PathVariable Integer id) {
        return FcResult.SUCCESS(chats.detail(id, me()));
    }

    @Operation(summary = "发送消息")
    @PostMapping("/chats/send")
    public FcResult<StudioRes.ChatDetail> chatsSend(@RequestBody @Validated StudioReq.ChatSend req) {
        return FcResult.SUCCESS(chats.send(req, me()));
    }

    @Operation(summary = "删除对话")
    @DeleteMapping("/chats/{id}")
    public FcResult<Boolean> chatsDelete(@PathVariable Integer id) {
        chats.delete(id, me());
        return FcResult.SUCCESS(true);
    }
}
