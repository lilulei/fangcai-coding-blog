package cn.fangcai.blog.core.model.req.paper;

import jakarta.validation.constraints.*;
import lombok.Data;

import java.time.LocalDate;
import java.util.List;

/**
 * 刷题模块的请求对象。用户身份取自登录态，对错由服务端判定，请求中不接受这两项。
 */
public final class PracticeReq {

    private PracticeReq() {
    }

    @Data
    public static class Answer {
        /** 已有的刷题记录；试卷练习首次作答时为空，改传 paperId */
        private Integer recordId;
        private Integer paperId;
        @NotNull(message = "题目不能为空")
        private Integer questionId;
        @NotBlank(message = "答案不能为空")
        @Size(max = 5000, message = "答案不能超过 5000 字")
        private String answer;
        /** 首次作答时记录练习/考试模式：0-练习 1-考试 */
        @Min(value = 0, message = "作答模式无效")
        @Max(value = 1, message = "作答模式无效")
        private Integer examMode;
    }

    @Data
    public static class Retry {
        private Integer cateId;
        /** 只重练这一道错题 */
        private Integer questionId;
    }

    @Data
    public static class ChoiceSave {
        @NotNull(message = "题目不能为空")
        private Integer id;
        @NotNull(message = "请选择题型")
        @Min(value = 0, message = "题型无效")
        @Max(value = 2, message = "题型无效")
        private Integer questionType;
        @Size(max = 8, message = "选项不能超过 8 个")
        private List<String> options;
        @Size(max = 64, message = "答案格式无效")
        private String choiceAnswer;
        /** 可选：把题目加入该试卷 */
        private Integer paperId;
    }

    /** 一次保存题目名称、问题、答案、解析，以及题型和选项 */
    @Data
    public static class QuestionFullSave {
        private Integer id;
        @NotBlank(message = "题目名不能为空")
        @Size(max = 128, message = "题目名不能超过 128 字")
        private String name;
        @Size(max = 20000, message = "问题不能超过 20000 字")
        private String intro;
        @Size(max = 20000, message = "答案不能超过 20000 字")
        private String answer;
        @Size(max = 20000, message = "解析不能超过 20000 字")
        private String analysis;
        @NotNull(message = "请选择题型")
        @Min(value = 0, message = "题型无效")
        @Max(value = 2, message = "题型无效")
        private Integer questionType;
        @Size(max = 8, message = "选项不能超过 8 个")
        private List<String> options;
        @Size(max = 64, message = "答案格式无效")
        private String choiceAnswer;
        /** 可选：把题目加入该试卷 */
        private Integer paperId;
        @Size(max = 32, message = "考试科目不能超过 32 字")
        private String examSubject;
    }

    @Data
    public static class ExamDate {
        /** 为空表示清除考试日期 */
        private LocalDate examDate;
    }

    @Data
    public static class PaperType {
        @NotNull(message = "请选择试卷类型")
        @Min(value = 1, message = "试卷类型无效")
        @Max(value = 4, message = "试卷类型无效")
        private Integer paperType;
    }
}
