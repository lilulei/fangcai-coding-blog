package cn.fangcai.blog.core.model.res.paper;

import java.util.List;

import cn.fangcai.blog.core.model.dto.QuestionDto;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Getter;
import lombok.Setter;

/**
 * <p>
 * 题目表
 * </p>
 *
 * @author MouFangCai
 * @since 2025-03-08
 */
@Getter
@Setter
@Schema(name = "Question", description = "题目表")
public class QuestionRes extends QuestionDto {

    @Schema(description = "题目介绍")
    private String intro;

    @Schema(description = "答案")
    private String answer;

    @Schema(description = "解析")
    private String analysis;


    @Schema(description = "选择题选项，依次对应 A、B、C…")
    private List<String> options;

    @Schema(description = "选择题正确答案，仅后台接口返回")
    private String choiceAnswer;
}
