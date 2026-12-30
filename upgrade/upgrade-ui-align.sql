-- =============================================================
-- 界面对齐增量升级脚本，可重复执行
-- 适用于已完成论文与 AI 升级（upgrade-ai-thesis.sql）或已导入旧版全量脚本的数据库；
-- 新库执行 init-latest.sql 即已包含。须在启动新版本后端前执行。
-- 只新增字段，不修改已有数据，不新增权限码。
-- 用法：mysql -uroot -p <数据库名> < upgrade/upgrade-ui-align.sql
-- =============================================================
SET NAMES utf8mb4;

-- 仅在字段不存在时添加

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'paper' AND COLUMN_NAME = 'paper_type') = 0,
    'ALTER TABLE `paper` ADD COLUMN `paper_type` tinyint(4) NOT NULL DEFAULT ''1'' COMMENT ''试卷类型：1-综合知识 2-案例真题 3-论文真题 4-专题分类'' AFTER `paper_cate_id`', 'DO 0');
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_card' AND COLUMN_NAME = 'category') = 0,
    'ALTER TABLE `learn_card` ADD COLUMN `category` varchar(32) NOT NULL DEFAULT '''' COMMENT ''卡片分类，为空表示未归类'' AFTER `content`', 'DO 0');
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_card' AND COLUMN_NAME = 'plan_date') = 0,
    'ALTER TABLE `learn_card` ADD COLUMN `plan_date` date DEFAULT NULL COMMENT ''计划学习日期'' AFTER `category`', 'DO 0');
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_card' AND COLUMN_NAME = 'est_minutes') = 0,
    'ALTER TABLE `learn_card` ADD COLUMN `est_minutes` int(11) DEFAULT NULL COMMENT ''预计学习时长（分钟）'' AFTER `plan_date`', 'DO 0');
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp_user' AND COLUMN_NAME = 'study_seconds') = 0,
    'ALTER TABLE `bootcamp_user` ADD COLUMN `study_seconds` int(11) NOT NULL DEFAULT ''0'' COMMENT ''累计学习时长（秒）'' AFTER `last_active_time`', 'DO 0');
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp_user' AND COLUMN_NAME = 'study_tick_time') = 0,
    'ALTER TABLE `bootcamp_user` ADD COLUMN `study_tick_time` datetime DEFAULT NULL COMMENT ''最近一次上报学习时长的时间'' AFTER `study_seconds`', 'DO 0');
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_model' AND COLUMN_NAME = 'points_cost') = 0,
    'ALTER TABLE `ai_model` ADD COLUMN `points_cost` int(11) NOT NULL DEFAULT ''1'' COMMENT ''每轮对话扣减的积分，0 表示免费'' AFTER `max_tokens`', 'DO 0');
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;
