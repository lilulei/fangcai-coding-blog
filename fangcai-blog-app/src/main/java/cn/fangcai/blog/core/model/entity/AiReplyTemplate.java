package cn.fangcai.blog.core.model.entity;

import cn.fangcai.blog.core.model.entity.base.BaseEntityWithDel;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Getter;
import lombok.Setter;

/** 解题助手回复模板。内容只约束输出结构。 */
@Getter
@Setter
@TableName("ai_reply_template")
public class AiReplyTemplate extends BaseEntityWithDel {

    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    private String name;

    /** 发送结果里的 template 编码 */
    private String code;

    private String description;

    private String content;

    /** 状态：0-未发布，1-已发布 */
    private Integer status;

    private Integer orderNum;
}
