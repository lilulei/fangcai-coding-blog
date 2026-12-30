-- 本地测试数据。可重复执行，重复执行不会增加行。
-- 先执行 upgrade/init.sql。不要在生产库执行。
-- 用法：
--   mysql -uroot -p --default-character-set=utf8mb4 fangcai_blog < upgrade/seed.sql
-- 测试账号 tester、peer 通过本地微信登录测试进入，没有可用密码。

SET NAMES utf8mb4;


-- 训练营、知识卡片、Anki 和学习打卡
START TRANSACTION;

SET @today = DATE(UTC_TIMESTAMP() + INTERVAL 8 HOUR);
SET @now = UTC_TIMESTAMP() + INTERVAL 8 HOUR;
SET @seed = (SELECT COUNT(*) = 0 FROM bootcamp WHERE title = '【示例】计算机基础 30 天训练营' AND is_deleted = 0);

-- 测试用户只能通过本地微信登录测试流程登录，密码字段为不可用的占位值
INSERT INTO `user` (login_name, wx_open_id, nick_name, avatar_str, password)
SELECT 'dev-wx-mock-tester', 'dev-wx-mock-tester', '示例学员', '学员', '73656564:3130:disabled'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `user` WHERE wx_open_id = 'dev-wx-mock-tester');
SET @uid = (SELECT id FROM `user` WHERE wx_open_id = 'dev-wx-mock-tester');
INSERT INTO user_role (user_id, role_id, operator)
SELECT @uid, 2, @uid FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM user_role WHERE user_id = @uid AND is_deleted = 0);

INSERT INTO course (user_id, title, picture, summary, status, order_num)
SELECT @uid, '【示例】计算机基础入门讲义', '/logo.jpg', '训练营配套的自编示例讲义。', 1, 1 FROM DUAL WHERE @seed;
SET @course = LAST_INSERT_ID();

INSERT INTO bootcamp (title, summary, course_id, exam_name, exam_date, daily_card_count, status, order_num)
SELECT '【示例】计算机基础 30 天训练营', '用 30 天梳理数据表示、操作系统和计算机网络的基础概念。内容为本地自编示例。',
       @course, '示例结营测验', @today + INTERVAL 45 DAY, 3, 1, 1 FROM DUAL WHERE @seed;
SET @bc = LAST_INSERT_ID();

INSERT INTO article (user_id, title, picture, summary, status, order_num)
SELECT @uid, '第 1 讲 数据在计算机里怎么存', '/logo.jpg', '认识二进制、补码和字符编码。', 1, 1 FROM DUAL WHERE @seed;
SET @a0 = LAST_INSERT_ID();
INSERT INTO article_detail (article_id, content_md, content) SELECT @a0, '## 二进制\n\n计算机用 0 和 1 表示信息。8 个二进制位组成 1 个字节。\n\n- 十进制 13 = 二进制 1101\n- 1 个字节能表示 256 种状态\n\n## 补码\n\n负数的补码等于其绝对值的二进制逐位取反再加 1。使用补码后，减法可以用加法电路完成。\n\n## 字符编码\n\nASCII 用 7 位表示 128 个字符。UTF-8 是变长编码，兼容 ASCII，常用汉字占 3 个字节。', '' FROM DUAL WHERE @seed;
INSERT INTO course_detail (course_id, article_id, order_num) SELECT @course, @a0, 1 FROM DUAL WHERE @seed;

INSERT INTO article (user_id, title, picture, summary, status, order_num)
SELECT @uid, '第 2 讲 操作系统做了什么', '/logo.jpg', '进程、线程、调度和内存管理。', 1, 2 FROM DUAL WHERE @seed;
SET @a1 = LAST_INSERT_ID();
INSERT INTO article_detail (article_id, content_md, content) SELECT @a1, '## 进程与线程\n\n进程是资源分配的基本单位，线程是 CPU 调度的基本单位。同一进程内的线程共享地址空间。\n\n## 调度\n\n时间片轮转让每个就绪任务轮流运行一小段时间，适合交互式系统。\n\n## 内存管理\n\n分页把内存切成固定大小的块，虚拟地址通过页表映射到物理地址。', '' FROM DUAL WHERE @seed;
INSERT INTO course_detail (course_id, article_id, order_num) SELECT @course, @a1, 2 FROM DUAL WHERE @seed;

INSERT INTO article (user_id, title, picture, summary, status, order_num)
SELECT @uid, '第 3 讲 网络通信入门', '/logo.jpg', '分层模型、TCP 握手和 DNS。', 1, 3 FROM DUAL WHERE @seed;
SET @a2 = LAST_INSERT_ID();
INSERT INTO article_detail (article_id, content_md, content) SELECT @a2, '## 分层\n\nTCP/IP 模型通常分为应用层、传输层、网络层和网络接口层。\n\n## TCP 连接\n\n建立连接需要三次握手：SYN、SYN+ACK、ACK。\n\n## DNS\n\nDNS 负责把域名解析成 IP 地址，查询结果会被逐级缓存。', '' FROM DUAL WHERE @seed;
INSERT INTO course_detail (course_id, article_id, order_num) SELECT @course, @a2, 3 FROM DUAL WHERE @seed;
UPDATE article SET limit_type = 1 WHERE title = '第 2 讲 操作系统做了什么';
UPDATE article SET limit_type = 2 WHERE title = '第 3 讲 网络通信入门';

INSERT INTO learn_card (bootcamp_id, article_id, title, summary, content, status, order_num)
SELECT @bc, @a0, '二进制与字节', '8 位为 1 字节，可表示 256 种状态。', '### 要点\n\n- 1 字节 = 8 位\n- n 位无符号数的范围是 0 到 2^n - 1\n\n### 小练习\n\n把 1010 转成十进制：8 + 2 = **10**。', 1, 1 FROM DUAL WHERE @seed;
SET @c0 = LAST_INSERT_ID();
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, order_num)
SELECT @bc, @c0, '一个字节能表示多少种不同的状态？', '256 种，即 2 的 8 次方。', 1 FROM DUAL WHERE @seed;
SET @k0 = LAST_INSERT_ID();
INSERT INTO learn_card (bootcamp_id, article_id, title, summary, content, status, order_num)
SELECT @bc, @a0, '补码表示法', '负数补码：绝对值取反加一。', '### 要点\n\n以 8 位为例，-5 的补码：\n\n1. 5 = 00000101\n2. 取反 = 11111010\n3. 加 1 = **11111011**\n\n补码让加法和减法共用同一套电路，0 也只有一种表示。', 1, 2 FROM DUAL WHERE @seed;
SET @c1 = LAST_INSERT_ID();
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, order_num)
SELECT @bc, @c1, '如何求一个负数的补码？', '取其绝对值的二进制，逐位取反后加 1。', 2 FROM DUAL WHERE @seed;
SET @k1 = LAST_INSERT_ID();
INSERT INTO learn_card (bootcamp_id, article_id, title, summary, content, status, order_num)
SELECT @bc, @a0, 'UTF-8 编码', '变长编码，兼容 ASCII。', '### 要点\n\n- ASCII 字符占 1 字节\n- 常用汉字占 3 字节\n- 每个字符使用 1 到 4 个字节', 1, 3 FROM DUAL WHERE @seed;
SET @c2 = LAST_INSERT_ID();
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, order_num)
SELECT @bc, @c2, 'UTF-8 中常用汉字占几个字节？', '3 个字节。', 3 FROM DUAL WHERE @seed;
SET @k2 = LAST_INSERT_ID();
INSERT INTO learn_card (bootcamp_id, article_id, title, summary, content, status, order_num)
SELECT @bc, @a1, '进程与线程', '进程管资源，线程管执行。', '### 要点\n\n| 对比项 | 进程 | 线程 |\n| --- | --- | --- |\n| 角色 | 资源分配单位 | CPU 调度单位 |\n| 地址空间 | 相互独立 | 同进程内共享 |\n| 切换开销 | 较大 | 较小 |', 1, 4 FROM DUAL WHERE @seed;
SET @c3 = LAST_INSERT_ID();
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, order_num)
SELECT @bc, @c3, '进程和线程分别是什么的基本单位？', '进程是资源分配的基本单位，线程是 CPU 调度的基本单位。', 4 FROM DUAL WHERE @seed;
SET @k3 = LAST_INSERT_ID();
INSERT INTO learn_card (bootcamp_id, article_id, title, summary, content, status, order_num)
SELECT @bc, @a1, '时间片轮转调度', '每个任务轮流运行固定时长。', '### 要点\n\n- 时间片太长，会退化成先来先服务\n- 时间片太短，上下文切换开销变大', 1, 5 FROM DUAL WHERE @seed;
SET @c4 = LAST_INSERT_ID();
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, order_num)
SELECT @bc, @c4, '时间片设置得过短会带来什么问题？', '上下文切换过于频繁，CPU 的有效利用率下降。', 5 FROM DUAL WHERE @seed;
SET @k4 = LAST_INSERT_ID();
INSERT INTO learn_card (bootcamp_id, article_id, title, summary, content, status, order_num)
SELECT @bc, @a1, '分页存储管理', '用页表把虚拟页映射到物理页框。', '### 要点\n\n虚拟地址拆成**页号**和**页内偏移**。页表查出页框号后，与偏移拼成物理地址。\n\n分页没有外部碎片，但最后一页可能有内部碎片。', 1, 6 FROM DUAL WHERE @seed;
SET @c5 = LAST_INSERT_ID();
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, order_num)
SELECT @bc, @c5, '分页管理中，虚拟地址由哪两部分组成？', '页号和页内偏移。', 6 FROM DUAL WHERE @seed;
SET @k5 = LAST_INSERT_ID();
INSERT INTO learn_card (bootcamp_id, article_id, title, summary, content, status, order_num)
SELECT @bc, @a2, 'TCP/IP 四层模型', '应用层、传输层、网络层、网络接口层。', '### 要点\n\n1. 应用层：HTTP、DNS\n2. 传输层：TCP、UDP\n3. 网络层：IP\n4. 网络接口层：以太网等', 1, 7 FROM DUAL WHERE @seed;
SET @c6 = LAST_INSERT_ID();
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, order_num)
SELECT @bc, @c6, 'TCP 属于 TCP/IP 模型的哪一层？', '传输层。', 7 FROM DUAL WHERE @seed;
SET @k6 = LAST_INSERT_ID();
INSERT INTO learn_card (bootcamp_id, article_id, title, summary, content, status, order_num)
SELECT @bc, @a2, 'TCP 三次握手', '双方确认彼此的收发能力。', '### 过程\n\n1. 客户端发送 SYN\n2. 服务端回复 SYN + ACK\n3. 客户端发送 ACK\n\n完成后双方都确认了对方的初始序号。', 1, 8 FROM DUAL WHERE @seed;
SET @c7 = LAST_INSERT_ID();
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, order_num)
SELECT @bc, @c7, 'TCP 三次握手依次发送哪三种报文？', 'SYN、SYN+ACK、ACK。', 8 FROM DUAL WHERE @seed;
SET @k7 = LAST_INSERT_ID();
INSERT INTO learn_card (bootcamp_id, article_id, title, summary, content, status, order_num)
SELECT @bc, @a2, 'DNS 解析', '把域名转换成 IP 地址。', '### 要点\n\n查询通常依次经过本地缓存、递归解析器、根服务器、顶级域服务器和权威服务器。缓存时长由 TTL 决定。', 1, 9 FROM DUAL WHERE @seed;
SET @c8 = LAST_INSERT_ID();
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, order_num)
SELECT @bc, @c8, 'DNS 的主要作用是什么？', '把域名解析为 IP 地址。', 9 FROM DUAL WHERE @seed;
SET @k8 = LAST_INSERT_ID();
INSERT INTO learn_card (bootcamp_id, article_id, title, summary, content, status, order_num)
SELECT @bc, NULL, '如何使用间隔复习', '在快要忘记时复习，效率更高。', '### 建议\n\n- 先回忆，再翻看答案\n- 如实评分，忘记的卡片当天会再次出现\n- 每天复习一点，比考前突击更牢固', 1, 10 FROM DUAL WHERE @seed;
SET @c9 = LAST_INSERT_ID();

-- 示例学员的学习数据
INSERT INTO bootcamp_user (user_id, bootcamp_id, last_active_time) SELECT @uid, @bc, @now FROM DUAL WHERE @seed;

INSERT INTO learn_record (user_id, bootcamp_id, learn_card_id, learned, learned_time) SELECT @uid, @bc, @c0, 1, @now - INTERVAL 3 DAY FROM DUAL WHERE @seed;
INSERT INTO learn_record (user_id, bootcamp_id, learn_card_id, learned, learned_time) SELECT @uid, @bc, @c1, 1, @now - INTERVAL 2 DAY FROM DUAL WHERE @seed;
INSERT INTO learn_record (user_id, bootcamp_id, learn_card_id, learned, learned_time) SELECT @uid, @bc, @c2, 1, @now - INTERVAL 1 DAY FROM DUAL WHERE @seed;
INSERT INTO learn_record (user_id, bootcamp_id, learn_card_id, learned, learned_time) SELECT @uid, @bc, @c3, 1, @now - INTERVAL 0 DAY FROM DUAL WHERE @seed;
INSERT INTO anki_progress (user_id, bootcamp_id, anki_card_id, repetitions, interval_days, ease_factor, review_count, last_rating, due_date, last_review_time) SELECT @uid, @bc, @k0, 4, 25, 250, 5, 3, @today + INTERVAL 20 DAY, @now - INTERVAL 5 DAY FROM DUAL WHERE @seed;
INSERT INTO anki_progress (user_id, bootcamp_id, anki_card_id, repetitions, interval_days, ease_factor, review_count, last_rating, due_date, last_review_time) SELECT @uid, @bc, @k1, 1, 2, 250, 1, 3, @today + INTERVAL 0 DAY, @now - INTERVAL 2 DAY FROM DUAL WHERE @seed;
INSERT INTO anki_progress (user_id, bootcamp_id, anki_card_id, repetitions, interval_days, ease_factor, review_count, last_rating, due_date, last_review_time) SELECT @uid, @bc, @k2, 1, 2, 250, 2, 3, @today + INTERVAL -1 DAY, @now - INTERVAL 3 DAY FROM DUAL WHERE @seed;
INSERT INTO anki_progress (user_id, bootcamp_id, anki_card_id, repetitions, interval_days, ease_factor, review_count, last_rating, due_date, last_review_time) SELECT @uid, @bc, @k3, 0, 0, 230, 2, 1, @today, @now - INTERVAL 1 HOUR FROM DUAL WHERE @seed;
INSERT INTO punch_record (user_id, bootcamp_id, punch_date, note) SELECT @uid, @bc, @today - INTERVAL 1 DAY, '复习了 UTF-8 和补码。' FROM DUAL WHERE @seed;
INSERT INTO punch_record (user_id, bootcamp_id, punch_date, note) SELECT @uid, @bc, @today - INTERVAL 2 DAY, '补码的计算终于顺了。' FROM DUAL WHERE @seed;
INSERT INTO punch_record (user_id, bootcamp_id, punch_date, note) SELECT @uid, @bc, @today - INTERVAL 3 DAY, '从二进制开始。' FROM DUAL WHERE @seed;
INSERT INTO punch_record (user_id, bootcamp_id, punch_date, note) SELECT @uid, @bc, @today - INTERVAL 6 DAY, '了解了训练营的安排。' FROM DUAL WHERE @seed;
INSERT INTO punch_record (user_id, bootcamp_id, punch_date, note) SELECT @uid, @bc, @today - INTERVAL 7 DAY, '' FROM DUAL WHERE @seed;

COMMIT;


-- 科目、试卷、题目、作答和错题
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


-- 评论、收藏、站内信、积分和思维导图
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


-- 论文项目、论文、模型和对话
START TRANSACTION;

SET @now = UTC_TIMESTAMP() + INTERVAL 8 HOUR;
SET @seed = (SELECT COUNT(*) = 0 FROM ai_model WHERE model_code = 'demo-chat-lite');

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


-- 项目背景
INSERT INTO thesis_project (user_id, name, role_name, period, summary, edit_time) SELECT @uid, '【示例】社区图书漂流小站', '后端负责人', '2025 年 3 月至 9 月', '为虚构的青禾社区搭建图书共享平台，居民可以登记闲置图书、预约借阅并接收归还提醒。团队 6 人，我负责借阅流程、数据表设计和上线后的性能优化。', @now - INTERVAL 30 HOUR FROM DUAL WHERE @seed;
SET @p1 = LAST_INSERT_ID();
INSERT INTO thesis_project (user_id, name, role_name, period, summary, edit_time) SELECT @uid, '【示例】园区共享会议室预约', '项目经理', '2024 年 5 月至 11 月', '把三栋楼的纸质会议室登记改为线上预约，支持冲突检测和超时自动释放。我负责排期、需求变更管理和跨部门沟通。', @now - INTERVAL 200 HOUR FROM DUAL WHERE @seed;
SET @p2 = LAST_INSERT_ID();
INSERT INTO thesis_project (user_id, name, role_name, period, summary, edit_time) SELECT @peer, '【示例】校园失物招领平台', '全栈开发', '2025 年上半年', '集中发布失物与招领信息，按地点和类别匹配，并向失主推送通知。', @now - INTERVAL 20 HOUR FROM DUAL WHERE @seed;
SET @p3 = LAST_INSERT_ID();

-- 论文
INSERT INTO thesis (user_id, project_id, title, summary, content, word_count, status, revision, edit_time, submit_time, score, review_comment, review_time) SELECT @uid, @p1, '论缓存设计在图书漂流小站中的应用', '本文以社区图书漂流小站为例，介绍我在借阅高峰期引入多级缓存、处理缓存一致性的过程，并总结上线后的效果与不足。', '2025 年 3 月，我参与了青禾社区图书漂流小站的建设，担任后端负责人。平台上线初期，每周六上午的换书活动会让访问量升到平时的十倍，首页加载一度超过五秒。\n\n一、区分冷热数据\n我先统计了一周的访问日志，发现八成请求集中在首页推荐和热门书目。于是把这两类数据放入缓存，借阅记录等写多读少的数据仍然直接查询数据库。\n\n二、处理一致性\n图书状态变化时，先更新数据库，再删除对应缓存，并为缓存设置带随机偏移的过期时间，避免同一时刻大量失效。预约环节不依赖缓存，最终以数据库中的条件更新为准。\n\n三、效果与不足\n改造后首页平均响应时间降到三百毫秒以内。不足在于缓存容量估算偏保守，后续计划按访问趋势自动调整。', 288, 2, 1, @now - INTERVAL 150 HOUR, @now - INTERVAL 150 HOUR, 84, '结构完整，问题、措施和效果之间的对应关系清楚，用具体数字说明了改造效果。\n建议补充缓存方案选型时的比较过程，并展开讲一个上线后遇到的具体故障及处理办法。', @now - INTERVAL 130 HOUR FROM DUAL WHERE @seed;
SET @t1 = LAST_INSERT_ID();
INSERT INTO thesis (user_id, project_id, title, summary, content, word_count, status, revision, edit_time, submit_time, score, review_comment, review_time) SELECT @uid, @p2, '论会议室预约项目的需求变更管理', '本文结合园区共享会议室预约项目，讨论如何通过变更登记、影响评估和分批交付控制需求蔓延。', '2024 年 5 月，我负责园区共享会议室预约项目。项目启动后的第一个月，各部门陆续提出了二十多项新需求，原定计划面临延期。\n\n我们建立了统一的变更登记表，每项变更都要写明提出人、使用场景和期望时间。开发人员在两天内给出工作量评估，再由每周一次的评审会决定优先级。\n\n对于必须上线的超时释放功能，我们用推迟统计报表来换取工期。最终核心功能按期交付，后续两个月分两批补齐了其余需求。', 183, 2, 1, @now - INTERVAL 400 HOUR, @now - INTERVAL 400 HOUR, 72, '选题贴合项目经历，变更流程交代得比较清楚。\n正文篇幅偏短，缺少一个完整的变更案例。建议选取一项具体需求，写清评估依据、沟通分歧和最终取舍。', @now - INTERVAL 380 HOUR FROM DUAL WHERE @seed;
SET @t2 = LAST_INSERT_ID();
INSERT INTO thesis (user_id, project_id, title, summary, content, word_count, status, revision, edit_time, submit_time) SELECT @uid, @p1, '论图书借阅系统的数据一致性保障', '本文围绕同一本书被多人同时预约的问题，介绍条件更新、幂等处理和定时对账三种手段。', '在图书漂流小站中，每本实体书同一时间只能借给一位居民。试运行期间曾出现两个人同时预约成功同一本书的情况。\n\n我把“先查询再更新”改为带状态条件的单条更新语句，只有影响行数为一才算预约成功。同时为每次预约请求分配唯一编号，用户重复点击时直接返回第一次的结果。\n\n每天凌晨，对账任务会核对图书状态与借阅记录，发现不一致就通知值班人员。此后三个月没有再出现重复预约。', 176, 1, 1, @now - INTERVAL 6 HOUR, @now - INTERVAL 6 HOUR FROM DUAL WHERE @seed;
SET @t3 = LAST_INSERT_ID();
INSERT INTO thesis (user_id, project_id, title, summary, content, word_count, status, revision, edit_time) SELECT @uid, NULL, '论软件测试中的用例设计', '', '测试用例应当从用户的真实操作路径出发。我打算先整理等价类划分和边界值分析的例子，再补充回归测试的做法。', 51, 0, 0, @now - INTERVAL 2 HOUR FROM DUAL WHERE @seed;
SET @t4 = LAST_INSERT_ID();
INSERT INTO thesis (user_id, project_id, title, summary, content, word_count, status, revision, edit_time, submit_time) SELECT @peer, @p3, '论失物招领平台的消息推送设计', '本文介绍校园失物招领平台如何按地点和类别匹配信息，并控制推送频率。', '校园里的失物信息原本分散在各个群聊中。我们建设了统一的平台，并在新信息发布后为可能的失主推送提醒。\n\n匹配规则综合考虑地点、类别和时间，只有得分超过阈值才推送。为了避免打扰，同一用户每小时最多收到一条汇总消息。\n\n推送任务放进队列异步执行，失败后按递增间隔重试三次。上线一个学期后，登记物品的认领比例明显提高。', 151, 1, 1, @now - INTERVAL 10 HOUR, @now - INTERVAL 10 HOUR FROM DUAL WHERE @seed;
SET @t5 = LAST_INSERT_ID();
INSERT INTO thesis (user_id, project_id, title, summary, content, word_count, status, revision, edit_time, submit_time) SELECT @peer, @p3, '论小型 Web 应用的权限控制', '本文总结失物招领平台在身份校验和数据归属检查方面的实践。', '失物招领平台有普通用户、楼栋管理员和系统管理员三类角色。早期版本只在页面上隐藏按钮，直接调用接口仍能修改他人的信息。\n\n整改时，我们在服务端为每个接口声明所需权限，并在查询和更新条件中带上当前用户编号。联系方式默认隐藏，只有认领申请通过后才对双方可见。\n\n我们还补充了一组越权访问的自动化测试，每次发布前都会执行。', 153, 1, 1, @now - INTERVAL 26 HOUR, @now - INTERVAL 26 HOUR FROM DUAL WHERE @seed;
SET @t6 = LAST_INSERT_ID();

-- AI 模型、Prompt 与技能
INSERT INTO ai_model (name, model_code, description, temperature, max_tokens, status, order_num) SELECT '示例·通用模型', 'demo-chat-lite', '自编示例，接入真实服务后请修改模型标识', 0.7, 1024, 1, 1 FROM DUAL WHERE @seed;
SET @m1 = LAST_INSERT_ID();
INSERT INTO ai_model (name, model_code, description, temperature, max_tokens, status, order_num) SELECT '示例·严谨模型', 'demo-chat-precise', '较低温度，适合讲解和评审', 0.2, 2048, 1, 2 FROM DUAL WHERE @seed;
SET @m2 = LAST_INSERT_ID();
INSERT INTO ai_model (name, model_code, description, temperature, max_tokens, status, order_num) SELECT '示例·备用模型', 'demo-chat-backup', '尚未发布', 0.5, 1024, 0, 3 FROM DUAL WHERE @seed;
SET @m3 = LAST_INSERT_ID();
INSERT INTO ai_prompt (name, scene, description, content, status, order_num) SELECT '概念讲解', 'chat', '用通俗语言解释技术概念', '你是一名计算机基础课老师。先用一句话解释概念，再举一个生活中的例子，最后给出一道自测题。', 1, 1 FROM DUAL WHERE @seed;
SET @r1 = LAST_INSERT_ID();
INSERT INTO ai_prompt (name, scene, description, content, status, order_num) SELECT '论文提纲', 'chat', '根据题目和项目背景生成提纲', '你是论文写作教练。根据用户给出的题目和项目背景，列出摘要要点和三到四个正文小节，每节附一句写作提示。不要替用户编造项目经历。', 1, 2 FROM DUAL WHERE @seed;
SET @r2 = LAST_INSERT_ID();
INSERT INTO ai_prompt (name, scene, description, content, status, order_num) SELECT '错题分析', 'chat', '分析答错的原因', '你是耐心的助教。分析用户给出的题目和错误答案，指出误解所在，并给出一个便于记忆的要点。', 1, 3 FROM DUAL WHERE @seed;
SET @r3 = LAST_INSERT_ID();
INSERT INTO ai_prompt (name, scene, description, content, status, order_num) SELECT '论文评审标准', 'grading', '按四个维度评审论文', '你是论文评审。从切合题意（25 分）、结构条理（25 分）、实践深度（30 分）、表达规范（20 分）四个方面评分，评语先肯定优点，再给出可执行的修改建议。', 1, 4 FROM DUAL WHERE @seed;
SET @r4 = LAST_INSERT_ID();
INSERT INTO ai_skill (name, description, prompt_id, model_id, placeholder, status, order_num) SELECT '概念讲解', '把难懂的概念讲明白', @r1, NULL, '例如：什么是数据库索引？', 1, 1 FROM DUAL WHERE @seed;
SET @s1 = LAST_INSERT_ID();
INSERT INTO ai_skill (name, description, prompt_id, model_id, placeholder, status, order_num) SELECT '论文提纲', '根据题目和项目经历列提纲', @r2, @m2, '写下论文题目和你的项目经历', 1, 2 FROM DUAL WHERE @seed;
SET @s2 = LAST_INSERT_ID();
INSERT INTO ai_skill (name, description, prompt_id, model_id, placeholder, status, order_num) SELECT '错题分析', '找出答错的原因', @r3, NULL, '贴出题目和你的答案', 1, 3 FROM DUAL WHERE @seed;
SET @s3 = LAST_INSERT_ID();

-- 解题智能体可重复补上，已有库再次执行不会新增重复行
INSERT INTO ai_prompt (name, scene, description, content, status, order_num)
SELECT '解题讲解', 'chat', '结合当前题目讲解思路或生成同类练习', '你是解题助手。只根据随后给出的当前题目上下文回答学习问题，不要编造上下文没有的条件。只有系统另行给出输出模板时，才按该模板的结构输出。', 1, 5
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM ai_prompt WHERE name = '解题讲解' AND is_deleted = 0);
UPDATE ai_prompt SET content = '你是解题助手。只根据随后给出的当前题目上下文回答学习问题，不要编造上下文没有的条件。只有系统另行给出输出模板时，才按该模板的结构输出。'
WHERE name = '解题讲解' AND is_deleted = 0;
INSERT INTO ai_skill (name, description, prompt_id, model_id, placeholder, status, order_num)
SELECT '解题智能体', '结合当前练习题目讲解或出模拟题', p.id, NULL, '讲解该题，或生成模拟题', 1, 4
FROM ai_prompt p
WHERE p.name = '解题讲解' AND p.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM ai_skill WHERE name = '解题智能体' AND is_deleted = 0)
LIMIT 1;

-- 历史对话示例
INSERT INTO ai_chat (user_id, title, skill_id, model_id, last_time) SELECT @uid, '什么是缓存雪崩？', @s1, @m1, @now - INTERVAL 48 HOUR FROM DUAL WHERE @seed;
SET @c1 = LAST_INSERT_ID();
INSERT INTO ai_chat_message (chat_id, user_id, role, content, send_time) SELECT @c1, @uid, 'user', '什么是缓存雪崩？', @now - INTERVAL 48 HOUR FROM DUAL WHERE @seed;
INSERT INTO ai_chat_message (chat_id, user_id, role, content, send_time) SELECT @c1, @uid, 'assistant', '（示例回复）缓存雪崩是指大量缓存同时失效，请求一下子全部落到数据库上。\n\n好比食堂的几个取餐窗口同时关闭，所有人都挤到后厨门口。常见的缓解办法是给过期时间加上随机偏移。\n\n自测：缓存雪崩和缓存击穿有什么区别？', @now - INTERVAL 48 HOUR FROM DUAL WHERE @seed;

-- AI 阅卷建议示例
INSERT INTO ai_grading (thesis_id, revision, model_name, prompt_name, suggested_score, suggested_comment, status, generate_time) SELECT @t5, 1, '示例·严谨模型', '论文评审标准', 76, '（示例建议）文章紧扣推送设计，匹配、限频和重试三部分层次清楚。建议说明匹配阈值如何确定，并用具体数据替换“明显提高”这类表述。', 0, @now - INTERVAL 8 HOUR FROM DUAL WHERE @seed;
INSERT INTO ai_grading (thesis_id, revision, model_name, prompt_name, suggested_score, suggested_comment, status, final_score, final_comment, audit_note, generate_time, audit_time) SELECT @t1, 1, '示例·严谨模型', '论文评审标准', 88, '（示例建议）结构完整，效果有数据支撑。', 1, 84, '结构完整，问题、措施和效果之间的对应关系清楚，用具体数字说明了改造效果。\n建议补充缓存方案选型时的比较过程，并展开讲一个上线后遇到的具体故障及处理办法。', '建议评语过于笼统，已补充并下调分数。', @now - INTERVAL 140 HOUR, @now - INTERVAL 130 HOUR FROM DUAL WHERE @seed;
INSERT INTO ai_grading (thesis_id, revision, model_name, prompt_name, suggested_score, suggested_comment, status, audit_note, generate_time, audit_time) SELECT @t6, 1, '示例·通用模型', '默认评审标准', 95, '（示例建议）内容全面，没有需要修改的地方。', 2, '评分明显偏高，且没有给出依据。', @now - INTERVAL 24 HOUR, @now - INTERVAL 22 HOUR FROM DUAL WHERE @seed;

COMMIT;


-- 卡片日期、试卷类型、专栏和资源站点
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


-- 训练营标签、两种积分、收藏、每日一练和 Anki 状态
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

-- 示例题知识点。按题目名称更新，重复执行结果不变
UPDATE question SET knowledge_point = '线性结构' WHERE name = '后进先出的线性结构';
UPDATE question SET knowledge_point = '查找' WHERE name = '二分查找的前提';
UPDATE question SET knowledge_point = '树' WHERE name = '二叉树的叶子';
UPDATE question SET knowledge_point = '排序' WHERE name = '稳定的排序算法';
UPDATE question SET knowledge_point = '哈希' WHERE name = '哈希冲突';
UPDATE question SET knowledge_point = '图' WHERE name = '简述广度优先搜索';
UPDATE question SET knowledge_point = '事务' WHERE name = '事务的原子性';
UPDATE question SET knowledge_point = 'SQL' WHERE name = '分组后过滤';
UPDATE question SET knowledge_point = '设计模式' WHERE name = '单例模式';
UPDATE question SET knowledge_point = '索引' WHERE name = '索引的影响';
UPDATE question SET knowledge_point = '软件测试' WHERE name = '白盒测试';
UPDATE question SET knowledge_point = '网络协议' WHERE name = '域名解析';
UPDATE question SET knowledge_point = 'IP 地址' WHERE name = 'IPv4 地址长度';
UPDATE question SET knowledge_point = '子网' WHERE name = '子网可用主机数';
UPDATE question SET knowledge_point = '传输层' WHERE name = 'TCP 的特点';
UPDATE question SET knowledge_point = '应用层' WHERE name = 'HTTPS 默认端口';
UPDATE question SET knowledge_point = '网络层' WHERE name = '路由器的工作层次';
UPDATE question SET knowledge_point = '进程' WHERE name = '进程与线程的区别';
UPDATE question SET knowledge_point = '死锁' WHERE name = '什么是死锁';

-- 阅读页示例：多级标题、音频和配套练习。重复执行结果不变
UPDATE learn_card SET audio_url = '/sample-reader.wav',
  content = '## 数据单位\n\n### 位和字节\n\n- 1 字节 = 8 位\n- n 位无符号数的范围是 0 到 2^n - 1\n\n### 常见换算\n\n1 KB 按 1024 字节计算。\n\n## 小练习\n\n### 进制转换\n\n把 1010 转成十进制：8 + 2 = **10**。'
WHERE title = '二进制与字节';
UPDATE learn_card SET audio_url = '/sample-reader.wav' WHERE title IN ('补码表示法', 'UTF-8 编码', '进程与线程', '时间片轮转调度', '分页存储管理', 'TCP/IP 四层模型', 'TCP 三次握手', 'DNS 解析', '如何使用间隔复习');
UPDATE learn_card SET paper_id = (SELECT id FROM paper WHERE name = '【示例】数据结构小测' AND is_deleted = 0 LIMIT 1)
WHERE title = '二进制与字节';
UPDATE article_detail SET content_md = '![示例讲解](/sample-reader.mp4)\n\n```mindmap\n数据表示\n  二进制\n  补码\n  字符编码\n```\n\n## 二进制\n\n### 位的含义\n\n计算机用 0 和 1 表示信息。\n\n### 字节\n\n8 个二进制位组成 1 个字节。\n\n- 十进制 13 = 二进制 1101\n- 1 个字节能表示 256 种状态\n\n## 补码\n\n### 为什么用补码\n\n负数的补码等于其绝对值的二进制逐位取反再加 1。使用补码后，减法可以用加法电路完成。\n\n## 字符编码\n\n### ASCII\n\nASCII 用 7 位表示 128 个字符。\n\n### UTF-8\n\nUTF-8 是变长编码，兼容 ASCII，常用汉字占 3 个字节。'
WHERE article_id = (SELECT id FROM article WHERE title = '第 1 讲 数据在计算机里怎么存' AND is_deleted = 0 LIMIT 1);

COMMIT;

-- 卡片多篇文章、每天一张、列表封面。重复执行不增加行。
START TRANSACTION;

SET @today = DATE(UTC_TIMESTAMP() + INTERVAL 8 HOUR);
SET @uid = (SELECT id FROM `user` WHERE wx_open_id = 'dev-wx-mock-tester');
SET @bc = (SELECT id FROM bootcamp WHERE title = '【示例】计算机基础 30 天训练营' AND is_deleted = 0 LIMIT 1);
SET @course = (SELECT course_id FROM bootcamp WHERE id = @bc);

INSERT INTO article (user_id, title, picture, summary, status, order_num)
SELECT @uid, '调度前先看就绪队列', '', '先弄清哪些任务已经准备好运行。', 1, 4 FROM DUAL
WHERE @bc IS NOT NULL AND NOT EXISTS (SELECT 1 FROM article WHERE title = '调度前先看就绪队列' AND is_deleted = 0);
SET @extra1 = (SELECT id FROM article WHERE title = '调度前先看就绪队列' AND is_deleted = 0 LIMIT 1);
INSERT INTO article_detail (article_id, content_md, content)
SELECT @extra1, '## 就绪队列\n\n只有进入就绪队列的任务，调度器才会挑选它运行。\n\n## 等待\n\n正在等磁盘或网络的任务不在就绪队列里。', '' FROM DUAL
WHERE @extra1 IS NOT NULL AND NOT EXISTS (SELECT 1 FROM article_detail WHERE article_id = @extra1);

INSERT INTO article (user_id, title, picture, summary, status, order_num)
SELECT @uid, '时间片长短怎么选', '', '时间片太长或太短都会影响体验。', 1, 5 FROM DUAL
WHERE @bc IS NOT NULL AND NOT EXISTS (SELECT 1 FROM article WHERE title = '时间片长短怎么选' AND is_deleted = 0);
SET @extra2 = (SELECT id FROM article WHERE title = '时间片长短怎么选' AND is_deleted = 0 LIMIT 1);
INSERT INTO article_detail (article_id, content_md, content)
SELECT @extra2, '## 太长\n\n时间片太长时，交互任务要等很久才轮到。\n\n## 太短\n\n时间片太短时，切换次数变多，真正用来计算的时间变少。', '' FROM DUAL
WHERE @extra2 IS NOT NULL AND NOT EXISTS (SELECT 1 FROM article_detail WHERE article_id = @extra2);

INSERT INTO course_detail (course_id, article_id, order_num)
SELECT @course, @extra1, 4 FROM DUAL
WHERE @course IS NOT NULL AND @extra1 IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM course_detail WHERE course_id = @course AND article_id = @extra1 AND is_deleted = 0);
INSERT INTO course_detail (course_id, article_id, order_num)
SELECT @course, @extra2, 5 FROM DUAL
WHERE @course IS NOT NULL AND @extra2 IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM course_detail WHERE course_id = @course AND article_id = @extra2 AND is_deleted = 0);

SET @todayCard = (SELECT id FROM learn_card WHERE bootcamp_id = @bc AND title = '时间片轮转调度' AND is_deleted = 0 LIMIT 1);
SET @osArticle = (SELECT id FROM article WHERE title = '第 2 讲 操作系统做了什么' AND is_deleted = 0 LIMIT 1);
INSERT INTO learn_card_article (learn_card_id, article_id, order_num)
SELECT @todayCard, @osArticle, 1 FROM DUAL
WHERE @todayCard IS NOT NULL AND @osArticle IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM learn_card_article WHERE learn_card_id = @todayCard AND article_id = @osArticle);
INSERT INTO learn_card_article (learn_card_id, article_id, order_num)
SELECT @todayCard, @extra1, 2 FROM DUAL
WHERE @todayCard IS NOT NULL AND @extra1 IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM learn_card_article WHERE learn_card_id = @todayCard AND article_id = @extra1);
INSERT INTO learn_card_article (learn_card_id, article_id, order_num)
SELECT @todayCard, @extra2, 3 FROM DUAL
WHERE @todayCard IS NOT NULL AND @extra2 IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM learn_card_article WHERE learn_card_id = @todayCard AND article_id = @extra2);

INSERT INTO learn_card_article (learn_card_id, article_id, order_num)
SELECT c.id, c.article_id, 1
FROM learn_card c
WHERE c.article_id IS NOT NULL AND c.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM learn_card_article a WHERE a.learn_card_id = c.id AND a.article_id = c.article_id);

UPDATE learn_card SET plan_date = @today + INTERVAL -4 DAY WHERE bootcamp_id = @bc AND title = '二进制与字节';
UPDATE learn_card SET plan_date = @today + INTERVAL -3 DAY WHERE bootcamp_id = @bc AND title = '补码表示法';
UPDATE learn_card SET plan_date = @today + INTERVAL -2 DAY WHERE bootcamp_id = @bc AND title = 'UTF-8 编码';
UPDATE learn_card SET plan_date = @today + INTERVAL -1 DAY WHERE bootcamp_id = @bc AND title = '进程与线程';
UPDATE learn_card SET plan_date = @today + INTERVAL 0 DAY WHERE bootcamp_id = @bc AND title = '时间片轮转调度';
UPDATE learn_card SET plan_date = @today + INTERVAL 1 DAY WHERE bootcamp_id = @bc AND title = '分页存储管理';
UPDATE learn_card SET plan_date = @today + INTERVAL 2 DAY WHERE bootcamp_id = @bc AND title = 'TCP/IP 四层模型';
UPDATE learn_card SET plan_date = @today + INTERVAL 3 DAY WHERE bootcamp_id = @bc AND title = 'TCP 三次握手';
UPDATE learn_card SET plan_date = @today + INTERVAL 4 DAY WHERE bootcamp_id = @bc AND title = 'DNS 解析';
UPDATE learn_card SET plan_date = @today + INTERVAL 5 DAY WHERE bootcamp_id = @bc AND title = '如何使用间隔复习';
UPDATE bootcamp SET daily_card_count = 1 WHERE id = @bc;

UPDATE bootcamp SET picture = '/bootcamp-cover-1.png' WHERE title = '【示例】计算机基础 30 天训练营' AND is_deleted = 0;
UPDATE bootcamp SET picture = '/bootcamp-cover-2.png' WHERE title = '【示例】操作系统冲刺营' AND is_deleted = 0;
UPDATE bootcamp SET picture = '/bootcamp-cover-3.png' WHERE title = '【示例】计算机网络通关营' AND is_deleted = 0;

COMMIT;

-- 五个高级资格科目，以及系统架构设计师训练营。今天只放一张可挂多篇文章的假数据卡片。
-- 从明天起按十八天各留一张卡片，正文稍后写入，这里不编文档，也不插入题和 Anki。
START TRANSACTION;

SET @today = DATE(UTC_TIMESTAMP() + INTERVAL 8 HOUR);
SET @uid = (SELECT id FROM `user` WHERE wx_open_id = 'dev-wx-mock-tester');

INSERT INTO paper_cate (name, order_num, exam_date)
SELECT '信息系统项目管理师', 11, NULL FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM paper_cate WHERE name = '信息系统项目管理师' AND is_deleted = 0);
INSERT INTO paper_cate (name, order_num, exam_date)
SELECT '系统分析师', 12, NULL FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM paper_cate WHERE name = '系统分析师' AND is_deleted = 0);
INSERT INTO paper_cate (name, order_num, exam_date)
SELECT '系统架构设计师', 13, NULL FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM paper_cate WHERE name = '系统架构设计师' AND is_deleted = 0);
INSERT INTO paper_cate (name, order_num, exam_date)
SELECT '网络规划设计师', 14, NULL FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM paper_cate WHERE name = '网络规划设计师' AND is_deleted = 0);
INSERT INTO paper_cate (name, order_num, exam_date)
SELECT '系统规划与管理师', 15, NULL FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM paper_cate WHERE name = '系统规划与管理师' AND is_deleted = 0);

INSERT INTO course (user_id, title, picture, summary, status, order_num)
SELECT @uid, '系统架构设计师讲义', '/bootcamp-cover-1.png', '今天的结构示例，正文稍后补充。', 1, 0 FROM DUAL
WHERE @uid IS NOT NULL AND NOT EXISTS (SELECT 1 FROM course WHERE title = '系统架构设计师讲义' AND is_deleted = 0);
SET @archCourse = (SELECT id FROM course WHERE title = '系统架构设计师讲义' AND is_deleted = 0 LIMIT 1);

INSERT INTO bootcamp (title, summary, picture, exam_tag, subject_tag, camp_type, start_date, end_date, anki_vip_only, course_id, exam_name, exam_date, daily_card_count, status, order_num)
SELECT '系统架构设计师', '系统架构设计师训练营入口。今天先放一张结构示例卡片，其后十八天的文档正文稍后写入。',
       '/bootcamp-cover-1.png', '', '系统架构设计师', '必过营', @today, @today + INTERVAL 18 DAY, 0, @archCourse, '', NULL, 1, 1, 0
FROM DUAL WHERE @archCourse IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM bootcamp WHERE title = '系统架构设计师' AND is_deleted = 0);
SET @archBc = (SELECT id FROM bootcamp WHERE title = '系统架构设计师' AND is_deleted = 0 LIMIT 1);
UPDATE bootcamp SET subject_tag = '系统架构设计师', course_id = @archCourse, picture = '/bootcamp-cover-1.png',
       start_date = @today, end_date = @today + INTERVAL 18 DAY, daily_card_count = 1, status = 1, order_num = 0
WHERE id = @archBc;

INSERT INTO article (user_id, title, picture, summary, status, order_num, exam_subject)
SELECT @uid, '今日结构文章一', '', '今天学习卡片的第一篇结构示例。', 1, 1, '系统架构设计师' FROM DUAL
WHERE @uid IS NOT NULL AND NOT EXISTS (SELECT 1 FROM article WHERE title = '今日结构文章一' AND is_deleted = 0);
INSERT INTO article (user_id, title, picture, summary, status, order_num, exam_subject)
SELECT @uid, '今日结构文章二', '', '今天学习卡片的第二篇结构示例。', 1, 2, '系统架构设计师' FROM DUAL
WHERE @uid IS NOT NULL AND NOT EXISTS (SELECT 1 FROM article WHERE title = '今日结构文章二' AND is_deleted = 0);
SET @archA1 = (SELECT id FROM article WHERE title = '今日结构文章一' AND is_deleted = 0 LIMIT 1);
SET @archA2 = (SELECT id FROM article WHERE title = '今日结构文章二' AND is_deleted = 0 LIMIT 1);
UPDATE article SET exam_subject = '系统架构设计师' WHERE id IN (@archA1, @archA2);
INSERT INTO article_detail (article_id, content_md, content)
SELECT @archA1, '## 结构示例\n\n这篇是今天学习卡片的第一篇占位文章，正文稍后补充。', '' FROM DUAL
WHERE @archA1 IS NOT NULL AND NOT EXISTS (SELECT 1 FROM article_detail WHERE article_id = @archA1);
INSERT INTO article_detail (article_id, content_md, content)
SELECT @archA2, '## 结构示例\n\n这篇是今天学习卡片的第二篇占位文章，正文稍后补充。', '' FROM DUAL
WHERE @archA2 IS NOT NULL AND NOT EXISTS (SELECT 1 FROM article_detail WHERE article_id = @archA2);
INSERT INTO course_detail (course_id, article_id, order_num)
SELECT @archCourse, @archA1, 1 FROM DUAL
WHERE @archCourse IS NOT NULL AND @archA1 IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM course_detail WHERE course_id = @archCourse AND article_id = @archA1 AND is_deleted = 0);
INSERT INTO course_detail (course_id, article_id, order_num)
SELECT @archCourse, @archA2, 2 FROM DUAL
WHERE @archCourse IS NOT NULL AND @archA2 IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM course_detail WHERE course_id = @archCourse AND article_id = @archA2 AND is_deleted = 0);

INSERT INTO learn_card (bootcamp_id, article_id, title, summary, content, category, plan_date, est_minutes, status, order_num)
SELECT @archBc, @archA1, '今日学习卡片', '今天的结构示例，可切换两篇文章。', '## 今日学习卡片\n\n这张卡片用于核对多文章结构，正文稍后补充。',
       '系统架构设计师', @today, 20, 1, 1
FROM DUAL WHERE @archBc IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM learn_card WHERE bootcamp_id = @archBc AND title = '今日学习卡片' AND is_deleted = 0);
SET @archToday = (SELECT id FROM learn_card WHERE bootcamp_id = @archBc AND title = '今日学习卡片' AND is_deleted = 0 LIMIT 1);
UPDATE learn_card SET article_id = @archA1, plan_date = @today, status = 1, category = '系统架构设计师'
WHERE id = @archToday;
INSERT INTO learn_card_article (learn_card_id, article_id, order_num)
SELECT @archToday, @archA1, 1 FROM DUAL
WHERE @archToday IS NOT NULL AND @archA1 IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM learn_card_article WHERE learn_card_id = @archToday AND article_id = @archA1);
INSERT INTO learn_card_article (learn_card_id, article_id, order_num)
SELECT @archToday, @archA2, 2 FROM DUAL
WHERE @archToday IS NOT NULL AND @archA2 IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM learn_card_article WHERE learn_card_id = @archToday AND article_id = @archA2);

INSERT INTO learn_card (bootcamp_id, title, summary, content, category, plan_date, est_minutes, status, order_num)
SELECT @archBc, CONCAT('架构学习卡片 ', LPAD(n.n, 2, '0')), '文档正文稍后写入。', '正文稍后写入。',
       '系统架构设计师', @today + INTERVAL n.n DAY, 20, 1, n.n + 1
FROM (
  SELECT 1 n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6
  UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9 UNION ALL SELECT 10 UNION ALL SELECT 11 UNION ALL SELECT 12
  UNION ALL SELECT 13 UNION ALL SELECT 14 UNION ALL SELECT 15 UNION ALL SELECT 16 UNION ALL SELECT 17 UNION ALL SELECT 18
) n
WHERE @archBc IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM learn_card c
    WHERE c.bootcamp_id = @archBc AND c.title = CONCAT('架构学习卡片 ', LPAD(n.n, 2, '0')) AND c.is_deleted = 0
  );
UPDATE learn_card c
JOIN (
  SELECT 1 n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6
  UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9 UNION ALL SELECT 10 UNION ALL SELECT 11 UNION ALL SELECT 12
  UNION ALL SELECT 13 UNION ALL SELECT 14 UNION ALL SELECT 15 UNION ALL SELECT 16 UNION ALL SELECT 17 UNION ALL SELECT 18
) n ON c.bootcamp_id = @archBc AND c.title = CONCAT('架构学习卡片 ', LPAD(n.n, 2, '0')) AND c.is_deleted = 0
SET c.plan_date = @today + INTERVAL n.n DAY, c.status = 1, c.article_id = NULL;

COMMIT;
