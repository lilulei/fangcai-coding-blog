package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.consts.BlogErrorCodeEnum;
import cn.fangcai.blog.consts.ExamSubjects;
import cn.fangcai.blog.core.mapper.PaperCateMapper;
import cn.fangcai.blog.core.model.entity.*;
import cn.fangcai.blog.core.model.res.bootcamp.BootcampRes;
import cn.fangcai.blog.uitls.AnkiScheduler;
import cn.fangcai.common.model.exception.FcBusinessException;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import lombok.RequiredArgsConstructor;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.util.*;
import java.util.function.Function;
import java.util.stream.Collectors;
import java.util.stream.IntStream;

import static cn.fangcai.blog.core.service.impl.BootcampSupport.*;

/**
 * 训练营前台服务。userId 只能来自登录态；公开查询中 userId 为 null 表示游客。
 */
@Service
@RequiredArgsConstructor
public class BootcampService {

    private static final int ANKI_QUEUE_LIMIT = 50;
    private static final int PUNCH_RECORD_LIMIT = 100;

    private final BootcampSupport db;
    private final PointsService points;
    private final cn.fangcai.blog.core.mapper.UserMapper userMapper;
    private final PaperCateMapper paperCateMapper;

    // ---------- 公开查询 ----------

    public List<BootcampRes.Bootcamp> list(Integer userId) {
        List<Bootcamp> bootcamps = db.bootcampMapper.selectList(Wrappers.<Bootcamp>lambdaQuery()
                .eq(Bootcamp::getStatus, PUBLISHED)
                .in(Bootcamp::getSubjectTag, ExamSubjects.ALL)
                .orderByAsc(Bootcamp::getOrderNum, Bootcamp::getId));
        return toRes(bootcamps, userId);
    }

    public BootcampRes.Bootcamp detail(Integer id, Integer userId) {
        return toRes(List.of(db.requirePublished(id)), userId).get(0);
    }

    private List<BootcampRes.Bootcamp> toRes(List<Bootcamp> bootcamps, Integer userId) {
        if (bootcamps.isEmpty()) {
            return List.of();
        }
        List<Integer> ids = bootcamps.stream().map(Bootcamp::getId).toList();
        Map<Integer, Integer> cardCounts = db.countCards(ids, true);
        Map<Integer, Integer> memberCounts = db.countMembers(ids);
        Map<Integer, BootcampUser> joined = new HashMap<>();
        Map<Integer, Integer> learnedCounts = new HashMap<>();
        if (userId != null) {
            db.bootcampUserMapper.selectList(Wrappers.<BootcampUser>lambdaQuery()
                            .eq(BootcampUser::getUserId, userId).in(BootcampUser::getBootcampId, ids))
                    .forEach(u -> joined.put(u.getBootcampId(), u));
            Set<Integer> learnedIds = db.learnedMap(userId, ids).keySet();
            if (!learnedIds.isEmpty()) {
                db.learnCardMapper.selectList(Wrappers.<LearnCard>lambdaQuery()
                                .select(LearnCard::getId, LearnCard::getBootcampId)
                                .in(LearnCard::getId, learnedIds)
                                .eq(LearnCard::getStatus, PUBLISHED))
                        .forEach(c -> learnedCounts.merge(c.getBootcampId(), 1, Integer::sum));
            }
        }
        LocalDate today = today();
        boolean vip = userId != null && CommunitySupport.isVip(userMapper.selectById(userId));
        Map<String, LocalDate> cateExamDates = cateExamDates();
        return bootcamps.stream().map(b -> {
            BootcampUser member = joined.get(b.getId());
            LocalDate examDate = resolveExamDate(b.getExamDate(), b.getSubjectTag(), b.getTitle(), cateExamDates);
            Long daysLeft = examDate == null ? null : ChronoUnit.DAYS.between(today, examDate);
            boolean ankiAllowed = b.getAnkiVipOnly() == null || b.getAnkiVipOnly() == 0 || vip;
            return new BootcampRes.Bootcamp(b.getId(), b.getTitle(), b.getSummary(), b.getExamName(),
                    examDate, daysLeft, b.getDailyCardCount(),
                    cardCounts.getOrDefault(b.getId(), 0), memberCounts.getOrDefault(b.getId(), 0),
                    member != null, learnedCounts.getOrDefault(b.getId(), 0),
                    member == null ? null : member.getLastActiveTime(),
                    trim(b.getPicture()), trim(b.getExamTag()), trim(b.getSubjectTag()), trim(b.getCampType()),
                    b.getStartDate(), b.getEndDate(), ankiAllowed);
        }).toList();
    }

    /** 训练营自己的考试日期优先；为空时用同名科目在题库里配置的考试日期。 */
    static LocalDate resolveExamDate(LocalDate campDate, String subjectTag, String title, Map<String, LocalDate> cateExamDates) {
        if (campDate != null) {
            return campDate;
        }
        if (cateExamDates == null || cateExamDates.isEmpty()) {
            return null;
        }
        LocalDate bySubject = cateExamDates.get(trim(subjectTag));
        return bySubject != null ? bySubject : cateExamDates.get(trim(title));
    }

    private Map<String, LocalDate> cateExamDates() {
        Map<String, LocalDate> dates = new HashMap<>();
        paperCateMapper.selectList(Wrappers.<PaperCate>lambdaQuery()
                        .select(PaperCate::getName, PaperCate::getExamDate))
                .forEach(cate -> {
                    if (cate.getExamDate() != null && !trim(cate.getName()).isEmpty()) {
                        dates.putIfAbsent(trim(cate.getName()), cate.getExamDate());
                    }
                });
        return dates;
    }

    /**
     * @param filter all / learned / unlearned
     */
    public List<BootcampRes.Card> cards(Integer bootcampId, Integer userId, String filter, String keyword) {
        Bootcamp bootcamp = db.requirePublished(bootcampId);
        String f = trim(filter).isEmpty() ? "all" : filter;
        if (!Set.of("all", "learned", "unlearned").contains(f)) {
            throw badRequest("筛选条件无效");
        }
        if (trim(keyword).length() > 100) {
            throw badRequest("搜索关键词不能超过 100 字");
        }
        Map<Integer, LocalDateTime> learned = db.learnedMap(userId, List.of(bootcampId));
        Set<Integer> articleIds = articleIds(bootcamp);
        Set<Integer> started = startedCards(userId, bootcampId);
        return db.publishedCards(bootcampId, keyword).stream()
                .map(c -> toCard(c, learned, started, articleIds))
                .filter(c -> "all".equals(f) || c.learned() == "learned".equals(f))
                .toList();
    }

    public List<BootcampRes.Card> todayCards(Integer bootcampId, Integer userId) {
        Bootcamp bootcamp = db.requirePublished(bootcampId);
        Map<Integer, LocalDateTime> learned = db.learnedMap(userId, List.of(bootcampId));
        Set<Integer> started = startedCards(userId, bootcampId);
        Set<Integer> articleIds = articleIds(bootcamp);
        return pickToday(db.publishedCards(bootcampId, null), learned, today(), bootcamp.getDailyCardCount())
                .stream().map(c -> toCard(c, learned, started, articleIds)).toList();
    }

    /**
     * 训练营按日期排期时，今日卡片就是排在今天的卡片；
     * 没有排期时，为今天已学完的卡片加上按顺序补足的未学卡片。
     */
    static List<LearnCard> pickToday(List<LearnCard> all, Map<Integer, LocalDateTime> learned, LocalDate today, int limit) {
        if (all.stream().anyMatch(c -> c.getPlanDate() != null)) {
            return all.stream().filter(c -> today.equals(c.getPlanDate())).limit(1).toList();
        }
        List<LearnCard> picked = new ArrayList<>(all.stream().filter(c -> isOn(learned.get(c.getId()), today)).toList());
        for (LearnCard c : all) {
            if (picked.size() >= limit) {
                break;
            }
            if (!learned.containsKey(c.getId())) {
                picked.add(c);
            }
        }
        return picked;
    }

    public BootcampRes.CardDetail cardDetail(Integer cardId, Integer userId) {
        LearnCard card = db.requirePublishedCard(cardId);
        Bootcamp bootcamp = db.requirePublished(card.getBootcampId());
        Map<Integer, LocalDateTime> learned = db.learnedMap(userId, List.of(bootcamp.getId()));
        List<LearnCard> siblings = db.publishedCards(bootcamp.getId(), null);
        BootcampRes.Option prev = null;
        BootcampRes.Option next = null;
        for (int i = 0; i < siblings.size(); i++) {
            if (siblings.get(i).getId().equals(cardId)) {
                prev = i > 0 ? option(siblings.get(i - 1)) : null;
                next = i < siblings.size() - 1 ? option(siblings.get(i + 1)) : null;
                break;
            }
        }
        Course course = db.publishedCourse(bootcamp);
        List<BootcampRes.TutorialArticle> tutorialArticles = course == null
                ? List.of() : db.courseArticleItems(course.getId(), true);
        List<BootcampRes.TutorialArticle> cardArticles = cardArticles(card, tutorialArticles, userId);
        BootcampRes.TutorialArticle article = cardArticles.isEmpty() ? null : cardArticles.get(0);
        LearnRecord rec = userId == null ? null : db.learnRecordMapper.selectOne(Wrappers.<LearnRecord>lambdaQuery()
                .eq(LearnRecord::getUserId, userId).eq(LearnRecord::getLearnCardId, cardId));
        int readPercent = cardReadPercent(cardArticles, rec, learned.containsKey(cardId));
        Integer articleReadCt = null;
        if (article != null) {
            Article linked = db.articleMapper.selectById(article.id());
            articleReadCt = linked == null ? 0 : linked.getReadCt();
        }
        Set<Integer> started = startedCards(userId, bootcamp.getId());
        List<BootcampRes.Card> siblingCards = siblings.stream()
                .map(c -> toCard(c, learned, started, articleIds(bootcamp))).toList();
        String ankiStatus = "未加入复习";
        Integer ankiCardId = null;
        boolean ankiDue = false;
        String ankiState = "none";
        int ankiDueCount = 0;
        int ankiNewCount = 0;
        AnkiCard anki = db.ankiCardMapper.selectOne(Wrappers.<AnkiCard>lambdaQuery()
                .eq(AnkiCard::getLearnCardId, cardId).last("LIMIT 1"));
        String ankiFront = anki == null || anki.getFront() == null ? "" : anki.getFront();
        if (anki != null) {
            ankiCardId = anki.getId();
            if (userId != null) {
                AnkiProgress p = db.ankiProgressMapper.selectOne(Wrappers.<AnkiProgress>lambdaQuery()
                        .eq(AnkiProgress::getUserId, userId).eq(AnkiProgress::getAnkiCardId, anki.getId()));
                ankiState = ankiStateOf(p);
                ankiDue = p == null || p.getDueDate() == null || !p.getDueDate().isAfter(today());
                ankiStatus = switch (ankiState) {
                    case "new" -> "新卡片，开始复习";
                    case "learning" -> ankiDue ? "学习中，今日待复习" : "学习中";
                    case "mastered" -> ankiDue ? "已掌握，今日待复习" : "已掌握Anki卡片";
                    default -> ankiDue ? "今日待复习" : "复习中";
                };
                BootcampRes.AnkiStats stats = calcAnkiStats(availableAnkiCards(bootcamp.getId()),
                        progressMap(userId, bootcamp.getId()), today());
                ankiDueCount = stats.dueCount();
                ankiNewCount = stats.newCount();
            } else {
                ankiState = "new";
                ankiStatus = "登录后开始复习";
            }
        }
        return new BootcampRes.CardDetail(card.getId(), bootcamp.getId(), bootcamp.getTitle(),
                article == null ? null : article.id(), article == null ? null : article.title(),
                card.getTitle(), card.getSummary(), card.getContent(),
                learned.containsKey(cardId), learned.get(cardId), prev, next,
                trim(card.getCategory()), card.getPlanDate(), card.getEstMinutes(),
                readPercent,
                rec == null ? null : rec.getFirstAccuracy(), rec == null ? null : rec.getFirstScore(),
                rec == null || rec.getStudySeconds() == null ? 0 : rec.getStudySeconds(),
                rec == null || rec.getPracticeCount() == null ? 0 : rec.getPracticeCount(),
                siblingCards, ankiStatus, ankiCardId, ankiDue, ankiState, ankiDueCount, ankiNewCount,
                cardArticles, articleReadCt,
                card.getAudioUrl() == null ? "" : card.getAudioUrl(), card.getPaperId(), ankiFront);
    }

    /** 卡片关联的文章。没有关联表记录时，退回卡片上原来的单篇文章。 */
    private List<BootcampRes.TutorialArticle> cardArticles(LearnCard card, List<BootcampRes.TutorialArticle> tutorial, Integer userId) {
        Map<Integer, BootcampRes.TutorialArticle> byId = tutorial.stream()
                .collect(Collectors.toMap(BootcampRes.TutorialArticle::id, Function.identity(), (a, b) -> a, LinkedHashMap::new));
        List<Integer> ids = linkedArticleIds(card);
        Set<Integer> learnedIds = learnedArticleIds(userId, card.getId());
        return ids.stream().map(byId::get).filter(Objects::nonNull)
                .map(a -> {
                    boolean done = learnedIds.contains(a.id());
                    return new BootcampRes.TutorialArticle(a.id(), a.title(), a.limitType(), done, done ? 100 : 0);
                }).toList();
    }

    private List<Integer> linkedArticleIds(LearnCard card) {
        List<Integer> ids = db.learnCardArticleMapper.selectList(Wrappers.<LearnCardArticle>lambdaQuery()
                        .eq(LearnCardArticle::getLearnCardId, card.getId())
                        .orderByAsc(LearnCardArticle::getOrderNum, LearnCardArticle::getId))
                .stream().map(LearnCardArticle::getArticleId).toList();
        if (ids.isEmpty() && card.getArticleId() != null) {
            return List.of(card.getArticleId());
        }
        return ids;
    }

    private Set<Integer> learnedArticleIds(Integer userId, Integer cardId) {
        if (userId == null) {
            return Set.of();
        }
        return db.learnArticleRecordMapper.selectList(Wrappers.<LearnArticleRecord>lambdaQuery()
                        .eq(LearnArticleRecord::getUserId, userId)
                        .eq(LearnArticleRecord::getLearnCardId, cardId)
                        .eq(LearnArticleRecord::getLearned, 1))
                .stream().map(LearnArticleRecord::getArticleId).collect(Collectors.toSet());
    }

    /** 有下属文章时，卡片进度等于已学完篇数占比；没有文章时沿用卡片自己的阅读进度。 */
    static int articleProgress(int learnedCount, int total) {
        return total <= 0 ? 0 : Math.round(learnedCount * 100f / total);
    }

    private static int cardReadPercent(List<BootcampRes.TutorialArticle> articles, LearnRecord rec, boolean cardLearned) {
        if (!articles.isEmpty()) {
            int done = (int) articles.stream().filter(BootcampRes.TutorialArticle::learned).count();
            return articleProgress(done, articles.size());
        }
        if (rec == null || rec.getReadPercent() == null) {
            return cardLearned ? 100 : 0;
        }
        return rec.getReadPercent();
    }

    public BootcampRes.Tutorial tutorial(Integer bootcampId) {
        Bootcamp bootcamp = db.requirePublished(bootcampId);
        Course course = db.publishedCourse(bootcamp);
        return course == null
                ? new BootcampRes.Tutorial(bootcampId, bootcamp.getTitle(), null, List.of())
                : new BootcampRes.Tutorial(bootcampId, bootcamp.getTitle(), course.getTitle(),
                db.courseArticleItems(course.getId(), true));
    }

    // ---------- 个人学习 ----------

    /** 客户不能自行绑定训练营 */
    public void join(Integer bootcampId, Integer userId) {
        requireUser(userId);
        db.requirePublished(bootcampId);
        throw badRequest("训练营绑定只能由管理员在后台操作");
    }

    /** 打开卡片即进入“学习中”，须已由管理员绑定该训练营 */
    @Transactional
    public void startCard(Integer cardId, Integer userId) {
        requireUser(userId);
        LearnCard card = db.requirePublishedCard(cardId);
        requireJoined(userId, card.getBootcampId());
        db.bootcampUserMapper.touchActive(userId, card.getBootcampId(), now());
        db.learnRecordMapper.start(userId, card.getBootcampId(), cardId);
    }

    /** 累计学习时长，只对已加入的学员生效 */
    public void addStudyTime(Integer bootcampId, Integer userId, int seconds) {
        requireUser(userId);
        db.requirePublished(bootcampId);
        requireJoined(userId, bootcampId);
        db.bootcampUserMapper.addStudyTime(userId, bootcampId, Math.min(60, Math.max(0, seconds)), now());
    }

    private Set<Integer> startedCards(Integer userId, Integer bootcampId) {
        if (userId == null) {
            return Set.of();
        }
        return db.learnRecordMapper.selectList(Wrappers.<LearnRecord>lambdaQuery()
                        .select(LearnRecord::getLearnCardId)
                        .eq(LearnRecord::getUserId, userId).eq(LearnRecord::getBootcampId, bootcampId)
                        .eq(LearnRecord::getLearned, 0))
                .stream().map(LearnRecord::getLearnCardId).collect(Collectors.toSet());
    }

    @Transactional(isolation = Isolation.READ_COMMITTED)
    public void markLearned(Integer cardId, Integer userId, boolean learned) {
        requireUser(userId);
        LearnCard card = db.requirePublishedCard(cardId);
        requireJoined(userId, card.getBootcampId());
        LocalDateTime now = now();
        db.bootcampUserMapper.touchActive(userId, card.getBootcampId(), now);
        List<Integer> articleIds = linkedArticleIds(card);
        for (Integer articleId : articleIds) {
            db.learnArticleRecordMapper.upsert(userId, card.getBootcampId(), cardId, articleId, learned ? 1 : 0, learned ? now : null);
        }
        if (articleIds.isEmpty()) {
            db.learnRecordMapper.upsert(userId, card.getBootcampId(), cardId, learned ? 1 : 0, learned ? now : null);
        }
        syncCardProgress(card, userId, articleIds, now);
    }

    /** 标记卡片里的一篇文章。另一篇还没学完时，卡片进度不到 100%。 */
    @Transactional(isolation = Isolation.READ_COMMITTED)
    public void markArticleLearned(Integer cardId, Integer articleId, Integer userId, boolean learned) {
        requireUser(userId);
        LearnCard card = db.requirePublishedCard(cardId);
        List<Integer> articleIds = linkedArticleIds(card);
        if (!articleIds.contains(articleId)) {
            throw badRequest("这篇文章不属于该学习卡片");
        }
        requireJoined(userId, card.getBootcampId());
        LocalDateTime now = now();
        db.bootcampUserMapper.touchActive(userId, card.getBootcampId(), now);
        db.learnArticleRecordMapper.upsert(userId, card.getBootcampId(), cardId, articleId, learned ? 1 : 0, learned ? now : null);
        syncCardProgress(card, userId, articleIds, now);
    }

    private void syncCardProgress(LearnCard card, Integer userId, List<Integer> articleIds, LocalDateTime now) {
        boolean learned;
        int percent;
        if (articleIds.isEmpty()) {
            LearnRecord rec = db.learnRecordMapper.selectOne(Wrappers.<LearnRecord>lambdaQuery()
                    .eq(LearnRecord::getUserId, userId).eq(LearnRecord::getLearnCardId, card.getId()));
            learned = rec != null && rec.getLearned() != null && rec.getLearned() == 1;
            percent = learned ? 100 : (rec == null || rec.getReadPercent() == null ? 0 : rec.getReadPercent());
        } else {
            Set<Integer> done = learnedArticleIds(userId, card.getId());
            int learnedCount = (int) articleIds.stream().filter(done::contains).count();
            learned = learnedCount == articleIds.size();
            percent = articleProgress(learnedCount, articleIds.size());
        }
        db.learnRecordMapper.upsert(userId, card.getBootcampId(), card.getId(), learned ? 1 : 0, learned ? now : null);
        db.learnRecordMapper.update(null, Wrappers.<LearnRecord>lambdaUpdate()
                .eq(LearnRecord::getUserId, userId).eq(LearnRecord::getLearnCardId, card.getId())
                .set(LearnRecord::getReadPercent, percent));
        if (learned) {
            points.award(userId, PointsService.Rule.LEARN_CARD, String.valueOf(card.getId()), "学完「" + card.getTitle() + "」");
        }
    }

    public BootcampRes.LearnStats learnStats(Integer bootcampId, Integer userId) {
        requireUser(userId);
        db.requirePublished(bootcampId);
        Map<Integer, LocalDateTime> learned = db.learnedMap(userId, List.of(bootcampId));
        List<LearnCard> cards = db.publishedCards(bootcampId, null);
        LocalDate today = today();
        int total = cards.size();
        int done = (int) cards.stream().filter(c -> learned.containsKey(c.getId())).count();
        int doneToday = (int) cards.stream().filter(c -> isOn(learned.get(c.getId()), today)).count();
        int percent = total == 0 ? 0 : Math.round(done * 100f / total);
        BootcampUser member = db.bootcampUserMapper.selectOne(Wrappers.<BootcampUser>lambdaQuery()
                .eq(BootcampUser::getUserId, userId).eq(BootcampUser::getBootcampId, bootcampId));
        int seconds = member == null || member.getStudySeconds() == null ? 0 : member.getStudySeconds();
        return new BootcampRes.LearnStats(total, done, total - done, doneToday, percent, seconds);
    }

    // ---------- 打卡 ----------

    @Transactional(isolation = Isolation.READ_COMMITTED)
    public BootcampRes.PunchStats punch(Integer bootcampId, Integer userId, String note) {
        requireUser(userId);
        Bootcamp bootcamp = db.requirePublished(bootcampId);
        requireJoined(userId, bootcampId);
        LocalDateTime now = now();
        db.bootcampUserMapper.touchActive(userId, bootcampId, now);
        db.punchRecordMapper.upsert(userId, bootcampId, now.toLocalDate(), trim(note));
        db.punchRecordMapper.update(null, Wrappers.<PunchRecord>lambdaUpdate()
                .eq(PunchRecord::getUserId, userId).eq(PunchRecord::getBootcampId, bootcampId)
                .eq(PunchRecord::getPunchDate, now.toLocalDate())
                .set(PunchRecord::getSummary, trim(note)));
        points.awardDaily(userId, PointsService.Rule.PUNCH, "在「" + bootcamp.getTitle() + "」打卡");
        return punchStats(bootcampId, userId);
    }

    public BootcampRes.PunchStats punchStats(Integer bootcampId, Integer userId) {
        requireUser(userId);
        db.requirePublished(bootcampId);
        List<PunchRecord> records = db.punchRecordMapper.selectList(Wrappers.<PunchRecord>lambdaQuery()
                .eq(PunchRecord::getUserId, userId)
                .eq(PunchRecord::getBootcampId, bootcampId)
                .orderByDesc(PunchRecord::getPunchDate));
        return calcPunchStats(records, today());
    }

    /** records 按日期倒序。今天还没打卡时，连续天数从昨天算起。 */
    static BootcampRes.PunchStats calcPunchStats(List<PunchRecord> records, LocalDate today) {
        boolean punchedToday = !records.isEmpty() && records.get(0).getPunchDate().equals(today);
        int longest = 0;
        int run = 0;
        int firstRun = 0;
        LocalDate prev = null;
        for (PunchRecord r : records) {
            LocalDate d = r.getPunchDate();
            boolean continues = prev != null && prev.minusDays(1).equals(d);
            if (!continues && prev != null && firstRun == 0) {
                firstRun = run;
            }
            run = continues ? run + 1 : 1;
            longest = Math.max(longest, run);
            prev = d;
        }
        if (firstRun == 0) {
            firstRun = run;
        }
        boolean alive = punchedToday || (!records.isEmpty() && records.get(0).getPunchDate().equals(today.minusDays(1)));
        List<BootcampRes.PunchItem> items = records.stream().limit(PUNCH_RECORD_LIMIT)
                .map(r -> new BootcampRes.PunchItem(r.getPunchDate(), r.getNote())).toList();
        return new BootcampRes.PunchStats(records.size(), alive ? firstRun : 0, longest, punchedToday, items);
    }

    public BootcampRes.PunchFeed punchFeed(Integer bootcampId, Integer userId, boolean mine) {
        requireUser(userId);
        Bootcamp bootcamp = db.requirePublished(bootcampId);
        var q = Wrappers.<PunchRecord>lambdaQuery().eq(PunchRecord::getBootcampId, bootcampId)
                .eq(mine, PunchRecord::getUserId, userId).orderByDesc(PunchRecord::getPunchDate, PunchRecord::getId)
                .last("LIMIT 50");
        List<PunchRecord> records = db.punchRecordMapper.selectList(q);
        Map<Integer, User> users = new HashMap<>();
        Set<Integer> uids = records.stream().map(PunchRecord::getUserId).collect(Collectors.toSet());
        if (!uids.isEmpty()) {
            userMapper.selectList(Wrappers.<User>lambdaQuery().in(User::getId, uids))
                    .forEach(u -> users.put(u.getId(), u));
        }
        Map<Integer, LearnCard> cards = new HashMap<>();
        Set<Integer> cardIds = records.stream().map(PunchRecord::getLearnCardId).filter(Objects::nonNull).collect(Collectors.toSet());
        if (!cardIds.isEmpty()) {
            db.learnCardMapper.selectList(Wrappers.<LearnCard>lambdaQuery().in(LearnCard::getId, cardIds))
                    .forEach(c -> cards.put(c.getId(), c));
        }
        List<BootcampRes.PunchFeedItem> items = records.stream().map(r -> {
            User u = users.get(r.getUserId());
            LearnCard c = r.getLearnCardId() == null ? null : cards.get(r.getLearnCardId());
            LearnRecord rec = r.getLearnCardId() == null ? null : db.learnRecordMapper.selectOne(
                    Wrappers.<LearnRecord>lambdaQuery().eq(LearnRecord::getUserId, r.getUserId())
                            .eq(LearnRecord::getLearnCardId, r.getLearnCardId()));
            String summary = trim(r.getSummary()).isEmpty() ? trim(r.getNote()) : r.getSummary();
            return new BootcampRes.PunchFeedItem(r.getId(), r.getUserId(),
                    u == null ? "学员" : u.getNickName(), u == null ? "学" : u.getAvatarStr(),
                    r.getPunchDate(), r.getCreateTime(), summary, r.getNote(), trim(r.getDifficulty()),
                    r.getLearnCardId(), c == null ? null : c.getTitle(), bootcamp.getTitle(),
                    rec == null ? null : rec.getFirstAccuracy(), rec == null ? null : rec.getFirstScore(),
                    rec == null ? null : rec.getStudySeconds(), rec == null ? null : rec.getPracticeCount());
        }).toList();
        Map<Integer, Long> counts = db.punchRecordMapper.selectList(Wrappers.<PunchRecord>lambdaQuery()
                        .eq(PunchRecord::getBootcampId, bootcampId))
                .stream().collect(Collectors.groupingBy(PunchRecord::getUserId, Collectors.counting()));
        List<BootcampRes.PunchRank> ranking = counts.entrySet().stream()
                .sorted((a, b) -> Long.compare(b.getValue(), a.getValue())).limit(7)
                .map(e -> {
                    User u = users.computeIfAbsent(e.getKey(), userMapper::selectById);
                    return new BootcampRes.PunchRank(e.getKey(), u == null ? "学员" : u.getNickName(),
                            u == null ? "学" : u.getAvatarStr(), e.getValue().intValue());
                }).toList();
        return new BootcampRes.PunchFeed(bootcampId, bootcamp.getTitle(), items, ranking, learnStats(bootcampId, userId));
    }

    // ---------- Anki ----------

    public BootcampRes.AnkiStats ankiStats(Integer bootcampId, Integer userId) {
        requireUser(userId);
        db.requirePublished(bootcampId);
        return calcAnkiStats(availableAnkiCards(bootcampId), progressMap(userId, bootcampId), today());
    }

    public BootcampRes.AnkiQueue ankiQueue(Integer bootcampId, Integer userId) {
        return ankiQueue(bootcampId, userId, null);
    }

    public BootcampRes.AnkiQueue ankiQueue(Integer bootcampId, Integer userId, Integer learnCardId) {
        return ankiQueue(bootcampId, userId, learnCardId, null);
    }

    public BootcampRes.AnkiQueue ankiQueue(Integer bootcampId, Integer userId, Integer learnCardId, String examSubject) {
        requireUser(userId);
        Bootcamp bootcamp = db.requirePublished(bootcampId);
        requireJoined(userId, bootcampId);
        requireAnkiAccess(bootcamp, userId);
        String subject = cn.fangcai.blog.consts.ExamSubjects.filter(examSubject);
        List<AnkiCard> cards = availableAnkiCards(bootcampId);
        if (!subject.isEmpty()) {
            cards = cards.stream().filter(c -> subject.equals(c.getExamSubject())).toList();
        }
        Map<Integer, AnkiProgress> progress = progressMap(userId, bootcampId);
        LocalDate today = today();
        int newLimit = limitOf(bootcamp.getAnkiNewLimit(), 10);
        int reviewLimit = limitOf(bootcamp.getAnkiReviewLimit(), 50);
        int newUsed = 0;
        int reviewUsed = 0;
        int learningDue = 0;
        int reviewDue = 0;
        for (AnkiProgress p : progress.values()) {
            if (p.getCreateTime() != null && p.getCreateTime().toLocalDate().equals(today)) {
                newUsed++;
            }
            // 当天新引入的卡片不占用复习额度
            if (isOn(p.getLastReviewTime(), today) && p.getIntervalDays() != null && p.getIntervalDays() > 0
                    && (p.getCreateTime() == null || !p.getCreateTime().toLocalDate().equals(today))) {
                reviewUsed++;
            }
        }
        List<BootcampRes.AnkiItem> learning = new ArrayList<>();
        List<BootcampRes.AnkiItem> review = new ArrayList<>();
        List<BootcampRes.AnkiItem> fresh = new ArrayList<>();
        for (AnkiCard c : cards) {
            AnkiProgress p = progress.get(c.getId());
            if (p == null) {
                fresh.add(toAnkiItem(c, null, "new"));
                continue;
            }
            if (p.getDueDate() != null && p.getDueDate().isAfter(today)) {
                continue;
            }
            if (p.getIntervalDays() == null || p.getIntervalDays() == 0) {
                learningDue++;
                learning.add(toAnkiItem(c, p, "learning"));
            } else {
                reviewDue++;
                review.add(toAnkiItem(c, p, "review"));
            }
        }
        int newRemaining = Math.max(0, newLimit - newUsed);
        int reviewRemaining = Math.max(0, reviewLimit - reviewUsed);
        List<BootcampRes.AnkiItem> queue = new ArrayList<>();
        queue.addAll(learning);
        queue.addAll(review.stream().limit(reviewRemaining).toList());
        queue.addAll(fresh.stream().limit(newRemaining).toList());
        if (learnCardId != null) {
            boolean present = queue.stream().anyMatch(i -> learnCardId.equals(i.learnCardId()));
            if (!present) {
                for (AnkiCard c : cards) {
                    if (!learnCardId.equals(c.getLearnCardId())) {
                        continue;
                    }
                    AnkiProgress p = progress.get(c.getId());
                    if (p != null && p.getDueDate() != null && p.getDueDate().isAfter(today)) {
                        break;
                    }
                    String q = p == null ? "new" : (p.getIntervalDays() == null || p.getIntervalDays() == 0 ? "learning" : "review");
                    queue.add(0, toAnkiItem(c, p, q));
                    break;
                }
            }
            queue.sort(Comparator.comparing((BootcampRes.AnkiItem i) -> !learnCardId.equals(i.learnCardId())));
        }
        return new BootcampRes.AnkiQueue(bootcampId, bootcamp.getTitle(), calcAnkiStats(cards, progress, today),
                queue.stream().limit(ANKI_QUEUE_LIMIT).toList(), newLimit, reviewLimit, newRemaining, reviewRemaining,
                learningDue, reviewDue);
    }

    @Transactional
    public BootcampRes.AnkiResult review(Integer ankiCardId, Integer userId, int rating) {
        requireUser(userId);
        AnkiCard card = requireAnkiCard(ankiCardId);
        Integer bootcampId = card.getBootcampId();
        Bootcamp bootcamp = db.requirePublished(bootcampId);
        requireJoined(userId, bootcampId);
        requireAnkiAccess(bootcamp, userId);
        if (card.getLearnCardId() != null) {
            LearnCard linked = db.learnCardMapper.selectById(card.getLearnCardId());
            if (linked == null || !Objects.equals(linked.getStatus(), PUBLISHED)) {
                throw new FcBusinessException(BlogErrorCodeEnum.ANKI_CARD_NOT_FOUND);
            }
        }
        LocalDateTime now = now();
        LocalDate today = now.toLocalDate();
        AnkiProgress p = db.ankiProgressMapper.selectOne(Wrappers.<AnkiProgress>lambdaQuery()
                .eq(AnkiProgress::getUserId, userId).eq(AnkiProgress::getAnkiCardId, ankiCardId));
        if (p != null && p.getDueDate().isAfter(today)) {
            throw new FcBusinessException(BlogErrorCodeEnum.ANKI_CARD_NOT_DUE);
        }
        AnkiScheduler.State next = AnkiScheduler.next(state(p), rating);
        boolean isNew = p == null;
        int previousCount = isNew ? 0 : p.getReviewCount();
        if (isNew) {
            p = new AnkiProgress();
            p.setUserId(userId);
            p.setBootcampId(bootcampId);
            p.setAnkiCardId(ankiCardId);
        }
        p.setRepetitions(next.repetitions());
        p.setIntervalDays(next.intervalDays());
        p.setEaseFactor(next.easeFactor());
        p.setReviewCount(previousCount + 1);
        p.setLastRating(rating);
        p.setDueDate(today.plusDays(next.intervalDays()));
        p.setLastReviewTime(now);
        if (isNew) {
            try {
                db.ankiProgressMapper.insert(p);
            } catch (DuplicateKeyException e) {
                throw new FcBusinessException(BlogErrorCodeEnum.ANKI_CARD_NOT_DUE);
            }
        } else {
            // 以复习次数做乐观锁，防止并发重复提交
            int updated = db.ankiProgressMapper.update(p, Wrappers.<AnkiProgress>lambdaUpdate()
                    .eq(AnkiProgress::getId, p.getId())
                    .eq(AnkiProgress::getUserId, userId)
                    .eq(AnkiProgress::getReviewCount, previousCount));
            if (updated == 0) {
                throw new FcBusinessException(BlogErrorCodeEnum.ANKI_CARD_NOT_DUE);
            }
        }
        db.bootcampUserMapper.touchActive(userId, bootcampId, now);
        return new BootcampRes.AnkiResult(ankiCardId, next.intervalDays(), p.getDueDate(),
                next.intervalDays() == 0 ? toAnkiItem(card, p) : null);
    }

    private void requireAnkiAccess(Bootcamp bootcamp, Integer userId) {
        if (bootcamp.getAnkiVipOnly() != null && bootcamp.getAnkiVipOnly() == 1
                && !CommunitySupport.isVip(userMapper.selectById(userId))) {
            throw badRequest("Anki卡片需通过指定渠道开通，若有需要可联系站点管理员");
        }
    }

    private AnkiCard requireAnkiCard(Integer id) {
        AnkiCard card = db.ankiCardMapper.selectById(id);
        if (card == null) {
            throw new FcBusinessException(BlogErrorCodeEnum.ANKI_CARD_NOT_FOUND);
        }
        return card;
    }

    /** 关联了知识卡片的 Anki 卡片，只在该知识卡片已发布时可用 */
    private List<AnkiCard> availableAnkiCards(Integer bootcampId) {
        Set<Integer> visible = db.publishedCards(bootcampId, null).stream().map(LearnCard::getId).collect(Collectors.toSet());
        return db.ankiCardMapper.selectList(Wrappers.<AnkiCard>lambdaQuery()
                        .eq(AnkiCard::getBootcampId, bootcampId)
                        .orderByAsc(AnkiCard::getOrderNum, AnkiCard::getId))
                .stream().filter(c -> c.getLearnCardId() == null || visible.contains(c.getLearnCardId())).toList();
    }

    private Map<Integer, AnkiProgress> progressMap(Integer userId, Integer bootcampId) {
        return db.ankiProgressMapper.selectList(Wrappers.<AnkiProgress>lambdaQuery()
                        .eq(AnkiProgress::getUserId, userId).eq(AnkiProgress::getBootcampId, bootcampId))
                .stream().collect(Collectors.toMap(AnkiProgress::getAnkiCardId, Function.identity()));
    }

    static BootcampRes.AnkiStats calcAnkiStats(List<AnkiCard> cards, Map<Integer, AnkiProgress> progress, LocalDate today) {
        int fresh = 0, due = 0, learning = 0, mastered = 0, reviewed = 0;
        for (AnkiCard c : cards) {
            AnkiProgress p = progress.get(c.getId());
            if (p == null) {
                fresh++;
                continue;
            }
            if (!p.getDueDate().isAfter(today)) {
                due++;
            }
            if (p.getIntervalDays() >= AnkiScheduler.MASTERED_DAYS) {
                mastered++;
            } else {
                learning++;
            }
            if (isOn(p.getLastReviewTime(), today)) {
                reviewed++;
            }
        }
        int studied = learning + mastered;
        return new BootcampRes.AnkiStats(cards.size(), fresh, due, learning, mastered, reviewed, studied,
                percentOf(mastered, studied), percentOf(studied, cards.size()));
    }

    private static int percentOf(int part, int whole) {
        return whole == 0 ? 0 : Math.round(part * 100f / whole);
    }

    private static AnkiScheduler.State state(AnkiProgress p) {
        return p == null ? AnkiScheduler.State.NEW
                : new AnkiScheduler.State(p.getRepetitions(), p.getIntervalDays(), p.getEaseFactor());
    }

    private static BootcampRes.AnkiItem toAnkiItem(AnkiCard c, AnkiProgress p) {
        return toAnkiItem(c, p, p == null ? "new" : (p.getIntervalDays() == null || p.getIntervalDays() == 0 ? "learning" : "review"));
    }

    private static BootcampRes.AnkiItem toAnkiItem(AnkiCard c, AnkiProgress p, String queue) {
        AnkiScheduler.State s = state(p);
        List<Integer> intervals = IntStream.rangeClosed(AnkiScheduler.AGAIN, AnkiScheduler.EASY)
                .mapToObj(r -> AnkiScheduler.next(s, r).intervalDays()).toList();
        return new BootcampRes.AnkiItem(c.getId(), c.getLearnCardId(), c.getFront(), c.getBack(), p == null, intervals, queue);
    }

    private static String ankiStateOf(AnkiProgress p) {
        if (p == null) {
            return "new";
        }
        if (p.getIntervalDays() != null && p.getIntervalDays() >= AnkiScheduler.MASTERED_DAYS) {
            return "mastered";
        }
        if (p.getIntervalDays() == null || p.getIntervalDays() == 0) {
            return "learning";
        }
        return "review";
    }

    private static int limitOf(Integer value, int fallback) {
        return value == null || value < 1 ? fallback : value;
    }

    // ---------- helpers ----------

    private static Integer requireUser(Integer userId) {
        if (userId == null) {
            throw new IllegalStateException("userId is required");
        }
        return userId;
    }

    private void requireJoined(Integer userId, Integer bootcampId) {
        Long count = db.bootcampUserMapper.selectCount(Wrappers.<BootcampUser>lambdaQuery()
                .eq(BootcampUser::getUserId, userId).eq(BootcampUser::getBootcampId, bootcampId));
        if (count == null || count == 0) {
            throw badRequest("该训练营尚未开通，无法学习");
        }
    }

    private Set<Integer> articleIds(Bootcamp bootcamp) {
        return db.publicArticles(bootcamp).stream().map(BootcampRes.Option::id).collect(Collectors.toSet());
    }

    private static BootcampRes.Card toCard(LearnCard c, Map<Integer, LocalDateTime> learned, Set<Integer> started,
                                        Set<Integer> articleIds) {
        Integer articleId = c.getArticleId() != null && articleIds.contains(c.getArticleId()) ? c.getArticleId() : null;
        return new BootcampRes.Card(c.getId(), c.getBootcampId(), articleId, c.getTitle(), c.getSummary(),
                learned.containsKey(c.getId()), started.contains(c.getId()), trim(c.getCategory()),
                c.getPlanDate(), c.getEstMinutes(), c.getAudioUrl() == null ? "" : c.getAudioUrl());
    }

    private static BootcampRes.Option option(LearnCard c) {
        return new BootcampRes.Option(c.getId(), c.getTitle());
    }

    private static boolean isOn(LocalDateTime time, LocalDate date) {
        return time != null && time.toLocalDate().equals(date);
    }
}
