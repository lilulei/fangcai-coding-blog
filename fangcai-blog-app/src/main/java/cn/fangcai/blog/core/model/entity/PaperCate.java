package cn.fangcai.blog.core.model.entity;

import java.time.LocalDate;

import cn.fangcai.blog.core.model.entity.base.BaseEntityWithDel;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.FieldFill;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Getter;
import lombok.Setter;

/**
 * <p>
 * 试卷分类表
 * </p>
 *
 * @author MouFangCai
 * @since 2025-03-08
 */
@Getter
@Setter
@TableName("paper_cate")
@Schema(name = "PaperCate", description = "试卷分类表")
public class PaperCate extends BaseEntityWithDel {

    @Schema(description = "主键")
    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    @Schema(description = "分类名称")
    @TableField("name")
    private String name;

    @Schema(description = "顺序号,升序排序")
    @TableField("order_num")
    private Integer orderNum;



    @Schema(description = "考试日期")
    @TableField("exam_date")
    private LocalDate examDate;

    @Schema(description = "数据来源编码")
    @TableField(value = "data_source", fill = FieldFill.INSERT)
    private String dataSource;
}
