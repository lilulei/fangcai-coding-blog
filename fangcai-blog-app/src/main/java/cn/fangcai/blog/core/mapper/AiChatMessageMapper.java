package cn.fangcai.blog.core.mapper;

import cn.fangcai.blog.core.model.entity.AiChatMessage;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.time.LocalDateTime;

public interface AiChatMessageMapper extends BaseMapper<AiChatMessage> {

    /** 统计用户发出的消息数，已删除的对话也计入，避免通过删除绕过每日上限 */
    @Select("SELECT COUNT(*) FROM ai_chat_message WHERE user_id = #{userId} AND role = 'user' AND send_time >= #{since}")
    long countSent(@Param("userId") Integer userId, @Param("since") LocalDateTime since);
}
