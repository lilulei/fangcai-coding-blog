package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.uitls.ChoiceGrader;

import java.time.temporal.ChronoUnit;

import java.time.LocalDate;

import cn.fangcai.blog.consts.ExamSubjects;
import cn.fangcai.blog.consts.StatusEnum;
import cn.fangcai.blog.core.mapper.BootcampMapper;
import cn.fangcai.blog.core.mapper.BootcampUserMapper;
import cn.fangcai.blog.core.mapper.PaperCateMapper;
import cn.fangcai.blog.core.mapper.PaperMapper;
import cn.fangcai.blog.core.mapper.PaperQuestionMapper;
import cn.fangcai.blog.core.mapper.QuestionMapper;
import cn.fangcai.blog.core.model.dto.PaperDto;
import cn.fangcai.blog.core.model.dto.QuestionDto;
import cn.fangcai.blog.core.model.entity.Bootcamp;
import cn.fangcai.blog.core.model.entity.BootcampUser;
import cn.fangcai.blog.core.model.entity.Paper;
import cn.fangcai.blog.core.model.entity.PaperCate;
import cn.fangcai.blog.core.model.entity.PaperQuestion;
import cn.fangcai.blog.core.model.entity.Question;
import cn.fangcai.blog.core.model.req.paper.QuestionPageReq;
import cn.fangcai.blog.core.model.req.paper.QuestionUptReq;
import cn.fangcai.blog.core.model.res.paper.PaperCateRes;
import cn.fangcai.blog.core.model.res.paper.PaperDetailRes;
import cn.fangcai.blog.core.model.res.paper.PaperListRes;
import cn.fangcai.blog.core.model.res.paper.QuestionRes;
import cn.fangcai.blog.core.service.IPaperService;
import cn.fangcai.blog.mapstruct.PaperConverter;
import cn.fangcai.common.model.dto.FcPageRes;
import cn.hutool.core.collection.CollUtil;
import cn.hutool.core.util.StrUtil;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.conditions.update.LambdaUpdateWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.function.Function;
import java.util.stream.Collectors;

/**
 * <p>
 * 试卷表 服务实现类
 * </p>
 *
 * @author MouFangCai
 * @since 2025-03-08
 */
@Service
public class PaperServiceImpl implements IPaperService {

    @Autowired
    private PaperMapper paperMapper;
    @Autowired
    private QuestionMapper questionMapper;
    @Autowired
    private MediaRefService mediaRefs;
    @Autowired
    private PaperCateMapper paperCateMapper;
    @Autowired
    private PaperQuestionMapper paperQuestionMapper;
    @Autowired
    private BootcampMapper bootcampMapper;
    @Autowired
    private BootcampUserMapper bootcampUserMapper;


    @Override
    public List<PaperCateRes> listAllCate() {
        List<PaperCate> paperCates = paperCateMapper.selectList(new LambdaQueryWrapper<PaperCate>()
                .select(PaperCate::getId, PaperCate::getName, PaperCate::getOrderNum, PaperCate::getExamDate)
                .orderByAsc(PaperCate::getOrderNum));
        List<PaperCateRes> result = PaperConverter.INSTANCE.toPaperCateResList(paperCates);
        LocalDate today = BootcampSupport.today();
        for (PaperCateRes cate : result) {
            if (cate.getExamDate() != null) {
                cate.setExamDaysLeft(ChronoUnit.DAYS.between(today, cate.getExamDate()));
            }
        }
        return result;
    }

    @Override
    public List<PaperCateRes> listPublicCate(Integer userId) {
        Set<String> bound = boundOfficialSubjects(userId);
        if (bound.isEmpty()) {
            return List.of();
        }
        return listAllCate().stream().filter(cate -> bound.contains(cate.getName())).toList();
    }

    @Override
    public List<PaperListRes> listPaperByCate(Integer cateId, StatusEnum status) {
        return listPaperByCate(cateId, status, null);
    }

    @Override
    public List<PaperListRes> listPublicPaperByCate(Integer cateId, Integer userId) {
        return listPaperByCate(cateId, StatusEnum.PUBLISHED, boundOfficialSubjects(userId));
    }

    private List<PaperListRes> listPaperByCate(Integer cateId, StatusEnum status, Set<String> allowedNames) {
        if (allowedNames != null && allowedNames.isEmpty()) {
            return new ArrayList<>();
        }
        List<Paper> papers = paperMapper.selectList(new LambdaQueryWrapper<Paper>()
                .eq(status != null, Paper::getStatus, status != null ? status.getCode() : null)
                .eq(cateId != null, Paper::getPaperCateId, cateId)
                .orderByAsc(Paper::getOrderNum)
        );
        List<PaperCate> paperCateList = paperCateMapper.selectList(new LambdaQueryWrapper<PaperCate>()
                .select(PaperCate::getId, PaperCate::getName, PaperCate::getOrderNum)
                .eq(cateId != null, PaperCate::getId, cateId)
                .in(allowedNames != null, PaperCate::getName, allowedNames)
                .orderByAsc(PaperCate::getOrderNum));
        if (paperCateList.isEmpty()) {
            return new ArrayList<>();
        }

        // 没有试卷的科目也返回，方便按已绑定训练营筛选。每个科目内的试卷按顺序号排列
        Map<Integer, List<PaperDto>> cateIdAndPaperMap = papers.stream()
                .collect(Collectors.groupingBy(Paper::getPaperCateId,
                        Collectors.collectingAndThen(Collectors.toList(),
                                list -> list.stream()
                                        .map(PaperConverter.INSTANCE::toPaperDto)
                                        .sorted(Comparator.comparing(PaperDto::getOrderNum))
                                        .collect(Collectors.toList())
                        )));
        return paperCateList.stream()
                .map(cate -> {
                    List<PaperDto> paperDtoList = cateIdAndPaperMap.getOrDefault(cate.getId(), List.of());

                    PaperListRes paperListRes = new PaperListRes();
                    paperListRes.setCateId(cate.getId());
                    paperListRes.setCateName(cate.getName());
                    paperListRes.setPaperList(paperDtoList);
                    return paperListRes;
                }).collect(Collectors.toList());
    }

    /** 当前用户已绑定、且科目属于五个正式训练营的名称 */
    private Set<String> boundOfficialSubjects(Integer userId) {
        if (userId == null) {
            return Set.of();
        }
        List<Integer> campIds = bootcampUserMapper.selectList(new LambdaQueryWrapper<BootcampUser>()
                        .select(BootcampUser::getBootcampId)
                        .eq(BootcampUser::getUserId, userId))
                .stream().map(BootcampUser::getBootcampId).toList();
        if (campIds.isEmpty()) {
            return Set.of();
        }
        Set<String> subjects = new HashSet<>();
        bootcampMapper.selectList(new LambdaQueryWrapper<Bootcamp>()
                        .select(Bootcamp::getId, Bootcamp::getTitle, Bootcamp::getSubjectTag, Bootcamp::getStatus)
                        .in(Bootcamp::getId, campIds)
                        .eq(Bootcamp::getStatus, StatusEnum.PUBLISHED.getCode()))
                .forEach(camp -> {
                    if (ExamSubjects.ALL.contains(camp.getSubjectTag())) {
                        subjects.add(camp.getSubjectTag());
                    } else if (ExamSubjects.ALL.contains(camp.getTitle())) {
                        subjects.add(camp.getTitle());
                    }
                });
        return subjects;
    }


    @Override
    public PaperDetailRes getPaperDetail(Integer id, StatusEnum status) {
        Paper paper = paperMapper.selectOne(new LambdaQueryWrapper<Paper>()
                .eq(Paper::getId, id)
                .eq(status != null, Paper::getStatus, status != null ? status.getCode() : null));
        if (paper == null) {
            return null;
        }
        List<PaperQuestion> paperQuestionList = paperQuestionMapper.selectList(new LambdaQueryWrapper<PaperQuestion>()
                .select(PaperQuestion::getQuestionId, PaperQuestion::getQuestionAlias, PaperQuestion::getOrderNum)
                .eq(PaperQuestion::getPaperId, id)
                .orderByAsc(PaperQuestion::getOrderNum)
        );
        PaperDetailRes result = PaperConverter.INSTANCE.toPaperRes(paper);
        List<QuestionDto> questionDtoList = new ArrayList<>();
        result.setQuestionList(questionDtoList);
        if (CollUtil.isEmpty(paperQuestionList)) {
            return result;
        }

        List<Integer> questionIdList = paperQuestionList.stream()
                .map(PaperQuestion::getQuestionId).collect(Collectors.toList());

        Map<Integer, Question> questionIdMap = questionMapper.selectList(new LambdaQueryWrapper<Question>()
                        .select(Question::getId, Question::getName, Question::getReadCt, Question::getQuestionType)
                        .in(Question::getId, questionIdList))
                .stream()
                .collect(Collectors.toMap(Question::getId, Function.identity()));
        for (PaperQuestion paperQuestion : paperQuestionList) {
            Question question = questionIdMap.get(paperQuestion.getQuestionId());
            if (question == null) {
                continue;
            }
            // 题目别名优先于题目名称
            String nameAlias = StrUtil.blankToDefault(paperQuestion.getQuestionAlias(), question.getName());
            QuestionDto questionDto = new QuestionDto();
            questionDto.setId(paperQuestion.getQuestionId());
            questionDto.setName(question.getName());
            questionDto.setNameAlias(nameAlias);
            questionDto.setReadCt(question.getReadCt());
            questionDto.setQuestionType(question.getQuestionType());
            questionDtoList.add(questionDto);
        }
        return result;
    }


    @Override
    public QuestionRes getQuestion(Integer questionId) {
        Question question = questionMapper.selectOne(new LambdaQueryWrapper<Question>()
                .select(Question::getId, Question::getName, Question::getIntro, Question::getReadCt,
                        Question::getQuestionType, Question::getChoiceOptions, Question::getKnowledgePoint)
                .eq(Question::getId, questionId));
        return PracticeAdminService.withChoice(question, false);
    }

    @Override
    public QuestionRes getQuestionAnswer(Integer questionId) {
        Question question = questionMapper.selectOne(new LambdaQueryWrapper<Question>()
                .select(Question::getId, Question::getName, Question::getAnswer, Question::getReadCt)
                .eq(Question::getId, questionId));
        return PaperConverter.INSTANCE.toQuestionRes(question);
    }

    @Override
    public QuestionRes getQuestionAnalysis(Integer questionId) {
        Question question = questionMapper.selectOne(new LambdaQueryWrapper<Question>()
                .select(Question::getId, Question::getName, Question::getAnalysis, Question::getReadCt,
                        Question::getQuestionType)
                .eq(Question::getId, questionId));
        if (question != null && ChoiceGrader.isChoice(question.getQuestionType())) {
            // 选择题的解析在作答后由刷题接口返回
            question.setAnalysis(null);
        }
        return PaperConverter.INSTANCE.toQuestionRes(question);
    }

    @Override
    public void incrPaperReadCt(Integer id) {
        paperMapper.update(new LambdaUpdateWrapper<Paper>()
                .setSql("read_ct = read_ct + 1")
                .eq(Paper::getId, id));
    }

    @Override
    public void incrQuestionReadCt(Integer questionId) {
        questionMapper.update(new LambdaUpdateWrapper<Question>()
                .setSql("read_ct = read_ct + 1")
                .eq(Question::getId, questionId));

    }

    @Override
    public FcPageRes<QuestionRes> pageQuestion(QuestionPageReq pageReq) {
        Page<Question> selectPage = questionMapper.selectPage(new Page<>(pageReq.getPage(), pageReq.getPageSize()),
                new LambdaQueryWrapper<Question>()
                        .like(StrUtil.isNotBlank(pageReq.getName()), Question::getName, pageReq.getName())
                        .eq(!cn.fangcai.blog.consts.ExamSubjects.filter(pageReq.getExamSubject()).isEmpty(),
                                Question::getExamSubject, cn.fangcai.blog.consts.ExamSubjects.filter(pageReq.getExamSubject()))
                        .orderByDesc(Question::getId));
        List<QuestionRes> questionResList = selectPage.getRecords().stream()
                .map(q -> PracticeAdminService.withChoice(q, true)).collect(Collectors.toList());
        return new FcPageRes<QuestionRes>(pageReq)
                .total(selectPage.getTotal())
                .records(questionResList);
    }

    @Override
    public Boolean uptQuestionName(QuestionUptReq uptReq) {
        boolean ok = questionMapper.update(new LambdaUpdateWrapper<Question>()
                .set(Question::getName, uptReq.getName())
                .eq(Question::getId, uptReq.getId())) > 0;
        if (ok) {
            mediaRefs.syncQuestion(questionMapper.selectById(uptReq.getId()));
        }
        return ok;
    }

    @Override
    public Boolean uptQuestionIntro(QuestionUptReq uptReq) {
        boolean ok = questionMapper.update(new LambdaUpdateWrapper<Question>()
                .set(Question::getIntro, uptReq.getIntro())
                .eq(Question::getId, uptReq.getId())) > 0;
        if (ok) {
            mediaRefs.syncQuestion(questionMapper.selectById(uptReq.getId()));
        }
        return ok;
    }

    @Override
    public Boolean uptQuestionAnswer(QuestionUptReq uptReq) {
        boolean ok = questionMapper.update(new LambdaUpdateWrapper<Question>()
                .set(Question::getAnswer, uptReq.getAnswer())
                .eq(Question::getId, uptReq.getId())) > 0;
        if (ok) {
            mediaRefs.syncQuestion(questionMapper.selectById(uptReq.getId()));
        }
        return ok;
    }

    @Override
    public Boolean uptQuestionAnalysis(QuestionUptReq uptReq) {
        boolean ok = questionMapper.update(new LambdaUpdateWrapper<Question>()
                .set(Question::getAnalysis, uptReq.getAnalysis())
                .eq(Question::getId, uptReq.getId())) > 0;
        if (ok) {
            mediaRefs.syncQuestion(questionMapper.selectById(uptReq.getId()));
        }
        return ok;
    }

    @Override
    public Integer addQuestion(QuestionUptReq addReq) {
        Question question = PaperConverter.INSTANCE.toQuestion(addReq);
        questionMapper.insert(question);
        mediaRefs.syncQuestion(questionMapper.selectById(question.getId()));
        return question.getId();
    }

    @Override
    public Boolean delQuestion(Integer id) {
        boolean ok = questionMapper.deleteById(id) > 0;
        if (ok) {
            mediaRefs.clearOwner(MediaRefService.OWNER_QUESTION, id);
        }
        return ok;
    }
}
