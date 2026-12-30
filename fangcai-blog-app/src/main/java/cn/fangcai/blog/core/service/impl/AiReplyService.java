package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.core.mapper.AiReplyTemplateMapper;
import cn.fangcai.blog.core.mapper.AiReplyTriggerMapper;
import cn.fangcai.blog.core.model.entity.AiReplyTemplate;
import cn.fangcai.blog.core.model.entity.AiReplyTrigger;
import cn.fangcai.blog.core.model.req.studio.StudioReq;
import cn.fangcai.blog.core.model.res.studio.StudioRes;
import cn.fangcai.blog.uitls.PlainText;
import cn.fangcai.common.model.dto.FcPageRes;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.function.Function;
import java.util.stream.Collectors;

import static cn.fangcai.blog.core.service.impl.BootcampSupport.PUBLISHED;
import static cn.fangcai.blog.core.service.impl.BootcampSupport.UNPUBLISHED;
import static cn.fangcai.blog.core.service.impl.BootcampSupport.badRequest;
import static cn.fangcai.blog.core.service.impl.BootcampSupport.likeKeyword;
import static cn.fangcai.blog.core.service.impl.CommunitySupport.page;
import static cn.fangcai.blog.core.service.impl.CommunitySupport.pageRes;
import static cn.fangcai.blog.core.service.impl.ThesisService.required;

/** 解题助手回复模板和触发规则。调用模型时读取当前已发布记录。 */
@Service
@RequiredArgsConstructor
public class AiReplyService {

    private final AiReplyTemplateMapper templateMapper;
    private final AiReplyTriggerMapper triggerMapper;

    SolverSkill.Hit resolve(String content) {
        List<AiReplyTrigger> triggers = triggerMapper.selectList(Wrappers.<AiReplyTrigger>lambdaQuery()
                .eq(AiReplyTrigger::getStatus, PUBLISHED)
                .orderByAsc(AiReplyTrigger::getOrderNum, AiReplyTrigger::getId));
        if (triggers.isEmpty()) {
            return null;
        }
        Map<Integer, AiReplyTemplate> templates = templateMapper.selectList(Wrappers.<AiReplyTemplate>lambdaQuery()
                        .eq(AiReplyTemplate::getStatus, PUBLISHED)).stream()
                .collect(Collectors.toMap(AiReplyTemplate::getId, Function.identity(), (a, b) -> a));
        List<SolverSkill.Rule> rules = new ArrayList<>();
        for (AiReplyTrigger trigger : triggers) {
            AiReplyTemplate template = templates.get(trigger.getTemplateId());
            if (template == null) {
                continue;
            }
            rules.add(new SolverSkill.Rule(trigger.getMatchMode(), trigger.getRuleText(),
                    template.getCode(), template.getName(), template.getContent()));
        }
        return SolverSkill.match(content, rules);
    }

    public FcPageRes<StudioRes.AdminReplyTemplate> templatePage(StudioReq.AdminPage req) {
        String kw = likeKeyword(req.getKeyword());
        Page<AiReplyTemplate> p = templateMapper.selectPage(page(req.getPage(), req.getPageSize()),
                Wrappers.<AiReplyTemplate>lambdaQuery()
                        .like(!kw.isEmpty(), AiReplyTemplate::getName, kw)
                        .eq(req.getStatus() != null, AiReplyTemplate::getStatus, req.getStatus())
                        .orderByAsc(AiReplyTemplate::getOrderNum).orderByDesc(AiReplyTemplate::getId));
        return pageRes(p, p.getRecords().stream().map(x -> new StudioRes.AdminReplyTemplate(
                x.getId(), x.getName(), x.getCode(), x.getDescription(), x.getContent(),
                x.getStatus(), x.getOrderNum(), x.getUpdateTime())).toList());
    }

    public Integer saveTemplate(StudioReq.ReplyTemplateSave req, boolean create) {
        String code = required(PlainText.line(req.getCode()), "模板编码不能为空");
        if (!code.matches("[a-z][a-z0-9_]{0,31}")) {
            throw badRequest("模板编码只能用小写字母、数字和下划线，并以字母开头");
        }
        AiReplyTemplate row = create ? new AiReplyTemplate() : requireTemplate(req.getId());
        Long same = templateMapper.selectCount(Wrappers.<AiReplyTemplate>lambdaQuery()
                .eq(AiReplyTemplate::getCode, code)
                .ne(!create, AiReplyTemplate::getId, req.getId()));
        if (same != null && same > 0) {
            throw badRequest("模板编码已存在");
        }
        row.setName(required(PlainText.line(req.getTitle()), "名称不能为空"));
        row.setCode(code);
        row.setDescription(PlainText.line(req.getDescription()));
        row.setContent(required(PlainText.clean(req.getContent()), "模板内容不能为空"));
        row.setOrderNum(req.getOrderNum());
        if (create) {
            row.setStatus(UNPUBLISHED);
            templateMapper.insert(row);
        } else {
            row.setStatus(null);
            templateMapper.updateById(row);
        }
        return row.getId();
    }

    public void templateStatus(Integer id, Integer status) {
        requireTemplate(id);
        templateMapper.update(null, Wrappers.<AiReplyTemplate>lambdaUpdate().eq(AiReplyTemplate::getId, id)
                .set(AiReplyTemplate::getStatus, checkStatus(status)));
    }

    public void deleteTemplate(Integer id) {
        requireTemplate(id);
        if (triggerMapper.selectCount(Wrappers.<AiReplyTrigger>lambdaQuery().eq(AiReplyTrigger::getTemplateId, id)) > 0) {
            throw badRequest("仍有触发规则使用该模板，请先修改或删除这些规则");
        }
        templateMapper.deleteById(id);
    }

    public List<StudioRes.Option> templateOptions() {
        return templateMapper.selectList(Wrappers.<AiReplyTemplate>lambdaQuery()
                        .orderByAsc(AiReplyTemplate::getOrderNum, AiReplyTemplate::getId)).stream()
                .map(x -> new StudioRes.Option(x.getId(), x.getStatus() != null && x.getStatus() == PUBLISHED
                        ? x.getName() : x.getName() + "（未发布）"))
                .toList();
    }

    public FcPageRes<StudioRes.AdminReplyTrigger> triggerPage(StudioReq.AdminPage req) {
        String kw = likeKeyword(req.getKeyword());
        Page<AiReplyTrigger> p = triggerMapper.selectPage(page(req.getPage(), req.getPageSize()),
                Wrappers.<AiReplyTrigger>lambdaQuery()
                        .like(!kw.isEmpty(), AiReplyTrigger::getName, kw)
                        .eq(req.getStatus() != null, AiReplyTrigger::getStatus, req.getStatus())
                        .orderByAsc(AiReplyTrigger::getOrderNum).orderByDesc(AiReplyTrigger::getId));
        Map<Integer, AiReplyTemplate> templates = templateMapper.selectList(Wrappers.<AiReplyTemplate>lambdaQuery()
                        .select(AiReplyTemplate::getId, AiReplyTemplate::getName)).stream()
                .collect(Collectors.toMap(AiReplyTemplate::getId, Function.identity(), (a, b) -> a));
        return pageRes(p, p.getRecords().stream().map(x -> {
            AiReplyTemplate template = templates.get(x.getTemplateId());
            return new StudioRes.AdminReplyTrigger(x.getId(), x.getName(), x.getTemplateId(),
                    template == null ? "—" : template.getName(), x.getMatchMode(), x.getRuleText(),
                    x.getDescription(), x.getStatus(), x.getOrderNum(), x.getUpdateTime());
        }).toList());
    }

    public Integer saveTrigger(StudioReq.ReplyTriggerSave req, boolean create) {
        requireTemplate(req.getTemplateId());
        String mode = required(PlainText.line(req.getMatchMode()), "请选择匹配方式");
        if (!SolverSkill.KEYWORD.equals(mode) && !SolverSkill.EXPLAIN_CURRENT.equals(mode)) {
            throw badRequest("匹配方式无效");
        }
        AiReplyTrigger row = create ? new AiReplyTrigger() : requireTrigger(req.getId());
        row.setName(required(PlainText.line(req.getTitle()), "名称不能为空"));
        row.setTemplateId(req.getTemplateId());
        row.setMatchMode(mode);
        row.setRuleText(required(PlainText.clean(req.getRuleText()), "触发规则不能为空"));
        row.setDescription(PlainText.line(req.getDescription()));
        row.setOrderNum(req.getOrderNum());
        if (create) {
            row.setStatus(UNPUBLISHED);
            triggerMapper.insert(row);
        } else {
            row.setStatus(null);
            triggerMapper.updateById(row);
        }
        return row.getId();
    }

    public void triggerStatus(Integer id, Integer status) {
        AiReplyTrigger trigger = requireTrigger(id);
        if (checkStatus(status) == PUBLISHED) {
            AiReplyTemplate template = requireTemplate(trigger.getTemplateId());
            if (template.getStatus() == null || template.getStatus() != PUBLISHED) {
                throw badRequest("请先发布该规则使用的回复模板");
            }
        }
        triggerMapper.update(null, Wrappers.<AiReplyTrigger>lambdaUpdate().eq(AiReplyTrigger::getId, id)
                .set(AiReplyTrigger::getStatus, status));
    }

    public void deleteTrigger(Integer id) {
        requireTrigger(id);
        triggerMapper.deleteById(id);
    }

    private AiReplyTemplate requireTemplate(Integer id) {
        AiReplyTemplate row = id == null ? null : templateMapper.selectById(id);
        if (row == null) {
            throw badRequest("回复模板不存在");
        }
        return row;
    }

    private AiReplyTrigger requireTrigger(Integer id) {
        AiReplyTrigger row = id == null ? null : triggerMapper.selectById(id);
        if (row == null) {
            throw badRequest("触发规则不存在");
        }
        return row;
    }

    private static int checkStatus(Integer status) {
        if (status == null || (status != UNPUBLISHED && status != PUBLISHED)) {
            throw badRequest("状态值无效");
        }
        return status;
    }
}
