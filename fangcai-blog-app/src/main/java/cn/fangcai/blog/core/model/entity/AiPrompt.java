package cn.fangcai.blog.core.model.entity;

import cn.fangcai.blog.core.model.entity.base.BaseEntityWithDel;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Getter;
import lombok.Setter;

/** AI Prompt 模板 */
@Getter
@Setter
@TableName("ai_prompt")
public class AiPrompt extends BaseEntityWithDel {

    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    /** 模板名称 */
    private String name;

    /** 使用场景：chat-对话 grading-阅卷 */
    private String scene;

    /** 说明 */
    private String description;

    /** 系统提示词 */
    private String content;

    /** 状态：0-未发布，1-已发布 */
    private Integer status;

    /** 顺序号,升序排序 */
    private Integer orderNum;
}
