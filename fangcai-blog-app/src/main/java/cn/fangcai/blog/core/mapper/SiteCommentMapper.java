package cn.fangcai.blog.core.mapper;

import cn.fangcai.blog.core.model.entity.SiteComment;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.time.LocalDateTime;

public interface SiteCommentMapper extends BaseMapper<SiteComment> {

    /** 包含已删除的评论，防止删了重发绕过频率限制 */
    @Select("SELECT COUNT(*) FROM site_comment WHERE user_id = #{userId} AND post_time >= #{since}")
    int countRecent(@Param("userId") Integer userId, @Param("since") LocalDateTime since);
}
