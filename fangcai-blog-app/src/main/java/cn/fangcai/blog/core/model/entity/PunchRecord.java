package cn.fangcai.blog.core.model.entity;

import cn.fangcai.blog.core.model.entity.base.BaseEntity;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDate;

/**
 * 打卡记录
 */
@Getter
@Setter
@TableName("punch_record")
public class PunchRecord extends BaseEntity {

    /** 主键ID */
    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    /** 用户ID */
    private Integer userId;

    /** 训练营ID */
    private Integer bootcampId;

    /** 打卡日期 */
    private LocalDate punchDate;

    /** 打卡心得 */
    private String note;

    /** 关联的知识卡片ID */
    private Integer learnCardId;

    /** 难度 */
    private String difficulty;

    /** 打卡动态摘要 */
    private String summary;
}
