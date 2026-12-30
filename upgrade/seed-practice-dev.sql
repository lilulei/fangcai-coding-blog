-- =============================================================
-- 刷题模块本地测试数据（全部为自编示例题，仅限本地开发，不要在生产库执行）
-- 依赖：已执行 init-latest.sql 或 upgrade-practice.sql
-- 内容：3 个科目、4 套试卷、16 道选择题、3 道问答题，
--       以及测试用户 dev-wx-mock-tester 的刷题记录和错题样例
-- 用法：mysql -uroot -p fangcai_blog < upgrade/seed-practice-dev.sql
-- 重复执行时不会重复写入
-- =============================================================
SET NAMES utf8mb4;
START TRANSACTION;

SET @today = DATE(UTC_TIMESTAMP() + INTERVAL 8 HOUR);
SET @now = UTC_TIMESTAMP() + INTERVAL 8 HOUR;
SET @seed = (SELECT COUNT(*) = 0 FROM paper_cate WHERE name = '示例·软件设计师' AND is_deleted = 0);

-- 测试用户只能通过本地微信登录测试流程登录，密码字段为不可用的占位值
INSERT INTO `user` (login_name, wx_open_id, nick_name, avatar_str, password)
SELECT 'dev-wx-mock-tester', 'dev-wx-mock-tester', '示例学员', '学员', '73656564:3130:disabled'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `user` WHERE wx_open_id = 'dev-wx-mock-tester');
SET @uid = (SELECT id FROM `user` WHERE wx_open_id = 'dev-wx-mock-tester');
INSERT INTO user_role (user_id, role_id, operator)
SELECT @uid, 2, @uid FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM user_role WHERE user_id = @uid AND is_deleted = 0);

INSERT INTO paper_cate (name, order_num, exam_date) SELECT '示例·软件设计师', 1, @today + INTERVAL 60 DAY FROM DUAL WHERE @seed;
SET @c0 = LAST_INSERT_ID();
INSERT INTO paper_cate (name, order_num, exam_date) SELECT '示例·网络工程师', 2, @today + INTERVAL 120 DAY FROM DUAL WHERE @seed;
SET @c1 = LAST_INSERT_ID();
INSERT INTO paper_cate (name, order_num, exam_date) SELECT '示例·问答专区', 3, NULL FROM DUAL WHERE @seed;
SET @c2 = LAST_INSERT_ID();

-- 【示例】数据结构小测
INSERT INTO paper (paper_cate_id, name, order_num, question_total, status) SELECT @c0, '【示例】数据结构小测', 1, 6, 1 FROM DUAL WHERE @seed;
SET @p0 = LAST_INSERT_ID();
INSERT INTO question (name, intro, answer, analysis, question_type, choice_options, choice_answer) SELECT '后进先出的线性结构', '撤销编辑操作时，总是先撤销最近的一步。下面哪种结构最适合保存这些操作？', NULL, '栈只在一端插入和删除，最后放入的元素最先取出。', 1, '["队列", "栈", "图", "二叉排序树"]', 'B' FROM DUAL WHERE @seed;
SET @q0_0 = LAST_INSERT_ID();
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num) SELECT @p0, @q0_0, '第1题', 1 FROM DUAL WHERE @seed;
INSERT INTO question (name, intro, answer, analysis, question_type, choice_options, choice_answer) SELECT '二分查找的前提', '要对一组数据使用二分查找，这组数据通常需要满足什么条件？', NULL, '二分查找每次根据中间元素决定舍弃哪一半，因此要求数据有序；随机访问让取中间元素的代价为常数。', 1, '["元素互为质数", "存放在单链表中", "已经有序且支持随机访问", "长度必须是 2 的幂"]', 'C' FROM DUAL WHERE @seed;
SET @q0_1 = LAST_INSERT_ID();
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num) SELECT @p0, @q0_1, '第2题', 2 FROM DUAL WHERE @seed;
INSERT INTO question (name, intro, answer, analysis, question_type, choice_options, choice_answer) SELECT '二叉树的叶子', '一棵二叉树中有 5 个度为 2 的结点，那么叶子结点有多少个？', NULL, '在非空二叉树中，叶子结点数 = 度为 2 的结点数 + 1，所以是 6。', 1, '["4", "5", "6", "10"]', 'C' FROM DUAL WHERE @seed;
SET @q0_2 = LAST_INSERT_ID();
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num) SELECT @p0, @q0_2, '第3题', 3 FROM DUAL WHERE @seed;
INSERT INTO question (name, intro, answer, analysis, question_type, choice_options, choice_answer) SELECT '稳定的排序算法', '下列排序算法中，按常规实现属于稳定排序的有哪些？', NULL, '冒泡排序和归并排序的常规实现能保持相等元素的相对次序；快速排序和堆排序通常不稳定。', 2, '["冒泡排序", "归并排序", "快速排序", "堆排序"]', 'A,B' FROM DUAL WHERE @seed;
SET @q0_3 = LAST_INSERT_ID();
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num) SELECT @p0, @q0_3, '第4题', 4 FROM DUAL WHERE @seed;
INSERT INTO question (name, intro, answer, analysis, question_type, choice_options, choice_answer) SELECT '哈希冲突', '两个不同的键经过哈希函数后得到同一个下标，这种现象称为什么？', NULL, '不同的键映射到同一位置称为哈希冲突，常用链地址法或开放定址法处理。', 1, '["哈希冲突", "死锁", "溢出中断", "页缺失"]', 'A' FROM DUAL WHERE @seed;
SET @q0_4 = LAST_INSERT_ID();
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num) SELECT @p0, @q0_4, '第5题', 5 FROM DUAL WHERE @seed;
INSERT INTO question (name, intro, answer, analysis, question_type, choice_options, choice_answer) SELECT '简述广度优先搜索', '请用自己的话简述广度优先搜索的过程，并说明通常借助哪种数据结构。', '从起点出发，先访问所有相邻结点，再逐层向外扩展。通常用**队列**保存待访问的结点，并记录已访问结点。', '广度优先搜索按层次推进，可用于求无权图的最短路径。', 0, NULL, NULL FROM DUAL WHERE @seed;
SET @q0_5 = LAST_INSERT_ID();
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num) SELECT @p0, @q0_5, '第6题', 6 FROM DUAL WHERE @seed;

-- 【示例】数据库与软件工程小测
INSERT INTO paper (paper_cate_id, name, order_num, question_total, status) SELECT @c0, '【示例】数据库与软件工程小测', 2, 5, 1 FROM DUAL WHERE @seed;
SET @p1 = LAST_INSERT_ID();
INSERT INTO question (name, intro, answer, analysis, question_type, choice_options, choice_answer) SELECT '事务的原子性', '转账时扣款和入账要么都成功，要么都不生效。这体现了事务的哪项特性？', NULL, '原子性要求一个事务中的操作作为整体，要么全部完成，要么全部回滚。', 1, '["原子性", "隔离性", "持久性", "并发性"]', 'A' FROM DUAL WHERE @seed;
SET @q1_0 = LAST_INSERT_ID();
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num) SELECT @p1, @q1_0, '第1题', 1 FROM DUAL WHERE @seed;
INSERT INTO question (name, intro, answer, analysis, question_type, choice_options, choice_answer) SELECT '分组后过滤', '在 SQL 中，要对 GROUP BY 分组后的结果按聚合条件过滤，应使用哪个子句？', NULL, 'WHERE 在分组前过滤行，HAVING 在分组后过滤分组。', 1, '["WHERE", "ORDER BY", "DISTINCT", "HAVING"]', 'D' FROM DUAL WHERE @seed;
SET @q1_1 = LAST_INSERT_ID();
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num) SELECT @p1, @q1_1, '第2题', 2 FROM DUAL WHERE @seed;
INSERT INTO question (name, intro, answer, analysis, question_type, choice_options, choice_answer) SELECT '单例模式', '希望整个进程里只有一个配置管理对象，并提供统一的访问入口，应选用哪种设计模式？', NULL, '单例模式保证一个类只有一个实例，并提供全局访问点。', 1, '["适配器模式", "单例模式", "观察者模式", "装饰器模式"]', 'B' FROM DUAL WHERE @seed;
SET @q1_2 = LAST_INSERT_ID();
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num) SELECT @p1, @q1_2, '第3题', 3 FROM DUAL WHERE @seed;
INSERT INTO question (name, intro, answer, analysis, question_type, choice_options, choice_answer) SELECT '索引的影响', '为数据表新增一个普通索引，通常会带来哪些影响？', NULL, '索引以空间和写入开销换取查询速度，不会改变表中的数据行数。', 2, '["可能加快相关条件的查询", "占用额外的存储空间", "增加写入时的维护开销", "自动减少表中的行数"]', 'A,B,C' FROM DUAL WHERE @seed;
SET @q1_3 = LAST_INSERT_ID();
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num) SELECT @p1, @q1_3, '第4题', 4 FROM DUAL WHERE @seed;
INSERT INTO question (name, intro, answer, analysis, question_type, choice_options, choice_answer) SELECT '白盒测试', '测试人员依据代码内部的分支结构设计用例，这属于哪类测试？', NULL, '白盒测试关注程序内部逻辑结构，常见的有语句覆盖、分支覆盖等。', 1, '["黑盒测试", "白盒测试", "验收测试", "兼容性测试"]', 'B' FROM DUAL WHERE @seed;
SET @q1_4 = LAST_INSERT_ID();
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num) SELECT @p1, @q1_4, '第5题', 5 FROM DUAL WHERE @seed;

-- 【示例】网络基础小测
INSERT INTO paper (paper_cate_id, name, order_num, question_total, status) SELECT @c1, '【示例】网络基础小测', 3, 6, 1 FROM DUAL WHERE @seed;
SET @p2 = LAST_INSERT_ID();
INSERT INTO question (name, intro, answer, analysis, question_type, choice_options, choice_answer) SELECT '域名解析', '浏览器输入域名后，需要先查出对应的 IP 地址。负责这项工作的是哪个协议？', NULL, 'DNS 负责域名与 IP 地址之间的映射查询。', 1, '["FTP", "SMTP", "DNS", "SNMP"]', 'C' FROM DUAL WHERE @seed;
SET @q2_0 = LAST_INSERT_ID();
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num) SELECT @p2, @q2_0, '第1题', 1 FROM DUAL WHERE @seed;
INSERT INTO question (name, intro, answer, analysis, question_type, choice_options, choice_answer) SELECT 'IPv4 地址长度', '一个 IPv4 地址由多少个二进制位组成？', NULL, 'IPv4 地址长 32 位，通常写成四段十进制数；IPv6 地址长 128 位。', 1, '["16", "32", "64", "128"]', 'B' FROM DUAL WHERE @seed;
SET @q2_1 = LAST_INSERT_ID();
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num) SELECT @p2, @q2_1, '第2题', 2 FROM DUAL WHERE @seed;
INSERT INTO question (name, intro, answer, analysis, question_type, choice_options, choice_answer) SELECT '子网可用主机数', '一个 /24 的 IPv4 子网，按常规规则最多可分配给主机的地址有多少个？', NULL, '主机位有 8 位，共 256 个地址，去掉网络地址和广播地址后剩 254 个。', 1, '["254", "255", "256", "126"]', 'A' FROM DUAL WHERE @seed;
SET @q2_2 = LAST_INSERT_ID();
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num) SELECT @p2, @q2_2, '第3题', 3 FROM DUAL WHERE @seed;
INSERT INTO question (name, intro, answer, analysis, question_type, choice_options, choice_answer) SELECT 'TCP 的特点', '下列关于 TCP 的描述，哪些是正确的？', NULL, 'TCP 面向连接，通过确认、重传等机制提供可靠传输，并支持流量控制和拥塞控制。', 2, '["面向连接", "提供可靠传输", "具有流量控制", "不需要建立连接"]', 'A,B,C' FROM DUAL WHERE @seed;
SET @q2_3 = LAST_INSERT_ID();
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num) SELECT @p2, @q2_3, '第4题', 4 FROM DUAL WHERE @seed;
INSERT INTO question (name, intro, answer, analysis, question_type, choice_options, choice_answer) SELECT 'HTTPS 默认端口', 'HTTPS 服务默认使用哪个端口？', NULL, 'HTTPS 默认端口是 443，HTTP 默认端口是 80。', 1, '["21", "80", "110", "443"]', 'D' FROM DUAL WHERE @seed;
SET @q2_4 = LAST_INSERT_ID();
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num) SELECT @p2, @q2_4, '第5题', 5 FROM DUAL WHERE @seed;
INSERT INTO question (name, intro, answer, analysis, question_type, choice_options, choice_answer) SELECT '路由器的工作层次', '传统路由器主要依据 IP 地址转发数据，它工作在 OSI 模型的哪一层？', NULL, 'IP 寻址和路由选择属于网络层的功能。', 1, '["物理层", "数据链路层", "网络层", "应用层"]', 'C' FROM DUAL WHERE @seed;
SET @q2_5 = LAST_INSERT_ID();
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num) SELECT @p2, @q2_5, '第6题', 6 FROM DUAL WHERE @seed;

-- 【示例】操作系统问答题
INSERT INTO paper (paper_cate_id, name, order_num, question_total, status) SELECT @c2, '【示例】操作系统问答题', 4, 2, 1 FROM DUAL WHERE @seed;
SET @p3 = LAST_INSERT_ID();
INSERT INTO question (name, intro, answer, analysis, question_type, choice_options, choice_answer) SELECT '进程与线程的区别', '请简述进程与线程的主要区别。', '进程是资源分配的基本单位，拥有独立的地址空间；线程是 CPU 调度的基本单位，同一进程内的线程共享地址空间和打开的文件等资源。', '可以从资源、调度开销和通信方式三个方面作答。', 0, NULL, NULL FROM DUAL WHERE @seed;
SET @q3_0 = LAST_INSERT_ID();
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num) SELECT @p3, @q3_0, '第1题', 1 FROM DUAL WHERE @seed;
INSERT INTO question (name, intro, answer, analysis, question_type, choice_options, choice_answer) SELECT '什么是死锁', '请解释什么是死锁，并举出一个简单的例子。', '多个进程各自占有部分资源，又互相等待对方释放资源，导致都无法继续执行。例如进程甲持有锁 1 并等待锁 2，进程乙持有锁 2 并等待锁 1。', '常见的预防办法之一是规定所有进程按相同顺序申请资源。', 0, NULL, NULL FROM DUAL WHERE @seed;
SET @q3_1 = LAST_INSERT_ID();
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num) SELECT @p3, @q3_1, '第2题', 2 FROM DUAL WHERE @seed;

-- 测试用户的作答样例
INSERT INTO practice_record (user_id, mode, paper_id, paper_cate_id, title, question_ids, active_key, total_count, answered_count, correct_count, wrong_count, status, start_time, last_active_time, finish_time) SELECT @uid, 2, NULL, NULL, CONCAT(@today - INTERVAL 2 DAY, ' 每日一练'), CONCAT_WS(',', @q0_2, @q1_1, @q2_2, @q2_4, @q0_4), CONCAT('daily:', @today - INTERVAL 2 DAY, ':0'), 5, 5, 2, 3, 1, (@now - INTERVAL 2 DAY) - INTERVAL 10 MINUTE, (@now - INTERVAL 2 DAY), (@now - INTERVAL 2 DAY) FROM DUAL WHERE @seed;
SET @r = LAST_INSERT_ID();
INSERT INTO practice_answer (record_id, user_id, question_id, question_type, question_name, options_snapshot, user_answer, correct_answer, result, answer_time) SELECT @r, @uid, @q0_2, 1, '二叉树的叶子', '["4", "5", "6", "10"]', 'B', 'C', 0, (@now - INTERVAL 2 DAY) FROM DUAL WHERE @seed;
INSERT INTO practice_answer (record_id, user_id, question_id, question_type, question_name, options_snapshot, user_answer, correct_answer, result, answer_time) SELECT @r, @uid, @q1_1, 1, '分组后过滤', '["WHERE", "ORDER BY", "DISTINCT", "HAVING"]', 'A', 'D', 0, (@now - INTERVAL 2 DAY) FROM DUAL WHERE @seed;
INSERT INTO practice_answer (record_id, user_id, question_id, question_type, question_name, options_snapshot, user_answer, correct_answer, result, answer_time) SELECT @r, @uid, @q2_2, 1, '子网可用主机数', '["254", "255", "256", "126"]', 'C', 'A', 0, (@now - INTERVAL 2 DAY) FROM DUAL WHERE @seed;
INSERT INTO practice_answer (record_id, user_id, question_id, question_type, question_name, options_snapshot, user_answer, correct_answer, result, answer_time) SELECT @r, @uid, @q2_4, 1, 'HTTPS 默认端口', '["21", "80", "110", "443"]', 'D', 'D', 1, (@now - INTERVAL 2 DAY) FROM DUAL WHERE @seed;
INSERT INTO practice_answer (record_id, user_id, question_id, question_type, question_name, options_snapshot, user_answer, correct_answer, result, answer_time) SELECT @r, @uid, @q0_4, 1, '哈希冲突', '["哈希冲突", "死锁", "溢出中断", "页缺失"]', 'A', 'A', 1, (@now - INTERVAL 2 DAY) FROM DUAL WHERE @seed;
INSERT INTO practice_record (user_id, mode, paper_id, paper_cate_id, title, question_ids, active_key, total_count, answered_count, correct_count, wrong_count, status, start_time, last_active_time, finish_time) SELECT @uid, 3, NULL, NULL, '错题重练', CONCAT_WS(',', @q2_2), NULL, 1, 1, 1, 0, 1, (@now - INTERVAL 2 DAY) - INTERVAL 10 MINUTE, (@now - INTERVAL 2 DAY), (@now - INTERVAL 2 DAY) FROM DUAL WHERE @seed;
SET @r = LAST_INSERT_ID();
INSERT INTO practice_answer (record_id, user_id, question_id, question_type, question_name, options_snapshot, user_answer, correct_answer, result, answer_time) SELECT @r, @uid, @q2_2, 1, '子网可用主机数', '["254", "255", "256", "126"]', 'A', 'A', 1, (@now - INTERVAL 2 DAY) FROM DUAL WHERE @seed;
INSERT INTO practice_record (user_id, mode, paper_id, paper_cate_id, title, question_ids, active_key, total_count, answered_count, correct_count, wrong_count, status, start_time, last_active_time, finish_time) SELECT @uid, 1, @p0, @c0, '【示例】数据结构小测', CONCAT_WS(',', @q0_0, @q0_1, @q0_2, @q0_3, @q0_4, @q0_5), NULL, 6, 6, 3, 2, 1, (@now - INTERVAL 1 DAY) - INTERVAL 10 MINUTE, (@now - INTERVAL 1 DAY), (@now - INTERVAL 1 DAY) FROM DUAL WHERE @seed;
SET @r = LAST_INSERT_ID();
INSERT INTO practice_answer (record_id, user_id, question_id, question_type, question_name, options_snapshot, user_answer, correct_answer, result, answer_time) SELECT @r, @uid, @q0_0, 1, '后进先出的线性结构', '["队列", "栈", "图", "二叉排序树"]', 'B', 'B', 1, (@now - INTERVAL 1 DAY) FROM DUAL WHERE @seed;
INSERT INTO practice_answer (record_id, user_id, question_id, question_type, question_name, options_snapshot, user_answer, correct_answer, result, answer_time) SELECT @r, @uid, @q0_1, 1, '二分查找的前提', '["元素互为质数", "存放在单链表中", "已经有序且支持随机访问", "长度必须是 2 的幂"]', 'C', 'C', 1, (@now - INTERVAL 1 DAY) FROM DUAL WHERE @seed;
INSERT INTO practice_answer (record_id, user_id, question_id, question_type, question_name, options_snapshot, user_answer, correct_answer, result, answer_time) SELECT @r, @uid, @q0_2, 1, '二叉树的叶子', '["4", "5", "6", "10"]', 'D', 'C', 0, (@now - INTERVAL 1 DAY) FROM DUAL WHERE @seed;
INSERT INTO practice_answer (record_id, user_id, question_id, question_type, question_name, options_snapshot, user_answer, correct_answer, result, answer_time) SELECT @r, @uid, @q0_3, 2, '稳定的排序算法', '["冒泡排序", "归并排序", "快速排序", "堆排序"]', 'A', 'A,B', 0, (@now - INTERVAL 1 DAY) FROM DUAL WHERE @seed;
INSERT INTO practice_answer (record_id, user_id, question_id, question_type, question_name, options_snapshot, user_answer, correct_answer, result, answer_time) SELECT @r, @uid, @q0_4, 1, '哈希冲突', '["哈希冲突", "死锁", "溢出中断", "页缺失"]', 'A', 'A', 1, (@now - INTERVAL 1 DAY) FROM DUAL WHERE @seed;
INSERT INTO practice_answer (record_id, user_id, question_id, question_type, question_name, options_snapshot, user_answer, correct_answer, result, answer_time) SELECT @r, @uid, @q0_5, 0, '简述广度优先搜索', NULL, '一层一层地访问，用队列。', NULL, 2, (@now - INTERVAL 1 DAY) FROM DUAL WHERE @seed;
INSERT INTO practice_record (user_id, mode, paper_id, paper_cate_id, title, question_ids, active_key, total_count, answered_count, correct_count, wrong_count, status, start_time, last_active_time, finish_time) SELECT @uid, 2, NULL, NULL, CONCAT(@today - INTERVAL 1 DAY, ' 每日一练'), CONCAT_WS(',', @q1_0, @q1_2, @q2_0, @q2_3, @q2_5), CONCAT('daily:', @today - INTERVAL 1 DAY, ':0'), 5, 5, 4, 1, 1, (@now - INTERVAL 1 DAY) - INTERVAL 10 MINUTE, (@now - INTERVAL 1 DAY), (@now - INTERVAL 1 DAY) FROM DUAL WHERE @seed;
SET @r = LAST_INSERT_ID();
INSERT INTO practice_answer (record_id, user_id, question_id, question_type, question_name, options_snapshot, user_answer, correct_answer, result, answer_time) SELECT @r, @uid, @q1_0, 1, '事务的原子性', '["原子性", "隔离性", "持久性", "并发性"]', 'A', 'A', 1, (@now - INTERVAL 1 DAY) FROM DUAL WHERE @seed;
INSERT INTO practice_answer (record_id, user_id, question_id, question_type, question_name, options_snapshot, user_answer, correct_answer, result, answer_time) SELECT @r, @uid, @q1_2, 1, '单例模式', '["适配器模式", "单例模式", "观察者模式", "装饰器模式"]', 'B', 'B', 1, (@now - INTERVAL 1 DAY) FROM DUAL WHERE @seed;
INSERT INTO practice_answer (record_id, user_id, question_id, question_type, question_name, options_snapshot, user_answer, correct_answer, result, answer_time) SELECT @r, @uid, @q2_0, 1, '域名解析', '["FTP", "SMTP", "DNS", "SNMP"]', 'C', 'C', 1, (@now - INTERVAL 1 DAY) FROM DUAL WHERE @seed;
INSERT INTO practice_answer (record_id, user_id, question_id, question_type, question_name, options_snapshot, user_answer, correct_answer, result, answer_time) SELECT @r, @uid, @q2_3, 2, 'TCP 的特点', '["面向连接", "提供可靠传输", "具有流量控制", "不需要建立连接"]', 'A,B', 'A,B,C', 0, (@now - INTERVAL 1 DAY) FROM DUAL WHERE @seed;
INSERT INTO practice_answer (record_id, user_id, question_id, question_type, question_name, options_snapshot, user_answer, correct_answer, result, answer_time) SELECT @r, @uid, @q2_5, 1, '路由器的工作层次', '["物理层", "数据链路层", "网络层", "应用层"]', 'C', 'C', 1, (@now - INTERVAL 1 DAY) FROM DUAL WHERE @seed;
INSERT INTO error_question (user_id, question_id, paper_id, paper_cate_id, wrong_count, last_answer, last_wrong_time, mastered) SELECT @uid, @q0_2, @p0, @c0, 2, 'D', (@now - INTERVAL 1 DAY), 0 FROM DUAL WHERE @seed;
INSERT INTO error_question (user_id, question_id, paper_id, paper_cate_id, wrong_count, last_answer, last_wrong_time, mastered) SELECT @uid, @q1_1, @p1, @c0, 1, 'A', (@now - INTERVAL 2 DAY), 0 FROM DUAL WHERE @seed;
INSERT INTO error_question (user_id, question_id, paper_id, paper_cate_id, wrong_count, last_answer, last_wrong_time, mastered) SELECT @uid, @q2_2, @p2, @c1, 1, 'C', (@now - INTERVAL 2 DAY), 1 FROM DUAL WHERE @seed;
INSERT INTO error_question (user_id, question_id, paper_id, paper_cate_id, wrong_count, last_answer, last_wrong_time, mastered) SELECT @uid, @q0_3, @p0, @c0, 1, 'A', (@now - INTERVAL 1 DAY), 0 FROM DUAL WHERE @seed;
INSERT INTO error_question (user_id, question_id, paper_id, paper_cate_id, wrong_count, last_answer, last_wrong_time, mastered) SELECT @uid, @q2_3, @p2, @c1, 1, 'A,B', (@now - INTERVAL 1 DAY), 0 FROM DUAL WHERE @seed;

COMMIT;
