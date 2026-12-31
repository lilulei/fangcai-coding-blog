package cn.fangcai.blog.core.model.entity;

import cn.fangcai.blog.core.model.entity.base.BaseEntityWithDel;
import com.baomidou.mybatisplus.annotation.FieldFill;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDate;

/**
 * 知识卡片
 */
@Getter
@Setter
@TableName("learn_card")
public class LearnCard extends BaseEntityWithDel {

    /** 主键ID */
    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    /** 训练营ID */
    private Integer bootcampId;

    /** 关联的教程文章ID */
    private Integer articleId;

    /** 卡片标题 */
    private String title;

    /** 摘要 */
    private String summary;

    /** 正文 markdown */
    private String content;

    /** 卡片分类，为空表示未归类 */
    private String category;

    /** 计划学习日期 */
    private LocalDate planDate;

    /** 预计学习时长（分钟） */
    private Integer estMinutes;

    /** 讲解音频地址 */
    private String audioUrl;

    /** 配套练习试卷 */
    private Integer paperId;

    /** 状态：0-未发布，1-已发布 */
    private Integer status;

    /** 顺序号,升序排序 */
    private Integer orderNum;

    /** 数据来源编码 */
    @TableField(value = "data_source", fill = FieldFill.INSERT)
    private String dataSource;
}
