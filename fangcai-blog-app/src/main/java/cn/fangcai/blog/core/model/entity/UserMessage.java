package cn.fangcai.blog.core.model.entity;

import cn.fangcai.blog.core.model.entity.base.BaseEntityWithDel;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

/** 站内信 */
@Getter
@Setter
@TableName("user_message")
public class UserMessage extends BaseEntityWithDel {

    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    /** 收件人ID */
    private Integer userId;

    /** 类型：1-系统通知 2-评论回复 */
    private Integer msgType;

    /** 标题 */
    private String title;

    /** 内容，纯文本 */
    private String content;

    /** 站内跳转地址 */
    private String link;

    /** 是否已读：0-未读 1-已读 */
    private Integer readFlag;

    /** 发送时间 */
    private LocalDateTime sendTime;
}
