package cn.fangcai.blog.core.model.res;

import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;

import java.util.List;

@Data
@Schema(description = "菜单权限")
public class MenuRes {

    private Integer id;
    private String name;
    private Byte menuType;
    private Integer orderNum;
    private String routeKey;
    private String menuKey;
    private List<String> authCodeList;
    private Boolean enabled;
}
