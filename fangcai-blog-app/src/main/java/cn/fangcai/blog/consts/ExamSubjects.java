package cn.fangcai.blog.consts;

import cn.fangcai.common.model.enums.FcErrorCodeEnum;
import cn.fangcai.common.model.exception.FcBusinessException;

import java.util.List;

/**
 * 软考高级资格的五个科目。文章、练习题和 Anki 用同一组名称归属和筛选。
 */
public final class ExamSubjects {

    public static final List<String> ALL = List.of(
            "信息系统项目管理师",
            "系统分析师",
            "系统架构设计师",
            "网络规划设计师",
            "系统规划与管理师"
    );

    private ExamSubjects() {
    }

    /** 空值表示未归属。非空时必须是五个科目之一。 */
    public static String normalize(String value) {
        String subject = value == null ? "" : value.trim();
        if (subject.isEmpty()) {
            return "";
        }
        if (!ALL.contains(subject)) {
            throw new FcBusinessException(FcErrorCodeEnum.BAD_REQUEST, "科目只能是五个高级资格之一");
        }
        return subject;
    }

    /** 筛选条件为空表示不过滤；非空时校验科目名称。 */
    public static String filter(String value) {
        String subject = value == null ? "" : value.trim();
        return subject.isEmpty() ? "" : normalize(subject);
    }
}
