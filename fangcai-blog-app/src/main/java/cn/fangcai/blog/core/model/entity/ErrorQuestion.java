package cn.fangcai.blog.core.model.entity;

import cn.fangcai.blog.core.model.entity.base.BaseEntity;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

/**
 * 错题记录
 */
@Getter
@Setter
@TableName("error_question")
public class ErrorQuestion extends BaseEntity {

    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    private Integer userId;
    private Integer questionId;
    private Integer paperId;
    private Integer paperCateId;
    private Integer wrongCount;
    private Integer correctCount;
    private Integer importance;
    private String lastAnswer;
    private LocalDateTime lastWrongTime;
    private Integer mastered;
}
