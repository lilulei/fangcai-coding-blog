package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.core.mapper.SiteConfigMapper;
import cn.fangcai.blog.core.model.entity.SiteConfig;
import cn.fangcai.blog.core.model.res.community.CommunityRes;
import cn.fangcai.blog.uitls.PlainText;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.util.*;

import static cn.fangcai.blog.core.service.impl.BootcampSupport.badRequest;

/**
 * 通用配置。配置项、类型、范围和默认值在代码中声明，数据库只保存管理员修改过的值。
 */
@Service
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
        STORAGE_TYPE("storage.type", "文件存储", "存储位置", "新上传文件的存储位置，只能是 local、minio 或 oss。已上传文件仍从原位置读取。后台保存的值优先于环境变量", "text", "local", 0, 8),
        STORAGE_LOCAL_DIR("storage.local.dir", "文件存储", "本地目录", "local 存储使用的目录。留空并保存前，显示当前实际目录。后台保存的值优先于启动参数 blog-app-config.media-dir。修改目录不会搬迁已有文件", "text", "", 0, 240),
        STORAGE_MINIO_ENDPOINT("storage.minio.endpoint", "文件存储", "MinIO 地址", "MinIO endpoint，例如 http://127.0.0.1:9000。后台保存的值优先；未保存时使用环境变量 FANGCAI_MINIO_ENDPOINT", "text", "", 0, 240),
        STORAGE_MINIO_ACCESS_KEY("storage.minio.accessKey", "文件存储", "MinIO Access Key", "后台保存的值优先；未保存时使用环境变量 FANGCAI_MINIO_ACCESS_KEY", "text", "", 0, 200),
        STORAGE_MINIO_SECRET_KEY("storage.minio.secretKey", "文件存储", "MinIO Secret Key", "密钥不回显。留空保存表示不修改。后台保存的值优先；未保存时使用环境变量 FANGCAI_MINIO_SECRET_KEY", "secret", "", 0, 200),
        STORAGE_MINIO_BUCKET("storage.minio.bucket", "文件存储", "MinIO Bucket", "后台保存的值优先；未保存时使用环境变量 FANGCAI_MINIO_BUCKET", "text", "", 0, 120),
        STORAGE_MINIO_PUBLIC_URL("storage.minio.publicUrl", "文件存储", "MinIO 对外访问地址", "可选。填写后，新上传文件返回该地址下的链接；留空则仍通过本站地址读取", "text", "", 0, 240),
        STORAGE_OSS_ENDPOINT("storage.oss.endpoint", "文件存储", "OSS 地址", "OSS endpoint。后台保存的值优先；未保存时使用环境变量 FANGCAI_OSS_ENDPOINT", "text", "", 0, 240),
        STORAGE_OSS_ACCESS_KEY_ID("storage.oss.accessKeyId", "文件存储", "OSS Access Key ID", "后台保存的值优先；未保存时使用环境变量 FANGCAI_OSS_ACCESS_KEY_ID", "text", "", 0, 200),
        STORAGE_OSS_ACCESS_KEY_SECRET("storage.oss.accessKeySecret", "文件存储", "OSS Access Key Secret", "密钥不回显。留空保存表示不修改。后台保存的值优先；未保存时使用环境变量 FANGCAI_OSS_ACCESS_KEY_SECRET", "secret", "", 0, 200),
        STORAGE_OSS_BUCKET("storage.oss.bucket", "文件存储", "OSS Bucket", "后台保存的值优先；未保存时使用环境变量 FANGCAI_OSS_BUCKET", "text", "", 0, 120),
        STORAGE_OSS_PUBLIC_URL("storage.oss.publicUrl", "文件存储", "OSS 对外访问地址", "可选。填写后，新上传文件返回该地址下的链接；留空则仍通过本站地址读取", "text", "", 0, 240);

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
                case "secret" -> {
                    if (v.length() > max) {
                        throw badRequest(label + "不能超过 " + max + " 字");
                    }
                    return v;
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
    private final String localDir;
    private final Map<Item, String> envFallback;

    public SiteConfigService(SiteConfigMapper mapper,
                             @Value("${blog-app-config.media-dir:./media-files}") String localDir,
                             @Value("${blog-app-config.storage.minio.endpoint:}") String minioEndpoint,
                             @Value("${blog-app-config.storage.minio.access-key:}") String minioAccessKey,
                             @Value("${blog-app-config.storage.minio.secret-key:}") String minioSecretKey,
                             @Value("${blog-app-config.storage.minio.bucket:}") String minioBucket,
                             @Value("${blog-app-config.storage.oss.endpoint:}") String ossEndpoint,
                             @Value("${blog-app-config.storage.oss.access-key-id:}") String ossAccessKeyId,
                             @Value("${blog-app-config.storage.oss.access-key-secret:}") String ossAccessKeySecret,
                             @Value("${blog-app-config.storage.oss.bucket:}") String ossBucket) {
        this.mapper = mapper;
        this.localDir = localDir;
        this.envFallback = new EnumMap<>(Item.class);
        envFallback.put(Item.STORAGE_MINIO_ENDPOINT, blankToEmpty(minioEndpoint));
        envFallback.put(Item.STORAGE_MINIO_ACCESS_KEY, blankToEmpty(minioAccessKey));
        envFallback.put(Item.STORAGE_MINIO_SECRET_KEY, blankToEmpty(minioSecretKey));
        envFallback.put(Item.STORAGE_MINIO_BUCKET, blankToEmpty(minioBucket));
        envFallback.put(Item.STORAGE_OSS_ENDPOINT, blankToEmpty(ossEndpoint));
        envFallback.put(Item.STORAGE_OSS_ACCESS_KEY_ID, blankToEmpty(ossAccessKeyId));
        envFallback.put(Item.STORAGE_OSS_ACCESS_KEY_SECRET, blankToEmpty(ossAccessKeySecret));
        envFallback.put(Item.STORAGE_OSS_BUCKET, blankToEmpty(ossBucket));
    }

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
        return Arrays.stream(Item.values()).map(i -> {
            boolean secret = "secret".equals(i.type);
            String shown = secret ? "" : displayValue(i, values);
            return new CommunityRes.ConfigItem(i.key, i.group, i.label, i.desc, i.type, shown,
                    secret ? "" : defaultShown(i), i.min, i.max, values.map().containsKey(i),
                    secret, secret && !effective(i, values).isBlank());
        }).toList();
    }

    /** 后台已保存的非空值优先，否则使用环境变量或启动参数 */
    public String effective(Item item) {
        return effective(item, values());
    }

    public void save(String key, String value, Integer operator) {
        Item item = find(key);
        String normalized = item.normalize(value == null ? "" : value);
        if (item == Item.STORAGE_TYPE && !normalized.equals("local") && !normalized.equals("minio") && !normalized.equals("oss")) {
            throw badRequest("存储位置只能是 local、minio 或 oss");
        }
        if ("secret".equals(item.type) && normalized.isBlank()) {
            return;
        }
        if (item == Item.STORAGE_LOCAL_DIR) {
            normalized = checkLocalDir(normalized);
        }
        if (item == Item.STORAGE_MINIO_PUBLIC_URL || item == Item.STORAGE_OSS_PUBLIC_URL) {
            normalized = checkPublicUrl(normalized);
        }
        mapper.upsert(item.key, normalized, operator);
    }

    public void reset(String key) {
        mapper.delete(Wrappers.<SiteConfig>lambdaQuery().eq(SiteConfig::getConfigKey, find(key).key));
    }

    private String displayValue(Item item, Values values) {
        if (item == Item.STORAGE_LOCAL_DIR) {
            String saved = values.map().getOrDefault(item, "");
            return saved.isBlank() ? localDir : saved;
        }
        if (values.map().containsKey(item) && !values.text(item).isBlank()) {
            return values.text(item);
        }
        return envFallback.getOrDefault(item, item.def);
    }

    private String defaultShown(Item item) {
        if (item == Item.STORAGE_LOCAL_DIR) {
            return localDir;
        }
        return item.def;
    }

    private String effective(Item item, Values values) {
        if (item == Item.STORAGE_LOCAL_DIR) {
            String saved = values.map().getOrDefault(item, "");
            return saved.isBlank() ? localDir : saved;
        }
        if (values.map().containsKey(item) && !values.text(item).isBlank()) {
            return values.text(item);
        }
        String env = envFallback.getOrDefault(item, "");
        return env.isBlank() ? item.def : env;
    }

    private static String checkLocalDir(String dir) {
        if (dir.isBlank()) {
            throw badRequest("本地目录不能为空");
        }
        if (dir.contains("\0")) {
            throw badRequest("本地目录无效");
        }
        return dir;
    }

    private static String checkPublicUrl(String url) {
        if (url.isBlank()) {
            return "";
        }
        if (!url.startsWith("http://") && !url.startsWith("https://")) {
            throw badRequest("对外访问地址需以 http:// 或 https:// 开头");
        }
        return url.endsWith("/") ? url.substring(0, url.length() - 1) : url;
    }

    private static String blankToEmpty(String s) {
        return s == null ? "" : s.trim();
    }

    private static Item find(String key) {
        return Arrays.stream(Item.values()).filter(i -> i.key.equals(key)).findFirst()
                .orElseThrow(() -> badRequest("配置项不存在"));
    }
}
