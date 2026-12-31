package cn.fangcai.blog.core.mapper;

import cn.fangcai.blog.core.model.entity.UserFavorite;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import org.apache.ibatis.annotations.Insert;
import org.apache.ibatis.annotations.Param;

import java.time.LocalDateTime;

public interface UserFavoriteMapper extends BaseMapper<UserFavorite> {

    @Insert("INSERT INTO user_favorite (user_id, target_type, target_id, favorite_time, remark) "
            + "VALUES (#{userId}, #{type}, #{targetId}, #{now}, #{remark}) "
            + "ON DUPLICATE KEY UPDATE id = id")
    int add(@Param("userId") Integer userId, @Param("type") int type, @Param("targetId") Integer targetId,
            @Param("now") LocalDateTime now, @Param("remark") String remark);
}
