package cn.fangcai.blog.uitls;

import cn.fangcai.common.model.enums.FcErrorCodeEnum;
import cn.fangcai.common.model.exception.FcBusinessException;
import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;

import java.util.*;

/**
 * 选择题的选项编解码、答案规范化与判分。
 * 答案统一保存为按字母排序、逗号分隔的形式，如 "A" 或 "A,C"。多选题必须完全一致才算正确。
 */
public final class ChoiceGrader {

    public static final int ESSAY = 0;
    public static final int SINGLE = 1;
    public static final int MULTIPLE = 2;

    public static final int WRONG = 0;
    public static final int CORRECT = 1;
    public static final int UNGRADED = 2;

    public static final int MIN_OPTIONS = 2;
    public static final int MAX_OPTIONS = 8;
    public static final int MAX_OPTION_LENGTH = 500;

    private static final ObjectMapper MAPPER = new ObjectMapper();

    private ChoiceGrader() {
    }

    public static boolean isChoice(Integer type) {
        return type != null && (type == SINGLE || type == MULTIPLE);
    }

    /** 解析已保存的选项；内容损坏时返回空列表，该题将无法作答 */
    public static List<String> parseOptions(String json) {
        if (json == null || json.isBlank()) {
            return List.of();
        }
        try {
            List<String> options = MAPPER.readValue(json, new TypeReference<List<String>>() {
            });
            return options == null ? List.of() : options.stream().map(o -> o == null ? "" : o).toList();
        } catch (JsonProcessingException e) {
            return List.of();
        }
    }

    /** 校验并序列化后台提交的选项 */
    public static String encodeOptions(List<String> options) {
        if (options == null || options.size() < MIN_OPTIONS || options.size() > MAX_OPTIONS) {
            throw bad("选项数量需在 " + MIN_OPTIONS + " 到 " + MAX_OPTIONS + " 个之间");
        }
        List<String> cleaned = new ArrayList<>();
        for (String o : options) {
            String text = o == null ? "" : o.trim();
            if (text.isEmpty()) {
                throw bad("选项内容不能为空");
            }
            if (text.length() > MAX_OPTION_LENGTH) {
                throw bad("每个选项不能超过 " + MAX_OPTION_LENGTH + " 字");
            }
            cleaned.add(text);
        }
        try {
            return MAPPER.writeValueAsString(cleaned);
        } catch (JsonProcessingException e) {
            throw new IllegalStateException(e);
        }
    }

    /**
     * 规范化答案。
     *
     * @param strictMultiple 为 true 时多选题至少选两项（用于设置正确答案）
     */
    public static String normalize(int type, int optionCount, String answer, boolean strictMultiple) {
        if (answer == null || answer.isBlank()) {
            throw bad("请选择答案");
        }
        if (answer.length() > 64) {
            throw bad("答案格式无效");
        }
        SortedSet<String> keys = new TreeSet<>();
        for (String part : answer.split(",", -1)) {
            String key = part.trim().toUpperCase(Locale.ROOT);
            if (key.length() != 1 || key.charAt(0) < 'A' || key.charAt(0) >= 'A' + Math.min(optionCount, MAX_OPTIONS)) {
                throw bad("答案中包含不存在的选项");
            }
            keys.add(key);
        }
        if (type == SINGLE && keys.size() != 1) {
            throw bad("单选题只能选择一个选项");
        }
        if (type == MULTIPLE && strictMultiple && keys.size() < 2) {
            throw bad("多选题至少需要两个正确选项");
        }
        return String.join(",", keys);
    }

    /** 已保存的正确答案是否可用于判分 */
    public static String validKey(Integer type, String optionsJson, String correctAnswer) {
        if (!isChoice(type)) {
            return null;
        }
        int count = parseOptions(optionsJson).size();
        if (count < MIN_OPTIONS) {
            return null;
        }
        try {
            return normalize(type, count, correctAnswer, false);
        } catch (FcBusinessException e) {
            return null;
        }
    }

    public static int grade(String normalizedAnswer, String normalizedKey) {
        return normalizedKey.equals(normalizedAnswer) ? CORRECT : WRONG;
    }

    private static FcBusinessException bad(String msg) {
        return new FcBusinessException(FcErrorCodeEnum.BAD_REQUEST, msg);
    }
}
