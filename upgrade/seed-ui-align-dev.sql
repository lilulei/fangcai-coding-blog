-- =============================================================
-- 界面对齐本地测试数据（全部为自编示例，仅限本地开发，不要在生产库执行）
-- 依赖：已执行 upgrade-ui-align.sql（或最新 init-latest.sql）以及第二至第五阶段的测试数据
-- 内容：示例卡片的日期、分类和预计时长，示例试卷的类型与新增试卷，论文专栏，
--       示例模型的每轮积分，4 个虚构资源站点，以及测试用户 dev-wx-mock-tester 的学习时长、续刷和消费样例
-- 用法：mysql -uroot -p <数据库名> < upgrade/seed-ui-align-dev.sql
-- 重复执行时不会重复写入
-- =============================================================
SET NAMES utf8mb4;
START TRANSACTION;

SET @today = DATE(UTC_TIMESTAMP() + INTERVAL 8 HOUR);
SET @now = UTC_TIMESTAMP() + INTERVAL 8 HOUR;
SET @uid = (SELECT id FROM `user` WHERE wx_open_id = 'dev-wx-mock-tester');
SET @seed = (@uid IS NOT NULL AND (SELECT COUNT(*) = 0 FROM course WHERE title = '【示例】技术论文写作入门'));

-- 训练营
SET @bc = (SELECT id FROM bootcamp WHERE title = '【示例】计算机基础 30 天训练营' AND is_deleted = 0 LIMIT 1);
UPDATE learn_card SET category = '数据表示', plan_date = @today + INTERVAL -3 DAY, est_minutes = 15 WHERE @seed AND bootcamp_id = @bc AND title = '二进制与字节';
UPDATE learn_card SET category = '数据表示', plan_date = @today + INTERVAL -2 DAY, est_minutes = 20 WHERE @seed AND bootcamp_id = @bc AND title = '补码表示法';
UPDATE learn_card SET category = '数据表示', plan_date = @today + INTERVAL -1 DAY, est_minutes = 15 WHERE @seed AND bootcamp_id = @bc AND title = 'UTF-8 编码';
UPDATE learn_card SET category = '操作系统', plan_date = @today + INTERVAL -1 DAY, est_minutes = 25 WHERE @seed AND bootcamp_id = @bc AND title = '进程与线程';
UPDATE learn_card SET category = '操作系统', plan_date = @today + INTERVAL 0 DAY, est_minutes = 20 WHERE @seed AND bootcamp_id = @bc AND title = '时间片轮转调度';
UPDATE learn_card SET category = '操作系统', plan_date = @today + INTERVAL 1 DAY, est_minutes = 30 WHERE @seed AND bootcamp_id = @bc AND title = '分页存储管理';
UPDATE learn_card SET category = '计算机网络', plan_date = @today + INTERVAL 2 DAY, est_minutes = 25 WHERE @seed AND bootcamp_id = @bc AND title = 'TCP/IP 四层模型';
UPDATE learn_card SET category = '计算机网络', plan_date = @today + INTERVAL 3 DAY, est_minutes = 20 WHERE @seed AND bootcamp_id = @bc AND title = 'TCP 三次握手';
UPDATE learn_card SET category = '计算机网络', plan_date = @today + INTERVAL 4 DAY, est_minutes = 15 WHERE @seed AND bootcamp_id = @bc AND title = 'DNS 解析';
UPDATE learn_card SET category = '', plan_date = @today + INTERVAL 5 DAY, est_minutes = 10 WHERE @seed AND bootcamp_id = @bc AND title = '如何使用间隔复习';
UPDATE bootcamp_user SET study_seconds = 9360 WHERE @seed AND user_id = @uid AND bootcamp_id = @bc;
INSERT IGNORE INTO learn_record (user_id, bootcamp_id, learn_card_id, learned)
SELECT @uid, @bc, id, 0 FROM learn_card WHERE @seed AND bootcamp_id = @bc AND title IN ('时间片轮转调度', '分页存储管理');
INSERT INTO site_comment (user_id, target_type, target_id, content, status, post_time)
SELECT @uid, 1, id, '补码这一节用 8 位举例，很好理解。', 1, @now - INTERVAL 6 HOUR FROM article
WHERE @seed AND title = '第 1 讲 数据在计算机里怎么存' AND is_deleted = 0 LIMIT 1;

-- 论文专栏
UPDATE course SET picture = '' WHERE @seed AND title = '【示例】计算机基础入门讲义' AND picture = '/logo.jpg';
INSERT INTO course (user_id, title, picture, summary, status, order_num, read_ct)
SELECT @uid, '【示例】技术论文写作入门', '', '从选题、搭结构到写摘要，用虚构项目演示一篇技术论文的写作过程。', 1, 2, 36 FROM DUAL WHERE @seed;
SET @col = LAST_INSERT_ID();
INSERT INTO article (user_id, title, picture, summary, status, order_num)
SELECT @uid, '【示例】如何搭好论文的三段式结构', '', '背景、实践、总结，各部分该写什么。', 1, 4 FROM DUAL WHERE @seed;
SET @art = LAST_INSERT_ID();
INSERT INTO article_detail (article_id, content_md, content) SELECT @art, '## 背景\n\n用一段话交代项目目标和你的职责。\n\n## 实践\n\n挑两三个具体问题，写清做法和取舍。\n\n## 总结\n\n给出可量化的结果，并说明还可以改进的地方。', '' FROM DUAL WHERE @seed;
INSERT INTO course_detail (course_id, article_id, order_num) SELECT @col, @art, 1 FROM DUAL WHERE @seed;
INSERT IGNORE INTO site_config (config_key, config_value, operator) SELECT 'thesis.columnCourseId', @col, @uid FROM DUAL WHERE @seed;

-- 试卷
SET @c0 = (SELECT id FROM paper_cate WHERE name = '示例·软件设计师' AND is_deleted = 0 LIMIT 1);
SET @c1 = (SELECT id FROM paper_cate WHERE name = '示例·网络工程师' AND is_deleted = 0 LIMIT 1);
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id SET p.paper_type = 2
WHERE @seed AND c.name = '示例·问答专区' AND p.name = '【示例】操作系统问答题';
INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct) SELECT @c0, '【示例】算法基础小测', 1, 3, 2, 1, 58 FROM DUAL WHERE @seed AND @c0 IS NOT NULL;
SET @p = LAST_INSERT_ID();
INSERT INTO question (name, intro, answer, analysis, question_type, choice_options, choice_answer) SELECT '二分查找的前提', '对一组数据使用二分查找，通常需要满足什么条件？', NULL, '二分查找每次依据中间值排除一半，因此数据需要有序。', 1, '["数据互不相同", "数据已经有序", "数据个数为偶数", "数据都是正数"]', 'B' FROM DUAL WHERE @seed AND @c0 IS NOT NULL;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num) SELECT @p, LAST_INSERT_ID(), '第1题', 1 FROM DUAL WHERE @seed AND @c0 IS NOT NULL;
INSERT INTO question (name, intro, answer, analysis, question_type, choice_options, choice_answer) SELECT '栈的特点', '栈这种数据结构遵循哪条规则？', NULL, '栈只在一端插入和删除，后放入的元素先取出。', 1, '["先进先出", "随机存取", "后进先出", "按优先级取出"]', 'C' FROM DUAL WHERE @seed AND @c0 IS NOT NULL;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num) SELECT @p, LAST_INSERT_ID(), '第2题', 2 FROM DUAL WHERE @seed AND @c0 IS NOT NULL;
INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct) SELECT @c0, '【示例】排序专题小测', 1, 4, 1, 1, 21 FROM DUAL WHERE @seed AND @c0 IS NOT NULL;
SET @p = LAST_INSERT_ID();
INSERT INTO question (name, intro, answer, analysis, question_type, choice_options, choice_answer) SELECT '稳定的排序', '下列排序算法中，通常被认为是稳定排序的是哪一个？', NULL, '归并排序在合并时可以保持相等元素的原有先后顺序。', 1, '["快速排序", "堆排序", "简单选择排序", "归并排序"]', 'D' FROM DUAL WHERE @seed AND @c0 IS NOT NULL;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num) SELECT @p, LAST_INSERT_ID(), '第1题', 1 FROM DUAL WHERE @seed AND @c0 IS NOT NULL;
INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct) SELECT @c0, '【示例】图书借阅案例分析', 2, 5, 1, 1, 17 FROM DUAL WHERE @seed AND @c0 IS NOT NULL;
SET @p = LAST_INSERT_ID();
INSERT INTO question (name, intro, answer, analysis, question_type, choice_options, choice_answer) SELECT '重复借出同一本书', '两位读者同时借阅最后一本书，系统却让两人都成功了。请说明原因并给出一种解决办法。', '两次请求都读到了库存为 1。可以在更新时带上库存大于 0 的条件，并根据影响行数判断是否成功。', '关键是让检查和扣减成为一个原子操作。', 0, NULL, NULL FROM DUAL WHERE @seed AND @c0 IS NOT NULL;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num) SELECT @p, LAST_INSERT_ID(), '第1题', 1 FROM DUAL WHERE @seed AND @c0 IS NOT NULL;
INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct) SELECT @c0, '【示例】论文写作练习题', 3, 6, 1, 1, 9 FROM DUAL WHERE @seed AND @c0 IS NOT NULL;
SET @p = LAST_INSERT_ID();
INSERT INTO question (name, intro, answer, analysis, question_type, choice_options, choice_answer) SELECT '论软件测试策略的制定', '结合你参与过的一个项目，论述测试策略是如何制定和执行的。', '可从测试分层、自动化范围、缺陷跟踪和上线标准几个方面展开。', '论点要有项目中的具体数据和事例支撑。', 0, NULL, NULL FROM DUAL WHERE @seed AND @c0 IS NOT NULL;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num) SELECT @p, LAST_INSERT_ID(), '第1题', 1 FROM DUAL WHERE @seed AND @c0 IS NOT NULL;
INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct) SELECT @c0, '【示例】设计模式专题', 4, 7, 1, 1, 44 FROM DUAL WHERE @seed AND @c0 IS NOT NULL;
SET @p = LAST_INSERT_ID();
INSERT INTO question (name, intro, answer, analysis, question_type, choice_options, choice_answer) SELECT '观察者模式', '订单状态变化后，短信、积分和物流模块都要收到通知。最适合用哪种模式？', NULL, '观察者模式让多个订阅者在主题变化时自动收到通知。', 1, '["观察者模式", "建造者模式", "原型模式", "享元模式"]', 'A' FROM DUAL WHERE @seed AND @c0 IS NOT NULL;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num) SELECT @p, LAST_INSERT_ID(), '第1题', 1 FROM DUAL WHERE @seed AND @c0 IS NOT NULL;
INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct) SELECT @c1, '【示例】子网划分专题', 4, 5, 1, 1, 12 FROM DUAL WHERE @seed AND @c1 IS NOT NULL;
SET @p = LAST_INSERT_ID();
INSERT INTO question (name, intro, answer, analysis, question_type, choice_options, choice_answer) SELECT '/24 网段的可用主机', 'IPv4 中一个 /24 网段通常有多少个可分配给主机的地址？', NULL, '共 256 个地址，去掉网络地址和广播地址后剩 254 个。', 1, '["256", "255", "254", "128"]', 'C' FROM DUAL WHERE @seed AND @c1 IS NOT NULL;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num) SELECT @p, LAST_INSERT_ID(), '第1题', 1 FROM DUAL WHERE @seed AND @c1 IS NOT NULL;

-- 一轮进行中的练习，用于展示“继续刷题”
SET @ap = (SELECT id FROM paper WHERE paper_cate_id = @c0 AND name = '【示例】数据库与软件工程小测' AND is_deleted = 0 LIMIT 1);
SET @aq = (SELECT q.id FROM paper_question pq JOIN question q ON q.id = pq.question_id
    WHERE pq.paper_id = @ap AND q.question_type = 1 AND q.is_deleted = 0 ORDER BY pq.order_num LIMIT 1);
SET @ids = (SELECT GROUP_CONCAT(question_id ORDER BY order_num) FROM paper_question WHERE paper_id = @ap);
SET @cnt = (SELECT COUNT(*) FROM paper_question WHERE paper_id = @ap);
SET @go = (@seed AND @aq IS NOT NULL AND (SELECT COUNT(*) = 0 FROM practice_record WHERE user_id = @uid AND active_key = CONCAT('paper:', @ap)));
INSERT INTO practice_record (user_id, mode, paper_id, paper_cate_id, title, question_ids, active_key, total_count, answered_count, correct_count, wrong_count, status, start_time, last_active_time)
SELECT @uid, 1, @ap, @c0, '【示例】数据库与软件工程小测', @ids, CONCAT('paper:', @ap), @cnt, 1, 1, 0, 0, @now - INTERVAL 3 HOUR, @now - INTERVAL 3 HOUR FROM DUAL WHERE @go;
SET @r = LAST_INSERT_ID();
INSERT INTO practice_answer (record_id, user_id, question_id, question_type, question_name, options_snapshot, user_answer, correct_answer, result, answer_time)
SELECT @r, @uid, id, question_type, name, choice_options, choice_answer, choice_answer, 1, @now - INTERVAL 3 HOUR FROM question WHERE @go AND id = @aq;

-- AI 积分
UPDATE ai_model SET points_cost = 5 WHERE @seed AND model_code = 'demo-chat-precise';
UPDATE ai_model SET points_cost = 10 WHERE @seed AND model_code = 'demo-chat-backup';
SET @bal = (SELECT COALESCE(SUM(points), 0) FROM points_record WHERE user_id = @uid);
INSERT IGNORE INTO points_record (user_id, rule_code, biz_key, points, remark, award_date, award_time)
SELECT @uid, 'ai_chat', 'seed-1', -1, '概念讲解 · 示例·通用模型', DATE(@now - INTERVAL 48 HOUR), @now - INTERVAL 48 HOUR FROM DUAL WHERE @seed AND @bal >= 1;

-- 资源（虚构站点，地址使用保留域名 example.com）
SET @wc = (SELECT id FROM website_cate WHERE is_deleted = 0 ORDER BY order_num, id LIMIT 1);
INSERT INTO website (user_id, cate_id, title, web_url, picture, author, intro, bright_spot, status, order_num) SELECT @uid, @wc, '示例·代码练习场', 'https://example.com/1', '/logo.jpg', '示例作者甲', '按难度整理的编程小练习，适合每天练一题。', '每题附带多种解法对比。', 1, 1 FROM DUAL WHERE @seed AND @wc IS NOT NULL;
INSERT INTO website (user_id, cate_id, title, web_url, picture, author, intro, bright_spot, status, order_num) SELECT @uid, @wc, '示例·算法图解笔记', 'https://example.com/2', '/logo.jpg', '示例作者乙', '用图示讲解常见数据结构和算法。', '支持逐步回放执行过程。', 1, 2 FROM DUAL WHERE @seed AND @wc IS NOT NULL;
INSERT INTO website (user_id, cate_id, title, web_url, picture, author, intro, bright_spot, status, order_num) SELECT @uid, @wc, '示例·开源阅读清单', 'https://example.com/3', '/logo.jpg', '示例小组', '整理适合入门阅读的开源项目。', '按语言和规模分类。', 1, 3 FROM DUAL WHERE @seed AND @wc IS NOT NULL;
INSERT INTO website (user_id, cate_id, title, web_url, picture, author, intro, bright_spot, status, order_num) SELECT @uid, @wc, '示例·接口调试手册', 'https://example.com/4', '/logo.jpg', '示例作者丙', '汇总常见的接口调试方法和排查步骤。', '附有可直接套用的检查清单。', 1, 4 FROM DUAL WHERE @seed AND @wc IS NOT NULL;

COMMIT;
