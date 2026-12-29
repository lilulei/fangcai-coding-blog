package cn.fangcai.blog.core.model.entity;

import cn.fangcai.blog.core.model.entity.base.BaseEntityWithDel;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Getter;
import lombok.Setter;

/** AI 技能 */
@Getter
@Setter
@TableName("ai_skill")
public class AiSkill extends BaseEntityWithDel {

    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    /** 技能名称 */
    private String name;

    /** 说明 */
    private String description;

    /** Prompt 模板ID */
    private Integer promptId;

    /** 指定模型ID，为空时由用户选择 */
    private Integer modelId;

    /** 输入提示 */
    private String placeholder;

    /** 状态：0-未发布，1-已发布 */
    private Integer status;

    /** 顺序号,升序排序 */
    private Integer orderNum;
}
