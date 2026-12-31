package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.consts.BlogErrorCodeEnum;
import cn.fangcai.blog.consts.ExamSubjects;
import cn.fangcai.blog.core.mapper.UserMapper;
import cn.fangcai.blog.core.model.entity.*;
import cn.fangcai.blog.core.model.req.bootcamp.BootcampReq;
import cn.fangcai.blog.core.model.res.bootcamp.BootcampRes;
import cn.fangcai.common.model.dto.FcPageRes;
import cn.fangcai.common.model.exception.FcBusinessException;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;
import java.util.function.Function;
import java.util.stream.Collectors;

import static cn.fangcai.blog.core.service.impl.BootcampSupport.*;

/**
 * 训练营后台服务。新增内容默认为未发布，发布状态只能通过独立的状态接口修改。
 */
@Service
@RequiredArgsConstructor
public class BootcampAdminService {

    private final BootcampSupport db;
    private final UserMapper userMapper;
    private final MediaRefService mediaRefs;

    // ---------- 训练营 ----------

    public FcPageRes<BootcampRes.AdminBootcamp> pageBootcamp(BootcampReq.AdminPage req) {
        String kw = likeKeyword(req.getKeyword());
        Page<Bootcamp> page = db.bootcampMapper.selectPage(page(req), Wrappers.<Bootcamp>lambdaQuery()
                .like(!kw.isEmpty(), Bootcamp::getTitle, kw)
                .eq(req.getStatus() != null, Bootcamp::getStatus, req.getStatus())
                .orderByAsc(Bootcamp::getOrderNum).orderByDesc(Bootcamp::getId));
        List<Integer> ids = page.getRecords().stream().map(Bootcamp::getId).toList();
        Map<Integer, Integer> cards = db.countCards(ids, false);
        Map<Integer, Integer> members = db.countMembers(ids);
        Set<Integer> courseIds = page.getRecords().stream().map(Bootcamp::getCourseId)
                .filter(Objects::nonNull).collect(Collectors.toSet());
        Map<Integer, String> courses = courseIds.isEmpty() ? Map.of()
                : db.courseMapper.selectList(Wrappers.<Course>lambdaQuery().in(Course::getId, courseIds))
                .stream().collect(Collectors.toMap(Course::getId, Course::getTitle));
        List<BootcampRes.AdminBootcamp> records = page.getRecords().stream().map(b -> new BootcampRes.AdminBootcamp(
                b.getId(), b.getTitle(), b.getSummary(), trim(b.getPicture()), b.getCourseId(),
                b.getCourseId() == null ? null : courses.get(b.getCourseId()),
                b.getExamName(), b.getExamDate(), b.getDailyCardCount(), b.getStatus(), b.getOrderNum(),
                cards.getOrDefault(b.getId(), 0), members.getOrDefault(b.getId(), 0), b.getUpdateTime(),
                b.getSubjectTag() == null ? "" : b.getSubjectTag())).toList();
        return new FcPageRes<BootcampRes.AdminBootcamp>(req).total(page.getTotal()).records(records);
    }

    @Transactional
    public Integer addBootcamp(BootcampReq.BootcampSave req) {
        checkCourse(req.getCourseId());
        Bootcamp b = new Bootcamp();
        b.setTitle(trim(req.getTitle()));
        b.setSummary(trim(req.getSummary()));
        b.setPicture(picture(req.getPicture()));
        b.setCourseId(req.getCourseId());
        b.setExamName(trim(req.getExamName()));
        b.setExamDate(req.getExamDate());
        b.setDailyCardCount(req.getDailyCardCount());
        b.setOrderNum(req.getOrderNum());
        b.setSubjectTag(subjectTag(req.getSubjectTag()));
        b.setStatus(UNPUBLISHED);
        db.bootcampMapper.insert(b);
        mediaRefs.syncBootcamp(b.getId(), b.getTitle(), b.getPicture());
        return b.getId();
    }

    @Transactional
    public Integer editBootcamp(BootcampReq.BootcampSave req) {
        Bootcamp old = requireBootcamp(req.getId());
        checkCourse(req.getCourseId());
        String title = trim(req.getTitle());
        String pic = picture(req.getPicture());
        db.bootcampMapper.update(null, Wrappers.<Bootcamp>lambdaUpdate()
                .eq(Bootcamp::getId, old.getId())
                .set(Bootcamp::getTitle, title)
                .set(Bootcamp::getSummary, trim(req.getSummary()))
                .set(Bootcamp::getPicture, pic)
                .set(Bootcamp::getCourseId, req.getCourseId())
                .set(Bootcamp::getExamName, trim(req.getExamName()))
                .set(Bootcamp::getExamDate, req.getExamDate())
                .set(Bootcamp::getDailyCardCount, req.getDailyCardCount())
                .set(Bootcamp::getOrderNum, req.getOrderNum())
                .set(Bootcamp::getSubjectTag, subjectTag(req.getSubjectTag())));
        mediaRefs.syncBootcamp(old.getId(), title, pic);
        if (!Objects.equals(old.getCourseId(), req.getCourseId())) {
            // 更换教程后，解除与旧教程文章的关联
            db.learnCardMapper.update(null, Wrappers.<LearnCard>lambdaUpdate()
                    .eq(LearnCard::getBootcampId, old.getId()).set(LearnCard::getArticleId, null));
        }
        return old.getId();
    }

    public void updateBootcampStatus(Integer id, Integer status) {
        requireBootcamp(id);
        checkStatus(status);
        db.bootcampMapper.update(null, Wrappers.<Bootcamp>lambdaUpdate()
                .eq(Bootcamp::getId, id).set(Bootcamp::getStatus, status));
    }

    @Transactional
    public void deleteBootcamp(Integer id) {
        requireBootcamp(id);
        db.ankiCardMapper.delete(Wrappers.<AnkiCard>lambdaQuery().eq(AnkiCard::getBootcampId, id));
        db.learnCardMapper.delete(Wrappers.<LearnCard>lambdaQuery().eq(LearnCard::getBootcampId, id));
        db.bootcampMapper.deleteById(id);
        mediaRefs.clearOwner(MediaRefService.OWNER_BOOTCAMP, id);
    }

    public List<BootcampRes.Option> courseOptions() {
        return db.courseMapper.selectList(Wrappers.<Course>lambdaQuery()
                        .orderByAsc(Course::getOrderNum).orderByDesc(Course::getId))
                .stream().map(c -> new BootcampRes.Option(c.getId(),
                        c.getStatus() != null && c.getStatus() == PUBLISHED ? c.getTitle() : c.getTitle() + "（未发布）"))
                .toList();
    }

    /** 五个正式训练营，供管理员给用户绑定 */
    public List<BootcampRes.Option> officialCampOptions() {
        return officialCamps().stream().map(b -> new BootcampRes.Option(b.getId(), b.getTitle())).toList();
    }

    public List<Integer> listUserOfficialCamps(Integer userId) {
        requireUser(userId);
        Set<Integer> officialIds = officialCamps().stream().map(Bootcamp::getId).collect(Collectors.toSet());
        if (officialIds.isEmpty()) {
            return List.of();
        }
        return db.bootcampUserMapper.selectList(Wrappers.<BootcampUser>lambdaQuery()
                        .select(BootcampUser::getBootcampId)
                        .eq(BootcampUser::getUserId, userId)
                        .in(BootcampUser::getBootcampId, officialIds))
                .stream().map(BootcampUser::getBootcampId).toList();
    }

    /** 按勾选结果绑定或取消绑定五个正式训练营，一次保存完成 */
    @Transactional
    public Boolean saveUserOfficialCamps(Integer userId, List<Integer> bootcampIds) {
        requireUser(userId);
        List<Bootcamp> official = officialCamps();
        Set<Integer> officialIds = official.stream().map(Bootcamp::getId).collect(Collectors.toCollection(LinkedHashSet::new));
        Set<Integer> wanted = new LinkedHashSet<>();
        if (bootcampIds != null) {
            for (Integer id : bootcampIds) {
                if (id == null) {
                    continue;
                }
                if (!officialIds.contains(id)) {
                    throw badRequest("只能绑定五个正式训练营");
                }
                wanted.add(id);
            }
        }
        Set<Integer> current = new HashSet<>(listUserOfficialCamps(userId));
        for (Integer id : current) {
            if (!wanted.contains(id)) {
                db.bootcampUserMapper.delete(Wrappers.<BootcampUser>lambdaQuery()
                        .eq(BootcampUser::getUserId, userId).eq(BootcampUser::getBootcampId, id));
            }
        }
        for (Integer id : wanted) {
            if (!current.contains(id)) {
                db.bootcampUserMapper.touch(userId, id, now());
            }
        }
        return true;
    }

    private List<Bootcamp> officialCamps() {
        return db.bootcampMapper.selectList(Wrappers.<Bootcamp>lambdaQuery()
                .eq(Bootcamp::getStatus, PUBLISHED)
                .in(Bootcamp::getSubjectTag, ExamSubjects.ALL)
                .orderByAsc(Bootcamp::getOrderNum, Bootcamp::getId));
    }

    private void requireUser(Integer userId) {
        if (userId == null || userMapper.selectById(userId) == null) {
            throw new FcBusinessException(BlogErrorCodeEnum.USER_NOT_FOUND);
        }
    }

    // ---------- 知识卡片 ----------

    public List<BootcampRes.Option> bootcampOptions() {
        return db.bootcampMapper.selectList(Wrappers.<Bootcamp>lambdaQuery()
                        .orderByAsc(Bootcamp::getOrderNum).orderByDesc(Bootcamp::getId))
                .stream().map(b -> new BootcampRes.Option(b.getId(), b.getTitle())).toList();
    }

    public List<BootcampRes.Option> articleOptions(Integer bootcampId) {
        return db.courseArticles(requireBootcamp(bootcampId).getCourseId(), false);
    }

    public FcPageRes<BootcampRes.AdminCard> pageCard(BootcampReq.AdminPage req) {
        String kw = likeKeyword(req.getKeyword());
        Page<LearnCard> page = db.learnCardMapper.selectPage(page(req), Wrappers.<LearnCard>lambdaQuery()
                .eq(req.getBootcampId() != null, LearnCard::getBootcampId, req.getBootcampId())
                .like(!kw.isEmpty(), LearnCard::getTitle, kw)
                .eq(req.getStatus() != null, LearnCard::getStatus, req.getStatus())
                .orderByAsc(LearnCard::getBootcampId, LearnCard::getOrderNum, LearnCard::getId));
        List<LearnCard> list = page.getRecords();
        if (list.isEmpty()) {
            return new FcPageRes<BootcampRes.AdminCard>(req).total(page.getTotal()).records(List.of());
        }
        Map<Integer, String> titles = db.bootcampMapper.selectList(Wrappers.<Bootcamp>lambdaQuery()
                        .in(Bootcamp::getId, list.stream().map(LearnCard::getBootcampId).collect(Collectors.toSet())))
                .stream().collect(Collectors.toMap(Bootcamp::getId, Bootcamp::getTitle));
        Map<Integer, AnkiCard> anki = db.ankiCardMapper.selectList(Wrappers.<AnkiCard>lambdaQuery()
                        .in(AnkiCard::getLearnCardId, list.stream().map(LearnCard::getId).toList())
                        .orderByAsc(AnkiCard::getId))
                .stream().collect(Collectors.toMap(AnkiCard::getLearnCardId, Function.identity(), (a, b) -> a));
        Map<Integer, List<Integer>> links = cardArticleIds(list.stream().map(LearnCard::getId).toList());
        List<BootcampRes.AdminCard> records = list.stream().map(c -> {
            AnkiCard a = anki.get(c.getId());
            List<Integer> articleIds = links.getOrDefault(c.getId(), c.getArticleId() == null ? List.of() : List.of(c.getArticleId()));
            return new BootcampRes.AdminCard(c.getId(), c.getBootcampId(), titles.get(c.getBootcampId()),
                    articleIds.isEmpty() ? null : articleIds.get(0), c.getTitle(), c.getSummary(), c.getContent(),
                    c.getStatus(), c.getOrderNum(),
                    a == null ? "" : a.getFront(), a == null ? "" : a.getBack(), c.getUpdateTime(),
                    trim(c.getCategory()), c.getPlanDate(), c.getEstMinutes(), articleIds,
                    a == null || a.getExamSubject() == null ? "" : a.getExamSubject());
        }).toList();
        return new FcPageRes<BootcampRes.AdminCard>(req).total(page.getTotal()).records(records);
    }

    @Transactional
    public Integer addCard(BootcampReq.LearnCardSave req) {
        Bootcamp bootcamp = requireBootcamp(req.getBootcampId());
        checkCard(req, bootcamp);
        LearnCard c = new LearnCard();
        c.setBootcampId(bootcamp.getId());
        List<Integer> articleIds = resolveArticleIds(req);
        c.setArticleId(articleIds.isEmpty() ? null : articleIds.get(0));
        c.setTitle(trim(req.getTitle()));
        c.setSummary(trim(req.getSummary()));
        c.setContent("");
        c.setCategory(trim(req.getCategory()));
        c.setPlanDate(req.getPlanDate());
        c.setEstMinutes(req.getEstMinutes());
        c.setOrderNum(req.getOrderNum());
        c.setStatus(UNPUBLISHED);
        db.learnCardMapper.insert(c);
        syncCardArticles(c.getId(), articleIds);
        syncAnki(c.getId(), bootcamp.getId(), req);
        return c.getId();
    }

    @Transactional
    public Integer editCard(BootcampReq.LearnCardSave req) {
        LearnCard old = requireCard(req.getId());
        if (!old.getBootcampId().equals(req.getBootcampId())) {
            // 学习记录和复习进度都挂在原训练营下
            throw badRequest("不能修改卡片所属的训练营");
        }
        checkCard(req, requireBootcamp(old.getBootcampId()));
        List<Integer> articleIds = resolveArticleIds(req);
        db.learnCardMapper.update(null, Wrappers.<LearnCard>lambdaUpdate()
                .eq(LearnCard::getId, old.getId())
                .set(LearnCard::getArticleId, articleIds.isEmpty() ? null : articleIds.get(0))
                .set(LearnCard::getTitle, trim(req.getTitle()))
                .set(LearnCard::getSummary, trim(req.getSummary()))
                .set(LearnCard::getCategory, trim(req.getCategory()))
                .set(LearnCard::getPlanDate, req.getPlanDate())
                .set(LearnCard::getEstMinutes, req.getEstMinutes())
                .set(LearnCard::getOrderNum, req.getOrderNum()));
        syncCardArticles(old.getId(), articleIds);
        syncAnki(old.getId(), old.getBootcampId(), req);
        return old.getId();
    }

    public void updateCardStatus(Integer id, Integer status) {
        requireCard(id);
        checkStatus(status);
        db.learnCardMapper.update(null, Wrappers.<LearnCard>lambdaUpdate()
                .eq(LearnCard::getId, id).set(LearnCard::getStatus, status));
    }

    @Transactional
    public void deleteCard(Integer id) {
        requireCard(id);
        db.ankiCardMapper.delete(Wrappers.<AnkiCard>lambdaQuery().eq(AnkiCard::getLearnCardId, id));
        db.learnCardArticleMapper.delete(Wrappers.<LearnCardArticle>lambdaQuery().eq(LearnCardArticle::getLearnCardId, id));
        db.learnCardMapper.deleteById(id);
    }

    /** 每张知识卡片可配一张 Anki 卡片；编辑时原地更新，保留学员的复习进度 */
    private void syncAnki(Integer cardId, Integer bootcampId, BootcampReq.LearnCardSave req) {
        String front = trim(req.getAnkiFront());
        String back = trim(req.getAnkiBack());
        List<AnkiCard> existing = db.ankiCardMapper.selectList(Wrappers.<AnkiCard>lambdaQuery()
                .eq(AnkiCard::getLearnCardId, cardId).orderByAsc(AnkiCard::getId));
        if (front.isEmpty()) {
            if (!existing.isEmpty()) {
                db.ankiCardMapper.deleteById(existing.get(0).getId());
            }
            return;
        }
        AnkiCard a = existing.isEmpty() ? new AnkiCard() : existing.get(0);
        a.setBootcampId(bootcampId);
        a.setLearnCardId(cardId);
        a.setFront(front);
        a.setBack(back);
        a.setExamSubject(cn.fangcai.blog.consts.ExamSubjects.normalize(req.getExamSubject()));
        a.setOrderNum(req.getOrderNum());
        if (a.getId() == null) {
            db.ankiCardMapper.insert(a);
        } else {
            db.ankiCardMapper.updateById(a);
        }
    }

    // ---------- helpers ----------

    /** 主图可空。空地址时前台列表使用本地封面。 */
    private static String picture(String value) {
        String url = trim(value);
        if (url.length() > 255) {
            throw badRequest("主图地址不能超过 255 个字符");
        }
        return url;
    }

    /** 科目可空。非空时保留原值，五个高级资格也走同一字段。 */
    private static String subjectTag(String value) {
        String tag = trim(value);
        if (tag.length() > 32) {
            throw badRequest("科目不能超过 32 字");
        }
        return tag;
    }

    private void checkCard(BootcampReq.LearnCardSave req, Bootcamp bootcamp) {
        if (trim(req.getAnkiFront()).isEmpty() != trim(req.getAnkiBack()).isEmpty()) {
            throw badRequest("Anki 问题和答案需要同时填写或同时留空");
        }
        List<Integer> allowed = db.courseArticles(bootcamp.getCourseId(), false).stream().map(BootcampRes.Option::id).toList();
        for (Integer articleId : resolveArticleIds(req)) {
            if (!allowed.contains(articleId)) {
                throw badRequest("所选文章不在该训练营关联的教程中");
            }
        }
    }

    private List<Integer> resolveArticleIds(BootcampReq.LearnCardSave req) {
        List<Integer> raw = req.getArticleIds();
        if (raw == null || raw.isEmpty()) {
            return req.getArticleId() == null ? List.of() : List.of(req.getArticleId());
        }
        List<Integer> ids = new ArrayList<>();
        for (Integer id : raw) {
            if (id != null && !ids.contains(id)) {
                ids.add(id);
            }
        }
        return ids;
    }

    private void syncCardArticles(Integer cardId, List<Integer> articleIds) {
        db.learnCardArticleMapper.delete(Wrappers.<LearnCardArticle>lambdaQuery().eq(LearnCardArticle::getLearnCardId, cardId));
        int order = 1;
        for (Integer articleId : articleIds) {
            LearnCardArticle row = new LearnCardArticle();
            row.setLearnCardId(cardId);
            row.setArticleId(articleId);
            row.setOrderNum(order++);
            db.learnCardArticleMapper.insert(row);
        }
    }

    private Map<Integer, List<Integer>> cardArticleIds(List<Integer> cardIds) {
        Map<Integer, List<Integer>> map = new LinkedHashMap<>();
        if (cardIds.isEmpty()) {
            return map;
        }
        db.learnCardArticleMapper.selectList(Wrappers.<LearnCardArticle>lambdaQuery()
                        .in(LearnCardArticle::getLearnCardId, cardIds)
                        .orderByAsc(LearnCardArticle::getOrderNum, LearnCardArticle::getId))
                .forEach(row -> map.computeIfAbsent(row.getLearnCardId(), k -> new ArrayList<>()).add(row.getArticleId()));
        return map;
    }

    private void checkCourse(Integer courseId) {
        if (courseId != null && db.courseMapper.selectById(courseId) == null) {
            throw badRequest("关联的教程不存在");
        }
    }

    private static void checkStatus(Integer status) {
        if (status == null || (status != UNPUBLISHED && status != PUBLISHED)) {
            throw badRequest("状态值无效");
        }
    }

    private Bootcamp requireBootcamp(Integer id) {
        Bootcamp b = id == null ? null : db.bootcampMapper.selectById(id);
        if (b == null) {
            throw badRequest("训练营不存在");
        }
        return b;
    }

    private LearnCard requireCard(Integer id) {
        LearnCard c = id == null ? null : db.learnCardMapper.selectById(id);
        if (c == null) {
            throw badRequest("知识卡片不存在");
        }
        return c;
    }

    private static <T> Page<T> page(BootcampReq.AdminPage req) {
        req.setPage(req.getPage() == null ? 1 : Math.max(1, req.getPage()));
        req.setPageSize(req.getPageSize() == null ? 10 : Math.min(100, Math.max(1, req.getPageSize())));
        return new Page<>(req.getPage(), req.getPageSize());
    }
}
