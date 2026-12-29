-- =============================================================
-- 站点公共能力模块增量升级脚本（建表 + 后台权限），可重复执行
-- 适用于已有数据库；新库执行 init-latest.sql 与 init-data.sql 即已包含
-- 依赖：已完成训练营和刷题模块升级
-- 用法：mysql -uroot -p fangcai_blog < upgrade/upgrade-community.sql
-- =============================================================
SET NAMES utf8mb4;

-- -------------------------------------------------------------
-- 站点公共能力模块
-- -------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `site_comment` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '评论人ID',
    `target_type` tinyint(4) NOT NULL DEFAULT '1' COMMENT '对象类型：1-文章 2-知识卡片 3-题目',
    `target_id` int(11) unsigned NOT NULL COMMENT '对象ID',
    `root_id` int(11) unsigned DEFAULT NULL COMMENT '所属顶层评论ID，顶层评论为空',
    `reply_to_id` int(11) unsigned DEFAULT NULL COMMENT '被回复的评论ID',
    `reply_user_id` int(11) unsigned DEFAULT NULL COMMENT '被回复的用户ID',
    `content` varchar(1000) NOT NULL COMMENT '评论内容，纯文本',
    `status` tinyint(4) NOT NULL DEFAULT '1' COMMENT '状态：0-待审核 1-已公开 2-已隐藏',
    `post_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '发表时间',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`),
    KEY `idx_target` (`target_type`, `target_id`, `root_id`),
    KEY `idx_root` (`root_id`),
    KEY `idx_user` (`user_id`, `post_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='评论';

CREATE TABLE IF NOT EXISTS `user_favorite` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '用户ID',
    `target_type` tinyint(4) NOT NULL DEFAULT '1' COMMENT '对象类型：1-文章 2-知识卡片 3-题目',
    `target_id` int(11) unsigned NOT NULL COMMENT '对象ID',
    `favorite_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '收藏时间',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_target` (`user_id`, `target_type`, `target_id`),
    KEY `idx_target` (`target_type`, `target_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='收藏';

CREATE TABLE IF NOT EXISTS `user_message` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '收件人ID',
    `msg_type` tinyint(4) NOT NULL DEFAULT '1' COMMENT '类型：1-系统通知 2-评论回复',
    `title` varchar(128) NOT NULL COMMENT '标题',
    `content` varchar(500) NOT NULL DEFAULT '' COMMENT '内容，纯文本',
    `link` varchar(255) NOT NULL DEFAULT '' COMMENT '站内跳转地址',
    `read_flag` tinyint(4) NOT NULL DEFAULT '0' COMMENT '是否已读：0-未读 1-已读',
    `send_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '发送时间',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`),
    KEY `idx_user` (`user_id`, `read_flag`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='站内信';

CREATE TABLE IF NOT EXISTS `points_record` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '用户ID',
    `rule_code` varchar(32) NOT NULL COMMENT '积分规则编码',
    `biz_key` varchar(64) NOT NULL COMMENT '业务去重键',
    `points` int(11) NOT NULL DEFAULT '0' COMMENT '获得的积分',
    `remark` varchar(200) NOT NULL DEFAULT '' COMMENT '说明',
    `award_date` date NOT NULL COMMENT '发放日期',
    `award_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '发放时间',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_rule_biz` (`user_id`, `rule_code`, `biz_key`),
    KEY `idx_user_date` (`user_id`, `award_date`, `rule_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='积分流水';

CREATE TABLE IF NOT EXISTS `user_profile` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '用户ID',
    `bio` varchar(200) NOT NULL DEFAULT '' COMMENT '个人简介',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户扩展资料';

CREATE TABLE IF NOT EXISTS `knowledge_category` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `name` varchar(64) NOT NULL COMMENT '分类名称',
    `description` varchar(200) NOT NULL DEFAULT '' COMMENT '分类说明',
    `status` tinyint(4) NOT NULL DEFAULT '0' COMMENT '状态：0-未发布，1-已发布',
    `order_num` int(11) NOT NULL DEFAULT '999' COMMENT '顺序号,升序排序',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='知识分类';

CREATE TABLE IF NOT EXISTS `mind_map` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '所属用户ID',
    `category_id` int(11) unsigned DEFAULT NULL COMMENT '知识分类ID',
    `title` varchar(100) NOT NULL COMMENT '标题',
    `content` mediumtext NOT NULL COMMENT '节点树 JSON',
    `node_count` int(11) NOT NULL DEFAULT '1' COMMENT '节点数',
    `edit_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '最近编辑时间',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`),
    KEY `idx_user` (`user_id`, `edit_time`),
    KEY `idx_category` (`category_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='思维导图';

CREATE TABLE IF NOT EXISTS `site_config` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `config_key` varchar(64) NOT NULL COMMENT '配置键',
    `config_value` varchar(500) NOT NULL DEFAULT '' COMMENT '配置值',
    `operator` int(11) unsigned DEFAULT NULL COMMENT '最后修改人ID',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_key` (`config_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='通用配置';

CREATE TABLE IF NOT EXISTS `media_file` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `stored_name` varchar(64) NOT NULL COMMENT '服务端生成的存储文件名',
    `original_name` varchar(128) NOT NULL COMMENT '原始文件名，仅用于展示',
    `content_type` varchar(64) NOT NULL COMMENT '文件类型',
    `file_size` bigint NOT NULL COMMENT '文件大小（字节）',
    `uploader_id` int(11) unsigned NOT NULL COMMENT '上传人ID',
    `upload_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '上传时间',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_stored_name` (`stored_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='媒体文件';

-- -------------------------------------------------------------
-- 站点公共能力模块权限（可重复执行），授予超级管理员
-- -------------------------------------------------------------
INSERT INTO menu (name, menu_type, order_num, route_key, menu_key, auth_code_list, is_enabled, operator, is_uk_deleted)
SELECT t.name, t.menu_type, t.order_num, t.route_key, t.menu_key, JSON_ARRAY(t.menu_key), 1, 1, 0
FROM (
    SELECT '评论管理' AS name, 2 AS menu_type, 51 AS order_num, '/admin/comment' AS route_key, 'comment:page' AS menu_key
    UNION ALL
    SELECT '审核评论' AS name, 3 AS menu_type, 52 AS order_num, '/admin/comment/status/{id}/{status}' AS route_key, 'comment:status' AS menu_key
    UNION ALL
    SELECT '删除评论' AS name, 3 AS menu_type, 53 AS order_num, '/admin/comment/{id}' AS route_key, 'comment:del' AS menu_key
    UNION ALL
    SELECT '通用配置管理' AS name, 2 AS menu_type, 54 AS order_num, '/admin/site-config' AS route_key, 'siteConfig:page' AS menu_key
    UNION ALL
    SELECT '修改通用配置' AS name, 3 AS menu_type, 55 AS order_num, '/admin/site-config' AS route_key, 'siteConfig:edit' AS menu_key
    UNION ALL
    SELECT '媒体文件管理' AS name, 2 AS menu_type, 56 AS order_num, '/admin/media' AS route_key, 'media:page' AS menu_key
    UNION ALL
    SELECT '上传媒体文件' AS name, 3 AS menu_type, 57 AS order_num, '/admin/media' AS route_key, 'media:add' AS menu_key
    UNION ALL
    SELECT '删除媒体文件' AS name, 3 AS menu_type, 58 AS order_num, '/admin/media/{id}' AS route_key, 'media:del' AS menu_key
    UNION ALL
    SELECT '知识分类管理' AS name, 2 AS menu_type, 59 AS order_num, '/admin/knowledge-category' AS route_key, 'knowledgeCate:page' AS menu_key
    UNION ALL
    SELECT '新增知识分类' AS name, 3 AS menu_type, 60 AS order_num, '/admin/knowledge-category' AS route_key, 'knowledgeCate:add' AS menu_key
    UNION ALL
    SELECT '编辑知识分类' AS name, 3 AS menu_type, 61 AS order_num, '/admin/knowledge-category' AS route_key, 'knowledgeCate:edit' AS menu_key
    UNION ALL
    SELECT '删除知识分类' AS name, 3 AS menu_type, 62 AS order_num, '/admin/knowledge-category/{id}' AS route_key, 'knowledgeCate:del' AS menu_key
    UNION ALL
    SELECT '发布知识分类' AS name, 3 AS menu_type, 63 AS order_num, '/admin/knowledge-category/status/{id}/{status}' AS route_key, 'knowledgeCate:status' AS menu_key
) t
WHERE NOT EXISTS (SELECT 1 FROM menu m WHERE m.menu_key = t.menu_key COLLATE utf8mb4_bin AND m.is_uk_deleted = 0);

INSERT INTO role_menu (role_id, menu_id, operator)
SELECT 1, m.id, 1 FROM menu m
WHERE m.is_uk_deleted = 0
  AND (m.menu_key LIKE 'comment:%' OR m.menu_key LIKE 'siteConfig:%' OR m.menu_key LIKE 'media:%' OR m.menu_key LIKE 'knowledgeCate:%')
  AND NOT EXISTS (SELECT 1 FROM role_menu rm WHERE rm.role_id = 1 AND rm.menu_id = m.id AND rm.is_deleted = 0);
