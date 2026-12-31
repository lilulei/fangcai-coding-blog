package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.core.mapper.SiteCommentMapper;
import cn.fangcai.blog.core.model.entity.Course;
import cn.fangcai.blog.core.model.entity.CourseDetail;
import cn.fangcai.blog.core.model.entity.SiteComment;
import cn.fangcai.blog.core.service.impl.CommunitySupport.Key;
import cn.fangcai.blog.core.service.impl.CommunitySupport.Target;
import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.*;
import java.util.stream.Collectors;

import static cn.fangcai.blog.core.service.impl.BootcampSupport.PUBLISHED;
import static cn.fangcai.blog.core.service.impl.BootcampSupport.badRequest;
import static cn.fangcai.blog.core.service.impl.CommunitySupport.ARTICLE;

/**
 * 列表页批量展示的公开评论数。口径与评论区一致：只统计当前访客能看到的已公开评论。
 */
@Service
@RequiredArgsConstructor
public class CommentCountService {

    private static final int MAX_IDS = 50;

    private final CommunitySupport support;
    private final BootcampSupport db;
    private final SiteCommentMapper commentMapper;

    public Map<Integer, Integer> articles(List<Integer> ids, Integer userId) {
        return count(new HashSet<>(check(ids)), userId);
    }

    /** 教程的评论数 = 其中各篇文章评论数之和 */
    public Map<Integer, Integer> courses(List<Integer> ids, Integer userId) {
        Set<Integer> courses = db.courseMapper.selectList(Wrappers.<Course>lambdaQuery().select(Course::getId)
                        .in(Course::getId, check(ids)).eq(Course::getStatus, PUBLISHED))
                .stream().map(Course::getId).collect(Collectors.toSet());
        if (courses.isEmpty()) {
            return Map.of();
        }
        Map<Integer, Set<Integer>> members = db.courseDetailMapper.selectList(Wrappers.<CourseDetail>lambdaQuery()
                        .in(CourseDetail::getCourseId, courses)).stream()
                .collect(Collectors.groupingBy(CourseDetail::getCourseId,
                        Collectors.mapping(CourseDetail::getArticleId, Collectors.toSet())));
        Map<Integer, Integer> perArticle = count(members.values().stream().flatMap(Set::stream)
                .collect(Collectors.toSet()), userId);
        Map<Integer, Integer> out = new HashMap<>();
        members.forEach((course, articles) -> out.put(course,
                articles.stream().mapToInt(a -> perArticle.getOrDefault(a, 0)).sum()));
        return out;
    }

    private Map<Integer, Integer> count(Set<Integer> articleIds, Integer userId) {
        Map<Integer, Integer> out = new HashMap<>();
        if (articleIds.isEmpty()) {
            return out;
        }
        for (Map<String, Object> row : commentMapper.selectMaps(new QueryWrapper<SiteComment>()
                .select("target_id AS tid", "COUNT(*) AS cnt")
                .eq("target_type", ARTICLE).in("target_id", articleIds).eq("status", CommunityService.VISIBLE)
                .and(q -> q.isNull("root_id").or().exists("SELECT 1 FROM site_comment r "
                        + "WHERE r.id = site_comment.root_id AND r.is_deleted = 0 AND r.status = 1"))
                .groupBy("target_id"))) {
            out.put(((Number) row.get("tid")).intValue(), ((Number) row.get("cnt")).intValue());
        }
        if (out.isEmpty()) {
            return out;
        }
        Map<Key, Target> targets = support.resolve(out.keySet().stream().map(id -> new Key(ARTICLE, id)).toList());
        Map<Integer, Boolean> readable = new HashMap<>();
        out.keySet().removeIf(id -> {
            Target t = targets.get(new Key(ARTICLE, id));
            return t == null || !readable.computeIfAbsent(t.limit(), l -> support.canRead(t, userId));
        });
        return out;
    }

    private static List<Integer> check(List<Integer> ids) {
        if (ids == null || ids.isEmpty() || ids.size() > MAX_IDS) {
            throw badRequest("每次可查询 1 到 " + MAX_IDS + " 项");
        }
        return ids;
    }
}
