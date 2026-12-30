package cn.fangcai.blog.core.model.entity;

import cn.fangcai.blog.core.model.entity.base.BaseEntity;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDate;
import java.time.LocalDateTime;

/** 积分流水 */
@Getter
@Setter
@TableName("points_record")
public class PointsRecord extends BaseEntity {

    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    /** 用户ID */
    private Integer userId;

    /** 积分规则编码 */
    private String ruleCode;

    /** 业务去重键 */
    private String bizKey;

    /** 获得的积分 */
    private Integer points;

    /** 说明 */
    private String remark;

    /** 发放日期 */
    private LocalDate awardDate;

    /** 发放时间 */
    private LocalDateTime awardTime;
}
