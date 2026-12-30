package cn.fangcai.blog.core.mapper;

import cn.fangcai.blog.core.model.entity.LearnArticleRecord;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import org.apache.ibatis.annotations.Insert;
import org.apache.ibatis.annotations.Param;

import java.time.LocalDateTime;

public interface LearnArticleRecordMapper extends BaseMapper<LearnArticleRecord> {

    /** 写入一篇文章的学习状态；重复标记为已学完时保留首次学完时间 */
    @Insert("INSERT INTO learn_article_record (user_id, bootcamp_id, learn_card_id, article_id, learned, learned_time) "
            + "VALUES (#{userId}, #{bootcampId}, #{cardId}, #{articleId}, #{learned}, #{learnedTime,jdbcType=TIMESTAMP}) "
            + "ON DUPLICATE KEY UPDATE learned_time = IF(learned = 1 AND #{learned} = 1, learned_time, #{learnedTime,jdbcType=TIMESTAMP}), "
            + "learned = #{learned}")
    int upsert(@Param("userId") Integer userId, @Param("bootcampId") Integer bootcampId, @Param("cardId") Integer cardId,
               @Param("articleId") Integer articleId, @Param("learned") int learned, @Param("learnedTime") LocalDateTime learnedTime);
}
