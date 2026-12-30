package cn.fangcai.blog.core.model.entity;

import cn.fangcai.blog.core.model.entity.base.BaseEntityWithDel;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

/** 思维导图 */
@Getter
@Setter
@TableName("mind_map")
public class MindMap extends BaseEntityWithDel {

    @TableId(value = "id", type = IdType.AUTO)
    private Integer id;

    /** 所属用户ID */
    private Integer userId;

    /** 知识分类ID */
    private Integer categoryId;

    /** 标题 */
    private String title;

    /** 节点树 JSON */
    private String content;

    /** 节点数 */
    private Integer nodeCount;

    /** 最近编辑时间 */
    private LocalDateTime editTime;
}
