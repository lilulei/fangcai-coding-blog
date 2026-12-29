-- =============================================================
-- 刷题模块增量升级脚本，可重复执行
-- 适用于已有数据库；新库执行 init-latest.sql 即已包含
-- 已有题目默认保持为问答题，原有内容不变。后台沿用 question:query / question:add / question:edit 权限。
-- 用法：mysql -uroot -p fangcai_blog < upgrade/upgrade-practice.sql
-- =============================================================
SET NAMES utf8mb4;

-- 仅在字段不存在时添加

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'paper_cate' AND COLUMN_NAME = 'exam_date') = 0,
    'ALTER TABLE `paper_cate` ADD COLUMN `exam_date` date DEFAULT NULL COMMENT ''考试日期，用于倒计时''', 'DO 0');
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'question' AND COLUMN_NAME = 'question_type') = 0,
    'ALTER TABLE `question` ADD COLUMN `question_type` tinyint(4) NOT NULL DEFAULT ''0'' COMMENT ''题型：0-问答 1-单选 2-多选''', 'DO 0');
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'question' AND COLUMN_NAME = 'choice_options') = 0,
    'ALTER TABLE `question` ADD COLUMN `choice_options` text COMMENT ''选择题选项，JSON 字符串数组，依次对应 A、B、C…''', 'DO 0');
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'question' AND COLUMN_NAME = 'choice_answer') = 0,
    'ALTER TABLE `question` ADD COLUMN `choice_answer` varchar(32) DEFAULT NULL COMMENT ''选择题正确答案，如 A 或 A,C''', 'DO 0');
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- -------------------------------------------------------------
-- 刷题模块
-- -------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `practice_record` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '用户ID',
    `mode` tinyint(4) NOT NULL COMMENT '练习方式：1-试卷练习 2-每日一练 3-错题重练',
    `paper_id` int(11) unsigned DEFAULT NULL COMMENT '试卷ID（试卷练习）',
    `paper_cate_id` int(11) unsigned DEFAULT NULL COMMENT '科目ID，为空表示不限科目',
    `title` varchar(160) NOT NULL COMMENT '练习标题快照',
    `question_ids` text NOT NULL COMMENT '本轮题目ID，逗号分隔',
    `active_key` varchar(64) DEFAULT NULL COMMENT '防重复键：进行中的试卷练习、每日一练',
    `total_count` int(11) NOT NULL DEFAULT '0' COMMENT '题目总数',
    `answered_count` int(11) NOT NULL DEFAULT '0' COMMENT '已作答数',
    `correct_count` int(11) NOT NULL DEFAULT '0' COMMENT '答对数',
    `wrong_count` int(11) NOT NULL DEFAULT '0' COMMENT '答错数',
    `status` tinyint(4) NOT NULL DEFAULT '0' COMMENT '状态：0-进行中，1-已完成',
    `start_time` datetime NOT NULL COMMENT '开始时间',
    `last_active_time` datetime NOT NULL COMMENT '最近作答时间',
    `finish_time` datetime DEFAULT NULL COMMENT '完成时间',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_active` (`user_id`, `active_key`),
    KEY `idx_user_active_time` (`user_id`, `last_active_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='刷题记录';

CREATE TABLE IF NOT EXISTS `practice_answer` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `record_id` int(11) unsigned NOT NULL COMMENT '刷题记录ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '用户ID',
    `question_id` int(11) unsigned NOT NULL COMMENT '题目ID',
    `question_type` tinyint(4) NOT NULL COMMENT '作答时的题型',
    `question_name` varchar(128) NOT NULL COMMENT '作答时的题目名称',
    `options_snapshot` text COMMENT '作答时的选项',
    `user_answer` text NOT NULL COMMENT '用户答案',
    `correct_answer` varchar(32) DEFAULT NULL COMMENT '判分时的选择题正确答案快照',
    `result` tinyint(4) NOT NULL COMMENT '判分结果：0-错误 1-正确 2-不判分（问答题）',
    `answer_time` datetime NOT NULL COMMENT '作答时间',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_record_question` (`record_id`, `question_id`),
    KEY `idx_user_question` (`user_id`, `question_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='作答记录';

CREATE TABLE IF NOT EXISTS `error_question` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '用户ID',
    `question_id` int(11) unsigned NOT NULL COMMENT '题目ID',
    `paper_id` int(11) unsigned DEFAULT NULL COMMENT '来源试卷ID',
    `paper_cate_id` int(11) unsigned DEFAULT NULL COMMENT '科目ID',
    `wrong_count` int(11) NOT NULL DEFAULT '1' COMMENT '累计答错次数',
    `last_answer` varchar(32) NOT NULL DEFAULT '' COMMENT '最近一次错误答案',
    `last_wrong_time` datetime NOT NULL COMMENT '最近答错时间',
    `mastered` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否已掌握：0-否，1-是',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_question` (`user_id`, `question_id`),
    KEY `idx_user_mastered` (`user_id`, `mastered`, `last_wrong_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='错题记录';
