package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.core.mapper.*;
import cn.fangcai.blog.core.model.entity.*;
import cn.fangcai.blog.core.model.req.paper.PracticeReq;
import cn.fangcai.blog.core.model.res.paper.QuestionRes;
import cn.fangcai.blog.mapstruct.PaperConverter;
import cn.fangcai.blog.uitls.ChoiceGrader;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import lombok.RequiredArgsConstructor;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;

import static cn.fangcai.blog.core.service.impl.BootcampSupport.badRequest;

/**
 * 题库后台：选择题配置与科目考试日期。
 */
@Service
@RequiredArgsConstructor
public class PracticeAdminService {

    private final QuestionMapper questionMapper;
    private final PaperMapper paperMapper;
    private final PaperCateMapper cateMapper;
    private final PaperQuestionMapper paperQuestionMapper;
    private final MediaRefService mediaRefs;

    static QuestionRes withChoice(Question q, boolean includeAnswer) {
        QuestionRes res = PaperConverter.INSTANCE.toQuestionRes(q);
        if (res == null) {
            return null;
        }
        boolean choice = ChoiceGrader.isChoice(q.getQuestionType());
        res.setOptions(choice ? ChoiceGrader.parseOptions(q.getChoiceOptions()) : List.of());
        res.setChoiceAnswer(choice && includeAnswer ? q.getChoiceAnswer() : null);
        return res;
    }

    public QuestionRes getQuestion(Integer id) {
        return withChoice(requireQuestion(id), true);
    }

    /** 在同一处保存题目和相关问题。新建时返回题目 ID。 */
    @Transactional
    public Integer saveFull(PracticeReq.QuestionFullSave req) {
        String name = req.getName() == null ? "" : req.getName().trim();
        if (name.isEmpty()) {
            throw badRequest("题目名不能为空");
        }
        Question q;
        if (req.getId() == null) {
            q = new Question();
            q.setName(name);
            q.setIntro(req.getIntro());
            q.setAnswer(req.getAnswer());
            q.setAnalysis(req.getAnalysis());
            q.setQuestionType(req.getQuestionType());
            q.setExamSubject(cn.fangcai.blog.consts.ExamSubjects.normalize(req.getExamSubject()));
            questionMapper.insert(q);
        } else {
            q = requireQuestion(req.getId());
            questionMapper.update(null, Wrappers.<Question>lambdaUpdate()
                    .eq(Question::getId, q.getId())
                    .set(Question::getName, name)
                    .set(Question::getIntro, req.getIntro())
                    .set(Question::getAnswer, req.getAnswer())
                    .set(Question::getAnalysis, req.getAnalysis())
                    .set(Question::getExamSubject, cn.fangcai.blog.consts.ExamSubjects.normalize(req.getExamSubject())));
        }
        PracticeReq.ChoiceSave choice = new PracticeReq.ChoiceSave();
        choice.setId(q.getId());
        choice.setQuestionType(req.getQuestionType());
        choice.setOptions(req.getOptions());
        choice.setChoiceAnswer(req.getChoiceAnswer());
        choice.setPaperId(req.getPaperId());
        saveChoice(choice);
        Question saved = questionMapper.selectById(q.getId());
        mediaRefs.syncQuestion(saved);
        return q.getId();
    }

    /** 保存题型、选项和正确答案。改回问答题时清空选择题字段，原有的问答参考答案始终保留。 */
    @Transactional
    public void saveChoice(PracticeReq.ChoiceSave req) {
        Question q = requireQuestion(req.getId());
        String options = null;
        String key = null;
        if (ChoiceGrader.isChoice(req.getQuestionType())) {
            options = ChoiceGrader.encodeOptions(req.getOptions());
            key = ChoiceGrader.normalize(req.getQuestionType(), req.getOptions().size(), req.getChoiceAnswer(), true);
        }
        questionMapper.update(null, Wrappers.<Question>lambdaUpdate()
                .eq(Question::getId, q.getId())
                .set(Question::getQuestionType, req.getQuestionType())
                .set(Question::getChoiceOptions, options)
                .set(Question::getChoiceAnswer, key));
        if (req.getPaperId() != null) {
            attach(req.getPaperId(), q.getId());
        }
    }

    private void attach(Integer paperId, Integer questionId) {
        if (paperMapper.selectById(paperId) == null) {
            throw badRequest("试卷不存在");
        }
        List<PaperQuestion> links = paperQuestionMapper.selectList(Wrappers.<PaperQuestion>lambdaQuery()
                .eq(PaperQuestion::getPaperId, paperId).orderByDesc(PaperQuestion::getOrderNum));
        if (links.stream().anyMatch(l -> l.getQuestionId().equals(questionId))) {
            return;
        }
        PaperQuestion link = new PaperQuestion();
        link.setPaperId(paperId);
        link.setQuestionId(questionId);
        link.setOrderNum(links.isEmpty() ? 1 : links.get(0).getOrderNum() + 1);
        try {
            paperQuestionMapper.insert(link);
        } catch (DuplicateKeyException e) {
            return;
        }
        paperMapper.update(null, Wrappers.<Paper>lambdaUpdate()
                .eq(Paper::getId, paperId).setSql("question_total = COALESCE(question_total, 0) + 1"));
    }

    public void saveExamDate(Integer cateId, LocalDate examDate) {
        if (cateMapper.selectById(cateId) == null) {
            throw badRequest("科目不存在");
        }
        cateMapper.update(null, Wrappers.<PaperCate>lambdaUpdate()
                .eq(PaperCate::getId, cateId).set(PaperCate::getExamDate, examDate));
    }

    public void savePaperType(Integer paperId, Integer paperType) {
        if (paperMapper.selectById(paperId) == null) {
            throw badRequest("试卷不存在");
        }
        paperMapper.update(null, Wrappers.<Paper>lambdaUpdate()
                .eq(Paper::getId, paperId).set(Paper::getPaperType, paperType));
    }

    private Question requireQuestion(Integer id) {
        Question q = questionMapper.selectById(id);
        if (q == null) {
            throw badRequest("题目不存在");
        }
        return q;
    }
}
