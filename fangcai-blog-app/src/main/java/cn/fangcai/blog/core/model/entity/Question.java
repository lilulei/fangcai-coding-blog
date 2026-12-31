package cn.fangcai.blog.core.model.entity;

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
 * 题目表
 * </p>
 *
 * @author MouFangCai
 * @since 2025-03-08
 */
@Getter
@Setter
@TableName("question")
@Schema(name = "Question", description = "题目表")
public class Question extends BaseEntityWithDel {

    @Schema(description = "主键")
    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    @Schema(description = "题目名称")
    @TableField("name")
    private String name;

    @Schema(description = "题目介绍")
    @TableField("intro")
    private String intro;

    @Schema(description = "答案")
    @TableField("answer")
    private String answer;

    @Schema(description = "解析")
    @TableField("analysis")
    private String analysis;

    @Schema(description = "阅读数")
    @TableField("read_ct")
    private Integer readCt;



    @Schema(description = "题型：0-问答 1-单选 2-多选")
    @TableField("question_type")
    private Integer questionType;

    @Schema(description = "选择题选项，JSON 字符串数组")
    @TableField("choice_options")
    private String choiceOptions;

    @Schema(description = "选择题正确答案")
    @TableField("choice_answer")
    private String choiceAnswer;

    @Schema(description = "知识点")
    @TableField("knowledge_point")
    private String knowledgePoint;

    @Schema(description = "考试科目，空表示未归属")
    @TableField("exam_subject")
    private String examSubject;

    @Schema(description = "数据来源编码")
    @TableField(value = "data_source", fill = FieldFill.INSERT)
    private String dataSource;
}
