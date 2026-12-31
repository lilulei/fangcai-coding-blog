package cn.fangcai.blog.core.service.impl;

import cn.fangcai.common.model.dto.FcPageRes;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Pattern;

import static cn.fangcai.blog.core.service.impl.BootcampSupport.badRequest;

/**
 * 后台来源目录、按来源查看和导出。导出只生成下载内容，不推远程。
 */
@Service
@RequiredArgsConstructor
public class DataSourceService {

    static final Pattern CODE = Pattern.compile("^[a-z][a-z0-9_-]{0,31}$");
    private static final ZoneId CN = ZoneId.of("Asia/Shanghai");
    private static final DateTimeFormatter FILE_TIME = DateTimeFormatter.ofPattern("yyyyMMdd-HHmmss");

    /** 可标记来源的业务表。列表只取标题字段，不取题干、选项和答案。 */
    static final List<TableSpec> TABLES = List.of(
            new TableSpec("article", "文章", "title", true),
            new TableSpec("course", "教程", "title", true),
            new TableSpec("website", "友链", "title", true),
            new TableSpec("paper_cate", "科目", "name", true),
            new TableSpec("paper", "试卷", "name", true),
            new TableSpec("question", "题目", "name", true),
            new TableSpec("bootcamp", "训练营", "title", true),
            new TableSpec("learn_card", "知识卡片", "title", true),
            new TableSpec("anki_card", "Anki", "front", true),
            new TableSpec("knowledge_category", "知识分类", "name", true),
            new TableSpec("ai_grading", "AI 阅卷", "model_name", false)
    );

    private final JdbcTemplate jdbc;
    private final ObjectMapper mapper;

    public List<Map<String, Object>> listSources() {
        List<Map<String, Object>> rows = jdbc.queryForList(
                "SELECT id, code, name, kind, site_url AS siteUrl, remark, builtin, order_num AS orderNum FROM data_source WHERE is_deleted = 0 ORDER BY order_num, id");
        for (Map<String, Object> row : rows) {
            row.put("recordCount", countBySource(String.valueOf(row.get("code"))));
        }
        return rows;
    }

    @Transactional
    public Integer saveSite(SiteSave req) {
        String code = req.code() == null ? "" : req.code().trim();
        String name = req.name() == null ? "" : req.name().trim();
        if (!CODE.matcher(code).matches()) {
            throw badRequest("来源编码须以小写字母开头，只能包含小写字母、数字、下划线和短横线");
        }
        if (name.isEmpty() || name.length() > 64) {
            throw badRequest("请填写不超过 64 字的来源名称");
        }
        if (List.of("fake", "manual", "ai").contains(code)) {
            throw badRequest("不能占用内置来源编码");
        }
        String siteUrl = req.siteUrl() == null ? "" : req.siteUrl().trim();
        String remark = req.remark() == null ? "" : req.remark().trim();
        if (req.id() == null) {
            Integer exists = jdbc.queryForObject("SELECT COUNT(*) FROM data_source WHERE code = ?", Integer.class, code);
            if (exists != null && exists > 0) {
                throw badRequest("来源编码已存在");
            }
            jdbc.update("INSERT INTO data_source (code, name, kind, site_url, remark, builtin, order_num) VALUES (?,?,?,?,?,0,?)",
                    code, name, "site", siteUrl, remark, req.orderNum() == null ? 100 : req.orderNum());
            return jdbc.queryForObject("SELECT id FROM data_source WHERE code = ?", Integer.class, code);
        }
        Map<String, Object> old = requireSource(req.id());
        if (!"site".equals(String.valueOf(old.get("kind")))) {
            throw badRequest("只能修改站点来源");
        }
        jdbc.update("UPDATE data_source SET name = ?, site_url = ?, remark = ?, order_num = ? WHERE id = ? AND is_deleted = 0",
                name, siteUrl, remark, req.orderNum() == null ? 100 : req.orderNum(), req.id());
        return req.id();
    }

    @Transactional
    public void deleteSite(Integer id) {
        Map<String, Object> old = requireSource(id);
        if (asInt(old.get("builtin")) == 1) {
            throw badRequest("内置来源不能删除");
        }
        String code = String.valueOf(old.get("code"));
        if (countBySource(code) > 0) {
            throw badRequest("该来源下还有数据，不能删除");
        }
        jdbc.update("UPDATE data_source SET is_deleted = 1 WHERE id = ?", id);
    }

    public FcPageRes<Map<String, Object>> pageRecords(RecordQuery req) {
        String source = req.source() == null ? "" : req.source().trim();
        String table = req.table() == null ? "" : req.table().trim();
        String keyword = req.keyword() == null ? "" : req.keyword().trim();
        int page = req.page() == null || req.page() < 1 ? 1 : req.page();
        int pageSize = req.pageSize() == null || req.pageSize() < 1 ? 10 : Math.min(req.pageSize(), 100);
        List<Map<String, Object>> all = new ArrayList<>();
        for (TableSpec spec : TABLES) {
            if (!table.isEmpty() && !table.equals(spec.table())) {
                continue;
            }
            all.addAll(listTitles(spec, source, keyword));
        }
        all.sort((a, b) -> {
            int t = String.valueOf(a.get("table")).compareTo(String.valueOf(b.get("table")));
            if (t != 0) {
                return t;
            }
            return Integer.compare(asInt(b.get("id")), asInt(a.get("id")));
        });
        int from = Math.min((page - 1) * pageSize, all.size());
        int to = Math.min(from + pageSize, all.size());
        return new FcPageRes<>(page, pageSize, (long) all.size(), all.subList(from, to));
    }

    public byte[] exportJson(String code) {
        Map<String, Object> source = requireSourceByCode(code);
        Map<String, Object> payload = new LinkedHashMap<>();
        payload.put("brand", "秋雨");
        payload.put("exportedAt", LocalDateTime.now(CN).toString());
        payload.put("source", source);
        payload.put("live", true);
        Map<String, Object> tables = new LinkedHashMap<>();
        Map<String, Object> counts = new LinkedHashMap<>();
        for (TableSpec spec : TABLES) {
            String deleted = spec.softDelete() ? " AND is_deleted = 0" : "";
            List<Map<String, Object>> rows = jdbc.queryForList(
                    "SELECT * FROM `" + spec.table() + "` WHERE data_source = ?" + deleted + " ORDER BY id", code);
            tables.put(spec.table(), rows);
            counts.put(spec.table(), rows.size());
        }
        List<Map<String, Object>> links = exportPaperQuestions(code);
        tables.put("paper_question", links);
        counts.put("paper_question", links.size());
        payload.put("counts", counts);
        payload.put("tables", tables);
        try {
            return mapper.writerWithDefaultPrettyPrinter().writeValueAsBytes(payload);
        } catch (Exception e) {
            throw badRequest("导出失败");
        }
    }

    public String exportFileName(String code) {
        return "qiuyu-" + code + "-" + LocalDateTime.now(CN).format(FILE_TIME) + ".json";
    }

    public static void checkCode(String code) {
        if (code == null || !CODE.matcher(code).matches()) {
            throw badRequest("来源编码无效");
        }
    }

    private List<Map<String, Object>> listTitles(TableSpec spec, String source, String keyword) {
        String deleted = spec.softDelete() ? " AND is_deleted = 0" : "";
        String sql = "SELECT id, `" + spec.titleCol() + "` AS title, data_source AS dataSource FROM `" + spec.table() + "` WHERE 1=1" + deleted;
        List<Object> args = new ArrayList<>();
        if (!source.isEmpty()) {
            if ("__empty".equals(source)) {
                sql += " AND (data_source = '' OR data_source IS NULL)";
            } else {
                sql += " AND data_source = ?";
                args.add(source);
            }
        }
        if (!keyword.isEmpty()) {
            sql += " AND `" + spec.titleCol() + "` LIKE ?";
            args.add("%" + keyword + "%");
        }
        sql += " ORDER BY id DESC";
        List<Map<String, Object>> rows = jdbc.queryForList(sql, args.toArray());
        for (Map<String, Object> row : rows) {
            row.put("table", spec.table());
            row.put("tableName", spec.label());
        }
        return rows;
    }

    private long countBySource(String code) {
        long total = 0;
        for (TableSpec spec : TABLES) {
            String deleted = spec.softDelete() ? " AND is_deleted = 0" : "";
            Long n = jdbc.queryForObject(
                    "SELECT COUNT(*) FROM `" + spec.table() + "` WHERE data_source = ?" + deleted, Long.class, code);
            total += n == null ? 0 : n;
        }
        return total;
    }

    private Map<String, Object> requireSource(Integer id) {
        List<Map<String, Object>> rows = jdbc.queryForList(
                "SELECT id, code, name, kind, site_url AS siteUrl, remark, builtin FROM data_source WHERE id = ? AND is_deleted = 0", id);
        if (rows.isEmpty()) {
            throw badRequest("来源不存在");
        }
        return rows.get(0);
    }

    /** 导出当前来源试卷或题目对应的试卷题目关系，按当时的库现查。 */
    private List<Map<String, Object>> exportPaperQuestions(String code) {
        return jdbc.queryForList("""
                SELECT pq.* FROM paper_question pq
                LEFT JOIN paper p ON p.id = pq.paper_id
                LEFT JOIN question q ON q.id = pq.question_id
                WHERE (p.data_source = ? AND p.is_deleted = 0)
                   OR (q.data_source = ? AND q.is_deleted = 0)
                ORDER BY pq.id
                """, code, code);
    }

    private Map<String, Object> requireSourceByCode(String code) {
        checkCode(code);
        List<Map<String, Object>> rows = jdbc.queryForList(
                "SELECT code, name, kind, site_url AS siteUrl, remark FROM data_source WHERE code = ? AND is_deleted = 0", code);
        if (rows.isEmpty()) {
            throw badRequest("来源不存在");
        }
        return rows.get(0);
    }

    private static int asInt(Object v) {
        if (v instanceof Number n) {
            return n.intValue();
        }
        return 0;
    }

    record TableSpec(String table, String label, String titleCol, boolean softDelete) {
    }

    public record SiteSave(Integer id, String code, String name, String siteUrl, String remark, Integer orderNum) {
    }

    public record RecordQuery(Integer page, Integer pageSize, String source, String table, String keyword) {
    }
}
