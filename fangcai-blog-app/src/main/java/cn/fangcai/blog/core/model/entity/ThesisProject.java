package cn.fangcai.blog.core.model.entity;

import cn.fangcai.blog.core.model.entity.base.BaseEntityWithDel;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

/** 论文项目背景 */
@Getter
@Setter
@TableName("thesis_project")
public class ThesisProject extends BaseEntityWithDel {

    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    /** 所属用户ID */
    private Integer userId;

    /** 项目名称 */
    private String name;

    /** 担任角色 */
    private String roleName;

    /** 项目周期 */
    private String period;

    /** 项目背景与职责 */
    private String summary;

    /** 最近编辑时间 */
    private LocalDateTime editTime;
}
