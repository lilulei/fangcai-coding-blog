package cn.fangcai.blog.core.model.entity;

import cn.fangcai.blog.core.model.entity.base.BaseEntity;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

/**
 * 训练营学员
 */
@Getter
@Setter
@TableName("bootcamp_user")
public class BootcampUser extends BaseEntity {

    /** 主键ID */
    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    /** 用户ID */
    private Integer userId;

    /** 训练营ID */
    private Integer bootcampId;

    /** 最近学习时间 */
    private LocalDateTime lastActiveTime;

    /** 累计学习时长（秒） */
    private Integer studySeconds;

    /** 最近一次上报学习时长的时间 */
    private LocalDateTime studyTickTime;
}
