package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.controller.PracticeController;
import cn.fangcai.blog.controller.admin.PaperController;
import cn.fangcai.blog.core.model.entity.Question;
import cn.fangcai.blog.core.model.req.paper.PracticeReq;
import cn.fangcai.blog.core.model.res.paper.QuestionRes;
import cn.fangcai.blog.uitls.ChoiceGrader;
import cn.fangcai.common.model.exception.FcBusinessException;
import cn.fangcai.starter.auth.ano.FcCheckAuth;
import cn.fangcai.starter.auth.ano.FcNotCheckLogin;
import org.junit.jupiter.api.Test;
import org.springframework.core.annotation.AnnotatedElementUtils;
import org.springframework.web.bind.annotation.RequestMapping;

import java.lang.reflect.Field;
import java.lang.reflect.Method;
import java.time.LocalDate;
import java.util.Arrays;
import java.util.List;
import java.util.Set;

import static cn.fangcai.blog.uitls.ChoiceGrader.*;
import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class PracticeLogicTest {

    @Test
    void gradesSingleAndMultipleChoice() {
        assertThat(grade(normalize(SINGLE, 4, " b ", false), "B")).isEqualTo(CORRECT);
        assertThat(grade(normalize(SINGLE, 4, "C", false), "B")).isEqualTo(WRONG);
        assertThat(grade(normalize(MULTIPLE, 4, "C,A,C", false), "A,C")).isEqualTo(CORRECT);
        assertThat(grade(normalize(MULTIPLE, 4, "A", false), "A,C")).isEqualTo(WRONG);
        assertThat(grade(normalize(MULTIPLE, 4, "A,B,C", false), "A,C")).isEqualTo(WRONG);
    }

    @Test
    void rejectsInvalidAnswersAndOptions() {
        for (String bad : List.of("", "E", "AB", "A,", "A,B", "1")) {
            assertThatThrownBy(() -> normalize(SINGLE, 4, bad, false)).isInstanceOf(FcBusinessException.class);
        }
        assertThatThrownBy(() -> normalize(MULTIPLE, 4, "A", true)).isInstanceOf(FcBusinessException.class);
        assertThatThrownBy(() -> encodeOptions(List.of("only"))).isInstanceOf(FcBusinessException.class);
        assertThatThrownBy(() -> encodeOptions(List.of("a", " "))).isInstanceOf(FcBusinessException.class);
    }

    @Test
    void optionsRoundTripAndBrokenDataIsNotGradable() {
        String json = encodeOptions(List.of(" 甲, \"引号\" ", "乙"));
        assertThat(parseOptions(json)).containsExactly("甲, \"引号\"", "乙");
        assertThat(validKey(SINGLE, json, "B")).isEqualTo("B");
        assertThat(validKey(SINGLE, json, "C")).isNull();
        assertThat(validKey(SINGLE, "not json", "A")).isNull();
        assertThat(validKey(ESSAY, json, "A")).isNull();
    }

    @Test
    void publicQuestionHidesChoiceAnswer() {
        Question q = new Question();
        q.setQuestionType(ChoiceGrader.SINGLE);
        q.setChoiceOptions("[\"甲\",\"乙\"]");
        q.setChoiceAnswer("A");
        QuestionRes pub = PracticeAdminService.withChoice(q, false);
        assertThat(pub.getOptions()).hasSize(2);
        assertThat(pub.getChoiceAnswer()).isNull();
        assertThat(PracticeAdminService.withChoice(q, true).getChoiceAnswer()).isEqualTo("A");
    }

    @Test
    void dailyPicksUnseenFirstAndIsStable() {
        List<Integer> pool = List.of(1, 2, 3, 4, 5, 6, 7);
        List<Integer> picked = PracticeService.pickDaily(pool, Set.of(1, 2, 3, 4, 5), 42, 5);
        assertThat(picked).hasSize(5).doesNotHaveDuplicates();
        assertThat(picked.subList(0, 2)).containsExactlyInAnyOrder(6, 7);
        assertThat(PracticeService.pickDaily(pool, Set.of(1, 2, 3, 4, 5), 42, 5)).isEqualTo(picked);
        assertThat(PracticeService.pickDaily(List.of(9), Set.of(), 1, 5)).containsExactly(9);
    }

    @Test
    void dailyStreak() {
        LocalDate today = LocalDate.of(2026, 6, 15);
        assertThat(PracticeService.dailyStreak(Set.of(today, today.minusDays(1), today.minusDays(3)), today)).isEqualTo(2);
        assertThat(PracticeService.dailyStreak(Set.of(today.minusDays(1)), today)).isEqualTo(1);
        assertThat(PracticeService.dailyStreak(Set.of(today.minusDays(2)), today)).isZero();
    }

    @Test
    void endpointsRequireLoginAndIgnoreClientIdentity() {
        assertThat(PracticeController.class.isAnnotationPresent(FcNotCheckLogin.class)).isFalse();
        assertThat(endpoints(PracticeController.class)).isNotEmpty()
                .noneMatch(m -> m.isAnnotationPresent(FcNotCheckLogin.class));
        assertThat(endpoints(PaperController.class)).allMatch(m -> m.isAnnotationPresent(FcCheckAuth.class));
        for (Class<?> c : PracticeReq.class.getDeclaredClasses()) {
            assertThat(Arrays.stream(c.getDeclaredFields()).map(Field::getName))
                    .doesNotContain("userId", "result", "correct");
        }
    }

    private static List<Method> endpoints(Class<?> c) {
        return Arrays.stream(c.getDeclaredMethods())
                .filter(m -> AnnotatedElementUtils.hasAnnotation(m, RequestMapping.class)).toList();
    }
}
