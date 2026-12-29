package cn.fangcai.blog.core.model.entity;

import cn.fangcai.blog.core.model.entity.base.BaseEntity;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * Anki 复习进度
 */
@Getter
@Setter
@TableName("anki_progress")
public class AnkiProgress extends BaseEntity {

    /** 主键ID */
    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    /** 用户ID */
    private Integer userId;

    /** 训练营ID */
    private Integer bootcampId;

    /** Anki 卡片ID */
    private Integer ankiCardId;

    /** 连续记住次数 */
    private Integer repetitions;

    /** 当前间隔天数 */
    private Integer intervalDays;

    /** 难度系数 x100 */
    private Integer easeFactor;

    /** 累计复习次数 */
    private Integer reviewCount;

    /** 最近评分：1-忘记 2-困难 3-记得 4-简单 */
    private Integer lastRating;

    /** 下次复习日期 */
    private LocalDate dueDate;

    /** 最近复习时间 */
    private LocalDateTime lastReviewTime;
}
