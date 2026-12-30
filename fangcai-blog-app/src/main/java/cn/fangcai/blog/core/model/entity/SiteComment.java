package cn.fangcai.blog.core.model.entity;

import cn.fangcai.blog.core.model.entity.base.BaseEntityWithDel;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

/** 评论 */
@Getter
@Setter
@TableName("site_comment")
public class SiteComment extends BaseEntityWithDel {

    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    /** 评论人ID */
    private Integer userId;

    /** 对象类型：1-文章 2-知识卡片 3-题目 */
    private Integer targetType;

    /** 对象ID */
    private Integer targetId;

    /** 所属顶层评论ID，顶层评论为空 */
    private Integer rootId;

    /** 被回复的评论ID */
    private Integer replyToId;

    /** 被回复的用户ID */
    private Integer replyUserId;

    /** 评论内容，纯文本 */
    private String content;

    /** 状态：0-待审核 1-已公开 2-已隐藏 */
    private Integer status;

    /** 发表时间 */
    private LocalDateTime postTime;
}
