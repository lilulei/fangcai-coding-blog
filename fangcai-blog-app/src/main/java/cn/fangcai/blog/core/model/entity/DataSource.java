package cn.fangcai.blog.core.model.entity;

import cn.fangcai.blog.core.model.entity.base.BaseEntityWithDel;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Getter;
import lombok.Setter;

/** 数据来源目录 */
@Getter
@Setter
@TableName("data_source")
public class DataSource extends BaseEntityWithDel {

    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    /** 来源编码 */
    private String code;

    /** 来源名称 */
    private String name;

    /** 类型：site / manual / fake / ai */
    private String kind;

    /** 站点地址 */
    private String siteUrl;

    /** 说明 */
    private String remark;

    /** 内置来源：1-不可删除 */
    private Integer builtin;

    /** 顺序号 */
    private Integer orderNum;
}
