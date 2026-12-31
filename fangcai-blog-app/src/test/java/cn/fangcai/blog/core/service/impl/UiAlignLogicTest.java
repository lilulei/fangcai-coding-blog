package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.core.model.entity.AiModel;
import cn.fangcai.blog.core.model.entity.LearnCard;
import org.junit.jupiter.api.Test;

import java.nio.file.Files;
import java.nio.file.Path;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.Set;

import static org.assertj.core.api.Assertions.assertThat;

class UiAlignLogicTest {

    private static final LocalDate TODAY = LocalDate.of(2026, 12, 30);

    private static LearnCard card(int id, LocalDate date) {
        LearnCard c = new LearnCard();
        c.setId(id);
        c.setPlanDate(date);
        return c;
    }

    @Test
    void todayFollowsSchedule() {
        LearnCard a = card(1, TODAY.minusDays(1)), b = card(2, TODAY), c = card(3, null);
        assertThat(BootcampService.pickToday(List.of(a, b, c), Map.of(), TODAY, 3)).containsExactly(b);
        LearnCard sameDay = card(4, TODAY);
        assertThat(BootcampService.pickToday(List.of(a, b, sameDay, c), Map.of(), TODAY, 3)).containsExactly(b);
        assertThat(BootcampService.pickToday(List.of(a, c), Map.of(), TODAY, 3)).isEmpty();
    }

    @Test
    void todayWithoutScheduleKeepsRolling() {
        LearnCard a = card(1, null), b = card(2, null), c = card(3, null);
        assertThat(BootcampService.pickToday(List.of(a, b, c), Map.of(3, TODAY.atTime(9, 0)), TODAY, 2))
                .containsExactly(c, a);
    }

    @Test
    void resumeAtFirstUnanswered() {
        assertThat(PracticeService.nextQuestion(List.of(5, 6, 7), Set.of(5))).isEqualTo(6);
        assertThat(PracticeService.nextQuestion(List.of(5), Set.of(5))).isNull();
    }

    @Test
    void costIsNeverNegative() {
        AiModel m = new AiModel();
        assertThat(AiConfigService.cost(m)).isZero();
        m.setPointsCost(-3);
        assertThat(AiConfigService.cost(m)).isZero();
        m.setPointsCost(5);
        assertThat(AiConfigService.cost(m)).isEqualTo(5);
    }

    @Test
    void scriptsContainNewColumns() throws Exception {
        assertThat(Files.readString(Path.of("../upgrade/init.sql"))).contains("`paper_type`", "`category`", "`plan_date`",
                "`est_minutes`", "`study_seconds`", "`study_tick_time`", "`points_cost`", "`exam_subject`",
                "`entry_hint`", "`context_kind`", "`context_payload`");
    }
}
