package cn.fangcai.blog.core.model.entity;

import cn.fangcai.blog.core.model.entity.base.BaseEntityWithDel;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

/** 论文 */
@Getter
@Setter
@TableName("thesis")
public class Thesis extends BaseEntityWithDel {

    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    /** 所属用户ID */
    private Integer userId;

    /** 关联项目ID */
    private Integer projectId;

    /** 论文题目 */
    private String title;

    /** 摘要 */
    private String summary;

    /** 正文，纯文本 */
    private String content;

    /** 正文字数 */
    private Integer wordCount;

    /** 状态：0-草稿 1-待批阅 2-已批阅 */
    private Integer status;

    /** 提交次数，用于识别过期的阅卷建议 */
    private Integer revision;

    /** 最近编辑时间 */
    private LocalDateTime editTime;

    /** 提交时间 */
    private LocalDateTime submitTime;

    /** 批阅得分（0-100） */
    private Integer score;

    /** 批阅意见 */
    private String reviewComment;

    /** 批阅人ID */
    private Integer reviewerId;

    /** 批阅时间 */
    private LocalDateTime reviewTime;
}
