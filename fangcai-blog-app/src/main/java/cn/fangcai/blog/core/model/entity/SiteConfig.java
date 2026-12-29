package cn.fangcai.blog.core.model.entity;

import cn.fangcai.blog.core.model.entity.base.BaseEntity;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Getter;
import lombok.Setter;

/** 通用配置 */
@Getter
@Setter
@TableName("site_config")
public class SiteConfig extends BaseEntity {

    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    /** 配置键 */
    private String configKey;

    /** 配置值 */
    private String configValue;

    /** 最后修改人ID */
    private Integer operator;
}
