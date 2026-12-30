package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.core.mapper.*;
import cn.fangcai.blog.core.model.entity.*;
import cn.fangcai.blog.core.model.req.UserEditReq;
import cn.fangcai.blog.core.model.req.community.CommunityReq;
import cn.fangcai.blog.core.model.res.community.CommunityRes;
import cn.fangcai.blog.core.service.IUserService;
import cn.fangcai.blog.uitls.PlainText;
import com.baomidou.mybatisplus.core.toolkit.Wrappers;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import static cn.fangcai.blog.core.service.impl.BootcampSupport.badRequest;
import static cn.fangcai.blog.core.service.impl.CommunitySupport.*;

/**
 * 个人中心。昵称和头像文字沿用已有的用户资料修改逻辑。
 */
@Service
@RequiredArgsConstructor
public class ProfileService {

    private final CommunitySupport support;
    private final BootcampSupport db;
    private final IUserService userService;
    private final UserProfileMapper profileMapper;
    private final UserFavoriteMapper favoriteMapper;
    private final SiteCommentMapper commentMapper;
    private final MindMapMapper mindMapMapper;
    private final PointsService points;
    private final MessageService messages;
    private final PracticeService practice;

    public CommunityRes.Profile profile(Integer userId) {
        User u = support.user(userId);
        UserProfile ext = profileMapper.selectOne(Wrappers.<UserProfile>lambdaQuery().eq(UserProfile::getUserId, userId));
        int total = points.total(userId);
        long punchDays = db.punchRecordMapper.selectList(Wrappers.<PunchRecord>query()
                .select("DISTINCT punch_date").eq("user_id", userId)).size();
        return new CommunityRes.Profile(u.getId(), u.getLoginName(), u.getNickName(), u.getAvatar(), u.getAvatarStr(),
                ext == null ? "" : ext.getBio(), isVip(u), u.getVipEndTime(), u.getCreateTime(),
                total, PointsService.levelName(total),
                favoriteMapper.selectCount(Wrappers.<UserFavorite>lambdaQuery().eq(UserFavorite::getUserId, userId)),
                commentMapper.selectCount(Wrappers.<SiteComment>lambdaQuery().eq(SiteComment::getUserId, userId)),
                messages.unread(userId),
                mindMapMapper.selectCount(Wrappers.<MindMap>lambdaQuery().eq(MindMap::getUserId, userId)),
                db.learnRecordMapper.selectCount(Wrappers.<LearnRecord>lambdaQuery()
                        .eq(LearnRecord::getUserId, userId).eq(LearnRecord::getLearned, 1)),
                punchDays, practice.stats(userId, null).answeredCount(),
                points.balance(userId), points.aiBalance(userId));
    }

    @Transactional
    public void save(CommunityReq.ProfileSave req, Integer userId) {
        UserEditReq edit = new UserEditReq();
        edit.setUserId(requireUser(userId));
        edit.setNickName(PlainText.line(req.getNickName()));
        edit.setAvatarStr(PlainText.line(req.getAvatarStr()));
        if (edit.getNickName().isEmpty() || edit.getAvatarStr().isEmpty()) {
            throw badRequest("昵称和头像文字不能为空");
        }
        userService.editUser(edit);
        profileMapper.upsert(userId, PlainText.clean(req.getBio()));
    }
}
