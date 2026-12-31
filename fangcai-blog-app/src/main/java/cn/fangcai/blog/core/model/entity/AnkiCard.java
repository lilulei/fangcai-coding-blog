package cn.fangcai.blog.core.model.entity;

import cn.fangcai.blog.core.model.entity.base.BaseEntityWithDel;
import com.baomidou.mybatisplus.annotation.FieldFill;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Getter;
import lombok.Setter;

/**
 * Anki 卡片
 */
@Getter
@Setter
@TableName("anki_card")
public class AnkiCard extends BaseEntityWithDel {

    /** 主键ID */
    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    /** 训练营ID */
    private Integer bootcampId;

    /** 关联的知识卡片ID */
    private Integer learnCardId;

    /** 正面：问题 */
    private String front;

    /** 背面：答案 */
    private String back;

    /** 考试科目，空表示未归属 */
    private String examSubject;

    /** 顺序号,升序排序 */
    private Integer orderNum;

    /** 数据来源编码 */
    @TableField(value = "data_source", fill = FieldFill.INSERT)
    private String dataSource;
}
