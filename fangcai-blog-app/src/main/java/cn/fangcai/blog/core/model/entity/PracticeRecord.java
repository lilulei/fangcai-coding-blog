package cn.fangcai.blog.core.model.entity;

import cn.fangcai.blog.core.model.entity.base.BaseEntity;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

/**
 * 刷题记录
 */
@Getter
@Setter
@TableName("practice_record")
public class PracticeRecord extends BaseEntity {

    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    private Integer userId;
    private Integer mode;
    /** 作答模式：0-练习 1-考试 */
    private Integer examMode;
    private Integer paperId;
    private Integer paperCateId;
    private String title;
    private String questionIds;
    private String activeKey;
    private Integer totalCount;
    private Integer answeredCount;
    private Integer correctCount;
    private Integer wrongCount;
    private Integer status;
    private LocalDateTime startTime;
    private LocalDateTime lastActiveTime;
    private LocalDateTime finishTime;
}
