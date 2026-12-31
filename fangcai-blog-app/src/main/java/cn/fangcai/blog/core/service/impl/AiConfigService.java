package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.core.mapper.AiModelMapper;
import cn.fangcai.blog.core.mapper.AiPromptMapper;
import cn.fangcai.blog.core.mapper.AiSkillMapper;
import cn.fangcai.blog.core.model.entity.AiModel;
import cn.fangcai.blog.core.model.entity.AiPrompt;
import cn.fangcai.blog.core.model.entity.AiSkill;
import cn.fangcai.blog.core.model.req.studio.StudioReq;
import cn.fangcai.blog.core.model.res.studio.StudioRes;
import cn.fangcai.blog.uitls.AiClient;
import cn.fangcai.blog.uitls.PlainText;
import cn.fangcai.common.model.dto.FcPageRes;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.util.*;
import java.util.function.Function;
import java.util.stream.Collectors;

import static cn.fangcai.blog.core.service.impl.BootcampSupport.*;
import static cn.fangcai.blog.core.service.impl.CommunitySupport.page;
import static cn.fangcai.blog.core.service.impl.CommunitySupport.pageRes;
import static cn.fangcai.blog.core.service.impl.ThesisService.required;

/**
 * AI 模型、Prompt 与技能配置。技能 = 一个对话场景的 Prompt + 可选的固定模型。
 */
@Service
@RequiredArgsConstructor
public class AiConfigService {

    static final String CHAT = "chat";
    static final String GRADING = "grading";

    private final AiModelMapper modelMapper;
    private final AiPromptMapper promptMapper;
    private final AiSkillMapper skillMapper;
    private final AiClient client;

    @Value("${FANGCAI_AI_DAILY_LIMIT:50}")
    private int dailyLimit = 50;

    int dailyLimit() {
        return Math.max(0, dailyLimit);
    }

    public StudioRes.AiAdminStatus adminStatus() {
        long models = modelMapper.selectCount(Wrappers.<AiModel>lambdaQuery().eq(AiModel::getStatus, PUBLISHED));
        return new StudioRes.AiAdminStatus(client.keyConfigured(), client.urlConfigured(), client.urlValid(),
                client.configured() && models > 0, models, dailyLimit());
    }

    // ---------- 可用配置 ----------

    Map<Integer, AiModel> models() {
        return index(modelMapper.selectList(Wrappers.<AiModel>lambdaQuery().eq(AiModel::getStatus, PUBLISHED)
                .orderByAsc(AiModel::getOrderNum, AiModel::getId)), AiModel::getId);
    }

    Map<Integer, AiPrompt> prompts(String scene) {
        return index(promptMapper.selectList(Wrappers.<AiPrompt>lambdaQuery().eq(AiPrompt::getStatus, PUBLISHED)
                .eq(AiPrompt::getScene, scene).orderByAsc(AiPrompt::getOrderNum, AiPrompt::getId)), AiPrompt::getId);
    }

    /** 依赖的 Prompt 或固定模型下线后，技能对用户不可用 */
    Map<Integer, AiSkill> skills(Map<Integer, AiPrompt> prompts, Map<Integer, AiModel> models) {
        return index(skillMapper.selectList(Wrappers.<AiSkill>lambdaQuery().eq(AiSkill::getStatus, PUBLISHED)
                        .orderByAsc(AiSkill::getOrderNum, AiSkill::getId)).stream()
                .filter(s -> usable(s, prompts, models)).toList(), AiSkill::getId);
    }

    private static boolean usable(AiSkill s, Map<Integer, AiPrompt> prompts, Map<Integer, AiModel> models) {
        return prompts.containsKey(s.getPromptId()) && (s.getModelId() == null || models.containsKey(s.getModelId()));
    }

    static <T> Map<Integer, T> index(List<T> list, Function<T, Integer> id) {
        Map<Integer, T> map = new LinkedHashMap<>();
        list.forEach(x -> map.put(id.apply(x), x));
        return map;
    }

    static <T> List<StudioRes.Option> options(Collection<T> list, Function<T, Integer> id, Function<T, String> name) {
        return list.stream().map(x -> new StudioRes.Option(id.apply(x), name.apply(x))).toList();
    }

    static int cost(AiModel m) {
        return m.getPointsCost() == null ? 0 : Math.max(0, m.getPointsCost());
    }

    /** 未指定时取排序最前的模型 */
    static AiModel pickModel(Map<Integer, AiModel> models, Integer id) {
        if (models.isEmpty()) {
            throw badRequest("暂无可用的 AI 模型");
        }
        if (id == null) {
            return models.values().iterator().next();
        }
        AiModel m = models.get(id);
        if (m == null) {
            throw badRequest("所选模型不存在或已下线");
        }
        return m;
    }

    // ---------- 模型 ----------

    public FcPageRes<StudioRes.AdminModel> modelPage(StudioReq.AdminPage req) {
        String kw = likeKeyword(req.getKeyword());
        Page<AiModel> p = modelMapper.selectPage(page(req.getPage(), req.getPageSize()), Wrappers.<AiModel>lambdaQuery()
                .and(!kw.isEmpty(), w -> w.like(AiModel::getName, kw).or().like(AiModel::getModelCode, kw))
                .eq(req.getStatus() != null, AiModel::getStatus, req.getStatus())
                .orderByAsc(AiModel::getOrderNum).orderByDesc(AiModel::getId));
        return pageRes(p, p.getRecords().stream().map(m -> new StudioRes.AdminModel(m.getId(), m.getName(),
                m.getModelCode(), m.getDescription(), m.getTemperature(), m.getMaxTokens(), m.getStatus(),
                m.getOrderNum(), m.getUpdateTime(), cost(m))).toList());
    }

    public Integer saveModel(StudioReq.ModelSave req, boolean create) {
        AiModel m = create ? new AiModel() : requireModel(req.getId());
        m.setName(name(req));
        m.setDescription(PlainText.line(req.getDescription()));
        m.setModelCode(req.getModelCode());
        m.setTemperature(req.getTemperature());
        m.setMaxTokens(req.getMaxTokens());
        if (req.getPointsCost() != null) {
            m.setPointsCost(req.getPointsCost());
        }
        m.setOrderNum(req.getOrderNum());
        if (create) {
            m.setStatus(UNPUBLISHED);
            modelMapper.insert(m);
        } else {
            m.setStatus(null);
            modelMapper.updateById(m);
        }
        return m.getId();
    }

    public void modelStatus(Integer id, Integer status) {
        requireModel(id);
        modelMapper.update(null, Wrappers.<AiModel>lambdaUpdate().eq(AiModel::getId, id)
                .set(AiModel::getStatus, checkStatus(status)));
    }

    public void deleteModel(Integer id) {
        requireModel(id);
        if (skillMapper.selectCount(Wrappers.<AiSkill>lambdaQuery().eq(AiSkill::getModelId, id)) > 0) {
            throw badRequest("仍有技能指定了该模型，请先修改这些技能");
        }
        modelMapper.deleteById(id);
    }

    // ---------- Prompt ----------

    public FcPageRes<StudioRes.AdminPrompt> promptPage(StudioReq.AdminPage req) {
        String kw = likeKeyword(req.getKeyword());
        String scene = trim(req.getScene());
        Page<AiPrompt> p = promptMapper.selectPage(page(req.getPage(), req.getPageSize()), Wrappers.<AiPrompt>lambdaQuery()
                .like(!kw.isEmpty(), AiPrompt::getName, kw)
                .eq(!scene.isEmpty(), AiPrompt::getScene, scene)
                .eq(req.getStatus() != null, AiPrompt::getStatus, req.getStatus())
                .orderByAsc(AiPrompt::getOrderNum).orderByDesc(AiPrompt::getId));
        List<Integer> ids = p.getRecords().stream().map(AiPrompt::getId).toList();
        Map<Integer, Long> used = ids.isEmpty() ? Map.of() : skillMapper.selectList(Wrappers.<AiSkill>lambdaQuery()
                        .select(AiSkill::getPromptId).in(AiSkill::getPromptId, ids)).stream()
                .collect(Collectors.groupingBy(AiSkill::getPromptId, Collectors.counting()));
        return pageRes(p, p.getRecords().stream().map(x -> new StudioRes.AdminPrompt(x.getId(), x.getName(),
                x.getScene(), x.getDescription(), x.getContent(), used.getOrDefault(x.getId(), 0L), x.getStatus(),
                x.getOrderNum(), x.getUpdateTime())).toList());
    }

    public Integer savePrompt(StudioReq.PromptSave req, boolean create) {
        AiPrompt p = create ? new AiPrompt() : requirePrompt(req.getId());
        if (!create && !CHAT.equals(req.getScene()) && promptUsed(p.getId())) {
            throw badRequest("仍有技能在使用该 Prompt，不能改为其他场景");
        }
        p.setName(name(req));
        p.setDescription(PlainText.line(req.getDescription()));
        p.setScene(req.getScene());
        p.setContent(required(PlainText.clean(req.getContent()), "提示词不能为空"));
        p.setOrderNum(req.getOrderNum());
        if (create) {
            p.setStatus(UNPUBLISHED);
            promptMapper.insert(p);
        } else {
            p.setStatus(null);
            promptMapper.updateById(p);
        }
        return p.getId();
    }

    public void promptStatus(Integer id, Integer status) {
        requirePrompt(id);
        promptMapper.update(null, Wrappers.<AiPrompt>lambdaUpdate().eq(AiPrompt::getId, id)
                .set(AiPrompt::getStatus, checkStatus(status)));
    }

    public void deletePrompt(Integer id) {
        requirePrompt(id);
        if (promptUsed(id)) {
            throw badRequest("仍有技能在使用该 Prompt，请先修改或删除这些技能");
        }
        promptMapper.deleteById(id);
    }

    private boolean promptUsed(Integer id) {
        return skillMapper.selectCount(Wrappers.<AiSkill>lambdaQuery().eq(AiSkill::getPromptId, id)) > 0;
    }

    // ---------- 技能 ----------

    public StudioRes.SkillOptions skillOptions() {
        return new StudioRes.SkillOptions(
                options(promptMapper.selectList(Wrappers.<AiPrompt>lambdaQuery().eq(AiPrompt::getScene, CHAT)
                        .orderByAsc(AiPrompt::getOrderNum, AiPrompt::getId)), AiPrompt::getId,
                        x -> label(x.getName(), x.getStatus())),
                options(allModels().values(), AiModel::getId, x -> label(x.getName(), x.getStatus())));
    }

    private static String label(String name, int status) {
        return status == PUBLISHED ? name : name + "（未发布）";
    }

    private Map<Integer, AiModel> allModels() {
        return index(modelMapper.selectList(Wrappers.<AiModel>lambdaQuery()
                .orderByAsc(AiModel::getOrderNum, AiModel::getId)), AiModel::getId);
    }

    public FcPageRes<StudioRes.AdminSkill> skillPage(StudioReq.AdminPage req) {
        String kw = likeKeyword(req.getKeyword());
        Page<AiSkill> p = skillMapper.selectPage(page(req.getPage(), req.getPageSize()), Wrappers.<AiSkill>lambdaQuery()
                .like(!kw.isEmpty(), AiSkill::getName, kw)
                .eq(req.getStatus() != null, AiSkill::getStatus, req.getStatus())
                .orderByAsc(AiSkill::getOrderNum).orderByDesc(AiSkill::getId));
        Map<Integer, AiModel> all = allModels();
        Map<Integer, AiPrompt> allPrompts = index(promptMapper.selectList(Wrappers.<AiPrompt>lambdaQuery()
                .select(AiPrompt::getId, AiPrompt::getName)), AiPrompt::getId);
        Map<Integer, AiModel> live = models();
        Map<Integer, AiPrompt> livePrompts = prompts(CHAT);
        return pageRes(p, p.getRecords().stream().map(s -> {
            AiPrompt pr = allPrompts.get(s.getPromptId());
            AiModel m = s.getModelId() == null ? null : all.get(s.getModelId());
            return new StudioRes.AdminSkill(s.getId(), s.getName(), s.getDescription(), s.getPromptId(),
                    pr == null ? null : pr.getName(), s.getModelId(), m == null ? null : m.getName(),
                    s.getPlaceholder(), s.getStatus() == PUBLISHED && usable(s, livePrompts, live),
                    s.getStatus(), s.getOrderNum(), s.getUpdateTime());
        }).toList());
    }

    public Integer saveSkill(StudioReq.SkillSave req, boolean create) {
        AiSkill s = create ? new AiSkill() : requireSkill(req.getId());
        if (!CHAT.equals(requirePrompt(req.getPromptId()).getScene())) {
            throw badRequest("技能只能使用对话场景的 Prompt");
        }
        if (req.getModelId() != null) {
            requireModel(req.getModelId());
        }
        s.setName(name(req));
        s.setDescription(PlainText.line(req.getDescription()));
        s.setPromptId(req.getPromptId());
        s.setModelId(req.getModelId());
        s.setPlaceholder(PlainText.line(req.getPlaceholder()));
        s.setOrderNum(req.getOrderNum());
        if (create) {
            s.setStatus(UNPUBLISHED);
            skillMapper.insert(s);
        } else {
            skillMapper.update(null, Wrappers.<AiSkill>lambdaUpdate().eq(AiSkill::getId, s.getId())
                    .set(AiSkill::getName, s.getName()).set(AiSkill::getDescription, s.getDescription())
                    .set(AiSkill::getPromptId, s.getPromptId()).set(AiSkill::getModelId, s.getModelId())
                    .set(AiSkill::getPlaceholder, s.getPlaceholder()).set(AiSkill::getOrderNum, s.getOrderNum()));
        }
        return s.getId();
    }

    public void skillStatus(Integer id, Integer status) {
        AiSkill s = requireSkill(id);
        if (checkStatus(status) == PUBLISHED && !usable(s, prompts(CHAT), models())) {
            throw badRequest("请先发布该技能使用的 Prompt 和模型");
        }
        skillMapper.update(null, Wrappers.<AiSkill>lambdaUpdate().eq(AiSkill::getId, id).set(AiSkill::getStatus, status));
    }

    public void deleteSkill(Integer id) {
        requireSkill(id);
        skillMapper.deleteById(id);
    }

    // ---------- 公共 ----------

    private static String name(StudioReq.ConfigSave req) {
        return required(PlainText.line(req.getTitle()), "名称不能为空");
    }

    private static int checkStatus(Integer status) {
        if (status == null || (status != UNPUBLISHED && status != PUBLISHED)) {
            throw badRequest("状态值无效");
        }
        return status;
    }

    private static <T> T found(T x, String what) {
        if (x == null) {
            throw badRequest(what + "不存在");
        }
        return x;
    }

    private AiModel requireModel(Integer id) {
        return found(id == null ? null : modelMapper.selectById(id), "模型");
    }

    private AiPrompt requirePrompt(Integer id) {
        return found(id == null ? null : promptMapper.selectById(id), "Prompt ");
    }

    private AiSkill requireSkill(Integer id) {
        return found(id == null ? null : skillMapper.selectById(id), "技能");
    }
}
