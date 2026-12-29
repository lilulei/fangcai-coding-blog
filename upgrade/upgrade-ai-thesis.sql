-- =============================================================
-- 论文与 AI 模块增量升级脚本（建表 + 后台权限），可重复执行
-- 适用于已有数据库；新库执行 init-latest.sql 与 init-data.sql 即已包含
-- 依赖：已完成站点公共能力模块升级（批阅结果通过站内信通知）
-- 模型密钥和接口地址只从服务端环境变量读取，不写入数据库
-- 用法：mysql -uroot -p fangcai_blog < upgrade/upgrade-ai-thesis.sql
-- =============================================================
SET NAMES utf8mb4;

-- -------------------------------------------------------------
-- 论文与 AI 模块
-- -------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `thesis_project` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '所属用户ID',
    `name` varchar(100) NOT NULL COMMENT '项目名称',
    `role_name` varchar(64) NOT NULL DEFAULT '' COMMENT '担任角色',
    `period` varchar(64) NOT NULL DEFAULT '' COMMENT '项目周期',
    `summary` varchar(3000) NOT NULL DEFAULT '' COMMENT '项目背景与职责',
    `edit_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '最近编辑时间',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`),
    KEY `idx_user` (`user_id`, `edit_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='论文项目背景';

CREATE TABLE IF NOT EXISTS `thesis` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '所属用户ID',
    `project_id` int(11) unsigned DEFAULT NULL COMMENT '关联项目ID',
    `title` varchar(128) NOT NULL COMMENT '论文题目',
    `summary` varchar(1000) NOT NULL DEFAULT '' COMMENT '摘要',
    `content` mediumtext NOT NULL COMMENT '正文，纯文本',
    `word_count` int(11) NOT NULL DEFAULT '0' COMMENT '正文字数',
    `status` tinyint(4) NOT NULL DEFAULT '0' COMMENT '状态：0-草稿 1-待批阅 2-已批阅',
    `revision` int(11) NOT NULL DEFAULT '0' COMMENT '提交次数，用于识别过期的阅卷建议',
    `edit_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '最近编辑时间',
    `submit_time` datetime DEFAULT NULL COMMENT '提交时间',
    `score` int(11) DEFAULT NULL COMMENT '批阅得分（0-100）',
    `review_comment` varchar(3000) NOT NULL DEFAULT '' COMMENT '批阅意见',
    `reviewer_id` int(11) unsigned DEFAULT NULL COMMENT '批阅人ID',
    `review_time` datetime DEFAULT NULL COMMENT '批阅时间',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`),
    KEY `idx_user` (`user_id`, `edit_time`),
    KEY `idx_status` (`status`, `submit_time`),
    KEY `idx_project` (`project_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='论文';

CREATE TABLE IF NOT EXISTS `ai_model` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `name` varchar(64) NOT NULL COMMENT '展示名称',
    `model_code` varchar(128) NOT NULL COMMENT '服务商的模型标识',
    `description` varchar(200) NOT NULL DEFAULT '' COMMENT '说明',
    `temperature` decimal(3,2) NOT NULL DEFAULT '0.70' COMMENT '采样温度 0-2',
    `max_tokens` int(11) NOT NULL DEFAULT '1024' COMMENT '单次回复最大 token 数',
    `status` tinyint(4) NOT NULL DEFAULT '0' COMMENT '状态：0-未发布，1-已发布',
    `order_num` int(11) NOT NULL DEFAULT '999' COMMENT '顺序号,升序排序',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='AI 模型配置（不含密钥）';

CREATE TABLE IF NOT EXISTS `ai_prompt` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `name` varchar(64) NOT NULL COMMENT '模板名称',
    `scene` varchar(16) NOT NULL COMMENT '使用场景：chat-对话 grading-阅卷',
    `description` varchar(200) NOT NULL DEFAULT '' COMMENT '说明',
    `content` varchar(4000) NOT NULL COMMENT '系统提示词',
    `status` tinyint(4) NOT NULL DEFAULT '0' COMMENT '状态：0-未发布，1-已发布',
    `order_num` int(11) NOT NULL DEFAULT '999' COMMENT '顺序号,升序排序',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='AI Prompt 模板';

CREATE TABLE IF NOT EXISTS `ai_skill` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `name` varchar(64) NOT NULL COMMENT '技能名称',
    `description` varchar(200) NOT NULL DEFAULT '' COMMENT '说明',
    `prompt_id` int(11) unsigned NOT NULL COMMENT 'Prompt 模板ID',
    `model_id` int(11) unsigned DEFAULT NULL COMMENT '指定模型ID，为空时由用户选择',
    `placeholder` varchar(200) NOT NULL DEFAULT '' COMMENT '输入提示',
    `status` tinyint(4) NOT NULL DEFAULT '0' COMMENT '状态：0-未发布，1-已发布',
    `order_num` int(11) NOT NULL DEFAULT '999' COMMENT '顺序号,升序排序',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`),
    KEY `idx_prompt` (`prompt_id`),
    KEY `idx_model` (`model_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='AI 技能';

CREATE TABLE IF NOT EXISTS `ai_chat` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '所属用户ID',
    `title` varchar(64) NOT NULL COMMENT '对话标题',
    `skill_id` int(11) unsigned DEFAULT NULL COMMENT '技能ID',
    `model_id` int(11) unsigned DEFAULT NULL COMMENT '模型ID',
    `last_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '最近对话时间',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`),
    KEY `idx_user` (`user_id`, `last_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='AI 对话';

CREATE TABLE IF NOT EXISTS `ai_chat_message` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `chat_id` int(11) unsigned NOT NULL COMMENT '对话ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '所属用户ID',
    `role` varchar(16) NOT NULL COMMENT '角色：user / assistant',
    `content` mediumtext NOT NULL COMMENT '消息内容，纯文本',
    `send_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '发送时间',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`),
    KEY `idx_chat` (`chat_id`),
    KEY `idx_user_time` (`user_id`, `send_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='AI 对话消息';

CREATE TABLE IF NOT EXISTS `ai_grading` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `thesis_id` int(11) unsigned NOT NULL COMMENT '论文ID',
    `revision` int(11) NOT NULL DEFAULT '0' COMMENT '对应的论文提交次数',
    `model_name` varchar(64) NOT NULL DEFAULT '' COMMENT '使用的模型',
    `prompt_name` varchar(64) NOT NULL DEFAULT '' COMMENT '使用的 Prompt',
    `suggested_score` int(11) NOT NULL DEFAULT '0' COMMENT 'AI 建议得分',
    `suggested_comment` varchar(3000) NOT NULL DEFAULT '' COMMENT 'AI 建议评语',
    `status` tinyint(4) NOT NULL DEFAULT '0' COMMENT '状态：0-待审核 1-已通过 2-已驳回 3-已失效',
    `final_score` int(11) DEFAULT NULL COMMENT '审核后得分',
    `final_comment` varchar(3000) NOT NULL DEFAULT '' COMMENT '审核后评语',
    `audit_note` varchar(500) NOT NULL DEFAULT '' COMMENT '审核备注',
    `creator_id` int(11) unsigned DEFAULT NULL COMMENT '发起人ID',
    `auditor_id` int(11) unsigned DEFAULT NULL COMMENT '审核人ID',
    `generate_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '生成时间',
    `audit_time` datetime DEFAULT NULL COMMENT '审核时间',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_thesis` (`thesis_id`, `status`),
    KEY `idx_status` (`status`, `generate_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='AI 阅卷建议与审核';

-- -------------------------------------------------------------
-- 论文与 AI 模块权限（可重复执行），授予超级管理员
-- -------------------------------------------------------------
INSERT INTO menu (name, menu_type, order_num, route_key, menu_key, auth_code_list, is_enabled, operator, is_uk_deleted)
SELECT t.name, t.menu_type, t.order_num, t.route_key, t.menu_key, JSON_ARRAY(t.menu_key), 1, 1, 0
FROM (
    SELECT '论文批阅' AS name, 2 AS menu_type, 70 AS order_num, '/admin/thesis' AS route_key, 'thesis:page' AS menu_key
    UNION ALL
    SELECT '提交批阅结果' AS name, 3 AS menu_type, 71 AS order_num, '/admin/thesis/review' AS route_key, 'thesis:review' AS menu_key
    UNION ALL
    SELECT 'AI 模型管理' AS name, 2 AS menu_type, 72 AS order_num, '/admin/ai-model' AS route_key, 'aiModel:page' AS menu_key
    UNION ALL
    SELECT '新增AI 模型' AS name, 3 AS menu_type, 73 AS order_num, '/admin/ai-model' AS route_key, 'aiModel:add' AS menu_key
    UNION ALL
    SELECT '编辑AI 模型' AS name, 3 AS menu_type, 74 AS order_num, '/admin/ai-model' AS route_key, 'aiModel:edit' AS menu_key
    UNION ALL
    SELECT '删除AI 模型' AS name, 3 AS menu_type, 75 AS order_num, '/admin/ai-model/{id}' AS route_key, 'aiModel:del' AS menu_key
    UNION ALL
    SELECT '发布AI 模型' AS name, 3 AS menu_type, 76 AS order_num, '/admin/ai-model/status/{id}/{status}' AS route_key, 'aiModel:status' AS menu_key
    UNION ALL
    SELECT 'AI Prompt管理' AS name, 2 AS menu_type, 77 AS order_num, '/admin/ai-prompt' AS route_key, 'aiPrompt:page' AS menu_key
    UNION ALL
    SELECT '新增AI Prompt' AS name, 3 AS menu_type, 78 AS order_num, '/admin/ai-prompt' AS route_key, 'aiPrompt:add' AS menu_key
    UNION ALL
    SELECT '编辑AI Prompt' AS name, 3 AS menu_type, 79 AS order_num, '/admin/ai-prompt' AS route_key, 'aiPrompt:edit' AS menu_key
    UNION ALL
    SELECT '删除AI Prompt' AS name, 3 AS menu_type, 80 AS order_num, '/admin/ai-prompt/{id}' AS route_key, 'aiPrompt:del' AS menu_key
    UNION ALL
    SELECT '发布AI Prompt' AS name, 3 AS menu_type, 81 AS order_num, '/admin/ai-prompt/status/{id}/{status}' AS route_key, 'aiPrompt:status' AS menu_key
    UNION ALL
    SELECT 'AI 技能管理' AS name, 2 AS menu_type, 82 AS order_num, '/admin/ai-skill' AS route_key, 'aiSkill:page' AS menu_key
    UNION ALL
    SELECT '新增AI 技能' AS name, 3 AS menu_type, 83 AS order_num, '/admin/ai-skill' AS route_key, 'aiSkill:add' AS menu_key
    UNION ALL
    SELECT '编辑AI 技能' AS name, 3 AS menu_type, 84 AS order_num, '/admin/ai-skill' AS route_key, 'aiSkill:edit' AS menu_key
    UNION ALL
    SELECT '删除AI 技能' AS name, 3 AS menu_type, 85 AS order_num, '/admin/ai-skill/{id}' AS route_key, 'aiSkill:del' AS menu_key
    UNION ALL
    SELECT '发布AI 技能' AS name, 3 AS menu_type, 86 AS order_num, '/admin/ai-skill/status/{id}/{status}' AS route_key, 'aiSkill:status' AS menu_key
    UNION ALL
    SELECT 'AI 阅卷审核' AS name, 2 AS menu_type, 87 AS order_num, '/admin/ai-grading' AS route_key, 'aiGrading:page' AS menu_key
    UNION ALL
    SELECT '生成阅卷建议' AS name, 3 AS menu_type, 88 AS order_num, '/admin/ai-grading/generate' AS route_key, 'aiGrading:generate' AS menu_key
    UNION ALL
    SELECT '审核阅卷建议' AS name, 3 AS menu_type, 89 AS order_num, '/admin/ai-grading/approve' AS route_key, 'aiGrading:audit' AS menu_key
) t
WHERE NOT EXISTS (SELECT 1 FROM menu m WHERE m.menu_key = t.menu_key COLLATE utf8mb4_bin AND m.is_uk_deleted = 0);

INSERT INTO role_menu (role_id, menu_id, operator)
SELECT 1, m.id, 1 FROM menu m
WHERE m.is_uk_deleted = 0
  AND (m.menu_key LIKE 'thesis:%' OR m.menu_key LIKE 'aiModel:%' OR m.menu_key LIKE 'aiPrompt:%' OR m.menu_key LIKE 'aiSkill:%' OR m.menu_key LIKE 'aiGrading:%')
  AND NOT EXISTS (SELECT 1 FROM role_menu rm WHERE rm.role_id = 1 AND rm.menu_id = m.id AND rm.is_deleted = 0);
