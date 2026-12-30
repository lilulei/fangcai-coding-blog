package cn.fangcai.blog.core.mapper;

import cn.fangcai.blog.core.model.entity.UserProfile;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import org.apache.ibatis.annotations.Insert;
import org.apache.ibatis.annotations.Param;

public interface UserProfileMapper extends BaseMapper<UserProfile> {

    @Insert("INSERT INTO user_profile (user_id, bio) VALUES (#{userId}, #{bio}) ON DUPLICATE KEY UPDATE bio = #{bio}")
    int upsert(@Param("userId") Integer userId, @Param("bio") String bio);
}
