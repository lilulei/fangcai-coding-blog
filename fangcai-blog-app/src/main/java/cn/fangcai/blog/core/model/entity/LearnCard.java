package cn.fangcai.blog.core.model.entity;

import cn.fangcai.blog.core.model.entity.base.BaseEntityWithDel;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Getter;
import lombok.Setter;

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

    /** 状态：0-未发布，1-已发布 */
    private Integer status;

    /** 顺序号,升序排序 */
    private Integer orderNum;
}
