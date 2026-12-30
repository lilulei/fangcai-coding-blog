package cn.fangcai.blog.uitls;

import java.util.regex.Pattern;

/**
 * 用户输入的纯文本处理。内容按原文保存，前端一律以文本节点渲染；
 * 这里清理控制字符，并拦截评论中的可执行标记。
 */
public final class PlainText {

    /** 保留换行和制表符，去掉其余控制字符与双向文本覆盖字符 */
    private static final Pattern CONTROL = Pattern.compile("[\\p{Cc}&&[^\\n\\t]]|[\\u202A-\\u202E\\u2066-\\u2069]");
    private static final Pattern BLANK_LINES = Pattern.compile("\\n{3,}");
    private static final Pattern ACTIVE_MARKUP = Pattern.compile(
            "<\\s*/?\\s*(script|iframe|frame|object|embed|svg|math|style|link|meta|base|form|img|video|audio|body|html|input|details|marquee)\\b[^>]*>"
                    + "|<[a-z][^>]*[\\s/\"']on[a-z]+\\s*="
                    + "|<[a-z][^>]*(javascript|vbscript)\\s*:",
            Pattern.CASE_INSENSITIVE);

    private PlainText() {
    }

    public static String clean(String s) {
        if (s == null) {
            return "";
        }
        String out = CONTROL.matcher(s.replace("\r\n", "\n").replace('\r', '\n')).replaceAll("");
        return BLANK_LINES.matcher(out).replaceAll("\n\n").strip();
    }

    /** 单行文本 */
    public static String line(String s) {
        return clean(s).replaceAll("[\\n\\t]+", " ");
    }

    public static boolean hasActiveMarkup(String s) {
        return s != null && ACTIVE_MARKUP.matcher(s).find();
    }

    /** 截断且不拆开代理对 */
    public static String abbreviate(String s, int max) {
        if (s == null || s.length() <= max) {
            return s == null ? "" : s;
        }
        int end = max - 1;
        if (Character.isHighSurrogate(s.charAt(end - 1))) {
            end--;
        }
        return s.substring(0, end) + "…";
    }
}
