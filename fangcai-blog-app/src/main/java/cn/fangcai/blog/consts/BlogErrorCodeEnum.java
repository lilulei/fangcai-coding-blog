package cn.fangcai.blog.consts;


import cn.fangcai.common.model.exception.IError;
import lombok.Getter;
import org.springframework.http.HttpStatus;

/**
 * @author MouFangCai
 * @date 2023/3/21 23:23
 * @description
 */
public enum BlogErrorCodeEnum implements IError {


    /**
     * 2xx 系列：用户相关
     */



    LONGIN_NAME_OR_PASS_WORD_ERROR(HttpStatus.BAD_REQUEST.value(), "210", "用户名或密码错误！"),

    USER_UN_ENABLED(HttpStatus.UNAUTHORIZED.value(), "220", "用户已被禁用！请联系站长解封！"),

    INVALID_VIP_TOKEN(HttpStatus.BAD_REQUEST.value(), "230", "兑换码无效！请校对后再试！如有疑问请联系站长！"),

    USER_NOT_FOUND(HttpStatus.NOT_FOUND.value(), "221", "用户不存在"),

    ROLE_NOT_FOUND(HttpStatus.NOT_FOUND.value(), "240", "角色不存在"),

    ROLE_PROTECTED(HttpStatus.BAD_REQUEST.value(), "241", "内置角色不能删除或停用"),

    ROLE_NAME_DUP(HttpStatus.BAD_REQUEST.value(), "242", "角色名已存在"),

    ROLE_IN_USE(HttpStatus.BAD_REQUEST.value(), "243", "还有用户使用该角色，请先改派后再删除"),

    ROLE_REQUIRED(HttpStatus.BAD_REQUEST.value(), "244", "请至少选择一个角色"),

    LAST_SUPER_ADMIN(HttpStatus.BAD_REQUEST.value(), "245", "至少保留一名超级管理员"),


    VIP_EXCHANGE_LIMIT(HttpStatus.BAD_REQUEST.value(), "231", "你已经兑换过了！请勿重复兑换！"),



    /**
     * 3xx 系列：文章相关
     */

    ARTICLE_UN_PUBLISHED(HttpStatus.BAD_REQUEST.value(), "300", "非法请求，不存在的文章！"),

    COURSE_UN_PUBLISHED(HttpStatus.BAD_REQUEST.value(), "301", "非法请求，不存在的教程！"),

    /**
     * 4xx 系列：站点相关
     */

    WEB_SITE_CATE_NOT_FOUND(HttpStatus.BAD_REQUEST.value(), "400", "非法请求，不存在的站点分类！"),




    /**
     * 5xx 系列：微信相关
     */
    WX_SIGNATURE_ERROR(HttpStatus.BAD_REQUEST.value(), "500", "微信签名验证失败！"),
    WX_CODE_EXPIRED(HttpStatus.BAD_REQUEST.value(), "501", "验证码已过期，请重新获取！"),
    DEV_WX_LOGIN_FORBIDDEN(HttpStatus.FORBIDDEN.value(), "502", "本地微信登录测试仅限本机开发环境使用！"),
    DEV_WX_LOGIN_ALIAS_INVALID(HttpStatus.BAD_REQUEST.value(), "503", "测试用户标识只能包含字母、数字、下划线和短横线，最长 32 位！"),

    /**
     * 6xx 系列：训练营相关
     */
    BOOTCAMP_NOT_FOUND(HttpStatus.NOT_FOUND.value(), "600", "训练营不存在或未发布"),
    LEARN_CARD_NOT_FOUND(HttpStatus.NOT_FOUND.value(), "601", "知识卡片不存在或未发布"),
    ANKI_CARD_NOT_FOUND(HttpStatus.NOT_FOUND.value(), "602", "Anki 卡片不存在或未发布"),
    ANKI_CARD_NOT_DUE(HttpStatus.BAD_REQUEST.value(), "603", "这张卡片今天已经复习过了"),

    /**
     * 7xx 系列：刷题相关
     */
    PRACTICE_PAPER_NOT_FOUND(HttpStatus.NOT_FOUND.value(), "700", "试卷不存在或未发布"),
    PRACTICE_RECORD_NOT_FOUND(HttpStatus.NOT_FOUND.value(), "701", "刷题记录不存在"),
    PRACTICE_QUESTION_NOT_FOUND(HttpStatus.NOT_FOUND.value(), "702", "题目不存在或已下线"),
    PRACTICE_FINISHED(HttpStatus.BAD_REQUEST.value(), "703", "本轮练习已结束"),
    PRACTICE_ALREADY_ANSWERED(HttpStatus.BAD_REQUEST.value(), "704", "这道题在本轮已经作答过了"),
    PRACTICE_CATE_NOT_FOUND(HttpStatus.NOT_FOUND.value(), "705", "科目不存在"),
    PRACTICE_NO_ERRORS(HttpStatus.BAD_REQUEST.value(), "706", "没有可以重练的错题"),
    /**
     * 8xx 系列：站点公共能力
     */
    COMMUNITY_TARGET_NOT_FOUND(HttpStatus.NOT_FOUND.value(), "800", "内容不存在或已下线"),
    COMMENT_NOT_FOUND(HttpStatus.NOT_FOUND.value(), "801", "评论不存在或已删除"),
    COMMENT_DISABLED(HttpStatus.BAD_REQUEST.value(), "802", "评论功能暂时关闭"),
    COMMENT_TOO_FREQUENT(HttpStatus.BAD_REQUEST.value(), "803", "评论太频繁了，请稍后再试"),
    MESSAGE_NOT_FOUND(HttpStatus.NOT_FOUND.value(), "804", "站内信不存在"),
    ALREADY_CHECKED_IN(HttpStatus.BAD_REQUEST.value(), "805", "今天已经签到过了"),
    MIND_MAP_NOT_FOUND(HttpStatus.NOT_FOUND.value(), "806", "思维导图不存在"),
    MEDIA_NOT_FOUND(HttpStatus.NOT_FOUND.value(), "807", "媒体文件不存在"),
    MEDIA_IN_USE(HttpStatus.BAD_REQUEST.value(), "808", "该文件仍被引用，不能删除"),
    MEDIA_DELETE_FAILED(HttpStatus.BAD_REQUEST.value(), "809", "物理删除失败，文件尚未删除"),
    /**
     * 9xx 系列：论文与 AI
     */
    THESIS_NOT_FOUND(HttpStatus.NOT_FOUND.value(), "900", "论文不存在"),
    THESIS_PROJECT_NOT_FOUND(HttpStatus.NOT_FOUND.value(), "901", "项目不存在"),
    THESIS_STATE_CHANGED(HttpStatus.BAD_REQUEST.value(), "902", "论文状态已变化，请刷新后重试"),
    AI_NOT_CONFIGURED(HttpStatus.BAD_REQUEST.value(), "903", "AI 服务尚未配置，暂时无法使用"),
    AI_CHAT_NOT_FOUND(HttpStatus.NOT_FOUND.value(), "904", "对话不存在"),
    AI_CALL_FAILED(HttpStatus.BAD_REQUEST.value(), "905", "AI 服务暂时不可用，请稍后重试"),
    AI_BUSY(HttpStatus.BAD_REQUEST.value(), "906", "上一条请求还在处理中，请稍候"),
    AI_STOPPED(HttpStatus.BAD_REQUEST.value(), "907", "已停止生成"),

  ;



    BlogErrorCodeEnum(Integer statusCode, String errorCode, String msg) {
        this.httpStatus = statusCode;
        this.errorCode = errorCode;
        this.msg = msg;
    }

    @Getter
    private final Integer httpStatus;

    private final String errorCode;

    @Getter
    private final String msg;

    public String getErrorCode() {
        String FLAG = "fangcai-auth";
        String SPLIT_STR = "_";
        return FLAG + SPLIT_STR + httpStatus + SPLIT_STR + errorCode;
    }

}
