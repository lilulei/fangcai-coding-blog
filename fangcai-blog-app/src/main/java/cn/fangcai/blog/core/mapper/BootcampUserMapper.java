package cn.fangcai.blog.core.mapper;

import cn.fangcai.blog.core.model.entity.BootcampUser;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import org.apache.ibatis.annotations.Insert;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Update;

import java.time.LocalDateTime;

public interface BootcampUserMapper extends BaseMapper<BootcampUser> {

    /** 加入训练营；已加入时只刷新最近学习时间。仅管理员绑定使用 */
    @Insert("INSERT INTO bootcamp_user (user_id, bootcamp_id, last_active_time) VALUES (#{userId}, #{bootcampId}, #{now}) "
            + "ON DUPLICATE KEY UPDATE last_active_time = #{now}")
    int touch(@Param("userId") Integer userId, @Param("bootcampId") Integer bootcampId, @Param("now") LocalDateTime now);

    /** 已绑定学员刷新最近学习时间，不会新建绑定 */
    @Update("UPDATE bootcamp_user SET last_active_time = #{now} WHERE user_id = #{userId} AND bootcamp_id = #{bootcampId}")
    int touchActive(@Param("userId") Integer userId, @Param("bootcampId") Integer bootcampId, @Param("now") LocalDateTime now);

    /** 累加学习时长，不超过距上次上报实际经过的秒数，防止重复上报或多开页面叠加 */
    @Update("UPDATE bootcamp_user SET study_seconds = study_seconds + "
            + "GREATEST(0, LEAST(#{seconds}, COALESCE(TIMESTAMPDIFF(SECOND, study_tick_time, #{now}), #{seconds}))), "
            + "study_tick_time = #{now}, last_active_time = #{now} "
            + "WHERE user_id = #{userId} AND bootcamp_id = #{bootcampId}")
    int addStudyTime(@Param("userId") Integer userId, @Param("bootcampId") Integer bootcampId,
                     @Param("seconds") int seconds, @Param("now") LocalDateTime now);
}
