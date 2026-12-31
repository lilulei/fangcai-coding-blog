package cn.fangcai.blog.core.model.req.bootcamp;

import cn.fangcai.common.model.dto.PageReq;
import jakarta.validation.constraints.*;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDate;
import java.util.List;

/**
 * 训练营模块的请求对象。用户身份一律取自登录态，请求中不接受 userId。
 */
public final class BootcampReq {

    private BootcampReq() {
    }

    @Data
    public static class BootcampSave {
        private Integer id;
        @NotBlank(message = "训练营名称不能为空")
        @Size(max = 128, message = "训练营名称不能超过 128 字")
        private String title;
        @Size(max = 500, message = "简介不能超过 500 字")
        private String summary;
        @Size(max = 255, message = "主图地址不能超过 255 个字符")
        private String picture;
        private Integer courseId;
        @Size(max = 64, message = "考试名称不能超过 64 字")
        private String examName;
        private LocalDate examDate;
        @NotNull(message = "每日卡片数不能为空")
        @Min(value = 1, message = "每日卡片数至少为 1")
        @Max(value = 50, message = "每日卡片数不能超过 50")
        private Integer dailyCardCount;
        @NotNull(message = "顺序号不能为空")
        @Min(value = 0, message = "顺序号不能为负数")
        @Max(value = 99999, message = "顺序号不能超过 99999")
        private Integer orderNum;
        @Size(max = 32, message = "科目不能超过 32 字")
        private String subjectTag;
    }

    @Data
    public static class LearnCardSave {
        private Integer id;
        @NotNull(message = "请选择所属训练营")
        private Integer bootcampId;
        private Integer articleId;
        /** 关联的教程文章，按列表顺序显示。空列表表示不关联。卡片阅读内容来自这些文章。 */
        private List<Integer> articleIds;
        @NotBlank(message = "卡片标题不能为空")
        @Size(max = 128, message = "卡片标题不能超过 128 字")
        private String title;
        @Size(max = 300, message = "摘要不能超过 300 字")
        private String summary;
        /** 后台不再维护卡片正文。保留字段只为兼容旧请求，保存时忽略。 */
        private String content;
        @NotNull(message = "顺序号不能为空")
        @Min(value = 0, message = "顺序号不能为负数")
        @Max(value = 99999, message = "顺序号不能超过 99999")
        private Integer orderNum;
        @Size(max = 32, message = "分类不能超过 32 字")
        private String category;
        private LocalDate planDate;
        @Min(value = 1, message = "预计时长至少为 1 分钟")
        @Max(value = 600, message = "预计时长不能超过 600 分钟")
        private Integer estMinutes;
        /** 配套 Anki 卡片，正反面同时为空表示不配置 */
        @Size(max = 500, message = "Anki 问题不能超过 500 字")
        private String ankiFront;
        @Size(max = 5000, message = "Anki 答案不能超过 5000 字")
        private String ankiBack;
        @Size(max = 32, message = "考试科目不能超过 32 字")
        private String examSubject;
    }

    @Data
    @EqualsAndHashCode(callSuper = true)
    public static class AdminPage extends PageReq {
        private Integer bootcampId;
        @Size(max = 128, message = "关键词过长")
        private String keyword;
        private Integer status;
    }

    @Data
    public static class Punch {
        @Size(max = 200, message = "打卡心得不能超过 200 字")
        private String note;
    }

    @Data
    public static class AnkiReview {
        @NotNull(message = "Anki 卡片不能为空")
        private Integer ankiCardId;
        /** 1-忘记 2-困难 3-记得 4-简单 */
        @NotNull(message = "请选择复习评分")
        @Min(value = 1, message = "复习评分无效")
        @Max(value = 4, message = "复习评分无效")
        private Integer rating;
    }

    @Data
    public static class StudyTime {
        @NotNull(message = "缺少学习时长")
        @Min(value = 1, message = "学习时长无效")
        @Max(value = 60, message = "单次上报不能超过 60 秒")
        private Integer seconds;
    }
}
