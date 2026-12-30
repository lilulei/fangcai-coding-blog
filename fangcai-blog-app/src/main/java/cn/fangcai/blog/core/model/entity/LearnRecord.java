package cn.fangcai.blog.core.model.entity;

import cn.fangcai.blog.core.model.entity.base.BaseEntity;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

/**
 * 学习记录
 */
@Getter
@Setter
@TableName("learn_record")
public class LearnRecord extends BaseEntity {

    /** 主键ID */
    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    /** 用户ID */
    private Integer userId;

    /** 训练营ID */
    private Integer bootcampId;

    /** 知识卡片ID */
    private Integer learnCardId;

    /** 是否学完：0-否，1-是 */
    private Integer learned;

    /** 学完时间 */
    private LocalDateTime learnedTime;
}
