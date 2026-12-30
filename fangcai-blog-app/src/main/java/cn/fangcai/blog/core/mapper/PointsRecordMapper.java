package cn.fangcai.blog.core.mapper;

import cn.fangcai.blog.core.model.entity.PointsRecord;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

public interface PointsRecordMapper extends BaseMapper<PointsRecord> {

    /** 锁住用户行，使同一用户的积分发放串行执行 */
    @Select("SELECT id FROM `user` WHERE id = #{userId} FOR UPDATE")
    Integer lockUser(@Param("userId") Integer userId);

    @Select("SELECT COALESCE(SUM(points), 0) FROM points_record WHERE user_id = #{userId}")
    int total(@Param("userId") Integer userId);
}
