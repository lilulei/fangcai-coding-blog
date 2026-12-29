package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.consts.BlogErrorCodeEnum;
import cn.fangcai.blog.core.mapper.UserMessageMapper;
import cn.fangcai.blog.core.model.entity.UserMessage;
import cn.fangcai.blog.core.model.res.community.CommunityRes;
import cn.fangcai.blog.uitls.PlainText;
import cn.fangcai.common.model.dto.FcPageRes;
import cn.fangcai.common.model.exception.FcBusinessException;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import static cn.fangcai.blog.core.service.impl.BootcampSupport.*;
import static cn.fangcai.blog.core.service.impl.CommunitySupport.*;

/**
 * 站内信。消息只由服务端生成，用户只能读写自己的收件箱。
 */
@Service
@RequiredArgsConstructor
public class MessageService {

    static final int SYSTEM = 1;
    static final int REPLY = 2;

    private final UserMessageMapper mapper;

    void send(Integer toUser, int type, String title, String content, String link) {
        UserMessage m = new UserMessage();
        m.setUserId(toUser);
        m.setMsgType(type);
        m.setTitle(PlainText.abbreviate(title, 128));
        m.setContent(PlainText.abbreviate(content, 500));
        m.setLink(safeLink(link));
        m.setReadFlag(0);
        m.setSendTime(now());
        mapper.insert(m);
    }

    /** 只允许站内路径 */
    static String safeLink(String link) {
        return link != null && link.matches("/[A-Za-z0-9][A-Za-z0-9/_\\-?=&]*") ? link : "";
    }

    public FcPageRes<CommunityRes.Message> list(Integer userId, Integer type, boolean unreadOnly,
                                                Integer page, Integer size) {
        if (type != null && type != SYSTEM && type != REPLY) {
            throw badRequest("消息类型无效");
        }
        Page<UserMessage> p = mapper.selectPage(page(page, size), mine(userId)
                .eq(type != null, UserMessage::getMsgType, type)
                .eq(unreadOnly, UserMessage::getReadFlag, 0)
                .orderByDesc(UserMessage::getSendTime, UserMessage::getId));
        return pageRes(p, p.getRecords().stream().map(m -> new CommunityRes.Message(m.getId(), m.getMsgType(),
                m.getTitle(), m.getContent(), safeLink(m.getLink()), m.getReadFlag() == 1, m.getSendTime())).toList());
    }

    public long unread(Integer userId) {
        return mapper.selectCount(mine(userId).eq(UserMessage::getReadFlag, 0));
    }

    public void markRead(Integer id, Integer userId) {
        if (mapper.selectCount(mine(userId).eq(UserMessage::getId, id)) == 0) {
            throw new FcBusinessException(BlogErrorCodeEnum.MESSAGE_NOT_FOUND);
        }
        mapper.update(null, Wrappers.<UserMessage>lambdaUpdate()
                .eq(UserMessage::getId, id).eq(UserMessage::getUserId, userId).set(UserMessage::getReadFlag, 1));
    }

    public int markAllRead(Integer userId) {
        return mapper.update(null, Wrappers.<UserMessage>lambdaUpdate()
                .eq(UserMessage::getUserId, requireUser(userId)).eq(UserMessage::getReadFlag, 0)
                .set(UserMessage::getReadFlag, 1));
    }

    public void delete(Integer id, Integer userId) {
        if (mapper.delete(mine(userId).eq(UserMessage::getId, id)) == 0) {
            throw new FcBusinessException(BlogErrorCodeEnum.MESSAGE_NOT_FOUND);
        }
    }

    private static LambdaQueryWrapper<UserMessage> mine(Integer userId) {
        return Wrappers.<UserMessage>lambdaQuery().eq(UserMessage::getUserId, requireUser(userId));
    }
}
