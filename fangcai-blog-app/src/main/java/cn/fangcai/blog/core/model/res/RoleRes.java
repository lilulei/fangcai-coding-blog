package cn.fangcai.blog.core.model.res;

import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@Schema(description = "角色")
public class RoleRes {

    private Integer id;
    private String name;
    private Integer orderNum;
    private Boolean enabled;
    private Integer menuCount;
    private Boolean builtIn;
    private LocalDateTime createTime;
    private LocalDateTime updateTime;
}
