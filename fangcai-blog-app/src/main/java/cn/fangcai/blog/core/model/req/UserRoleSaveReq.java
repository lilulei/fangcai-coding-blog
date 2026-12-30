package cn.fangcai.blog.core.model.req;

import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.NotEmpty;
import lombok.Data;

import java.util.List;

@Data
@Schema(description = "给用户分配角色")
public class UserRoleSaveReq {

    @NotEmpty(message = "请至少选择一个角色")
    private List<Integer> roleIds;
}
