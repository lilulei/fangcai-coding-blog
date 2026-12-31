package cn.fangcai.blog.core.model.entity;

import cn.fangcai.blog.core.model.entity.base.BaseEntityWithDel;
import com.baomidou.mybatisplus.annotation.FieldFill;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Getter;
import lombok.Setter;

/** 知识分类 */
@Getter
@Setter
@TableName("knowledge_category")
public class KnowledgeCategory extends BaseEntityWithDel {

    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    /** 分类名称 */
    private String name;

    /** 分类说明 */
    private String description;

    /** 状态：0-未发布，1-已发布 */
    private Integer status;

    /** 顺序号,升序排序 */
    private Integer orderNum;

    /** 数据来源编码 */
    @TableField(value = "data_source", fill = FieldFill.INSERT)
    private String dataSource;
}
