package cn.fangcai.blog.core.model.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Getter;
import lombok.Setter;

/** 知识卡片关联的教程文章，一张卡片可以有多篇。 */
@Getter
@Setter
@TableName("learn_card_article")
public class LearnCardArticle {

    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    private Integer learnCardId;

    private Integer articleId;

    private Integer orderNum;
}
