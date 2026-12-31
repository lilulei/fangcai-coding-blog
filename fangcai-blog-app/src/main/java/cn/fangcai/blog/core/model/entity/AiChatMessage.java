package cn.fangcai.blog.core.model.entity;

import cn.fangcai.blog.core.model.entity.base.BaseEntityWithDel;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

/** AI 对话消息 */
@Getter
@Setter
@TableName("ai_chat_message")
public class AiChatMessage extends BaseEntityWithDel {

    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    /** 对话ID */
    private Integer chatId;

    /** 所属用户ID */
    private Integer userId;

    /** 角色：user / assistant */
    private String role;

    /** 消息内容，纯文本 */
    private String content;

    /** 发送时间 */
    private LocalDateTime sendTime;

    /** 助手回复的思考用时，秒。用户消息为空 */
    private Integer thinkSeconds;
}
