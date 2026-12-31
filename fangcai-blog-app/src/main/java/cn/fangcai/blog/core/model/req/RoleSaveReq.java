package cn.fangcai.blog.core.model.req;

import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.NotBlank;
import lombok.Data;
import org.hibernate.validator.constraints.Length;

@Data
@Schema(description = "保存角色")
public class RoleSaveReq {

    @Schema(description = "角色 ID，新增时为空")
    private Integer id;

    @NotBlank(message = "角色名不能为空")
    @Length(max = 32, message = "角色名不能超过 32 字")
    private String name;

    private Integer orderNum;

    private Boolean enabled;
}
