package cn.fangcai.blog.uitls;

import java.util.LinkedHashSet;
import java.util.Locale;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** 从 Markdown 中找出本站上传文件的存储名。 */
public final class MediaMarkdown {

    private static final Pattern STORED = Pattern.compile(
            "[0-9a-f]{32}\\.(?:png|jpg|gif|webp|pdf|docx|doc|txt|md|mp4|webm)", Pattern.CASE_INSENSITIVE);

    private MediaMarkdown() {
    }

    public static Set<String> storedNames(String markdown) {
        Set<String> names = new LinkedHashSet<>();
        if (markdown == null || markdown.isBlank()) {
            return names;
        }
        Matcher m = STORED.matcher(markdown);
        while (m.find()) {
            names.add(m.group().toLowerCase(Locale.ROOT));
        }
        return names;
    }
}
