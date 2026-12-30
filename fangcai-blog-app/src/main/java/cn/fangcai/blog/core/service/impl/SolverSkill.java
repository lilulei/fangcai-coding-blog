package cn.fangcai.blog.core.service.impl;

import java.util.ArrayList;
import java.util.List;

/**
 * 按后台保存的触发规则判断本次套用哪份模板。
 * 模板正文不写在这里，调用方从数据库读取。
 */
final class SolverSkill {

    static final String KEYWORD = "keyword";
    static final String EXPLAIN_CURRENT = "explain_current";

    record Rule(String mode, String ruleText, String code, String name, String content) {
    }

    record Hit(String code, String name, String content) {
    }

    private SolverSkill() {
    }

    static Hit match(String raw, List<Rule> rules) {
        String text = raw == null ? "" : raw.strip();
        if (text.isEmpty() || rules == null) {
            return null;
        }
        for (Rule rule : rules) {
            if (rule == null || rule.content() == null || rule.content().isBlank()) {
                continue;
            }
            if (KEYWORD.equals(rule.mode()) && explicit(text, rule.ruleText())) {
                return new Hit(rule.code(), rule.name(), rule.content());
            }
            if (EXPLAIN_CURRENT.equals(rule.mode()) && asksToExplainCurrent(text, rule.ruleText())) {
                return new Hit(rule.code(), rule.name(), rule.content());
            }
        }
        return null;
    }

    /**
     * 讲解当前题：去掉空白和标点后，按规则文本里的说法清单判断。
     * 规则文本每行一项，前缀为 当前题、讲解请求、排除、单点、短请求上限。
     */
    static boolean asksToExplainCurrent(String text, String ruleText) {
        ExplainRule rule = ExplainRule.parse(ruleText);
        String n = normalize(text);
        if (n.isEmpty() || containsAny(n, rule.exclude) || containsAny(n, rule.narrow)) {
            return false;
        }
        if (!containsAny(n, rule.requests)) {
            return false;
        }
        if (containsAny(n, rule.current)) {
            return true;
        }
        return n.length() <= rule.shortLimit && shortExplain(n, rule.requests);
    }

    private static boolean shortExplain(String n, List<String> requests) {
        String body = n;
        for (String prefix : new String[]{"麻烦你", "请你", "帮我", "给我", "麻烦", "请"}) {
            if (body.startsWith(prefix)) {
                body = body.substring(prefix.length());
                break;
            }
        }
        for (String request : requests) {
            if (body.equals(request) || body.equals(request + "一下") || body.equals(request + "下")
                    || body.equals(request + "一遍")) {
                return true;
            }
        }
        return false;
    }

    /**
     * 关键字：整句就是规则里的关键字；或关键字开头，后面紧跟空白、标点或语气词。
     * 也可在前面加上请、请你、帮我、麻烦。
     */
    static boolean explicit(String text, String keyword) {
        String key = keyword == null ? "" : keyword.strip();
        if (key.isEmpty()) {
            return false;
        }
        String body = stripPrefix(text);
        if (!body.startsWith(key)) {
            return false;
        }
        String rest = body.substring(key.length());
        if (rest.isEmpty()) {
            return true;
        }
        char first = rest.charAt(0);
        if (Character.isWhitespace(first) || isPunct(first)) {
            return true;
        }
        return rest.startsWith("一下") || rest.startsWith("吧") || rest.startsWith("啊") || rest.startsWith("呀");
    }

    private static String stripPrefix(String text) {
        for (String prefix : new String[]{"请你", "帮我", "麻烦", "请"}) {
            if (text.startsWith(prefix)) {
                return text.substring(prefix.length()).strip();
            }
        }
        return text;
    }

    private static String normalize(String text) {
        StringBuilder out = new StringBuilder();
        for (int i = 0; i < text.length(); i++) {
            char c = text.charAt(i);
            if (!Character.isWhitespace(c) && !isPunct(c)) {
                out.append(c);
            }
        }
        return out.toString();
    }

    private static boolean containsAny(String text, List<String> parts) {
        for (String part : parts) {
            if (!part.isEmpty() && text.contains(part)) {
                return true;
            }
        }
        return false;
    }

    private static boolean isPunct(char c) {
        return "，。！？、：；…,.!?:;~～".indexOf(c) >= 0;
    }

    private record ExplainRule(List<String> current, List<String> requests, List<String> exclude, List<String> narrow,
                               int shortLimit) {
        static ExplainRule parse(String ruleText) {
            List<String> current = new ArrayList<>();
            List<String> requests = new ArrayList<>();
            List<String> exclude = new ArrayList<>();
            List<String> narrow = new ArrayList<>();
            int shortLimit = 16;
            if (ruleText != null) {
                for (String line : ruleText.split("\\R")) {
                    String row = line.strip();
                    int split = indexOfColon(row);
                    if (split < 0) {
                        continue;
                    }
                    String key = row.substring(0, split).strip();
                    String value = row.substring(split + 1).strip();
                    if ("当前题".equals(key)) {
                        current.addAll(splitList(value));
                    } else if ("讲解请求".equals(key)) {
                        requests.addAll(splitList(value));
                    } else if ("排除".equals(key)) {
                        exclude.addAll(splitList(value));
                    } else if ("单点".equals(key)) {
                        narrow.addAll(splitList(value));
                    } else if ("短请求上限".equals(key)) {
                        try {
                            shortLimit = Math.max(1, Integer.parseInt(value));
                        } catch (NumberFormatException ignored) {
                            shortLimit = 16;
                        }
                    }
                }
            }
            return new ExplainRule(current, requests, exclude, narrow, shortLimit);
        }

        private static int indexOfColon(String row) {
            int a = row.indexOf(':');
            int b = row.indexOf('：');
            if (a < 0) {
                return b;
            }
            if (b < 0) {
                return a;
            }
            return Math.min(a, b);
        }

        private static List<String> splitList(String value) {
            List<String> out = new ArrayList<>();
            for (String part : value.split("[,，]")) {
                String item = part.strip();
                if (!item.isEmpty()) {
                    out.add(item);
                }
            }
            return out;
        }
    }
}
