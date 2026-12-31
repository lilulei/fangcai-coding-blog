package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.consts.BlogErrorCodeEnum;
import cn.fangcai.blog.core.mapper.PointsRecordMapper;
import cn.fangcai.blog.core.mapper.SiteCommentMapper;
import cn.fangcai.blog.core.mapper.UserFavoriteMapper;
import cn.fangcai.blog.core.model.entity.SiteComment;
import cn.fangcai.blog.core.model.entity.UserFavorite;
import cn.fangcai.blog.core.model.req.community.CommunityReq;
import cn.fangcai.blog.core.model.res.community.CommunityRes;
import cn.fangcai.blog.core.service.impl.CommunitySupport.Key;
import cn.fangcai.blog.core.service.impl.CommunitySupport.Target;
import cn.fangcai.blog.core.service.impl.SiteConfigService.Item;
import cn.fangcai.blog.uitls.PlainText;
import cn.fangcai.common.model.dto.FcPageRes;
import cn.fangcai.common.model.exception.FcBusinessException;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.*;
import java.util.stream.Collectors;
import java.util.stream.Stream;

import static cn.fangcai.blog.core.service.impl.BootcampSupport.*;
import static cn.fangcai.blog.core.service.impl.CommunitySupport.*;

/**
 * 评论与收藏。userId 只能来自登录态；公开查询中 userId 为 null 表示游客。
 */
@Service
@RequiredArgsConstructor
public class CommunityService {

    static final int PENDING = 0;
    static final int VISIBLE = 1;
    static final int HIDDEN = 2;
    private static final int PER_MINUTE_LIMIT = 5;
    private static final int REPLY_LIMIT = 500;

    private final CommunitySupport support;
    private final SiteCommentMapper commentMapper;
    private final UserFavoriteMapper favoriteMapper;
    private final PointsRecordMapper lockMapper;
    private final SiteConfigService config;
    private final MessageService messages;
    private final PointsService points;

    // ---------- 评论 ----------

    public CommunityRes.Interaction interaction(Integer type, Integer id, Integer userId, Integer page, Integer size) {
        Key key = key(type, id);
        Target target = support.require(key);
        long favorites = favoriteMapper.selectCount(Wrappers.<UserFavorite>lambdaQuery()
                .eq(UserFavorite::getTargetType, key.type()).eq(UserFavorite::getTargetId, key.id()));
        boolean favorited = userId != null && favoriteMapper.selectCount(favoriteOf(userId, key)) > 0;
        SiteConfigService.Values values = config.values();
        boolean enabled = values.on(Item.COMMENT_ENABLED);
        int max = values.number(Item.COMMENT_MAX_LENGTH);
        String notice = values.text(Item.COMMENT_NOTICE);
        Page<SiteComment> request = page(page, size);
        if (!support.canRead(target, userId)) {
            return new CommunityRes.Interaction(favorited, favorites, enabled, max, notice, true, 0,
                    pageRes(request, List.of()));
        }

        long total = commentMapper.selectCount(visible(key, userId).and(q -> q.isNull(SiteComment::getRootId)
                .or().exists("SELECT 1 FROM site_comment r WHERE r.id = site_comment.root_id AND r.is_deleted = 0 AND r.status = 1")));
        Page<SiteComment> p = commentMapper.selectPage(request, visible(key, userId)
                .isNull(SiteComment::getRootId).orderByDesc(SiteComment::getPostTime, SiteComment::getId));
        List<SiteComment> replies = p.getRecords().isEmpty() ? List.of()
                : commentMapper.selectList(visible(key, userId)
                .in(SiteComment::getRootId, p.getRecords().stream().map(SiteComment::getId).toList())
                .orderByAsc(SiteComment::getPostTime, SiteComment::getId).last("LIMIT " + REPLY_LIMIT));
        Map<Integer, CommunityRes.Author> authors = support.authors(Stream.concat(p.getRecords().stream(), replies.stream())
                .flatMap(c -> Stream.of(c.getUserId(), c.getReplyUserId())).toList());
        Map<Integer, List<CommunityRes.Comment>> byRoot = replies.stream().collect(Collectors.groupingBy(
                SiteComment::getRootId, Collectors.mapping(c -> toRes(c, userId, authors, List.of()), Collectors.toList())));
        return new CommunityRes.Interaction(favorited, favorites, enabled, max, notice, false, total,
                pageRes(p, p.getRecords().stream()
                        .map(c -> toRes(c, userId, authors, byRoot.getOrDefault(c.getId(), List.of()))).toList()));
    }

    /** 已公开的评论，以及自己待审核的评论 */
    private static LambdaQueryWrapper<SiteComment> visible(Key key, Integer userId) {
        LambdaQueryWrapper<SiteComment> q = Wrappers.<SiteComment>lambdaQuery()
                .eq(SiteComment::getTargetType, key.type()).eq(SiteComment::getTargetId, key.id());
        if (userId == null) {
            return q.eq(SiteComment::getStatus, VISIBLE);
        }
        return q.and(w -> w.eq(SiteComment::getStatus, VISIBLE)
                .or(o -> o.eq(SiteComment::getStatus, PENDING).eq(SiteComment::getUserId, userId)));
    }

    private static CommunityRes.Comment toRes(SiteComment c, Integer userId, Map<Integer, CommunityRes.Author> authors,
                                              List<CommunityRes.Comment> replies) {
        return new CommunityRes.Comment(c.getId(), author(authors, c.getUserId()),
                c.getReplyUserId() == null ? null : author(authors, c.getReplyUserId()).nickName(),
                c.getContent(), c.getStatus() == PENDING, c.getUserId().equals(userId), c.getPostTime(), replies);
    }

    static String checkContent(String raw, int max) {
        String content = PlainText.clean(raw);
        if (content.isEmpty()) {
            throw badRequest("评论内容不能为空");
        }
        if (content.length() > max) {
            throw badRequest("评论内容不能超过 " + max + " 字");
        }
        if (PlainText.hasActiveMarkup(content)) {
            throw badRequest("评论仅支持纯文本，请去掉其中的 HTML 标签");
        }
        return content;
    }

    @Transactional(isolation = Isolation.READ_COMMITTED)
    public CommunityRes.CommentAdded addComment(CommunityReq.CommentAdd req, Integer userId) {
        requireUser(userId);
        SiteConfigService.Values values = config.values();
        if (!values.on(Item.COMMENT_ENABLED)) {
            throw new FcBusinessException(BlogErrorCodeEnum.COMMENT_DISABLED);
        }
        String content = checkContent(req.getContent(), values.number(Item.COMMENT_MAX_LENGTH));
        Key key = key(req.getTargetType(), req.getTargetId());
        Target target = support.require(key);
        if (!support.canRead(target, userId)) {
            throw badRequest("获得全文阅读权限后才能评论");
        }
        lockMapper.lockUser(userId);
        LocalDateTime now = now();
        if (commentMapper.countRecent(userId, now.minusMinutes(1)) >= PER_MINUTE_LIMIT) {
            throw new FcBusinessException(BlogErrorCodeEnum.COMMENT_TOO_FREQUENT);
        }

        SiteComment c = new SiteComment();
        c.setUserId(userId);
        c.setTargetType(key.type());
        c.setTargetId(key.id());
        c.setContent(content);
        c.setPostTime(now);
        c.setStatus(values.on(Item.COMMENT_REVIEW) ? PENDING : VISIBLE);
        if (req.getReplyToId() != null) {
            SiteComment parent = commentMapper.selectById(req.getReplyToId());
            if (parent == null || !keyOf(parent).equals(key) || parent.getStatus() != VISIBLE) {
                throw new FcBusinessException(BlogErrorCodeEnum.COMMENT_NOT_FOUND);
            }
            Integer rootId = parent.getRootId() == null ? parent.getId() : parent.getRootId();
            SiteComment root = commentMapper.selectOne(Wrappers.<SiteComment>lambdaQuery()
                    .eq(SiteComment::getId, rootId).last("FOR UPDATE"));
            if (root == null || root.getStatus() != VISIBLE) {
                throw new FcBusinessException(BlogErrorCodeEnum.COMMENT_NOT_FOUND);
            }
            c.setRootId(rootId);
            c.setReplyToId(parent.getId());
            c.setReplyUserId(parent.getUserId());
        }
        commentMapper.insert(c);
        int awarded = c.getStatus() == VISIBLE ? onPublished(c, target) : 0;
        return new CommunityRes.CommentAdded(c.getId(), c.getStatus() == PENDING, awarded);
    }

    /** 评论公开后通知被回复人并发放积分 */
    private int onPublished(SiteComment c, Target target) {
        if (c.getReplyUserId() != null && !c.getReplyUserId().equals(c.getUserId())) {
            String name = author(support.authors(List.of(c.getUserId())), c.getUserId()).nickName();
            messages.send(c.getReplyUserId(), MessageService.REPLY, name + " 回复了你在「" + target.title() + "」下的评论",
                    c.getContent(), target.link());
        }
        return points.award(c.getUserId(), PointsService.Rule.COMMENT, c.getTargetType() + ":" + c.getTargetId(),
                "评论「" + target.title() + "」");
    }

    @Transactional
    public void deleteComment(Integer id, Integer userId) {
        SiteComment c = lockComment(id);
        if (!c.getUserId().equals(requireUser(userId))) {
            throw new FcBusinessException(BlogErrorCodeEnum.COMMENT_NOT_FOUND);
        }
        removeThread(c);
    }

    private SiteComment lockComment(Integer id) {
        SiteComment c = commentMapper.selectOne(Wrappers.<SiteComment>lambdaQuery()
                .eq(SiteComment::getId, id).last("FOR UPDATE"));
        if (c == null) {
            throw new FcBusinessException(BlogErrorCodeEnum.COMMENT_NOT_FOUND);
        }
        return c;
    }

    private void removeThread(SiteComment c) {
        commentMapper.deleteById(c.getId());
        if (c.getRootId() == null) {
            commentMapper.delete(Wrappers.<SiteComment>lambdaQuery().eq(SiteComment::getRootId, c.getId()));
        }
    }

    public FcPageRes<CommunityRes.MyComment> myComments(Integer userId, Integer page, Integer size) {
        Page<SiteComment> p = commentMapper.selectPage(page(page, size), Wrappers.<SiteComment>lambdaQuery()
                .eq(SiteComment::getUserId, requireUser(userId))
                .orderByDesc(SiteComment::getPostTime, SiteComment::getId));
        Map<Key, Target> targets = support.resolve(p.getRecords().stream().map(CommunityService::keyOf).toList());
        return pageRes(p, p.getRecords().stream().map(c -> {
            Target t = targets.get(keyOf(c));
            return new CommunityRes.MyComment(c.getId(), c.getTargetType(), t == null ? null : t.title(),
                    t == null ? null : t.link(), c.getContent(), c.getStatus(), c.getPostTime());
        }).toList());
    }

    // ---------- 评论管理 ----------

    public FcPageRes<CommunityRes.AdminComment> adminPage(CommunityReq.AdminPage req) {
        String kw = likeKeyword(req.getKeyword());
        Page<SiteComment> p = commentMapper.selectPage(page(req.getPage(), req.getPageSize()),
                Wrappers.<SiteComment>lambdaQuery()
                        .like(!kw.isEmpty(), SiteComment::getContent, kw)
                        .eq(req.getStatus() != null, SiteComment::getStatus, req.getStatus())
                        .eq(req.getTargetType() != null, SiteComment::getTargetType, checkType(req.getTargetType()))
                        .orderByDesc(SiteComment::getPostTime, SiteComment::getId));
        Map<Key, Target> targets = support.resolve(p.getRecords().stream().map(CommunityService::keyOf).toList());
        Map<Integer, CommunityRes.Author> authors = support.authors(p.getRecords().stream().map(SiteComment::getUserId).toList());
        return pageRes(p, p.getRecords().stream().map(c -> {
            Target t = targets.get(keyOf(c));
            return new CommunityRes.AdminComment(c.getId(), c.getUserId(), author(authors, c.getUserId()).nickName(),
                    c.getTargetType(), c.getTargetId(), t == null ? null : t.title(), t == null ? null : t.link(),
                    c.getRootId() != null, c.getContent(), c.getStatus(), c.getPostTime());
        }).toList());
    }

    @Transactional(isolation = Isolation.READ_COMMITTED)
    public void adminStatus(Integer id, Integer status) {
        if (status == null || (status != VISIBLE && status != HIDDEN)) {
            throw badRequest("状态值无效");
        }
        // 与发表评论保持相同的加锁顺序：先用户，后评论
        SiteComment found = commentMapper.selectById(id);
        if (found != null) {
            lockMapper.lockUser(found.getUserId());
        }
        SiteComment c = lockComment(id);
        int before = c.getStatus();
        if (before == status) {
            return;
        }
        commentMapper.update(null, Wrappers.<SiteComment>lambdaUpdate()
                .eq(SiteComment::getId, id).set(SiteComment::getStatus, status));
        Target t = support.resolve(List.of(keyOf(c))).get(keyOf(c));
        String link = t == null ? "/user-profile?tab=comments" : t.link();
        if (status == HIDDEN) {
            messages.send(c.getUserId(), MessageService.SYSTEM, "你的一条评论已被隐藏",
                    "评论内容：" + c.getContent(), "/user-profile?tab=comments");
        } else if (before == PENDING) {
            messages.send(c.getUserId(), MessageService.SYSTEM, "你的评论已通过审核", c.getContent(), link);
            if (t != null) {
                onPublished(c, t);
            }
        } else {
            messages.send(c.getUserId(), MessageService.SYSTEM, "你的评论已恢复显示", c.getContent(), link);
        }
    }

    @Transactional
    public void adminDelete(Integer id) {
        SiteComment c = lockComment(id);
        removeThread(c);
        messages.send(c.getUserId(), MessageService.SYSTEM, "你的一条评论已被管理员删除",
                "评论内容：" + c.getContent(), "/user-profile?tab=comments");
    }

    private static Key keyOf(SiteComment c) {
        return new Key(c.getTargetType(), c.getTargetId());
    }

    // ---------- 收藏 ----------

    public boolean setFavorite(Integer type, Integer id, boolean on, Integer userId) {
        return setFavorite(type, id, on, userId, null);
    }

    public boolean setFavorite(Integer type, Integer id, boolean on, Integer userId, String remark) {
        requireUser(userId);
        Key key = key(type, id);
        if (on) {
            support.require(key);
            if (key.type() == AI_CHAT) {
                var chat = support.chatOf(key.id());
                if (chat == null || !userId.equals(chat.getUserId())) {
                    throw new FcBusinessException(BlogErrorCodeEnum.COMMUNITY_TARGET_NOT_FOUND);
                }
            }
            if (key.type() == AI_MESSAGE) {
                var message = support.messageOf(key.id());
                if (message == null || !userId.equals(message.getUserId()) || !"assistant".equals(message.getRole())) {
                    throw new FcBusinessException(BlogErrorCodeEnum.COMMUNITY_TARGET_NOT_FOUND);
                }
            }
            favoriteMapper.add(userId, key.type(), key.id(), now(), clipRemark(remark));
        } else {
            // 已下线的内容也允许取消收藏
            favoriteMapper.delete(favoriteOf(userId, key));
        }
        return on;
    }

    public FcPageRes<CommunityRes.Favorite> myFavorites(Integer userId, Integer type, Integer page, Integer size) {
        Page<UserFavorite> p = favoriteMapper.selectPage(page(page, size), Wrappers.<UserFavorite>lambdaQuery()
                .eq(UserFavorite::getUserId, requireUser(userId))
                .eq(type != null, UserFavorite::getTargetType, checkType(type))
                .orderByDesc(UserFavorite::getFavoriteTime, UserFavorite::getId));
        Map<Key, Target> targets = support.resolve(p.getRecords().stream()
                .map(f -> new Key(f.getTargetType(), f.getTargetId())).toList());
        return pageRes(p, p.getRecords().stream().map(f -> {
            Target t = targets.get(new Key(f.getTargetType(), f.getTargetId()));
            if (f.getTargetType() == AI_CHAT) {
                var chat = support.chatOf(f.getTargetId());
                if (chat == null || !userId.equals(chat.getUserId())) {
                    t = null;
                }
            }
            if (f.getTargetType() == AI_MESSAGE) {
                var message = support.messageOf(f.getTargetId());
                if (message == null || !userId.equals(message.getUserId())) {
                    t = null;
                }
            }
            return new CommunityRes.Favorite(f.getTargetType(), f.getTargetId(), t == null ? null : t.title(),
                    t == null ? null : t.link(), f.getFavoriteTime());
        }).toList());
    }

    private static LambdaQueryWrapper<UserFavorite> favoriteOf(Integer userId, Key key) {
        return Wrappers.<UserFavorite>lambdaQuery().eq(UserFavorite::getUserId, userId)
                .eq(UserFavorite::getTargetType, key.type()).eq(UserFavorite::getTargetId, key.id());
    }

    private static String clipRemark(String remark) {
        if (remark == null) {
            return "";
        }
        String text = remark.strip();
        if (text.length() > 200) {
            throw badRequest("备注不能超过 200 字");
        }
        return text;
    }
}
