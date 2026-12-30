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
    private final Set<Integer> running = ConcurrentHashMap.newKeySet();

    public StudioRes.AiStatus status(Integer userId) {
        Map<Integer, AiModel> models = config.models();
        boolean vip = CommunitySupport.isVip(userMapper.selectById(requireUser(userId)));
        List<StudioRes.Skill> skills = config.skills(config.prompts(AiConfigService.CHAT), models).values().stream()
                .map(s -> {
                    int level = s.getAccessLevel() == null ? 0 : s.getAccessLevel();
                    boolean need = s.getNeedContext() != null && s.getNeedContext() == 1;
                    boolean available = !need && (level <= 0 || vip);
                    return new StudioRes.Skill(s.getId(), s.getName(), s.getDescription(), s.getPlaceholder(), s.getModelId(),
                            level, need, s.getExampleQuery() == null ? "" : s.getExampleQuery(), available);
                })
                .toList();
        List<StudioRes.ChatModel> options = models.values().stream()
                .map(m -> new StudioRes.ChatModel(m.getId(), m.getName(), AiConfigService.cost(m))).toList();
        IntSummaryStatistics costs = options.stream().mapToInt(StudioRes.ChatModel::pointsCost).summaryStatistics();
        return new StudioRes.AiStatus(client.configured(), client.configured() && !models.isEmpty(), options, skills,
                config.dailyLimit(), usedToday(requireUser(userId)), points.aiBalance(userId),
                options.isEmpty() ? 0 : costs.getMin(), options.isEmpty() ? 0 : costs.getMax());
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
        return new StudioRes.ChatDetail(c.getId(), c.getTitle(), c.getSkillId(), c.getModelId(),
                messageMapper.selectList(messagesOf(c).orderByAsc(AiChatMessage::getId)).stream()
                        .map(m -> new StudioRes.ChatMessage(m.getId(), m.getRole(), m.getContent(), m.getSendTime()))
                        .toList());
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
        client.requireConfigured();
        if (!running.add(userId)) {
            throw new FcBusinessException(BlogErrorCodeEnum.AI_BUSY);
        }
        try {
            return detail(doSend(req, userId), userId);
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
        if (skill != null) {
            int level = skill.getAccessLevel() == null ? 0 : skill.getAccessLevel();
            if (skill.getNeedContext() != null && skill.getNeedContext() == 1) {
                throw badRequest("该场景需要先选择上下文，请从对应页面进入");
            }
            if (level > 0 && !CommunitySupport.isVip(userMapper.selectById(userId))) {
                throw badRequest("该场景需要会员权限");
            }
        }
        Integer modelId = skill != null && skill.getModelId() != null ? skill.getModelId() : req.getModelId();
        if (modelId == null && chat != null && models.containsKey(chat.getModelId())) {
            modelId = chat.getModelId();
        }
        AiModel model = AiConfigService.pickModel(models, modelId);
        int cost = AiConfigService.cost(model);
        points.requireBalance(userId, cost);

        List<AiClient.Message> context = new ArrayList<>();
        context.add(new AiClient.Message("system", skill == null ? DEFAULT_SYSTEM : prompts.get(skill.getPromptId()).getContent()));
        if (req.getRecordId() != null || req.getQuestionId() != null) {
            if (req.getRecordId() == null || req.getQuestionId() == null) {
                throw badRequest("请同时提供练习记录和题目");
            }
            context.add(new AiClient.Message("system", practice.agentContext(req.getRecordId(), req.getQuestionId(), userId)));
        }
        if (chat != null) {
            List<AiChatMessage> recent = messageMapper.selectList(messagesOf(chat)
                    .orderByDesc(AiChatMessage::getId).last("LIMIT " + CONTEXT_MESSAGES));
            Collections.reverse(recent);
            recent.forEach(m -> context.add(new AiClient.Message(m.getRole(), m.getContent())));
        }
        context.add(new AiClient.Message("user", content));
        String reply = client.complete(model.getModelCode(), model.getTemperature(), model.getMaxTokens(), context);

        return tx.execute(s -> {
            // 先锁用户行，再做其他读写
            points.spend(userId, cost, UUID.randomUUID().toString(),
                    (skill == null ? "通用问答" : skill.getName()) + " · " + model.getName());
            LocalDateTime now = now();
            Integer id;
            if (chat == null) {
                AiChat c = new AiChat();
                c.setUserId(userId);
                c.setTitle(PlainText.abbreviate(PlainText.line(content), 30));
                c.setSkillId(skillId);
                c.setModelId(model.getId());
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
            insert(id, userId, "user", content, now);
            insert(id, userId, "assistant", reply, now);
            return id;
        });
    }

    private void insert(Integer chatId, Integer userId, String role, String content, LocalDateTime time) {
        AiChatMessage m = new AiChatMessage();
        m.setChatId(chatId);
        m.setUserId(userId);
        m.setRole(role);
        m.setContent(content);
        m.setSendTime(time);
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
