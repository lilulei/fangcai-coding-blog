-- =============================================================
-- 界面补全增量升级脚本，可重复执行
-- 适用于已完成界面对齐（upgrade-ui-align.sql）或已导入旧版全量脚本的数据库；
-- 新库执行 init-latest.sql 即已包含。须在启动新版本后端前执行。
-- 只新增字段，不修改已有数据，不新增权限码。
-- 用法：mysql -uroot -p <数据库名> < upgrade/upgrade-ui-parity.sql
-- =============================================================
SET NAMES utf8mb4;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp' AND COLUMN_NAME = 'picture') = 0,
    'ALTER TABLE `bootcamp` ADD COLUMN `picture` varchar(255) NOT NULL DEFAULT '''' COMMENT ''封面图地址，为空时前台用本地色块'' AFTER `summary`', 'DO 0');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp' AND COLUMN_NAME = 'exam_tag') = 0,
    'ALTER TABLE `bootcamp` ADD COLUMN `exam_tag` varchar(32) NOT NULL DEFAULT '''' COMMENT ''考期标签'' AFTER `picture`', 'DO 0');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp' AND COLUMN_NAME = 'subject_tag') = 0,
    'ALTER TABLE `bootcamp` ADD COLUMN `subject_tag` varchar(32) NOT NULL DEFAULT '''' COMMENT ''科目标签'' AFTER `exam_tag`', 'DO 0');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp' AND COLUMN_NAME = 'camp_type') = 0,
    'ALTER TABLE `bootcamp` ADD COLUMN `camp_type` varchar(32) NOT NULL DEFAULT '''' COMMENT ''营类型，如必过营、通关营、冲刺营'' AFTER `subject_tag`', 'DO 0');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp' AND COLUMN_NAME = 'start_date') = 0,
    'ALTER TABLE `bootcamp` ADD COLUMN `start_date` date DEFAULT NULL COMMENT ''训练营开始日期'' AFTER `camp_type`', 'DO 0');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp' AND COLUMN_NAME = 'end_date') = 0,
    'ALTER TABLE `bootcamp` ADD COLUMN `end_date` date DEFAULT NULL COMMENT ''训练营结束日期'' AFTER `start_date`', 'DO 0');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp' AND COLUMN_NAME = 'anki_vip_only') = 0,
    'ALTER TABLE `bootcamp` ADD COLUMN `anki_vip_only` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''Anki 是否仅 VIP 可用：0-否 1-是'' AFTER `end_date`', 'DO 0');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp' AND COLUMN_NAME = 'anki_new_limit') = 0,
    'ALTER TABLE `bootcamp` ADD COLUMN `anki_new_limit` int(11) unsigned NOT NULL DEFAULT ''10'' COMMENT ''每天最多引入的新 Anki 卡片数'' AFTER `anki_vip_only`', 'DO 0');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp' AND COLUMN_NAME = 'anki_review_limit') = 0,
    'ALTER TABLE `bootcamp` ADD COLUMN `anki_review_limit` int(11) unsigned NOT NULL DEFAULT ''50'' COMMENT ''每天最多复习的到期 Anki 卡片数'' AFTER `anki_new_limit`', 'DO 0');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_record' AND COLUMN_NAME = 'read_percent') = 0,
    'ALTER TABLE `learn_record` ADD COLUMN `read_percent` int(11) NOT NULL DEFAULT ''0'' COMMENT ''阅读进度百分数'' AFTER `learned_time`', 'DO 0');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_record' AND COLUMN_NAME = 'first_accuracy') = 0,
    'ALTER TABLE `learn_record` ADD COLUMN `first_accuracy` int(11) DEFAULT NULL COMMENT ''首次正确率百分数'' AFTER `read_percent`', 'DO 0');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_record' AND COLUMN_NAME = 'first_score') = 0,
    'ALTER TABLE `learn_record` ADD COLUMN `first_score` varchar(16) DEFAULT NULL COMMENT ''首次得分，如 7/8'' AFTER `first_accuracy`', 'DO 0');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_record' AND COLUMN_NAME = 'study_seconds') = 0,
    'ALTER TABLE `learn_record` ADD COLUMN `study_seconds` int(11) NOT NULL DEFAULT ''0'' COMMENT ''本卡片学习时长（秒）'' AFTER `first_score`', 'DO 0');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_record' AND COLUMN_NAME = 'practice_count') = 0,
    'ALTER TABLE `learn_record` ADD COLUMN `practice_count` int(11) NOT NULL DEFAULT ''0'' COMMENT ''练习次数'' AFTER `study_seconds`', 'DO 0');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'punch_record' AND COLUMN_NAME = 'learn_card_id') = 0,
    'ALTER TABLE `punch_record` ADD COLUMN `learn_card_id` int(11) unsigned DEFAULT NULL COMMENT ''关联的知识卡片ID'' AFTER `note`', 'DO 0');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'punch_record' AND COLUMN_NAME = 'difficulty') = 0,
    'ALTER TABLE `punch_record` ADD COLUMN `difficulty` varchar(16) NOT NULL DEFAULT '''' COMMENT ''难度，如一般、较难'' AFTER `learn_card_id`', 'DO 0');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'punch_record' AND COLUMN_NAME = 'summary') = 0,
    'ALTER TABLE `punch_record` ADD COLUMN `summary` varchar(300) NOT NULL DEFAULT '''' COMMENT ''打卡动态摘要'' AFTER `difficulty`', 'DO 0');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'points_record' AND COLUMN_NAME = 'points_kind') = 0,
    'ALTER TABLE `points_record` ADD COLUMN `points_kind` tinyint(4) NOT NULL DEFAULT ''1'' COMMENT ''积分种类：1-普通积分 2-AI 积分'' AFTER `points`', 'DO 0');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_profile' AND COLUMN_NAME = 'ai_points') = 0,
    'ALTER TABLE `user_profile` ADD COLUMN `ai_points` int(11) NOT NULL DEFAULT ''0'' COMMENT ''AI 积分余额'' AFTER `bio`', 'DO 0');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_record' AND COLUMN_NAME = 'exam_mode') = 0,
    'ALTER TABLE `practice_record` ADD COLUMN `exam_mode` tinyint(4) NOT NULL DEFAULT ''0'' COMMENT ''作答模式：0-练习 1-考试'' AFTER `mode`', 'DO 0');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'error_question' AND COLUMN_NAME = 'correct_count') = 0,
    'ALTER TABLE `error_question` ADD COLUMN `correct_count` int(11) NOT NULL DEFAULT ''0'' COMMENT ''答对次数'' AFTER `wrong_count`', 'DO 0');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'error_question' AND COLUMN_NAME = 'importance') = 0,
    'ALTER TABLE `error_question` ADD COLUMN `importance` tinyint(4) NOT NULL DEFAULT ''1'' COMMENT ''重要级别：1-一般 2-重要 3-很重要'' AFTER `correct_count`', 'DO 0');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_skill' AND COLUMN_NAME = 'access_level') = 0,
    'ALTER TABLE `ai_skill` ADD COLUMN `access_level` tinyint(4) NOT NULL DEFAULT ''0'' COMMENT ''权限：0-登录 1-VIP 2-SVIP'' AFTER `placeholder`', 'DO 0');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_skill' AND COLUMN_NAME = 'need_context') = 0,
    'ALTER TABLE `ai_skill` ADD COLUMN `need_context` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''是否需要先选上下文：0-可直接新建 1-需上下文'' AFTER `access_level`', 'DO 0');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_skill' AND COLUMN_NAME = 'example_query') = 0,
    'ALTER TABLE `ai_skill` ADD COLUMN `example_query` varchar(200) NOT NULL DEFAULT '''' COMMENT ''示例问句'' AFTER `need_context`', 'DO 0');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 已有 AI 消费流水归入 AI 积分；普通积分余额按种类重算时不影响等级
UPDATE `points_record` SET `points_kind` = 2 WHERE `rule_code` = 'ai_chat' AND `points_kind` = 1;
