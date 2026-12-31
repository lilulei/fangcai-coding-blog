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

    /** 权限：0-登录 1-VIP 2-SVIP */
    private Integer accessLevel;

    /** 是否需要先选上下文 */
    private Integer needContext;

    /** 示例问句 */
    private String exampleQuery;

    /** 场景页入口提示 */
    private String entryHint;

    /** 上下文类型：none / article / project / question / thesis */
    private String contextKind;

    /** 状态：0-未发布，1-已发布 */
    private Integer status;

    /** 顺序号,升序排序 */
    private Integer orderNum;
}
