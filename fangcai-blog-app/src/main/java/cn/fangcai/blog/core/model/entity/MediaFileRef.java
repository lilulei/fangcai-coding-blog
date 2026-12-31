package cn.fangcai.blog.core.model.entity;

import cn.fangcai.blog.core.model.entity.base.BaseEntity;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Getter;
import lombok.Setter;

/** 媒体文件被文章、试题或训练营引用。同一文件被多处引用时各记一行。 */
@Getter
@Setter
@TableName("media_file_ref")
public class MediaFileRef extends BaseEntity {

    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    /** 媒体文件ID */
    private Integer mediaFileId;

    /** 引用方类型：article、question 或 bootcamp */
    private String ownerType;

    /** 引用方ID */
    private Integer ownerId;

    /** 引用位置：contentMd、picture、intro、answer 或 analysis */
    private String field;

    /** 引用方标题，便于管理页展示 */
    private String ownerTitle;
}
