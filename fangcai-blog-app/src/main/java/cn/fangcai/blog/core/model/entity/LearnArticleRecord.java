package cn.fangcai.blog.core.model.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

/** 一张学习卡片里某一篇文章的学习进度。 */
@Getter
@Setter
@TableName("learn_article_record")
public class LearnArticleRecord {

    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    private Integer userId;

    private Integer bootcampId;

    private Integer learnCardId;

    private Integer articleId;

    private Integer learned;

    private LocalDateTime learnedTime;
}
