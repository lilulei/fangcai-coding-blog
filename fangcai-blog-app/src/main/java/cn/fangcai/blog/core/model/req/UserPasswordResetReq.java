package cn.fangcai.blog.core.model.req;

import cn.fangcai.blog.consts.UserConst;
import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import lombok.Data;

@Data
@Schema(description = "管理员重置用户密码")
public class UserPasswordResetReq {

    @NotBlank(message = "新密码不能为空")
    @Pattern(regexp = UserConst.PWD_REGEX, message = UserConst.PWD_ERROR_MSG)
    private String password;
}
