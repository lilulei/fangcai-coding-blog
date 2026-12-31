package cn.fangcai.blog.core.model.req.community;

import cn.fangcai.blog.uitls.MindMapTree;
import cn.fangcai.common.model.dto.PageReq;
import jakarta.validation.constraints.*;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 站点公共能力的请求对象。用户身份一律取自登录态，请求中不接受 userId 和积分数值。
 */
public final class CommunityReq {

    private CommunityReq() {
    }

    @Data
    public static class CommentAdd {
        /** 1-文章 2-知识卡片 3-题目 */
        @NotNull(message = "缺少评论对象")
        @Min(value = 1, message = "评论对象类型无效")
        @Max(value = 3, message = "评论对象类型无效")
        private Integer targetType;
        @NotNull(message = "缺少评论对象")
        private Integer targetId;
        private Integer replyToId;
        @NotBlank(message = "评论内容不能为空")
        @Size(max = 1000, message = "评论内容不能超过 1000 字")
        private String content;
    }

    @Data
    public static class ProfileSave {
        @NotBlank(message = "昵称不能为空")
        @Size(max = 32, message = "昵称不能超过 32 个字符")
        private String nickName;
        @NotBlank(message = "头像文字不能为空")
        @Size(max = 32, message = "头像文字不能超过 32 个字符")
        private String avatarStr;
        @Size(max = 200, message = "个人简介不能超过 200 字")
        private String bio;
    }

    @Data
    public static class MindMapSave {
        private Integer id;
        @NotBlank(message = "标题不能为空")
        @Size(max = 100, message = "标题不能超过 100 字")
        private String title;
        private Integer categoryId;
        @NotNull(message = "思维导图内容不能为空")
        private MindMapTree.Node root;
    }

    @Data
    @EqualsAndHashCode(callSuper = true)
    public static class AdminPage extends PageReq {
        @Size(max = 128, message = "关键词过长")
        private String keyword;
        private Integer status;
        private Integer targetType;
        /** 媒体文件筛选：image / pdf / video */
        private String kind;
    }

    @Data
    public static class CategorySave {
        private Integer id;
        @NotBlank(message = "分类名称不能为空")
        @Size(max = 64, message = "分类名称不能超过 64 字")
        private String title;
        @Size(max = 200, message = "分类说明不能超过 200 字")
        private String description;
        @NotNull(message = "顺序号不能为空")
        @Min(value = 0, message = "顺序号不能为负数")
        @Max(value = 99999, message = "顺序号不能超过 99999")
        private Integer orderNum;
    }

    @Data
    public static class ConfigSave {
        @NotBlank(message = "配置项不能为空")
        private String key;
        @NotNull(message = "配置值不能为空")
        @Size(max = 500, message = "配置值不能超过 500 字")
        private String value;
    }
}
