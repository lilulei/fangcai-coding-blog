package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.consts.BlogErrorCodeEnum;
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

    // ---------- 公开查询 ----------

    public List<BootcampRes.Bootcamp> list(Integer userId) {
        List<Bootcamp> bootcamps = db.bootcampMapper.selectList(Wrappers.<Bootcamp>lambdaQuery()
                .eq(Bootcamp::getStatus, PUBLISHED)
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
        return bootcamps.stream().map(b -> {
            BootcampUser member = joined.get(b.getId());
            Long daysLeft = b.getExamDate() == null ? null : ChronoUnit.DAYS.between(today, b.getExamDate());
            return new BootcampRes.Bootcamp(b.getId(), b.getTitle(), b.getSummary(), b.getExamName(),
                    b.getExamDate(), daysLeft, b.getDailyCardCount(),
                    cardCounts.getOrDefault(b.getId(), 0), memberCounts.getOrDefault(b.getId(), 0),
                    member != null, learnedCounts.getOrDefault(b.getId(), 0),
                    member == null ? null : member.getLastActiveTime());
        }).toList();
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
            return all.stream().filter(c -> today.equals(c.getPlanDate())).toList();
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
        BootcampRes.Option article = card.getArticleId() == null ? null : db.publicArticles(bootcamp).stream()
                .filter(a -> a.id().equals(card.getArticleId())).findFirst().orElse(null);
        return new BootcampRes.CardDetail(card.getId(), bootcamp.getId(), bootcamp.getTitle(),
                article == null ? null : article.id(), article == null ? null : article.title(),
                card.getTitle(), card.getSummary(), card.getContent(),
                learned.containsKey(cardId), learned.get(cardId), prev, next,
                trim(card.getCategory()), card.getPlanDate(), card.getEstMinutes());
    }

    public BootcampRes.Tutorial tutorial(Integer bootcampId) {
        Bootcamp bootcamp = db.requirePublished(bootcampId);
        Course course = db.publishedCourse(bootcamp);
        return course == null
                ? new BootcampRes.Tutorial(bootcampId, bootcamp.getTitle(), null, List.of())
                : new BootcampRes.Tutorial(bootcampId, bootcamp.getTitle(), course.getTitle(),
                db.courseArticles(course.getId(), true));
    }

    // ---------- 个人学习 ----------

    public void join(Integer bootcampId, Integer userId) {
        db.requirePublished(bootcampId);
        db.bootcampUserMapper.touch(requireUser(userId), bootcampId, now());
    }

    /** 打开卡片即进入“学习中”，并自动加入训练营 */
    @Transactional
    public void startCard(Integer cardId, Integer userId) {
        requireUser(userId);
        LearnCard card = db.requirePublishedCard(cardId);
        db.bootcampUserMapper.touch(userId, card.getBootcampId(), now());
        db.learnRecordMapper.start(userId, card.getBootcampId(), cardId);
    }

    /** 累计学习时长，只对已加入的学员生效 */
    public void addStudyTime(Integer bootcampId, Integer userId, int seconds) {
        requireUser(userId);
        db.requirePublished(bootcampId);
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
        LocalDateTime now = now();
        db.bootcampUserMapper.touch(userId, card.getBootcampId(), now);
        db.learnRecordMapper.upsert(userId, card.getBootcampId(), cardId, learned ? 1 : 0, learned ? now : null);
        if (learned) {
            points.award(userId, PointsService.Rule.LEARN_CARD, String.valueOf(cardId), "学完「" + card.getTitle() + "」");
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
        LocalDateTime now = now();
        db.bootcampUserMapper.touch(userId, bootcampId, now);
        db.punchRecordMapper.upsert(userId, bootcampId, now.toLocalDate(), trim(note));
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

    // ---------- Anki ----------

    public BootcampRes.AnkiStats ankiStats(Integer bootcampId, Integer userId) {
        requireUser(userId);
        db.requirePublished(bootcampId);
        return calcAnkiStats(availableAnkiCards(bootcampId), progressMap(userId, bootcampId), today());
    }

    public BootcampRes.AnkiQueue ankiQueue(Integer bootcampId, Integer userId) {
        requireUser(userId);
        Bootcamp bootcamp = db.requirePublished(bootcampId);
        List<AnkiCard> cards = availableAnkiCards(bootcampId);
        Map<Integer, AnkiProgress> progress = progressMap(userId, bootcampId);
        LocalDate today = today();
        List<BootcampRes.AnkiItem> queue = new ArrayList<>();
        cards.stream()
                .filter(c -> progress.containsKey(c.getId()) && !progress.get(c.getId()).getDueDate().isAfter(today))
                .sorted(Comparator.comparing(c -> progress.get(c.getId()).getDueDate()))
                .forEach(c -> queue.add(toAnkiItem(c, progress.get(c.getId()))));
        cards.stream().filter(c -> !progress.containsKey(c.getId()))
                .forEach(c -> queue.add(toAnkiItem(c, null)));
        return new BootcampRes.AnkiQueue(bootcampId, bootcamp.getTitle(), calcAnkiStats(cards, progress, today),
                queue.stream().limit(ANKI_QUEUE_LIMIT).toList());
    }

    @Transactional
    public BootcampRes.AnkiResult review(Integer ankiCardId, Integer userId, int rating) {
        requireUser(userId);
        AnkiCard card = requireAnkiCard(ankiCardId);
        Integer bootcampId = card.getBootcampId();
        db.requirePublished(bootcampId);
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
        db.bootcampUserMapper.touch(userId, bootcampId, now);
        return new BootcampRes.AnkiResult(ankiCardId, next.intervalDays(), p.getDueDate(),
                next.intervalDays() == 0 ? toAnkiItem(card, p) : null);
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
        AnkiScheduler.State s = state(p);
        List<Integer> intervals = IntStream.rangeClosed(AnkiScheduler.AGAIN, AnkiScheduler.EASY)
                .mapToObj(r -> AnkiScheduler.next(s, r).intervalDays()).toList();
        return new BootcampRes.AnkiItem(c.getId(), c.getLearnCardId(), c.getFront(), c.getBack(), p == null, intervals);
    }

    // ---------- helpers ----------

    private static Integer requireUser(Integer userId) {
        if (userId == null) {
            throw new IllegalStateException("userId is required");
        }
        return userId;
    }

    private Set<Integer> articleIds(Bootcamp bootcamp) {
        return db.publicArticles(bootcamp).stream().map(BootcampRes.Option::id).collect(Collectors.toSet());
    }

    private static BootcampRes.Card toCard(LearnCard c, Map<Integer, LocalDateTime> learned, Set<Integer> started,
                                        Set<Integer> articleIds) {
        Integer articleId = c.getArticleId() != null && articleIds.contains(c.getArticleId()) ? c.getArticleId() : null;
        return new BootcampRes.Card(c.getId(), c.getBootcampId(), articleId, c.getTitle(), c.getSummary(),
                learned.containsKey(c.getId()), started.contains(c.getId()), trim(c.getCategory()),
                c.getPlanDate(), c.getEstMinutes());
    }

    private static BootcampRes.Option option(LearnCard c) {
        return new BootcampRes.Option(c.getId(), c.getTitle());
    }

    private static boolean isOn(LocalDateTime time, LocalDate date) {
        return time != null && time.toLocalDate().equals(date);
    }
}
