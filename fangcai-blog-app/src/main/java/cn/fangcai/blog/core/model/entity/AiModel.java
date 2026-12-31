package cn.fangcai.blog.core.model.entity;

import cn.fangcai.blog.core.model.entity.base.BaseEntityWithDel;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Getter;
import lombok.Setter;

import java.math.BigDecimal;

/** AI 模型配置（不含密钥） */
@Getter
@Setter
@TableName("ai_model")
public class AiModel extends BaseEntityWithDel {

    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    /** 展示名称 */
    private String name;

    /** 服务商的模型标识 */
    private String modelCode;

    /** 说明 */
    private String description;

    /** 采样温度 0-2 */
    private BigDecimal temperature;

    /** 单次回复最大 token 数 */
    private Integer maxTokens;

    /** 每轮对话扣减的积分，0 表示免费 */
    private Integer pointsCost;

    /** 状态：0-未发布，1-已发布 */
    private Integer status;

    /** 顺序号,升序排序 */
    private Integer orderNum;
}
