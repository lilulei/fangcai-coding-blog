package cn.fangcai.blog.core.model.res.studio;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

/**
 * 论文与 AI 的响应对象。模型密钥只以“是否已配置”的布尔值体现。
 */
public final class StudioRes {

    private StudioRes() {
    }

    public record Option(Integer id, String title) {
    }

    // ---------- 论文 ----------

    public record Project(Integer id, String name, String roleName, String period, String summary,
                          long thesisCount, LocalDateTime editTime) {
    }

    public record ThesisStats(long drafts, long submitted, long reviewed, Integer avgScore, Integer bestScore) {
    }

    /** @param score 仅已批阅时返回 */
    public record ThesisItem(Integer id, String title, String projectName, int wordCount, int status, Integer score,
                             String reviewComment, LocalDateTime editTime, LocalDateTime submitTime,
                             LocalDateTime reviewTime) {
    }

    /** 草稿或重新提交后，这里是上一次的批阅结果 */
    public record Review(int score, String comment, LocalDateTime time) {
    }

    public record ThesisDetail(Integer id, String title, String summary, String content, int wordCount, int status,
                               int revision, Project project, Review review, LocalDateTime editTime,
                               LocalDateTime submitTime) {
    }

    public record AdminThesis(Integer id, String title, String author, int wordCount, int status, int revision,
                              Integer score, boolean gradingPending, LocalDateTime submitTime,
                              LocalDateTime reviewTime) {
    }

    public record AdminThesisDetail(String author, String reviewer, ThesisDetail thesis) {
    }

    // ---------- AI 对话 ----------

    public record Skill(Integer id, String title, String description, String placeholder, Integer modelId,
                        int accessLevel, boolean needContext, String exampleQuery, String entryHint,
                        String contextKind, boolean available) {
    }

    /** @param pointsCost 每轮对话扣减的积分 */
    public record ChatModel(Integer id, String title, int pointsCost) {
    }

    /**
     * @param ready   已配置密钥且至少有一个可用模型
     * @param balance 当前可用积分
     * @param minCost 各模型中最低的每轮积分，没有模型时为 0
     */
    public record AiStatus(boolean configured, boolean ready, List<ChatModel> models, List<Skill> skills,
                           int dailyLimit, long usedToday, int balance, int minCost, int maxCost, boolean vip) {
    }

    /** @param courseId 当前关联的教程，未关联时为 null */
    public record ColumnSetting(Integer courseId, List<Option> courses) {
    }

    public record Chat(Integer id, String title, LocalDateTime lastTime) {
    }

    public record ChatMessage(Integer id, String role, String content, LocalDateTime time, Integer thinkSeconds) {
    }

    /** @param template 本次套用的模板编码；未套用或只是读取对话时为 null
     *  @param templateName 本次套用的模板名称，供面板显示 */
    public record ChatDetail(Integer id, String title, Integer skillId, Integer modelId, List<ChatMessage> messages,
                             String template, String templateName, String contextPayload) {
    }

    // ---------- AI 管理 ----------

    /** 只返回是否已配置，不返回密钥和地址本身 */
    public record AiAdminStatus(boolean keyConfigured, boolean urlConfigured, boolean urlValid, boolean ready,
                                long publishedModels, int dailyLimit) {
    }

    public record AdminModel(Integer id, String title, String modelCode, String description, BigDecimal temperature,
                             int maxTokens, int status, int orderNum, LocalDateTime updateTime, int pointsCost) {
    }

    public record AdminPrompt(Integer id, String title, String scene, String description, String content,
                              long skillCount, int status, int orderNum, LocalDateTime updateTime) {
    }

    public record AdminReplyTemplate(Integer id, String title, String code, String description, String content,
                                     int status, int orderNum, LocalDateTime updateTime) {
    }

    public record AdminReplyTrigger(Integer id, String title, Integer templateId, String templateName, String matchMode,
                                    String ruleText, String description, int status, int orderNum,
                                    LocalDateTime updateTime) {
    }

    public record AdminSkill(Integer id, String title, String description, Integer promptId, String promptName,
                             Integer modelId, String modelName, String placeholder, boolean available,
                             int status, int orderNum, LocalDateTime updateTime) {
    }

    public record SkillOptions(List<Option> prompts, List<Option> models) {
    }

    public record GradingOptions(boolean configured, List<Option> theses, List<Option> models, List<Option> prompts) {
    }

    public record Grading(Integer id, Integer thesisId, String thesisTitle, String author, String modelName,
                          String promptName, int suggestedScore, String suggestedComment, int status,
                          Integer finalScore, String finalComment, String auditNote, String auditor,
                          LocalDateTime generateTime, LocalDateTime auditTime) {
    }

    /** @param thesis 稿件已被撤回、删除或重新提交时为 null */
    public record GradingDetail(Grading grading, ThesisDetail thesis) {
    }
}
