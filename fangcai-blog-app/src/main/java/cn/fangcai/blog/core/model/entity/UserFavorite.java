package cn.fangcai.blog.core.model.entity;

import cn.fangcai.blog.core.model.entity.base.BaseEntity;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

/** 收藏 */
@Getter
@Setter
@TableName("user_favorite")
public class UserFavorite extends BaseEntity {

    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    /** 用户ID */
    private Integer userId;

    /** 对象类型：1-文章 2-知识卡片 3-题目 */
    private Integer targetType;

    /** 对象ID */
    private Integer targetId;

    /** 收藏时间 */
    private LocalDateTime favoriteTime;

    /** 收藏备注，选填，最多 200 字 */
    private String remark;
}
