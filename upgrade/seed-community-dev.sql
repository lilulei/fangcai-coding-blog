-- =============================================================
-- 站点公共能力本地测试数据（全部为自编示例，仅限本地开发，不要在生产库执行）
-- 依赖：已创建站点公共能力相关表
-- 内容：1 篇示例文章、4 个知识分类、评论、收藏、站内信、积分记录和思维导图
--       个人数据属于测试用户 dev-wx-mock-tester，dev-wx-mock-peer 是互动的另一位用户
--       若已导入训练营、刷题测试数据，会顺带为其中的示例卡片和题目添加评论与收藏
-- 用法：mysql -uroot -p fangcai_blog < upgrade/seed-community-dev.sql
-- 重复执行时不会重复写入
-- =============================================================
SET NAMES utf8mb4;
START TRANSACTION;

SET @today = DATE(UTC_TIMESTAMP() + INTERVAL 8 HOUR);
SET @now = UTC_TIMESTAMP() + INTERVAL 8 HOUR;
SET @seed = (SELECT COUNT(*) = 0 FROM article WHERE title = '【示例】把学习笔记整理成自己的知识体系' AND is_deleted = 0);

-- 测试用户只能通过本地微信登录测试流程登录，密码字段为不可用的占位值
INSERT INTO `user` (login_name, wx_open_id, nick_name, avatar_str, password)
SELECT 'dev-wx-mock-tester', 'dev-wx-mock-tester', '示例学员', '学员', '73656564:3130:disabled'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `user` WHERE wx_open_id = 'dev-wx-mock-tester');
SET @uid = (SELECT id FROM `user` WHERE wx_open_id = 'dev-wx-mock-tester');
INSERT INTO user_role (user_id, role_id, operator)
SELECT @uid, 2, @uid FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM user_role WHERE user_id = @uid AND is_deleted = 0);
INSERT INTO `user` (login_name, wx_open_id, nick_name, avatar_str, password)
SELECT 'dev-wx-mock-peer', 'dev-wx-mock-peer', '示例同学', '同学', '73656564:3130:disabled'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `user` WHERE wx_open_id = 'dev-wx-mock-peer');
SET @peer = (SELECT id FROM `user` WHERE wx_open_id = 'dev-wx-mock-peer');
INSERT INTO user_role (user_id, role_id, operator)
SELECT @peer, 2, @peer FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM user_role WHERE user_id = @peer AND is_deleted = 0);

INSERT INTO user_profile (user_id, bio) SELECT @uid, '每天进步一点点，正在补计算机基础。' FROM DUAL
WHERE @seed AND NOT EXISTS (SELECT 1 FROM user_profile WHERE user_id = @uid);

INSERT INTO article (user_id, title, picture, summary, status, order_num)
SELECT @peer, '【示例】把学习笔记整理成自己的知识体系', '/logo.jpg', '记录、组织、复习和输出，四个步骤让笔记真正用得上。', 1, 0 FROM DUAL WHERE @seed;
SET @art = LAST_INSERT_ID();
INSERT INTO article_detail (article_id, content_md, content) SELECT @art, '## 记录\n\n听完一节课后，先合上材料，用自己的话写下三个要点。写不出来的地方，就是需要回看的地方。\n\n## 组织\n\n把零散的条目按主题归类，再用思维导图画出概念之间的关系。\n\n## 复习\n\n- 第二天快速回顾\n- 一周后合上笔记自测\n\n## 输出\n\n试着把一个知识点讲给别人听，或者写成一篇短文。', '' FROM DUAL WHERE @seed;

SET @card = (SELECT c.id FROM learn_card c JOIN bootcamp b ON b.id = c.bootcamp_id
  WHERE b.title = '【示例】计算机基础 30 天训练营' AND c.title = '二进制与字节' AND c.is_deleted = 0 AND b.is_deleted = 0 LIMIT 1);
SET @paper = (SELECT id FROM paper WHERE name = '【示例】数据结构小测' AND is_deleted = 0 LIMIT 1);
SET @q = (SELECT q.id FROM question q JOIN paper_question pq ON pq.question_id = q.id
  WHERE pq.paper_id = @paper AND q.name = '后进先出的线性结构' AND q.is_deleted = 0 LIMIT 1);

-- 知识分类
INSERT INTO knowledge_category (name, description, status, order_num) SELECT '示例·学习方法', '笔记、复习与时间管理', 1, 1 FROM DUAL WHERE @seed;
SET @k0 = LAST_INSERT_ID();
INSERT INTO knowledge_category (name, description, status, order_num) SELECT '示例·数据库', '表设计、查询与事务', 1, 2 FROM DUAL WHERE @seed;
SET @k1 = LAST_INSERT_ID();
INSERT INTO knowledge_category (name, description, status, order_num) SELECT '示例·计算机网络', '暂无导图，可用于查看空状态', 1, 3 FROM DUAL WHERE @seed;
SET @k2 = LAST_INSERT_ID();
INSERT INTO knowledge_category (name, description, status, order_num) SELECT '示例·筹备中', '尚未发布的分类', 0, 4 FROM DUAL WHERE @seed;
SET @k3 = LAST_INSERT_ID();

-- 思维导图
INSERT INTO mind_map (user_id, category_id, title, content, node_count, edit_time) SELECT @uid, @k0, '学习笔记整理法', '{"text":"如何整理学习笔记","collapsed":false,"children":[{"text":"记录","collapsed":false,"children":[{"text":"用自己的话复述","collapsed":false,"children":[]},{"text":"只记关键结论","collapsed":false,"children":[]},{"text":"标注出处","collapsed":false,"children":[]}]},{"text":"组织","collapsed":false,"children":[{"text":"按主题归类","collapsed":false,"children":[]},{"text":"画出概念关系","collapsed":false,"children":[]},{"text":"补充反例","collapsed":false,"children":[]}]},{"text":"复习","collapsed":false,"children":[{"text":"隔天回顾","collapsed":false,"children":[]},{"text":"合上笔记自测","collapsed":false,"children":[]},{"text":"每周整理一次","collapsed":false,"children":[]}]},{"text":"输出","collapsed":false,"children":[{"text":"讲给别人听","collapsed":false,"children":[]},{"text":"写成短文","collapsed":false,"children":[]}]}]}', 16, @now - INTERVAL 1 DAY FROM DUAL WHERE @seed;
INSERT INTO mind_map (user_id, category_id, title, content, node_count, edit_time) SELECT @uid, @k1, '数据库入门路线', '{"text":"关系型数据库入门","collapsed":false,"children":[{"text":"表设计","collapsed":false,"children":[{"text":"主键","collapsed":false,"children":[]},{"text":"外键","collapsed":false,"children":[]},{"text":"范式","collapsed":false,"children":[]}]},{"text":"查询","collapsed":false,"children":[{"text":"SELECT","collapsed":false,"children":[]},{"text":"JOIN","collapsed":false,"children":[]},{"text":"GROUP BY","collapsed":false,"children":[]}]},{"text":"索引","collapsed":true,"children":[{"text":"B+ 树","collapsed":false,"children":[]},{"text":"联合索引","collapsed":false,"children":[]}]},{"text":"事务","collapsed":false,"children":[{"text":"原子性","collapsed":false,"children":[]},{"text":"隔离级别","collapsed":false,"children":[]}]}]}', 15, @now - INTERVAL 2 DAY FROM DUAL WHERE @seed;
INSERT INTO mind_map (user_id, category_id, title, content, node_count, edit_time) SELECT @uid, NULL, '本周学习计划', '{"text":"本周学习计划","collapsed":false,"children":[{"text":"周一：复习旧笔记","collapsed":false,"children":[]},{"text":"周三：做一组练习","collapsed":false,"children":[]},{"text":"周日：总结","collapsed":false,"children":[]}]}', 4, @now - INTERVAL 3 DAY FROM DUAL WHERE @seed;

-- 评论
INSERT INTO site_comment (user_id, target_type, target_id, root_id, reply_to_id, reply_user_id, content, status, post_time) SELECT @uid, 1, @art, NULL, NULL, NULL, '“先合上材料再写”这个办法我试了一周，确实更容易发现没掌握的地方。', 1, @now - INTERVAL 50 HOUR FROM DUAL WHERE @seed AND @art IS NOT NULL;
SET @c0 = LAST_INSERT_ID();
INSERT INTO site_comment (user_id, target_type, target_id, root_id, reply_to_id, reply_user_id, content, status, post_time) SELECT @peer, 1, @art, @c0, @c0, @uid, '我也在试。你一般隔多久回顾一次？', 1, @now - INTERVAL 30 HOUR FROM DUAL WHERE @seed AND @art IS NOT NULL;
SET @c1 = LAST_INSERT_ID();
INSERT INTO site_comment (user_id, target_type, target_id, root_id, reply_to_id, reply_user_id, content, status, post_time) SELECT @uid, 1, @art, @c0, @c1, @peer, '第二天看一遍，周末再整体过一遍。', 1, @now - INTERVAL 28 HOUR FROM DUAL WHERE @seed AND @art IS NOT NULL;
INSERT INTO site_comment (user_id, target_type, target_id, root_id, reply_to_id, reply_user_id, content, status, post_time) SELECT @peer, 1, @art, NULL, NULL, NULL, '用思维导图整理之后，找笔记快多了。\n建议给每个分支都配一个例子。', 1, @now - INTERVAL 20 HOUR FROM DUAL WHERE @seed AND @art IS NOT NULL;
INSERT INTO site_comment (user_id, target_type, target_id, root_id, reply_to_id, reply_user_id, content, status, post_time) SELECT @peer, 1, @art, NULL, NULL, NULL, '这条评论等待管理员审核。', 0, @now - INTERVAL 5 HOUR FROM DUAL WHERE @seed AND @art IS NOT NULL;
INSERT INTO site_comment (user_id, target_type, target_id, root_id, reply_to_id, reply_user_id, content, status, post_time) SELECT @peer, 1, @art, NULL, NULL, NULL, '这条示例评论已被隐藏。', 2, @now - INTERVAL 60 HOUR FROM DUAL WHERE @seed AND @art IS NOT NULL;
INSERT INTO site_comment (user_id, target_type, target_id, root_id, reply_to_id, reply_user_id, content, status, post_time) SELECT @peer, 2, @card, NULL, NULL, NULL, '把 1010 拆成 8 + 2，一下子就明白了。', 1, @now - INTERVAL 26 HOUR FROM DUAL WHERE @seed AND @card IS NOT NULL;
INSERT INTO site_comment (user_id, target_type, target_id, root_id, reply_to_id, reply_user_id, content, status, post_time) SELECT @uid, 3, @q, NULL, NULL, NULL, '浏览器的后退功能也可以用栈来理解。', 1, @now - INTERVAL 24 HOUR FROM DUAL WHERE @seed AND @q IS NOT NULL;

-- 收藏
INSERT INTO user_favorite (user_id, target_type, target_id, favorite_time) SELECT @uid, 1, @art, @now - INTERVAL 40 HOUR FROM DUAL WHERE @seed AND @art IS NOT NULL AND NOT EXISTS (SELECT 1 FROM user_favorite WHERE user_id = @uid AND target_type = 1 AND target_id = @art);
INSERT INTO user_favorite (user_id, target_type, target_id, favorite_time) SELECT @uid, 2, @card, @now - INTERVAL 30 HOUR FROM DUAL WHERE @seed AND @card IS NOT NULL AND NOT EXISTS (SELECT 1 FROM user_favorite WHERE user_id = @uid AND target_type = 2 AND target_id = @card);
INSERT INTO user_favorite (user_id, target_type, target_id, favorite_time) SELECT @uid, 3, @q, @now - INTERVAL 20 HOUR FROM DUAL WHERE @seed AND @q IS NOT NULL AND NOT EXISTS (SELECT 1 FROM user_favorite WHERE user_id = @uid AND target_type = 3 AND target_id = @q);

-- 站内信
INSERT INTO user_message (user_id, msg_type, title, content, link, read_flag, send_time) SELECT @uid, 1, '欢迎来到学习社区', '在这里可以评论、收藏内容，积累积分，并整理自己的思维导图。', '/user-profile', 1, @now - INTERVAL 200 HOUR FROM DUAL WHERE @seed;
INSERT INTO user_message (user_id, msg_type, title, content, link, read_flag, send_time) SELECT @uid, 1, '试试用思维导图整理笔记', '个人中心的「思维导图」可以帮你梳理知识结构。', '/mind-map', 1, @now - INTERVAL 100 HOUR FROM DUAL WHERE @seed;
INSERT INTO user_message (user_id, msg_type, title, content, link, read_flag, send_time) SELECT @uid, 2, '示例同学 回复了你在「【示例】把学习笔记整理成自己的知识体系」下的评论', '我也在试。你一般隔多久回顾一次？', CONCAT('/article/', @art), 0, @now - INTERVAL 30 HOUR FROM DUAL WHERE @seed;
INSERT INTO user_message (user_id, msg_type, title, content, link, read_flag, send_time) SELECT @uid, 1, '等级提升：Lv.2 入门者', '你的累计积分已超过 50，继续保持学习节奏吧。', '/normal-points', 0, @now - INTERVAL 24 HOUR FROM DUAL WHERE @seed;
INSERT INTO user_message (user_id, msg_type, title, content, link, read_flag, send_time) SELECT @uid, 1, '别忘了今天的签到', '每天签到可以获得积分。', '/normal-points', 0, @now - INTERVAL 2 HOUR FROM DUAL WHERE @seed;

-- 积分记录（使用与服务端一致的去重键）
INSERT IGNORE INTO points_record (user_id, rule_code, biz_key, points, remark, award_date, award_time) SELECT @uid, 'checkin', DATE_FORMAT(@today - INTERVAL 5 DAY, '%Y-%m-%d'), 5, '每日签到', @today - INTERVAL 5 DAY, TIMESTAMP(@today - INTERVAL 5 DAY, '20:00:00') FROM DUAL WHERE @seed AND 1;
INSERT IGNORE INTO points_record (user_id, rule_code, biz_key, points, remark, award_date, award_time) SELECT @uid, 'checkin', DATE_FORMAT(@today - INTERVAL 4 DAY, '%Y-%m-%d'), 5, '每日签到', @today - INTERVAL 4 DAY, TIMESTAMP(@today - INTERVAL 4 DAY, '20:00:00') FROM DUAL WHERE @seed AND 1;
INSERT IGNORE INTO points_record (user_id, rule_code, biz_key, points, remark, award_date, award_time) SELECT @uid, 'checkin', DATE_FORMAT(@today - INTERVAL 3 DAY, '%Y-%m-%d'), 5, '每日签到', @today - INTERVAL 3 DAY, TIMESTAMP(@today - INTERVAL 3 DAY, '20:00:00') FROM DUAL WHERE @seed AND 1;
INSERT IGNORE INTO points_record (user_id, rule_code, biz_key, points, remark, award_date, award_time) SELECT @uid, 'punch', DATE_FORMAT(@today - INTERVAL 3 DAY, '%Y-%m-%d'), 5, '在「【示例】计算机基础 30 天训练营」打卡', @today - INTERVAL 3 DAY, TIMESTAMP(@today - INTERVAL 3 DAY, '20:00:00') FROM DUAL WHERE @seed AND 1;
INSERT IGNORE INTO points_record (user_id, rule_code, biz_key, points, remark, award_date, award_time) SELECT @uid, 'checkin', DATE_FORMAT(@today - INTERVAL 2 DAY, '%Y-%m-%d'), 5, '每日签到', @today - INTERVAL 2 DAY, TIMESTAMP(@today - INTERVAL 2 DAY, '20:00:00') FROM DUAL WHERE @seed AND 1;
INSERT IGNORE INTO points_record (user_id, rule_code, biz_key, points, remark, award_date, award_time) SELECT @uid, 'punch', DATE_FORMAT(@today - INTERVAL 2 DAY, '%Y-%m-%d'), 5, '在「【示例】计算机基础 30 天训练营」打卡', @today - INTERVAL 2 DAY, TIMESTAMP(@today - INTERVAL 2 DAY, '20:00:00') FROM DUAL WHERE @seed AND 1;
INSERT IGNORE INTO points_record (user_id, rule_code, biz_key, points, remark, award_date, award_time) SELECT @uid, 'daily_practice', DATE_FORMAT(@today - INTERVAL 2 DAY, '%Y-%m-%d'), 10, '完成每日一练', @today - INTERVAL 2 DAY, TIMESTAMP(@today - INTERVAL 2 DAY, '20:00:00') FROM DUAL WHERE @seed AND 1;
INSERT IGNORE INTO points_record (user_id, rule_code, biz_key, points, remark, award_date, award_time) SELECT @uid, 'checkin', DATE_FORMAT(@today - INTERVAL 1 DAY, '%Y-%m-%d'), 5, '每日签到', @today - INTERVAL 1 DAY, TIMESTAMP(@today - INTERVAL 1 DAY, '20:00:00') FROM DUAL WHERE @seed AND 1;
INSERT IGNORE INTO points_record (user_id, rule_code, biz_key, points, remark, award_date, award_time) SELECT @uid, 'punch', DATE_FORMAT(@today - INTERVAL 1 DAY, '%Y-%m-%d'), 5, '在「【示例】计算机基础 30 天训练营」打卡', @today - INTERVAL 1 DAY, TIMESTAMP(@today - INTERVAL 1 DAY, '20:00:00') FROM DUAL WHERE @seed AND 1;
INSERT IGNORE INTO points_record (user_id, rule_code, biz_key, points, remark, award_date, award_time) SELECT @uid, 'daily_practice', DATE_FORMAT(@today - INTERVAL 1 DAY, '%Y-%m-%d'), 10, '完成每日一练', @today - INTERVAL 1 DAY, TIMESTAMP(@today - INTERVAL 1 DAY, '20:00:00') FROM DUAL WHERE @seed AND 1;
INSERT IGNORE INTO points_record (user_id, rule_code, biz_key, points, remark, award_date, award_time) SELECT @uid, 'learn_card', CAST(@card AS CHAR), 2, '学完「二进制与字节」', @today - INTERVAL 3 DAY, TIMESTAMP(@today - INTERVAL 3 DAY, '20:00:00') FROM DUAL WHERE @seed AND @card IS NOT NULL;
INSERT IGNORE INTO points_record (user_id, rule_code, biz_key, points, remark, award_date, award_time) SELECT @uid, 'comment', CONCAT('1:', @art), 1, '评论「【示例】把学习笔记整理成自己的知识体系」', @today - INTERVAL 2 DAY, TIMESTAMP(@today - INTERVAL 2 DAY, '20:00:00') FROM DUAL WHERE @seed AND 1;

COMMIT;
