package cn.fangcai.blog.core.model.entity;

import cn.fangcai.blog.core.model.entity.base.BaseEntity;
import com.baomidou.mybatisplus.annotation.FieldFill;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

/** AI 阅卷建议与审核 */
@Getter
@Setter
@TableName("ai_grading")
public class AiGrading extends BaseEntity {

    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    /** 论文ID */
    private Integer thesisId;

    /** 对应的论文提交次数 */
    private Integer revision;

    /** 使用的模型 */
    private String modelName;

    /** 使用的 Prompt */
    private String promptName;

    /** AI 建议得分 */
    private Integer suggestedScore;

    /** AI 建议评语 */
    private String suggestedComment;

    /** 状态：0-待审核 1-已通过 2-已驳回 3-已失效 */
    private Integer status;

    /** 审核后得分 */
    private Integer finalScore;

    /** 审核后评语 */
    private String finalComment;

    /** 审核备注 */
    private String auditNote;

    /** 发起人ID */
    private Integer creatorId;

    /** 审核人ID */
    private Integer auditorId;

    /** 生成时间 */
    private LocalDateTime generateTime;

    /** 审核时间 */
    private LocalDateTime auditTime;

    /** 数据来源编码 */
    @TableField(value = "data_source", fill = FieldFill.INSERT)
    private String dataSource;
}
