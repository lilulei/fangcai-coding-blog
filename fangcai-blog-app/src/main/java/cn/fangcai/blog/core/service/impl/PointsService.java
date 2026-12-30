package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.consts.BlogErrorCodeEnum;
import cn.fangcai.blog.core.mapper.PointsRecordMapper;
import cn.fangcai.blog.core.model.entity.PointsRecord;
import cn.fangcai.blog.core.model.res.community.CommunityRes;
import cn.fangcai.blog.core.service.impl.SiteConfigService.Item;
import cn.fangcai.blog.uitls.PlainText;
import cn.fangcai.common.model.dto.FcPageRes;
import cn.fangcai.common.model.exception.FcBusinessException;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import lombok.RequiredArgsConstructor;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.*;
import java.util.stream.Collectors;

import static cn.fangcai.blog.core.service.impl.BootcampSupport.*;
import static cn.fangcai.blog.core.service.impl.CommunitySupport.*;

/**
 * 积分。发放入口只对服务层开放，数额取自服务端配置；
 * (user_id, rule_code, biz_key) 唯一约束保证同一件事只发放一次。
 */
@Service
@RequiredArgsConstructor
public class PointsService {

    enum Rule {
        CHECKIN("checkin", "每日签到", "每天在积分页签到一次", Item.POINTS_CHECKIN, 1),
        PUNCH("punch", "训练营打卡", "每天首次在训练营打卡", Item.POINTS_PUNCH, 1),
        LEARN_CARD("learn_card", "学完知识卡片", "首次学完一张知识卡片", Item.POINTS_LEARN_CARD, 10),
        DAILY_PRACTICE("daily_practice", "完成每日一练", "每天首次完成一组每日一练", Item.POINTS_DAILY_PRACTICE, 1),
        COMMENT("comment", "发表评论", "在一篇内容下首次发表公开评论", Item.POINTS_COMMENT, 3);

        final String code, label, desc;
        final Item item;
        final int dailyLimit;

        Rule(String code, String label, String desc, Item item, int dailyLimit) {
            this.code = code;
            this.label = label;
            this.desc = desc;
            this.item = item;
            this.dailyLimit = dailyLimit;
        }

        static Rule of(String code) {
            return Arrays.stream(values()).filter(r -> r.code.equals(code)).findFirst().orElse(null);
        }
    }

    /** AI 对话消费，以负数记入流水 */
    static final String AI_CHAT = "ai_chat";

    static final int[] LEVEL_POINTS = {0, 50, 200, 500, 1000, 3000};
    static final String[] LEVEL_NAMES = {"初学者", "入门者", "进阶者", "熟手", "高手", "大师"};

    private final PointsRecordMapper mapper;
    private final SiteConfigService config;
    private final MessageService messages;
    private final cn.fangcai.blog.core.mapper.UserProfileMapper profileMapper;

    /** 0 起始的等级下标 */
    static int levelIndex(int total) {
        int i = 0;
        while (i + 1 < LEVEL_POINTS.length && total >= LEVEL_POINTS[i + 1]) {
            i++;
        }
        return i;
    }

    static String levelName(int total) {
        int i = levelIndex(total);
        return "Lv." + (i + 1) + " " + LEVEL_NAMES[i];
    }

    /** 每日一次的规则 */
    int awardDaily(Integer userId, Rule rule, String remark) {
        LocalDateTime now = now();
        return award(userId, rule, now.toLocalDate().toString(), remark, now);
    }

    int award(Integer userId, Rule rule, String bizKey, String remark) {
        return award(userId, rule, bizKey, remark, now());
    }

    /**
     * 在调用方事务内发放积分。调用方应使用 READ_COMMITTED，使加锁后的读取能看到已提交的流水。
     *
     * @return 本次发放的积分，未发放为 0
     */
    private int award(Integer userId, Rule rule, String bizKey, String remark, LocalDateTime now) {
        requireUser(userId);
        int points = config.values().number(rule.item);
        if (points <= 0 || mapper.lockUser(userId) == null) {
            return 0;
        }
        LocalDate date = now.toLocalDate();
        if (mapper.selectCount(Wrappers.<PointsRecord>lambdaQuery().eq(PointsRecord::getUserId, userId)
                .eq(PointsRecord::getRuleCode, rule.code).eq(PointsRecord::getBizKey, bizKey)) > 0) {
            return 0;
        }
        if (mapper.selectCount(Wrappers.<PointsRecord>lambdaQuery().eq(PointsRecord::getUserId, userId)
                .eq(PointsRecord::getRuleCode, rule.code).eq(PointsRecord::getAwardDate, date)) >= rule.dailyLimit) {
            return 0;
        }
        PointsRecord r = new PointsRecord();
        r.setUserId(userId);
        r.setRuleCode(rule.code);
        r.setBizKey(bizKey);
        r.setPoints(points);
        r.setPointsKind(1);
        r.setRemark(PlainText.abbreviate(remark, 200));
        r.setAwardDate(date);
        r.setAwardTime(now);
        try {
            mapper.insert(r);
        } catch (DuplicateKeyException e) {
            return 0;
        }
        int total = mapper.total(userId);
        if (levelIndex(total) > levelIndex(total - points)) {
            messages.send(userId, MessageService.SYSTEM, "等级提升：" + levelName(total),
                    "你的累计积分已达到 " + total + "，继续保持学习节奏吧。", "/normal-points");
        }
        return points;
    }

    @Transactional(isolation = Isolation.READ_COMMITTED)
    public int checkin(Integer userId) {
        requireUser(userId);
        if (config.values().number(Item.POINTS_CHECKIN) <= 0) {
            throw badRequest("签到活动暂未开放");
        }
        int points = awardDaily(userId, Rule.CHECKIN, "每日签到");
        if (points == 0) {
            throw new FcBusinessException(BlogErrorCodeEnum.ALREADY_CHECKED_IN);
        }
        return points;
    }

    public int balance(Integer userId) {
        return mapper.balance(requireUser(userId));
    }

    public int aiBalance(Integer userId) {
        requireUser(userId);
        var profile = profileMapper.selectOne(Wrappers.<cn.fangcai.blog.core.model.entity.UserProfile>lambdaQuery()
                .eq(cn.fangcai.blog.core.model.entity.UserProfile::getUserId, userId));
        int granted = profile == null || profile.getAiPoints() == null ? 0 : profile.getAiPoints();
        return granted;
    }

    void requireBalance(Integer userId, int cost) {
        if (cost > 0 && aiBalance(userId) < cost) {
            throw badRequest("AI 积分不足，本轮对话需要 " + cost + " 积分");
        }
    }

    /** 在调用方事务内扣减 AI 积分；锁住用户行后重新检查余额 */
    void spend(Integer userId, int cost, String bizKey, String remark) {
        if (cost <= 0) {
            return;
        }
        if (mapper.lockUser(requireUser(userId)) == null) {
            throw badRequest("用户不存在");
        }
        requireBalance(userId, cost);
        if (profileMapper.addAiPoints(userId, -cost) == 0) {
            throw badRequest("AI 积分不足，本轮对话需要 " + cost + " 积分");
        }
        LocalDateTime now = now();
        PointsRecord r = new PointsRecord();
        r.setUserId(userId);
        r.setRuleCode(AI_CHAT);
        r.setBizKey(bizKey);
        r.setPoints(-cost);
        r.setPointsKind(2);
        r.setRemark(PlainText.abbreviate(remark, 200));
        r.setAwardDate(now.toLocalDate());
        r.setAwardTime(now);
        mapper.insert(r);
    }

    public int total(Integer userId) {
        return mapper.total(requireUser(userId));
    }

    public CommunityRes.Points summary(Integer userId) {
        int total = total(userId);
        LocalDate today = today();
        List<PointsRecord> todays = mapper.selectList(Wrappers.<PointsRecord>lambdaQuery()
                .eq(PointsRecord::getUserId, userId).eq(PointsRecord::getAwardDate, today));
        Map<String, Long> counts = todays.stream()
                .collect(Collectors.groupingBy(PointsRecord::getRuleCode, Collectors.counting()));
        Set<LocalDate> checkins = mapper.selectList(Wrappers.<PointsRecord>lambdaQuery()
                        .select(PointsRecord::getAwardDate)
                        .eq(PointsRecord::getUserId, userId).eq(PointsRecord::getRuleCode, Rule.CHECKIN.code))
                .stream().map(PointsRecord::getAwardDate).collect(Collectors.toSet());
        SiteConfigService.Values values = config.values();
        List<CommunityRes.PointsRule> rules = Arrays.stream(Rule.values())
                .map(r -> new CommunityRes.PointsRule(r.code, r.label, r.desc, values.number(r.item), r.dailyLimit,
                        counts.getOrDefault(r.code, 0L).intValue())).toList();
        int level = levelIndex(total);
        return new CommunityRes.Points(total, todays.stream().mapToInt(PointsRecord::getPoints).filter(v -> v > 0).sum(),
                level + 1, levelName(total), level + 1 < LEVEL_POINTS.length ? LEVEL_POINTS[level + 1] : null,
                PracticeService.dailyStreak(checkins, today), counts.containsKey(Rule.CHECKIN.code),
                rules, records(userId, null, 1, 5).getRecords(), balance(userId), aiBalance(userId));
    }

    public FcPageRes<CommunityRes.PointsItem> records(Integer userId, String ruleCode, Integer page, Integer size) {
        return records(userId, ruleCode, null, page, size);
    }

    public FcPageRes<CommunityRes.PointsItem> records(Integer userId, String ruleCode, Integer kind, Integer page, Integer size) {
        requireUser(userId);
        String code = trim(ruleCode);
        if (!code.isEmpty() && Rule.of(code) == null && !AI_CHAT.equals(code) && !"ai_grant".equals(code)) {
            throw badRequest("积分类型无效");
        }
        if (kind != null && kind != 1 && kind != 2) {
            throw badRequest("积分种类无效");
        }
        Page<PointsRecord> p = mapper.selectPage(page(page, size), Wrappers.<PointsRecord>lambdaQuery()
                .eq(PointsRecord::getUserId, userId)
                .eq(!code.isEmpty(), PointsRecord::getRuleCode, code)
                .eq(kind != null, PointsRecord::getPointsKind, kind)
                .orderByDesc(PointsRecord::getAwardTime, PointsRecord::getId));
        int running = kind != null && kind == 2 ? aiBalance(userId) : balance(userId);
        List<CommunityRes.PointsItem> items = new ArrayList<>();
        for (PointsRecord r : p.getRecords()) {
            Rule rule = Rule.of(r.getRuleCode());
            String name = rule != null ? rule.label : AI_CHAT.equals(r.getRuleCode()) ? "AI 对话"
                    : "ai_grant".equals(r.getRuleCode()) ? "AI 积分发放" : "其他";
            items.add(new CommunityRes.PointsItem(r.getId(), r.getRuleCode(), name,
                    r.getPoints(), r.getRemark(), r.getAwardTime(),
                    r.getPointsKind() == null ? 1 : r.getPointsKind(), running));
            running -= r.getPoints();
        }
        return pageRes(p, items);
    }
}
