package cn.fangcai.blog.core.mapper;

import cn.fangcai.blog.core.model.entity.ErrorQuestion;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import org.apache.ibatis.annotations.Insert;
import org.apache.ibatis.annotations.Param;

import java.time.LocalDateTime;

public interface ErrorQuestionMapper extends BaseMapper<ErrorQuestion> {

    /** 记录一次答错；已掌握的错题重新回到待复习 */
    @Insert("INSERT INTO error_question (user_id, question_id, paper_id, paper_cate_id, wrong_count, last_answer, last_wrong_time, mastered) "
            + "VALUES (#{userId}, #{questionId}, #{paperId}, #{cateId}, 1, #{answer}, #{time}, 0) "
            + "ON DUPLICATE KEY UPDATE paper_id = #{paperId}, paper_cate_id = #{cateId}, wrong_count = wrong_count + 1, "
            + "last_answer = #{answer}, last_wrong_time = #{time}, mastered = 0")
    int recordWrong(@Param("userId") Integer userId, @Param("questionId") Integer questionId,
                    @Param("paperId") Integer paperId, @Param("cateId") Integer cateId,
                    @Param("answer") String answer, @Param("time") LocalDateTime time);
}
