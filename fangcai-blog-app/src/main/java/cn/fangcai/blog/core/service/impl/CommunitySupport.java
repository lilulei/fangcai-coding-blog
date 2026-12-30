package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.consts.BlogErrorCodeEnum;
import cn.fangcai.blog.consts.ReadLimitTypeEnum;
import cn.fangcai.blog.consts.StatusEnum;
import cn.fangcai.blog.core.mapper.*;
import cn.fangcai.blog.core.model.entity.*;
import cn.fangcai.blog.core.model.res.community.CommunityRes;
import cn.fangcai.common.model.dto.FcPageRes;
import cn.fangcai.common.model.exception.FcBusinessException;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;

import java.time.LocalDateTime;
import java.util.*;
import java.util.stream.Collectors;

import static cn.fangcai.blog.core.service.impl.BootcampSupport.*;

/**
 * 评论、收藏等功能共用的内容对象解析与用户展示信息。
 */
@Component
@RequiredArgsConstructor
class CommunitySupport {

    static final int ARTICLE = 1;
    static final int LEARN_CARD = 2;
    static final int QUESTION = 3;
    static final int AI_CHAT = 4;
    static final int AI_MESSAGE = 5;

    record Key(int type, int id) {
    }

    /** @param limit 阅读全文的限制：0-无 1-登录 2-VIP */
    record Target(Key key, String title, String link, int limit) {
    }

    private final BootcampSupport db;
    private final UserMapper userMapper;
    private final QuestionMapper questionMapper;
    private final PaperMapper paperMapper;
    private final PaperQuestionMapper paperQuestionMapper;
    private final cn.fangcai.blog.core.mapper.AiChatMapper aiChatMapper;
    private final cn.fangcai.blog.core.mapper.AiChatMessageMapper aiChatMessageMapper;

    static Key key(Integer type, Integer id) {
        if (type == null || id == null || type < ARTICLE || type > AI_MESSAGE) {
            throw new FcBusinessException(BlogErrorCodeEnum.COMMUNITY_TARGET_NOT_FOUND);
        }
        return new Key(type, id);
    }

    static Integer checkType(Integer type) {
        if (type != null && (type < ARTICLE || type > AI_MESSAGE)) {
            throw badRequest("内容类型无效");
        }
        return type;
    }

    cn.fangcai.blog.core.model.entity.AiChat chatOf(int id) {
        return aiChatMapper.selectById(id);
    }

    cn.fangcai.blog.core.model.entity.AiChatMessage messageOf(int id) {
        return aiChatMessageMapper.selectById(id);
    }

    Target require(Key key) {
        Target t = resolve(List.of(key)).get(key);
        if (t == null) {
            throw new FcBusinessException(BlogErrorCodeEnum.COMMUNITY_TARGET_NOT_FOUND);
        }
        return t;
    }

    /** 批量解析仍公开可见的内容对象 */
    Map<Key, Target> resolve(Collection<Key> keys) {
        Map<Key, Target> out = new HashMap<>();
        Map<Integer, Set<Integer>> byType = keys.stream()
                .collect(Collectors.groupingBy(Key::type, Collectors.mapping(Key::id, Collectors.toSet())));
        Byte published = StatusEnum.PUBLISHED.getCode();

        Set<Integer> articleIds = byType.get(ARTICLE);
        if (articleIds != null) {
            Map<Integer, Integer> courseOf = new HashMap<>();
            List<CourseDetail> details = db.courseDetailMapper.selectList(Wrappers.<CourseDetail>lambdaQuery()
                    .in(CourseDetail::getArticleId, articleIds).orderByAsc(CourseDetail::getId));
            if (!details.isEmpty()) {
                Set<Integer> courses = db.courseMapper.selectList(Wrappers.<Course>lambdaQuery()
                                .select(Course::getId).eq(Course::getStatus, published)
                                .in(Course::getId, details.stream().map(CourseDetail::getCourseId).collect(Collectors.toSet())))
                        .stream().map(Course::getId).collect(Collectors.toSet());
                details.stream().filter(d -> courses.contains(d.getCourseId()))
                        .forEach(d -> courseOf.putIfAbsent(d.getArticleId(), d.getCourseId()));
            }
            for (Article a : db.articleMapper.selectList(Wrappers.<Article>lambdaQuery()
                    .in(Article::getId, articleIds).eq(Article::getStatus, published))) {
                Integer course = courseOf.get(a.getId());
                put(out, ARTICLE, a.getId(), a.getTitle(),
                        course == null ? "/article/" + a.getId() : "/course/" + course + "/" + a.getId(), limitOf(a));
            }
        }

        Set<Integer> cardIds = byType.get(LEARN_CARD);
        if (cardIds != null) {
            List<LearnCard> cards = db.learnCardMapper.selectList(Wrappers.<LearnCard>lambdaQuery()
                    .select(LearnCard::getId, LearnCard::getBootcampId, LearnCard::getTitle)
                    .in(LearnCard::getId, cardIds).eq(LearnCard::getStatus, PUBLISHED));
            if (!cards.isEmpty()) {
                Set<Integer> camps = db.bootcampMapper.selectList(Wrappers.<Bootcamp>lambdaQuery()
                                .select(Bootcamp::getId).eq(Bootcamp::getStatus, PUBLISHED)
                                .in(Bootcamp::getId, cards.stream().map(LearnCard::getBootcampId).collect(Collectors.toSet())))
                        .stream().map(Bootcamp::getId).collect(Collectors.toSet());
                cards.stream().filter(c -> camps.contains(c.getBootcampId()))
                        .forEach(c -> put(out, LEARN_CARD, c.getId(), c.getTitle(), "/learn-card/" + c.getId(), 0));
            }
        }

        Set<Integer> questionIds = byType.get(QUESTION);
        if (questionIds != null) {
            List<PaperQuestion> links = paperQuestionMapper.selectList(Wrappers.<PaperQuestion>lambdaQuery()
                    .in(PaperQuestion::getQuestionId, questionIds).orderByAsc(PaperQuestion::getPaperId));
            if (!links.isEmpty()) {
                Set<Integer> papers = paperMapper.selectList(Wrappers.<Paper>lambdaQuery()
                                .select(Paper::getId).eq(Paper::getStatus, published)
                                .in(Paper::getId, links.stream().map(PaperQuestion::getPaperId).collect(Collectors.toSet())))
                        .stream().map(Paper::getId).collect(Collectors.toSet());
                Map<Integer, Integer> paperOf = new HashMap<>();
                links.stream().filter(l -> papers.contains(l.getPaperId()))
                        .forEach(l -> paperOf.putIfAbsent(l.getQuestionId(), l.getPaperId()));
                if (!paperOf.isEmpty()) {
                    questionMapper.selectList(Wrappers.<Question>lambdaQuery()
                                    .select(Question::getId, Question::getName).in(Question::getId, paperOf.keySet()))
                            .forEach(q -> put(out, QUESTION, q.getId(), q.getName(),
                                    "/paperDetail/" + paperOf.get(q.getId()) + "/" + q.getId(), 0));
                }
            }
        }

        Set<Integer> chatIds = byType.get(AI_CHAT);
        if (chatIds != null) {
            aiChatMapper.selectList(Wrappers.<cn.fangcai.blog.core.model.entity.AiChat>lambdaQuery()
                            .in(cn.fangcai.blog.core.model.entity.AiChat::getId, chatIds))
                    .forEach(c -> put(out, AI_CHAT, c.getId(), c.getTitle(), "/ai-chat/" + c.getId(), 1));
        }

        Set<Integer> messageIds = byType.get(AI_MESSAGE);
        if (messageIds != null) {
            aiChatMessageMapper.selectList(Wrappers.<cn.fangcai.blog.core.model.entity.AiChatMessage>lambdaQuery()
                            .in(cn.fangcai.blog.core.model.entity.AiChatMessage::getId, messageIds)
                            .eq(cn.fangcai.blog.core.model.entity.AiChatMessage::getRole, "assistant"))
                    .forEach(m -> put(out, AI_MESSAGE, m.getId(), abbreviate(m.getContent()),
                            "/ai-chat/" + m.getChatId(), 1));
        }
        return out;
    }

    private static String abbreviate(String content) {
        String text = content == null ? "" : content.replace('\n', ' ').trim();
        return text.length() <= 30 ? (text.isEmpty() ? "AI 回复" : text) : text.substring(0, 30);
    }

    private static void put(Map<Key, Target> out, int type, int id, String title, String link, int limit) {
        Key k = new Key(type, id);
        out.put(k, new Target(k, title, link, limit));
    }

    /** 与 ArticleDetailRes.handleReadLimit 的判定保持一致 */
    private static int limitOf(Article a) {
        Byte ratio = a.getReadLimitRatio();
        if (a.getLimitType() == null || ReadLimitTypeEnum.NO_LIMIT.getCode().equals(a.getLimitType())
                || ratio == null || ratio >= 100) {
            return 0;
        }
        return a.getLimitType();
    }

    /** 能否阅读全文；受限文章的评论只对能读全文的人开放 */
    boolean canRead(Target t, Integer userId) {
        if (t.limit() == ReadLimitTypeEnum.NO_LIMIT.getCode()) {
            return true;
        }
        if (userId == null) {
            return false;
        }
        if (t.limit() == ReadLimitTypeEnum.LOGIN_REQUIRED.getCode()) {
            return true;
        }
        return t.limit() == ReadLimitTypeEnum.VIP_REQUIRED.getCode() && isVip(userMapper.selectById(userId));
    }

    static boolean isVip(User u) {
        return u != null && u.getVipEndTime() != null && u.getVipEndTime().isAfter(LocalDateTime.now());
    }

    User user(Integer id) {
        return userMapper.selectById(requireUser(id));
    }

    Map<Integer, CommunityRes.Author> authors(Collection<Integer> ids) {
        Set<Integer> set = ids.stream().filter(Objects::nonNull).collect(Collectors.toSet());
        Map<Integer, CommunityRes.Author> map = new HashMap<>();
        if (!set.isEmpty()) {
            userMapper.selectList(Wrappers.<User>lambdaQuery()
                            .select(User::getId, User::getNickName, User::getAvatar, User::getAvatarStr)
                            .in(User::getId, set))
                    .forEach(u -> map.put(u.getId(), new CommunityRes.Author(u.getNickName(), u.getAvatar(), u.getAvatarStr())));
        }
        return map;
    }

    static CommunityRes.Author author(Map<Integer, CommunityRes.Author> map, Integer id) {
        CommunityRes.Author a = id == null ? null : map.get(id);
        return a == null ? new CommunityRes.Author("已注销用户", null, "?") : a;
    }

    static Integer requireUser(Integer userId) {
        if (userId == null) {
            throw new IllegalStateException("userId is required");
        }
        return userId;
    }

    static <T> Page<T> page(Integer page, Integer size) {
        return new Page<>(page == null ? 1 : Math.min(1000, Math.max(1, page)),
                size == null ? 10 : Math.min(50, Math.max(1, size)));
    }

    static <T> FcPageRes<T> pageRes(Page<?> p, List<T> records) {
        return new FcPageRes<>((int) p.getCurrent(), (int) p.getSize(), p.getTotal(), records);
    }
}
