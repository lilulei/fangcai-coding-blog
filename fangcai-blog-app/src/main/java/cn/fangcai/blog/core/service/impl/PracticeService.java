package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.consts.BlogErrorCodeEnum;
import cn.fangcai.blog.consts.StatusEnum;
import cn.fangcai.blog.core.mapper.*;
import cn.fangcai.blog.core.model.entity.*;
import cn.fangcai.blog.core.model.req.paper.PracticeReq;
import cn.fangcai.blog.core.model.res.paper.PracticeRes;
import cn.fangcai.blog.uitls.AiClient;
import cn.fangcai.blog.uitls.ChoiceGrader;
import cn.fangcai.common.model.dto.FcPageRes;
import cn.fangcai.common.model.exception.FcBusinessException;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import lombok.RequiredArgsConstructor;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.*;
import java.util.function.Function;
import java.util.stream.Collectors;

import static cn.fangcai.blog.core.service.impl.BootcampSupport.*;

/**
 * 刷题服务。userId 只能来自登录态，所有记录的读写都带上 userId 条件；对错只由服务端判定。
 */
@Service
@RequiredArgsConstructor
public class PracticeService {

    static final int MODE_PAPER = 1;
    static final int MODE_DAILY = 2;
    static final int MODE_RETRY = 3;
    static final int IN_PROGRESS = 0;
    static final int FINISHED = 1;
    static final int DAILY_SIZE = 5;
    static final int RETRY_SIZE = 20;

    /** 错题对应的选择题仍存在，且至少属于一套已发布的试卷 */
    private static final String AVAILABLE_ERROR = "SELECT 1 FROM question q "
            + "JOIN paper_question pq ON pq.question_id = q.id JOIN paper p ON p.id = pq.paper_id "
            + "WHERE q.id = error_question.question_id AND q.is_deleted = 0 AND q.question_type IN (1, 2) "
            + "AND p.is_deleted = 0 AND p.status = 1";

    private final PracticeRecordMapper recordMapper;
    private final PracticeAnswerMapper answerMapper;
    private final ErrorQuestionMapper errorMapper;
    private final PaperMapper paperMapper;
    private final PaperCateMapper cateMapper;
    private final PaperQuestionMapper paperQuestionMapper;
    private final QuestionMapper questionMapper;
    private final PointsService points;
    private final AiClient aiClient;
    private final AiConfigService aiConfig;

    // ---------- 试卷练习 ----------

    /** 当前用户在该试卷上进行中的一轮练习，没有则返回 null */
    public PracticeRes.Detail currentPaperRecord(Integer paperId, Integer userId) {
        requireUser(userId);
        requirePaper(paperId);
        PracticeRecord r = findByKey(userId, paperKey(paperId), false);
        return r == null ? null : toDetail(r);
    }

    /** 当前用户所有进行中的试卷练习，用于列表上的“继续刷题” */
    public List<PracticeRes.Active> activePapers(Integer userId) {
        requireUser(userId);
        List<PracticeRecord> records = recordMapper.selectList(Wrappers.<PracticeRecord>lambdaQuery()
                .eq(PracticeRecord::getUserId, userId).eq(PracticeRecord::getMode, MODE_PAPER)
                .eq(PracticeRecord::getStatus, IN_PROGRESS).isNotNull(PracticeRecord::getActiveKey)
                .gt(PracticeRecord::getAnsweredCount, 0));
        if (records.isEmpty()) {
            return List.of();
        }
        Map<Integer, Set<Integer>> answered = answerMapper.selectList(Wrappers.<PracticeAnswer>lambdaQuery()
                        .select(PracticeAnswer::getRecordId, PracticeAnswer::getQuestionId)
                        .eq(PracticeAnswer::getUserId, userId)
                        .in(PracticeAnswer::getRecordId, records.stream().map(PracticeRecord::getId).toList()))
                .stream().collect(Collectors.groupingBy(PracticeAnswer::getRecordId,
                        Collectors.mapping(PracticeAnswer::getQuestionId, Collectors.toSet())));
        return records.stream().map(r -> new PracticeRes.Active(r.getPaperId(), r.getId(), r.getAnsweredCount(),
                r.getTotalCount(), nextQuestion(parseIds(r.getQuestionIds()),
                answered.getOrDefault(r.getId(), Set.of())))).toList();
    }

    static Integer nextQuestion(List<Integer> ids, Set<Integer> answered) {
        return ids.stream().filter(id -> !answered.contains(id)).findFirst().orElse(null);
    }

    // ---------- 每日一练 ----------

    /** 取得当天的每日一练，首次进入时生成。cateId 为空表示全部科目。 */
    public PracticeRes.Daily daily(Integer cateId, Integer userId) {
        requireUser(userId);
        PaperCate cate = cateId == null ? null : requireCate(cateId);
        LocalDate today = today();
        String key = "daily:" + today + ":" + (cateId == null ? 0 : cateId);
        PracticeRecord r = findByKey(userId, key, false);
        if (r == null) {
            List<Integer> candidates = choicePool(cateId);
            if (!candidates.isEmpty()) {
                Set<Integer> seen = answerMapper.selectList(Wrappers.<PracticeAnswer>query()
                                .select("DISTINCT question_id").eq("user_id", userId).in("question_id", candidates))
                        .stream().map(PracticeAnswer::getQuestionId).collect(Collectors.toSet());
                List<Integer> picked = pickDaily(candidates, seen, Objects.hash(userId, key), DAILY_SIZE);
                String title = today + " 每日一练" + (cate == null ? "" : " · " + cate.getName());
                r = newRecord(userId, MODE_DAILY, null, cateId, title, picked, key);
                try {
                    recordMapper.insert(r);
                } catch (DuplicateKeyException e) {
                    r = findByKey(userId, key, false);
                }
            }
        }
        return new PracticeRes.Daily(today, cateId, dailyStreak(finishedDailyDates(userId), today),
                r == null ? null : toDetail(r));
    }

    /** 每日一练首页：不自动生成当天试卷 */
    public PracticeRes.DailyOverview dailyOverview(Integer cateId, Integer userId, String month) {
        requireUser(userId);
        if (cateId != null) {
            requireCate(cateId);
        }
        LocalDate today = today();
        String key = "daily:" + today + ":" + (cateId == null ? 0 : cateId);
        PracticeRecord current = findByKey(userId, key, false);
        List<Integer> pool = choicePool(cateId);
        String status = pool.isEmpty() && current == null ? "preparing"
                : current == null ? "pending"
                : current.getStatus() == FINISHED ? "done" : "doing";
        String[] week = {"一", "二", "三", "四", "五", "六", "日"};
        String weekday = "周" + week[today.getDayOfWeek().getValue() - 1];
        LocalDate monthStart;
        try {
            monthStart = month == null || month.isBlank() ? today.withDayOfMonth(1)
                    : LocalDate.parse(month.length() == 7 ? month + "-01" : month).withDayOfMonth(1);
        } catch (Exception e) {
            throw badRequest("月份格式无效");
        }
        LocalDate monthEnd = monthStart.plusMonths(1);
        List<PracticeRecord> monthRecords = recordMapper.selectList(Wrappers.<PracticeRecord>lambdaQuery()
                .eq(PracticeRecord::getUserId, userId).eq(PracticeRecord::getMode, MODE_DAILY)
                .eq(cateId != null, PracticeRecord::getPaperCateId, cateId)
                .ge(PracticeRecord::getStartTime, monthStart.atStartOfDay())
                .lt(PracticeRecord::getStartTime, monthEnd.atStartOfDay())
                .orderByDesc(PracticeRecord::getStartTime));
        Map<LocalDate, PracticeRecord> byDay = new LinkedHashMap<>();
        monthRecords.forEach(r -> byDay.putIfAbsent(r.getStartTime().toLocalDate(), r));
        List<PracticeRes.DailyHistory> history = new ArrayList<>();
        for (LocalDate d = monthEnd.minusDays(1); !d.isBefore(monthStart); d = d.minusDays(1)) {
            if (d.isAfter(today)) {
                continue;
            }
            PracticeRecord rec = byDay.get(d);
            if (d.equals(today) && rec == null && current != null) {
                rec = current;
            }
            String st = rec == null ? (d.equals(today) ? status : "pending")
                    : rec.getStatus() == FINISHED ? "done" : "doing";
            Integer acc = rec == null || rec.getAnsweredCount() == 0 ? null
                    : Math.round(rec.getCorrectCount() * 100f / rec.getAnsweredCount());
            history.add(new PracticeRes.DailyHistory(d,
                    rec == null ? "示例每日一练-" + d.toString().replace("-", "").substring(2) : rec.getTitle(),
                    st, acc, rec == null ? null : rec.getFinishTime(), rec == null ? null : rec.getId(),
                    rec == null ? null : rec.getTotalCount()));
        }
        List<PracticeRecord> finished = recordMapper.selectList(Wrappers.<PracticeRecord>lambdaQuery()
                .eq(PracticeRecord::getUserId, userId).eq(PracticeRecord::getMode, MODE_DAILY)
                .eq(PracticeRecord::getStatus, FINISHED));
        int answered = finished.stream().mapToInt(PracticeRecord::getAnsweredCount).sum();
        int correct = finished.stream().mapToInt(PracticeRecord::getCorrectCount).sum();
        Integer avg = answered == 0 ? null : Math.round(correct * 100f / answered);
        int punchDays = finishedDailyDates(userId).size();
        return new PracticeRes.DailyOverview(today, weekday, status, cateId, points.balance(userId),
                punchDays, avg, dailyStreak(finishedDailyDates(userId), today), history);
    }

    /** 优先抽取没做过的题，不够时再从做过的题里补 */
    static List<Integer> pickDaily(List<Integer> candidates, Set<Integer> seen, long seed, int size) {
        List<Integer> shuffled = new ArrayList<>(new TreeSet<>(candidates));
        Collections.shuffle(shuffled, new Random(seed));
        shuffled.sort(Comparator.comparing(seen::contains));
        return shuffled.stream().limit(size).toList();
    }

    static int dailyStreak(Set<LocalDate> dates, LocalDate today) {
        LocalDate d = dates.contains(today) ? today : today.minusDays(1);
        int streak = 0;
        while (dates.contains(d)) {
            streak++;
            d = d.minusDays(1);
        }
        return streak;
    }

    private Set<LocalDate> finishedDailyDates(Integer userId) {
        return recordMapper.selectList(Wrappers.<PracticeRecord>lambdaQuery()
                        .select(PracticeRecord::getStartTime)
                        .eq(PracticeRecord::getUserId, userId)
                        .eq(PracticeRecord::getMode, MODE_DAILY)
                        .eq(PracticeRecord::getStatus, FINISHED))
                .stream().map(r -> r.getStartTime().toLocalDate()).collect(Collectors.toSet());
    }

    // ---------- 作答 ----------

    @Transactional(isolation = Isolation.READ_COMMITTED)
    public PracticeRes.Answered answer(PracticeReq.Answer req, Integer userId) {
        requireUser(userId);
        PracticeRecord r = lockRecordForAnswer(req, userId);
        if (r.getStatus() == FINISHED
                || (r.getMode() == MODE_DAILY && r.getStartTime().toLocalDate().isBefore(today()))) {
            throw new FcBusinessException(BlogErrorCodeEnum.PRACTICE_FINISHED);
        }
        Integer qid = req.getQuestionId();
        List<Integer> ids = new ArrayList<>(parseIds(r.getQuestionIds()));
        if (r.getMode() == MODE_PAPER) {
            // 试卷练习以试卷当前的题目为准
            requirePaper(r.getPaperId());
            List<Integer> current = paperQuestionIds(r.getPaperId());
            if (!current.contains(qid)) {
                throw new FcBusinessException(BlogErrorCodeEnum.PRACTICE_QUESTION_NOT_FOUND);
            }
            LinkedHashSet<Integer> merged = new LinkedHashSet<>(current);
            merged.addAll(ids);
            ids = new ArrayList<>(merged);
        } else if (!ids.contains(qid)) {
            throw new FcBusinessException(BlogErrorCodeEnum.PRACTICE_QUESTION_NOT_FOUND);
        }
        Map<Integer, Paper> sources = sourcePapers(ids, r);
        Map<Integer, Question> questions = loadQuestions(sources.keySet());
        Question q = questions.get(qid);
        if (q == null || !answerable(q, r.getMode())) {
            throw new FcBusinessException(BlogErrorCodeEnum.PRACTICE_QUESTION_NOT_FOUND);
        }
        List<PracticeAnswer> previous = answerMapper.selectList(Wrappers.<PracticeAnswer>lambdaQuery()
                .eq(PracticeAnswer::getRecordId, r.getId())
                .eq(PracticeAnswer::getUserId, userId));
        Set<Integer> answered = previous.stream().map(PracticeAnswer::getQuestionId).collect(Collectors.toSet());
        PracticeAnswer existing = previous.stream().filter(a -> qid.equals(a.getQuestionId())).findFirst().orElse(null);
        boolean rewrite = r.getMode() == MODE_DAILY || (r.getExamMode() != null && r.getExamMode() == 1);
        if (existing != null && !rewrite) {
            throw new FcBusinessException(BlogErrorCodeEnum.PRACTICE_ALREADY_ANSWERED);
        }

        LocalDateTime now = now();
        PracticeAnswer a = existing == null ? new PracticeAnswer() : existing;
        a.setRecordId(r.getId());
        a.setUserId(userId);
        a.setQuestionId(qid);
        a.setQuestionName(q.getName());
        a.setAnswerTime(now);
        int oldResult = existing == null ? -1 : existing.getResult();
        if (ChoiceGrader.isChoice(q.getQuestionType())) {
            String key = ChoiceGrader.validKey(q.getQuestionType(), q.getChoiceOptions(), q.getChoiceAnswer());
            String given = ChoiceGrader.normalize(q.getQuestionType(),
                    ChoiceGrader.parseOptions(q.getChoiceOptions()).size(), req.getAnswer(), false);
            a.setQuestionType(q.getQuestionType());
            a.setOptionsSnapshot(q.getChoiceOptions());
            a.setUserAnswer(given);
            a.setCorrectAnswer(key);
            a.setResult(ChoiceGrader.grade(given, key));
        } else {
            a.setQuestionType(ChoiceGrader.ESSAY);
            a.setUserAnswer(req.getAnswer().trim());
            a.setResult(ChoiceGrader.UNGRADED);
        }
        if (existing == null) {
            try {
                answerMapper.insert(a);
            } catch (DuplicateKeyException e) {
                throw new FcBusinessException(BlogErrorCodeEnum.PRACTICE_ALREADY_ANSWERED);
            }
        } else {
            answerMapper.updateById(a);
        }

        if (a.getResult() == ChoiceGrader.WRONG && oldResult != ChoiceGrader.WRONG) {
            Paper source = sources.get(qid);
            errorMapper.recordWrong(userId, qid, source.getId(), source.getPaperCateId(), a.getUserAnswer(), now);
        } else if (a.getResult() == ChoiceGrader.CORRECT && oldResult != ChoiceGrader.CORRECT) {
            errorMapper.update(null, Wrappers.<ErrorQuestion>lambdaUpdate()
                    .eq(ErrorQuestion::getUserId, userId).eq(ErrorQuestion::getQuestionId, qid)
                    .setSql("correct_count = correct_count + 1")
                    .set(r.getMode() == MODE_RETRY, ErrorQuestion::getMastered, 1));
        }

        answered.add(qid);
        // 保留已作答和仍可作答的题目
        ids.removeIf(id -> !answered.contains(id)
                && (questions.get(id) == null || !answerable(questions.get(id), r.getMode())));
        r.setQuestionIds(joinIds(ids));
        r.setTotalCount(ids.size());
        r.setAnsweredCount(answered.size());
        if (existing == null) {
            r.setCorrectCount(r.getCorrectCount() + (a.getResult() == ChoiceGrader.CORRECT ? 1 : 0));
            r.setWrongCount(r.getWrongCount() + (a.getResult() == ChoiceGrader.WRONG ? 1 : 0));
        } else {
            r.setCorrectCount(r.getCorrectCount() - (oldResult == ChoiceGrader.CORRECT ? 1 : 0)
                    + (a.getResult() == ChoiceGrader.CORRECT ? 1 : 0));
            r.setWrongCount(r.getWrongCount() - (oldResult == ChoiceGrader.WRONG ? 1 : 0)
                    + (a.getResult() == ChoiceGrader.WRONG ? 1 : 0));
        }
        r.setLastActiveTime(now);
        // 每日一练由用户交卷后完成，方便先浏览再改答案
        if (r.getMode() != MODE_DAILY && answered.containsAll(ids)) {
            markFinished(r, now);
        }
        saveProgress(r);
        return new PracticeRes.Answered(toRecord(r, cateNames()), toAnswer(a, q, reveal(r)));
    }

    /** 每日一练在尚未作答前可切换练习模式或考试模式 */
    @Transactional
    public PracticeRes.Record setExamMode(Integer recordId, int examMode, Integer userId) {
        PracticeRecord r = requireRecord(recordId, requireUser(userId), true);
        if (r.getStatus() == FINISHED) {
            throw new FcBusinessException(BlogErrorCodeEnum.PRACTICE_FINISHED);
        }
        if (r.getAnsweredCount() > 0) {
            throw badRequest("已经作答后不能切换模式");
        }
        if (examMode != 0 && examMode != 1) {
            throw badRequest("作答模式无效");
        }
        r.setExamMode(examMode);
        saveProgress(r);
        return toRecord(r, cateNames());
    }

    /**
     * 解题助手使用的当前题目上下文。只返回本人记录中的题目；
     * 正确答案和解析仅在页面已经公布时写入。
     */
    public String agentContext(Integer recordId, Integer questionId, Integer userId) {
        PracticeRecord r = requireRecord(recordId, requireUser(userId), false);
        List<Integer> ids = parseIds(r.getQuestionIds());
        int index = ids.indexOf(questionId);
        if (index < 0) {
            throw badRequest("题目不在这次练习中");
        }
        PracticeRes.Item item = toDetail(r).items().stream()
                .filter(i -> questionId.equals(i.questionId())).findFirst()
                .orElseThrow(() -> badRequest("题目不在这次练习中"));
        String type = item.questionType() == 2 ? "多选题" : item.questionType() == 1 ? "单选题" : "问答题";
        String choice = item.questionType() == 2 ? "多选" : item.questionType() == 1 ? "单选" : "问答题";
        String state = r.getStatus() != null && r.getStatus() == FINISHED ? "已交卷"
                : item.answer() == null ? "未作答" : "已作答";
        StringBuilder text = new StringBuilder();
        text.append("当前练习上下文，请只根据这些内容讲解或出同类练习，不要编造题干以外的数据。\n");
        text.append("试卷：").append(r.getTitle()).append('\n');
        text.append("题号：第").append(index + 1).append("题\n");
        text.append("题型：").append(type).append('\n');
        text.append("作答方式：").append(choice).append('\n');
        text.append("状态：").append(state).append('\n');
        if (item.knowledgePoint() != null && !item.knowledgePoint().isBlank()) {
            text.append("知识点：").append(item.knowledgePoint()).append('\n');
        }
        text.append("题干：").append(item.intro() == null || item.intro().isBlank() ? item.name() : item.intro()).append('\n');
        if (item.options() != null && !item.options().isEmpty()) {
            text.append("选项：\n");
            for (int i = 0; i < item.options().size(); i++) {
                text.append((char) ('A' + i)).append(". ").append(item.options().get(i)).append('\n');
            }
        }
        if (item.answer() != null) {
            text.append("学员作答：").append(item.answer().userAnswer() == null ? "" : item.answer().userAnswer()).append('\n');
            if (item.answer().correctAnswer() != null && !item.answer().correctAnswer().isBlank()) {
                text.append("已公布的参考答案：").append(item.answer().correctAnswer()).append('\n');
            }
            if (item.answer().analysis() != null && !item.answer().analysis().isBlank()) {
                text.append("已公布的解析：").append(item.answer().analysis()).append('\n');
            }
        }
        return text.toString();
    }

    /**
     * 试卷作答页的题目上下文。已有本人进行中的记录时，沿用记录里的作答状态；
     * 还没有记录时，只给出已发布试卷中的题干和选项。
     */
    public String agentContext(Integer recordId, Integer paperId, Integer questionId, Integer userId) {
        if (recordId != null) {
            return agentContext(recordId, questionId, userId);
        }
        requireUser(userId);
        if (paperId == null || questionId == null) {
            throw badRequest("请提供当前题目");
        }
        PracticeRecord current = findByKey(userId, paperKey(paperId), false);
        if (current != null) {
            return agentContext(current.getId(), questionId, userId);
        }
        Paper paper = requirePaper(paperId);
        List<Integer> ids = paperQuestionIds(paperId);
        int index = ids.indexOf(questionId);
        if (index < 0) {
            throw badRequest("题目不在这张试卷中");
        }
        Question q = loadQuestions(List.of(questionId)).get(questionId);
        if (q == null || !answerable(q, MODE_PAPER)) {
            throw badRequest("题目不在这张试卷中");
        }
        int typeCode = q.getQuestionType() == null ? 0 : q.getQuestionType();
        String type = typeCode == 2 ? "多选题" : typeCode == 1 ? "单选题" : "问答题";
        String choice = typeCode == 2 ? "多选" : typeCode == 1 ? "单选" : "问答题";
        StringBuilder text = new StringBuilder();
        text.append("当前练习上下文，请只根据这些内容讲解或出同类练习，不要编造题干以外的数据。\n");
        text.append("试卷：").append(paper.getName()).append('\n');
        text.append("题号：第").append(index + 1).append("题\n");
        text.append("题型：").append(type).append('\n');
        text.append("作答方式：").append(choice).append('\n');
        text.append("状态：未作答\n");
        if (q.getKnowledgePoint() != null && !q.getKnowledgePoint().isBlank()) {
            text.append("知识点：").append(q.getKnowledgePoint()).append('\n');
        }
        text.append("题干：").append(q.getIntro() == null || q.getIntro().isBlank() ? q.getName() : q.getIntro()).append('\n');
        if (ChoiceGrader.isChoice(typeCode)) {
            List<String> options = ChoiceGrader.parseOptions(q.getChoiceOptions());
            text.append("选项：\n");
            for (int i = 0; i < options.size(); i++) {
                text.append((char) ('A' + i)).append(". ").append(options.get(i)).append('\n');
            }
        }
        return text.toString();
    }

    /** 交卷后的学习分析。模型未配置时明确失败 */
    public PracticeRes.AiNote analyze(Integer recordId, Integer userId) {
        PracticeRes.Detail detail = recordDetail(recordId, userId);
        if (detail.record().status() != FINISHED) {
            throw badRequest("请先交卷，再生成分析");
        }
        aiClient.requireConfigured();
        AiModel model = AiConfigService.pickModel(aiConfig.models(), null);
        StringBuilder prompt = new StringBuilder("下面是一名学员刚完成的练习结果。请用中文给出三到五条下一步学习建议，不要编造题目原文以外的数据。\n");
        prompt.append("标题：").append(detail.record().title()).append('\n');
        prompt.append("答对 ").append(detail.record().correctCount()).append("，答错 ")
                .append(detail.record().wrongCount()).append("，共 ").append(detail.record().totalCount()).append(" 题。\n");
        for (PracticeRes.Item item : detail.items()) {
            prompt.append("- ").append(item.name());
            if (item.knowledgePoint() != null && !item.knowledgePoint().isBlank()) {
                prompt.append("（").append(item.knowledgePoint()).append('）');
            }
            if (item.answer() == null) {
                prompt.append("：未作答");
            } else if (item.answer().result() == ChoiceGrader.CORRECT) {
                prompt.append("：正确");
            } else if (item.answer().result() == ChoiceGrader.WRONG) {
                prompt.append("：错误");
            } else {
                prompt.append("：已提交");
            }
            prompt.append('\n');
        }
        String reply = aiClient.complete(model.getModelCode(), model.getTemperature(),
                model.getMaxTokens() == null ? 800 : model.getMaxTokens(),
                List.of(new AiClient.Message("system", "你是学习助手，只根据给出的练习结果提出复习重点。"),
                        new AiClient.Message("user", prompt.toString())));
        return new PracticeRes.AiNote(reply);
    }

    private PracticeRecord lockRecordForAnswer(PracticeReq.Answer req, Integer userId) {
        if (req.getRecordId() != null) {
            return requireRecord(req.getRecordId(), userId, true);
        }
        if (req.getPaperId() == null) {
            throw badRequest("缺少刷题记录或试卷");
        }
        Paper paper = requirePaper(req.getPaperId());
        String key = paperKey(paper.getId());
        PracticeRecord r = findByKey(userId, key, false);
        if (r != null) {
            return requireRecord(r.getId(), userId, true);
        }
        r = newRecord(userId, MODE_PAPER, paper.getId(), paper.getPaperCateId(), paper.getName(),
                paperQuestionIds(paper.getId()), key);
        if (req.getExamMode() != null && req.getExamMode() == 1) {
            r.setExamMode(1);
        }
        try {
            recordMapper.insert(r);
            return r;
        } catch (DuplicateKeyException e) {
            r = findByKey(userId, key, true);
            if (r == null) {
                throw new FcBusinessException(BlogErrorCodeEnum.PRACTICE_FINISHED);
            }
            return r;
        }
    }

    @Transactional
    public PracticeRes.Record finish(Integer recordId, Integer userId) {
        PracticeRecord r = requireRecord(recordId, requireUser(userId), true);
        if (r.getStatus() != FINISHED) {
            if (r.getAnsweredCount() == null || r.getAnsweredCount() == 0) {
                throw badRequest("请先作答再交卷");
            }
            markFinished(r, now());
            saveProgress(r);
            if (r.getMode() == MODE_DAILY) {
                points.awardDaily(userId, PointsService.Rule.DAILY_PRACTICE, r.getTitle());
            }
        }
        return toRecord(r, cateNames());
    }

    private static void markFinished(PracticeRecord r, LocalDateTime now) {
        r.setStatus(FINISHED);
        r.setFinishTime(now);
        if (r.getMode() != MODE_DAILY) {
            // 每日一练保留防重复键，当天不会再生成
            r.setActiveKey(null);
        }
    }

    private void saveProgress(PracticeRecord r) {
        recordMapper.update(null, Wrappers.<PracticeRecord>lambdaUpdate()
                .eq(PracticeRecord::getId, r.getId()).eq(PracticeRecord::getUserId, r.getUserId())
                .set(PracticeRecord::getQuestionIds, r.getQuestionIds())
                .set(PracticeRecord::getActiveKey, r.getActiveKey())
                .set(PracticeRecord::getTotalCount, r.getTotalCount())
                .set(PracticeRecord::getAnsweredCount, r.getAnsweredCount())
                .set(PracticeRecord::getCorrectCount, r.getCorrectCount())
                .set(PracticeRecord::getWrongCount, r.getWrongCount())
                .set(PracticeRecord::getStatus, r.getStatus())
                .set(PracticeRecord::getLastActiveTime, r.getLastActiveTime())
                .set(PracticeRecord::getFinishTime, r.getFinishTime())
                .set(PracticeRecord::getExamMode, r.getExamMode() == null ? 0 : r.getExamMode()));
    }

    // ---------- 刷题记录 ----------

    public FcPageRes<PracticeRes.Record> pageRecords(Integer userId, Integer mode, Integer cateId,
                                                     Integer paperId, Integer page, Integer pageSize) {
        return pageRecords(userId, mode, cateId, paperId, null, page, pageSize);
    }

    public FcPageRes<PracticeRes.Record> pageRecords(Integer userId, Integer mode, Integer cateId,
                                                     Integer paperId, Integer examMode, Integer page, Integer pageSize) {
        requireUser(userId);
        Page<PracticeRecord> p = recordMapper.selectPage(page(page, pageSize), Wrappers.<PracticeRecord>lambdaQuery()
                .eq(PracticeRecord::getUserId, userId)
                .gt(PracticeRecord::getAnsweredCount, 0)
                .eq(mode != null, PracticeRecord::getMode, mode)
                .eq(cateId != null, PracticeRecord::getPaperCateId, cateId)
                .eq(paperId != null, PracticeRecord::getPaperId, paperId)
                .eq(examMode != null, PracticeRecord::getExamMode, examMode)
                .orderByDesc(PracticeRecord::getLastActiveTime, PracticeRecord::getId));
        Map<Integer, String> names = cateNames();
        return new FcPageRes<>((int) p.getCurrent(), (int) p.getSize(), p.getTotal(),
                p.getRecords().stream().map(r -> toRecord(r, names)).toList());
    }

    public PracticeRes.Detail recordDetail(Integer recordId, Integer userId) {
        return toDetail(requireRecord(recordId, requireUser(userId), false));
    }

    public PracticeRes.Stats stats(Integer userId, Integer cateId) {
        requireUser(userId);
        List<Map<String, Object>> rows = recordMapper.selectMaps(new QueryWrapper<PracticeRecord>()
                .select("COUNT(*) AS cnt", "COALESCE(SUM(answered_count), 0) AS answered",
                        "COALESCE(SUM(correct_count), 0) AS correct_cnt", "COALESCE(SUM(wrong_count), 0) AS wrong_cnt")
                .eq("user_id", userId).gt("answered_count", 0)
                .eq(cateId != null, "paper_cate_id", cateId));
        Map<String, Object> row = rows.isEmpty() || rows.get(0) == null ? Map.of() : rows.get(0);
        return new PracticeRes.Stats(num(row, "cnt"), num(row, "answered"), num(row, "correct_cnt"), num(row, "wrong_cnt"),
                errorMapper.selectCount(errorQuery(userId, cateId, false)).intValue(),
                errorMapper.selectCount(errorQuery(userId, cateId, true)).intValue());
    }

    // ---------- 错题 ----------

    public FcPageRes<PracticeRes.ErrorItem> pageErrors(Integer userId, Integer cateId, boolean mastered,
                                                       Integer page, Integer pageSize) {
        requireUser(userId);
        Page<ErrorQuestion> p = errorMapper.selectPage(page(page, pageSize), errorQuery(userId, cateId, mastered)
                .orderByDesc(ErrorQuestion::getLastWrongTime, ErrorQuestion::getId));
        List<Integer> qids = p.getRecords().stream().map(ErrorQuestion::getQuestionId).toList();
        Map<Integer, Question> questions = loadQuestions(qids);
        Map<Integer, Paper> sources = sourcePapers(qids, null);
        Map<Integer, String> names = cateNames();
        List<PracticeRes.ErrorItem> items = new ArrayList<>();
        for (ErrorQuestion e : p.getRecords()) {
            Question q = questions.get(e.getQuestionId());
            Paper paper = sources.get(e.getQuestionId());
            if (q == null || paper == null) {
                continue;
            }
            items.add(new PracticeRes.ErrorItem(q.getId(), q.getName(), q.getIntro(), q.getQuestionType(),
                    ChoiceGrader.parseOptions(q.getChoiceOptions()), q.getChoiceAnswer(), q.getAnalysis(),
                    e.getLastAnswer(), e.getWrongCount(), e.getLastWrongTime(), e.getMastered() == 1,
                    e.getPaperCateId(), names.get(e.getPaperCateId()), paper.getId(), paper.getName(),
                    e.getCorrectCount() == null ? 0 : e.getCorrectCount(),
                    e.getImportance() == null ? 1 : e.getImportance()));
        }
        return new FcPageRes<>((int) p.getCurrent(), (int) p.getSize(), p.getTotal(), items);
    }

    public void setMastered(Integer questionId, Integer userId, boolean mastered) {
        requireUser(userId);
        LambdaQueryWrapper<ErrorQuestion> own = Wrappers.<ErrorQuestion>lambdaQuery()
                .eq(ErrorQuestion::getUserId, userId).eq(ErrorQuestion::getQuestionId, questionId);
        if (errorMapper.selectCount(own) == 0) {
            throw new FcBusinessException(BlogErrorCodeEnum.PRACTICE_QUESTION_NOT_FOUND);
        }
        errorMapper.update(null, Wrappers.<ErrorQuestion>lambdaUpdate()
                .eq(ErrorQuestion::getUserId, userId).eq(ErrorQuestion::getQuestionId, questionId)
                .set(ErrorQuestion::getMastered, mastered ? 1 : 0));
    }

    @Transactional
    public PracticeRes.Detail retryErrors(PracticeReq.Retry req, Integer userId) {
        requireUser(userId);
        PaperCate cate = req.getCateId() == null ? null : requireCate(req.getCateId());
        List<ErrorQuestion> errors = errorMapper.selectList(errorQuery(userId, req.getCateId(), false)
                .eq(req.getQuestionId() != null, ErrorQuestion::getQuestionId, req.getQuestionId())
                .orderByDesc(ErrorQuestion::getLastWrongTime, ErrorQuestion::getId));
        Map<Integer, Question> questions = loadQuestions(errors.stream().map(ErrorQuestion::getQuestionId).toList());
        List<ErrorQuestion> picked = errors.stream()
                .filter(e -> questions.containsKey(e.getQuestionId())
                        && answerable(questions.get(e.getQuestionId()), MODE_RETRY))
                .limit(RETRY_SIZE).toList();
        if (picked.isEmpty()) {
            throw new FcBusinessException(BlogErrorCodeEnum.PRACTICE_NO_ERRORS);
        }
        // 清理之前打开后没有作答的重练
        recordMapper.delete(Wrappers.<PracticeRecord>lambdaQuery()
                .eq(PracticeRecord::getUserId, userId).eq(PracticeRecord::getMode, MODE_RETRY)
                .eq(PracticeRecord::getAnsweredCount, 0));
        Integer cateId = req.getQuestionId() != null ? picked.get(0).getPaperCateId() : req.getCateId();
        String title = "错题重练" + (cate == null ? "" : " · " + cate.getName());
        PracticeRecord r = newRecord(userId, MODE_RETRY, null, cateId, title,
                picked.stream().map(ErrorQuestion::getQuestionId).toList(), null);
        recordMapper.insert(r);
        return toDetail(r);
    }

    private static LambdaQueryWrapper<ErrorQuestion> errorQuery(Integer userId, Integer cateId, boolean mastered) {
        return Wrappers.<ErrorQuestion>lambdaQuery()
                .eq(ErrorQuestion::getUserId, userId)
                .eq(ErrorQuestion::getMastered, mastered ? 1 : 0)
                .eq(cateId != null, ErrorQuestion::getPaperCateId, cateId)
                .exists(AVAILABLE_ERROR);
    }

    // ---------- 题库查询 ----------

    private Paper requirePaper(Integer id) {
        Paper paper = id == null ? null : paperMapper.selectById(id);
        if (paper == null || !StatusEnum.PUBLISHED.getCode().equals(paper.getStatus())) {
            throw new FcBusinessException(BlogErrorCodeEnum.PRACTICE_PAPER_NOT_FOUND);
        }
        return paper;
    }

    private PaperCate requireCate(Integer id) {
        PaperCate cate = cateMapper.selectById(id);
        if (cate == null) {
            throw new FcBusinessException(BlogErrorCodeEnum.PRACTICE_CATE_NOT_FOUND);
        }
        return cate;
    }

    private Map<Integer, String> cateNames() {
        Map<Integer, String> names = new HashMap<>();
        cateMapper.selectList(null).forEach(c -> names.put(c.getId(), c.getName()));
        return names;
    }

    private List<Integer> paperQuestionIds(Integer paperId) {
        return paperQuestionMapper.selectList(Wrappers.<PaperQuestion>lambdaQuery()
                        .eq(PaperQuestion::getPaperId, paperId)
                        .orderByAsc(PaperQuestion::getOrderNum, PaperQuestion::getId))
                .stream().map(PaperQuestion::getQuestionId).distinct().toList();
    }

    private Map<Integer, Paper> publishedPapers(Integer cateId) {
        Map<Integer, Paper> map = new LinkedHashMap<>();
        paperMapper.selectList(Wrappers.<Paper>lambdaQuery()
                        .eq(Paper::getStatus, StatusEnum.PUBLISHED.getCode())
                        .eq(cateId != null, Paper::getPaperCateId, cateId)
                        .orderByAsc(Paper::getOrderNum, Paper::getId))
                .forEach(p -> map.put(p.getId(), p));
        return map;
    }

    private List<Integer> choicePool(Integer cateId) {
        Map<Integer, Paper> papers = publishedPapers(cateId);
        if (papers.isEmpty()) {
            return List.of();
        }
        Set<Integer> ids = paperQuestionMapper.selectList(Wrappers.<PaperQuestion>lambdaQuery()
                        .select(PaperQuestion::getQuestionId).in(PaperQuestion::getPaperId, papers.keySet()))
                .stream().map(PaperQuestion::getQuestionId).collect(Collectors.toSet());
        if (ids.isEmpty()) {
            return List.of();
        }
        return questionMapper.selectList(Wrappers.<Question>lambdaQuery()
                        .select(Question::getId, Question::getQuestionType, Question::getChoiceOptions, Question::getChoiceAnswer)
                        .in(Question::getId, ids)
                        .in(Question::getQuestionType, ChoiceGrader.SINGLE, ChoiceGrader.MULTIPLE))
                .stream().filter(q -> answerable(q, MODE_DAILY)).map(Question::getId).toList();
    }

    /** 题目所在的已发布试卷。试卷练习只看本试卷；其他练习优先取同一科目的试卷。 */
    private Map<Integer, Paper> sourcePapers(Collection<Integer> qids, PracticeRecord r) {
        Map<Integer, Paper> result = new HashMap<>();
        if (qids.isEmpty()) {
            return result;
        }
        boolean paperMode = r != null && r.getMode() == MODE_PAPER;
        Map<Integer, Paper> papers = publishedPapers(null);
        if (paperMode) {
            papers.keySet().retainAll(Set.of(r.getPaperId()));
        }
        if (papers.isEmpty()) {
            return result;
        }
        Integer preferCate = r == null ? null : r.getPaperCateId();
        paperQuestionMapper.selectList(Wrappers.<PaperQuestion>lambdaQuery()
                        .in(PaperQuestion::getQuestionId, qids).in(PaperQuestion::getPaperId, papers.keySet())
                        .orderByAsc(PaperQuestion::getPaperId))
                .forEach(pq -> result.merge(pq.getQuestionId(), papers.get(pq.getPaperId()),
                        (a, b) -> !Objects.equals(a.getPaperCateId(), preferCate)
                                && Objects.equals(b.getPaperCateId(), preferCate) ? b : a));
        return result;
    }

    private Map<Integer, Question> loadQuestions(Collection<Integer> ids) {
        if (ids.isEmpty()) {
            return Map.of();
        }
        return questionMapper.selectList(Wrappers.<Question>lambdaQuery().in(Question::getId, ids))
                .stream().collect(Collectors.toMap(Question::getId, Function.identity()));
    }

    private static boolean answerable(Question q, int mode) {
        if (ChoiceGrader.isChoice(q.getQuestionType())) {
            return ChoiceGrader.validKey(q.getQuestionType(), q.getChoiceOptions(), q.getChoiceAnswer()) != null;
        }
        return mode == MODE_PAPER;
    }

    // ---------- 记录读写与转换 ----------

    private PracticeRecord requireRecord(Integer id, Integer userId, boolean lock) {
        PracticeRecord r = recordMapper.selectOne(Wrappers.<PracticeRecord>lambdaQuery()
                .eq(PracticeRecord::getId, id).eq(PracticeRecord::getUserId, userId)
                .last(lock, "FOR UPDATE"));
        if (r == null) {
            // 他人的记录与不存在的记录返回同样的错误
            throw new FcBusinessException(BlogErrorCodeEnum.PRACTICE_RECORD_NOT_FOUND);
        }
        return r;
    }

    private PracticeRecord findByKey(Integer userId, String key, boolean lock) {
        return recordMapper.selectOne(Wrappers.<PracticeRecord>lambdaQuery()
                .eq(PracticeRecord::getUserId, userId).eq(PracticeRecord::getActiveKey, key)
                .last(lock, "FOR UPDATE"));
    }

    private static PracticeRecord newRecord(Integer userId, int mode, Integer paperId, Integer cateId,
                                            String title, List<Integer> ids, String key) {
        LocalDateTime now = now();
        PracticeRecord r = new PracticeRecord();
        r.setUserId(userId);
        r.setMode(mode);
        r.setExamMode(0);
        r.setPaperId(paperId);
        r.setPaperCateId(cateId);
        r.setTitle(title.length() > 160 ? title.substring(0, 160) : title);
        r.setQuestionIds(joinIds(ids));
        r.setActiveKey(key);
        r.setTotalCount(ids.size());
        r.setAnsweredCount(0);
        r.setCorrectCount(0);
        r.setWrongCount(0);
        r.setStatus(IN_PROGRESS);
        r.setStartTime(now);
        r.setLastActiveTime(now);
        return r;
    }

    private PracticeRes.Detail toDetail(PracticeRecord r) {
        Map<Integer, PracticeAnswer> answers = answerMapper.selectList(Wrappers.<PracticeAnswer>lambdaQuery()
                        .eq(PracticeAnswer::getRecordId, r.getId()).eq(PracticeAnswer::getUserId, r.getUserId()))
                .stream().collect(Collectors.toMap(PracticeAnswer::getQuestionId, Function.identity()));
        List<Integer> ids = parseIds(r.getQuestionIds());
        Map<Integer, Question> live = loadQuestions(sourcePapers(ids, r).keySet());
        boolean reveal = reveal(r);
        List<PracticeRes.Item> items = new ArrayList<>();
        for (Integer id : ids) {
            Question q = live.get(id);
            PracticeAnswer a = answers.get(id);
            boolean available = q != null && answerable(q, r.getMode());
            String knowledge = q == null || q.getKnowledgePoint() == null ? "" : q.getKnowledgePoint();
            if (a != null) {
                items.add(new PracticeRes.Item(id, a.getQuestionName(), q == null ? null : q.getIntro(),
                        a.getQuestionType(), ChoiceGrader.parseOptions(a.getOptionsSnapshot()), available,
                        toAnswer(a, q, reveal), knowledge));
            } else if (available) {
                items.add(new PracticeRes.Item(id, q.getName(), q.getIntro(), typeOf(q),
                        ChoiceGrader.isChoice(q.getQuestionType()) ? ChoiceGrader.parseOptions(q.getChoiceOptions()) : List.of(),
                        true, null, knowledge));
            }
        }
        return new PracticeRes.Detail(toRecord(r, cateNames()), items);
    }

    /** 练习模式作答后立即公布对错；考试模式要等交卷 */
    private static boolean reveal(PracticeRecord r) {
        return r.getStatus() == FINISHED || r.getExamMode() == null || r.getExamMode() == 0;
    }

    private static PracticeRes.Answer toAnswer(PracticeAnswer a, Question live, boolean reveal) {
        boolean choice = ChoiceGrader.isChoice(a.getQuestionType());
        // 题型被改过时不再展示新题的解析和参考答案
        Question same = live != null && ChoiceGrader.isChoice(live.getQuestionType()) == choice ? live : null;
        if (!reveal) {
            return new PracticeRes.Answer(a.getQuestionId(), a.getUserAnswer(), null, null, 3, a.getAnswerTime());
        }
        String correct = choice ? a.getCorrectAnswer() : (same == null ? null : same.getAnswer());
        String analysis = same == null ? null : same.getAnalysis();
        if (analysis == null || analysis.isBlank()) {
            analysis = correct == null || correct.isBlank() ? "本题暂无单独解析。" : "本题暂无单独解析。参考答案：" + correct;
        }
        return new PracticeRes.Answer(a.getQuestionId(), a.getUserAnswer(), correct,
                analysis, a.getResult(), a.getAnswerTime());
    }

    private static PracticeRes.Record toRecord(PracticeRecord r, Map<Integer, String> names) {
        Integer seconds = r.getStartTime() == null || r.getLastActiveTime() == null ? null
                : (int) java.time.Duration.between(r.getStartTime(),
                r.getFinishTime() == null ? r.getLastActiveTime() : r.getFinishTime()).getSeconds();
        return new PracticeRes.Record(r.getId(), r.getMode(), r.getPaperId(), r.getPaperCateId(),
                names.get(r.getPaperCateId()), r.getTitle(), r.getTotalCount(), r.getAnsweredCount(),
                r.getCorrectCount(), r.getWrongCount(), r.getStatus(), r.getStartTime(), r.getLastActiveTime(),
                r.getFinishTime(), r.getExamMode() == null ? 0 : r.getExamMode(), seconds);
    }

    private static int typeOf(Question q) {
        return q.getQuestionType() == null ? ChoiceGrader.ESSAY : q.getQuestionType();
    }

    private static String paperKey(Integer paperId) {
        return "paper:" + paperId;
    }

    private static List<Integer> parseIds(String s) {
        return s == null || s.isBlank() ? List.of() : Arrays.stream(s.split(",")).map(Integer::valueOf).toList();
    }

    private static String joinIds(List<Integer> ids) {
        return ids.stream().map(String::valueOf).collect(Collectors.joining(","));
    }

    private static int num(Map<String, Object> row, String key) {
        return row.get(key) instanceof Number n ? n.intValue() : 0;
    }

    private static <T> Page<T> page(Integer page, Integer size) {
        return new Page<>(page == null ? 1 : Math.min(1000, Math.max(1, page)),
                size == null ? 10 : Math.min(50, Math.max(1, size)));
    }

    private static Integer requireUser(Integer userId) {
        if (userId == null) {
            throw new IllegalStateException("userId is required");
        }
        return userId;
    }
}
