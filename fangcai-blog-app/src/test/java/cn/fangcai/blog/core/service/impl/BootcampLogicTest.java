package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.controller.BootcampStudyController;
import cn.fangcai.blog.controller.admin.BootcampAdminController;
import cn.fangcai.blog.controller.admin.LearnCardAdminController;
import cn.fangcai.blog.controller.rbac.UserController;
import cn.fangcai.blog.core.model.entity.AnkiCard;
import cn.fangcai.blog.core.model.entity.AnkiProgress;
import cn.fangcai.blog.core.model.entity.PunchRecord;
import cn.fangcai.blog.core.model.res.bootcamp.BootcampRes;
import cn.fangcai.blog.uitls.AnkiScheduler;
import cn.fangcai.starter.auth.ano.FcCheckAuth;
import cn.fangcai.starter.auth.ano.FcNotCheckLogin;
import org.junit.jupiter.api.Test;
import org.springframework.core.annotation.AnnotatedElementUtils;
import org.springframework.web.bind.annotation.RequestMapping;

import java.lang.reflect.Method;
import java.nio.file.Files;
import java.nio.file.Path;
import java.time.LocalDate;
import java.util.Arrays;
import java.util.List;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;

class BootcampLogicTest {

    private static final LocalDate TODAY = LocalDate.of(2026, 6, 15);

    @Test
    void ankiIntervalsGrowWithRating() {
        AnkiScheduler.State s = AnkiScheduler.State.NEW;
        for (int i = 0; i < 6; i++) {
            int hard = AnkiScheduler.next(s, AnkiScheduler.HARD).intervalDays();
            int good = AnkiScheduler.next(s, AnkiScheduler.GOOD).intervalDays();
            int easy = AnkiScheduler.next(s, AnkiScheduler.EASY).intervalDays();
            assertThat(AnkiScheduler.next(s, AnkiScheduler.AGAIN).intervalDays()).isZero();
            assertThat(hard).isPositive().isLessThan(good);
            assertThat(good).isLessThan(easy);
            s = AnkiScheduler.next(s, AnkiScheduler.GOOD);
        }
    }

    @Test
    void forgettingResetsRepetitionsAndKeepsEaseFloor() {
        AnkiScheduler.State s = AnkiScheduler.next(new AnkiScheduler.State(5, 40, 135), AnkiScheduler.AGAIN);
        assertThat(s).isEqualTo(new AnkiScheduler.State(0, 0, 130));
    }

    @Test
    void punchStreaks() {
        BootcampRes.PunchStats stats = BootcampService.calcPunchStats(punches(0, 1, 4, 5, 6), TODAY);
        assertThat(stats.totalDays()).isEqualTo(5);
        assertThat(stats.currentStreak()).isEqualTo(2);
        assertThat(stats.longestStreak()).isEqualTo(3);
        assertThat(stats.punchedToday()).isTrue();

        assertThat(BootcampService.calcPunchStats(punches(1, 2), TODAY).currentStreak()).isEqualTo(2);
        assertThat(BootcampService.calcPunchStats(punches(2, 3), TODAY).currentStreak()).isZero();
        assertThat(BootcampService.calcPunchStats(List.of(), TODAY).currentStreak()).isZero();
    }

    @Test
    void ankiStatsCountOnlyAvailableCards() {
        List<AnkiCard> cards = List.of(card(1), card(2), card(3));
        Map<Integer, AnkiProgress> progress = Map.of(
                2, progress(TODAY.minusDays(1), 3, TODAY.minusDays(4)),
                3, progress(TODAY.plusDays(30), 30, TODAY),
                9, progress(TODAY, 1, TODAY));
        assertThat(BootcampService.calcAnkiStats(cards, progress, TODAY))
                .isEqualTo(new BootcampRes.AnkiStats(3, 1, 1, 1, 1, 1, 2, 50, 67));
    }

    @Test
    void examDateFallsBackToMatchingPaperCategory() {
        LocalDate campDate = LocalDate.of(2027, 6, 1);
        LocalDate cateDate = LocalDate.of(2027, 5, 23);
        Map<String, LocalDate> cates = Map.of("系统架构设计师", cateDate);
        assertThat(BootcampService.resolveExamDate(campDate, "系统架构设计师", "系统架构设计师", cates)).isEqualTo(campDate);
        assertThat(BootcampService.resolveExamDate(null, "系统架构设计师", "别的标题", cates)).isEqualTo(cateDate);
        assertThat(BootcampService.resolveExamDate(null, "", "系统架构设计师", cates)).isEqualTo(cateDate);
        assertThat(BootcampService.resolveExamDate(null, "操作系统", "操作系统冲刺营", cates)).isNull();
    }

    @Test
    void articleProgressStaysBelowCompleteUntilEveryArticleIsLearned() {
        assertThat(BootcampService.articleProgress(0, 2)).isZero();
        assertThat(BootcampService.articleProgress(1, 2)).isEqualTo(50);
        assertThat(BootcampService.articleProgress(2, 2)).isEqualTo(100);
        assertThat(BootcampService.articleProgress(0, 0)).isZero();
    }

    @Test
    void adminEndpointsRequireSeededAuthCodes() throws Exception {
        for (String script : List.of("../upgrade/init.sql")) {
            String sql = Files.readString(Path.of(script));
            for (Class<?> c : List.of(BootcampAdminController.class, LearnCardAdminController.class)) {
                for (Method m : endpoints(c)) {
                    FcCheckAuth auth = m.getAnnotation(FcCheckAuth.class);
                    assertThat(auth).as(m.getName()).isNotNull();
                    for (String code : auth.values()) {
                        assertThat(sql).contains("'" + code + "'");
                    }
                }
            }
            assertThat(sql).contains("'user:bindBootcamp'");
            assertThat(sql).contains("'bootcamp'");
            assertThat(sql).contains("owner_type = 'bootcamp'");
        }
        for (String name : List.of("bootcampOptions", "listBootcamps", "saveBootcamps")) {
            Method m = Arrays.stream(UserController.class.getDeclaredMethods())
                    .filter(x -> x.getName().equals(name)).findFirst().orElseThrow();
            FcCheckAuth auth = m.getAnnotation(FcCheckAuth.class);
            assertThat(auth).as(name).isNotNull();
            assertThat(auth.values()).contains("user:bindBootcamp");
        }
    }

    @Test
    void seedBindsTesterToOfficialCamps() throws Exception {
        String sql = Files.readString(Path.of("../upgrade/seed.sql"));
        assertThat(sql).contains("dev-wx-mock-tester", "信息系统项目管理师", "系统分析师");
        assertThat(sql).contains("peer（dev-wx-mock-peer）不写入正式营绑定");
    }

    @Test
    void studyEndpointsRequireLogin() {
        for (Class<?> c : List.of(BootcampStudyController.class, BootcampAdminController.class, LearnCardAdminController.class)) {
            assertThat(c.isAnnotationPresent(FcNotCheckLogin.class)).isFalse();
            assertThat(endpoints(c)).isNotEmpty().noneMatch(m -> m.isAnnotationPresent(FcNotCheckLogin.class));
        }
    }

    private static List<Method> endpoints(Class<?> c) {
        return Arrays.stream(c.getDeclaredMethods())
                .filter(m -> AnnotatedElementUtils.hasAnnotation(m, RequestMapping.class)).toList();
    }

    private static List<PunchRecord> punches(int... daysAgo) {
        return Arrays.stream(daysAgo).mapToObj(d -> {
            PunchRecord r = new PunchRecord();
            r.setPunchDate(TODAY.minusDays(d));
            return r;
        }).toList();
    }

    private static AnkiCard card(int id) {
        AnkiCard c = new AnkiCard();
        c.setId(id);
        return c;
    }

    private static AnkiProgress progress(LocalDate due, int interval, LocalDate last) {
        AnkiProgress p = new AnkiProgress();
        p.setDueDate(due);
        p.setIntervalDays(interval);
        p.setLastReviewTime(last.atTime(10, 0));
        return p;
    }
}
