package cn.fangcai.blog.core.model.req;

import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;

import java.util.List;

@Data
@Schema(description = "管理员给用户绑定训练营")
public class UserBootcampSaveReq {

    @Schema(description = "要绑定的正式训练营 ID，空列表表示全部取消绑定")
    private List<Integer> bootcampIds;
}
