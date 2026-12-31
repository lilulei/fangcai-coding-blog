package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.consts.BlogErrorCodeEnum;
import cn.fangcai.blog.core.mapper.*;
import cn.fangcai.blog.core.model.entity.AiGrading;
import cn.fangcai.blog.core.model.entity.Thesis;
import cn.fangcai.blog.core.model.entity.ThesisProject;
import cn.fangcai.blog.core.model.req.studio.StudioReq;
import cn.fangcai.blog.core.model.res.community.CommunityRes;
import cn.fangcai.blog.core.model.res.studio.StudioRes;
import cn.fangcai.blog.uitls.PlainText;
import cn.fangcai.common.model.dto.FcPageRes;
import cn.fangcai.common.model.exception.FcBusinessException;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.conditions.update.LambdaUpdateWrapper;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.*;
import java.util.stream.Collectors;

import static cn.fangcai.blog.core.service.impl.BootcampSupport.*;
import static cn.fangcai.blog.core.service.impl.CommunitySupport.*;

/**
 * 论文、项目背景与批阅。用户只能访问自己的数据；后台只能看到已提交和已批阅的论文，看不到草稿。
 */
@Service
@RequiredArgsConstructor
public class ThesisService {

    static final int DRAFT = 0;
    static final int SUBMITTED = 1;
    static final int REVIEWED = 2;
    static final int MIN_SUBMIT_WORDS = 100;
    static final int GRADING_PENDING = 0;
    static final int GRADING_VOID = 3;
    private static final int MAX_PROJECTS = 50;
    private static final int MAX_THESES = 200;

    private final ThesisMapper mapper;
    private final ThesisProjectMapper projectMapper;
    private final AiGradingMapper gradingMapper;
    private final PointsRecordMapper lockMapper;
    private final CommunitySupport support;
    private final MessageService messages;

    /** 字数：不计空白字符 */
    static int countWords(String s) {
        return s == null ? 0 : (int) s.codePoints().filter(c -> !Character.isWhitespace(c) && !Character.isSpaceChar(c)).count();
    }

    static String required(String s, String message) {
        if (s.isEmpty()) {
            throw badRequest(message);
        }
        return s;
    }

    // ---------- 项目 ----------

    public List<StudioRes.Project> projects(Integer userId) {
        List<ThesisProject> list = projectMapper.selectList(myProjects(userId)
                .orderByDesc(ThesisProject::getEditTime, ThesisProject::getId));
        Map<Integer, Long> counts = mapper.selectMaps(new QueryWrapper<Thesis>()
                        .select("project_id AS pid", "COUNT(*) AS cnt")
                        .eq("user_id", userId).isNotNull("project_id").groupBy("project_id"))
                .stream().collect(Collectors.toMap(r -> ((Number) r.get("pid")).intValue(),
                        r -> ((Number) r.get("cnt")).longValue()));
        return list.stream().map(p -> project(p, counts.getOrDefault(p.getId(), 0L))).toList();
    }

    @Transactional(isolation = Isolation.READ_COMMITTED)
    public Integer createProject(StudioReq.ProjectSave req, Integer userId) {
        ThesisProject p = fill(new ThesisProject(), req);
        lockMapper.lockUser(requireUser(userId));
        if (projectMapper.selectCount(myProjects(userId)) >= MAX_PROJECTS) {
            throw badRequest("最多只能创建 " + MAX_PROJECTS + " 个项目");
        }
        p.setUserId(userId);
        projectMapper.insert(p);
        return p.getId();
    }

    public Integer updateProject(StudioReq.ProjectSave req, Integer userId) {
        ThesisProject p = fill(requireProject(req.getId(), userId), req);
        projectMapper.update(p, myProjects(userId).eq(ThesisProject::getId, p.getId()));
        return p.getId();
    }

    @Transactional
    public void deleteProject(Integer id, Integer userId) {
        if (projectMapper.delete(myProjects(userId).eq(ThesisProject::getId, id)) == 0) {
            throw new FcBusinessException(BlogErrorCodeEnum.THESIS_PROJECT_NOT_FOUND);
        }
        mapper.update(null, Wrappers.<Thesis>lambdaUpdate()
                .eq(Thesis::getUserId, userId).eq(Thesis::getProjectId, id).set(Thesis::getProjectId, null));
    }

    private static ThesisProject fill(ThesisProject p, StudioReq.ProjectSave req) {
        p.setName(required(PlainText.line(req.getName()), "项目名称不能为空"));
        p.setRoleName(PlainText.line(req.getRoleName()));
        p.setPeriod(PlainText.line(req.getPeriod()));
        p.setSummary(PlainText.clean(req.getSummary()));
        p.setEditTime(now());
        return p;
    }

    private static LambdaQueryWrapper<ThesisProject> myProjects(Integer userId) {
        return Wrappers.<ThesisProject>lambdaQuery().eq(ThesisProject::getUserId, requireUser(userId));
    }

    private ThesisProject requireProject(Integer id, Integer userId) {
        ThesisProject p = id == null ? null : projectMapper.selectOne(myProjects(userId).eq(ThesisProject::getId, id));
        if (p == null) {
            throw new FcBusinessException(BlogErrorCodeEnum.THESIS_PROJECT_NOT_FOUND);
        }
        return p;
    }

    private static StudioRes.Project project(ThesisProject p, long count) {
        return new StudioRes.Project(p.getId(), p.getName(), p.getRoleName(), p.getPeriod(), p.getSummary(), count,
                p.getEditTime());
    }

    // ---------- 我的论文 ----------

    public StudioRes.ThesisStats stats(Integer userId) {
        List<Thesis> all = mapper.selectList(mine(userId).select(Thesis::getStatus, Thesis::getScore));
        Map<Integer, Long> by = all.stream().collect(Collectors.groupingBy(Thesis::getStatus, Collectors.counting()));
        IntSummaryStatistics s = all.stream().filter(t -> t.getStatus() == REVIEWED && t.getScore() != null)
                .mapToInt(Thesis::getScore).summaryStatistics();
        boolean any = s.getCount() > 0;
        return new StudioRes.ThesisStats(by.getOrDefault(DRAFT, 0L), by.getOrDefault(SUBMITTED, 0L),
                by.getOrDefault(REVIEWED, 0L), any ? (int) Math.round(s.getAverage()) : null, any ? s.getMax() : null);
    }

    public FcPageRes<StudioRes.ThesisItem> list(Integer userId, Integer status, String keyword, Integer page, Integer size) {
        if (status != null && (status < DRAFT || status > REVIEWED)) {
            throw badRequest("状态值无效");
        }
        if (trim(keyword).length() > 100) {
            throw badRequest("搜索关键词不能超过 100 字");
        }
        String kw = likeKeyword(keyword);
        boolean reviewedOnly = Objects.equals(status, REVIEWED);
        LambdaQueryWrapper<Thesis> q = brief(mine(userId))
                .eq(status != null, Thesis::getStatus, status)
                .like(!kw.isEmpty(), Thesis::getTitle, kw)
                .orderByDesc(reviewedOnly ? Thesis::getReviewTime : Thesis::getEditTime).orderByDesc(Thesis::getId);
        Page<Thesis> p = mapper.selectPage(page(page, size), q);
        Set<Integer> pids = p.getRecords().stream().map(Thesis::getProjectId).filter(Objects::nonNull).collect(Collectors.toSet());
        Map<Integer, String> names = new HashMap<>();
        if (!pids.isEmpty()) {
            projectMapper.selectList(myProjects(userId).select(ThesisProject::getId, ThesisProject::getName)
                    .in(ThesisProject::getId, pids)).forEach(x -> names.put(x.getId(), x.getName()));
        }
        return pageRes(p, p.getRecords().stream().map(t -> {
            boolean done = t.getStatus() == REVIEWED;
            return new StudioRes.ThesisItem(t.getId(), t.getTitle(), names.get(t.getProjectId()), t.getWordCount(),
                    t.getStatus(), done ? t.getScore() : null, done ? t.getReviewComment() : null,
                    t.getEditTime(), t.getSubmitTime(), done ? t.getReviewTime() : null);
        }).toList());
    }

    public StudioRes.ThesisDetail detail(Integer id, Integer userId) {
        return toDetail(require(id, userId));
    }

    @Transactional(isolation = Isolation.READ_COMMITTED)
    public Integer create(StudioReq.ThesisSave req, Integer userId) {
        String title = required(PlainText.line(req.getTitle()), "论文题目不能为空");
        checkProject(req.getProjectId(), userId);
        lockMapper.lockUser(requireUser(userId));
        if (mapper.selectCount(mine(userId)) >= MAX_THESES) {
            throw badRequest("最多只能保存 " + MAX_THESES + " 篇论文");
        }
        Thesis t = new Thesis();
        t.setUserId(userId);
        t.setProjectId(req.getProjectId());
        t.setTitle(title);
        t.setSummary(PlainText.clean(req.getSummary()));
        t.setContent(PlainText.clean(req.getContent()));
        t.setWordCount(countWords(t.getContent()));
        t.setStatus(DRAFT);
        t.setRevision(0);
        t.setEditTime(now());
        mapper.insert(t);
        return t.getId();
    }

    public Integer update(StudioReq.ThesisSave req, Integer userId) {
        Thesis t = require(req.getId(), userId);
        if (t.getStatus() != DRAFT) {
            throw badRequest("只有草稿可以编辑");
        }
        String title = required(PlainText.line(req.getTitle()), "论文题目不能为空");
        checkProject(req.getProjectId(), userId);
        String content = PlainText.clean(req.getContent());
        apply(transit(t).set(Thesis::getTitle, title).set(Thesis::getProjectId, req.getProjectId())
                .set(Thesis::getSummary, PlainText.clean(req.getSummary())).set(Thesis::getContent, content)
                .set(Thesis::getWordCount, countWords(content)).set(Thesis::getEditTime, now()));
        return t.getId();
    }

    public void submit(Integer id, Integer userId) {
        Thesis t = require(id, userId);
        if (t.getStatus() != DRAFT) {
            throw new FcBusinessException(BlogErrorCodeEnum.THESIS_STATE_CHANGED);
        }
        if (t.getWordCount() < MIN_SUBMIT_WORDS) {
            throw badRequest("正文至少 " + MIN_SUBMIT_WORDS + " 字才能提交批阅");
        }
        LocalDateTime now = now();
        apply(transit(t).ge(Thesis::getWordCount, MIN_SUBMIT_WORDS).set(Thesis::getStatus, SUBMITTED)
                .set(Thesis::getRevision, t.getRevision() + 1).set(Thesis::getSubmitTime, now)
                .set(Thesis::getEditTime, now));
    }

    /** 撤回待批阅的论文，或把已批阅的论文改回草稿继续修改（保留上次批阅结果供参考） */
    @Transactional
    public void reopen(Integer id, Integer userId) {
        Thesis t = require(id, userId);
        if (t.getStatus() == DRAFT) {
            throw new FcBusinessException(BlogErrorCodeEnum.THESIS_STATE_CHANGED);
        }
        apply(transit(t).set(Thesis::getStatus, DRAFT).set(Thesis::getEditTime, now()));
        voidGradings(t.getId());
    }

    @Transactional
    public void delete(Integer id, Integer userId) {
        if (mapper.delete(mine(userId).eq(Thesis::getId, id)) == 0) {
            throw new FcBusinessException(BlogErrorCodeEnum.THESIS_NOT_FOUND);
        }
        voidGradings(id);
    }

    private void checkProject(Integer id, Integer userId) {
        if (id != null) {
            requireProject(id, userId);
        }
    }

    private static LambdaQueryWrapper<Thesis> mine(Integer userId) {
        return Wrappers.<Thesis>lambdaQuery().eq(Thesis::getUserId, requireUser(userId));
    }

    private Thesis require(Integer id, Integer userId) {
        Thesis t = id == null ? null : mapper.selectOne(mine(userId).eq(Thesis::getId, id));
        if (t == null) {
            throw new FcBusinessException(BlogErrorCodeEnum.THESIS_NOT_FOUND);
        }
        return t;
    }

    /** 带状态和版本条件的更新，避免撤回与批阅并发时互相覆盖 */
    private static LambdaUpdateWrapper<Thesis> transit(Thesis t) {
        return Wrappers.<Thesis>lambdaUpdate().eq(Thesis::getId, t.getId()).eq(Thesis::getUserId, t.getUserId())
                .eq(Thesis::getStatus, t.getStatus()).eq(Thesis::getRevision, t.getRevision());
    }

    private void apply(LambdaUpdateWrapper<Thesis> u) {
        if (mapper.update(null, u) == 0) {
            throw new FcBusinessException(BlogErrorCodeEnum.THESIS_STATE_CHANGED);
        }
    }

    private void voidGradings(Integer thesisId) {
        gradingMapper.update(null, Wrappers.<AiGrading>lambdaUpdate()
                .eq(AiGrading::getThesisId, thesisId).eq(AiGrading::getStatus, GRADING_PENDING)
                .set(AiGrading::getStatus, GRADING_VOID));
    }

    private static LambdaQueryWrapper<Thesis> brief(LambdaQueryWrapper<Thesis> q) {
        return q.select(Thesis.class, f -> !f.getColumn().equals("content") && !f.getColumn().equals("summary"));
    }

    StudioRes.ThesisDetail toDetail(Thesis t) {
        ThesisProject p = t.getProjectId() == null ? null
                : projectMapper.selectOne(myProjects(t.getUserId()).eq(ThesisProject::getId, t.getProjectId()));
        StudioRes.Review r = t.getScore() == null ? null
                : new StudioRes.Review(t.getScore(), t.getReviewComment(), t.getReviewTime());
        return new StudioRes.ThesisDetail(t.getId(), t.getTitle(), t.getSummary(), t.getContent(), t.getWordCount(),
                t.getStatus(), t.getRevision(), p == null ? null : project(p, 0), r, t.getEditTime(), t.getSubmitTime());
    }

    // ---------- 后台批阅 ----------

    static LambdaQueryWrapper<Thesis> visibleToAdmin() {
        return Wrappers.<Thesis>lambdaQuery().in(Thesis::getStatus, SUBMITTED, REVIEWED);
    }

    public FcPageRes<StudioRes.AdminThesis> adminPage(StudioReq.AdminPage req) {
        String kw = likeKeyword(req.getKeyword());
        Page<Thesis> p = mapper.selectPage(page(req.getPage(), req.getPageSize()), brief(visibleToAdmin())
                .eq(req.getStatus() != null, Thesis::getStatus, req.getStatus())
                .like(!kw.isEmpty(), Thesis::getTitle, kw)
                .orderByAsc(Thesis::getStatus).orderByDesc(Thesis::getSubmitTime, Thesis::getId));
        List<Thesis> rows = p.getRecords();
        Map<Integer, CommunityRes.Author> authors = support.authors(rows.stream().map(Thesis::getUserId).toList());
        Set<Integer> pending = pendingGradings(rows.stream().map(Thesis::getId).toList());
        return pageRes(p, rows.stream().map(t -> {
            boolean done = t.getStatus() == REVIEWED;
            return new StudioRes.AdminThesis(t.getId(), t.getTitle(), author(authors, t.getUserId()).nickName(),
                    t.getWordCount(), t.getStatus(), t.getRevision(), done ? t.getScore() : null,
                    pending.contains(t.getId()), t.getSubmitTime(), done ? t.getReviewTime() : null);
        }).toList());
    }

    Set<Integer> pendingGradings(Collection<Integer> thesisIds) {
        if (thesisIds.isEmpty()) {
            return Set.of();
        }
        return gradingMapper.selectList(Wrappers.<AiGrading>lambdaQuery().select(AiGrading::getThesisId)
                        .in(AiGrading::getThesisId, thesisIds).eq(AiGrading::getStatus, GRADING_PENDING))
                .stream().map(AiGrading::getThesisId).collect(Collectors.toSet());
    }

    Thesis requireSubmitted(Integer id) {
        Thesis t = id == null ? null : mapper.selectOne(visibleToAdmin().eq(Thesis::getId, id));
        if (t == null) {
            throw new FcBusinessException(BlogErrorCodeEnum.THESIS_NOT_FOUND);
        }
        return t;
    }

    public StudioRes.AdminThesisDetail adminDetail(Integer id) {
        Thesis t = requireSubmitted(id);
        Map<Integer, CommunityRes.Author> a = support.authors(Arrays.asList(t.getUserId(), t.getReviewerId()));
        String reviewer = t.getScore() == null ? null
                : t.getReviewerId() == null ? "管理员" : author(a, t.getReviewerId()).nickName();
        return new StudioRes.AdminThesisDetail(author(a, t.getUserId()).nickName(), reviewer, toDetail(t));
    }

    @Transactional
    public void review(StudioReq.Review req, Integer reviewerId) {
        publishReview(req.getId(), req.getRevision(), req.getScore(), req.getComment(), reviewerId);
    }

    /** 写入批阅结果并通知作者；同一稿件上其余待审核的 AI 建议随之失效。调用方负责事务。 */
    void publishReview(Integer id, Integer revision, int score, String rawComment, Integer reviewerId) {
        String comment = required(PlainText.clean(rawComment), "请填写批阅意见");
        Thesis t = requireSubmitted(id);
        if (t.getStatus() != SUBMITTED || !t.getRevision().equals(revision)) {
            throw new FcBusinessException(BlogErrorCodeEnum.THESIS_STATE_CHANGED);
        }
        apply(transit(t).set(Thesis::getStatus, REVIEWED).set(Thesis::getScore, score)
                .set(Thesis::getReviewComment, comment).set(Thesis::getReviewerId, reviewerId)
                .set(Thesis::getReviewTime, now()));
        voidGradings(id);
        messages.send(t.getUserId(), MessageService.SYSTEM, "论文已批阅：" + t.getTitle(),
                "得分 " + score + " / 100。" + comment, "/thesis/" + id);
    }
}
