-- =============================================================
-- 界面补全本地测试数据（全部为自编示例，仅限本地开发，不要在生产库执行）
-- 依赖：已执行 upgrade-ui-parity.sql（或最新 init-latest.sql）以及此前各阶段测试数据
-- 内容：训练营封面色块用的标签与日期、阅读进度、打卡动态、两种积分、收藏和每日一练历史
-- 用法：mysql -uroot -p <数据库名> < upgrade/seed-ui-parity-dev.sql
-- 重复执行时不会重复写入
-- =============================================================
SET NAMES utf8mb4;
START TRANSACTION;

SET @today = DATE(UTC_TIMESTAMP() + INTERVAL 8 HOUR);
SET @now = UTC_TIMESTAMP() + INTERVAL 8 HOUR;
SET @uid = (SELECT id FROM `user` WHERE wx_open_id = 'dev-wx-mock-tester');
SET @peer = (SELECT id FROM `user` WHERE wx_open_id = 'dev-wx-mock-peer');
SET @bc = (SELECT id FROM bootcamp WHERE title = '【示例】计算机基础 30 天训练营' AND is_deleted = 0 LIMIT 1);
SET @bc2 = (SELECT id FROM bootcamp WHERE title = '【示例】操作系统冲刺营' AND is_deleted = 0 LIMIT 1);
SET @bc3 = (SELECT id FROM bootcamp WHERE title = '【示例】计算机网络通关营' AND is_deleted = 0 LIMIT 1);
SET @seed = (@uid IS NOT NULL AND @bc IS NOT NULL AND @bc2 IS NULL);

-- 测试学员开通 VIP，便于走通本地 Anki 复习；peer 保持普通用户，用来看 Anki 权限提示
UPDATE `user` SET vip_end_time = @now + INTERVAL 180 DAY WHERE @seed AND id = @uid AND (vip_end_time IS NULL OR vip_end_time < @now);

UPDATE bootcamp SET exam_tag = '2027年上半年', subject_tag = '计算机基础', camp_type = '必过营',
       start_date = @today - INTERVAL 10 DAY, end_date = @today + INTERVAL 50 DAY, anki_vip_only = 1, picture = ''
WHERE @seed AND id = @bc;

INSERT INTO course (user_id, title, picture, summary, status, order_num)
SELECT @uid, '【示例】操作系统冲刺讲义', '', '冲刺营配套的自编示例讲义。', 1, 3 FROM DUAL WHERE @seed;
SET @course2 = LAST_INSERT_ID();
INSERT INTO article (user_id, title, picture, summary, status, order_num)
SELECT @uid, '冲刺第 1 讲 进程调度速览', '', '用一张表复习常见调度算法。', 1, 1 FROM DUAL WHERE @seed;
SET @a2 = LAST_INSERT_ID();
INSERT INTO article_detail (article_id, content_md, content)
SELECT @a2, '## 调度目标\n\n在周转时间、响应时间和吞吐量之间取舍。\n\n## 常见算法\n\n- 先来先服务\n- 短作业优先\n- 时间片轮转\n', '' FROM DUAL WHERE @seed;
INSERT INTO course_detail (course_id, article_id, order_num) SELECT @course2, @a2, 1 FROM DUAL WHERE @seed;
INSERT INTO bootcamp (title, summary, picture, exam_tag, subject_tag, camp_type, start_date, end_date, anki_vip_only, course_id, exam_name, exam_date, daily_card_count, status, order_num)
SELECT '【示例】操作系统冲刺营', '用两周复习进程、内存和文件系统。内容为本地自编示例。', '', '2027年上半年', '操作系统', '冲刺营',
       @today + INTERVAL 3 DAY, @today + INTERVAL 17 DAY, 1, @course2, '示例结营测验', @today + INTERVAL 20 DAY, 2, 1, 2 FROM DUAL WHERE @seed;
SET @bc2 = LAST_INSERT_ID();
INSERT INTO learn_card (bootcamp_id, title, summary, content, category, plan_date, est_minutes, status, order_num)
SELECT @bc2, '时间片轮转', '用时间片轮转说明公平调度。', '## 时间片\n\n每个进程轮流占用 CPU 一小段时间。', '', @today + INTERVAL 4 DAY, 12, 1, 1 FROM DUAL WHERE @seed;

INSERT INTO bootcamp (title, summary, picture, exam_tag, subject_tag, camp_type, start_date, end_date, anki_vip_only, exam_name, exam_date, daily_card_count, status, order_num)
SELECT '【示例】计算机网络通关营', '按专题梳理分层、路由和常见协议。内容为本地自编示例。', '', '2026年下半年', '计算机网络', '通关营',
       @today - INTERVAL 40 DAY, @today - INTERVAL 5 DAY, 0, '示例结营测验', @today - INTERVAL 3 DAY, 2, 1, 3 FROM DUAL WHERE @seed;
SET @bc3 = LAST_INSERT_ID();
INSERT INTO learn_card (bootcamp_id, title, summary, content, category, plan_date, est_minutes, status, order_num)
SELECT @bc3, '路由表怎么读', '看懂下一跳和出接口。', '## 路由表\n\n最长前缀匹配决定下一跳。', '', @today - INTERVAL 20 DAY, 15, 1, 1 FROM DUAL WHERE @seed;

-- 阅读进度与学习统计
SET @card = (SELECT id FROM learn_card WHERE bootcamp_id = @bc AND title = '二进制与字节' LIMIT 1);
UPDATE learn_record SET read_percent = 100, first_accuracy = 88, first_score = '7/8', study_seconds = 1260, practice_count = 2
WHERE @seed AND user_id = @uid AND learn_card_id = @card;
SET @card2 = (SELECT id FROM learn_card WHERE bootcamp_id = @bc AND title = '时间片轮转调度' LIMIT 1);
UPDATE learn_record SET read_percent = 40, study_seconds = 420, practice_count = 1
WHERE @seed AND user_id = @uid AND learn_card_id = @card2;

-- 打卡动态：摘要为自编句子，不含线上内容
UPDATE punch_record SET learn_card_id = @card, difficulty = '一般',
       summary = '今天把二进制和字节换算又过了一遍，准备明天看补码。'
WHERE @seed AND user_id = @uid AND bootcamp_id = @bc AND punch_date = (SELECT MAX(punch_date) FROM (SELECT punch_date FROM punch_record WHERE user_id = @uid AND bootcamp_id = @bc) t);
INSERT INTO punch_record (user_id, bootcamp_id, punch_date, note, learn_card_id, difficulty, summary)
SELECT @peer, @bc, @today - INTERVAL 1 DAY, '复习了进程和线程的区别。',
       (SELECT id FROM learn_card WHERE bootcamp_id = @bc AND title = '进程与线程' LIMIT 1),
       '较难', '进程与线程这一节需要再画一张对照表。'
FROM DUAL WHERE @seed AND @peer IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM punch_record WHERE user_id = @peer AND bootcamp_id = @bc AND punch_date = @today - INTERVAL 1 DAY);

-- AI 积分：单独记账，避免和普通积分混在一起
INSERT INTO user_profile (user_id, bio, ai_points)
SELECT @uid, '', 24 FROM DUAL WHERE @seed AND NOT EXISTS (SELECT 1 FROM user_profile WHERE user_id = @uid);
UPDATE user_profile SET ai_points = 24 WHERE @seed AND user_id = @uid;
INSERT IGNORE INTO points_record (user_id, rule_code, biz_key, points, points_kind, remark, award_date, award_time)
SELECT @uid, 'ai_grant', 'seed-ai-grant', 25, 2, '示例 AI 积分发放', @today - INTERVAL 3 DAY, @now - INTERVAL 3 DAY FROM DUAL WHERE @seed;
UPDATE points_record SET points_kind = 2 WHERE @seed AND user_id = @uid AND rule_code = 'ai_chat';

-- 四类收藏
INSERT IGNORE INTO user_favorite (user_id, target_type, target_id, favorite_time)
SELECT @uid, 1, id, @now - INTERVAL 8 HOUR FROM article WHERE @seed AND title = '第 1 讲 数据在计算机里怎么存' AND is_deleted = 0 LIMIT 1;
INSERT IGNORE INTO user_favorite (user_id, target_type, target_id, favorite_time)
SELECT @uid, 2, id, @now - INTERVAL 7 HOUR FROM learn_card WHERE @seed AND bootcamp_id = @bc AND title = '补码表示法' LIMIT 1;
INSERT IGNORE INTO user_favorite (user_id, target_type, target_id, favorite_time)
SELECT @uid, 3, id, @now - INTERVAL 6 HOUR FROM question WHERE @seed AND name = '二分查找的前提' AND is_deleted = 0 LIMIT 1;
INSERT IGNORE INTO user_favorite (user_id, target_type, target_id, favorite_time)
SELECT @uid, 4, id, @now - INTERVAL 5 HOUR FROM ai_chat WHERE @seed AND user_id = @uid ORDER BY id LIMIT 1;

-- 每日一练历史：昨天已完成，今天尚未开始（页面显示准备或待开始，不自动进入作答）
SET @c0 = (SELECT id FROM paper_cate WHERE name = '示例·软件设计师' AND is_deleted = 0 LIMIT 1);
INSERT INTO practice_record (user_id, mode, exam_mode, paper_cate_id, title, question_ids, total_count, answered_count, correct_count, wrong_count, status, start_time, last_active_time, finish_time)
SELECT @uid, 2, 0, @c0, CONCAT('示例每日一练-', DATE_FORMAT(@today - INTERVAL 1 DAY, '%y%m%d')),
       '0', 5, 5, 4, 1, 1, @now - INTERVAL 26 HOUR, @now - INTERVAL 25 HOUR, @now - INTERVAL 25 HOUR
FROM DUAL WHERE @seed AND @c0 IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM practice_record WHERE user_id = @uid AND mode = 2 AND title LIKE '示例每日一练-%');

-- AI 场景权限与示例问句（自编）
UPDATE ai_skill SET access_level = 0, need_context = 0, example_query = '用一句话解释时间片轮转。' WHERE @seed AND name = '概念讲解';
UPDATE ai_skill SET access_level = 1, need_context = 1, example_query = '根据项目经历列一份论文提纲。' WHERE @seed AND name = '论文提纲';
UPDATE ai_skill SET access_level = 1, need_context = 0, example_query = '这道题我选了 B，错在哪里？' WHERE @seed AND name = '错题分析';

-- Anki 间隔复习：每日额度、VIP、以及新卡/学习中/复习/已掌握四种状态（可重复补齐）
UPDATE `user` SET vip_end_time = @now + INTERVAL 180 DAY WHERE @uid IS NOT NULL AND id = @uid AND (vip_end_time IS NULL OR vip_end_time < @now);
UPDATE bootcamp SET anki_vip_only = 1, anki_new_limit = 10, anki_review_limit = 50 WHERE id = @bc;
SET @bc2 = (SELECT id FROM bootcamp WHERE title = '【示例】操作系统冲刺营' AND is_deleted = 0 LIMIT 1);
SET @bc3 = (SELECT id FROM bootcamp WHERE title = '【示例】计算机网络通关营' AND is_deleted = 0 LIMIT 1);
UPDATE bootcamp SET anki_new_limit = 10, anki_review_limit = 50 WHERE id IN (@bc2, @bc3);
-- 教程目录展示限免和 VIP 标记；正文仍是本地示例
UPDATE article SET limit_type = 1 WHERE title = '第 2 讲 操作系统做了什么';
UPDATE article SET limit_type = 2 WHERE title = '第 3 讲 网络通信入门';
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, order_num)
SELECT @bc2, c.id, '时间片轮转要解决什么问题？', '让多个进程公平地轮流使用 CPU。', 1
FROM learn_card c WHERE @bc2 IS NOT NULL AND c.bootcamp_id = @bc2 AND c.title = '时间片轮转'
  AND NOT EXISTS (SELECT 1 FROM anki_card a WHERE a.learn_card_id = c.id);
INSERT INTO anki_progress (user_id, bootcamp_id, anki_card_id, repetitions, interval_days, ease_factor, review_count, last_rating, due_date, last_review_time)
SELECT @uid, @bc, a.id, 0, 0, 230, 2, 1, @today, @now - INTERVAL 1 HOUR
FROM anki_card a JOIN learn_card c ON c.id = a.learn_card_id
WHERE @uid IS NOT NULL AND a.bootcamp_id = @bc AND c.title = '进程与线程'
  AND NOT EXISTS (SELECT 1 FROM anki_progress p WHERE p.user_id = @uid AND p.anki_card_id = a.id);
UPDATE anki_progress SET create_time = last_review_time WHERE user_id = @uid AND bootcamp_id = @bc;

COMMIT;
