package cn.fangcai.blog.controller;

import cn.fangcai.blog.core.model.req.community.CommunityReq;
import cn.fangcai.blog.core.model.res.community.CommunityRes;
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
 * 个人数据接口，需要登录。所有读写都限定在当前登录用户。
 */
@RestController
@RequestMapping("/community")
@Tag(name = "公共能力 个人")
@RequiredArgsConstructor
public class CommunityController {

    private final CommunityService community;
    private final MessageService messages;
    private final PointsService points;
    private final ProfileService profile;
    private final MindMapService mindMaps;

    private static Integer me() {
        return FcAuthContext.getUserIdAsInt();
    }

    @Operation(summary = "发表评论")
    @PostMapping("/comments")
    public FcResult<CommunityRes.CommentAdded> addComment(@RequestBody @Validated CommunityReq.CommentAdd req) {
        return FcResult.SUCCESS(community.addComment(req, me()));
    }

    @Operation(summary = "删除自己的评论")
    @DeleteMapping("/comments/{id}")
    public FcResult<Boolean> deleteComment(@PathVariable Integer id) {
        community.deleteComment(id, me());
        return FcResult.SUCCESS(true);
    }

    @Operation(summary = "我的评论")
    @GetMapping("/comments")
    public FcResult<FcPageRes<CommunityRes.MyComment>> myComments(@RequestParam(required = false) Integer page,
                                                                  @RequestParam(required = false) Integer pageSize) {
        return FcResult.SUCCESS(community.myComments(me(), page, pageSize));
    }

    @Operation(summary = "收藏或取消收藏")
    @PutMapping("/favorites/{type}/{id}/{on}")
    public FcResult<Boolean> favorite(@PathVariable Integer type, @PathVariable Integer id, @PathVariable Boolean on,
                                      @RequestParam(required = false) String remark) {
        return FcResult.SUCCESS(community.setFavorite(type, id, on, me(), remark));
    }

    @Operation(summary = "我的收藏")
    @GetMapping("/favorites")
    public FcResult<FcPageRes<CommunityRes.Favorite>> myFavorites(@RequestParam(required = false) Integer type,
                                                                  @RequestParam(required = false) Integer page,
                                                                  @RequestParam(required = false) Integer pageSize) {
        return FcResult.SUCCESS(community.myFavorites(me(), type, page, pageSize));
    }

    @Operation(summary = "站内信列表")
    @GetMapping("/messages")
    public FcResult<FcPageRes<CommunityRes.Message>> messages(@RequestParam(required = false) Integer type,
                                                              @RequestParam(defaultValue = "false") boolean unread,
                                                              @RequestParam(required = false) Integer page,
                                                              @RequestParam(required = false) Integer pageSize) {
        return FcResult.SUCCESS(messages.list(me(), type, unread, page, pageSize));
    }

    @Operation(summary = "未读站内信数")
    @GetMapping("/messages/unread")
    public FcResult<Long> unread() {
        return FcResult.SUCCESS(messages.unread(me()));
    }

    @Operation(summary = "标记已读")
    @PutMapping("/messages/{id}/read")
    public FcResult<Boolean> read(@PathVariable Integer id) {
        messages.markRead(id, me());
        return FcResult.SUCCESS(true);
    }

    @Operation(summary = "全部标记已读")
    @PutMapping("/messages/read-all")
    public FcResult<Integer> readAll() {
        return FcResult.SUCCESS(messages.markAllRead(me()));
    }

    @Operation(summary = "删除站内信")
    @DeleteMapping("/messages/{id}")
    public FcResult<Boolean> deleteMessage(@PathVariable Integer id) {
        messages.delete(id, me());
        return FcResult.SUCCESS(true);
    }

    @Operation(summary = "我的积分")
    @GetMapping("/points")
    public FcResult<CommunityRes.Points> points() {
        return FcResult.SUCCESS(points.summary(me()));
    }

    @Operation(summary = "每日签到，积分由服务端决定")
    @PostMapping("/points/checkin")
    public FcResult<Integer> checkin() {
        return FcResult.SUCCESS(points.checkin(me()));
    }

    @Operation(summary = "积分记录")
    @GetMapping("/points/records")
    public FcResult<FcPageRes<CommunityRes.PointsItem>> pointsRecords(@RequestParam(required = false) String rule,
                                                                      @RequestParam(required = false) Integer kind,
                                                                      @RequestParam(required = false) Integer page,
                                                                      @RequestParam(required = false) Integer pageSize) {
        return FcResult.SUCCESS(points.records(me(), rule, kind, page, pageSize));
    }

    @Operation(summary = "个人中心")
    @GetMapping("/profile")
    public FcResult<CommunityRes.Profile> profile() {
        return FcResult.SUCCESS(profile.profile(me()));
    }

    @Operation(summary = "修改个人资料")
    @PutMapping("/profile")
    public FcResult<Boolean> saveProfile(@RequestBody @Validated CommunityReq.ProfileSave req) {
        profile.save(req, me());
        return FcResult.SUCCESS(true);
    }

    @Operation(summary = "可选的知识分类")
    @GetMapping("/categories")
    public FcResult<List<CommunityRes.Category>> categories() {
        return FcResult.SUCCESS(mindMaps.categories());
    }

    @Operation(summary = "我的思维导图")
    @GetMapping("/mind-maps")
    public FcResult<FcPageRes<CommunityRes.MindMapItem>> mindMaps(@RequestParam(required = false) Integer categoryId,
                                                                  @RequestParam(required = false) String keyword,
                                                                  @RequestParam(required = false) Integer page,
                                                                  @RequestParam(required = false) Integer pageSize) {
        return FcResult.SUCCESS(mindMaps.list(me(), categoryId, keyword, page, pageSize));
    }

    @Operation(summary = "思维导图详情")
    @GetMapping("/mind-maps/{id}")
    public FcResult<CommunityRes.MindMapDetail> mindMap(@PathVariable Integer id) {
        return FcResult.SUCCESS(mindMaps.detail(id, me()));
    }

    @Operation(summary = "新建思维导图")
    @PostMapping("/mind-maps")
    public FcResult<Integer> createMindMap(@RequestBody @Validated CommunityReq.MindMapSave req) {
        return FcResult.SUCCESS(mindMaps.create(req, me()));
    }

    @Operation(summary = "保存思维导图")
    @PutMapping("/mind-maps")
    public FcResult<Integer> updateMindMap(@RequestBody @Validated CommunityReq.MindMapSave req) {
        return FcResult.SUCCESS(mindMaps.update(req, me()));
    }

    @Operation(summary = "删除思维导图")
    @DeleteMapping("/mind-maps/{id}")
    public FcResult<Boolean> deleteMindMap(@PathVariable Integer id) {
        mindMaps.delete(id, me());
        return FcResult.SUCCESS(true);
    }
}
