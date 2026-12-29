package cn.fangcai.blog.core.model.entity;

import cn.fangcai.blog.core.model.entity.base.BaseEntityWithDel;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDate;

/**
 * 训练营
 */
@Getter
@Setter
@TableName("bootcamp")
public class Bootcamp extends BaseEntityWithDel {

    /** 主键ID */
    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    /** 训练营名称 */
    private String title;

    /** 简介 */
    private String summary;

    /** 关联的教程ID */
    private Integer courseId;

    /** 考试名称 */
    private String examName;

    /** 考试日期 */
    private LocalDate examDate;

    /** 每日卡片数 */
    private Integer dailyCardCount;

    /** 状态：0-未发布，1-已发布 */
    private Integer status;

    /** 顺序号,升序排序 */
    private Integer orderNum;
}
