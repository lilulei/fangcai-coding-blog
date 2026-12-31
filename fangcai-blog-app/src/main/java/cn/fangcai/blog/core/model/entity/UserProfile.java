package cn.fangcai.blog.core.model.entity;

import cn.fangcai.blog.core.model.entity.base.BaseEntity;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Getter;
import lombok.Setter;

/** 用户扩展资料 */
@Getter
@Setter
@TableName("user_profile")
public class UserProfile extends BaseEntity {

    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    /** 用户ID */
    private Integer userId;

    /** 个人简介 */
    private String bio;

    /** AI 积分余额 */
    private Integer aiPoints;
}
