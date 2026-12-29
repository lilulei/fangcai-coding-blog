package cn.fangcai.blog.core.model.entity;

import cn.fangcai.blog.core.model.entity.base.BaseEntity;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

/**
 * 作答记录
 */
@Getter
@Setter
@TableName("practice_answer")
public class PracticeAnswer extends BaseEntity {

    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    private Integer recordId;
    private Integer userId;
    private Integer questionId;
    private Integer questionType;
    private String questionName;
    private String optionsSnapshot;
    private String userAnswer;
    private String correctAnswer;
    private Integer result;
    private LocalDateTime answerTime;
}
