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

    /** 封面图地址，为空时前台用本地色块 */
    private String picture;

    /** 考期标签 */
    private String examTag;

    /** 科目标签 */
    private String subjectTag;

    /** 营类型 */
    private String campType;

    /** 训练营开始日期 */
    private LocalDate startDate;

    /** 训练营结束日期 */
    private LocalDate endDate;

    /** Anki 是否仅 VIP 可用：0-否 1-是 */
    private Integer ankiVipOnly;

    /** 每天最多引入的新 Anki 卡片数 */
    private Integer ankiNewLimit;

    /** 每天最多复习的到期 Anki 卡片数 */
    private Integer ankiReviewLimit;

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

    /** 数据来源编码 */
    @TableField(value = "data_source", fill = FieldFill.INSERT)
    private String dataSource;
}
