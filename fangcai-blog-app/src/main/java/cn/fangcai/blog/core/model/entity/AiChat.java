package cn.fangcai.blog.core.model.entity;

import cn.fangcai.blog.core.model.entity.base.BaseEntityWithDel;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

/** AI 对话 */
@Getter
@Setter
@TableName("ai_chat")
public class AiChat extends BaseEntityWithDel {

    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    /** 所属用户ID */
    private Integer userId;

    /** 对话标题 */
    private String title;

    /** 技能ID */
    private Integer skillId;

    /** 模型ID */
    private Integer modelId;

    /** 场景上下文，JSON */
    private String contextPayload;

    /** 最近对话时间 */
    private LocalDateTime lastTime;
}
