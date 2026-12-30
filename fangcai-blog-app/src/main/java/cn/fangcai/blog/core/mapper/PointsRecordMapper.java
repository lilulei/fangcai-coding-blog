package cn.fangcai.blog.core.mapper;

import cn.fangcai.blog.core.model.entity.PointsRecord;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

public interface PointsRecordMapper extends BaseMapper<PointsRecord> {

    /** 锁住用户行，使同一用户的积分发放串行执行 */
    @Select("SELECT id FROM `user` WHERE id = #{userId} FOR UPDATE")
    Integer lockUser(@Param("userId") Integer userId);

    /** 累计获得的普通积分，用于计算等级，消费不影响等级 */
    @Select("SELECT COALESCE(SUM(points), 0) FROM points_record WHERE user_id = #{userId} AND points > 0 AND points_kind = 1")
    int total(@Param("userId") Integer userId);

    /** 普通可用积分 */
    @Select("SELECT COALESCE(SUM(points), 0) FROM points_record WHERE user_id = #{userId} AND points_kind = 1")
    int balance(@Param("userId") Integer userId);

    /** AI 积分流水合计，不含资料表上的发放余额 */
    @Select("SELECT COALESCE(SUM(points), 0) FROM points_record WHERE user_id = #{userId} AND points_kind = 2")
    int aiLedger(@Param("userId") Integer userId);
}
