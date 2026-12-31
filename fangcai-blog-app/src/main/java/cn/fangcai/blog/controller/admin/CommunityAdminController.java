package cn.fangcai.blog.controller.admin;

import cn.fangcai.blog.core.model.req.community.CommunityReq;
import cn.fangcai.blog.core.model.res.community.CommunityRes;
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
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

/**
 * 评论、通用配置、媒体文件和知识分类的后台接口。每个接口都单独声明权限码。
 */
@RestController
@RequestMapping("/admin")
@Tag(name = "公共能力管理")
@RequiredArgsConstructor
public class CommunityAdminController {

    private final CommunityService community;
    private final SiteConfigService config;
    private final MediaService media;
    private final MindMapService mindMaps;

    @Operation(summary = "分页查询评论")
    @PostMapping("/comment/page")
    @FcCheckAuth(values = {"comment:page"})
    public FcResult<FcPageRes<CommunityRes.AdminComment>> commentPage(@RequestBody @Validated CommunityReq.AdminPage req) {
        return FcResult.SUCCESS(community.adminPage(req));
    }

    @Operation(summary = "公开或隐藏评论")
    @PutMapping("/comment/status/{id}/{status}")
    @FcCheckAuth(values = {"comment:status"})
    public FcResult<Boolean> commentStatus(@PathVariable Integer id, @PathVariable Integer status) {
        community.adminStatus(id, status);
        return FcResult.SUCCESS(true);
    }

    @Operation(summary = "删除评论")
    @DeleteMapping("/comment/{id}")
    @FcCheckAuth(values = {"comment:del"})
    public FcResult<Boolean> commentDelete(@PathVariable Integer id) {
        community.adminDelete(id);
        return FcResult.SUCCESS(true);
    }

    @Operation(summary = "通用配置列表")
    @GetMapping("/site-config")
    @FcCheckAuth(values = {"siteConfig:page"})
    public FcResult<List<CommunityRes.ConfigItem>> configs() {
        return FcResult.SUCCESS(config.list());
    }

    @Operation(summary = "修改通用配置")
    @PutMapping("/site-config")
    @FcCheckAuth(values = {"siteConfig:edit"})
    public FcResult<Boolean> saveConfig(@RequestBody @Validated CommunityReq.ConfigSave req) {
        config.save(req.getKey(), req.getValue(), FcAuthContext.getUserIdAsInt());
        return FcResult.SUCCESS(true);
    }

    @Operation(summary = "恢复默认配置")
    @DeleteMapping("/site-config/{key}")
    @FcCheckAuth(values = {"siteConfig:edit"})
    public FcResult<Boolean> resetConfig(@PathVariable String key) {
        config.reset(key);
        return FcResult.SUCCESS(true);
    }

    @Operation(summary = "分页查询媒体文件")
    @PostMapping("/media/page")
    @FcCheckAuth(values = {"media:page"})
    public FcResult<FcPageRes<CommunityRes.Media>> mediaPage(@RequestBody @Validated CommunityReq.AdminPage req) {
        return FcResult.SUCCESS(media.list(req));
    }

    @Operation(summary = "读取上传大小上限")
    @GetMapping("/media/limits")
    @FcCheckAuth(values = {"media:page", "media:add"}, type = FcCheckAuth.Type.OR)
    public FcResult<CommunityRes.MediaLimits> mediaLimits() {
        return FcResult.SUCCESS(media.limits());
    }

    @Operation(summary = "查看媒体文件及引用")
    @GetMapping("/media/{id}")
    @FcCheckAuth(values = {"media:page"})
    public FcResult<CommunityRes.MediaDetail> mediaDetail(@PathVariable Integer id) {
        return FcResult.SUCCESS(media.detail(id));
    }

    @Operation(summary = "上传媒体文件")
    @PostMapping("/media")
    @FcCheckAuth(values = {"media:add"})
    public FcResult<CommunityRes.Media> upload(@RequestParam(value = "file", required = false) MultipartFile file) {
        return FcResult.SUCCESS(media.upload(file, FcAuthContext.getUserIdAsInt()));
    }

    @Operation(summary = "上传文档并转成 Markdown")
    @PostMapping("/media/markdown")
    @FcCheckAuth(values = {"media:add"})
    public FcResult<CommunityRes.MediaMarkdown> markdown(@RequestParam(value = "file", required = false) MultipartFile file) {
        return FcResult.SUCCESS(media.convert(file, FcAuthContext.getUserIdAsInt()));
    }

    @Operation(summary = "删除媒体文件")
    @DeleteMapping("/media/{id}")
    @FcCheckAuth(values = {"media:del"})
    public FcResult<Boolean> mediaDelete(@PathVariable Integer id) {
        media.delete(id);
        return FcResult.SUCCESS(true);
    }

    @Operation(summary = "分页查询知识分类")
    @PostMapping("/knowledge-category/page")
    @FcCheckAuth(values = {"knowledgeCate:page"})
    public FcResult<FcPageRes<CommunityRes.AdminCategory>> categoryPage(@RequestBody @Validated CommunityReq.AdminPage req) {
        return FcResult.SUCCESS(mindMaps.adminPage(req));
    }

    @Operation(summary = "新增知识分类")
    @PostMapping("/knowledge-category")
    @FcCheckAuth(values = {"knowledgeCate:add"})
    public FcResult<Integer> addCategory(@RequestBody @Validated CommunityReq.CategorySave req) {
        return FcResult.SUCCESS(mindMaps.addCategory(req));
    }

    @Operation(summary = "编辑知识分类")
    @PutMapping("/knowledge-category")
    @FcCheckAuth(values = {"knowledgeCate:edit"})
    public FcResult<Integer> editCategory(@RequestBody @Validated CommunityReq.CategorySave req) {
        return FcResult.SUCCESS(mindMaps.editCategory(req));
    }

    @Operation(summary = "发布或下线知识分类")
    @PutMapping("/knowledge-category/status/{id}/{status}")
    @FcCheckAuth(values = {"knowledgeCate:status"})
    public FcResult<Boolean> categoryStatus(@PathVariable Integer id, @PathVariable Integer status) {
        mindMaps.categoryStatus(id, status);
        return FcResult.SUCCESS(true);
    }

    @Operation(summary = "删除知识分类")
    @DeleteMapping("/knowledge-category/{id}")
    @FcCheckAuth(values = {"knowledgeCate:del"})
    public FcResult<Boolean> deleteCategory(@PathVariable Integer id) {
        mindMaps.deleteCategory(id);
        return FcResult.SUCCESS(true);
    }
}
