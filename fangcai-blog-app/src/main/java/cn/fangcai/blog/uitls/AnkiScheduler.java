package cn.fangcai.blog.uitls;

/**
 * 简化的 SM-2 间隔重复算法。难度系数以 100 倍整数保存。
 */
public final class AnkiScheduler {

    public static final int AGAIN = 1;
    public static final int HARD = 2;
    public static final int GOOD = 3;
    public static final int EASY = 4;

    public static final int DEFAULT_EASE = 250;
    public static final int MASTERED_DAYS = 21;
    private static final int MIN_EASE = 130;
    private static final int MAX_EASE = 350;
    private static final int MAX_INTERVAL = 365;

    public record State(int repetitions, int intervalDays, int easeFactor) {
        public static final State NEW = new State(0, 0, DEFAULT_EASE);
    }

    private AnkiScheduler() {
    }

    public static State next(State state, int rating) {
        int reps = state.repetitions();
        int interval = state.intervalDays();
        int ease = state.easeFactor();
        switch (rating) {
            case AGAIN:
                // 当天重新复习
                return new State(0, 0, Math.max(MIN_EASE, ease - 20));
            case HARD:
                return new State(reps + 1, cap(reps == 0 ? 1 : Math.max(interval + 1, scale(interval, 120))),
                        Math.max(MIN_EASE, ease - 15));
            case GOOD:
                return new State(reps + 1, cap(good(reps, interval, ease)), ease);
            case EASY:
                int easy = reps == 0 ? 4 : Math.max(good(reps, interval, ease) + 1, scale(good(reps, interval, ease), 130));
                return new State(reps + 1, cap(easy), Math.min(MAX_EASE, ease + 15));
            default:
                throw new IllegalArgumentException("invalid rating: " + rating);
        }
    }

    private static int good(int reps, int interval, int ease) {
        if (reps == 0) {
            return 2;
        }
        if (reps == 1) {
            return Math.max(interval + 1, 5);
        }
        return Math.max(interval + 1, scale(interval, ease));
    }

    private static int scale(int days, int percent) {
        return (int) Math.round(days * percent / 100.0);
    }

    private static int cap(int days) {
        return Math.min(days, MAX_INTERVAL);
    }
}
