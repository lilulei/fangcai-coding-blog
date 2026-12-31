package cn.fangcai.blog.core.model.res.community;

import cn.fangcai.blog.uitls.MindMapTree;
import cn.fangcai.common.model.dto.FcPageRes;

import java.time.LocalDateTime;
import java.util.List;

/**
 * 站点公共能力的响应对象。
 */
public final class CommunityRes {

    private CommunityRes() {
    }

    public record Author(String nickName, String avatar, String avatarStr) {
    }

    public record Comment(Integer id, Author author, String replyToName, String content, boolean pending,
                          boolean mine, LocalDateTime postTime, List<Comment> replies) {
    }

    /**
     * @param commentsLocked 当前访问者无权阅读全文，评论不展示
     * @param total          可见评论总数（含回复）
     */
    public record Interaction(boolean favorited, long favoriteCount, boolean commentEnabled, int maxLength,
                              String notice, boolean commentsLocked, long total, FcPageRes<Comment> comments) {
    }

    public record CommentAdded(Integer id, boolean pending, int points) {
    }

    /** @param link 内容已下线时为 null */
    public record Favorite(Integer targetType, Integer targetId, String title, String link, LocalDateTime time) {
    }

    public record MyComment(Integer id, Integer targetType, String title, String link, String content,
                            Integer status, LocalDateTime time) {
    }

    public record Message(Integer id, Integer type, String title, String content, String link, boolean read,
                          LocalDateTime time) {
    }

    public record PointsRule(String code, String name, String description, int points, int dailyLimit,
                             int todayCount) {
    }

    public record Points(int total, int today, int level, String levelName, Integer nextLevelPoints,
                         int checkinStreak, boolean checkedIn, List<PointsRule> rules, List<PointsItem> recent, int balance,
                         int aiBalance) {
    }

    public record PointsItem(Integer id, String ruleCode, String ruleName, int points, String remark,
                             LocalDateTime time, int pointsKind, int balanceAfter) {
    }

    public record Profile(Integer id, String loginName, String nickName, String avatar, String avatarStr,
                          String bio, boolean vip, LocalDateTime vipEndTime, LocalDateTime createTime,
                          int points, String levelName, long favorites, long comments, long unreadMessages,
                          long mindMaps, long learnedCards, long punchDays, int answeredQuestions,
                          int balance, int aiPoints) {
    }

    public record Category(Integer id, String title, String description) {
    }

    public record MindMapItem(Integer id, String title, Integer categoryId, String categoryName, int nodeCount,
                              LocalDateTime editTime) {
    }

    public record MindMapDetail(Integer id, String title, Integer categoryId, MindMapTree.Node root,
                                LocalDateTime editTime) {
    }

    public record AdminComment(Integer id, Integer userId, String nickName, Integer targetType, Integer targetId,
                               String targetTitle, String link, boolean reply, String content, Integer status,
                               LocalDateTime time) {
    }

    public record AdminCategory(Integer id, String title, String description, Integer status, Integer orderNum,
                                long mindMapCount, LocalDateTime updateTime) {
    }

    public record ConfigItem(String key, String group, String name, String description, String type,
                             String value, String defaultValue, int min, int max, boolean customized,
                             boolean secret, boolean secretSet) {
    }

    public record Media(Integer id, String name, String contentType, long size, String url, String uploader,
                        LocalDateTime time, String storageType, long refCount) {
    }

    public record MediaRef(Integer id, String ownerType, Integer ownerId, String ownerTitle, String field) {
    }

    public record MediaDetail(Integer id, String name, String contentType, long size, String url, String uploader,
                              LocalDateTime time, String storageType, long refCount, List<MediaRef> refs) {
    }

    /** 图片、PDF、Word 和文本上限、视频上限，单位字节 */
    public record MediaLimits(long maxFileSize, long maxVideoSize) {
    }

    /** 上传文档并转成 Markdown。file 是已保存的原文件，markdown 是转换后的正文。 */
    public record MediaMarkdown(Media file, String markdown) {
    }
}
