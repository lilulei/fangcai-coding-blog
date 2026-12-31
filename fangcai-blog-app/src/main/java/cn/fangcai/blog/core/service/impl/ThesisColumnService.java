package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.core.mapper.SiteConfigMapper;
import cn.fangcai.blog.core.model.entity.Course;
import cn.fangcai.blog.core.model.entity.SiteConfig;
import cn.fangcai.blog.core.model.res.studio.StudioRes;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import static cn.fangcai.blog.core.service.impl.BootcampSupport.PUBLISHED;
import static cn.fangcai.blog.core.service.impl.BootcampSupport.badRequest;

/**
 * 论文页“论文专栏”入口指向的教程，保存在 site_config 中。
 */
@Service
@RequiredArgsConstructor
public class ThesisColumnService {

    static final String KEY = "thesis.columnCourseId";

    private final SiteConfigMapper configMapper;
    private final BootcampSupport db;

    /** 未配置或教程未发布时返回 null */
    public StudioRes.Option column() {
        Integer id = stored();
        Course c = id == null ? null : db.courseMapper.selectById(id);
        return c != null && isPublished(c) ? new StudioRes.Option(c.getId(), c.getTitle()) : null;
    }

    public StudioRes.ColumnSetting setting() {
        Integer id = stored();
        var courses = db.courseMapper.selectList(Wrappers.<Course>lambdaQuery()
                .orderByAsc(Course::getOrderNum).orderByDesc(Course::getId));
        return new StudioRes.ColumnSetting(courses.stream().anyMatch(c -> c.getId().equals(id)) ? id : null,
                courses.stream().map(c -> new StudioRes.Option(c.getId(),
                        isPublished(c) ? c.getTitle() : c.getTitle() + "（未发布）")).toList());
    }

    public void save(Integer courseId, Integer operator) {
        if (courseId == null) {
            configMapper.delete(Wrappers.<SiteConfig>lambdaQuery().eq(SiteConfig::getConfigKey, KEY));
            return;
        }
        if (db.courseMapper.selectById(courseId) == null) {
            throw badRequest("所选教程不存在");
        }
        configMapper.upsert(KEY, String.valueOf(courseId), operator);
    }

    private Integer stored() {
        SiteConfig c = configMapper.selectOne(Wrappers.<SiteConfig>lambdaQuery().eq(SiteConfig::getConfigKey, KEY));
        return c != null && c.getConfigValue().matches("\\d{1,9}") ? Integer.valueOf(c.getConfigValue()) : null;
    }

    private static boolean isPublished(Course c) {
        return c.getStatus() != null && c.getStatus() == PUBLISHED;
    }
}
