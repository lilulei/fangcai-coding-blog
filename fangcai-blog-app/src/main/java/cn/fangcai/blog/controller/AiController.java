package cn.fangcai.blog.controller;

import cn.fangcai.blog.core.model.req.studio.StudioReq;
import cn.fangcai.blog.core.model.res.community.CommunityRes;
import cn.fangcai.blog.core.model.res.studio.StudioRes;
import cn.fangcai.blog.core.service.impl.*;
import cn.fangcai.common.model.dto.FcPageRes;
import cn.fangcai.common.model.dto.FcResult;
import cn.fangcai.common.model.exception.FcBusinessException;
import cn.fangcai.starter.auth.FcAuthContext;
import com.fasterxml.jackson.databind.ObjectMapper;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.method.annotation.StreamingResponseBody;

import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.Map;

/**
 * 个人 AI 对话接口，需要登录。所有读写都限定在当前登录用户。
 */
@RestController
@RequestMapping("/ai")
@Tag(name = "AI 对话")
@RequiredArgsConstructor
public class AiController {

    private final AiChatService chats;
    private final ObjectMapper mapper;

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

    @Operation(summary = "流式发送消息")
    @PostMapping(value = "/chats/send-stream", produces = MediaType.TEXT_EVENT_STREAM_VALUE)
    public ResponseEntity<StreamingResponseBody> chatsSendStream(@RequestBody @Validated StudioReq.ChatSend req) {
        Integer userId = me();
        StreamingResponseBody body = out -> {
            try {
                StudioRes.ChatDetail chat = chats.sendStream(req, userId, delta -> writeEvent(out, "delta", Map.of("text", delta)));
                writeEvent(out, "done", chat);
            } catch (AiChatService.StoppedException e) {
                writeEventQuietly(out, "stopped", Map.of("text", e.partial(), "message", "已停止生成"));
            } catch (FcBusinessException e) {
                writeEventQuietly(out, "error", Map.of("message", e.getMessage() == null ? "发送失败" : e.getMessage()));
            } catch (Exception e) {
                if (disconnected(e)) {
                    chats.stop(userId);
                    return;
                }
                writeEventQuietly(out, "error", Map.of("message", "发送失败，请稍后重试"));
            }
        };
        return ResponseEntity.ok()
                .contentType(MediaType.TEXT_EVENT_STREAM)
                .header("Cache-Control", "no-cache")
                .header("X-Accel-Buffering", "no")
                .body(body);
    }

    @Operation(summary = "停止当前生成")
    @PostMapping("/chats/stop")
    public FcResult<Boolean> chatsStop() {
        chats.stop(me());
        return FcResult.SUCCESS(true);
    }

    private void writeEvent(java.io.OutputStream out, String event, Object data) {
        try {
            out.write(("event: " + event + "\ndata: " + mapper.writeValueAsString(data) + "\n\n").getBytes(StandardCharsets.UTF_8));
            out.flush();
        } catch (java.io.IOException e) {
            throw new IllegalStateException(e);
        }
    }

    private void writeEventQuietly(java.io.OutputStream out, String event, Object data) {
        try {
            writeEvent(out, event, data);
        } catch (RuntimeException ignored) {
            // 客户端已断开时不再抛出
        }
    }

    private static boolean disconnected(Throwable error) {
        for (Throwable t = error; t != null; t = t.getCause()) {
            if (t instanceof java.io.IOException) {
                return true;
            }
            String message = t.getMessage();
            if (message != null && (message.contains("Broken pipe") || message.contains("Connection reset"))) {
                return true;
            }
        }
        return false;
    }

    @Operation(summary = "删除对话")
    @DeleteMapping("/chats/{id}")
    public FcResult<Boolean> chatsDelete(@PathVariable Integer id) {
        chats.delete(id, me());
        return FcResult.SUCCESS(true);
    }
}
