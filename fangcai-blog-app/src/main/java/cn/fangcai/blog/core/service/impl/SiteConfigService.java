package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.core.mapper.SiteConfigMapper;
import cn.fangcai.blog.core.model.entity.SiteConfig;
import cn.fangcai.blog.core.model.res.community.CommunityRes;
import cn.fangcai.blog.uitls.PlainText;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.*;

import static cn.fangcai.blog.core.service.impl.BootcampSupport.badRequest;

/**
 * 通用配置。配置项、类型、范围和默认值在代码中声明，数据库只保存管理员修改过的值。
 */
@Service
@RequiredArgsConstructor
public class SiteConfigService {

    public enum Item {
        COMMENT_ENABLED("comment.enabled", "评论", "开放评论", "关闭后用户不能发表新评论，已有评论仍可查看", "bool", "true", 0, 0),
        COMMENT_REVIEW("comment.review", "评论", "评论先审后发", "开启后新评论需管理员审核通过才公开", "bool", "false", 0, 0),
        COMMENT_MAX_LENGTH("comment.maxLength", "评论", "评论最大字数", "单条评论允许的最大字数", "int", "500", 20, 1000),
        COMMENT_NOTICE("comment.notice", "评论", "评论区提示", "显示在评论输入框上方，留空则不显示", "text", "", 0, 100),
        POINTS_CHECKIN("points.checkin", "积分", "每日签到积分", "设为 0 表示停止发放", "int", "5", 0, 1000),
        POINTS_PUNCH("points.punch", "积分", "训练营打卡积分", "设为 0 表示停止发放", "int", "5", 0, 1000),
        POINTS_LEARN_CARD("points.learnCard", "积分", "学完知识卡片积分", "设为 0 表示停止发放", "int", "2", 0, 1000),
        POINTS_DAILY_PRACTICE("points.dailyPractice", "积分", "完成每日一练积分", "设为 0 表示停止发放", "int", "10", 0, 1000),
        POINTS_COMMENT("points.comment", "积分", "发表评论积分", "设为 0 表示停止发放", "int", "1", 0, 1000),
        MIND_MAP_LIMIT("mindMap.limit", "思维导图", "每人导图上限", "每个用户最多可创建的思维导图数量", "int", "50", 1, 500),
        STORAGE_TYPE("storage.type", "文件存储", "存储位置", "新上传文件的存储位置，只能是 local、minio 或 oss。已上传文件仍从原位置读取。MinIO 和 OSS 的地址与密钥只从环境变量读取", "text", "local", 0, 8);

        final String key, group, label, desc, type, def;
        final int min, max;

        Item(String key, String group, String label, String desc, String type, String def, int min, int max) {
            this.key = key;
            this.group = group;
            this.label = label;
            this.desc = desc;
            this.type = type;
            this.def = def;
            this.min = min;
            this.max = max;
        }

        /** 校验并规范化配置值 */
        String normalize(String raw) {
            String v = PlainText.line(raw);
            switch (type) {
                case "bool" -> {
                    if (!v.equals("true") && !v.equals("false")) {
                        throw badRequest(label + "只能是开启或关闭");
                    }
                    return v;
                }
                case "int" -> {
                    int n = v.matches("\\d{1,6}") ? Integer.parseInt(v) : -1;
                    if (n < min || n > max) {
                        throw badRequest(label + "需为 " + min + " 到 " + max + " 之间的整数");
                    }
                    return String.valueOf(n);
                }
                default -> {
                    if (v.length() > max) {
                        throw badRequest(label + "不能超过 " + max + " 字");
                    }
                    return v;
                }
            }
        }
    }

    public record Values(Map<Item, String> map) {
        public String text(Item item) {
            return map.getOrDefault(item, item.def);
        }

        public int number(Item item) {
            return Integer.parseInt(text(item));
        }

        public boolean on(Item item) {
            return Boolean.parseBoolean(text(item));
        }
    }

    private final SiteConfigMapper mapper;

    public Values values() {
        Map<String, String> stored = new HashMap<>();
        mapper.selectList(null).forEach(c -> stored.put(c.getConfigKey(), c.getConfigValue()));
        Map<Item, String> map = new EnumMap<>(Item.class);
        for (Item item : Item.values()) {
            if (stored.containsKey(item.key)) {
                try {
                    map.put(item, item.normalize(stored.get(item.key)));
                } catch (RuntimeException e) {
                    // 库中的非法值按默认值处理
                }
            }
        }
        return new Values(map);
    }

    public List<CommunityRes.ConfigItem> list() {
        Values values = values();
        return Arrays.stream(Item.values()).map(i -> new CommunityRes.ConfigItem(i.key, i.group, i.label, i.desc,
                i.type, values.text(i), i.def, i.min, i.max, values.map().containsKey(i))).toList();
    }

    public void save(String key, String value, Integer operator) {
        Item item = find(key);
        String normalized = item.normalize(value);
        if (item == Item.STORAGE_TYPE && !normalized.equals("local") && !normalized.equals("minio") && !normalized.equals("oss")) {
            throw badRequest("存储位置只能是 local、minio 或 oss");
        }
        mapper.upsert(item.key, normalized, operator);
    }

    public void reset(String key) {
        mapper.delete(Wrappers.<SiteConfig>lambdaQuery().eq(SiteConfig::getConfigKey, find(key).key));
    }

    private static Item find(String key) {
        return Arrays.stream(Item.values()).filter(i -> i.key.equals(key)).findFirst()
                .orElseThrow(() -> badRequest("配置项不存在"));
    }
}
