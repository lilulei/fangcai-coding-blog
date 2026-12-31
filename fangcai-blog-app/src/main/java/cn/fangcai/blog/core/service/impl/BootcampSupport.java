package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.consts.BlogErrorCodeEnum;
import cn.fangcai.blog.core.mapper.*;
import cn.fangcai.blog.core.model.entity.*;
import cn.fangcai.blog.core.model.res.bootcamp.BootcampRes;
import cn.fangcai.common.model.enums.FcErrorCodeEnum;
import cn.fangcai.common.model.exception.FcBusinessException;
import cn.hutool.core.util.StrUtil;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.util.*;
import java.util.function.Function;
import java.util.stream.Collectors;

/**
 * 训练营前后台共用的查询。
 */
@Component
@RequiredArgsConstructor
class BootcampSupport {

    static final int UNPUBLISHED = 0;
    static final int PUBLISHED = 1;
    /** 与数据源时区保持一致，“今天”按东八区计算 */
    private static final ZoneId ZONE = ZoneId.of("Asia/Shanghai");

    final BootcampMapper bootcampMapper;
    final BootcampUserMapper bootcampUserMapper;
    final LearnCardMapper learnCardMapper;
    final LearnRecordMapper learnRecordMapper;
    final AnkiCardMapper ankiCardMapper;
    final AnkiProgressMapper ankiProgressMapper;
    final PunchRecordMapper punchRecordMapper;
    final CourseMapper courseMapper;
    final CourseDetailMapper courseDetailMapper;
    final ArticleMapper articleMapper;
    final LearnCardArticleMapper learnCardArticleMapper;
    final LearnArticleRecordMapper learnArticleRecordMapper;

    static LocalDateTime now() {
        return LocalDateTime.now(ZONE).withNano(0);
    }

    static LocalDate today() {
        return LocalDate.now(ZONE);
    }

    static FcBusinessException badRequest(String msg) {
        return new FcBusinessException(FcErrorCodeEnum.BAD_REQUEST, msg);
    }

    static String trim(String s) {
        return s == null ? "" : s.trim();
    }

    /** 转义 LIKE 通配符 */
    static String likeKeyword(String s) {
        return trim(s).replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_");
    }

    Bootcamp requirePublished(Integer id) {
        Bootcamp bootcamp = id == null ? null : bootcampMapper.selectById(id);
        if (bootcamp == null || !Objects.equals(bootcamp.getStatus(), PUBLISHED)) {
            throw new FcBusinessException(BlogErrorCodeEnum.BOOTCAMP_NOT_FOUND);
        }
        return bootcamp;
    }

    LearnCard requirePublishedCard(Integer id) {
        LearnCard card = learnCardMapper.selectById(id);
        if (card == null || !Objects.equals(card.getStatus(), PUBLISHED)) {
            throw new FcBusinessException(BlogErrorCodeEnum.LEARN_CARD_NOT_FOUND);
        }
        Bootcamp bootcamp = bootcampMapper.selectById(card.getBootcampId());
        if (bootcamp == null || !Objects.equals(bootcamp.getStatus(), PUBLISHED)) {
            throw new FcBusinessException(BlogErrorCodeEnum.LEARN_CARD_NOT_FOUND);
        }
        return card;
    }

    /** 已发布卡片，不含正文 */
    List<LearnCard> publishedCards(Integer bootcampId, String keyword) {
        String kw = likeKeyword(keyword);
        LambdaQueryWrapper<LearnCard> query = Wrappers.<LearnCard>lambdaQuery()
                .select(LearnCard::getId, LearnCard::getBootcampId, LearnCard::getArticleId,
                        LearnCard::getTitle, LearnCard::getSummary, LearnCard::getOrderNum,
                        LearnCard::getCategory, LearnCard::getPlanDate, LearnCard::getEstMinutes,
                        LearnCard::getAudioUrl, LearnCard::getPaperId)
                .eq(LearnCard::getBootcampId, bootcampId)
                .eq(LearnCard::getStatus, PUBLISHED)
                .and(!kw.isEmpty(), q -> q.like(LearnCard::getTitle, kw)
                        .or().like(LearnCard::getSummary, kw)
                        .or().like(LearnCard::getCategory, kw)
                        .or().like(LearnCard::getContent, kw))
                .orderByAsc(LearnCard::getOrderNum, LearnCard::getId);
        return learnCardMapper.selectList(query);
    }

    /** 当前用户已学完的卡片：cardId -> 学完时间 */
    Map<Integer, LocalDateTime> learnedMap(Integer userId, Collection<Integer> bootcampIds) {
        Map<Integer, LocalDateTime> map = new HashMap<>();
        if (userId == null || bootcampIds.isEmpty()) {
            return map;
        }
        learnRecordMapper.selectList(Wrappers.<LearnRecord>lambdaQuery()
                        .eq(LearnRecord::getUserId, userId)
                        .in(LearnRecord::getBootcampId, bootcampIds)
                        .eq(LearnRecord::getLearned, 1))
                .forEach(r -> map.put(r.getLearnCardId(), r.getLearnedTime()));
        return map;
    }

    Map<Integer, Integer> countCards(Collection<Integer> bootcampIds, boolean publishedOnly) {
        if (bootcampIds.isEmpty()) {
            return Map.of();
        }
        return toCountMap(learnCardMapper.selectMaps(new QueryWrapper<LearnCard>()
                .select("bootcamp_id AS bid", "COUNT(*) AS cnt")
                .in("bootcamp_id", bootcampIds)
                .eq(publishedOnly, "status", PUBLISHED)
                .groupBy("bootcamp_id")));
    }

    Map<Integer, Integer> countMembers(Collection<Integer> bootcampIds) {
        if (bootcampIds.isEmpty()) {
            return Map.of();
        }
        return toCountMap(bootcampUserMapper.selectMaps(new QueryWrapper<BootcampUser>()
                .select("bootcamp_id AS bid", "COUNT(*) AS cnt")
                .in("bootcamp_id", bootcampIds)
                .groupBy("bootcamp_id")));
    }

    private static Map<Integer, Integer> toCountMap(List<Map<String, Object>> rows) {
        Map<Integer, Integer> map = new HashMap<>();
        for (Map<String, Object> row : rows) {
            map.put(((Number) row.get("bid")).intValue(), ((Number) row.get("cnt")).intValue());
        }
        return map;
    }

    Course publishedCourse(Bootcamp bootcamp) {
        if (bootcamp.getCourseId() == null) {
            return null;
        }
        Course course = courseMapper.selectById(bootcamp.getCourseId());
        return course != null && course.getStatus() != null && course.getStatus() == PUBLISHED ? course : null;
    }

    /** 教程中的文章，按教程顺序 */
    List<BootcampRes.Option> courseArticles(Integer courseId, boolean publishedOnly) {
        if (courseId == null) {
            return List.of();
        }
        List<CourseDetail> details = courseDetailMapper.selectList(Wrappers.<CourseDetail>lambdaQuery()
                .eq(CourseDetail::getCourseId, courseId)
                .orderByAsc(CourseDetail::getOrderNum, CourseDetail::getId));
        if (details.isEmpty()) {
            return List.of();
        }
        Map<Integer, Article> articles = articleMapper.selectList(Wrappers.<Article>lambdaQuery()
                        .in(Article::getId, details.stream().map(CourseDetail::getArticleId).toList())
                        .eq(publishedOnly, Article::getStatus, PUBLISHED))
                .stream().collect(Collectors.toMap(Article::getId, Function.identity()));
        Map<Integer, BootcampRes.Option> result = new LinkedHashMap<>();
        for (CourseDetail d : details) {
            Article a = articles.get(d.getArticleId());
            if (a != null) {
                String title = StrUtil.isNotBlank(d.getArticleAlias()) ? d.getArticleAlias() : a.getTitle();
                result.putIfAbsent(a.getId(), new BootcampRes.Option(a.getId(), title));
            }
        }
        return new ArrayList<>(result.values());
    }

    List<BootcampRes.TutorialArticle> courseArticleItems(Integer courseId, boolean publishedOnly) {
        if (courseId == null) {
            return List.of();
        }
        List<CourseDetail> details = courseDetailMapper.selectList(Wrappers.<CourseDetail>lambdaQuery()
                .eq(CourseDetail::getCourseId, courseId)
                .orderByAsc(CourseDetail::getOrderNum, CourseDetail::getId));
        if (details.isEmpty()) {
            return List.of();
        }
        Map<Integer, Article> articles = articleMapper.selectList(Wrappers.<Article>lambdaQuery()
                        .in(Article::getId, details.stream().map(CourseDetail::getArticleId).toList())
                        .eq(publishedOnly, Article::getStatus, PUBLISHED))
                .stream().collect(Collectors.toMap(Article::getId, Function.identity()));
        Map<Integer, BootcampRes.TutorialArticle> result = new LinkedHashMap<>();
        for (CourseDetail d : details) {
            Article a = articles.get(d.getArticleId());
            if (a != null) {
                String title = StrUtil.isNotBlank(d.getArticleAlias()) ? d.getArticleAlias() : a.getTitle();
                Integer limitType = a.getLimitType() == null ? 0 : a.getLimitType().intValue();
                result.putIfAbsent(a.getId(), new BootcampRes.TutorialArticle(a.getId(), title, limitType));
            }
        }
        return new ArrayList<>(result.values());
    }

    List<BootcampRes.Option> publicArticles(Bootcamp bootcamp) {
        Course course = publishedCourse(bootcamp);
        return course == null ? List.of() : courseArticles(course.getId(), true);
    }
}
