package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.consts.BlogErrorCodeEnum;
import cn.fangcai.blog.core.mapper.KnowledgeCategoryMapper;
import cn.fangcai.blog.core.mapper.MindMapMapper;
import cn.fangcai.blog.core.mapper.PointsRecordMapper;
import cn.fangcai.blog.core.model.entity.KnowledgeCategory;
import cn.fangcai.blog.core.model.entity.MindMap;
import cn.fangcai.blog.core.model.req.community.CommunityReq;
import cn.fangcai.blog.core.model.res.community.CommunityRes;
import cn.fangcai.blog.uitls.MindMapTree;
import cn.fangcai.blog.uitls.PlainText;
import cn.fangcai.common.model.dto.FcPageRes;
import cn.fangcai.common.model.exception.FcBusinessException;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;
import java.util.stream.Collectors;

import static cn.fangcai.blog.core.service.impl.BootcampSupport.*;
import static cn.fangcai.blog.core.service.impl.CommunitySupport.*;

/**
 * 个人思维导图与知识分类。导图只对创建者可见。
 */
@Service
@RequiredArgsConstructor
public class MindMapService {

    private final MindMapMapper mapper;
    private final KnowledgeCategoryMapper categoryMapper;
    private final PointsRecordMapper lockMapper;
    private final SiteConfigService config;

    // ---------- 个人导图 ----------

    private Map<Integer, KnowledgeCategory> published() {
        Map<Integer, KnowledgeCategory> map = new LinkedHashMap<>();
        categoryMapper.selectList(Wrappers.<KnowledgeCategory>lambdaQuery()
                        .eq(KnowledgeCategory::getStatus, PUBLISHED)
                        .orderByAsc(KnowledgeCategory::getOrderNum, KnowledgeCategory::getId))
                .forEach(c -> map.put(c.getId(), c));
        return map;
    }

    public List<CommunityRes.Category> categories() {
        return published().values().stream()
                .map(c -> new CommunityRes.Category(c.getId(), c.getName(), c.getDescription())).toList();
    }

    /** @param categoryId null 为全部，0 为未分类 */
    public FcPageRes<CommunityRes.MindMapItem> list(Integer userId, Integer categoryId, String keyword,
                                                    Integer page, Integer size) {
        if (trim(keyword).length() > 100) {
            throw badRequest("搜索关键词不能超过 100 字");
        }
        String kw = likeKeyword(keyword);
        Map<Integer, KnowledgeCategory> cates = published();
        LambdaQueryWrapper<MindMap> q = mine(userId)
                .select(MindMap::getId, MindMap::getTitle, MindMap::getCategoryId, MindMap::getNodeCount, MindMap::getEditTime)
                .like(!kw.isEmpty(), MindMap::getTitle, kw)
                .orderByDesc(MindMap::getEditTime, MindMap::getId);
        if (categoryId != null && categoryId == 0) {
            if (!cates.isEmpty()) {
                q.and(w -> w.isNull(MindMap::getCategoryId).or().notIn(MindMap::getCategoryId, cates.keySet()));
            }
        } else if (categoryId != null) {
            if (!cates.containsKey(categoryId)) {
                throw badRequest("知识分类不存在");
            }
            q.eq(MindMap::getCategoryId, categoryId);
        }
        Page<MindMap> p = mapper.selectPage(page(page, size), q);
        return pageRes(p, p.getRecords().stream().map(m -> {
            KnowledgeCategory c = cates.get(m.getCategoryId());
            return new CommunityRes.MindMapItem(m.getId(), m.getTitle(), c == null ? null : c.getId(),
                    c == null ? null : c.getName(), m.getNodeCount(), m.getEditTime());
        }).toList());
    }

    public CommunityRes.MindMapDetail detail(Integer id, Integer userId) {
        MindMap m = require(id, userId);
        Integer cate = published().containsKey(m.getCategoryId()) ? m.getCategoryId() : null;
        return new CommunityRes.MindMapDetail(m.getId(), m.getTitle(), cate, MindMapTree.parse(m.getContent()),
                m.getEditTime());
    }

    @Transactional(isolation = Isolation.READ_COMMITTED)
    public Integer create(CommunityReq.MindMapSave req, Integer userId) {
        requireUser(userId);
        String title = title(req.getTitle());
        MindMapTree.Checked tree = MindMapTree.check(req.getRoot());
        checkCategory(req.getCategoryId());
        lockMapper.lockUser(userId);
        int limit = config.values().number(SiteConfigService.Item.MIND_MAP_LIMIT);
        if (mapper.selectCount(mine(userId)) >= limit) {
            throw badRequest("最多只能创建 " + limit + " 张思维导图");
        }
        MindMap m = new MindMap();
        m.setUserId(userId);
        m.setTitle(title);
        m.setCategoryId(req.getCategoryId());
        m.setContent(tree.json());
        m.setNodeCount(tree.count());
        m.setEditTime(now());
        mapper.insert(m);
        return m.getId();
    }

    public Integer update(CommunityReq.MindMapSave req, Integer userId) {
        MindMap old = require(req.getId(), userId);
        String title = title(req.getTitle());
        MindMapTree.Checked tree = MindMapTree.check(req.getRoot());
        checkCategory(req.getCategoryId());
        Integer cate = req.getCategoryId();
        if (cate == null && old.getCategoryId() != null && !published().containsKey(old.getCategoryId())) {
            // 分类暂时下线时保留原归属
            cate = old.getCategoryId();
        }
        mapper.update(null, Wrappers.<MindMap>lambdaUpdate()
                .eq(MindMap::getId, old.getId()).eq(MindMap::getUserId, userId)
                .set(MindMap::getTitle, title).set(MindMap::getCategoryId, cate)
                .set(MindMap::getContent, tree.json()).set(MindMap::getNodeCount, tree.count())
                .set(MindMap::getEditTime, now()));
        return old.getId();
    }

    public void delete(Integer id, Integer userId) {
        if (mapper.delete(mine(userId).eq(MindMap::getId, id)) == 0) {
            throw new FcBusinessException(BlogErrorCodeEnum.MIND_MAP_NOT_FOUND);
        }
    }

    private MindMap require(Integer id, Integer userId) {
        MindMap m = id == null ? null : mapper.selectOne(mine(userId).eq(MindMap::getId, id));
        if (m == null) {
            throw new FcBusinessException(BlogErrorCodeEnum.MIND_MAP_NOT_FOUND);
        }
        return m;
    }

    private static LambdaQueryWrapper<MindMap> mine(Integer userId) {
        return Wrappers.<MindMap>lambdaQuery().eq(MindMap::getUserId, requireUser(userId));
    }

    private void checkCategory(Integer id) {
        if (id != null && !published().containsKey(id)) {
            throw badRequest("所选知识分类不存在或已下线");
        }
    }

    private static String title(String s) {
        String t = PlainText.line(s);
        if (t.isEmpty()) {
            throw badRequest("名称不能为空");
        }
        return t;
    }

    // ---------- 知识分类管理 ----------

    public FcPageRes<CommunityRes.AdminCategory> adminPage(CommunityReq.AdminPage req) {
        String kw = likeKeyword(req.getKeyword());
        Page<KnowledgeCategory> p = categoryMapper.selectPage(page(req.getPage(), req.getPageSize()),
                Wrappers.<KnowledgeCategory>lambdaQuery()
                        .like(!kw.isEmpty(), KnowledgeCategory::getName, kw)
                        .eq(req.getStatus() != null, KnowledgeCategory::getStatus, req.getStatus())
                        .orderByAsc(KnowledgeCategory::getOrderNum).orderByDesc(KnowledgeCategory::getId));
        Map<Integer, Long> counts = p.getRecords().isEmpty() ? Map.of() : mapper.selectMaps(new QueryWrapper<MindMap>()
                        .select("category_id AS cid", "COUNT(*) AS cnt")
                        .in("category_id", p.getRecords().stream().map(KnowledgeCategory::getId).toList())
                        .groupBy("category_id"))
                .stream().collect(Collectors.toMap(r -> ((Number) r.get("cid")).intValue(),
                        r -> ((Number) r.get("cnt")).longValue()));
        return pageRes(p, p.getRecords().stream().map(c -> new CommunityRes.AdminCategory(c.getId(), c.getName(),
                c.getDescription(), c.getStatus(), c.getOrderNum(), counts.getOrDefault(c.getId(), 0L),
                c.getUpdateTime())).toList());
    }

    public Integer addCategory(CommunityReq.CategorySave req) {
        KnowledgeCategory c = new KnowledgeCategory();
        c.setName(uniqueName(req.getTitle(), null));
        c.setDescription(PlainText.line(req.getDescription()));
        c.setOrderNum(req.getOrderNum());
        c.setStatus(UNPUBLISHED);
        categoryMapper.insert(c);
        return c.getId();
    }

    public Integer editCategory(CommunityReq.CategorySave req) {
        KnowledgeCategory c = requireCategory(req.getId());
        c.setName(uniqueName(req.getTitle(), c.getId()));
        c.setDescription(PlainText.line(req.getDescription()));
        c.setOrderNum(req.getOrderNum());
        c.setStatus(null);
        categoryMapper.updateById(c);
        return c.getId();
    }

    public void categoryStatus(Integer id, Integer status) {
        requireCategory(id);
        if (status == null || (status != UNPUBLISHED && status != PUBLISHED)) {
            throw badRequest("状态值无效");
        }
        categoryMapper.update(null, Wrappers.<KnowledgeCategory>lambdaUpdate()
                .eq(KnowledgeCategory::getId, id).set(KnowledgeCategory::getStatus, status));
    }

    @Transactional
    public void deleteCategory(Integer id) {
        requireCategory(id);
        mapper.update(null, Wrappers.<MindMap>lambdaUpdate()
                .eq(MindMap::getCategoryId, id).set(MindMap::getCategoryId, null));
        categoryMapper.deleteById(id);
    }

    private String uniqueName(String raw, Integer selfId) {
        String name = title(raw);
        if (categoryMapper.selectCount(Wrappers.<KnowledgeCategory>lambdaQuery()
                .eq(KnowledgeCategory::getName, name).ne(selfId != null, KnowledgeCategory::getId, selfId)) > 0) {
            throw badRequest("已存在同名分类");
        }
        return name;
    }

    private KnowledgeCategory requireCategory(Integer id) {
        KnowledgeCategory c = id == null ? null : categoryMapper.selectById(id);
        if (c == null) {
            throw badRequest("知识分类不存在");
        }
        return c;
    }
}
