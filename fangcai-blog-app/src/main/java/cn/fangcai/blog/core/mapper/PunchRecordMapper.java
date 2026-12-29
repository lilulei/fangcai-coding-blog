package cn.fangcai.blog.core.mapper;

import cn.fangcai.blog.core.model.entity.PunchRecord;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import org.apache.ibatis.annotations.Insert;
import org.apache.ibatis.annotations.Param;

import java.time.LocalDate;

public interface PunchRecordMapper extends BaseMapper<PunchRecord> {

    /** 同一天重复打卡时只更新心得 */
    @Insert("INSERT INTO punch_record (user_id, bootcamp_id, punch_date, note) VALUES (#{userId}, #{bootcampId}, #{date}, #{note}) "
            + "ON DUPLICATE KEY UPDATE note = #{note}")
    int upsert(@Param("userId") Integer userId, @Param("bootcampId") Integer bootcampId,
               @Param("date") LocalDate date, @Param("note") String note);
}
