package cn.fangcai.blog.core.model.entity;

import cn.fangcai.blog.core.model.entity.base.BaseEntityWithDel;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Getter;
import lombok.Setter;

/** 解题助手模板触发规则 */
@Getter
@Setter
@TableName("ai_reply_trigger")
public class AiReplyTrigger extends BaseEntityWithDel {

    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    private String name;

    private Integer templateId;

    /** keyword 或 explain_current */
    private String matchMode;

    private String ruleText;

    private String description;

    /** 状态：0-未发布，1-已发布 */
    private Integer status;

    private Integer orderNum;
}
