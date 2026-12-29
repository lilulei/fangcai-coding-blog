-- =============================================================
-- 训练营模块增量升级脚本（建表 + 后台权限），可重复执行
-- 适用于已有数据库；新库执行 init-latest.sql 与 init-data.sql 即已包含
-- 用法：mysql -uroot -p fangcai_blog < upgrade/upgrade-bootcamp.sql
-- =============================================================
SET NAMES utf8mb4;

-- -------------------------------------------------------------
-- 训练营模块
-- -------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `bootcamp` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `title` varchar(128) NOT NULL COMMENT '训练营名称',
    `summary` varchar(500) NOT NULL DEFAULT '' COMMENT '简介',
    `course_id` int(11) unsigned DEFAULT NULL COMMENT '关联的教程ID',
    `exam_name` varchar(64) NOT NULL DEFAULT '' COMMENT '考试名称',
    `exam_date` date DEFAULT NULL COMMENT '考试日期',
    `daily_card_count` int(11) unsigned NOT NULL DEFAULT '5' COMMENT '每日卡片数',
    `status` tinyint(4) NOT NULL DEFAULT '0' COMMENT '状态：0-未发布，1-已发布',
    `order_num` int(11) unsigned NOT NULL DEFAULT '999' COMMENT '顺序号,升序排序',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='训练营';

CREATE TABLE IF NOT EXISTS `bootcamp_user` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '用户ID',
    `bootcamp_id` int(11) unsigned NOT NULL COMMENT '训练营ID',
    `last_active_time` datetime NOT NULL COMMENT '最近学习时间',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_bootcamp` (`user_id`, `bootcamp_id`),
    KEY `idx_bootcamp` (`bootcamp_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='训练营学员';

CREATE TABLE IF NOT EXISTS `learn_card` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `bootcamp_id` int(11) unsigned NOT NULL COMMENT '训练营ID',
    `article_id` int(11) unsigned DEFAULT NULL COMMENT '关联的教程文章ID',
    `title` varchar(128) NOT NULL COMMENT '卡片标题',
    `summary` varchar(300) NOT NULL DEFAULT '' COMMENT '摘要',
    `content` mediumtext COMMENT '正文 markdown',
    `status` tinyint(4) NOT NULL DEFAULT '0' COMMENT '状态：0-未发布，1-已发布',
    `order_num` int(11) unsigned NOT NULL DEFAULT '999' COMMENT '顺序号,升序排序',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`),
    KEY `idx_bootcamp` (`bootcamp_id`, `order_num`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='知识卡片';

CREATE TABLE IF NOT EXISTS `learn_record` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '用户ID',
    `bootcamp_id` int(11) unsigned NOT NULL COMMENT '训练营ID',
    `learn_card_id` int(11) unsigned NOT NULL COMMENT '知识卡片ID',
    `learned` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否学完：0-否，1-是',
    `learned_time` datetime DEFAULT NULL COMMENT '学完时间',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_card` (`user_id`, `learn_card_id`),
    KEY `idx_user_bootcamp` (`user_id`, `bootcamp_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学习记录';

CREATE TABLE IF NOT EXISTS `anki_card` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `bootcamp_id` int(11) unsigned NOT NULL COMMENT '训练营ID',
    `learn_card_id` int(11) unsigned DEFAULT NULL COMMENT '关联的知识卡片ID',
    `front` varchar(500) NOT NULL COMMENT '正面：问题',
    `back` text NOT NULL COMMENT '背面：答案',
    `order_num` int(11) unsigned NOT NULL DEFAULT '999' COMMENT '顺序号,升序排序',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`),
    KEY `idx_bootcamp` (`bootcamp_id`),
    KEY `idx_learn_card` (`learn_card_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Anki 卡片';

CREATE TABLE IF NOT EXISTS `anki_progress` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '用户ID',
    `bootcamp_id` int(11) unsigned NOT NULL COMMENT '训练营ID',
    `anki_card_id` int(11) unsigned NOT NULL COMMENT 'Anki 卡片ID',
    `repetitions` int(11) NOT NULL DEFAULT '0' COMMENT '连续记住次数',
    `interval_days` int(11) NOT NULL DEFAULT '0' COMMENT '当前间隔天数',
    `ease_factor` int(11) NOT NULL DEFAULT '250' COMMENT '难度系数 x100',
    `review_count` int(11) NOT NULL DEFAULT '0' COMMENT '累计复习次数',
    `last_rating` tinyint(4) NOT NULL DEFAULT '0' COMMENT '最近评分：1-忘记 2-困难 3-记得 4-简单',
    `due_date` date NOT NULL COMMENT '下次复习日期',
    `last_review_time` datetime NOT NULL COMMENT '最近复习时间',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_anki` (`user_id`, `anki_card_id`),
    KEY `idx_user_bootcamp_due` (`user_id`, `bootcamp_id`, `due_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Anki 复习进度';

CREATE TABLE IF NOT EXISTS `punch_record` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '用户ID',
    `bootcamp_id` int(11) unsigned NOT NULL COMMENT '训练营ID',
    `punch_date` date NOT NULL COMMENT '打卡日期',
    `note` varchar(200) NOT NULL DEFAULT '' COMMENT '打卡心得',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_bootcamp_date` (`user_id`, `bootcamp_id`, `punch_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='打卡记录';

-- -------------------------------------------------------------
-- 训练营模块权限（可重复执行），授予超级管理员
-- -------------------------------------------------------------
INSERT INTO menu (name, menu_type, order_num, route_key, menu_key, auth_code_list, is_enabled, operator, is_uk_deleted)
SELECT t.name, t.menu_type, t.order_num, t.route_key, t.menu_key, JSON_ARRAY(t.menu_key), 1, 1, 0
FROM (
    SELECT '训练营管理' AS name, 2 AS menu_type, 41 AS order_num, '/admin/bootcamp' AS route_key, 'bootcamp:page' AS menu_key
    UNION ALL
    SELECT '新增训练营' AS name, 3 AS menu_type, 42 AS order_num, '/admin/bootcamp' AS route_key, 'bootcamp:add' AS menu_key
    UNION ALL
    SELECT '编辑训练营' AS name, 3 AS menu_type, 43 AS order_num, '/admin/bootcamp' AS route_key, 'bootcamp:edit' AS menu_key
    UNION ALL
    SELECT '删除训练营' AS name, 3 AS menu_type, 44 AS order_num, '/admin/bootcamp/{id}' AS route_key, 'bootcamp:del' AS menu_key
    UNION ALL
    SELECT '发布训练营' AS name, 3 AS menu_type, 45 AS order_num, '/admin/bootcamp/status/{id}/{status}' AS route_key, 'bootcamp:status' AS menu_key
    UNION ALL
    SELECT '知识卡片管理' AS name, 2 AS menu_type, 46 AS order_num, '/admin/learn-card' AS route_key, 'learnCard:page' AS menu_key
    UNION ALL
    SELECT '新增知识卡片' AS name, 3 AS menu_type, 47 AS order_num, '/admin/learn-card' AS route_key, 'learnCard:add' AS menu_key
    UNION ALL
    SELECT '编辑知识卡片' AS name, 3 AS menu_type, 48 AS order_num, '/admin/learn-card' AS route_key, 'learnCard:edit' AS menu_key
    UNION ALL
    SELECT '删除知识卡片' AS name, 3 AS menu_type, 49 AS order_num, '/admin/learn-card/{id}' AS route_key, 'learnCard:del' AS menu_key
    UNION ALL
    SELECT '发布知识卡片' AS name, 3 AS menu_type, 50 AS order_num, '/admin/learn-card/status/{id}/{status}' AS route_key, 'learnCard:status' AS menu_key
) t
WHERE NOT EXISTS (SELECT 1 FROM menu m WHERE m.menu_key = t.menu_key COLLATE utf8mb4_bin AND m.is_uk_deleted = 0);

INSERT INTO role_menu (role_id, menu_id, operator)
SELECT 1, m.id, 1 FROM menu m
WHERE m.is_uk_deleted = 0
  AND (m.menu_key LIKE 'bootcamp:%' OR m.menu_key LIKE 'learnCard:%')
  AND NOT EXISTS (SELECT 1 FROM role_menu rm WHERE rm.role_id = 1 AND rm.menu_id = m.id AND rm.is_deleted = 0);
