package cn.fangcai.blog.controller;

import cn.fangcai.blog.core.model.res.community.CommunityRes;
import cn.fangcai.blog.core.service.impl.CommunityService;
import cn.fangcai.blog.core.service.impl.CommentCountService;
import cn.fangcai.blog.core.service.impl.MediaService;
import cn.fangcai.common.model.dto.FcResult;
import cn.fangcai.starter.auth.FcAuthContext;
import cn.fangcai.starter.auth.FcAuthUtil;
import cn.fangcai.starter.auth.ano.FcNotCheckLogin;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.core.io.FileSystemResource;
import org.springframework.core.io.Resource;
import org.springframework.http.ContentDisposition;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/community/public")
@Tag(name = "公共能力 公开的api")
@FcNotCheckLogin
@RequiredArgsConstructor
public class CommunityPublicController {

    private final CommunityService communityService;
    private final MediaService mediaService;
    private final CommentCountService commentCounts;

    @Operation(summary = "批量查询文章的评论数")
    @GetMapping("/comment-counts/articles")
    public FcResult<Map<Integer, Integer>> articleCounts(@RequestParam List<Integer> ids) {
        return FcResult.SUCCESS(commentCounts.articles(ids, viewer()));
    }

    @Operation(summary = "批量查询教程的评论数")
    @GetMapping("/comment-counts/courses")
    public FcResult<Map<Integer, Integer>> courseCounts(@RequestParam List<Integer> ids) {
        return FcResult.SUCCESS(commentCounts.courses(ids, viewer()));
    }

    private static Integer viewer() {
        return Boolean.TRUE.equals(FcAuthUtil.isLogin()) ? FcAuthContext.getUserIdAsInt() : null;
    }

    @Operation(summary = "内容的评论与收藏状态")
    @GetMapping("/interaction/{type}/{id}")
    public FcResult<CommunityRes.Interaction> interaction(@PathVariable Integer type, @PathVariable Integer id,
                                                          @RequestParam(required = false) Integer page,
                                                          @RequestParam(required = false) Integer pageSize) {
        Integer viewer = Boolean.TRUE.equals(FcAuthUtil.isLogin()) ? FcAuthContext.getUserIdAsInt() : null;
        return FcResult.SUCCESS(communityService.interaction(type, id, viewer, page, pageSize));
    }

    @Operation(summary = "读取媒体文件")
    @GetMapping("/media/{name}")
    public ResponseEntity<Resource> media(@PathVariable String name) {
        MediaService.Stored file = mediaService.open(name);
        ContentDisposition disposition = (file.kind().isImage() ? ContentDisposition.inline() : ContentDisposition.attachment())
                .filename(file.name(), StandardCharsets.UTF_8).build();
        return ResponseEntity.ok()
                .contentType(MediaType.parseMediaType(file.kind().mime))
                .header(HttpHeaders.CONTENT_DISPOSITION, disposition.toString())
                .header("X-Content-Type-Options", "nosniff")
                .header("Content-Security-Policy", "default-src 'none'; sandbox")
                .header(HttpHeaders.CACHE_CONTROL, "public, max-age=3600")
                .body(new FileSystemResource(file.path()));
    }
}
