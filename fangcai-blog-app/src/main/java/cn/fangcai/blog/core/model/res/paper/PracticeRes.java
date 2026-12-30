package cn.fangcai.blog.core.model.res.paper;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

/**
 * 刷题模块的响应对象。
 */
public final class PracticeRes {

    private PracticeRes() {
    }

    /**
     * @param mode   1-试卷练习 2-每日一练 3-错题重练
     * @param status 0-进行中 1-已完成
     */
    public record Record(Integer id, int mode, Integer paperId, Integer cateId, String cateName, String title,
                         int totalCount, int answeredCount, int correctCount, int wrongCount, int status,
                         LocalDateTime startTime, LocalDateTime lastActiveTime, LocalDateTime finishTime,
                         int examMode, Integer durationSeconds) {
    }

    /**
     * @param result        0-错误 1-正确 2-不判分 3-已保存，交卷后才公布对错
     * @param correctAnswer 选择题为选项字母，问答题为参考答案。考试未交卷时为空
     */
    public record Answer(Integer questionId, String userAnswer, String correctAnswer, String analysis,
                         int result, LocalDateTime answerTime) {
    }

    /**
     * 正确答案和解析只出现在已公布的 answer 中。
     *
     * @param available 题目当前是否仍可作答
     */
    public record Item(Integer questionId, String name, String intro, int questionType, List<String> options,
                       boolean available, Answer answer, String knowledgePoint) {
    }

    /** 交卷后的 AI 分析。未配置模型时接口直接报错，不会返回空内容 */
    public record AiNote(String content) {
    }

    public record Detail(Record record, List<Item> items) {
    }

    public record Answered(Record record, Answer answer) {
    }

    /** 没有可练习的题目时 detail 为空 */
    public record Daily(LocalDate date, Integer cateId, int streakDays, Detail detail) {
    }

    /**
     * @param status preparing / pending / doing / done
     */
    public record DailyHistory(LocalDate date, String title, String status, Integer firstAccuracy,
                               LocalDateTime finishTime, Integer recordId, Integer totalCount) {
    }

    public record DailyOverview(LocalDate date, String weekday, String status, Integer cateId,
                                int balance, int punchDays, Integer avgAccuracy, int streakDays,
                                List<DailyHistory> history) {
    }

    public record ErrorItem(Integer questionId, String name, String intro, int questionType, List<String> options,
                            String correctAnswer, String analysis, String lastAnswer, int wrongCount,
                            LocalDateTime lastWrongTime, boolean mastered, Integer cateId, String cateName,
                            Integer paperId, String paperName, int correctCount, int importance) {
    }

    public record Stats(int recordCount, int answeredCount, int correctCount, int wrongCount,
                        int pendingErrors, int masteredErrors) {
    }

    /** @param nextQuestionId 继续刷题时打开的第一道未作答题目，可能为空 */
    public record Active(Integer paperId, Integer recordId, int answeredCount, int totalCount, Integer nextQuestionId) {
    }
}
