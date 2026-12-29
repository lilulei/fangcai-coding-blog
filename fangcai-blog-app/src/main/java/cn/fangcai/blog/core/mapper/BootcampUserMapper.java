package cn.fangcai.blog.core.mapper;

import cn.fangcai.blog.core.model.entity.BootcampUser;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import org.apache.ibatis.annotations.Insert;
import org.apache.ibatis.annotations.Param;

import java.time.LocalDateTime;

public interface BootcampUserMapper extends BaseMapper<BootcampUser> {

    /** 加入训练营；已加入时只刷新最近学习时间 */
    @Insert("INSERT INTO bootcamp_user (user_id, bootcamp_id, last_active_time) VALUES (#{userId}, #{bootcampId}, #{now}) "
            + "ON DUPLICATE KEY UPDATE last_active_time = #{now}")
    int touch(@Param("userId") Integer userId, @Param("bootcampId") Integer bootcampId, @Param("now") LocalDateTime now);
}
