package cn.fangcai.blog.core.model.req.studio;

import cn.fangcai.common.model.dto.PageReq;
import jakarta.validation.constraints.*;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.math.BigDecimal;

/**
 * 论文与 AI 的请求对象。用户身份一律取自登录态；模型密钥和接口地址不接受任何请求传入。
 */
public final class StudioReq {

    private StudioReq() {
    }

    @Data
    public static class ProjectSave {
        private Integer id;
        @NotBlank(message = "项目名称不能为空")
        @Size(max = 100, message = "项目名称不能超过 100 字")
        private String name;
        @Size(max = 64, message = "担任角色不能超过 64 字")
        private String roleName;
        @Size(max = 64, message = "项目周期不能超过 64 字")
        private String period;
        @Size(max = 65000, message = "项目背景不能超过 65000 字")
        private String summary;
    }

    @Data
    public static class ThesisSave {
        private Integer id;
        private Integer projectId;
        @NotBlank(message = "论文题目不能为空")
        @Size(max = 128, message = "论文题目不能超过 128 字")
        private String title;
        @Size(max = 1000, message = "摘要不能超过 1000 字")
        private String summary;
        @Size(max = 20000, message = "正文不能超过 20000 字")
        private String content;
    }

    @Data
    @EqualsAndHashCode(callSuper = true)
    public static class AdminPage extends PageReq {
        @Size(max = 128, message = "关键词过长")
        private String keyword;
        private Integer status;
        /** Prompt 场景筛选 */
        private String scene;
    }

    @Data
    public static class Review {
        @NotNull(message = "缺少论文")
        private Integer id;
        /** 批阅人看到的提交次数，防止把结果写到重新提交后的稿件上 */
        @NotNull(message = "缺少稿件版本")
        private Integer revision;
        @NotNull(message = "请填写得分")
        @Min(value = 0, message = "得分不能低于 0")
        @Max(value = 100, message = "得分不能高于 100")
        private Integer score;
        @NotBlank(message = "请填写批阅意见")
        @Size(max = 3000, message = "批阅意见不能超过 3000 字")
        private String comment;
    }

    @Data
    public static class ChatSend {
        /** 为空时新建对话 */
        private Integer chatId;
        private Integer skillId;
        private Integer modelId;
        @NotBlank(message = "请输入内容")
        @Size(max = 5000, message = "单条消息不能超过 5000 字")
        private String content;
        /** 练习记录。与 questionId 同时传入时，服务端把当前题目作为上下文 */
        private Integer recordId;
        /** 尚无练习记录时，用已发布试卷和题目生成上下文，不附带答案 */
        private Integer paperId;
        private Integer questionId;
        /** 学习智能体：当前文章 */
        private Integer articleId;
        /** 学习智能体：当前知识卡片 */
        private Integer learnCardId;
        /** 项目素材智能体：当前项目 */
        private Integer projectId;
        /** 论文写作 / 论文批注：当前论文 */
        private Integer thesisId;
    }

    @Data
    public abstract static class ConfigSave {
        private Integer id;
        @NotBlank(message = "名称不能为空")
        @Size(max = 64, message = "名称不能超过 64 字")
        private String title;
        @Size(max = 200, message = "说明不能超过 200 字")
        private String description;
        @NotNull(message = "顺序号不能为空")
        @Min(value = 0, message = "顺序号不能为负数")
        @Max(value = 99999, message = "顺序号不能超过 99999")
        private Integer orderNum;
    }

    @Data
    @EqualsAndHashCode(callSuper = true)
    public static class ModelSave extends ConfigSave {
        @NotBlank(message = "模型标识不能为空")
        @Pattern(regexp = "[A-Za-z0-9][A-Za-z0-9._:/@\\-]{0,127}", message = "模型标识只能包含字母、数字和 . _ : / @ -")
        private String modelCode;
        @NotNull(message = "请填写温度")
        @DecimalMin(value = "0", message = "温度不能低于 0")
        @DecimalMax(value = "2", message = "温度不能高于 2")
        @Digits(integer = 1, fraction = 2, message = "温度最多两位小数")
        private BigDecimal temperature;
        @NotNull(message = "请填写最大输出长度")
        @Min(value = 64, message = "最大输出长度不能低于 64")
        @Max(value = 8192, message = "最大输出长度不能高于 8192")
        private Integer maxTokens;
        /** 每轮对话扣减的积分；不传时新建为 1，编辑时保持原值 */
        @Min(value = 0, message = "每轮积分不能为负数")
        @Max(value = 1000, message = "每轮积分不能高于 1000")
        private Integer pointsCost;
    }

    @Data
    @EqualsAndHashCode(callSuper = true)
    public static class PromptSave extends ConfigSave {
        @NotBlank(message = "请选择使用场景")
        @Pattern(regexp = "chat|grading", message = "使用场景无效")
        private String scene;
        @NotBlank(message = "提示词不能为空")
        @Size(max = 4000, message = "提示词不能超过 4000 字")
        private String content;
    }

    @Data
    @EqualsAndHashCode(callSuper = true)
    public static class ReplyTemplateSave extends ConfigSave {
        @NotBlank(message = "模板编码不能为空")
        @Size(max = 32, message = "模板编码不能超过 32 字")
        private String code;
        @NotBlank(message = "模板内容不能为空")
        @Size(max = 4000, message = "模板内容不能超过 4000 字")
        private String content;
    }

    @Data
    @EqualsAndHashCode(callSuper = true)
    public static class ReplyTriggerSave extends ConfigSave {
        @NotNull(message = "请选择回复模板")
        private Integer templateId;
        @NotBlank(message = "请选择匹配方式")
        @Pattern(regexp = "keyword|explain_current", message = "匹配方式无效")
        private String matchMode;
        @NotBlank(message = "触发规则不能为空")
        @Size(max = 2000, message = "触发规则不能超过 2000 字")
        private String ruleText;
    }

    @Data
    @EqualsAndHashCode(callSuper = true)
    public static class SkillSave extends ConfigSave {
        @NotNull(message = "请选择 Prompt 模板")
        private Integer promptId;
        private Integer modelId;
        @Size(max = 200, message = "输入提示不能超过 200 字")
        private String placeholder;
    }

    @Data
    public static class GradingGenerate {
        @NotNull(message = "请选择论文")
        private Integer thesisId;
        private Integer modelId;
        private Integer promptId;
    }

    @Data
    public static class GradingApprove {
        @NotNull(message = "缺少阅卷建议")
        private Integer id;
        @NotNull(message = "请填写得分")
        @Min(value = 0, message = "得分不能低于 0")
        @Max(value = 100, message = "得分不能高于 100")
        private Integer score;
        @NotBlank(message = "请填写评语")
        @Size(max = 3000, message = "评语不能超过 3000 字")
        private String comment;
        @Size(max = 500, message = "审核备注不能超过 500 字")
        private String note;
    }

    @Data
    public static class GradingReject {
        @NotNull(message = "缺少阅卷建议")
        private Integer id;
        @NotBlank(message = "请填写驳回原因")
        @Size(max = 500, message = "驳回原因不能超过 500 字")
        private String note;
    }

    @Data
    public static class ColumnSave {
        /** 为空表示取消关联 */
        private Integer courseId;
    }
}
