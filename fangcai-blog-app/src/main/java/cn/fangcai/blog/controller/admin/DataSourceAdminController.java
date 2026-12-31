package cn.fangcai.blog.controller.admin;

import cn.fangcai.blog.core.service.impl.DataSourceService;
import cn.fangcai.common.model.dto.FcPageRes;
import cn.fangcai.common.model.dto.FcResult;
import cn.fangcai.starter.auth.ano.FcCheckAuth;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpHeaders;
import org.springframework.web.bind.annotation.*;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.Map;

/** 后台数据来源查看与按来源导出。导出文件由浏览器下载到本地。 */
@RestController
@RequestMapping("/admin/data-source")
@Tag(name = "数据来源管理")
@RequiredArgsConstructor
public class DataSourceAdminController {

    private final DataSourceService dataSources;

    @Operation(summary = "来源列表")
    @GetMapping
    @FcCheckAuth(values = {"dataSource:page"})
    public FcResult<List<Map<String, Object>>> list() {
        return FcResult.SUCCESS(dataSources.listSources());
    }

    @Operation(summary = "新增或修改站点来源")
    @PostMapping
    @FcCheckAuth(values = {"dataSource:edit"})
    public FcResult<Integer> save(@RequestBody DataSourceService.SiteSave req) {
        return FcResult.SUCCESS(dataSources.saveSite(req));
    }

    @Operation(summary = "删除站点来源")
    @DeleteMapping("/{id}")
    @FcCheckAuth(values = {"dataSource:edit"})
    public FcResult<Boolean> delete(@PathVariable Integer id) {
        dataSources.deleteSite(id);
        return FcResult.SUCCESS(true);
    }

    @Operation(summary = "按来源查看来源记录标题")
    @PostMapping("/records")
    @FcCheckAuth(values = {"dataSource:page"})
    public FcResult<FcPageRes<Map<String, Object>>> records(@RequestBody DataSourceService.RecordQuery req) {
        return FcResult.SUCCESS(dataSources.pageRecords(req));
    }

    @Operation(summary = "按来源导出到本地文件")
    @GetMapping("/export")
    @FcCheckAuth(values = {"dataSource:export"})
    public void export(@RequestParam String code, HttpServletResponse response) throws Exception {
        byte[] body = dataSources.exportJson(code);
        String filename = dataSources.exportFileName(code);
        response.setContentType("application/json;charset=UTF-8");
        response.setHeader(HttpHeaders.CACHE_CONTROL, "no-store, no-cache, must-revalidate");
        response.setHeader(HttpHeaders.PRAGMA, "no-cache");
        response.setHeader(HttpHeaders.CONTENT_DISPOSITION,
                "attachment; filename=\"" + filename + "\"; filename*=UTF-8''" + URLEncoder.encode(filename, StandardCharsets.UTF_8));
        response.getOutputStream().write(body);
    }
}
