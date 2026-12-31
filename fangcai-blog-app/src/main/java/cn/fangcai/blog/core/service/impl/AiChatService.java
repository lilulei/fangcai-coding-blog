package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.consts.BlogErrorCodeEnum;
import cn.fangcai.blog.core.mapper.AiChatMapper;
import cn.fangcai.blog.core.mapper.AiChatMessageMapper;
import cn.fangcai.blog.core.model.entity.*;
import cn.fangcai.blog.core.model.req.studio.StudioReq;
import cn.fangcai.blog.core.model.res.community.CommunityRes;
import cn.fangcai.blog.core.model.res.studio.StudioRes;
import cn.fangcai.common.model.dto.FcPageRes;
import cn.fangcai.blog.uitls.AiClient;
import cn.fangcai.blog.uitls.PlainText;
import cn.fangcai.common.model.exception.FcBusinessException;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.LocalDateTime;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;

import static cn.fangcai.blog.core.service.impl.BootcampSupport.*;
import static cn.fangcai.blog.core.service.impl.CommunitySupport.requireUser;

/**
 * 个人 AI 对话。对话只对创建者可见，后台不提供查看入口。
 */
@Service
@RequiredArgsConstructor
public class AiChatService {

    static final String DEFAULT_SYSTEM = "你是一名耐心的学习助手，请用简体中文清晰、准确地回答用户的学习问题。";
    private static final int MAX_CHATS = 100;
    private static final int MAX_MESSAGES = 200;
    private static final int CONTEXT_MESSAGES = 12;

    private final AiChatMapper mapper;
    private final AiChatMessageMapper messageMapper;
    private final AiConfigService config;
    private final AiClient client;
    private final TransactionTemplate tx;
    private final PointsService points;
    private final cn.fangcai.blog.core.mapper.UserMapper userMapper;
    private final PracticeService practice;
    private final AiReplyService replies;
    private final AiSceneContext scenes;
    private final Set<Integer> running = ConcurrentHashMap.newKeySet();
    private final Map<Integer, AiClient.StreamHandle> handles = new ConcurrentHashMap<>();

    public StudioRes.AiStatus status(Integer userId) {
        Map<Integer, AiModel> models = config.models();
        boolean vip = CommunitySupport.isVip(userMapper.selectById(requireUser(userId)));
        List<StudioRes.Skill> skills = config.skills(config.prompts(AiConfigService.CHAT), models).values().stream()
                .filter(s -> s.getName() == null || !s.getName().contains("视频"))
                .map(s -> {
                    int level = s.getAccessLevel() == null ? 0 : s.getAccessLevel();
                    boolean need = s.getNeedContext() != null && s.getNeedContext() == 1;
                    boolean available = !need && (level <= 0 || vip);
                    return new StudioRes.Skill(s.getId(), s.getName(), s.getDescription(), s.getPlaceholder(), s.getModelId(),
                            level, need, s.getExampleQuery() == null ? "" : s.getExampleQuery(),
                            s.getEntryHint() == null ? "" : s.getEntryHint(),
                            s.getContextKind() == null || s.getContextKind().isBlank() ? "none" : s.getContextKind(),
                            available);
                })
                .toList();
        List<StudioRes.ChatModel> options = models.values().stream()
                .map(m -> new StudioRes.ChatModel(m.getId(), m.getName(), AiConfigService.cost(m))).toList();
        IntSummaryStatistics costs = options.stream().mapToInt(StudioRes.ChatModel::pointsCost).summaryStatistics();
        return new StudioRes.AiStatus(client.configured(), client.configured() && !models.isEmpty(), options, skills,
                config.dailyLimit(), usedToday(requireUser(userId)), points.aiBalance(userId),
                options.isEmpty() ? 0 : costs.getMin(), options.isEmpty() ? 0 : costs.getMax(), vip);
    }

    public FcPageRes<CommunityRes.PointsItem> usage(
            Integer userId, Integer page, Integer size) {
        return points.records(userId, PointsService.AI_CHAT, page, size);
    }

    private long usedToday(Integer userId) {
        return messageMapper.countSent(userId, today().atStartOfDay());
    }

    public List<StudioRes.Chat> list(Integer userId) {
        return mapper.selectList(mine(userId).orderByDesc(AiChat::getLastTime, AiChat::getId)).stream()
                .map(c -> new StudioRes.Chat(c.getId(), c.getTitle(), c.getLastTime())).toList();
    }

    public StudioRes.ChatDetail detail(Integer id, Integer userId) {
        AiChat c = require(id, userId);
        return detail(id, userId, null, null);
    }

    private StudioRes.ChatDetail detail(Integer id, Integer userId, String template, String templateName) {
        AiChat c = require(id, userId);
        return new StudioRes.ChatDetail(c.getId(), c.getTitle(), c.getSkillId(), c.getModelId(),
                messageMapper.selectList(messagesOf(c).orderByAsc(AiChatMessage::getId)).stream()
                        .map(m -> new StudioRes.ChatMessage(m.getId(), m.getRole(), m.getContent(), m.getSendTime(), m.getThinkSeconds()))
                        .toList(), template, templateName, c.getContextPayload() == null ? "" : c.getContextPayload());
    }

    public void delete(Integer id, Integer userId) {
        tx.executeWithoutResult(s -> {
            if (mapper.delete(mine(userId).eq(AiChat::getId, id)) == 0) {
                throw new FcBusinessException(BlogErrorCodeEnum.AI_CHAT_NOT_FOUND);
            }
            messageMapper.delete(Wrappers.<AiChatMessage>lambdaQuery()
                    .eq(AiChatMessage::getChatId, id).eq(AiChatMessage::getUserId, userId));
        });
    }

    /** 调用模型期间不占用数据库连接；成功后才保存这一轮问答 */
    public StudioRes.ChatDetail send(StudioReq.ChatSend req, Integer userId) {
        requireUser(userId);
        StudioRes.ChatDetail refused = refuseKnowledge(req, userId);
        if (refused != null) {
            return refused;
        }
        client.requireConfigured();
        if (!running.add(userId)) {
            throw new FcBusinessException(BlogErrorCodeEnum.AI_BUSY);
        }
        try {
            SkillHit hit = skillHit(req, userId);
            return detail(doSend(req, userId), userId, hit.code(), hit.name());
        } finally {
            running.remove(userId);
        }
    }

    private Integer doSend(StudioReq.ChatSend req, Integer userId) {
        String content = ThesisService.required(PlainText.clean(req.getContent()), "请输入内容");
        if (usedToday(userId) >= config.dailyLimit()) {
            throw badRequest("今天的 " + config.dailyLimit() + " 次对话额度已用完");
        }
        AiChat chat = req.getChatId() == null ? null : require(req.getChatId(), userId);
        if (chat == null && mapper.selectCount(mine(userId)) >= MAX_CHATS) {
            throw badRequest("最多保留 " + MAX_CHATS + " 个对话，请先删除一些旧对话");
        }
        if (chat != null && messageMapper.selectCount(messagesOf(chat)) >= MAX_MESSAGES) {
            throw badRequest("这个对话太长了，请新建一个对话");
        }
        Integer skillId = chat == null ? req.getSkillId() : chat.getSkillId();
        Map<Integer, AiModel> models = config.models();
        Map<Integer, AiPrompt> prompts = config.prompts(AiConfigService.CHAT);
        AiSkill skill = skillId == null ? null : config.skills(prompts, models).get(skillId);
        if (skillId != null && skill == null) {
            throw badRequest("该技能已下线，请新建一个对话");
        }
        requireProjectMaterials(skill, userId);
        requireSkillAccess(skill, userId);
        Integer modelId = skill != null && skill.getModelId() != null ? skill.getModelId() : req.getModelId();
        if (modelId == null && chat != null && models.containsKey(chat.getModelId())) {
            modelId = chat.getModelId();
        }
        AiModel model = AiConfigService.pickModel(models, modelId);
        int cost = AiConfigService.cost(model);
        points.requireBalance(userId, cost);

        List<AiClient.Message> context = new ArrayList<>();
        context.add(new AiClient.Message("system", skill == null ? DEFAULT_SYSTEM : prompts.get(skill.getPromptId()).getContent()));
        String payload = scenes.payload(req, chat);
        String sceneText = scenes.text(skill, payload, userId);
        if (sceneText != null && !sceneText.isBlank()) {
            context.add(new AiClient.Message("system", sceneText));
        }
        SolverSkill.Hit hit = replies.resolve(content);
        if (hit != null) {
            context.add(new AiClient.Message("system", hit.content()));
        }
        ProjectMaterialSkill.Hit material = ProjectMaterialSkill.resolve(skill, content, sceneText);
        if (material != null) {
            context.add(new AiClient.Message("system", material.content()));
        }
        StudyAgentSkill.Hit study = StudyAgentSkill.resolve(skill, content, sceneText);
        if (study != null) {
            context.add(new AiClient.Message("system", study.content()));
        }
        if (chat != null && !singleTurn(skill)) {
            List<AiChatMessage> recent = messageMapper.selectList(messagesOf(chat)
                    .orderByDesc(AiChatMessage::getId).last("LIMIT " + CONTEXT_MESSAGES));
            Collections.reverse(recent);
            recent.forEach(m -> context.add(new AiClient.Message(m.getRole(), m.getContent())));
        }
        context.add(new AiClient.Message("user", content));
        long started = System.currentTimeMillis();
        String reply = client.complete(model.getModelCode(), model.getTemperature(), model.getMaxTokens(), context);
        int thinkSeconds = (int) Math.max(1, Math.round((System.currentTimeMillis() - started) / 1000.0));

        return persist(userId, chat, skillId, skill, model, cost, content, reply, thinkSeconds, payload);
    }

    /** 流式发送。回调在模型输出过程中触发，保存成功后返回完整对话 */
    public StudioRes.ChatDetail sendStream(StudioReq.ChatSend req, Integer userId,
                                           java.util.function.Consumer<String> onDelta) {
        requireUser(userId);
        StudioRes.ChatDetail refused = refuseKnowledge(req, userId);
        if (refused != null) {
            if (onDelta != null) {
                onDelta.accept(StudyAgentSkill.REFUSE);
            }
            return refused;
        }
        client.requireConfigured();
        if (!running.add(userId)) {
            throw new FcBusinessException(BlogErrorCodeEnum.AI_BUSY);
        }
        AiClient.StreamHandle handle = new AiClient.StreamHandle();
        handles.put(userId, handle);
        StringBuilder partial = new StringBuilder();
        try {
            SkillHit hit = skillHit(req, userId);
            java.util.function.Consumer<String> tap = delta -> {
                if (delta != null && !delta.isEmpty()) {
                    partial.append(delta);
                }
                if (onDelta != null) {
                    onDelta.accept(delta);
                }
            };
            return detail(doSendStream(req, userId, tap, handle), userId, hit.code(), hit.name());
        } catch (FcBusinessException e) {
            if (handle.cancelled()) {
                throw new StoppedException(partial.toString());
            }
            throw e;
        } catch (RuntimeException e) {
            if (handle.cancelled() || causedByDisconnect(e)) {
                throw new StoppedException(partial.toString());
            }
            throw e;
        } finally {
            handles.remove(userId, handle);
            running.remove(userId);
        }
    }

    /** 停止当前用户正在进行的流式生成，并中断对应的上游请求 */
    public void stop(Integer userId) {
        requireUser(userId);
        AiClient.StreamHandle handle = handles.get(userId);
        if (handle != null) {
            handle.cancel();
        }
    }

    /** 用户主动停止或客户端断开。本轮不落库、不扣积分。 */
    public static final class StoppedException extends RuntimeException {
        private final String partial;

        public StoppedException(String partial) {
            super("已停止生成");
            this.partial = partial == null ? "" : partial;
        }

        public String partial() {
            return partial;
        }
    }

    private static boolean causedByDisconnect(Throwable error) {
        for (Throwable t = error; t != null; t = t.getCause()) {
            if (t instanceof java.io.IOException || t instanceof IllegalStateException) {
                String message = t.getMessage();
                if (t instanceof java.io.IOException) {
                    return true;
                }
                if (message != null && message.contains("Broken pipe")) {
                    return true;
                }
            }
        }
        return false;
    }

    private Integer doSendStream(StudioReq.ChatSend req, Integer userId, java.util.function.Consumer<String> onDelta,
                                 AiClient.StreamHandle handle) {
        Prepared prepared = prepare(req, userId);
        long started = System.currentTimeMillis();
        String reply = client.completeStream(prepared.model.getModelCode(), prepared.model.getTemperature(),
                prepared.model.getMaxTokens(), prepared.context, onDelta, handle);
        if (handle.cancelled()) {
            throw new StoppedException("");
        }
        int thinkSeconds = (int) Math.max(1, Math.round((System.currentTimeMillis() - started) / 1000.0));
        return persist(userId, prepared.chat, prepared.skillId, prepared.skill, prepared.model, prepared.cost,
                prepared.content, reply, thinkSeconds, prepared.payload);
    }

    private record Prepared(String content, AiChat chat, Integer skillId, AiSkill skill, AiModel model, int cost,
                            List<AiClient.Message> context, String payload) {
    }

    private SkillHit skillHit(StudioReq.ChatSend req, Integer userId) {
        String content = PlainText.clean(req.getContent());
        SolverSkill.Hit solver = replies.resolve(content);
        if (solver != null) {
            return new SkillHit(solver.code(), solver.name());
        }
        AiChat chat = req.getChatId() == null ? null : mapper.selectOne(mine(userId).eq(AiChat::getId, req.getChatId()));
        Integer skillId = chat == null ? req.getSkillId() : chat.getSkillId();
        Map<Integer, AiModel> models = config.models();
        Map<Integer, AiPrompt> prompts = config.prompts(AiConfigService.CHAT);
        AiSkill skill = skillId == null ? null : config.skills(prompts, models).get(skillId);
        String payload = scenes.payload(req, chat);
        String sceneText = "";
        try {
            sceneText = scenes.text(skill, payload, userId);
        } catch (RuntimeException ignored) {
            sceneText = "";
        }
        ProjectMaterialSkill.Hit material = ProjectMaterialSkill.resolve(skill, content, sceneText);
        if (material != null) {
            return new SkillHit(material.code(), material.name());
        }
        StudyAgentSkill.Hit study = StudyAgentSkill.resolve(skill, content, sceneText);
        return study == null ? new SkillHit(null, null) : new SkillHit(study.code(), study.name());
    }

    private static boolean singleTurn(AiSkill skill) {
        return StudyAgentSkill.isLearnSkill(skill) || ProjectMaterialSkill.isProjectSkill(skill);
    }

    private StudioRes.ChatDetail refuseKnowledge(StudioReq.ChatSend req, Integer userId) {
        String content = ThesisService.required(PlainText.clean(req.getContent()), "请输入内容");
        AiChat chat = req.getChatId() == null ? null : require(req.getChatId(), userId);
        Integer skillId = chat == null ? req.getSkillId() : chat.getSkillId();
        Map<Integer, AiModel> models = config.models();
        Map<Integer, AiPrompt> prompts = config.prompts(AiConfigService.CHAT);
        AiSkill skill = skillId == null ? null : config.skills(prompts, models).get(skillId);
        if (!StudyAgentSkill.refuseKnowledge(skill, content)) {
            return null;
        }
        requireProjectMaterials(skill, userId);
        requireSkillAccess(skill, userId);
        String payload = scenes.payload(req, chat);
        scenes.text(skill, payload, userId);
        Integer modelId = skill != null && skill.getModelId() != null ? skill.getModelId() : req.getModelId();
        if (modelId == null && chat != null && models.containsKey(chat.getModelId())) {
            modelId = chat.getModelId();
        }
        AiModel model = models.isEmpty() ? null : AiConfigService.pickModel(models, modelId);
        if (model == null) {
            throw badRequest("暂无可用的 AI 模型");
        }
        Integer id = persist(userId, chat, skillId, skill, model, 0, content, StudyAgentSkill.REFUSE, 1, payload);
        return detail(id, userId, "study_knowledge_refuse", "拒绝回答");
    }

    private record SkillHit(String code, String name) {
    }

    private void requireSkillAccess(AiSkill skill, Integer userId) {
        if (skill == null) {
            return;
        }
        int level = skill.getAccessLevel() == null ? 0 : skill.getAccessLevel();
        if (level > 0 && !CommunitySupport.isVip(userMapper.selectById(userId))) {
            throw badRequest(level >= 2 ? "当前场景需SVIP才可使用" : "当前场景需VIP才可使用");
        }
    }

    private void requireProjectMaterials(AiSkill skill, Integer userId) {
        if (ProjectMaterialSkill.isLearnSkill(skill) && !scenes.materialsReady(userId)) {
            throw badRequest(ProjectMaterialSkill.MATERIALS_HINT);
        }
    }

    private Prepared prepare(StudioReq.ChatSend req, Integer userId) {
        String content = ThesisService.required(PlainText.clean(req.getContent()), "请输入内容");
        if (usedToday(userId) >= config.dailyLimit()) {
            throw badRequest("今天的 " + config.dailyLimit() + " 次对话额度已用完");
        }
        AiChat chat = req.getChatId() == null ? null : require(req.getChatId(), userId);
        if (chat == null && mapper.selectCount(mine(userId)) >= MAX_CHATS) {
            throw badRequest("最多保留 " + MAX_CHATS + " 个对话，请先删除一些旧对话");
        }
        if (chat != null && messageMapper.selectCount(messagesOf(chat)) >= MAX_MESSAGES) {
            throw badRequest("这个对话太长了，请新建一个对话");
        }
        Integer skillId = chat == null ? req.getSkillId() : chat.getSkillId();
        Map<Integer, AiModel> models = config.models();
        Map<Integer, AiPrompt> prompts = config.prompts(AiConfigService.CHAT);
        AiSkill skill = skillId == null ? null : config.skills(prompts, models).get(skillId);
        if (skillId != null && skill == null) {
            throw badRequest("该技能已下线，请新建一个对话");
        }
        requireProjectMaterials(skill, userId);
        requireSkillAccess(skill, userId);
        Integer modelId = skill != null && skill.getModelId() != null ? skill.getModelId() : req.getModelId();
        if (modelId == null && chat != null && models.containsKey(chat.getModelId())) {
            modelId = chat.getModelId();
        }
        AiModel model = AiConfigService.pickModel(models, modelId);
        int cost = AiConfigService.cost(model);
        points.requireBalance(userId, cost);
        List<AiClient.Message> context = new ArrayList<>();
        context.add(new AiClient.Message("system", skill == null ? DEFAULT_SYSTEM : prompts.get(skill.getPromptId()).getContent()));
        String payload = scenes.payload(req, chat);
        String sceneText = scenes.text(skill, payload, userId);
        if (sceneText != null && !sceneText.isBlank()) {
            context.add(new AiClient.Message("system", sceneText));
        }
        SolverSkill.Hit hit = replies.resolve(content);
        if (hit != null) {
            context.add(new AiClient.Message("system", hit.content()));
        }
        ProjectMaterialSkill.Hit material = ProjectMaterialSkill.resolve(skill, content, sceneText);
        if (material != null) {
            context.add(new AiClient.Message("system", material.content()));
        }
        StudyAgentSkill.Hit study = StudyAgentSkill.resolve(skill, content, sceneText);
        if (study != null) {
            context.add(new AiClient.Message("system", study.content()));
        }
        if (chat != null && !singleTurn(skill)) {
            List<AiChatMessage> recent = messageMapper.selectList(messagesOf(chat)
                    .orderByDesc(AiChatMessage::getId).last("LIMIT " + CONTEXT_MESSAGES));
            Collections.reverse(recent);
            recent.forEach(m -> context.add(new AiClient.Message(m.getRole(), m.getContent())));
        }
        context.add(new AiClient.Message("user", content));
        return new Prepared(content, chat, skillId, skill, model, cost, context, payload);
    }

    private Integer persist(Integer userId, AiChat chat, Integer skillId, AiSkill skill, AiModel model, int cost,
                            String content, String reply, int thinkSeconds) {
        return persist(userId, chat, skillId, skill, model, cost, content, reply, thinkSeconds, "");
    }

    private Integer persist(Integer userId, AiChat chat, Integer skillId, AiSkill skill, AiModel model, int cost,
                            String content, String reply, int thinkSeconds, String payload) {
        return tx.execute(s -> {
            // 先锁用户行，再做其他读写
            points.spend(userId, cost, UUID.randomUUID().toString(),
                    (skill == null ? "通用聊天" : skill.getName()) + " · " + model.getName());
            LocalDateTime now = now();
            Integer id;
            if (chat == null) {
                AiChat c = new AiChat();
                c.setUserId(userId);
                c.setTitle(PlainText.abbreviate(PlainText.line(content), 30));
                c.setSkillId(skillId);
                c.setModelId(model.getId());
                c.setContextPayload(payload == null ? "" : payload);
                c.setLastTime(now);
                mapper.insert(c);
                id = c.getId();
            } else {
                id = chat.getId();
                if (mapper.update(null, Wrappers.<AiChat>lambdaUpdate().eq(AiChat::getId, id).eq(AiChat::getUserId, userId)
                        .set(AiChat::getModelId, model.getId()).set(AiChat::getLastTime, now)) == 0) {
                    throw new FcBusinessException(BlogErrorCodeEnum.AI_CHAT_NOT_FOUND);
                }
            }
            insert(id, userId, "user", content, now, null);
            insert(id, userId, "assistant", reply, now, thinkSeconds);
            return id;
        });
    }

    private void insert(Integer chatId, Integer userId, String role, String content, LocalDateTime time, Integer thinkSeconds) {
        AiChatMessage m = new AiChatMessage();
        m.setChatId(chatId);
        m.setUserId(userId);
        m.setRole(role);
        m.setContent(content);
        m.setSendTime(time);
        m.setThinkSeconds(thinkSeconds);
        messageMapper.insert(m);
    }

    private static LambdaQueryWrapper<AiChatMessage> messagesOf(AiChat c) {
        return Wrappers.<AiChatMessage>lambdaQuery()
                .eq(AiChatMessage::getChatId, c.getId()).eq(AiChatMessage::getUserId, c.getUserId());
    }

    private static LambdaQueryWrapper<AiChat> mine(Integer userId) {
        return Wrappers.<AiChat>lambdaQuery().eq(AiChat::getUserId, requireUser(userId));
    }

    private AiChat require(Integer id, Integer userId) {
        AiChat c = mapper.selectOne(mine(userId).eq(AiChat::getId, id));
        if (c == null) {
            throw new FcBusinessException(BlogErrorCodeEnum.AI_CHAT_NOT_FOUND);
        }
        return c;
    }
}
