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
                         LocalDateTime startTime, LocalDateTime lastActiveTime, LocalDateTime finishTime) {
    }

    /**
     * @param result        0-错误 1-正确 2-不判分
     * @param correctAnswer 选择题为选项字母，问答题为参考答案
     */
    public record Answer(Integer questionId, String userAnswer, String correctAnswer, String analysis,
                         int result, LocalDateTime answerTime) {
    }

    /**
     * 正确答案和解析只出现在已作答题目的 answer 中。
     *
     * @param available 题目当前是否仍可作答
     */
    public record Item(Integer questionId, String name, String intro, int questionType, List<String> options,
                       boolean available, Answer answer) {
    }

    public record Detail(Record record, List<Item> items) {
    }

    public record Answered(Record record, Answer answer) {
    }

    /** 没有可练习的题目时 detail 为空 */
    public record Daily(LocalDate date, Integer cateId, int streakDays, Detail detail) {
    }

    public record ErrorItem(Integer questionId, String name, String intro, int questionType, List<String> options,
                            String correctAnswer, String analysis, String lastAnswer, int wrongCount,
                            LocalDateTime lastWrongTime, boolean mastered, Integer cateId, String cateName,
                            Integer paperId, String paperName) {
    }

    public record Stats(int recordCount, int answeredCount, int correctCount, int wrongCount,
                        int pendingErrors, int masteredErrors) {
    }

    /** @param nextQuestionId 继续刷题时打开的第一道未作答题目，可能为空 */
    public record Active(Integer paperId, Integer recordId, int answeredCount, int totalCount, Integer nextQuestionId) {
    }
}
