package cn.fangcai.blog.core.model.entity;

import cn.fangcai.blog.core.model.entity.base.BaseEntityWithDel;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

/** 媒体文件 */
@Getter
@Setter
@TableName("media_file")
public class MediaFile extends BaseEntityWithDel {

    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    /** 服务端生成的存储文件名 */
    private String storedName;

    /** 存储位置：local、minio 或 oss */
    private String storageType;

    /** 原始文件名，仅用于展示 */
    private String originalName;

    /** 文件类型 */
    private String contentType;

    /** 文件大小（字节） */
    private Long fileSize;

    /** 上传人ID */
    private Integer uploaderId;

    /** 上传时间 */
    private LocalDateTime uploadTime;
}
