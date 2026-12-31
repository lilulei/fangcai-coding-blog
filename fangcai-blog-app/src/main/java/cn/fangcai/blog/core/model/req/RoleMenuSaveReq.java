package cn.fangcai.blog.core.model.req;

import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

import java.util.List;

@Data
@Schema(description = "保存角色菜单权限")
public class RoleMenuSaveReq {

    @NotNull(message = "请选择菜单权限")
    private List<Integer> menuIds;
}
