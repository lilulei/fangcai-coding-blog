package cn.fangcai.blog.core.model.res.bootcamp;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

/**
 * 训练营模块的响应对象。
 */
public final class BootcampRes {

    private BootcampRes() {
    }

    public record Option(Integer id, String title) {
    }

    /**
     * @param examDaysLeft 距考试天数，未设置考试日期时为 null，已过期为负数
     * @param joined       当前用户是否已加入
     * @param learnedCount 当前用户已学完的卡片数
     */
    public record Bootcamp(Integer id, String title, String summary, String examName, LocalDate examDate,
                           Long examDaysLeft, Integer dailyCardCount, int cardCount, int memberCount,
                           boolean joined, int learnedCount, LocalDateTime lastActiveTime,
                           String picture, String examTag, String subjectTag, String campType,
                           LocalDate startDate, LocalDate endDate, boolean ankiAllowed) {
    }

    /**
     * @param started  已开始学习但尚未学完
     * @param category 为空表示未归类
     */
    public record Card(Integer id, Integer bootcampId, Integer articleId, String title, String summary,
                       boolean learned, boolean started, String category, LocalDate planDate, Integer estMinutes,
                       String audioUrl) {
    }

    public record CardDetail(Integer id, Integer bootcampId, String bootcampTitle, Integer articleId,
                             String articleTitle, String title, String summary, String content,
                             boolean learned, LocalDateTime learnedTime, Option prev, Option next, String category, LocalDate planDate,
                             Integer estMinutes, int readPercent, Integer firstAccuracy, String firstScore,
                             int studySeconds, int practiceCount, List<Card> siblings, String ankiStatus,
                             Integer ankiCardId, boolean ankiDue, String ankiState, int ankiDueCount, int ankiNewCount,
                             List<TutorialArticle> articles, Integer articleReadCt,
                             String audioUrl, Integer paperId, String ankiFront) {
    }

    public record TutorialArticle(Integer id, String title, Integer limitType, boolean learned, int readPercent) {
        public TutorialArticle(Integer id, String title, Integer limitType) {
            this(id, title, limitType, false, 0);
        }
    }

    public record PunchFeedItem(Integer id, Integer userId, String nickName, String avatarStr, LocalDate punchDate,
                                LocalDateTime time, String summary, String note, String difficulty,
                                Integer learnCardId, String cardTitle, String bootcampTitle,
                                Integer firstAccuracy, String firstScore, Integer studySeconds, Integer practiceCount) {
    }

    public record PunchRank(Integer userId, String nickName, String avatarStr, int times) {
    }

    public record PunchFeed(Integer bootcampId, String bootcampTitle, List<PunchFeedItem> items,
                            List<PunchRank> ranking, LearnStats mine) {
    }

    public record Tutorial(Integer bootcampId, String bootcampTitle, String courseTitle, List<TutorialArticle> articles) {
    }

    public record LearnStats(int total, int learned, int unlearned, int learnedToday, int percent, int studySeconds) {
    }

    /**
     * @param learnedCount  至少复习过一次的卡片数
     * @param masteryRate   已掌握 / 已学习，百分比
     * @param progressRate  已学习 / 总数，百分比
     */
    public record AnkiStats(int total, int newCount, int dueCount, int learningCount, int masteredCount,
                            int reviewedToday, int learnedCount, int masteryRate, int progressRate) {
    }

    public record PunchItem(LocalDate punchDate, String note) {
    }

    public record PunchStats(int totalDays, int currentStreak, int longestStreak, boolean punchedToday,
                             List<PunchItem> records) {
    }

    /**
     * @param nextIntervals 四种评分（忘记、困难、记得、简单）对应的下次间隔天数
     */
    public record AnkiItem(Integer id, Integer learnCardId, String front, String back, boolean newCard,
                           List<Integer> nextIntervals, String queue) {
    }

    public record AnkiQueue(Integer bootcampId, String bootcampTitle, AnkiStats stats, List<AnkiItem> cards,
                            int newLimit, int reviewLimit, int newRemaining, int reviewRemaining,
                            int learningDue, int reviewDue) {
    }

    public record AnkiResult(Integer ankiCardId, int intervalDays, LocalDate dueDate, AnkiItem requeued) {
    }

    public record AdminBootcamp(Integer id, String title, String summary, String picture, Integer courseId, String courseTitle,
                                String examName, LocalDate examDate, Integer dailyCardCount, Integer status,
                                Integer orderNum, int cardCount, int memberCount, LocalDateTime updateTime,
                                String subjectTag) {
    }

    public record AdminCard(Integer id, Integer bootcampId, String bootcampTitle, Integer articleId, String title,
                            String summary, String content, Integer status, Integer orderNum,
                            String ankiFront, String ankiBack, LocalDateTime updateTime,
                            String category, LocalDate planDate, Integer estMinutes, List<Integer> articleIds,
                            String examSubject) {
    }
}
