-- 本地测试数据。可重复执行，重复执行不会增加行。
-- 先执行 upgrade/init.sql。不要在生产库执行。
-- 用法：
--   mysql -uroot -p --default-character-set=utf8mb4 fangcai_blog < upgrade/seed.sql
-- 测试账号 tester、peer 通过本地微信登录测试进入，没有可用密码。
-- 正式训练营绑定（可重复执行，缺的补上，不插入重复行）：
--   tester（登录标识 tester，账号 dev-wx-mock-tester）绑定：信息系统项目管理师、系统分析师
--   peer（登录标识 peer，账号 dev-wx-mock-peer）不绑定正式训练营，便于核对未开通状态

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
SET @seed = (SELECT COUNT(*) = 0 FROM paper_cate WHERE name = '示例·软件设计师');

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
-- 从 2026-12-31 起按十八份课件一天一张卡片，写入完整正文，并写入练习题和 Anki。今天的卡片仍是假数据。
START TRANSACTION;

SET @today = DATE(UTC_TIMESTAMP() + INTERVAL 8 HOUR);
SET @uid = (SELECT id FROM `user` WHERE wx_open_id = 'dev-wx-mock-tester');

-- 五个正式科目的考试日期。2027-05-23 在 2026-12-31 距今 143 天，真题页显示「距离考试仅 N 天」。
-- 已有行只在考试日期为空时补上，后台改过的日期不覆盖。重复执行不增加行。
INSERT INTO paper_cate (name, order_num, exam_date)
SELECT '信息系统项目管理师', 11, '2027-05-23' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM paper_cate WHERE name = '信息系统项目管理师' AND is_deleted = 0);
INSERT INTO paper_cate (name, order_num, exam_date)
SELECT '系统分析师', 12, '2027-05-23' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM paper_cate WHERE name = '系统分析师' AND is_deleted = 0);
INSERT INTO paper_cate (name, order_num, exam_date)
SELECT '系统架构设计师', 13, '2027-05-23' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM paper_cate WHERE name = '系统架构设计师' AND is_deleted = 0);
INSERT INTO paper_cate (name, order_num, exam_date)
SELECT '网络规划设计师', 14, '2027-05-23' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM paper_cate WHERE name = '网络规划设计师' AND is_deleted = 0);
INSERT INTO paper_cate (name, order_num, exam_date)
SELECT '系统规划与管理师', 15, '2027-05-23' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM paper_cate WHERE name = '系统规划与管理师' AND is_deleted = 0);
UPDATE paper_cate SET exam_date = '2027-05-23'
WHERE name IN (
  '信息系统项目管理师',
  '系统分析师',
  '系统架构设计师',
  '网络规划设计师',
  '系统规划与管理师'
) AND is_deleted = 0 AND exam_date IS NULL;

INSERT INTO course (user_id, title, picture, summary, status, order_num)
SELECT @uid, '系统架构设计师讲义', '/bootcamp-cover-1.png', '今天的结构示例，正文稍后补充。', 1, 0 FROM DUAL
WHERE @uid IS NOT NULL AND NOT EXISTS (SELECT 1 FROM course WHERE title = '系统架构设计师讲义' AND is_deleted = 0);
SET @archCourse = (SELECT id FROM course WHERE title = '系统架构设计师讲义' AND is_deleted = 0 LIMIT 1);

INSERT INTO bootcamp (title, summary, picture, exam_tag, subject_tag, camp_type, start_date, end_date, anki_vip_only, course_id, exam_name, exam_date, daily_card_count, status, order_num)
SELECT '系统架构设计师', '系统架构设计师训练营入口。今天是结构示例卡片，其后十八天各对应一份课件正文。',
       '/bootcamp-cover-architect.jpg', '', '系统架构设计师', '必过营', @today, @today + INTERVAL 18 DAY, 0, @archCourse, '', NULL, 1, 1, 0
FROM DUAL WHERE @archCourse IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM bootcamp WHERE title = '系统架构设计师' AND is_deleted = 0);
SET @archBc = (SELECT id FROM bootcamp WHERE title = '系统架构设计师' AND is_deleted = 0 LIMIT 1);
UPDATE bootcamp SET subject_tag = '系统架构设计师', course_id = @archCourse, picture = '/bootcamp-cover-architect.jpg',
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
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archToday, '一张学习卡片可以挂几篇文章？', '可以挂多篇。左侧知识详解列出这些文章，点一篇后中间显示该篇。', '系统架构设计师', 1
FROM DUAL
WHERE @archBc IS NOT NULL AND @archToday IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archToday AND a.is_deleted = 0);
UPDATE anki_card SET front = '一张学习卡片可以挂几篇文章？',
       back = '可以挂多篇。左侧知识详解列出这些文章，点一篇后中间显示该篇。',
       exam_subject = '系统架构设计师'
WHERE learn_card_id = @archToday AND is_deleted = 0;

-- 2026-12-31 至 2027-01-17：按 01 到 18 一天一张卡片，写入对应课件的完整正文。
-- 练习题和 Anki 分类都是系统架构设计师。重复执行按名称和日期更新，不增加重复行。
-- 今天 2026-12-30 的假数据卡片不使用这十八份文档。

-- 01 计算机硬件
UPDATE learn_card SET title = '计算机硬件', summary = '计算机硬件', content = '## 第 1 页

计算机硬件历年真题考情：本章节19一21年没考过，但在22年真题考过磁盘调度，根据趋势，以后考的概率很小。第二版更新：第二版教材改版后在2．2增加了这块内容，但是内容很少很少，只有基础的硬件组成介绍，因此我们根据历年真题考察情况做了调整。相比较原来视频，删除了不考的编码、海明码等内容，同时将可靠性独立到可靠性章节。学员看到课件编号不连续无需疑问，是有删减的，按我们最新视频学习即可。计算机硬件组成校验码指令系统存储系统输入/输出技术总线结构1计算机硬件组成0计算机的基本硬件系统由运算器、控制器、存储器、输入设备和输出设备5大部件组成。0运算器、控制器等部件被集成在一起统称为中央处理单元(CentralProcessingUnit，CPU)。CPU是硬件系统的核心，用于数据的加工处理，能完成各种算术、逻辑运算及控制功能。0存储器是计算机系统中的记忆设备，分为内部存储器和外部存储器。前者速度高、容量小，一般用于临时存放程序、数据及中间结果。而后者容量大、速度慢，可以长期保存程序和数据。令输入设备和输出设备合称为外部设备（简称外设），输入设备用于输入原始数据及各种命令，而输出设备则用于输出计算机运行的结果。

## 第 2 页

中央处理单元+CPU的功能．（1）程序控制。CPU通过执行指令来控制程序的执行顺序，这是CPU的重要功能。（2）操作控制。一条指令功能的实现需要若干操作信号配合来完成，CPU产生每条指令的操作信号并将操作信号送往对应的部件，控制相应的部件按指令的功能要求进行操作。（3）时间控制。CPU对各种操作进行时间上的控制，即指令执行过程中操作信号的出现时间、持续时间及出现的时间顺序都需要进行严格控制。（4）数据处理。CPU通过对数据进行算术运算及逻辑运算等方式进行加工处理，数据加工处理的结果被人们所利用。所以，对数据的加工处理也是CPU最根本的任务。此外，CPU还需要对系统内部和外部的中断（异常）做出响应，进行相应的处理。中央处理单元令CPIJ的组成：CPIJ主要由运算器、控制器、寄存器组和内部总线等部件组成0运算器：由算术逻辑单元ALU（实现对数据的算术和逻辑运算）、累加寄存器AC（运算结果或源操作数的存放区）、数据缓冲寄存器DR（暂时存放内存的指令或数据）、和状态条件寄存器psw（保存指令运行结果的条件码内容，如溢出标志等）组成。执行所有的算术运算，如加减乘除等；执行所有的逻辑运算并进行逻辑测试，如与、或、非、比较等。0控制器．由指令寄存器》R（暂存CPU执行指令）程序计数器pc（存放指令执指令译码器旧行地址）地址寄存器AR（保存当前CPU所访问的内存地址）（分析指令操作码）等组成。控制整个CPIJ的工作，最为重要。令cpu亻衣据指令周期的不同阶段来区分二进制的指令和数据，因为在指令周期的不同阶段，指令会命令CPU分别去取指令或者数据。

## 第 3 页

考试真题CPU执行算术运算或者逻辑运算时，常将源操作数和结果暂存在0中。A．程序计数器(PC)c．指令寄存器(IR) 〖 答案 〗 BB，累加器(AC)D，地址寄存器(AR)执行CPIJ指令时，在一个指令周期的过程中，首先需从内存读取要执行的指令，此时先要将指令的地址即（）的内容送到地址总线上。A．指令寄存器()R）c．程序计数器(PC)答案：c4B．通用寄存器(GR)D．状态寄存器(PSW)校验码0码距：就单个编码A：00而言，其码距为1，因为其只需要改变一位就变成另一个编码。在两个编码中，从A码到B码转换所需要改变的位数称为码距，如A：00要转换为B：11，码距为2。一般来说，码距越大，越利于纠错和检错。0奇偶校验码：在编码中增加1位校验位来使编码中1的个数为奇数（奇校验）或者偶数（偶校验），从而使码距变为2。例如：奇校验：编码中，含有奇数个1，发送给接收方，接收方收到后，会计算收到的编码有多少个1，如果是奇数个，则无误，是偶数个，则有误。偶校验同理，只是编码中有偶数个1，由上述，奇偶校验只能检1位错，并且无法纠错。

## 第 4 页

校验码只能检错，不能纠错。使用CRC编码，需要先约定一个生成多项式G冈。+CRC生成多项式的最高位和最低位必须是1。假设原始信息有m位，则对应多项式M(x)。生成校验码思想就是在原始信息位后追加若干校验位，使得追加的信息能被G冈整除。接收方接收到带校验位的信息，然后用G冈整除。余数为0，则没有错误；反之则发生错误例：假设原始信息串为10110，CRC的生成多项式为G冈： × ^ 4+ × +1，求校验码。在原始信息位后面添0，假设生成多项式的阶为r，则在原始信息位后添加r，本题中，G冈阶为4，则在原始信息串后加4个0，得到的新串为101100000，作为被除数。（2）由多项式得到除数，多项中x的幂指数存在的位置1，不存在的位置0题中，x的幂指数为0，1，4的变量都存在，而幂指数为2，3的不存在，因此得到串10011。（3）生成CRC校验码将前两步得出的被除数和除数进行模2除法运算（即不进位也不借位的除法运算）。除法过程如下图所示。校验码100H10H000001001110100100H111001001111110得到余数1111。冫主忌余数不足r，则余数左边用若干个0补齐。如求得余数为11，r=4，则补两个0得到0011。（4）生成最终发送信息串，将余数添加到原始信息后。上例中，原始信息为10110，添加余数1111后，结果为101101111。发送方将此数据发送给接收方。（5）接收方进行校验接收方的校验过程与生成过程类似，接收方接收了带校验和的帧后，用多项式G冈来除余数为0，则表示信息无错；否则要求发送方进行重传。收发信息双方需使用相同的生成多项式。冫主忌

## 第 5 页

考试真题循环冗余校验码(cyclicRedundancyCheck，CRC）是数据通信领域中最常用的一种差错校验码，该校验方法中，使用多项式除法（模2除法）运算后的余数为校验字段。若数据信息为n位，则将其左移k位后，被长度为k+1位的生成多项式相除，所得的k位余数即构成k个校验位，构成n+k位编码。若数据信息为1100，生成多项式为 × 3+ × +1（即1011），则CRC编码是（）A，1100010B，1011010C，1100011D，1011110循环校验码的编码流程为：1、在原始信息位后加k个000，即1100000。2、将1100000与生成多项式1011做模2除法，得到余数为010。3、将原始信息位与余数连接起来得到：1100010。答案：A2指令系统0计算机指令的组成：一条指令由操作码和操作数两部分组成，操作码决定要完成的操作，操作数指参加运算的数据及其所在的单元地址在计算机中，操作要求和操作数地址都由二进制数码表示，分别称作操作码和地址码，整条指令以二进制编码的形式存放在存储器中。令计算机指令执行过程：取指令一一分析指令一一执行指令三个步骤，首先将程序计数器pc中的指令地址取出，送入地址总线，CPU依据指令地址去内存中取出指令内容存入指令寄存器騰而后由指令译码器进行分析，分析指令操作码；最后执行指令，取出指令执行所需的源操作数。

## 第 6 页

22指令系统令指令寻址方式顺序寻址方式：当执行一段程序时，是一条指令接着一条指令地顺序执行。跳跃寻址方式：指下一条指令的地址码不是由程序计数器给出，而是由本条指令直接给出。程序跳跃后，按新的指令地址开始顺序执行。因此，程序计数器的内容也必须相应改变，以便及时跟踪新的指令地址。令指令操作数的寻址方式立即寻址方式指令的地址码字段指出的不是地址，而是操作数本身。直接寻址方式：在指令的地址字段中直接指出操作数在主存中的地址。间接寻址方式指令地址码字段所指向的存储单元中存储的是操作数的地址。寄存器寻址方式：指令中的地址码是寄存器的编号。基址寻址方式：将基址寄存器的内容加上指令中的形式地址而形成操作数的有效地址，其优点是可以扩大寻址能力。变址寻址方式：变址寻址方式计算有效地址的方法与基址寻址方式很相似，它是将变址寄存器的内容加上指令中的形式地址而形成操作数的有效地址。指令系统曰复杂指令系统，兼容性强，指令繁多、长度可变，由微程序实现，CISC疋精简指令系统，指令少，使用频率接近，主要亻衣靠硬件实现（通用寄存器、RISC是硬布线逻辑控制）。具体区别如下：指令系统类型寻址方式数量多，使用频率差别大（复杂）支持多种可变长格式数量少，使用频率接近，定长格式，大部分为单周RI,W（精简）期指令，操作寄存器，只有Load/Store}k作内存实現方式微程序控制技术（微码）研制周期长增加了通用寄存器；优化编译，有支持方式少硬布线逻辑控制为主效支持高级语适合采用流水线

## 第 7 页

2．指令系统取指 _ 匦00a0到00到0000a0到000到0到0@到00执行未使用流水线执行指令情况分析2执行0a0000000到0@000000到00@0000到执行使用流水线执行指令情况指令系统令指令流水线原理：将指令分成不同段，每段由不同的部分去处理，因此可以产生叠加的效果，所有的部件去处理指令的不同段0R | sc中的流水线技术：（1）超流水线(superPipeLine)技术。它通过细化流水、增加级数和提高主频，使得在每个机器周期内能完成一个甚至两个浮点操作。其实质是以时间换取空间。（2）超标量(superscalar)技术。它通过内装多条流水线来同时执行多个处理，其时钟频率虽然与一般流水接近，却有更小的cp | 。其实质是以空间换取时间（3）超长指令字(veryLonglnstructionword，VLIW)技术VLIW和超标量都是20世纪80年代出现的概念，其共同点是要同时执行多条指令，其不同在于超标量依靠硬件来实现并行处理的调度，VLIW则充分发挥软件的作用，而使硬件简化，性能提咼。0流水线时间计算流水线周期：指令分成不同执行段，其中执行时间最长的段为流水线周期。流水线执行时间．1条指令总执行时间+（总指令条数一1）*流水线周期。流水线吞吐率计算：吞吐率即单位时间内执行的指令条数。公式：指令条数/流水线执行时间。流水线的加速比计算：加速比即使用流水线后的效率提升度，即比不使用流水线快了多少倍，越高表明流水线效率越高，公式：不使用流水线执行时间/使用流水线执行时间。

## 第 8 页

考试真题流水线的吞吐率是指流水线在单位时间里所完成的任务数或输出的结果数。设某流水线有5段，有1段的时间为2ns，另外4段的每段时间为lns，利用此流水线完成100个任务的吞吐率约为（）A．500 × 10 ^ 6B．490 × 10 ^ 6C．250 × 10 ^ 6D．167 × 10 ^ 6解析：流水线执行100个任务所需要的时间为：（2+1+1+1+1）+（100一1）*2=204nS。所以每秒吞吐率为：（100/204）*10 ^ 9=490*10 ^ 6。注意：1秒=10 ^ 9纳秒。答案：B．假设磁盘块与缓冲区大小相同，每个盘块读入缓冲区的时间为15us，由缓冲区送至用户区的时间是5us，在用户区内系统对每块数据的处理时间为lus，若用户需要将大小为10个磁盘块的Docl文件逐块从磁盘读入缓冲区，并送至用户区进行处理，那么采用单缓冲区需要花费的时间为（）us；采用双缓冲区需要花费的时间为（）usoA，150A，150答案：DC单缓冲区：双缓冲区：B．151B．151C．156C．156D，201D，201前两段要合并，是两段流水线，21+20*（10一1）=201标准三段流水线，21+15*（10一1）=156考试真题流水线技术是通过并行硬件来提高系统性能的常用方法。对于一个k段流水线，假设其各段的执行时间均相等（设为t），输入到流水线中的任务是连续的理想情况下，完成n个连续任务需要的总时间为（）。若某流水线浮点加法运算器分为5段，所需要的时间分别是6ns、7ns、8ns、9ns和6ns，则其最大加速比为（）A.nkt答案：BAB.(k+n-1)tc.(n-k)ktC.6D.(k+n+1)tD.7解析：当流水线各段执行时间相等时，公式化简后，完成n个连续任务需要的总时间为（k+n．1）*t。加速比定义为顺序执行时间与流水线执行时间的比值，根据题干假设，假设一共有n条指令，则顺序执行时间为（6+7+8+9+6）*n：36n，该流水线周期为最长的9ns，则在流水线中的执行时间为36+9*（n一1）=9n+27，因此加速比为36n/（9n+27），题目问的是最大加速比，由这个公式可以知道，当n越大时，该公式值越大，因此最大的时候就是n趋向于无穷大的时候，此时可忽略分母的27，也就是36n/9n：4，

## 第 9 页

3CPU内部通用寄存器Cache主存储器联机磁盘存储器脱机光盘、磁盘存储器3存储系统0计算机采用分级存储体系的主要目的是为了解决存储容量、成本和速度之间的矛盾问题。0两级存储：cache-主存、主存一辅存（虚拟存储体系）。0局部性原理．总的来说，在CPU运行时，所访问的数据会趋向于一个较小的局部空间地址内，包括下面两个方面：时间局部性原理：如果一个数据项正在被访问，那么在近期它很可能会被再次访问，即在相邻的时间里会访问同一个数据项空间局部性原理：在最近的将来会用到的数据的地址和现在正在访问的数据地址很可能是相近的，即相邻的空间地址会被连续访问存储系统0高速缓存cache用来存储当前最活跃的程序数据，直接与CPU交互位于CPU和主存之间，容量小，速度为内存的5一10倍，由半导体材料构成。其内容是主存内存的副本拷贝，对于程序员来说是透明的。0cache由控制部分和存储器组成，存储器存储数据，控制部分判断CPU要访问的数据是否在cache中，在则命中，不在则依据一定的算法从主存中替换。0地址映射：在CPU工作时，送出的是主存单元的地址，而应从cache存储器中读/写信息。这就需要将主存地址转换为cache存储器地址，这种地址的转换称为地址映像，由硬件自动完成映射，分为下列三种方法：

## 第 10 页

存储系统3令直接映像：将cache存储器等分成块，主存也等分成块并编号。主存中的块与cache中的块的对应关系是固定的，也即二者块号相同才能命中地址变换简单但不灵活，容易造成资源浪费。（如图所示）3．存储系统主存块号主存块号主存块号主存块号第0块第1块第2块第”块主存区号主存区号主存区号主存区号第0块第7块第8块第16块第lk块第nk块第0块第1块第2块第”块第0块第0区第“块第0块第1区第”块第0块第M区第”块令全相联映像：同样都等分成块并编号。主存中任意一块都与cache中任意一块对应。因此可以随意调入cache任意位置，但地址变换复杂，速度较慢。因为主存可以随意调入cache任意块，只有当cache满了才会发生块冲突，疋取不容易发生块冲突的映像方式令组组相连映像：前面两种方式的结合，将cache存储器先分块再分组，主存也同样先分块再分组，组间采用直接映像，即主存中组号与cache中组号相同的组才能命中，但是组内全相联映像，也即组号相同的两个组内的所有块可以任意调换

## 第 11 页

33存储系统令替换算法的目标就是使cache获得尽可能高的命中率。常用算法有如下几种。随机替换算法。就是用随机数发生器产生一个要替换的块号，将该块替换出去。（2）先进先出算法。就是将最先进入cache的信息块替换出去。（3）近期最少使用算法。这种方法是将近期最少使用的cache中的信息块替换出去。（4）优化替换算法。这种方法必须先执行一次程序，统计cache的替换情况。有了这样的先验信息，在第二次执行该程序时便可以用最有效的方式来替换。存储系统令命中率及平均时间cache有一个命中率的概念，即当CPU所访问的数据在cache中时，命中，直接从cache中读取数据，设读取一次cache时间为lns，若CPU访问的数据不在cache中，则需要从内存中读取，设读取一次内存的时间为1000nS，若在CPU多次读取数据过程中，有90％命中cache，则读取一次的平均时间为（90％*1+10％*1000）ns命中率H1容量s

## 第 12 页

考试真题按照cache地址映像的块冲突概率，从高到低排列的是（）。A，全相联映像分直接映像组相联映像B，直接映像组相联映像全相联映像c．组相联映像今全相联映像直接映像D．直接映像全相联映像兮组相联映像答案：B以下关于cache与主存间地址映射的叙述中，正确的是（）。A操作系统负责管理cache与主存之间的地址映射B程序员需要通过编程来处理cache与主存之间的地址映射c应用软件对cache与主存之间的地址映射进行调度D: 由硬件自动完成cache与主存之间的地址映射答案：D3存储系统0磁盘结构和参数磁盘有正反两个盘面，每个盘面有多个同心圆，每个同心圆是一个磁道，每个同心圆又被划分为多个扇区，数据就被存放在一个个扇区中磁头首先要寻找到对应的磁道，然后等待磁盘进行周期旋转，旋转到指定的扇区，才能读取到对应的数据，因此，会产生寻道时间和等待时间。公式为：存取时间：寻道时间+等待时间（平均定位时间+转动延迟）。寻道时间是指磁头移动到磁道所需的时间，等待时间为等待读写的扇区转到磁头下方所用的时间

## 第 13 页

外或者从外向里。考试真题3令磁盘调度算法之前已经说过，磁盘数据的读取时间分为寻道时间+旋转时间，也即先找到对应的磁道，而后再旋转到对应的扇区才能读取数据，其中寻道时间耗时最长要重点调度，有如下调度算法：先来先服务FCFS：根据进程请求访问磁盘的先后顺序进行调度。最短寻道时间优先SSTF：请求访问的磁道与当前磁道最近的进程优先调度，使得每次的寻道时间最短。会产生“饥饿”现象，即远处进程可能永远无法访问。扫描算法SCA № 又称“电梯算法”，磁头在磁盘上双向移动，其会选择离磁头当前所在磁道最近的请求访问的磁道，并且与磁头移动方向一致，磁头永远都是从里向外或者从外向里一直移动完才掉头，与电梯类似。单向扫描调度算法CSCAN：与SCAN不同的是，其只做单向移动，即只能从里向R10R5存储系统假设某磁盘的每个磁道划分成11个物理块，每块存放1个逻辑记录。逻辑记录R0，R9，R10存放在同一个磁道上，记录的存放顺序如下表所示：RI，物理块2110逻辑讠己录@ R0eR1eR2“R3eR4R5eR6R7R8vR90R10。如果磁盘的旋转周期为33ms，磁头当前处在R0的开始处。若系统使用单缓冲区顺序处理这些记录，每个记录处理时间为3ms，则处理这11个记录的最长时间为（）．若对信息存储进行优化分布后，处理11个记录的最少时间为（）。A.33msB.336msA.33msB.66ms答案：CB第二种情况优化如下：物理块逻辑记录，，C.366msC.86msD.376msD.93ms1011ROR6RIR7R26R8eR3R9• R4

## 第 14 页

考试真题在磁盘调度管理中，应先进行移臂调度，再进行旋转调度。假设磁盘移动臂位于21号柱面上，进程的请求序列如下表所示。如果采用最短移臂调度算法，那么系统的响应序列应为0。请求序列柱面号答案：D400060172323321717磁头号869108371010扇区号9365410948输入输出技术0计算机系统中存在多种内存与接囗地址的编址方法常见的是下面两种：1）内存与接口地址独立编址方法内存地址和接口地址是完全独立的两个地址空间访问数据时所使用的指令也完全不同，用于接口的指令只用于接口的读/写，其余的指令全都是用于内存的。因此，在编程序或读程序时很易使用和辨认。这种编址方法的缺点是用于接口的指令太少、功能太弱2）内存与接口地址统一编址方法内存地址和接口地址统一在一个公共的地址空间里即内存单元和接口共用地址空间。优点是原则上用于内存的指令全都可以用于接口，这就大大地增强了对接口的操作功能，而且在指令上也不再区分内存或接口指令。该编址方法的缺点就在于整个地址空间被分成两部分其中一部分分配给接口使用，剩余的为内存所用，这经常会导致内存地址不连续。

## 第 15 页

45输入输出技术计算机和外设间的数据交互方式：令程序控制（查询）方式．CPIJ主动查询外设是否完成数据传输，效率极低。令程序中断方式：外设完成数据传输后，向cpu发送中断，等待cpu处理数据，效率相对较高。中断响应时间指的是从发出中断请求到开始进入中断处理程序；中断处理时间指的是从中断处理开始到中断处理结束。中断向量提供中断服务程序的入口地址。多级中断嵌套，使用堆栈来保护断点和现场。0DMA方式（直接主存存取）：CPIJ只需完成必要的初始化等操作，数据传输的整个过程都由DMA控制器来完成在主存和外设之间建立直接的数据通路效率很高。0在一个总线周期结束后，CPU会响应DMA请求开始读取数据，CPU响应程序中断方式请求是在一条指令执行结束时总线结构是指计算机设备和设备之间传输信息的公共数据通道。总线是0总线(Bus)连接计算机硬件系统内多种设备的通信线路，它的一个重要特征是由总线上的所有设备共享，因此可以将计算机系统内的多种设备连接到总线上。0从广义上讲，任何连接两个以上电子元器件的导线都可以称为总线，通常分为以下三类：内部总线：内部芯片级别的总线，芯片与处理器之间通信的总线。系统总线：是板级总线，用于计算机内各部分之间的连接，具体分为数据总线（并行数据传输位数）、地址总线（系统可管理的内存空间的大小）、控制总线（传送控制命令）。代表的有 | SA总线、日SA总线、PCI总线。外部总线：设备一级的总线，微机和外部设备的总线。代表的有RS232（串行总线）、SCSI（并行总线）、USB（通用串行总线，即插即用，支持热插拔）。

## 第 16 页

A．中断c．无条件传送答案：D考试真题计算机系统中常用的输入/输出控制方式有无条件传送、中断、程序查询和DMA方式等。当采用（）方式时，不需要CPU执行程序指令来传送数据。B．程序查询D.DMA以下关于总线的说法中，正确的是（）。A．串行总线适合近距离高速数据传输，但线间串扰会导致速率受限B．并行总线适合长距离数据传输，易提高通信时钟频率来实现高速数据传输c．单总线结构在一个总线上适应不同种类的设备，设计复杂导致性能降低D．半双工总线只能在一个方向上传输信息答案：c',
       category = '系统架构设计师', plan_date = @today + INTERVAL 1 DAY, status = 1, article_id = NULL
WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '架构学习卡片 01' OR title = '计算机硬件' OR plan_date = @today + INTERVAL 1 DAY);
INSERT INTO learn_card (bootcamp_id, title, summary, content, category, plan_date, est_minutes, status, order_num)
SELECT @archBc, '计算机硬件', '计算机硬件', '## 第 1 页

计算机硬件历年真题考情：本章节19一21年没考过，但在22年真题考过磁盘调度，根据趋势，以后考的概率很小。第二版更新：第二版教材改版后在2．2增加了这块内容，但是内容很少很少，只有基础的硬件组成介绍，因此我们根据历年真题考察情况做了调整。相比较原来视频，删除了不考的编码、海明码等内容，同时将可靠性独立到可靠性章节。学员看到课件编号不连续无需疑问，是有删减的，按我们最新视频学习即可。计算机硬件组成校验码指令系统存储系统输入/输出技术总线结构1计算机硬件组成0计算机的基本硬件系统由运算器、控制器、存储器、输入设备和输出设备5大部件组成。0运算器、控制器等部件被集成在一起统称为中央处理单元(CentralProcessingUnit，CPU)。CPU是硬件系统的核心，用于数据的加工处理，能完成各种算术、逻辑运算及控制功能。0存储器是计算机系统中的记忆设备，分为内部存储器和外部存储器。前者速度高、容量小，一般用于临时存放程序、数据及中间结果。而后者容量大、速度慢，可以长期保存程序和数据。令输入设备和输出设备合称为外部设备（简称外设），输入设备用于输入原始数据及各种命令，而输出设备则用于输出计算机运行的结果。

## 第 2 页

中央处理单元+CPU的功能．（1）程序控制。CPU通过执行指令来控制程序的执行顺序，这是CPU的重要功能。（2）操作控制。一条指令功能的实现需要若干操作信号配合来完成，CPU产生每条指令的操作信号并将操作信号送往对应的部件，控制相应的部件按指令的功能要求进行操作。（3）时间控制。CPU对各种操作进行时间上的控制，即指令执行过程中操作信号的出现时间、持续时间及出现的时间顺序都需要进行严格控制。（4）数据处理。CPU通过对数据进行算术运算及逻辑运算等方式进行加工处理，数据加工处理的结果被人们所利用。所以，对数据的加工处理也是CPU最根本的任务。此外，CPU还需要对系统内部和外部的中断（异常）做出响应，进行相应的处理。中央处理单元令CPIJ的组成：CPIJ主要由运算器、控制器、寄存器组和内部总线等部件组成0运算器：由算术逻辑单元ALU（实现对数据的算术和逻辑运算）、累加寄存器AC（运算结果或源操作数的存放区）、数据缓冲寄存器DR（暂时存放内存的指令或数据）、和状态条件寄存器psw（保存指令运行结果的条件码内容，如溢出标志等）组成。执行所有的算术运算，如加减乘除等；执行所有的逻辑运算并进行逻辑测试，如与、或、非、比较等。0控制器．由指令寄存器》R（暂存CPU执行指令）程序计数器pc（存放指令执指令译码器旧行地址）地址寄存器AR（保存当前CPU所访问的内存地址）（分析指令操作码）等组成。控制整个CPIJ的工作，最为重要。令cpu亻衣据指令周期的不同阶段来区分二进制的指令和数据，因为在指令周期的不同阶段，指令会命令CPU分别去取指令或者数据。

## 第 3 页

考试真题CPU执行算术运算或者逻辑运算时，常将源操作数和结果暂存在0中。A．程序计数器(PC)c．指令寄存器(IR) 〖 答案 〗 BB，累加器(AC)D，地址寄存器(AR)执行CPIJ指令时，在一个指令周期的过程中，首先需从内存读取要执行的指令，此时先要将指令的地址即（）的内容送到地址总线上。A．指令寄存器()R）c．程序计数器(PC)答案：c4B．通用寄存器(GR)D．状态寄存器(PSW)校验码0码距：就单个编码A：00而言，其码距为1，因为其只需要改变一位就变成另一个编码。在两个编码中，从A码到B码转换所需要改变的位数称为码距，如A：00要转换为B：11，码距为2。一般来说，码距越大，越利于纠错和检错。0奇偶校验码：在编码中增加1位校验位来使编码中1的个数为奇数（奇校验）或者偶数（偶校验），从而使码距变为2。例如：奇校验：编码中，含有奇数个1，发送给接收方，接收方收到后，会计算收到的编码有多少个1，如果是奇数个，则无误，是偶数个，则有误。偶校验同理，只是编码中有偶数个1，由上述，奇偶校验只能检1位错，并且无法纠错。

## 第 4 页

校验码只能检错，不能纠错。使用CRC编码，需要先约定一个生成多项式G冈。+CRC生成多项式的最高位和最低位必须是1。假设原始信息有m位，则对应多项式M(x)。生成校验码思想就是在原始信息位后追加若干校验位，使得追加的信息能被G冈整除。接收方接收到带校验位的信息，然后用G冈整除。余数为0，则没有错误；反之则发生错误例：假设原始信息串为10110，CRC的生成多项式为G冈： × ^ 4+ × +1，求校验码。在原始信息位后面添0，假设生成多项式的阶为r，则在原始信息位后添加r，本题中，G冈阶为4，则在原始信息串后加4个0，得到的新串为101100000，作为被除数。（2）由多项式得到除数，多项中x的幂指数存在的位置1，不存在的位置0题中，x的幂指数为0，1，4的变量都存在，而幂指数为2，3的不存在，因此得到串10011。（3）生成CRC校验码将前两步得出的被除数和除数进行模2除法运算（即不进位也不借位的除法运算）。除法过程如下图所示。校验码100H10H000001001110100100H111001001111110得到余数1111。冫主忌余数不足r，则余数左边用若干个0补齐。如求得余数为11，r=4，则补两个0得到0011。（4）生成最终发送信息串，将余数添加到原始信息后。上例中，原始信息为10110，添加余数1111后，结果为101101111。发送方将此数据发送给接收方。（5）接收方进行校验接收方的校验过程与生成过程类似，接收方接收了带校验和的帧后，用多项式G冈来除余数为0，则表示信息无错；否则要求发送方进行重传。收发信息双方需使用相同的生成多项式。冫主忌

## 第 5 页

考试真题循环冗余校验码(cyclicRedundancyCheck，CRC）是数据通信领域中最常用的一种差错校验码，该校验方法中，使用多项式除法（模2除法）运算后的余数为校验字段。若数据信息为n位，则将其左移k位后，被长度为k+1位的生成多项式相除，所得的k位余数即构成k个校验位，构成n+k位编码。若数据信息为1100，生成多项式为 × 3+ × +1（即1011），则CRC编码是（）A，1100010B，1011010C，1100011D，1011110循环校验码的编码流程为：1、在原始信息位后加k个000，即1100000。2、将1100000与生成多项式1011做模2除法，得到余数为010。3、将原始信息位与余数连接起来得到：1100010。答案：A2指令系统0计算机指令的组成：一条指令由操作码和操作数两部分组成，操作码决定要完成的操作，操作数指参加运算的数据及其所在的单元地址在计算机中，操作要求和操作数地址都由二进制数码表示，分别称作操作码和地址码，整条指令以二进制编码的形式存放在存储器中。令计算机指令执行过程：取指令一一分析指令一一执行指令三个步骤，首先将程序计数器pc中的指令地址取出，送入地址总线，CPU依据指令地址去内存中取出指令内容存入指令寄存器騰而后由指令译码器进行分析，分析指令操作码；最后执行指令，取出指令执行所需的源操作数。

## 第 6 页

22指令系统令指令寻址方式顺序寻址方式：当执行一段程序时，是一条指令接着一条指令地顺序执行。跳跃寻址方式：指下一条指令的地址码不是由程序计数器给出，而是由本条指令直接给出。程序跳跃后，按新的指令地址开始顺序执行。因此，程序计数器的内容也必须相应改变，以便及时跟踪新的指令地址。令指令操作数的寻址方式立即寻址方式指令的地址码字段指出的不是地址，而是操作数本身。直接寻址方式：在指令的地址字段中直接指出操作数在主存中的地址。间接寻址方式指令地址码字段所指向的存储单元中存储的是操作数的地址。寄存器寻址方式：指令中的地址码是寄存器的编号。基址寻址方式：将基址寄存器的内容加上指令中的形式地址而形成操作数的有效地址，其优点是可以扩大寻址能力。变址寻址方式：变址寻址方式计算有效地址的方法与基址寻址方式很相似，它是将变址寄存器的内容加上指令中的形式地址而形成操作数的有效地址。指令系统曰复杂指令系统，兼容性强，指令繁多、长度可变，由微程序实现，CISC疋精简指令系统，指令少，使用频率接近，主要亻衣靠硬件实现（通用寄存器、RISC是硬布线逻辑控制）。具体区别如下：指令系统类型寻址方式数量多，使用频率差别大（复杂）支持多种可变长格式数量少，使用频率接近，定长格式，大部分为单周RI,W（精简）期指令，操作寄存器，只有Load/Store}k作内存实現方式微程序控制技术（微码）研制周期长增加了通用寄存器；优化编译，有支持方式少硬布线逻辑控制为主效支持高级语适合采用流水线

## 第 7 页

2．指令系统取指 _ 匦00a0到00到0000a0到000到0到0@到00执行未使用流水线执行指令情况分析2执行0a0000000到0@000000到00@0000到执行使用流水线执行指令情况指令系统令指令流水线原理：将指令分成不同段，每段由不同的部分去处理，因此可以产生叠加的效果，所有的部件去处理指令的不同段0R | sc中的流水线技术：（1）超流水线(superPipeLine)技术。它通过细化流水、增加级数和提高主频，使得在每个机器周期内能完成一个甚至两个浮点操作。其实质是以时间换取空间。（2）超标量(superscalar)技术。它通过内装多条流水线来同时执行多个处理，其时钟频率虽然与一般流水接近，却有更小的cp | 。其实质是以空间换取时间（3）超长指令字(veryLonglnstructionword，VLIW)技术VLIW和超标量都是20世纪80年代出现的概念，其共同点是要同时执行多条指令，其不同在于超标量依靠硬件来实现并行处理的调度，VLIW则充分发挥软件的作用，而使硬件简化，性能提咼。0流水线时间计算流水线周期：指令分成不同执行段，其中执行时间最长的段为流水线周期。流水线执行时间．1条指令总执行时间+（总指令条数一1）*流水线周期。流水线吞吐率计算：吞吐率即单位时间内执行的指令条数。公式：指令条数/流水线执行时间。流水线的加速比计算：加速比即使用流水线后的效率提升度，即比不使用流水线快了多少倍，越高表明流水线效率越高，公式：不使用流水线执行时间/使用流水线执行时间。

## 第 8 页

考试真题流水线的吞吐率是指流水线在单位时间里所完成的任务数或输出的结果数。设某流水线有5段，有1段的时间为2ns，另外4段的每段时间为lns，利用此流水线完成100个任务的吞吐率约为（）A．500 × 10 ^ 6B．490 × 10 ^ 6C．250 × 10 ^ 6D．167 × 10 ^ 6解析：流水线执行100个任务所需要的时间为：（2+1+1+1+1）+（100一1）*2=204nS。所以每秒吞吐率为：（100/204）*10 ^ 9=490*10 ^ 6。注意：1秒=10 ^ 9纳秒。答案：B．假设磁盘块与缓冲区大小相同，每个盘块读入缓冲区的时间为15us，由缓冲区送至用户区的时间是5us，在用户区内系统对每块数据的处理时间为lus，若用户需要将大小为10个磁盘块的Docl文件逐块从磁盘读入缓冲区，并送至用户区进行处理，那么采用单缓冲区需要花费的时间为（）us；采用双缓冲区需要花费的时间为（）usoA，150A，150答案：DC单缓冲区：双缓冲区：B．151B．151C．156C．156D，201D，201前两段要合并，是两段流水线，21+20*（10一1）=201标准三段流水线，21+15*（10一1）=156考试真题流水线技术是通过并行硬件来提高系统性能的常用方法。对于一个k段流水线，假设其各段的执行时间均相等（设为t），输入到流水线中的任务是连续的理想情况下，完成n个连续任务需要的总时间为（）。若某流水线浮点加法运算器分为5段，所需要的时间分别是6ns、7ns、8ns、9ns和6ns，则其最大加速比为（）A.nkt答案：BAB.(k+n-1)tc.(n-k)ktC.6D.(k+n+1)tD.7解析：当流水线各段执行时间相等时，公式化简后，完成n个连续任务需要的总时间为（k+n．1）*t。加速比定义为顺序执行时间与流水线执行时间的比值，根据题干假设，假设一共有n条指令，则顺序执行时间为（6+7+8+9+6）*n：36n，该流水线周期为最长的9ns，则在流水线中的执行时间为36+9*（n一1）=9n+27，因此加速比为36n/（9n+27），题目问的是最大加速比，由这个公式可以知道，当n越大时，该公式值越大，因此最大的时候就是n趋向于无穷大的时候，此时可忽略分母的27，也就是36n/9n：4，

## 第 9 页

3CPU内部通用寄存器Cache主存储器联机磁盘存储器脱机光盘、磁盘存储器3存储系统0计算机采用分级存储体系的主要目的是为了解决存储容量、成本和速度之间的矛盾问题。0两级存储：cache-主存、主存一辅存（虚拟存储体系）。0局部性原理．总的来说，在CPU运行时，所访问的数据会趋向于一个较小的局部空间地址内，包括下面两个方面：时间局部性原理：如果一个数据项正在被访问，那么在近期它很可能会被再次访问，即在相邻的时间里会访问同一个数据项空间局部性原理：在最近的将来会用到的数据的地址和现在正在访问的数据地址很可能是相近的，即相邻的空间地址会被连续访问存储系统0高速缓存cache用来存储当前最活跃的程序数据，直接与CPU交互位于CPU和主存之间，容量小，速度为内存的5一10倍，由半导体材料构成。其内容是主存内存的副本拷贝，对于程序员来说是透明的。0cache由控制部分和存储器组成，存储器存储数据，控制部分判断CPU要访问的数据是否在cache中，在则命中，不在则依据一定的算法从主存中替换。0地址映射：在CPU工作时，送出的是主存单元的地址，而应从cache存储器中读/写信息。这就需要将主存地址转换为cache存储器地址，这种地址的转换称为地址映像，由硬件自动完成映射，分为下列三种方法：

## 第 10 页

存储系统3令直接映像：将cache存储器等分成块，主存也等分成块并编号。主存中的块与cache中的块的对应关系是固定的，也即二者块号相同才能命中地址变换简单但不灵活，容易造成资源浪费。（如图所示）3．存储系统主存块号主存块号主存块号主存块号第0块第1块第2块第”块主存区号主存区号主存区号主存区号第0块第7块第8块第16块第lk块第nk块第0块第1块第2块第”块第0块第0区第“块第0块第1区第”块第0块第M区第”块令全相联映像：同样都等分成块并编号。主存中任意一块都与cache中任意一块对应。因此可以随意调入cache任意位置，但地址变换复杂，速度较慢。因为主存可以随意调入cache任意块，只有当cache满了才会发生块冲突，疋取不容易发生块冲突的映像方式令组组相连映像：前面两种方式的结合，将cache存储器先分块再分组，主存也同样先分块再分组，组间采用直接映像，即主存中组号与cache中组号相同的组才能命中，但是组内全相联映像，也即组号相同的两个组内的所有块可以任意调换

## 第 11 页

33存储系统令替换算法的目标就是使cache获得尽可能高的命中率。常用算法有如下几种。随机替换算法。就是用随机数发生器产生一个要替换的块号，将该块替换出去。（2）先进先出算法。就是将最先进入cache的信息块替换出去。（3）近期最少使用算法。这种方法是将近期最少使用的cache中的信息块替换出去。（4）优化替换算法。这种方法必须先执行一次程序，统计cache的替换情况。有了这样的先验信息，在第二次执行该程序时便可以用最有效的方式来替换。存储系统令命中率及平均时间cache有一个命中率的概念，即当CPU所访问的数据在cache中时，命中，直接从cache中读取数据，设读取一次cache时间为lns，若CPU访问的数据不在cache中，则需要从内存中读取，设读取一次内存的时间为1000nS，若在CPU多次读取数据过程中，有90％命中cache，则读取一次的平均时间为（90％*1+10％*1000）ns命中率H1容量s

## 第 12 页

考试真题按照cache地址映像的块冲突概率，从高到低排列的是（）。A，全相联映像分直接映像组相联映像B，直接映像组相联映像全相联映像c．组相联映像今全相联映像直接映像D．直接映像全相联映像兮组相联映像答案：B以下关于cache与主存间地址映射的叙述中，正确的是（）。A操作系统负责管理cache与主存之间的地址映射B程序员需要通过编程来处理cache与主存之间的地址映射c应用软件对cache与主存之间的地址映射进行调度D: 由硬件自动完成cache与主存之间的地址映射答案：D3存储系统0磁盘结构和参数磁盘有正反两个盘面，每个盘面有多个同心圆，每个同心圆是一个磁道，每个同心圆又被划分为多个扇区，数据就被存放在一个个扇区中磁头首先要寻找到对应的磁道，然后等待磁盘进行周期旋转，旋转到指定的扇区，才能读取到对应的数据，因此，会产生寻道时间和等待时间。公式为：存取时间：寻道时间+等待时间（平均定位时间+转动延迟）。寻道时间是指磁头移动到磁道所需的时间，等待时间为等待读写的扇区转到磁头下方所用的时间

## 第 13 页

外或者从外向里。考试真题3令磁盘调度算法之前已经说过，磁盘数据的读取时间分为寻道时间+旋转时间，也即先找到对应的磁道，而后再旋转到对应的扇区才能读取数据，其中寻道时间耗时最长要重点调度，有如下调度算法：先来先服务FCFS：根据进程请求访问磁盘的先后顺序进行调度。最短寻道时间优先SSTF：请求访问的磁道与当前磁道最近的进程优先调度，使得每次的寻道时间最短。会产生“饥饿”现象，即远处进程可能永远无法访问。扫描算法SCA № 又称“电梯算法”，磁头在磁盘上双向移动，其会选择离磁头当前所在磁道最近的请求访问的磁道，并且与磁头移动方向一致，磁头永远都是从里向外或者从外向里一直移动完才掉头，与电梯类似。单向扫描调度算法CSCAN：与SCAN不同的是，其只做单向移动，即只能从里向R10R5存储系统假设某磁盘的每个磁道划分成11个物理块，每块存放1个逻辑记录。逻辑记录R0，R9，R10存放在同一个磁道上，记录的存放顺序如下表所示：RI，物理块2110逻辑讠己录@ R0eR1eR2“R3eR4R5eR6R7R8vR90R10。如果磁盘的旋转周期为33ms，磁头当前处在R0的开始处。若系统使用单缓冲区顺序处理这些记录，每个记录处理时间为3ms，则处理这11个记录的最长时间为（）．若对信息存储进行优化分布后，处理11个记录的最少时间为（）。A.33msB.336msA.33msB.66ms答案：CB第二种情况优化如下：物理块逻辑记录，，C.366msC.86msD.376msD.93ms1011ROR6RIR7R26R8eR3R9• R4

## 第 14 页

考试真题在磁盘调度管理中，应先进行移臂调度，再进行旋转调度。假设磁盘移动臂位于21号柱面上，进程的请求序列如下表所示。如果采用最短移臂调度算法，那么系统的响应序列应为0。请求序列柱面号答案：D400060172323321717磁头号869108371010扇区号9365410948输入输出技术0计算机系统中存在多种内存与接囗地址的编址方法常见的是下面两种：1）内存与接口地址独立编址方法内存地址和接口地址是完全独立的两个地址空间访问数据时所使用的指令也完全不同，用于接口的指令只用于接口的读/写，其余的指令全都是用于内存的。因此，在编程序或读程序时很易使用和辨认。这种编址方法的缺点是用于接口的指令太少、功能太弱2）内存与接口地址统一编址方法内存地址和接口地址统一在一个公共的地址空间里即内存单元和接口共用地址空间。优点是原则上用于内存的指令全都可以用于接口，这就大大地增强了对接口的操作功能，而且在指令上也不再区分内存或接口指令。该编址方法的缺点就在于整个地址空间被分成两部分其中一部分分配给接口使用，剩余的为内存所用，这经常会导致内存地址不连续。

## 第 15 页

45输入输出技术计算机和外设间的数据交互方式：令程序控制（查询）方式．CPIJ主动查询外设是否完成数据传输，效率极低。令程序中断方式：外设完成数据传输后，向cpu发送中断，等待cpu处理数据，效率相对较高。中断响应时间指的是从发出中断请求到开始进入中断处理程序；中断处理时间指的是从中断处理开始到中断处理结束。中断向量提供中断服务程序的入口地址。多级中断嵌套，使用堆栈来保护断点和现场。0DMA方式（直接主存存取）：CPIJ只需完成必要的初始化等操作，数据传输的整个过程都由DMA控制器来完成在主存和外设之间建立直接的数据通路效率很高。0在一个总线周期结束后，CPU会响应DMA请求开始读取数据，CPU响应程序中断方式请求是在一条指令执行结束时总线结构是指计算机设备和设备之间传输信息的公共数据通道。总线是0总线(Bus)连接计算机硬件系统内多种设备的通信线路，它的一个重要特征是由总线上的所有设备共享，因此可以将计算机系统内的多种设备连接到总线上。0从广义上讲，任何连接两个以上电子元器件的导线都可以称为总线，通常分为以下三类：内部总线：内部芯片级别的总线，芯片与处理器之间通信的总线。系统总线：是板级总线，用于计算机内各部分之间的连接，具体分为数据总线（并行数据传输位数）、地址总线（系统可管理的内存空间的大小）、控制总线（传送控制命令）。代表的有 | SA总线、日SA总线、PCI总线。外部总线：设备一级的总线，微机和外部设备的总线。代表的有RS232（串行总线）、SCSI（并行总线）、USB（通用串行总线，即插即用，支持热插拔）。

## 第 16 页

A．中断c．无条件传送答案：D考试真题计算机系统中常用的输入/输出控制方式有无条件传送、中断、程序查询和DMA方式等。当采用（）方式时，不需要CPU执行程序指令来传送数据。B．程序查询D.DMA以下关于总线的说法中，正确的是（）。A．串行总线适合近距离高速数据传输，但线间串扰会导致速率受限B．并行总线适合长距离数据传输，易提高通信时钟频率来实现高速数据传输c．单总线结构在一个总线上适应不同种类的设备，设计复杂导致性能降低D．半双工总线只能在一个方向上传输信息答案：c', '系统架构设计师', @today + INTERVAL 1 DAY, 20, 1, 2
FROM DUAL WHERE @archBc IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM learn_card c WHERE c.bootcamp_id = @archBc AND c.is_deleted = 0
      AND (c.title = '计算机硬件' OR c.plan_date = @today + INTERVAL 1 DAY)
  );
SET @archDay = (SELECT id FROM learn_card WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '计算机硬件' OR plan_date = @today + INTERVAL 1 DAY) LIMIT 1);
INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status)
SELECT c.id, '系统架构设计师·计算机硬件', 1, 1, 12, 1 FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM paper p WHERE p.name = '系统架构设计师·计算机硬件' AND p.is_deleted = 0);
SET @archPaper = (SELECT id FROM paper WHERE name = '系统架构设计师·计算机硬件' AND is_deleted = 0 LIMIT 1);
UPDATE paper SET question_total = 12, status = 1, paper_cate_id = (SELECT id FROM paper_cate WHERE name = '系统架构设计师' AND is_deleted = 0 LIMIT 1)
WHERE id = @archPaper;
UPDATE learn_card SET paper_id = @archPaper WHERE id = @archDay;
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构01-01', '计算机硬件的五大部件是什么？CPU 主要由哪两部分组成，各自做什么？', '运算器、控制器、存储器、输入设备、输出设备。CPU 主要由运算器和控制器组成：前者做算术和逻辑运算，后者控制指令执行。', '', 0, '计算机硬件', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构01-01' AND q.is_deleted = 0);
UPDATE question SET intro = '计算机硬件的五大部件是什么？CPU 主要由哪两部分组成，各自做什么？', answer = '运算器、控制器、存储器、输入设备、输出设备。CPU 主要由运算器和控制器组成：前者做算术和逻辑运算，后者控制指令执行。', question_type = 0,
       knowledge_point = '计算机硬件', exam_subject = '系统架构设计师'
WHERE name = '架构01-01' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第1题', 1 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构01-01' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构01-02', 'CPU 的四项基本功能是什么？程序计数器 PC 和指令寄存器 IR 分别保存什么？', '程序控制、操作控制、时间控制和数据处理；CPU 还要响应中断。PC 保存将要执行或正在取的指令地址，IR 暂存当前指令。', '', 0, '计算机硬件', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构01-02' AND q.is_deleted = 0);
UPDATE question SET intro = 'CPU 的四项基本功能是什么？程序计数器 PC 和指令寄存器 IR 分别保存什么？', answer = '程序控制、操作控制、时间控制和数据处理；CPU 还要响应中断。PC 保存将要执行或正在取的指令地址，IR 暂存当前指令。', question_type = 0,
       knowledge_point = '计算机硬件', exam_subject = '系统架构设计师'
WHERE name = '架构01-02' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第2题', 2 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构01-02' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构01-03', '什么是码距？奇偶校验能纠错吗？它能发现几位错误？', '两个编码从一处变到另一处需要改动的位数叫码距，码距越大越利于检错纠错。奇偶校验只能发现一位错，不能纠错。', '', 0, '计算机硬件', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构01-03' AND q.is_deleted = 0);
UPDATE question SET intro = '什么是码距？奇偶校验能纠错吗？它能发现几位错误？', answer = '两个编码从一处变到另一处需要改动的位数叫码距，码距越大越利于检错纠错。奇偶校验只能发现一位错，不能纠错。', question_type = 0,
       knowledge_point = '计算机硬件', exam_subject = '系统架构设计师'
WHERE name = '架构01-03' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第3题', 3 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构01-03' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构01-04', 'CRC 校验的基本做法是什么？课件例题：信息 1100、生成多项式对应 1011，发送码是什么？', '在原信息后补与生成多项式阶数相同的 0，用模 2 除法求余数，把余数接到原信息后面。例题余数为 010，发送码为 1100010。', '', 0, '计算机硬件', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构01-04' AND q.is_deleted = 0);
UPDATE question SET intro = 'CRC 校验的基本做法是什么？课件例题：信息 1100、生成多项式对应 1011，发送码是什么？', answer = '在原信息后补与生成多项式阶数相同的 0，用模 2 除法求余数，把余数接到原信息后面。例题余数为 010，发送码为 1100010。', question_type = 0,
       knowledge_point = '计算机硬件', exam_subject = '系统架构设计师'
WHERE name = '架构01-04' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第4题', 4 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构01-04' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构01-05', '一条指令由哪两部分组成？指令执行通常分哪三步？取指时首先把什么送到地址总线？', '操作码和操作数（地址码）。取指、分析、执行。取指时先把 PC 中的指令地址送到地址总线。', '', 0, '计算机硬件', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构01-05' AND q.is_deleted = 0);
UPDATE question SET intro = '一条指令由哪两部分组成？指令执行通常分哪三步？取指时首先把什么送到地址总线？', answer = '操作码和操作数（地址码）。取指、分析、执行。取指时先把 PC 中的指令地址送到地址总线。', question_type = 0,
       knowledge_point = '计算机硬件', exam_subject = '系统架构设计师'
WHERE name = '架构01-05' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第5题', 5 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构01-05' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构01-06', '立即寻址、直接寻址、间接寻址、寄存器寻址的地址码分别表示什么？基址寻址和变址寻址的有效地址怎么算？', '立即寻址的地址码就是操作数本身；直接寻址给出主存地址；间接寻址给出的单元里才是操作数地址；寄存器寻址给出寄存器编号。基址、变址都是寄存器内容加形式地址得到有效地址。', '', 0, '计算机硬件', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构01-06' AND q.is_deleted = 0);
UPDATE question SET intro = '立即寻址、直接寻址、间接寻址、寄存器寻址的地址码分别表示什么？基址寻址和变址寻址的有效地址怎么算？', answer = '立即寻址的地址码就是操作数本身；直接寻址给出主存地址；间接寻址给出的单元里才是操作数地址；寄存器寻址给出寄存器编号。基址、变址都是寄存器内容加形式地址得到有效地址。', question_type = 0,
       knowledge_point = '计算机硬件', exam_subject = '系统架构设计师'
WHERE name = '架构01-06' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第6题', 6 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构01-06' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构01-07', 'CISC 和 RISC 在指令数量、格式和实现方式上有什么主要差别？', 'CISC 指令多、格式可变，多用微程序；RISC 指令少、多为定长、尽量单周期，主要靠硬件布线，访存基本只靠 Load/Store。', '', 0, '计算机硬件', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构01-07' AND q.is_deleted = 0);
UPDATE question SET intro = 'CISC 和 RISC 在指令数量、格式和实现方式上有什么主要差别？', answer = 'CISC 指令多、格式可变，多用微程序；RISC 指令少、多为定长、尽量单周期，主要靠硬件布线，访存基本只靠 Load/Store。', question_type = 0,
       knowledge_point = '计算机硬件', exam_subject = '系统架构设计师'
WHERE name = '架构01-07' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第7题', 7 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构01-07' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构01-08', '流水线周期如何确定？n 条指令、第一段之后按流水线周期推进时，总时间怎么估算？课件中 5 段、一段 2ns、其余 1ns、100 个任务的吞吐率约为多少？', '流水线周期取最慢那段的时间。总时间约等于第一条指令的完整时间，再加上后续每条增加一个流水线周期。课件该题时间为 204ns，吞吐率约 490×10^6。', '', 0, '计算机硬件', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构01-08' AND q.is_deleted = 0);
UPDATE question SET intro = '流水线周期如何确定？n 条指令、第一段之后按流水线周期推进时，总时间怎么估算？课件中 5 段、一段 2ns、其余 1ns、100 个任务的吞吐率约为多少？', answer = '流水线周期取最慢那段的时间。总时间约等于第一条指令的完整时间，再加上后续每条增加一个流水线周期。课件该题时间为 204ns，吞吐率约 490×10^6。', question_type = 0,
       knowledge_point = '计算机硬件', exam_subject = '系统架构设计师'
WHERE name = '架构01-08' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第8题', 8 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构01-08' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构01-09', 'Cache 的三种地址映像各有什么特点？块冲突概率从高到低怎么排？Cache 与主存的映射由谁完成？', '直接映像位置固定、变换简单但不灵活；全相联可放到任意块，冲突最少但变换复杂；组相联折中，组间直接、组内全相联。冲突从高到低：直接、组相联、全相联。映射由硬件自动完成。', '', 0, '计算机硬件', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构01-09' AND q.is_deleted = 0);
UPDATE question SET intro = 'Cache 的三种地址映像各有什么特点？块冲突概率从高到低怎么排？Cache 与主存的映射由谁完成？', answer = '直接映像位置固定、变换简单但不灵活；全相联可放到任意块，冲突最少但变换复杂；组相联折中，组间直接、组内全相联。冲突从高到低：直接、组相联、全相联。映射由硬件自动完成。', question_type = 0,
       knowledge_point = '计算机硬件', exam_subject = '系统架构设计师'
WHERE name = '架构01-09' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第9题', 9 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构01-09' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构01-10', '磁盘存取时间由哪两部分组成？FCFS、SSTF、SCAN 的调度思路各是什么？SSTF 的主要问题是什么？', '寻道时间和旋转等待时间。FCFS 按请求先后；SSTF 选离当前磁道最近的请求；SCAN 像电梯一样沿一个方向扫完再回头。SSTF 可能让远处请求长期得不到服务。', '', 0, '计算机硬件', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构01-10' AND q.is_deleted = 0);
UPDATE question SET intro = '磁盘存取时间由哪两部分组成？FCFS、SSTF、SCAN 的调度思路各是什么？SSTF 的主要问题是什么？', answer = '寻道时间和旋转等待时间。FCFS 按请求先后；SSTF 选离当前磁道最近的请求；SCAN 像电梯一样沿一个方向扫完再回头。SSTF 可能让远处请求长期得不到服务。', question_type = 0,
       knowledge_point = '计算机硬件', exam_subject = '系统架构设计师'
WHERE name = '架构01-10' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第10题', 10 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构01-10' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构01-11', '内存与接口独立编址和统一编址各有什么利弊？哪种 I/O 方式不需要 CPU 执行程序来传送数据？', '独立编址时接口指令专用、容易区分，但接口操作能力弱；统一编址时内存指令可用于接口，但接口会占用一部分地址空间。DMA 由控制器在主存和外设间直接传数，不必靠 CPU 执行传送程序。', '', 0, '计算机硬件', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构01-11' AND q.is_deleted = 0);
UPDATE question SET intro = '内存与接口独立编址和统一编址各有什么利弊？哪种 I/O 方式不需要 CPU 执行程序来传送数据？', answer = '独立编址时接口指令专用、容易区分，但接口操作能力弱；统一编址时内存指令可用于接口，但接口会占用一部分地址空间。DMA 由控制器在主存和外设间直接传数，不必靠 CPU 执行传送程序。', question_type = 0,
       knowledge_point = '计算机硬件', exam_subject = '系统架构设计师'
WHERE name = '架构01-11' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第11题', 11 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构01-11' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构01-12', '总线按连接范围通常分哪三类？课件真题认为关于总线哪一项说法正确？', '内部总线、系统总线、外部总线。正确的是：单总线结构要适应多种设备，设计复杂，性能会下降。', '', 0, '计算机硬件', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构01-12' AND q.is_deleted = 0);
UPDATE question SET intro = '总线按连接范围通常分哪三类？课件真题认为关于总线哪一项说法正确？', answer = '内部总线、系统总线、外部总线。正确的是：单总线结构要适应多种设备，设计复杂，性能会下降。', question_type = 0,
       knowledge_point = '计算机硬件', exam_subject = '系统架构设计师'
WHERE name = '架构01-12' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第12题', 12 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构01-12' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'CPU 的四项基本功能是什么？', '控制程序顺序、产生并送出操作信号、控制各步的时间关系、完成算术与逻辑运算。', '系统架构设计师', 1 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'CPU 的四项基本功能是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '控制程序顺序、产生并送出操作信号、控制各步的时间关系、完成算术与逻辑运算。', exam_subject = '系统架构设计师', order_num = 1, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'CPU 的四项基本功能是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '取指令时，首先送上地址总线的是什么？', '程序计数器 PC 里的指令地址。', '系统架构设计师', 2 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '取指令时，首先送上地址总线的是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '程序计数器 PC 里的指令地址。', exam_subject = '系统架构设计师', order_num = 2, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '取指令时，首先送上地址总线的是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '奇偶校验能纠错吗？', '不能。它只能发现一位错误。', '系统架构设计师', 3 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '奇偶校验能纠错吗？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '不能。它只能发现一位错误。', exam_subject = '系统架构设计师', order_num = 3, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '奇偶校验能纠错吗？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'CRC 发送前要在原信息后面补什么？', '补与生成多项式阶数相同个数的 0，再用模 2 除法得到校验余数。', '系统架构设计师', 4 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'CRC 发送前要在原信息后面补什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '补与生成多项式阶数相同个数的 0，再用模 2 除法得到校验余数。', exam_subject = '系统架构设计师', order_num = 4, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'CRC 发送前要在原信息后面补什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '立即寻址的地址码表示什么？', '操作数本身，不是地址。', '系统架构设计师', 5 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '立即寻址的地址码表示什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '操作数本身，不是地址。', exam_subject = '系统架构设计师', order_num = 5, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '立即寻址的地址码表示什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '流水线周期由什么决定？', '由执行时间最长的那一段决定。', '系统架构设计师', 6 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '流水线周期由什么决定？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '由执行时间最长的那一段决定。', exam_subject = '系统架构设计师', order_num = 6, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '流水线周期由什么决定？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'Cache 三种映像里，哪种最不容易发生块冲突？', '全相联映像。', '系统架构设计师', 7 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'Cache 三种映像里，哪种最不容易发生块冲突？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '全相联映像。', exam_subject = '系统架构设计师', order_num = 7, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'Cache 三种映像里，哪种最不容易发生块冲突？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'Cache 未命中时，平均访问时间怎么估？', '按命中率加权：命中读 Cache 的时间，加上未命中再读主存的时间。', '系统架构设计师', 8 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'Cache 未命中时，平均访问时间怎么估？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '按命中率加权：命中读 Cache 的时间，加上未命中再读主存的时间。', exam_subject = '系统架构设计师', order_num = 8, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'Cache 未命中时，平均访问时间怎么估？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '磁盘一次访问主要耗在哪两段时间？', '磁头移到目标磁道的寻道时间，以及转到目标扇区的等待时间。', '系统架构设计师', 9 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '磁盘一次访问主要耗在哪两段时间？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '磁头移到目标磁道的寻道时间，以及转到目标扇区的等待时间。', exam_subject = '系统架构设计师', order_num = 9, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '磁盘一次访问主要耗在哪两段时间？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'SSTF 磁盘调度的主要缺点是什么？', '总挑最近的磁道，远处请求可能一直得不到服务。', '系统架构设计师', 10 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'SSTF 磁盘调度的主要缺点是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '总挑最近的磁道，远处请求可能一直得不到服务。', exam_subject = '系统架构设计师', order_num = 10, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'SSTF 磁盘调度的主要缺点是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'DMA 方式下，数据传输主要由谁完成？', '由 DMA 控制器在主存和外设之间直接完成，CPU 只做初始化等少量工作。', '系统架构设计师', 11 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'DMA 方式下，数据传输主要由谁完成？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '由 DMA 控制器在主存和外设之间直接完成，CPU 只做初始化等少量工作。', exam_subject = '系统架构设计师', order_num = 11, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'DMA 方式下，数据传输主要由谁完成？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '数据总线、地址总线、控制总线分别决定什么？', '数据总线决定一次能并行传送多少位；地址总线决定可访问的存储空间大小；控制总线传送控制命令。', '系统架构设计师', 12 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '数据总线、地址总线、控制总线分别决定什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '数据总线决定一次能并行传送多少位；地址总线决定可访问的存储空间大小；控制总线传送控制命令。', exam_subject = '系统架构设计师', order_num = 12, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '数据总线、地址总线、控制总线分别决定什么？' AND is_deleted = 0;

-- 02 操作系统知识
UPDATE learn_card SET title = '操作系统知识', summary = '操作系统知识', content = '## 第 1 页

操作系统知识历年真题考情：本章节每年都考3一5分左右第二版更新：严格来说在第二版教材上对应2．3．2，但是改版后的教材描述的太少了，只有基本概念，而根据历年真题来看，还是需要掌握原有的全部内容。进程管理操作系统概述进程组成和状态前趋图进程同步与互斥进程调度死锁线程存储管理分区存储管理分页存储管理分段存储管理段页式存储管理设备管理设备管理概述丨/0软件设备管理技术操作系统概述文件管理文件管理概述索引文件结构文件目录文件存储空间管0操作系统定义：能有效地组织和管理系统中的各种软/硬件资源，合理地组织计算机系统工作流程，控制程序的执行，并且向用户提供一个良好的工作环境和友好的接口。0操作系统有三个重要的作用第一，管理计算机中运行的程序和分配各种软硬件资源；第二，为用户提供友善的人机界面。第三，为应用程序的开发和运行提供一个高效率的平台操作系统的4个特征是并发性、共享性、虚拟性和不确定性

## 第 2 页

11操作系统概述0操作系统的功能进程管理。实质上是对处理机的执行“时间”进行管理，采用多道程序等技术将CPU的时间合理地分配给每个任务，主要包括进程控制、进程同步、进程通信和进程调度。（2）文件管理。主要包括文件存储空间管理、目录管理、文件的读/写管理和存取控制。（3）存储管理。存储管理是对主存储器“空间”进行管理，主要包括存储分配与回收、存储保护、地址映射（变换）和主存扩充。（4）设备管理。实质是对硬件设备的管理，包括对输入/输出设备的分配、启动、完成和回收。作业管理。包括任务、界面管理、人机交互、图形界面、语音控制和虚拟现实等。操作系统概述操作系统的分类：0批处理操作系统单道批处理和多道批处理（主机与外设可并行）。0分时操作系统一个计算机系统与多个终端设备连接。将CPU的工作时间划分为许多很短的时间片，轮流为各个终端的用户服务。令实时操作系统．实时是指计算机对于外来信息能够以足够快的速度进行处理，并在被控对象允许的时间范围内做出快速反应。实时系统对交互能力要求不高，但要求可靠性有保障。0网络操作系统．是使联网计算机能方便而有效地共享网络资源，为网络用户提供各种服务的软件和有关协议的集合。三种模式：集中模式、客户端/服务器模式、对等模式。令分布式操作系统．分布式计算机系统是由多个分散的计算机经连接而成的计算机系统，系统中的计算机无主、次之分，任意两台计算机可以通过通信交换令微型计算机操作系统：简称微机操作系统，常用的有Windows,MacLinuxo

## 第 3 页

12操作系统概述0嵌入式操作系统主要特点：微型化。从性能和成本角度考虑，希望占用的资源和系统代码量少，如内存少、字长短、运行速度有限、能源少（用微小型电池）（2）可定制。从减少成本和缩短研发周期考虑，要求嵌入式操作系统能运行在不同的微处理器平台上，能针对硬件变化进行结构与功能上的配置，以满足不同应用需要。（3）实时性。嵌入式操作系统主要应用于过程控制、数据采集、传输通信、多媒体信息及关键要害领域需要迅速响应的场合，所以对实时性要求较高。（4）可靠性。系统构件、模块和体系结构必须达到应有的可性，对关键要害应用还要提供容错和防故障措施。易移植性。为了提高系统的易移植性，通常采用硬件抽象层和板级支撑包的底层设计技术。0嵌入式系统初始化过程按照自底向上、从硬件到软件的次序依次为：片级初始化兮板级初始化兮系统初始化进程组成和状态令进程的组成．进程控制块PCB（唯一标志）、程序（描述进程要做什么）、数据（存放进程执行时所需数据）。令进程基础的状态是下左图中的三态图。需要熟练掌握左下图中的进程三态之间的转换运行被度等待某事件终止等待某事件运行时闫片到阝且塞时《可片到就绪等待的事件被瞓度就绪阻塞等待的事发生新建

## 第 4 页

考试真题在单处理机系统中，采用先来先服务调度算法。系统中有4个进程P1、P2、P3、P4（假设进程按此顺序到达），其中PI为运行状态，P2为就绪状态，P3和P4为等待状态，且P3等待打印机，P4等待扫描仪。若PI（），则PI、P2、P3和P4的状态应分别为（）A．时间片到A．等待、绪、等待和等待c．就绪、运行、等待和等待答案：ACB．释放了扫描仪c释放了打印机B．运行、就绪、运行和等待D．就绪、就绪、等待和运行D．已完成解析：PI处于运行状态，那么对应于它的操作就是时间片到，PI进入就绪状态。而此时，P3和P4都处于等待状态，都在等待除了CPU之外的其他事物，它们等待的事物并没有到，所以还是处于等待状态，或阻塞状态。P2此时是就绪状态，获得了PI释放的CPU，进入运行状态。3前趋图令用来表示哪些任务可以并行执行，哪些任务之间有顺序关系，具体如下图：可知，ABc可以并行执行，但是必须ABc都执行完后，才能执行D，这就确定了任务间的并行、任务间的先后顺序两点ABCD

## 第 5 页

3进程资源图0用来表示进程和资源之间的分配和请求关系，如下图所示：RI00PI0p代表进程，R代表资源，R方框中有几个圆球就表示有几个这种资源，在上图中，RI指向PI，表示RI有一个资源已经分配给了PI，PI指向R2，表示PI还需要请求一个R2资源才能执行。令阻塞节点：某进程所请求的资源已经全部分配完毕无法获取所需资源，该进程被阻塞了无法继续。如上图中P2。0非阻塞节点：某进程所请求的资源还有剩余，可以分配给该进程继续运行。如上图中PI、P300当一个进程资源图中所有进程都是阻塞节点时，即陷入死锁状态考试真题在如下所示的进程资源图中，（）；该进程资源图是（）。A．PI、P2、P3都是阻塞节点B．PI是阻塞节点、P2、P3是非阻塞节点cPI、P2是阻塞节点、P3是非阻塞节点D．PI、P2是非阻塞节点、P3是阻塞节点A．可以化简的，其化简顺序为PI分P2P3B可以化简的，其化简顺序为P3分PI兮P2c可以化简的，其化简顺序为P2兮PI分P3RI00000 ℃ 00R3D．不可以化简的，因为PI、P2、P3申请的资源都不能得到满足答案：c进程资源图化简的方法是：先看系统还剩下多少资源没分配，再看有哪些进程是不阻塞的，接着把不阻塞的进程的所有边都去掉，形成一个孤立的点，再把系统分配给这个进程的资源回收回来，这样，系统剩余的空闲资源便多了起来，接着又去看看剩下的进程有哪些是不阻塞的，然后又把它们逐个变成孤立的占最后，所有的资源和进程都变成孤立的点图中P3是不阻塞的，故P3为、、0化简图的开始，把P3孤立，再回收分配给他的资源，可以看到PI也变为不阻塞节点了，故P3、PI、P2是可以的。

## 第 6 页

44进程同步与互斥令临界资源：各进程间需要以互斥方式对其进行访问的咨丿、//、00临界区：指进程中对临界资源实施操作的那段程序本质是一段程序代码。令互斥：某资源（即临界资源）在同一时间内只能由一个任务单独使用，使用时需要加锁，使用完后解锁才能被其他任务使用；如打印机。令同步．多个任务可以并发执行，只不过有速度上的差异，在一定情况下停下等待，不存在资源是否单独或共享的问题；如自行车和汽车0互斥信号量：对临界资源采用互斥访问，使用互斥信号量后其他进程无法访问初值为1。令同步信号量：对共享资源的访问控制，初值一般是共享资源的数量进程同步与互斥令p操作：申请资源，s=s-l,若s > ：0，则执行p操作的进程继续执行；若s < 0，则置该进程为阻塞状态（因为无可用资源），并将其插入阻塞队列。0v操作：释放资源，s=S+1，若s > 0，则执行v操作的进程继续执行；若s < ：0，则从阻塞状态唤醒一个进程，并将其插入就绪队列（此时因为缺少资源被p操作阻塞的进程可以继续执行），然后执行v操作的进程继续。P操作S < 0进程队列V操作

## 第 7 页

4进程同步与互斥0经典问题：生产者和消费者的问题三个信号量：互斥信号量so（仓库独立使用权）数），同步信号量S2（仓库商品个数）同步信号量SI（仓库空闲个生产者流程：生产一个商品sP(SO)P(SI)将商品放入仓库中V(S2)V(SO)考试真题消费者流程：P(SO)P(S2)取出一个商品V(SI)V(SO)若用pv操作控制进程PI、P2、P3、P4和P5并发执行的过程，则需要设置5个信号SI、S2、S3、S4和S5，且信号量SI、S5的初值都等于零。下图中a和b处应分别填（26）；c和d处应分别填写（27）；e和f处应分别填写（28）26、Ac27、AC28、Ac答案：CBv(SI)P(S2)和v(S3)BP(SI)v(S2)和v(S3)v(SI)v(S2)和v(S3)DP(SI)P(S2)和v(S3)P(S2)和P(S4)B．P(S2)和v(S4)V(S2)和P(S4)D．v(S2)和v(S4)P(S4)和v(S4)v(S5)B．V(S5)和P(S4)P(S5)v(S3)和v(S4)v(S5)DP(S3)和P5SS解析：这种题型常考，并且也很简单。五个信号量对应前趋图上五根连线，如下图．、52P3

## 第 8 页

考试真题进程PI、P2、P3、P4、P5和P6的前趋图如下所示，若用pv操作控制这6个进程的同步与互斥的程序如下，那么程序中的空．和空@处应分别为（）；空O和空@处应分别为（）；空和空处应分别为（）。正义信号量SIS2.S3：S4；SS；S6下7S8:semaphoreSI: S2：一 ‰ S3到 〕 ，S4到后S5．0S5: ：到 〕 ，S8Cobegin甲roPIPfocesP2PfocessP3ProP4，PfocessPSProcessP6P2P3A.v(SI)v(S2)和P(S2)c.v(SI)v(S2)和P(SI)A.v(S3)和v(S5)v(S6)c.v(S3)和P(S5)P(S6)c.P(S6)和P(S7)P(S8)答案：CB5PI执行endccend.进程调度begLt1执行V《S3 〕 V（S4)begzn甲62： 〕 P3执行《teginBeginP《S4）P5执行（55冫B.P(SI)P(S2)和v(S2)D.P(SI)P(S2)和v(SI)B.P(S3)和v(S5)v(S6)D.P(S3)和(S5)P(S6)B.v(S6)和v(S7)v(S8)D.v(S7)和P(S7)P(S8)0进程调度方式是指当有更高优先级的进程到来时如何分配CPU分力可剥夺和不可剥夺两种，可剥夺指当有更高优先级进程到来时，强行将正在运行进程的CPU分配给高优先级进程；不可剥夺是指高优先级进程必须等待当前进程自动释放CPUO0在某些操作系统中，一个作业从提交到完成需要经历高、中、低三级调度。（1）高级调度。高级调度又称“长调度，“作业调度”或“接纳调度”，它决定处于输入池中的哪个后备作业可以调入主系统做好运行的准备，成为一个或一组就绪进程。在系统中一个作业只需经过一次高级调度。（2）中级调度。中级调度又称“中程调度”或“对换调度”，它决定处于交换区中的哪个就绪进程可以调入内存，以便直接参与对CPU的竞争。（3）低级调度。低级调度又称“短程调度”或“进程调度”，它决定处于内存中的哪个就绪进程可以占用CPU。低级调度是操作系统中最活跃、最重要的调度程序，对系统的影响很大。

## 第 9 页

56进程调度调度算法：令先来先服务FCFS．先到达的进程优先分配CPU。用于宏观调度。令时间片轮转．分配给每个进程CPU时间片，轮流使用CPIJ，每个进程时间片大小相同，很公平，用于微观调度。0优先级调度．每个进程都拥有一个优先级，优先级大的先分配CPIJ。0多级反馈调度：时间片轮转和优先级调度结合而成，设置多个就绪队列13“.n，每个队列分别赋予不同的优先级，分配不同的时间片长度；新进程先进入队列1的末尾，按FCFS原则，执行队列1的时间片；若未能执行完进程，则转入队列2的末尾，如此重复。最高优先级队列程次高优先级队列低优先级队列就绪进程降低优先级CPV运行结束馓鞘进程死锁0当一个进程在等待永远不可能发生的事件时，就会产生死锁，若系统中有多个进程处于死锁状态，就会造成系统死锁。令死锁产生的四个必要条件资源互斥、每个进程占有资源并等待其他盗溽系统不能剥夺进程资源、进程资源图是一个环路死锁产生后，解决措施是打破四大条件，有下列方法：0死锁预防．采用某种策略限制并发进程对于资源的请求，破坏死锁产生的四个条件之一，使系统任何时刻都不满足死锁的条件。令死锁避免：一般采用银行家算法来避免，银行家算法，就是提前计算出一条不会死锁的资源分配方法，才分配资源，否则不分配资源，相当于借贷，考虑对方还得起才借钱，提前考虑好以后，就可以避免死锁。令死锁检测：允许死锁产生，但系统定时运行一个检测死锁的程序，若检测到系统中发生死锁，则设法加以解除。令死锁解除．即死锁发生后的解除方法，如强制剥夺资源，撤销进程等。0死锁资源计算：系统内有n个进程，每个进程都需要R个资源，那么其发生死锁的最大资源数为n*（R一1）。其不发生死锁的最小资源数为n*（R一1）+1。

## 第 10 页

考试真题某系统中有3个并发进程竞争资源R，每个进程都需要5个R，那么至少有0个R，才能保证系统不会发生死锁。A．12B．13C．14D．15解析：每个进程需要5个R才能执行，则当每个进程都只有4个R时是死锁最坏的情况，即3*4=12个资源是死锁发生的最大资源数，再加1就能保证不发生死锁，因此是13．假设系统中有n个进程共享3台打印机，任一进程在任一时刻最多只能使用1台打印机。若用pv操作控制n个进程使用打印机，则相应信号量s的取值范围为（）；若信号量s的值为一3，则系统中有（）个进程等待使用打印机。A．0，一1，C．1，0，一1，答案：B考试真题B．3，2，1，D，2，1，0，0，一1，一1，D.3银行家算法真题：假设系统中有三类互斥资源RI、R2和R3，可用资源数分别为10、5和3。在T0时刻系统中有PI、P2、P3、P4和P5五个进程，这些进程对资源的最大需求和已分配资源数如下表所示，此时系统剩余的可用资源数分别为（27）。如果进程按（28）序列执行，那么系统状态是安全的。（27）A．1、1和0B．1、1和1（28）A.P1—P2—P4—P5—P3C．P4—P2—P1—P5—P3C．2、1和0D．2、0禾日1B．P5—P2—P4—P3—P1D．P5—P1—P4—P2—P3已分配资源数答案：DB资源程P3P4P5最大需求量RI53632R2132131R310121RI12311R21111IR310010

## 第 11 页

71线程令传统的进程有两个属性：可拥有资源的独立单位；可独立调度和分配的基本单位令引入线程的原因是进程在创建、撤销和切换中，系统必须为之付出较大的时空开销，故在系统中设置的进程数目不宜过多，进程切换的频率不宜太高，这就限制了并发程度的提高。引入线程后，将传统进程的两个基本属性分开，线程作为调度和分配的基本单位，进程作为独立分配资源的单位。用户可以通过创建线程来完成任务，以减少程序并发执行时付出的时空开销。令线程是进程中的一个实体，是被系统独立分配和调度的基本单位。线程基本上不拥有资源，只拥有一点运行中必不可少的资源（如程序计数器、一组寄存器和栈），它可与同属一个进程的其他线程共享进程所拥有的全部资源，例如进程的公共数据、全局变量、代码、文件等资源，但不能共享线程独有的资源如线程的栈指针等标识数据。分区存储管理0所谓分区存储组织，就是整存，将某进程运行所需的内存整体一起分配给匕，然后再执行。有三种分区方式：0固定分区：静态分区方法，将主存分为若干个固定的分区，将要运行的作业装配进去，由于分区固定，大小和作业需要的大小不同，会产生内部碎片。0可变分区：动态分区方法，主存空间的分区是在作业转入时划分，正好划分为作业需要的大小，这样就不存在内部碎片，但容易将整片主存空间切割成许多块，会产生外部碎片。可变分区的算法如下：0系统分配内存的算法有很多，如下图所示，根据分配前的内存情况，还需要分配9K空间，对不同算法的结果介绍如下：0可重定位分区．可以解决碎片问题，移动所有已经分配好的区域，使其成为一个连续的区域，这样其他外部细小的分区碎片可以合并为大的分区，满足作业要求。只在外部作业请求空间得不到满足时进行。

## 第 12 页

分区存储管理0首次适应法：按内存地址顺序从头查找，找到第一个 > ：9K空间的空闲块，即切割9K空间分配给进程。令最佳适应法：将内存中所有空闲内存块按从小到大排序，找到第一个 > ：9K空间的空闲块，切割分配，这个将会找到与9K空间大小最相近的空闲块。0最差适应法：和最佳适应法相反，将内存中空闲块空间最大的，切割9K空间分配给进程，这是为了预防系统中产生过多的细小空闲块。令循环首次适应法：按内存地址顺序查找，找到第一个 > ：9K空间的空闲块，而后若还需分配，则找下一个，不用每次都从头查找，这是与首次适应法不同的31121211地方分配前最差适应法循环首次适应法最什适应法首次适应法分页存储管理逻辑页分为页号和页内地址，页内地址就是物理偏移地址，而页号与物理块号并非按序对应的，需要查询页表，才能得知页号对应的物理块号，再用物理块号加上偏移地址才得出了真正运行时的物理地址。优点：利用率高，碎片小，分配及管理简单。缺点：增加了系统开销，可能产生抖动现象页表地址寄存器页表长度寄存器页号4页号0页内地址页号013456页表物理块号6915718若飞页号，则地址越界15页内地址256256逻辑地址物理地址

## 第 13 页

22分页存储管理页面置换算法0最优算法：OPT，理论上的算法，无法实现，是在进程执行完后进行的最佳效率计算，用来让其他算法比较差距。原理是选择未来最长时间内不被访问的页面置换，这样可以保证未来执行的都是马上要访问的。0先进先出算法：FIFO，先调入内存的页先被置换淘汰，会产生抖动现象，即分配的页数越多，缺页率可能越多（即效率越低）令最近最少使用：LRU，在最近的过去，进程执行过程中，过去最少使用的页面被置换淘汰，根据局部性原理，这种方式效率高，且不会产生抖动现象，使用大量计数器，但是没有LFU多。令淘汰原则：优先淘汰最近未访问的，而后淘汰最近未被修改的页面。分页存储管理快表0是一块小容量的相联存储器，由快速存储器组成，按内容访问，速度快且可以从硬件上保证按内容并行查找，一般用来存放当前访问最频繁的少数活动页面的页号0快表是将页表存于cache中；慢表是将页表存于内存上。慢表需要访问两次内存才能取出页，而快表是访问一次cache和一次内存，因此更快。

## 第 14 页

考试真题某计算机系统页面大小为4K，若进程的页面变换表如下所示，逻辑地址为十六进制1D16H。该地址经过变换后，其物理地址应为十六进制0。页号0123B.3D16H物理块号346D.6D16HA，1024H答案：BC.4D16H解析：页面大小为4K，则页内偏移地址为12位，才能表示4K大小空间；由此，可知逻辑地址1D16H的低12位D16H为偏移地址，高4位1为逻辑页号，在页表中对应物理块号3，因此物理地址为3D16H。考试真题某进程有4个页面，页号为0、3，页面变换表及状态位、访问位和修改位的含义如下图所示，若系统给该进程分配了3个存储块，当访问前页面1不在内存时，淘汰表中页号为（）的页面代价最小。号贝幀号态位访阿位修改位0123A.O答案：D632101110111010．不在内存状态位含又 { “1在内存未访问过访同位含文 { 。1访问过木修改过修改位含义“1修改过D.3解析：根据局部性原理，应该优先淘汰最近未被访问过的，而后淘汰最近未被修改过的，由页表可知，023最近都被访问过，而只有3最近未被修改过，应该淘汰3。然而其实这种题目，就算不知道上述原理，也能做出，答案只有一个，肯定是与其他不同的，具有唯一性的一个，在023中，02的访问位和修改位一样，只有3不同，答案就是3．

## 第 15 页

3分段存储管理令将进程空间分为一个个段，每段也有段号和段内地址，与页式存储不同的是，每段物理大小不同，分段是根据逻辑整体分段的，因此，段表也与页表的内容不同，页表中直接是逻辑页号对应物理块号，而下图所示，段表有段长和基址两个属性，才能确定一个逻辑段在物理段中的位置。3116巧0段号了0优点：多道程序共享内存，各段程序修改互不影响。0缺点：内存利用率低，内存碎片浪费大。段内止d段表寄器段号s段长 £ 基址01234地址越界逻地址段号&段内地址刁物理地址考试真题设某进程的段表如下所示，逻辑地址（）可以转换为对应的物理地址。A（0，D（0，答案：1597）128）1597）128）（1，30）和（3，（1，30）和（3，（2，98）和（3，（2，98）和（4，1390）1390）1390）1066）段号0善123善解析：试题（46）的正确选项为B。因为0段的段长只有600，而逻辑地址（0，1597）中的1597已经越界，不能转换成逻辑地址，而选项A和选项c中都包含逻辑地址（0，597）所以是错误的。又因为4段的段长只有960，而逻辑地址（4，1066）中的1066已经越界，也不能转换成逻辑地址，而选项D中包含逻辑地址（4，1066）所以是错误的。基地址598864901327952。段长6005041002988960

## 第 16 页

41段页式存储管理0对进程空间先分段，后分页，具体原理图和优缺点如下：优点：空间浪费小、存储共享容易、存储保护容易、能动态链接。缺点：由于管理软件的增加，复杂性和开销也随之增加，需要的硬件以及占用的内容也有所增加，使得执行速度大大下降。段号段内页号萨页内地址w段表寄存器段表起始地址段表长度互段表01234地址越界逻辑地址段号s页表0123页号尹页内地址物理地址设备管理概述0设备是计算机系统与外界交互的工具，具体负责计算机与外部的输入/输出工作，所以常称为外部设备（简称外设）。在计算机系统中，将负责管理设备和输入/输出的机构称为系统。因此，系统由设备、控制器、通道（具有通道的计算机系统）、总线和丨/o软件组成。0设备的分类．按数据组织分类：块设备、字符设备。按照设备功能分类：输入设备、输出设备、存储设备、网络联网设备、供电设备。资源分配角度分类：独占设备、共享设备和虚拟设备。数据传输速率分类．低速设备、中速设备、高速设备。令设备管理的任务是保证在多道程序环境下，当多个进程竞争使用设备时定的策略分配和管理各种设备，控制设备的各种操作，完成设备与主存之间的数据交换。令设备管理的主要功能是动态地掌握并记录设备的状态、设备分配和释放、缓冲区管理、实现物理]/0设备的操作、提供设备使用的用户接口及设备的访问和控制。

## 第 17 页

23丨/0软件0设备管理软件的所有层次及每一层功能如下图：令实例：当用户程序试图读一个硬盘文件时，需要通过操作系统实现这一操作。与设备无关软件检查高速缓存中有无要读的数据块，若没有，则调用设备驱动程序，向0硬件发出一个请求。然后，用户进程阻塞并等待磁盘操作的完成。当磁盘操作完成时，硬件产生一个中断，转入中断处理程序。中断处理程序检查中断的原因，认识到这时磁盘读取操作已经完成，于是唤醒用户进程取回从磁盘读取的信息，从而结束此次 | /0请求。用户进程在得到了所需的硬盘文件内容之，后继续运行。L/O请求层次用户进程设备无关软件设备驱动程序中断处理程序硬件L''O应答VO功能进行VO调用、格式化L/O、命名、保护、阻塞、緩冲、分配置设备寄存器，检查状态当VO结束时唤醒驱动程序执行VO操作设备管理技术令一台独占设备，在同一时间只能由一个进程使用，其他进程只能等待，且不知道什么时候打印机空闲，此时，极大的浪费了外设的工作效率。0引入SPOOLING（外围设备联机操作）技术，就是在外设上建立两个数据缓冲区，分别称为输入井和输出井，这样，无论多少进程，都可以共用这一台打印机，只需要将打印命令发出，数据就会排队存储在缓冲区中，打印机会自动按顺序打印，实现了物理外设的共享，使得每个进程都感觉在使用一个打印机，这就是物理设备的虚拟化。如下图所示：0作业1作业黠果输入设各输出设备预输入程序作业调度程序井管理程序缓输出程序输入井作业1信息作业n信息输出井作业1结果作结果

## 第 18 页

考试真题以下关于软件的叙述中，正确的是（）A、软件开放了操作实现的细节，方便用户使用 | /o设备B、软件隐藏了操作实现的细节，向用户提供物理接口c、丨/0软件隐藏了操作实现的细节，方便用户使用设备D、软件开放了丨/0操作实现的细节，用户可以使用逻辑地址访问设备答案：c解析：软件隐藏了底层复杂的实现细节，只提供接口供用户方便的使用。1文件管理概述令文件是具有符号名的、在逻辑上具有完整意义的一组相关信息项的集合。令信息项是构成文件内容的基本单位，可以是一个字符，也可以是一个记录，记录可以等长，也可以不等长。一个文件包括文件体和文件说明。文件体是文件真实的内容。文件说明是操作系统为了管理文件所用到的信息，包括文件名、文件内部标识、文件的类型、文件存储地址、文件的长度、访问权限、建立时间和访问时间等。0文件管理系统，就是操作系统中实现文件统一管理的一组软件和相关数据的集合，专门负责管理和存取文件信息的软件机构，简称文件系统。文件系统的功能包括按名存取；统一的用户接口；并发访问和控制；安全性控制；优化性能；差错恢复。0文件的类型：（1）按文件性质和用途可将文件分为系统文件、库文件和用户文件。（2）按信息保存期限分类可将文件分为临时文件、档案文件和永久文件。（3）按文件的保护方式分类可将文件分为只读文件、读/写文件、可执行文件和不保护文件（4）UNIX系统将文件分为普通文件、目录文件和设备文件（特殊文件）。

## 第 19 页

1文件管理概述0文件的逻辑结构可分为两大类：有结构的记录式文件；无结构的流式文件令文件的物理结构是指文件在物理存储设备上的存放方法，包括：（1）连续结构。连续结构也称顺序结构，它将逻辑上连续的文件信息（如记录）依次存放在连续编号的物理块上（2）链接结构。链接结构也称串联结构，它是将逻辑上连续的文件信息（如记录）存放在不连续的物理块上，每个物理块设有一个指针指向下一个物理块（3）索引结构。将逻辑上连续的文件信息（如记录）存放在不连续的物理块中系统为每个文件建立一张索引表。索引表记录了文件信息所在的逻辑块号对应的物理块号，并将索引表的起始地址放在与文件对应的文件目录项中。（4）多个物理块的索引表。索引表是在文件创建时由系统自动建立的，并与文件一起存放在同一文件卷上。根据一个文件大小的不同，其索引表占用物理块的个数不等，一般占一个或几个物理块。2．索引文件结构点三次间接索引物理盘块直接索引物理盘块物理盘块物理盘块二级间接索引物理盘块。物理盘块令如图所示，系统中有13个索引节点，0一9为直接索引，即每个索引节点存放的是内容，假设每个物理盘大小为4KB，共可存4KB*10：40KB数据；令10号索引节点为一级间接索引节点，大小为4KB，存放的并非直接数据，而是链接到直接物理盘块的地址，假设每个地址占4B，则共有1024个地址，对应1024个物理盘，可存1024*4KB=4096KB数据。0二级索引节点类似，直接盘存放一级地址，一级地址再存放物理盘快地址，而后链接到存放数据的物理盘块容量又扩大了一个数量级，为1024*1024*4KB数据。

## 第 20 页

考试真题设文件索引节点中有8个地址项，每个地址项大小为4字节，其中5个地址项为直接地址索引，2个地址项是一级间接地址索引，1个地址项是二级间接地址索引，磁盘索引块和磁盘数据块大小均为IKB，若要访问文件的逻辑块号分别为5和518，则系统应分别采用一27一一，而且可表示的单个文件最大长度是28KBO（27）A．直接地址索引和一级间接地址索引B.直接地址索引和二级间接地址索引c一级间接地址索引和二级间接地址索引D．一级间接地址索引和一级间接地址索引（28）A517B．1029答案：CDC．16513D．66053解析：亻衣题意，有5个地址项为直接地址索引，所以直接地址索引涉及到的逻辑块号为：0一4。2个地址项为一级间接索引，每个一级间接索引结点对应的逻辑块个数为：IKB/4B：256个。所以一级间接索引涉及到的逻辑块号为：5一516。二级间接索引所对应的逻辑块号即为：517以上。可表示的单个文件长度，首先计算直接地址索引，就是5个数据块，为5KB，而后一级间接地址索引，可表示256个数据块，即256KB，二级间接地址索引可存储IKB/4B：256个一级间接地址索引，每个一级间接地址索引又可存储256KB，因此是256*256KB，全部加起来共5+256*2+256*256：66053。3．文件目录ProgramDocumentC-progJava-progWangcom2dllflcfl_cfl-java0 」 a“myLmy2doc0文件控制块中包含以下三类信息：基本信息类、存取控制信息类和使用信息类。（1）基本信息类。例如文件名、文件的物理地址、文件长度和文件块数等。（2）存取控制信息类。文件的存取权限，像UNI × 用户分成文件主、同组用户和一般用户三类，这三类用户的读/写执行RWX权限。（3）使用信息类。文件建立日期、最后一次修改日期、最后一次访问的日期、当前使用的信息（如打开文件的进程数、在文件上的等待队列）等。0文件控制块的有序集合称为文件目录。令相对路径：是从当前路径开始的路径。0绝对路径：是从根目录开始的路径。令全文件名：绝对路径+文件名。要注意，绝对路径和相对路径是不加最后的文件名的，只是单纯的路径序列。

## 第 21 页

A.fault.swfB.flash\\fauIt.swfC.swshare\\fIash\\fauIt.swfD.\\swshare\\fIash\\fauIt.swfA.swshare\\fIash\\*Q\\flash\\ B.flash和 \\swshare\\flash\\ C.\\swshare\\fIash\\ 和flash\\ D.\\flash\\*Q\\swshare\\fIash\\ 答案：DB4考试真题若某文件系统的目录结构如下图所示，假设用户要访问文件Fau丨t．swf，且当前工作目录为swshare，则该文件的全文件名为0，相对路径和绝对路径分别为0。iebk.引1SkeyS00《s《e。0x0f《ash儲．引》SetupexeFault.swfmlink.vbs文件存储空间管理令文件的存取方法是指读/写文件存储器上的一个物理块的方法通吊有顺序存取和随机存取两种方法。顺序存取方法是指对文件中的信息按顺序亻衣次进行读/写；随机存取方法是指对文件中的信息可以按任意的次序随机地读/写。令文件存储空间的管理：（1）空闲区表。将外存空间上的一个连续的未分配区域称为“空闲区”。操作系统为磁盘外存上的所有空闲区建立一张空闲表，每个表项对应一个空闲区，适用于连续文件结构。序号1234第一个仝闲块号105仝闲块数5819状态可用可用可用未用

## 第 22 页

4文件存储空间管理（2）位示图。这种方法是在外存上建立一张位示图(Bitmap)，记录文件存储器的使用情况。每一位对应文件存储器上的一个物理块，取值0和1分别表示空闲和占用第0字节第1字节第2字节第3字节第n-l字节100100111111110111111001111101（3）空闲块链。每个空闲物理块中有指向下一个空闲物理块的指针，所有空闲物理块构成一个链表，链表的头指针放在文件存储器的特定位置上（如管理块中），不需要磁盘分配表，节省空间。（4）成组链接法。例如，在实现时系统将空闲块分成若干组，每100个空闲块为一组，每组的第一个空闲块登记了下一组空闲块的物理盘块号和空闲块总数。假如某个组的第一个空闲块号等于0，意味着该组是最后一组，无下一组空闲块。考试真题某文件管理系统采用位示图（bitmap）记录磁盘的使用情况。如果系统的字长为32位，磁盘物理块的大小为4MB，物理块亻衣次编号为：0、1、2、，位示图字依次编号为：0、1、2、么16385号物理块的使用情况在位示图中的第（25）个字中描述：如果磁盘的容量为1000GB，那么位示图需要（26）个字来表示。（25）A．一128（26）A．1200答案：CDB．256B．3200C．512C．6400D．1024D．8000解析：在位示图中，一个物理块占1个字中的1位，第16385占到16386位（从0编号），16386/32：512余数2，可知，其在513个字中描述，但因为从0开始编号，是第512个字；磁盘容量1000GB，共1000GB/4MB=250*1024个物理块，需要250Kb表示，即250*1024bit/32bit=8000 | 子。',
       category = '系统架构设计师', plan_date = @today + INTERVAL 2 DAY, status = 1, article_id = NULL
WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '架构学习卡片 02' OR title = '操作系统知识' OR plan_date = @today + INTERVAL 2 DAY);
INSERT INTO learn_card (bootcamp_id, title, summary, content, category, plan_date, est_minutes, status, order_num)
SELECT @archBc, '操作系统知识', '操作系统知识', '## 第 1 页

操作系统知识历年真题考情：本章节每年都考3一5分左右第二版更新：严格来说在第二版教材上对应2．3．2，但是改版后的教材描述的太少了，只有基本概念，而根据历年真题来看，还是需要掌握原有的全部内容。进程管理操作系统概述进程组成和状态前趋图进程同步与互斥进程调度死锁线程存储管理分区存储管理分页存储管理分段存储管理段页式存储管理设备管理设备管理概述丨/0软件设备管理技术操作系统概述文件管理文件管理概述索引文件结构文件目录文件存储空间管0操作系统定义：能有效地组织和管理系统中的各种软/硬件资源，合理地组织计算机系统工作流程，控制程序的执行，并且向用户提供一个良好的工作环境和友好的接口。0操作系统有三个重要的作用第一，管理计算机中运行的程序和分配各种软硬件资源；第二，为用户提供友善的人机界面。第三，为应用程序的开发和运行提供一个高效率的平台操作系统的4个特征是并发性、共享性、虚拟性和不确定性

## 第 2 页

11操作系统概述0操作系统的功能进程管理。实质上是对处理机的执行“时间”进行管理，采用多道程序等技术将CPU的时间合理地分配给每个任务，主要包括进程控制、进程同步、进程通信和进程调度。（2）文件管理。主要包括文件存储空间管理、目录管理、文件的读/写管理和存取控制。（3）存储管理。存储管理是对主存储器“空间”进行管理，主要包括存储分配与回收、存储保护、地址映射（变换）和主存扩充。（4）设备管理。实质是对硬件设备的管理，包括对输入/输出设备的分配、启动、完成和回收。作业管理。包括任务、界面管理、人机交互、图形界面、语音控制和虚拟现实等。操作系统概述操作系统的分类：0批处理操作系统单道批处理和多道批处理（主机与外设可并行）。0分时操作系统一个计算机系统与多个终端设备连接。将CPU的工作时间划分为许多很短的时间片，轮流为各个终端的用户服务。令实时操作系统．实时是指计算机对于外来信息能够以足够快的速度进行处理，并在被控对象允许的时间范围内做出快速反应。实时系统对交互能力要求不高，但要求可靠性有保障。0网络操作系统．是使联网计算机能方便而有效地共享网络资源，为网络用户提供各种服务的软件和有关协议的集合。三种模式：集中模式、客户端/服务器模式、对等模式。令分布式操作系统．分布式计算机系统是由多个分散的计算机经连接而成的计算机系统，系统中的计算机无主、次之分，任意两台计算机可以通过通信交换令微型计算机操作系统：简称微机操作系统，常用的有Windows,MacLinuxo

## 第 3 页

12操作系统概述0嵌入式操作系统主要特点：微型化。从性能和成本角度考虑，希望占用的资源和系统代码量少，如内存少、字长短、运行速度有限、能源少（用微小型电池）（2）可定制。从减少成本和缩短研发周期考虑，要求嵌入式操作系统能运行在不同的微处理器平台上，能针对硬件变化进行结构与功能上的配置，以满足不同应用需要。（3）实时性。嵌入式操作系统主要应用于过程控制、数据采集、传输通信、多媒体信息及关键要害领域需要迅速响应的场合，所以对实时性要求较高。（4）可靠性。系统构件、模块和体系结构必须达到应有的可性，对关键要害应用还要提供容错和防故障措施。易移植性。为了提高系统的易移植性，通常采用硬件抽象层和板级支撑包的底层设计技术。0嵌入式系统初始化过程按照自底向上、从硬件到软件的次序依次为：片级初始化兮板级初始化兮系统初始化进程组成和状态令进程的组成．进程控制块PCB（唯一标志）、程序（描述进程要做什么）、数据（存放进程执行时所需数据）。令进程基础的状态是下左图中的三态图。需要熟练掌握左下图中的进程三态之间的转换运行被度等待某事件终止等待某事件运行时闫片到阝且塞时《可片到就绪等待的事件被瞓度就绪阻塞等待的事发生新建

## 第 4 页

考试真题在单处理机系统中，采用先来先服务调度算法。系统中有4个进程P1、P2、P3、P4（假设进程按此顺序到达），其中PI为运行状态，P2为就绪状态，P3和P4为等待状态，且P3等待打印机，P4等待扫描仪。若PI（），则PI、P2、P3和P4的状态应分别为（）A．时间片到A．等待、绪、等待和等待c．就绪、运行、等待和等待答案：ACB．释放了扫描仪c释放了打印机B．运行、就绪、运行和等待D．就绪、就绪、等待和运行D．已完成解析：PI处于运行状态，那么对应于它的操作就是时间片到，PI进入就绪状态。而此时，P3和P4都处于等待状态，都在等待除了CPU之外的其他事物，它们等待的事物并没有到，所以还是处于等待状态，或阻塞状态。P2此时是就绪状态，获得了PI释放的CPU，进入运行状态。3前趋图令用来表示哪些任务可以并行执行，哪些任务之间有顺序关系，具体如下图：可知，ABc可以并行执行，但是必须ABc都执行完后，才能执行D，这就确定了任务间的并行、任务间的先后顺序两点ABCD

## 第 5 页

3进程资源图0用来表示进程和资源之间的分配和请求关系，如下图所示：RI00PI0p代表进程，R代表资源，R方框中有几个圆球就表示有几个这种资源，在上图中，RI指向PI，表示RI有一个资源已经分配给了PI，PI指向R2，表示PI还需要请求一个R2资源才能执行。令阻塞节点：某进程所请求的资源已经全部分配完毕无法获取所需资源，该进程被阻塞了无法继续。如上图中P2。0非阻塞节点：某进程所请求的资源还有剩余，可以分配给该进程继续运行。如上图中PI、P300当一个进程资源图中所有进程都是阻塞节点时，即陷入死锁状态考试真题在如下所示的进程资源图中，（）；该进程资源图是（）。A．PI、P2、P3都是阻塞节点B．PI是阻塞节点、P2、P3是非阻塞节点cPI、P2是阻塞节点、P3是非阻塞节点D．PI、P2是非阻塞节点、P3是阻塞节点A．可以化简的，其化简顺序为PI分P2P3B可以化简的，其化简顺序为P3分PI兮P2c可以化简的，其化简顺序为P2兮PI分P3RI00000 ℃ 00R3D．不可以化简的，因为PI、P2、P3申请的资源都不能得到满足答案：c进程资源图化简的方法是：先看系统还剩下多少资源没分配，再看有哪些进程是不阻塞的，接着把不阻塞的进程的所有边都去掉，形成一个孤立的点，再把系统分配给这个进程的资源回收回来，这样，系统剩余的空闲资源便多了起来，接着又去看看剩下的进程有哪些是不阻塞的，然后又把它们逐个变成孤立的占最后，所有的资源和进程都变成孤立的点图中P3是不阻塞的，故P3为、、0化简图的开始，把P3孤立，再回收分配给他的资源，可以看到PI也变为不阻塞节点了，故P3、PI、P2是可以的。

## 第 6 页

44进程同步与互斥令临界资源：各进程间需要以互斥方式对其进行访问的咨丿、//、00临界区：指进程中对临界资源实施操作的那段程序本质是一段程序代码。令互斥：某资源（即临界资源）在同一时间内只能由一个任务单独使用，使用时需要加锁，使用完后解锁才能被其他任务使用；如打印机。令同步．多个任务可以并发执行，只不过有速度上的差异，在一定情况下停下等待，不存在资源是否单独或共享的问题；如自行车和汽车0互斥信号量：对临界资源采用互斥访问，使用互斥信号量后其他进程无法访问初值为1。令同步信号量：对共享资源的访问控制，初值一般是共享资源的数量进程同步与互斥令p操作：申请资源，s=s-l,若s > ：0，则执行p操作的进程继续执行；若s < 0，则置该进程为阻塞状态（因为无可用资源），并将其插入阻塞队列。0v操作：释放资源，s=S+1，若s > 0，则执行v操作的进程继续执行；若s < ：0，则从阻塞状态唤醒一个进程，并将其插入就绪队列（此时因为缺少资源被p操作阻塞的进程可以继续执行），然后执行v操作的进程继续。P操作S < 0进程队列V操作

## 第 7 页

4进程同步与互斥0经典问题：生产者和消费者的问题三个信号量：互斥信号量so（仓库独立使用权）数），同步信号量S2（仓库商品个数）同步信号量SI（仓库空闲个生产者流程：生产一个商品sP(SO)P(SI)将商品放入仓库中V(S2)V(SO)考试真题消费者流程：P(SO)P(S2)取出一个商品V(SI)V(SO)若用pv操作控制进程PI、P2、P3、P4和P5并发执行的过程，则需要设置5个信号SI、S2、S3、S4和S5，且信号量SI、S5的初值都等于零。下图中a和b处应分别填（26）；c和d处应分别填写（27）；e和f处应分别填写（28）26、Ac27、AC28、Ac答案：CBv(SI)P(S2)和v(S3)BP(SI)v(S2)和v(S3)v(SI)v(S2)和v(S3)DP(SI)P(S2)和v(S3)P(S2)和P(S4)B．P(S2)和v(S4)V(S2)和P(S4)D．v(S2)和v(S4)P(S4)和v(S4)v(S5)B．V(S5)和P(S4)P(S5)v(S3)和v(S4)v(S5)DP(S3)和P5SS解析：这种题型常考，并且也很简单。五个信号量对应前趋图上五根连线，如下图．、52P3

## 第 8 页

考试真题进程PI、P2、P3、P4、P5和P6的前趋图如下所示，若用pv操作控制这6个进程的同步与互斥的程序如下，那么程序中的空．和空@处应分别为（）；空O和空@处应分别为（）；空和空处应分别为（）。正义信号量SIS2.S3：S4；SS；S6下7S8:semaphoreSI: S2：一 ‰ S3到 〕 ，S4到后S5．0S5: ：到 〕 ，S8Cobegin甲roPIPfocesP2PfocessP3ProP4，PfocessPSProcessP6P2P3A.v(SI)v(S2)和P(S2)c.v(SI)v(S2)和P(SI)A.v(S3)和v(S5)v(S6)c.v(S3)和P(S5)P(S6)c.P(S6)和P(S7)P(S8)答案：CB5PI执行endccend.进程调度begLt1执行V《S3 〕 V（S4)begzn甲62： 〕 P3执行《teginBeginP《S4）P5执行（55冫B.P(SI)P(S2)和v(S2)D.P(SI)P(S2)和v(SI)B.P(S3)和v(S5)v(S6)D.P(S3)和(S5)P(S6)B.v(S6)和v(S7)v(S8)D.v(S7)和P(S7)P(S8)0进程调度方式是指当有更高优先级的进程到来时如何分配CPU分力可剥夺和不可剥夺两种，可剥夺指当有更高优先级进程到来时，强行将正在运行进程的CPU分配给高优先级进程；不可剥夺是指高优先级进程必须等待当前进程自动释放CPUO0在某些操作系统中，一个作业从提交到完成需要经历高、中、低三级调度。（1）高级调度。高级调度又称“长调度，“作业调度”或“接纳调度”，它决定处于输入池中的哪个后备作业可以调入主系统做好运行的准备，成为一个或一组就绪进程。在系统中一个作业只需经过一次高级调度。（2）中级调度。中级调度又称“中程调度”或“对换调度”，它决定处于交换区中的哪个就绪进程可以调入内存，以便直接参与对CPU的竞争。（3）低级调度。低级调度又称“短程调度”或“进程调度”，它决定处于内存中的哪个就绪进程可以占用CPU。低级调度是操作系统中最活跃、最重要的调度程序，对系统的影响很大。

## 第 9 页

56进程调度调度算法：令先来先服务FCFS．先到达的进程优先分配CPU。用于宏观调度。令时间片轮转．分配给每个进程CPU时间片，轮流使用CPIJ，每个进程时间片大小相同，很公平，用于微观调度。0优先级调度．每个进程都拥有一个优先级，优先级大的先分配CPIJ。0多级反馈调度：时间片轮转和优先级调度结合而成，设置多个就绪队列13“.n，每个队列分别赋予不同的优先级，分配不同的时间片长度；新进程先进入队列1的末尾，按FCFS原则，执行队列1的时间片；若未能执行完进程，则转入队列2的末尾，如此重复。最高优先级队列程次高优先级队列低优先级队列就绪进程降低优先级CPV运行结束馓鞘进程死锁0当一个进程在等待永远不可能发生的事件时，就会产生死锁，若系统中有多个进程处于死锁状态，就会造成系统死锁。令死锁产生的四个必要条件资源互斥、每个进程占有资源并等待其他盗溽系统不能剥夺进程资源、进程资源图是一个环路死锁产生后，解决措施是打破四大条件，有下列方法：0死锁预防．采用某种策略限制并发进程对于资源的请求，破坏死锁产生的四个条件之一，使系统任何时刻都不满足死锁的条件。令死锁避免：一般采用银行家算法来避免，银行家算法，就是提前计算出一条不会死锁的资源分配方法，才分配资源，否则不分配资源，相当于借贷，考虑对方还得起才借钱，提前考虑好以后，就可以避免死锁。令死锁检测：允许死锁产生，但系统定时运行一个检测死锁的程序，若检测到系统中发生死锁，则设法加以解除。令死锁解除．即死锁发生后的解除方法，如强制剥夺资源，撤销进程等。0死锁资源计算：系统内有n个进程，每个进程都需要R个资源，那么其发生死锁的最大资源数为n*（R一1）。其不发生死锁的最小资源数为n*（R一1）+1。

## 第 10 页

考试真题某系统中有3个并发进程竞争资源R，每个进程都需要5个R，那么至少有0个R，才能保证系统不会发生死锁。A．12B．13C．14D．15解析：每个进程需要5个R才能执行，则当每个进程都只有4个R时是死锁最坏的情况，即3*4=12个资源是死锁发生的最大资源数，再加1就能保证不发生死锁，因此是13．假设系统中有n个进程共享3台打印机，任一进程在任一时刻最多只能使用1台打印机。若用pv操作控制n个进程使用打印机，则相应信号量s的取值范围为（）；若信号量s的值为一3，则系统中有（）个进程等待使用打印机。A．0，一1，C．1，0，一1，答案：B考试真题B．3，2，1，D，2，1，0，0，一1，一1，D.3银行家算法真题：假设系统中有三类互斥资源RI、R2和R3，可用资源数分别为10、5和3。在T0时刻系统中有PI、P2、P3、P4和P5五个进程，这些进程对资源的最大需求和已分配资源数如下表所示，此时系统剩余的可用资源数分别为（27）。如果进程按（28）序列执行，那么系统状态是安全的。（27）A．1、1和0B．1、1和1（28）A.P1—P2—P4—P5—P3C．P4—P2—P1—P5—P3C．2、1和0D．2、0禾日1B．P5—P2—P4—P3—P1D．P5—P1—P4—P2—P3已分配资源数答案：DB资源程P3P4P5最大需求量RI53632R2132131R310121RI12311R21111IR310010

## 第 11 页

71线程令传统的进程有两个属性：可拥有资源的独立单位；可独立调度和分配的基本单位令引入线程的原因是进程在创建、撤销和切换中，系统必须为之付出较大的时空开销，故在系统中设置的进程数目不宜过多，进程切换的频率不宜太高，这就限制了并发程度的提高。引入线程后，将传统进程的两个基本属性分开，线程作为调度和分配的基本单位，进程作为独立分配资源的单位。用户可以通过创建线程来完成任务，以减少程序并发执行时付出的时空开销。令线程是进程中的一个实体，是被系统独立分配和调度的基本单位。线程基本上不拥有资源，只拥有一点运行中必不可少的资源（如程序计数器、一组寄存器和栈），它可与同属一个进程的其他线程共享进程所拥有的全部资源，例如进程的公共数据、全局变量、代码、文件等资源，但不能共享线程独有的资源如线程的栈指针等标识数据。分区存储管理0所谓分区存储组织，就是整存，将某进程运行所需的内存整体一起分配给匕，然后再执行。有三种分区方式：0固定分区：静态分区方法，将主存分为若干个固定的分区，将要运行的作业装配进去，由于分区固定，大小和作业需要的大小不同，会产生内部碎片。0可变分区：动态分区方法，主存空间的分区是在作业转入时划分，正好划分为作业需要的大小，这样就不存在内部碎片，但容易将整片主存空间切割成许多块，会产生外部碎片。可变分区的算法如下：0系统分配内存的算法有很多，如下图所示，根据分配前的内存情况，还需要分配9K空间，对不同算法的结果介绍如下：0可重定位分区．可以解决碎片问题，移动所有已经分配好的区域，使其成为一个连续的区域，这样其他外部细小的分区碎片可以合并为大的分区，满足作业要求。只在外部作业请求空间得不到满足时进行。

## 第 12 页

分区存储管理0首次适应法：按内存地址顺序从头查找，找到第一个 > ：9K空间的空闲块，即切割9K空间分配给进程。令最佳适应法：将内存中所有空闲内存块按从小到大排序，找到第一个 > ：9K空间的空闲块，切割分配，这个将会找到与9K空间大小最相近的空闲块。0最差适应法：和最佳适应法相反，将内存中空闲块空间最大的，切割9K空间分配给进程，这是为了预防系统中产生过多的细小空闲块。令循环首次适应法：按内存地址顺序查找，找到第一个 > ：9K空间的空闲块，而后若还需分配，则找下一个，不用每次都从头查找，这是与首次适应法不同的31121211地方分配前最差适应法循环首次适应法最什适应法首次适应法分页存储管理逻辑页分为页号和页内地址，页内地址就是物理偏移地址，而页号与物理块号并非按序对应的，需要查询页表，才能得知页号对应的物理块号，再用物理块号加上偏移地址才得出了真正运行时的物理地址。优点：利用率高，碎片小，分配及管理简单。缺点：增加了系统开销，可能产生抖动现象页表地址寄存器页表长度寄存器页号4页号0页内地址页号013456页表物理块号6915718若飞页号，则地址越界15页内地址256256逻辑地址物理地址

## 第 13 页

22分页存储管理页面置换算法0最优算法：OPT，理论上的算法，无法实现，是在进程执行完后进行的最佳效率计算，用来让其他算法比较差距。原理是选择未来最长时间内不被访问的页面置换，这样可以保证未来执行的都是马上要访问的。0先进先出算法：FIFO，先调入内存的页先被置换淘汰，会产生抖动现象，即分配的页数越多，缺页率可能越多（即效率越低）令最近最少使用：LRU，在最近的过去，进程执行过程中，过去最少使用的页面被置换淘汰，根据局部性原理，这种方式效率高，且不会产生抖动现象，使用大量计数器，但是没有LFU多。令淘汰原则：优先淘汰最近未访问的，而后淘汰最近未被修改的页面。分页存储管理快表0是一块小容量的相联存储器，由快速存储器组成，按内容访问，速度快且可以从硬件上保证按内容并行查找，一般用来存放当前访问最频繁的少数活动页面的页号0快表是将页表存于cache中；慢表是将页表存于内存上。慢表需要访问两次内存才能取出页，而快表是访问一次cache和一次内存，因此更快。

## 第 14 页

考试真题某计算机系统页面大小为4K，若进程的页面变换表如下所示，逻辑地址为十六进制1D16H。该地址经过变换后，其物理地址应为十六进制0。页号0123B.3D16H物理块号346D.6D16HA，1024H答案：BC.4D16H解析：页面大小为4K，则页内偏移地址为12位，才能表示4K大小空间；由此，可知逻辑地址1D16H的低12位D16H为偏移地址，高4位1为逻辑页号，在页表中对应物理块号3，因此物理地址为3D16H。考试真题某进程有4个页面，页号为0、3，页面变换表及状态位、访问位和修改位的含义如下图所示，若系统给该进程分配了3个存储块，当访问前页面1不在内存时，淘汰表中页号为（）的页面代价最小。号贝幀号态位访阿位修改位0123A.O答案：D632101110111010．不在内存状态位含又 { “1在内存未访问过访同位含文 { 。1访问过木修改过修改位含义“1修改过D.3解析：根据局部性原理，应该优先淘汰最近未被访问过的，而后淘汰最近未被修改过的，由页表可知，023最近都被访问过，而只有3最近未被修改过，应该淘汰3。然而其实这种题目，就算不知道上述原理，也能做出，答案只有一个，肯定是与其他不同的，具有唯一性的一个，在023中，02的访问位和修改位一样，只有3不同，答案就是3．

## 第 15 页

3分段存储管理令将进程空间分为一个个段，每段也有段号和段内地址，与页式存储不同的是，每段物理大小不同，分段是根据逻辑整体分段的，因此，段表也与页表的内容不同，页表中直接是逻辑页号对应物理块号，而下图所示，段表有段长和基址两个属性，才能确定一个逻辑段在物理段中的位置。3116巧0段号了0优点：多道程序共享内存，各段程序修改互不影响。0缺点：内存利用率低，内存碎片浪费大。段内止d段表寄器段号s段长 £ 基址01234地址越界逻地址段号&段内地址刁物理地址考试真题设某进程的段表如下所示，逻辑地址（）可以转换为对应的物理地址。A（0，D（0，答案：1597）128）1597）128）（1，30）和（3，（1，30）和（3，（2，98）和（3，（2，98）和（4，1390）1390）1390）1066）段号0善123善解析：试题（46）的正确选项为B。因为0段的段长只有600，而逻辑地址（0，1597）中的1597已经越界，不能转换成逻辑地址，而选项A和选项c中都包含逻辑地址（0，597）所以是错误的。又因为4段的段长只有960，而逻辑地址（4，1066）中的1066已经越界，也不能转换成逻辑地址，而选项D中包含逻辑地址（4，1066）所以是错误的。基地址598864901327952。段长6005041002988960

## 第 16 页

41段页式存储管理0对进程空间先分段，后分页，具体原理图和优缺点如下：优点：空间浪费小、存储共享容易、存储保护容易、能动态链接。缺点：由于管理软件的增加，复杂性和开销也随之增加，需要的硬件以及占用的内容也有所增加，使得执行速度大大下降。段号段内页号萨页内地址w段表寄存器段表起始地址段表长度互段表01234地址越界逻辑地址段号s页表0123页号尹页内地址物理地址设备管理概述0设备是计算机系统与外界交互的工具，具体负责计算机与外部的输入/输出工作，所以常称为外部设备（简称外设）。在计算机系统中，将负责管理设备和输入/输出的机构称为系统。因此，系统由设备、控制器、通道（具有通道的计算机系统）、总线和丨/o软件组成。0设备的分类．按数据组织分类：块设备、字符设备。按照设备功能分类：输入设备、输出设备、存储设备、网络联网设备、供电设备。资源分配角度分类：独占设备、共享设备和虚拟设备。数据传输速率分类．低速设备、中速设备、高速设备。令设备管理的任务是保证在多道程序环境下，当多个进程竞争使用设备时定的策略分配和管理各种设备，控制设备的各种操作，完成设备与主存之间的数据交换。令设备管理的主要功能是动态地掌握并记录设备的状态、设备分配和释放、缓冲区管理、实现物理]/0设备的操作、提供设备使用的用户接口及设备的访问和控制。

## 第 17 页

23丨/0软件0设备管理软件的所有层次及每一层功能如下图：令实例：当用户程序试图读一个硬盘文件时，需要通过操作系统实现这一操作。与设备无关软件检查高速缓存中有无要读的数据块，若没有，则调用设备驱动程序，向0硬件发出一个请求。然后，用户进程阻塞并等待磁盘操作的完成。当磁盘操作完成时，硬件产生一个中断，转入中断处理程序。中断处理程序检查中断的原因，认识到这时磁盘读取操作已经完成，于是唤醒用户进程取回从磁盘读取的信息，从而结束此次 | /0请求。用户进程在得到了所需的硬盘文件内容之，后继续运行。L/O请求层次用户进程设备无关软件设备驱动程序中断处理程序硬件L''O应答VO功能进行VO调用、格式化L/O、命名、保护、阻塞、緩冲、分配置设备寄存器，检查状态当VO结束时唤醒驱动程序执行VO操作设备管理技术令一台独占设备，在同一时间只能由一个进程使用，其他进程只能等待，且不知道什么时候打印机空闲，此时，极大的浪费了外设的工作效率。0引入SPOOLING（外围设备联机操作）技术，就是在外设上建立两个数据缓冲区，分别称为输入井和输出井，这样，无论多少进程，都可以共用这一台打印机，只需要将打印命令发出，数据就会排队存储在缓冲区中，打印机会自动按顺序打印，实现了物理外设的共享，使得每个进程都感觉在使用一个打印机，这就是物理设备的虚拟化。如下图所示：0作业1作业黠果输入设各输出设备预输入程序作业调度程序井管理程序缓输出程序输入井作业1信息作业n信息输出井作业1结果作结果

## 第 18 页

考试真题以下关于软件的叙述中，正确的是（）A、软件开放了操作实现的细节，方便用户使用 | /o设备B、软件隐藏了操作实现的细节，向用户提供物理接口c、丨/0软件隐藏了操作实现的细节，方便用户使用设备D、软件开放了丨/0操作实现的细节，用户可以使用逻辑地址访问设备答案：c解析：软件隐藏了底层复杂的实现细节，只提供接口供用户方便的使用。1文件管理概述令文件是具有符号名的、在逻辑上具有完整意义的一组相关信息项的集合。令信息项是构成文件内容的基本单位，可以是一个字符，也可以是一个记录，记录可以等长，也可以不等长。一个文件包括文件体和文件说明。文件体是文件真实的内容。文件说明是操作系统为了管理文件所用到的信息，包括文件名、文件内部标识、文件的类型、文件存储地址、文件的长度、访问权限、建立时间和访问时间等。0文件管理系统，就是操作系统中实现文件统一管理的一组软件和相关数据的集合，专门负责管理和存取文件信息的软件机构，简称文件系统。文件系统的功能包括按名存取；统一的用户接口；并发访问和控制；安全性控制；优化性能；差错恢复。0文件的类型：（1）按文件性质和用途可将文件分为系统文件、库文件和用户文件。（2）按信息保存期限分类可将文件分为临时文件、档案文件和永久文件。（3）按文件的保护方式分类可将文件分为只读文件、读/写文件、可执行文件和不保护文件（4）UNIX系统将文件分为普通文件、目录文件和设备文件（特殊文件）。

## 第 19 页

1文件管理概述0文件的逻辑结构可分为两大类：有结构的记录式文件；无结构的流式文件令文件的物理结构是指文件在物理存储设备上的存放方法，包括：（1）连续结构。连续结构也称顺序结构，它将逻辑上连续的文件信息（如记录）依次存放在连续编号的物理块上（2）链接结构。链接结构也称串联结构，它是将逻辑上连续的文件信息（如记录）存放在不连续的物理块上，每个物理块设有一个指针指向下一个物理块（3）索引结构。将逻辑上连续的文件信息（如记录）存放在不连续的物理块中系统为每个文件建立一张索引表。索引表记录了文件信息所在的逻辑块号对应的物理块号，并将索引表的起始地址放在与文件对应的文件目录项中。（4）多个物理块的索引表。索引表是在文件创建时由系统自动建立的，并与文件一起存放在同一文件卷上。根据一个文件大小的不同，其索引表占用物理块的个数不等，一般占一个或几个物理块。2．索引文件结构点三次间接索引物理盘块直接索引物理盘块物理盘块物理盘块二级间接索引物理盘块。物理盘块令如图所示，系统中有13个索引节点，0一9为直接索引，即每个索引节点存放的是内容，假设每个物理盘大小为4KB，共可存4KB*10：40KB数据；令10号索引节点为一级间接索引节点，大小为4KB，存放的并非直接数据，而是链接到直接物理盘块的地址，假设每个地址占4B，则共有1024个地址，对应1024个物理盘，可存1024*4KB=4096KB数据。0二级索引节点类似，直接盘存放一级地址，一级地址再存放物理盘快地址，而后链接到存放数据的物理盘块容量又扩大了一个数量级，为1024*1024*4KB数据。

## 第 20 页

考试真题设文件索引节点中有8个地址项，每个地址项大小为4字节，其中5个地址项为直接地址索引，2个地址项是一级间接地址索引，1个地址项是二级间接地址索引，磁盘索引块和磁盘数据块大小均为IKB，若要访问文件的逻辑块号分别为5和518，则系统应分别采用一27一一，而且可表示的单个文件最大长度是28KBO（27）A．直接地址索引和一级间接地址索引B.直接地址索引和二级间接地址索引c一级间接地址索引和二级间接地址索引D．一级间接地址索引和一级间接地址索引（28）A517B．1029答案：CDC．16513D．66053解析：亻衣题意，有5个地址项为直接地址索引，所以直接地址索引涉及到的逻辑块号为：0一4。2个地址项为一级间接索引，每个一级间接索引结点对应的逻辑块个数为：IKB/4B：256个。所以一级间接索引涉及到的逻辑块号为：5一516。二级间接索引所对应的逻辑块号即为：517以上。可表示的单个文件长度，首先计算直接地址索引，就是5个数据块，为5KB，而后一级间接地址索引，可表示256个数据块，即256KB，二级间接地址索引可存储IKB/4B：256个一级间接地址索引，每个一级间接地址索引又可存储256KB，因此是256*256KB，全部加起来共5+256*2+256*256：66053。3．文件目录ProgramDocumentC-progJava-progWangcom2dllflcfl_cfl-java0 」 a“myLmy2doc0文件控制块中包含以下三类信息：基本信息类、存取控制信息类和使用信息类。（1）基本信息类。例如文件名、文件的物理地址、文件长度和文件块数等。（2）存取控制信息类。文件的存取权限，像UNI × 用户分成文件主、同组用户和一般用户三类，这三类用户的读/写执行RWX权限。（3）使用信息类。文件建立日期、最后一次修改日期、最后一次访问的日期、当前使用的信息（如打开文件的进程数、在文件上的等待队列）等。0文件控制块的有序集合称为文件目录。令相对路径：是从当前路径开始的路径。0绝对路径：是从根目录开始的路径。令全文件名：绝对路径+文件名。要注意，绝对路径和相对路径是不加最后的文件名的，只是单纯的路径序列。

## 第 21 页

A.fault.swfB.flash\\fauIt.swfC.swshare\\fIash\\fauIt.swfD.\\swshare\\fIash\\fauIt.swfA.swshare\\fIash\\*Q\\flash\\ B.flash和 \\swshare\\flash\\ C.\\swshare\\fIash\\ 和flash\\ D.\\flash\\*Q\\swshare\\fIash\\ 答案：DB4考试真题若某文件系统的目录结构如下图所示，假设用户要访问文件Fau丨t．swf，且当前工作目录为swshare，则该文件的全文件名为0，相对路径和绝对路径分别为0。iebk.引1SkeyS00《s《e。0x0f《ash儲．引》SetupexeFault.swfmlink.vbs文件存储空间管理令文件的存取方法是指读/写文件存储器上的一个物理块的方法通吊有顺序存取和随机存取两种方法。顺序存取方法是指对文件中的信息按顺序亻衣次进行读/写；随机存取方法是指对文件中的信息可以按任意的次序随机地读/写。令文件存储空间的管理：（1）空闲区表。将外存空间上的一个连续的未分配区域称为“空闲区”。操作系统为磁盘外存上的所有空闲区建立一张空闲表，每个表项对应一个空闲区，适用于连续文件结构。序号1234第一个仝闲块号105仝闲块数5819状态可用可用可用未用

## 第 22 页

4文件存储空间管理（2）位示图。这种方法是在外存上建立一张位示图(Bitmap)，记录文件存储器的使用情况。每一位对应文件存储器上的一个物理块，取值0和1分别表示空闲和占用第0字节第1字节第2字节第3字节第n-l字节100100111111110111111001111101（3）空闲块链。每个空闲物理块中有指向下一个空闲物理块的指针，所有空闲物理块构成一个链表，链表的头指针放在文件存储器的特定位置上（如管理块中），不需要磁盘分配表，节省空间。（4）成组链接法。例如，在实现时系统将空闲块分成若干组，每100个空闲块为一组，每组的第一个空闲块登记了下一组空闲块的物理盘块号和空闲块总数。假如某个组的第一个空闲块号等于0，意味着该组是最后一组，无下一组空闲块。考试真题某文件管理系统采用位示图（bitmap）记录磁盘的使用情况。如果系统的字长为32位，磁盘物理块的大小为4MB，物理块亻衣次编号为：0、1、2、，位示图字依次编号为：0、1、2、么16385号物理块的使用情况在位示图中的第（25）个字中描述：如果磁盘的容量为1000GB，那么位示图需要（26）个字来表示。（25）A．一128（26）A．1200答案：CDB．256B．3200C．512C．6400D．1024D．8000解析：在位示图中，一个物理块占1个字中的1位，第16385占到16386位（从0编号），16386/32：512余数2，可知，其在513个字中描述，但因为从0开始编号，是第512个字；磁盘容量1000GB，共1000GB/4MB=250*1024个物理块，需要250Kb表示，即250*1024bit/32bit=8000 | 子。', '系统架构设计师', @today + INTERVAL 2 DAY, 20, 1, 3
FROM DUAL WHERE @archBc IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM learn_card c WHERE c.bootcamp_id = @archBc AND c.is_deleted = 0
      AND (c.title = '操作系统知识' OR c.plan_date = @today + INTERVAL 2 DAY)
  );
SET @archDay = (SELECT id FROM learn_card WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '操作系统知识' OR plan_date = @today + INTERVAL 2 DAY) LIMIT 1);
INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status)
SELECT c.id, '系统架构设计师·操作系统知识', 1, 2, 15, 1 FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM paper p WHERE p.name = '系统架构设计师·操作系统知识' AND p.is_deleted = 0);
SET @archPaper = (SELECT id FROM paper WHERE name = '系统架构设计师·操作系统知识' AND is_deleted = 0 LIMIT 1);
UPDATE paper SET question_total = 15, status = 1, paper_cate_id = (SELECT id FROM paper_cate WHERE name = '系统架构设计师' AND is_deleted = 0 LIMIT 1)
WHERE id = @archPaper;
UPDATE learn_card SET paper_id = @archPaper WHERE id = @archDay;
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构02-01', '操作系统的定义和四个特征是什么？它有哪几类主要功能？', '操作系统管理软硬件资源、组织工作流程并向用户提供接口。特征是并发、共享、虚拟和不确定。功能包括进程、文件、存储、设备和作业管理。', '', 0, '操作系统知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构02-01' AND q.is_deleted = 0);
UPDATE question SET intro = '操作系统的定义和四个特征是什么？它有哪几类主要功能？', answer = '操作系统管理软硬件资源、组织工作流程并向用户提供接口。特征是并发、共享、虚拟和不确定。功能包括进程、文件、存储、设备和作业管理。', question_type = 0,
       knowledge_point = '操作系统知识', exam_subject = '系统架构设计师'
WHERE name = '架构02-01' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第1题', 1 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构02-01' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构02-02', '批处理、分时、实时操作系统的服务方式有什么不同？', '批处理成批处理作业；分时把 CPU 时间切成很短的时间片，轮流服务多个终端；实时要求在被控对象允许的时间内尽快响应。', '', 0, '操作系统知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构02-02' AND q.is_deleted = 0);
UPDATE question SET intro = '批处理、分时、实时操作系统的服务方式有什么不同？', answer = '批处理成批处理作业；分时把 CPU 时间切成很短的时间片，轮流服务多个终端；实时要求在被控对象允许的时间内尽快响应。', question_type = 0,
       knowledge_point = '操作系统知识', exam_subject = '系统架构设计师'
WHERE name = '架构02-02' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第2题', 2 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构02-02' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构02-03', '进程由哪三部分组成？三态模型里运行、就绪、阻塞如何转换？', 'PCB、程序和数据。运行进程时间片到可回到就绪；等待事件则进入阻塞；事件完成后回到就绪，再被调度才能运行。', '', 0, '操作系统知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构02-03' AND q.is_deleted = 0);
UPDATE question SET intro = '进程由哪三部分组成？三态模型里运行、就绪、阻塞如何转换？', answer = 'PCB、程序和数据。运行进程时间片到可回到就绪；等待事件则进入阻塞；事件完成后回到就绪，再被调度才能运行。', question_type = 0,
       knowledge_point = '操作系统知识', exam_subject = '系统架构设计师'
WHERE name = '架构02-03' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第3题', 3 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构02-03' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构02-04', '前趋图用来表达什么？进程资源图里，什么情况下进程被阻塞？', '前趋图表示任务能否并行、谁必须先完成。某进程申请的资源已经分完、无法获得时，它就是阻塞节点。', '', 0, '操作系统知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构02-04' AND q.is_deleted = 0);
UPDATE question SET intro = '前趋图用来表达什么？进程资源图里，什么情况下进程被阻塞？', answer = '前趋图表示任务能否并行、谁必须先完成。某进程申请的资源已经分完、无法获得时，它就是阻塞节点。', question_type = 0,
       knowledge_point = '操作系统知识', exam_subject = '系统架构设计师'
WHERE name = '架构02-04' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第4题', 4 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构02-04' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构02-05', '临界资源、互斥和同步有什么区别？互斥信号量的初值通常是多少？', '临界资源一次只宜给一个进程用。互斥是对这类资源加锁独占；同步是协调进程推进速度，让该等的时候等待。互斥信号量初值一般为 1。', '', 0, '操作系统知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构02-05' AND q.is_deleted = 0);
UPDATE question SET intro = '临界资源、互斥和同步有什么区别？互斥信号量的初值通常是多少？', answer = '临界资源一次只宜给一个进程用。互斥是对这类资源加锁独占；同步是协调进程推进速度，让该等的时候等待。互斥信号量初值一般为 1。', question_type = 0,
       knowledge_point = '操作系统知识', exam_subject = '系统架构设计师'
WHERE name = '架构02-05' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第5题', 5 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构02-05' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构02-06', 'P、V 操作分别做什么？信号量变为负数时，该值的绝对值表示什么？', 'P 申请资源：信号量减 1，若结果小于 0 则阻塞。V 释放资源：信号量加 1，若结果不大于 0 则唤醒一个等待进程。信号量为负时，绝对值等于正在等待该资源的进程数。', '', 0, '操作系统知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构02-06' AND q.is_deleted = 0);
UPDATE question SET intro = 'P、V 操作分别做什么？信号量变为负数时，该值的绝对值表示什么？', answer = 'P 申请资源：信号量减 1，若结果小于 0 则阻塞。V 释放资源：信号量加 1，若结果不大于 0 则唤醒一个等待进程。信号量为负时，绝对值等于正在等待该资源的进程数。', question_type = 0,
       knowledge_point = '操作系统知识', exam_subject = '系统架构设计师'
WHERE name = '架构02-06' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第6题', 6 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构02-06' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构02-07', '生产者—消费者问题里，互斥信号量和两个同步信号量各管什么？', '互斥信号量保证仓库同一时刻只被一个进程使用；一个同步信号量记录空位数，另一个记录已有产品数。', '', 0, '操作系统知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构02-07' AND q.is_deleted = 0);
UPDATE question SET intro = '生产者—消费者问题里，互斥信号量和两个同步信号量各管什么？', answer = '互斥信号量保证仓库同一时刻只被一个进程使用；一个同步信号量记录空位数，另一个记录已有产品数。', question_type = 0,
       knowledge_point = '操作系统知识', exam_subject = '系统架构设计师'
WHERE name = '架构02-07' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第7题', 7 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构02-07' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构02-08', '可剥夺调度和不可剥夺调度有何不同？高级、中级、低级调度各决定什么？', '可剥夺调度允许更高优先级进程抢走 CPU；不可剥夺则要等当前进程自己释放。高级调度决定哪个作业进入系统，中级调度决定哪个就绪进程进入内存，低级调度决定哪个内存中的就绪进程获得 CPU。', '', 0, '操作系统知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构02-08' AND q.is_deleted = 0);
UPDATE question SET intro = '可剥夺调度和不可剥夺调度有何不同？高级、中级、低级调度各决定什么？', answer = '可剥夺调度允许更高优先级进程抢走 CPU；不可剥夺则要等当前进程自己释放。高级调度决定哪个作业进入系统，中级调度决定哪个就绪进程进入内存，低级调度决定哪个内存中的就绪进程获得 CPU。', question_type = 0,
       knowledge_point = '操作系统知识', exam_subject = '系统架构设计师'
WHERE name = '架构02-08' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第8题', 8 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构02-08' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构02-09', '死锁的四个必要条件是什么？n 个进程、每个进程需要 R 个同类资源时，保证不死锁至少要多少资源？', '互斥、占有并等待、不可抢占、循环等待。最大可能死锁的资源数是 n×(R−1)，再加 1 即可保证不死锁。', '', 0, '操作系统知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构02-09' AND q.is_deleted = 0);
UPDATE question SET intro = '死锁的四个必要条件是什么？n 个进程、每个进程需要 R 个同类资源时，保证不死锁至少要多少资源？', answer = '互斥、占有并等待、不可抢占、循环等待。最大可能死锁的资源数是 n×(R−1)，再加 1 即可保证不死锁。', question_type = 0,
       knowledge_point = '操作系统知识', exam_subject = '系统架构设计师'
WHERE name = '架构02-09' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第9题', 9 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构02-09' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构02-10', '引入线程的主要原因是什么？线程共享进程的哪些资源，自己通常只保留什么？', '进程创建、撤销和切换开销大，限制了并发。线程共享进程的代码、全局数据和文件等，自己保留程序计数器、寄存器和栈等运行必需信息。', '', 0, '操作系统知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构02-10' AND q.is_deleted = 0);
UPDATE question SET intro = '引入线程的主要原因是什么？线程共享进程的哪些资源，自己通常只保留什么？', answer = '进程创建、撤销和切换开销大，限制了并发。线程共享进程的代码、全局数据和文件等，自己保留程序计数器、寄存器和栈等运行必需信息。', question_type = 0,
       knowledge_point = '操作系统知识', exam_subject = '系统架构设计师'
WHERE name = '架构02-10' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第10题', 10 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构02-10' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构02-11', '固定分区和可变分区分别容易产生哪种碎片？首次适应、最佳适应、最差适应怎么选空闲块？', '固定分区大小固定，容易有内部碎片；可变分区按作业大小划分，容易留下外部碎片。首次适应从低地址找第一块够大的空闲区；最佳适应找最接近需求的空闲块；最差适应从最大空闲块里切。', '', 0, '操作系统知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构02-11' AND q.is_deleted = 0);
UPDATE question SET intro = '固定分区和可变分区分别容易产生哪种碎片？首次适应、最佳适应、最差适应怎么选空闲块？', answer = '固定分区大小固定，容易有内部碎片；可变分区按作业大小划分，容易留下外部碎片。首次适应从低地址找第一块够大的空闲区；最佳适应找最接近需求的空闲块；最差适应从最大空闲块里切。', question_type = 0,
       knowledge_point = '操作系统知识', exam_subject = '系统架构设计师'
WHERE name = '架构02-11' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第11题', 11 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构02-11' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构02-12', '分页地址如何变成物理地址？快表解决什么问题？OPT、FIFO、LRU 的置换思路各是什么？', '逻辑地址拆成页号和页内偏移，查页表得到物理块号，再拼上偏移。快表把常用页表项放在按内容查找的高速存储器里，减少查内存页表的次数。OPT 换出将来最久不用的页；FIFO 换出最早进入的页；LRU 换出最近最少使用的页。', '', 0, '操作系统知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构02-12' AND q.is_deleted = 0);
UPDATE question SET intro = '分页地址如何变成物理地址？快表解决什么问题？OPT、FIFO、LRU 的置换思路各是什么？', answer = '逻辑地址拆成页号和页内偏移，查页表得到物理块号，再拼上偏移。快表把常用页表项放在按内容查找的高速存储器里，减少查内存页表的次数。OPT 换出将来最久不用的页；FIFO 换出最早进入的页；LRU 换出最近最少使用的页。', question_type = 0,
       knowledge_point = '操作系统知识', exam_subject = '系统架构设计师'
WHERE name = '架构02-12' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第12题', 12 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构02-12' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构02-13', '分段和分页在划分依据、表项内容上有何不同？段页式先做什么再做什么？', '分页按固定大小的页划分，页表主要记录页号到物理块号；分段按逻辑意义划分，各段长度不同，段表要有段长和基址。段页式先分段，再把段内分成页。', '', 0, '操作系统知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构02-13' AND q.is_deleted = 0);
UPDATE question SET intro = '分段和分页在划分依据、表项内容上有何不同？段页式先做什么再做什么？', answer = '分页按固定大小的页划分，页表主要记录页号到物理块号；分段按逻辑意义划分，各段长度不同，段表要有段长和基址。段页式先分段，再把段内分成页。', question_type = 0,
       knowledge_point = '操作系统知识', exam_subject = '系统架构设计师'
WHERE name = '架构02-13' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第13题', 13 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构02-13' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构02-14', 'SPOOLING 如何把独占设备变成共享设备？文件的连续、链接、索引三种物理结构各怎么存放？', '在外设上设置输入井和输出井，进程把请求放入缓冲区，由系统按序使用真实设备，从而让多个进程感觉自己独占该设备。连续结构占用连续物理块；链接结构用不连续块并用指针串起来；索引结构为文件建索引表，记录各逻辑块对应的物理块。', '', 0, '操作系统知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构02-14' AND q.is_deleted = 0);
UPDATE question SET intro = 'SPOOLING 如何把独占设备变成共享设备？文件的连续、链接、索引三种物理结构各怎么存放？', answer = '在外设上设置输入井和输出井，进程把请求放入缓冲区，由系统按序使用真实设备，从而让多个进程感觉自己独占该设备。连续结构占用连续物理块；链接结构用不连续块并用指针串起来；索引结构为文件建索引表，记录各逻辑块对应的物理块。', question_type = 0,
       knowledge_point = '操作系统知识', exam_subject = '系统架构设计师'
WHERE name = '架构02-14' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第14题', 14 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构02-14' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构02-15', '位示图用什么表示一个物理块的占用情况？', '每一位对应一个物理块，用 0 和 1 表示空闲或占用。具体以 0 还是 1 表示占用，以实现约定为准；课件示例用 0、1 区分两种状态。', '', 0, '操作系统知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构02-15' AND q.is_deleted = 0);
UPDATE question SET intro = '位示图用什么表示一个物理块的占用情况？', answer = '每一位对应一个物理块，用 0 和 1 表示空闲或占用。具体以 0 还是 1 表示占用，以实现约定为准；课件示例用 0、1 区分两种状态。', question_type = 0,
       knowledge_point = '操作系统知识', exam_subject = '系统架构设计师'
WHERE name = '架构02-15' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第15题', 15 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构02-15' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '操作系统的四个特征是什么？', '并发、共享、虚拟、不确定。', '系统架构设计师', 1 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '操作系统的四个特征是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '并发、共享、虚拟、不确定。', exam_subject = '系统架构设计师', order_num = 1, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '操作系统的四个特征是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '进程由哪三部分组成？', '进程控制块 PCB、程序和数据。PCB 是进程的唯一标志。', '系统架构设计师', 2 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '进程由哪三部分组成？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '进程控制块 PCB、程序和数据。PCB 是进程的唯一标志。', exam_subject = '系统架构设计师', order_num = 2, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '进程由哪三部分组成？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '互斥信号量的初值通常是多少？', '1。', '系统架构设计师', 3 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '互斥信号量的初值通常是多少？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '1。', exam_subject = '系统架构设计师', order_num = 3, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '互斥信号量的初值通常是多少？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'P 操作发现资源不够时，进程会怎样？', '该进程被阻塞，并进入等待队列。', '系统架构设计师', 4 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'P 操作发现资源不够时，进程会怎样？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '该进程被阻塞，并进入等待队列。', exam_subject = '系统架构设计师', order_num = 4, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'P 操作发现资源不够时，进程会怎样？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '死锁的四个必要条件是什么？', '资源互斥、占有并等待、不可抢占、存在循环等待。', '系统架构设计师', 5 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '死锁的四个必要条件是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '资源互斥、占有并等待、不可抢占、存在循环等待。', exam_subject = '系统架构设计师', order_num = 5, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '死锁的四个必要条件是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '3 个进程各需要 5 个同类资源，至少多少个资源才能保证不死锁？', '13。最坏时每个进程先拿到 4 个，共 12 个，再多 1 个就能让某个进程继续。', '系统架构设计师', 6 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '3 个进程各需要 5 个同类资源，至少多少个资源才能保证不死锁？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '13。最坏时每个进程先拿到 4 个，共 12 个，再多 1 个就能让某个进程继续。', exam_subject = '系统架构设计师', order_num = 6, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '3 个进程各需要 5 个同类资源，至少多少个资源才能保证不死锁？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '线程和进程在资源、调度上如何分工？', '进程是资源分配单位；线程是调度单位，共享所属进程的资源。', '系统架构设计师', 7 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '线程和进程在资源、调度上如何分工？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '进程是资源分配单位；线程是调度单位，共享所属进程的资源。', exam_subject = '系统架构设计师', order_num = 7, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '线程和进程在资源、调度上如何分工？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '分页管理中，逻辑地址由哪两部分组成？', '页号和页内地址。页号查页表得到物理块号。', '系统架构设计师', 8 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '分页管理中，逻辑地址由哪两部分组成？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '页号和页内地址。页号查页表得到物理块号。', exam_subject = '系统架构设计师', order_num = 8, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '分页管理中，逻辑地址由哪两部分组成？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'FIFO 页面置换可能出现什么现象？', '分配的页框变多，缺页次数反而可能增加，即抖动一类的异常。', '系统架构设计师', 9 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'FIFO 页面置换可能出现什么现象？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '分配的页框变多，缺页次数反而可能增加，即抖动一类的异常。', exam_subject = '系统架构设计师', order_num = 9, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'FIFO 页面置换可能出现什么现象？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '段表比页表多记录什么关键信息？', '该段的长度和在内存中的起始地址。', '系统架构设计师', 10 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '段表比页表多记录什么关键信息？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '该段的长度和在内存中的起始地址。', exam_subject = '系统架构设计师', order_num = 10, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '段表比页表多记录什么关键信息？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'SPOOLING 技术做了什么？', '用输入井、输出井把独占外设虚拟成可共享设备。', '系统架构设计师', 11 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'SPOOLING 技术做了什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '用输入井、输出井把独占外设虚拟成可共享设备。', exam_subject = '系统架构设计师', order_num = 11, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'SPOOLING 技术做了什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '索引文件结构怎样找到数据块？', '先查文件的索引表，由表中记录的物理块号定位数据。', '系统架构设计师', 12 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '索引文件结构怎样找到数据块？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '先查文件的索引表，由表中记录的物理块号定位数据。', exam_subject = '系统架构设计师', order_num = 12, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '索引文件结构怎样找到数据块？' AND is_deleted = 0;

-- 03 数据库系统
UPDATE learn_card SET title = '数据库系统', summary = '数据库系统', content = '## 第 1 页

数据库系统历年真题考情：本章节每年都考3一5分左右。第二版更新：第二版教材上对应23，3及6，主要考点在6，这里一起合并到本章节视频中，从历年真题考点来看无变化，按本视频学习即可。主要改动在数据设计，至于增加的N。SQL在案例专题有，这里不新增。数据库基本概数据库系统三级模式一两级映数据库设计E-R模型关系模型关系代数规范化和并发控制函数亻衣赖键与约束范式模式分解并发控制封锁协议数据库系统数据库新技术数据库安全分布式数据库数据仓库反规范化技术大数据SQL语言0数据：是数据库中存储的基本对象，是描述事物的符号记录。数据的种类：文本、图形、图像、音频、视频、学生的档案记录、货物的运输情况等。令数据库DB：是长期存储在计算机内、有组织的、可共享的大量数据的集合。0数据库的基本特征：数据按一定的数据模型组织、描述和存储；可为各种用户共享；冗余度较小．数据独立性较高，易扩展。

## 第 2 页

1数据库系统0数据库系统DBS：是一个采用了数据库技术，有组织地、动态地存储大量相关数据，方便多用户访问的计算机系统。其由下面四个部分组成：数据库（统一管理、长期存储在计算机内的，有组织的相关数据的集合）硬件（构成计算机系统包括存储数据所需的外部设备）软件（操作系统、数据库管理系统及应用程序）人员（系统分析和数据库设计人员、应用程序员、最终用户、数据库管理员DBA)0数据库管理系统DBMS的功能实现对共享数据有效的组织、管理和存取。包括数据定义、数据库操作、数据库运行管理、数据的存储管理、数据库的建立和维护等。2．三级模式一两级映像用户A丨语訁+DM外模式用尸A2用户A3主语言主语訁+DML+DMI外部视图A用户田主唐訁+DM用尸B2语訁汾．DM外部视图B外模式/概念模式外模式/概念模式映像A由数据库管理员建立和维护概念模式内模式映像B数据库管理系统DBM概念视图概念模弋内模式映像数据厍（内部视图）令内模式．管理如何存储物理的数据，对应具体物理存储文令模式：又称为概念模式，就是我们通常使用的基本表，根据应用、需求将物理数据划分成一张张表。令外模式：对应数据库中的视图这个级别，将表进行一定的处理后再提供给用户使用令外模式一模式映像是表和视图之间的映射，存在于概念级和外部级之间，若表中数据发生了修改，只需要修改此映射，而无需修改应用程序。令模式一内模式映像．是表和数据的物理存储之间的映射，存在于概念级和内部级之间，若修改了数据存储方式，只需要修改此映射，而不需要去修改应用程序。

## 第 3 页

数据库设计当前和未来应用的据要求需求分析结构设计据理要求数据流图数据字典需求说明书用户的数据型（即与无关的概念型）转换规则、规范化理论辑经构设计卜关系模式视图．完整性约束及应用处理说明书S特性理设考试真题（1）需求分析：即分析数据存储的要求，产出物有数据流图、数据字典、需求说明书。获得用户对系统的三个要求：信息要求、处理要求、系统要求。（2）概念结构设计：就是设计E一R图，也即实体一联系图。工作步骤包括：选择局部应用、逐一设计分E一R图、E一R图合并。分E-R图进行合并时，它们之间存在的冲突主要有以下3类。0属性冲突。同一属性可能会存在于不同的分E一R图中。令命名冲突。相同意义的属性，在不同的分E一R图上有着不同的命名，或是名称相同的属性在不同的分E一R图中代表着不同的意义。0结构冲突。同一实体在不同的分E一R图中有不同的属性，同一对象在某一分E一R图中被抽象为实体而在另一分E一R图中又被抽象为属性。（3）逻辑结构设计：将E-R图，转换成关系模式。工作步骤包括：确定数据模型、将E-R图转换成为指定的数据模型、确定完整性约束和确定用户视图。（4）物理设计．步骤包括确定数据分布、存储结构和访问方式。（5）数据库实施阶段。根据逻辑设计和物理设计阶段的结果建立数据库，编制与调试应用程序，组织数据入库，并进行试运行。（6）数据库运行和维护阶段。数据库应用系统经过试运行即可投入运行，但该阶段需要不断地对系统进行评价、调整与修改。在数据库系统中，数据库的视图、基本表和存储文件的结构分别与（）对应；数据的物理独立性和数据的逻辑独立性是分别通过修改（）来完成的。A，模式、外模式、内模式c．外模式、模式、内模式B．模式、内模式、外模式D．外模式、内模式、模式A，模式与内模式之间的映像、外模式与模式之间的映像B．外模式与内模式之间的映像、外模式与模式之间的映像c．外模式与模式之间的映像、模式与内模式之间的映像D，外模式与内模式之间的映像、模式与内模式之间的映像答案：CA在数据库逻辑结构设计阶段，需要（）阶段形成的()作为设计依据。B概念结构设计c物理结构设计A.需求分析A程序文档、数据字典和数据流图。B．需求说明文档、程序文档和数据流图c需求说明文档、数据字典和数据流图D需求说明文档、数据字典和程序文档答案：AD．数据库运行和维护

## 第 4 页

数据模型0关系模型是二维表的形式表示的实体一联系模型，是将实体一联系模型转换而来的，经过开发人员设计的；令概念模型是从用户的角度进行建模的，是现实世界到信息世界的第一抽象，是真正的实体一联系模型。0网状模型表示实体类型及其实体之间的联系，一个事物和另外几个都有联系，形成一张网。0面向对象模型是采用面向对象的方法设计数据库，以对象为单位，每个对象包括属性和方法，具有类和继承等特点。0数据模型三要素：数据结构（所研究的对象类型的集合）、数据操作（对数据库中各种对象的实例允许执行的操作的集合）、数据的约束条件（一组完整性规则的集合）数据模型0用E一R图来描述概念数据模型，世界是由一组称作实体的基本对象和这些对象之间的联系构成的。0在E一R模型中，使用椭圆表示属性（一般没有）、长方形表示实体、菱形表示联系，联系的两端要填写联系类型，示例如下图所属员工部门理业务员

## 第 5 页

44数据模型0实体：客观存在并可相互区别的事物。可以是具体的人、事、物或抽象概念。如人、汽车、图书、账户、贷款。0弱实体和强实体：弱实体亻衣赖于强实体的存在而存在。令实体集：具有相同类型和共享相同属性的实体的集合，如学生、课程。0属性：实体所具有的特性。令属性分类：简单属性和复合属性；单值属性和多值属性；NULL属性；派生属性。0域：属性的取值范围称为该属性的域。0码（key)：唯一标识实体的属性集。0联系：现实世界中事物内部以及事物之间的联系，在E一R图中反映为实体内部的联系和实体之间的联系。0联系类型：一对一1：1、一对多1：N、多对多M：N。数据模型0两个以上实体型的联系：1两个以上实休型间1：n联系两个以上实体型间m：n联系

## 第 6 页

44数据模型0关系模型中数据的逻辑结构是一张二维表，由行列组成。用表格结构表达实体集，用外键标识实体间的联系。如下图：属性姓名2m5佣4王小明黄大鹏张文斌年龄192018性别女男女系名社会子商品学法律元组年级2005200520050优点：建立在严格的数学概念基础上；概念单一、结构简单、清晰，用户易懂易用；存取路径对用户透明，从而数据独立性、安全性好，简化数据库开发工作。0缺点：由于存取路径透明，查询效率往往不如非关系数据模型。数据模型一R模型转换为关系模型：每个实体都对应一个关系模式，联系分为三种．1：1联系中，联系可以放到任意的两端实体中，作为一个属性（要保证1：1的两端关联），也可以转换为一个单独的关系模式；1：N的联系中，联系可以单独作为一个关系模式，也可以在N端中加入1端实体的主键M：N的联系中，联必须作为一个单独的关系模式，其主键是M和N端的联合主键。

## 第 7 页

考试真题某本科高校新建教务管理系统，支撑各学院正常的教学教务管理工作。经过初步分析，系统中包含的实体有学院、教师、学生、课程等。考虑需要将本科学生的考试成绩及时通报给学生家长，新增家长实体；考虑到夜大、网络教育学生管理方式的不同，需要额外的管理数据，新增进修学生实体：规定一个学生可以选择多门课程，每门课程可以被多名学生选修；一个教师可以教授多门课程，一门课程只能被一名教师讲授。（）实体之间为多对多联系，（）属于弱实体对强实体的亻衣赖联系。A、学生、学院c、学生、课程A、家长、学生c、学生、学院答案：CAB、教师、学院D、教师、课程B、学生、教师D、教师、学院解析：一个学生可以选择多门课程，每门课程可以被多名学生选修，因此学生和课程是多对多。弱实体亻衣赖于强实体的存在而存在，只有学生存在，其家长信息才会存在，否则单独的家长信息无意义。考试真题54一56，部门、员工和项目的关系模式及它们之间的E一R图如下所示，其中关系模式中带实下划线的属性表示主键属性。图中：部门（部门代码，部门名称，电话）员工（员工代码，姓名，部门代码，联系方式，薪资）项目（项目编号，项目名称，承担任务）部门员工项目若部门和员工关系进行自然连接运算，其结果为（54）元关系。由于员工和项目之间的联系类型为（55），所以员工和项目之间的联系需要转换成一个独立的关系模式，该关系模式的主键是（56）（54）A．5（55）A．1对1B．1对多（56）A．（项目名称，员工代码）c.（项目名称，部门代码）答案：cC.7c．多对1D.8D．多对多B.（项目编号，员工代码）D.（项目名称，承担任务）

## 第 8 页

关系代数0并：结果是两张表中所有记录数合并，相同记录只显示一0交：结果是两张表中相同的记录。0差：SI一S2，结果是SI表中有而S2表中没有的那些记录。55/人。N00U01 № 的羽N00《0N00001 № 佣的N00004CandyJam51ns2（交 } SI．（差 〕 Snamecan句JamSdeptISSdept5SdeptISN00001N000川N00021N00001N03N000NOO佣8N021关系52SnameMaryTomSIU52（荇 } SnameMaryCandyToSdeptISSdept5关系代数0笛卡尔积：SI*S2，产生的结果包括S1和S2的所有属性列，并且SI中每条记录依次和S2中所有记录组合成一条记录，最终属性列为SI+S2属性列，记录数为SI*S2记录数。0投影：实际是按条件选择某关系模式中的某列，列也可以用数字表示。令选择：实际是按条件选择某关系模式中的某条记录。SI 〖 笛卡尔积）5n0N1N003N00004N00001N。08No凹21关糹SIMaryJam，关系 $ 2SnamekatterTornSdept5SdeptNo01NOD001N羽1No《廬00刂 〕 00meJ•mJamJam后丐SnamelamN：00100021蜘0的1N00008 〕 」 21No 〔 心01N《021N3MarVsnameISSdept

## 第 9 页

关系代数5C.60自然连接的结果显示全部的属性列，但是相同属性列只显示一/人，显示两个关系模式中属性相同且值相同的记录设有关系R、s如下左图所示，自然连接结果如下右图所示：刁bdBafCgdbCfd(b)关系sDgg(a)关系R考试真题（歆s）等价的关系代数表达式为（B>S.E给定关系R(A，B,C，D)和关系S(),D,E)，对其进行自然连接运算s后的属性列为（B.D.1,2，3，47(RXS)b '' 2， > ，7，A3=5A4=6（02 > 7 ^ 3=5 ^ 4=6(RXS))vC.0答案：BD解析：对R与s做自然联接运算时，联接条件为：R ℃ =s ℃ andR.D=S.DO运算结果会自动去重复列，所以结果的列为：A、B、c、D、E,一共5列。

## 第 10 页

11函数亻衣赖0给定一个 × ，能唯一确定一个Y，就称x确定Y，或者说Y依赖于x，例如Y=X*X函数。函数亻衣赖又可扩展以下两种规则：0部分函数依赖：A可确定c，（A，B）也可确定c，（A，B）中的一部分（即A)可以确定c，称为部分函数亻衣赖。0传递函数依赖：当A和B不等价时，A可确定B，B可确定c，则A可确定c，是传递函数亻衣赖；若A和B等价，则不存在传递，直接就可确定c。AB传递函数部分函数依賴函数依赖C令函数亻衣赖的公理系统（Armstr。ng）设关系模式R < IJ，F>,IJ是关系模式R的属性全集，F是关系模式R的一个函数亻衣赖集。对于R < U，F > 来说有以下的：0自反律：若YCXCU，则 × Y为F所逻辑蕴含0增广律：若x兮Y为F所逻辑蕴含，且匹U，则XZ+YZ为F所逻辑蕴含0传递律：若 × 兮Y和Y兮z为F所逻辑蕴含，则x分z为F所逻辑蕴含令合并规则：0伪传递率：分解规则：若 × 兮Y，若 × 兮Y，若 × 今Y， × 今z，则xYZ为F所蕴涵WY—>Z,则xw兮z为F所蕴涵zcy，则 × 兮z为F所蕴涵

## 第 11 页

23键与约束0超键：能唯一标识此表的属性的组合。0候选键：超键中去掉冗余的属性，剩余的属性就是候选键。令主键：任选一个候选键，即可作为主键。令外键．其他表中的主键0主属性：候选键内的属性为主属性，其他属性为非主属性。0实体完整性约束：即主键约束，主键值不能为空，也不能重复0参照完整性约束：即外键约束，外键必须是其他表中已经存在的主键的值，或者为空0用户自定义完整性约束：自定义表达式约束，如设定年龄属性的值必须在0到150之间。范式0第一范式INF关系中的每一个分量必须是一个不可分的数据项。通俗地说，第一范式就是表中不允许有小表的存在。比如，对于如下的员工表，就不属于第一范式：员工编号，。员工姓名，。王红出生目期、，19900908，薪资/月，，基本工资/月、，900补贴/月100所属部门·，100

## 第 12 页

33范式令实例：用一个单一的关系模式学生来描述学校的教务系统：学生（学号，学生姓名，系号，系主任姓名，课程号，成绩）0亻衣赖关系（学生一 > 学号，学生一 > 学生姓名，学生一 > 系号，系号． > 系主任姓名，学生一 > 课程号，学生，课程号）一 > 成绩）学号，201102《 '' 20110詣20110詣201103“201104。学生姓名张明、，王红．，王红王红李青，，所在系计算机系。计算机系．，计算机系计算机系。机械系系主任姓名，课程号章三早．0早．00章三王五4，0406@ 09成绩70“60“80范式0第二范式如果关系R属于INF于2NF。且每一个非主属性完全函数亻衣赖于任何一个候选码，则R属通俗地说，2NF就是在INF的基础上，表中的每一个非主属性不会亻衣赖复合主键中的某一个列。按照定义，上面的学生表就不满足2NF，因为学号不能完全确定课程号和成绩（每个学生可以选多门课）。将学生表分解为学生（学号，学生姓名，系编号，系名，系主任）选课（学号，课程号，成绩）。每张表均属于2NF。

## 第 13 页

33范式令第三范式在满足INF的基础上，表中不存在非主属性对码的传递依赖。继续上面的实例，学生关系模式就不属于3NF，因为学生无法直接决定系主任和系名，是由学号一 > 系编号，再由系编号一 > 系主任，系编号一 > 系名，因此存在非主属性对主属性的传递亻衣赖，将学生表进一步分解为：学生（学号，学生姓名，系编号）系（系编号，系名，系主任）选课（学号，课程号，成绩）每张表都属于3NF。范式在第三范式的基础上进一步消除主属性对于码的部分函数0BC范式BCNF,是指依赖和传递亻衣赖0通俗的来说，就是在每一种情况下，每一个依赖的左边决定因素都必然包含候选键，如下：0上图中，候选键有两种情况：组合键(),T)或者(),J)，依赖集为 {SJ—T，T—J)，可知，STJ三个属性都是主属性，因此其达到了3NF（无非主属性），然而，第二种情况，即(S，J)为候选键的时候，对于依赖T一〉J，T在这种情况不是候选键，即T一J的决定因素不包含任意候选码，因此上图不是BCNF。0要使上图关系模式转换为BCNF也很简单，只需要将依赖T一 > J变为TS一〉J即可，这样其左边决定因素就包含了候选键之一S。

## 第 14 页

考试真题A，只有1个候选关键字ACBc有2个候选关键字ACD和ABDA．0个非主属性和4个主属性c，2个非主属性和2个主属性给定关系模式R（U，F），U={A,B,C,D},F={AB->C,CD->B}O关系R（），且分别有（）B，只有1个候选关键字BCDD．有2个候选关键字ACB和BCDB．1个非主属性和3个主属性D，3个非主属性和1个主属性候选关键字的求法：根据依赖集，找出从未在右边出现过的属性，必然是候选键之一，以该属性为基础，根据亻衣赖集依次扩展，看能否遍历所有属性，将无法遍历的加入候选键中。答案：CA设有关系模式R(),N，M，L,Q)，其函数依赖集为F： { EN，EM->Q,M->L}O则关系模式R达到；该关系模式了A.INFB.2NFC.3NFD.BCNFA.无需进行分解，因为已经达到了3NFB．无需进行分解，因为已经达到了BCNFc尽管不存在部分函数亻衣赖，但还存在传递亻衣赖，所以需要进行分解D需要进行分解，因为存在冗余、修改操作的不一致性、插入和删除异常答案：AD4模式分解0范式之间的转换一般都是通过拆分属性，即模式分解，将具有部分函数亻衣赖和传递依赖的属性分离出来，来达到一步步优化，一般分为以下两种：0保持函数依赖分解对于关系模式R，有依赖集F，若对R进行分解，分解出来的多个关系模式，保持原来的依赖集不变，则为保持函数依赖的分解。另外，注意要消除掉冗余亻衣赖（如传递依赖）。令实例：设原关系模式R（A，B，c），亻衣赖集F（A一 > B，B->C,A->C)，将其分解为两个关系模式RI(A,B)和R2(B,C),此时RI中保持依赖A一 > B，R2保持亻衣赖B一 > c，说明分解后的RI和R2是保持函数亻衣赖的分解，因为A一 > c这个函数亻衣赖实际是一个冗余亻衣赖，可以由前两个亻衣赖传递得到，因此不需要管。

## 第 15 页

模式分解令保持函数亻衣赖的判断（补充，第2点不强求）1、如果F上的每一个函数依赖都在其分解后的某一个关系上成立，则这个分解是保持亻衣赖的（这是一个充分条件）。也即我们课堂上说的简单方法，看函数每个依赖的左右两边属性是否都在同一个分解的模式中。2、如果上述判断失败，并不能断言分解不是保持依赖的，还要使用下面的通用方法来做进一步判断。该方法的表述如下：算法二对F上的每一个仪阝使用T面的过程result:=a; while(result发生变化)doforeach分解后的Rit=(resuItnRi)+nRiresult=resultCJt假设关系模式R（U，F)，属性集U= { A，B，c)，函数亻衣赖集F： { AB，B+C)。若将其分解为p={R1()1，(I),R2（lJ2，F2）），其中UI： { A，B)U2={A，C}O那么，分解p（）A．有损连接但保持函数依赖B．既无损连接又保持函数依赖c．有损连接且不保持函数亻衣赖D无损连接但不保持函数依赖答案：D解析：首先，该分解，UI保持了依赖A一 > B，然而B一 > c没有保持，因此针对B一 > c需要用第2点算法来判断．result=B，resultnU1=B，B+=BC，BCnU1=B,resuIt=BUB=B,result没变，然后，resu比再禾口U2交是空，结束了，不保持函数依赖。注意，这里B+，+的意思是代表由B能够推导出的其他所有属性的集合，这里，B->C，因此B+=BCO4模式分解思考题0无损分解：分解后的关系模式能够还原出原关系模式，就是无损分解，不能还原就是有损。0当分解为两个关系模式，可以通过以下定理判断是否无损分解：定理：如果R的分解为p： { RI，R2 } ，F为R所满足的函数依赖集合，分解p具有无损连接性的充分必要条件是R1nR2． > （RI．R2）或者R1nR2． > （R2一RI）。0当分解为三个及以上关系模式时，可以通过表格法求解，如下：初始表如下有关系模式：成绩（学号，姓名，课程号，课程名，分数）函数攸赖．学号乛姓名课程号-课程名，（学号，课程号）一分数若将其分解为：成缋（学号，课程号，分数）学生（学号，姓名）课程（课程号．课程名）请思考该分解是否为无损分解？由于有：学号一姓名》所以．成绩（学号，课程号分数，姓名）由于有：课程号-课程名，，以成绩（学号，程号．分数，姓名，课程名）学号姓名课程号课程名分数学生根据学号-姓名，对上表进行处理，将 × &成符号；然后考虑课程号-课程名，将 × 改为得下表学号姓名课程号课程名分数学生课程从上图中可以看出，第1行已全部为》因此本次R分解是无损联接分解。

## 第 16 页

考试真题给定关系模式R < U，F>,U={A，B，c，D，E} ，选关键字为（），分解p： {RI(ABCE)A ℃ DB.ABDC.ACDD.ADEA，具有无损连接性，且保持函数亻衣赖B，不具有无损连接性，但保持函数亻衣赖c．具有无损连接性，但不保持函数亻衣赖D，不具有无损连接性，也不保持函数依赖答案：AD5则R的候并发控制令事务：由一系列操作组成，这些操作，要么全做，要么全不做，拥有四种特性，详解如下：（操作）原子性，要么全做，要么全不做。事务发生后数据是一致的，例如银行转账，不会存在A账户转（数据）一致性出，但是B账户没收到的情况。（执行）隔离性：任一事务的更新操作直到其成功提交的整个过程对其他事务都是不可见的，不同事务之间是隔离的，互不干涉。（改变）持续性：事务操作的结果是持续性的。0事务是并发控制的前提条件，并发控制就是控制不同的事务并发执行系统效率，但是并发控制中存在下面三个问题

## 第 17 页

56并发控制0丢失更新事务1对数据A进行了修改并写回，事务2也对A进行了修改并写回，此时事务2写回的数据会覆盖事务1写回的数据，就丢失了事务1对A的更新。即对数据A的更新会被覆盖。事务2读A，而后事务1对数据A进行了修改并写回，此时若事务20不可重复读再读A，发现数据不对。即一个事务重复读A两次，会发现数据A有误。0读脏数据事务1对数据A进行了修改后，事务2读数据A，而后事务1回滚，数据A恢复了原来的值，那么事务2对数据A做的事是无效的，读到了脏数据。令丢失更新0读A=10读A-IO @A=A．5写回A=A．8与回封锁协议令不可重复读TI0读A=20读B=30求和=50读A=20A+—A+50写A=700读A=70读B=30求和=100（验算不对）今读“脏”数据TI @读A=20A+-A+50写回70读A=70 @ROLLBACKA复为200 × 锁是排它锁（写锁）若事务T对数据对象A加上 × 锁，则只允许T读取和修改其他事务都不能再对A加任何类型的锁，直到T释放A上的锁。A，0s锁是共享锁（读锁）。若事务T对数据对象A加上s锁，则只允许T读取A，但不能修改A，其他事务只能再对A加s锁（也即能读不能修改），直到T释放A上的s锁。0共分为三级封锁协议，如下：一级封锁协议：事务在修改数据R之前必须先对其加x锁，直到事务结束才释放。可解决丢失更新问题。TI．对A加写锁00读A=10 @A=A巧写回0释放对A的写锁0T2对A加写锁等待等待等待i±A=5A=A-8写回释放对A的写锁

## 第 18 页

66封锁协议0二级封锁协议：一级封锁协议的基础上加上事务T在读数据R之前必须先对其加s锁，读完后即可释放s锁。可解决丢失更新、读脏数据问题。TIO对A加写锁 @ 读A=20 @R—A+50 @ 写回70 @ ROLLBACK．A恢复为20封锁协议T2对A加读锁等待等待读A=20释放对A的读锁事务结束才释放TI对A与B加S锁〈读锁）读A=20读B=30求和=502 @读A=20读30求和=50釋放对A和B的读锁0三级封锁协议：一级封锁协议加上事务T在读取数据R之前先对其加s锁，直到可解决丢失更新、读脏数据、数据重复读问题。T2对A加 × 锁（与锁）注：由于A已加了读锁，所以等待等待等待等荷等待读A=20A<—A+50与A=70释放对A的写锁

## 第 19 页

“当多个事务并发执行时，任一事务的更新操作直到其成功提交的整个过程对其他事务都是不可考试真题事务本身的不可顶算术溢出、违反存见的”，这一性质通常被称为事务的0。A原子性B．一致性c隔离性答案：cD．持久性若事务TI对数据DI加了共享锁，事务T2、T3分别对数据D2、D3加了排它锁，则事务TI对数据0；事务T2对数据0A.D2、D3加排它锁都成功c.D2加共享锁成功，D3加排它锁失败A.DI、D3加共享锁都失败c.DI加共享锁成功，D3如排它锁失败答案：DC1B.D2、D3加共享锁都成功D.D2、D3加排它锁和共享锁都失败B.DI、D3加共享锁都成功D.DI加排它锁成功，D3加共享锁失败数据库安全措施用户标识和鉴定存取控制密码存儲和传输视的户故障关系事务本身的可预期期故障系统故障介质故障说明最外层的安全保护后施，可以使用用户帐户、口令及随机数检验等方式对用户进行授权，包括操作类型（如查找、插入、删除、修改等动作）和数据对象（主要是数范围）的权限·对远程终端信息用密码传输贝图进行授权使用一一个专用文件或数据库，自动将用户对数据库的所有操作记录下来故障原因本身逻辑系统停止运转外存被陂坏解决方法在程序中预先设置RoIback语句由DBMS的恢复子系统过日志，胤消事务对数据库的修改回退到事务初始状态通常用检0点法一般使用日志重做业务

## 第 20 页

1数据库安全0静态转储：即冷备份，指在转储期间不允许对数据库进行任何存取、修改操作；优点是非常快速的备份方法、容易归档（直接物理复制操作）·缺点是只能提供到某一时间点上的恢复，不能做其他工作，不能按表或按用户恢复。令动态转储：即热备份，在转储期间允许对数据库进行存取、修改操作，因此，转储和用户事务可并发执行；优点是可在表空间或数据库文件级备份，数据库扔可使用，可达到秒级恢复；缺点是不能出错，否则后果严重，若热备份不成功，所得结果几乎全部无效。0完全备份：备份所有数据。令差量备份：仅备份上一次完全备份之后变化的数据。令增量备份：备份上一次备份之后变化的数据。令日志文件：在事务处理过程中，DBMS把事务开始、事务结束以及对数据库的插入、删除和修改的每一次操作写入日志文件。一旦发生故障，DBMS的恢复子系统利用日志文件撤销事务对数据库的改变，回退到事务的初始状态。2·分布式数据库全局外模式全局部念楔式局部局邰内板式局部数据库全局外式全局念楱式分片楱式分布模式念模局邰内模式局据库全局外模式峽像1像2部概念楔局部内式分布式数（增加的）集中式数据〈原有的）令局部数据库位于不同的物理位置，使用一个全局DBMS将所有局部数据库联网管理，这就是分布式数据库。令分片模式水平分片：将表中水平的记录分别存放在不同的地方。垂直分片：将表中的垂直的列值分别存放在不同的地方。令分布透明性分片透明性：用户或应用程序不需要知道逻辑上访问的表具体是如何分块存储的位置透明性．应用程序不关心数据存储物理位置的改变逻辑透明性：用户或应用程序无需知道局部使用的是哪种数据模型复制透明性：用户或应用程序不关心复制的数据从何而来

## 第 21 页

仓库技术持管理决策。面向主题：按照一定的主题域进行组织的。数据仓库是一个面向主题的、集成的、非易失的、且随时间变化的数据集合，用于支集成的：数据仓库中的数据是在对原有分散的数据库数据抽取、清理的基础上经过系统加工、汇总和整理得到的，必须消除源数据中的不一致性，以保证数据仓库内的信息是关于整个企业的一致的全局信息。相对稳定的：数据仓库的数据主要供企业决策分析之用，所涉及的数据操作主要是数据查询，旦某个数据进入数据仓库以后，一般情况下将被长期保留，也就是数据仓库中一般有大量的查询操作，但修改和删除操作很少，通常只需要定期的加载、刷新。反映历史变化：数据仓库中的数据通常包含历史信息，系统记录了企业从过去某一时点（如开始应用数据仓库的时点）到目前的各个阶段的信息，通过这些信息，可以对企业的发展历程和未来趋势做出定量分析和预测。仓库技术数据仓库的结构通常包含四个层次，如下图所示1．数据源：是数据仓库系统的基础，是整个系统的数据源泉。2．数据的存储与管理：是整个数据仓库系统的核心3．OLAP（联机分析处理）服务器：对分析需要的数据进行有效集成，按多维模型组织，以便进行多角度、多层次的分析，并发现趋势。4．前端工具．主要包括各种报表工具、查询工具、数据分析工具、数据挖掘工具以及各种基于数据仓库或数据集市的应用开发工具。0装载、新数棚源据仓厍数集市过0000p务器000淞0：DL服务器數仓库处系构查洵工具报表工具分工具数挖

## 第 22 页

3商业厶匕曰目匕4数据仓库技术田系统主要包括数据预处理、建立数据仓库、数据分析和数据展现四个主要阶段。·数据预处理是整合企业原始数据的第一步，它包括数据的抽取(Extraction)、转换(Transformation)和加载(Load)三个过程(ETL过建立数据仓库则是处理海量数据的基础；·数据分析是体现系统智能的关键，一般采用联机分析处理(OLAP)和数据挖掘两大技术。联机分析处理不仅进行数据汇总/聚集，同时还提供切片、切块、下钻、上卷和旋转等数据分析功能，用户可以方便地对海量数据进行多维分析。数据挖掘的目标则是挖掘数据背后隐藏的知识，通过关联分析、聚类和分类等方法建立分析模型，预测企业未来发展趋势和将要面临的问题；·在海量数据和分析手段增多的情况下，数据展现则主要保障系统分析结果的可视化。反规范化技术令反规范化技术规范化设计后，数据库设计者希望牺牲部分规范化来提高性能令采用反规范化技术的益处．降低连接操作的需求、降低外码和索引的数目，还可能减少表的数目，能够提高查询效率令可能带来的问题数据的重复存储浪费了磁盘空间；可能出现数据的完整性问题，为了保障数据的一致性，增加了数据维护的复杂性，会降低修改速度。令具体方法：（1）增加冗余列：在多个表中保留相同的列，通过增加数据冗余减少或避免查询时的连接操作。（2）增加派生列：在表中增加可以由本表或其它表中数据计算生成的列，减少查询时的连接操作并避免计算或使用集合函数。（3）重新组表：如果许多用户需要查看两个表连接出来的结果数据，则把这两个表重新组成一个表来减少连接而提高性能（4）水平分割表：根据一列或多列数据的值，把数据放到多个独立的表中，主要用于表数据规模很大、表中数据相对独立或数据需要存放到多个介质上时使用。（5）垂直分割表：对表进行分割，将主键与部分列放到一个表中，主键与其它列放到另一个表中，在查询时减少次数。

## 第 23 页

5大数据0特点：大量化、多样化、价值密度低、快速化。令大数据和传统数据的比较如下：传统数据GBä%TB级PB级或以上数据分析需求硬件平台现有数据的分析与检测深度分忻（关联分听、回旧分忻）高端服务器集群平台令要处理大数据，一般使用集成平台，称为大数据处理系统，其特征为：0高度可扩展性、高性能、高度容错、支持异构环境、较短的分析延迟、易用且开放的接口、较低成本、向下兼容性。考试真题为了保证数据库中数据的安全可靠和正确有效，系统在进行事务处理时，对数据的插入、删除或修改的全部有关内容先写入0；当系统正常运行时，按一定的时间间隔，把数据库缓冲区内容写入()；当发生故障时，根据现场数据内容及相关文件来恢复系统的状态。A索引文件B数据文件c．日志文件D．数据字典A索引文件B数据文件c日志文件D．数据字典答案：CB解析：在数据库中引入了日志文件，记录系统进行事务处理时的一切操作，但只记录操作内容，数据是存放在数据文件中，恢复现场时，依据日志文件可知有哪些操作，依据数据文件可知操作的数据是哪些。数据仓库中数据（）的特点是指数据一旦进入数据仓库后，将被长期保留并定期加载和刷新，可以进行各种查询操作，但很少对数据进行修改和删除操作。A，面向主题B，集成性c湘对稳定性D，反映历史变化答案：c

## 第 24 页

66SQL语言令SQL语言中的语法关键字，不区分大小写创建表createtable；指定主键primarykey()；指定外3tforelgnkey()；修改表altertable; 删除表droptable；索引index,视图view；SQL语言CREATETABLESnoCHAR(5)NOTNULLUNIQUE，SnameCHAR(30)UNIQUE，StatusCHAR(8)，CityCHAR(20)PRIMARYKEY(Sno)); ALTERTABLESADDZapCHAR(6); DROPTABLEStudentCREATEUNIQUEINDEXS-SNOONS(Sno); CREATEVIEWCS-STUDENT0数据库查询select...from...where；0分组查询groupby，分组时要注意se》ect后的列名要适应分组，having为分组查询附加条件．selectsno,avg(score)fromstudentgroupbysnohaving(avg(score)>60)更名运算as：select '' 子万，fromtl00字符串匹配丨ike，％匹配多个字符串，匹配任意一个字符串：select*fromt1wheresnamelike0数据库插入inseinto...values()：insertintOtlvalues(''a'',66)0数据库删除de丨etefrom...where: deletetlwheresno=4数据库忄务改update...set...where：updatetlsetsname=''aa'' wheresno=300排序orderby，默认为升序，降序要加关键字DESC：select*froorderbysnodescSELECT[ALLIDISTINCTJ< 目标列表达式， < 目标列表达式 > ]“，FROM < 表名或视图名丬， < 表名或视图名 > ][WHERE < 条件表达式 > ][GROUPBY < 列名1 >[HAVING< 条件表达式 > ]][ORDERBY < 列名2>[ASCIDESCJ“刂

## 第 25 页

60INTERSECT：才被选出。令MIN、AVG考试真题某销售公司数据库的零件关系p（零件号，零件名称，供应商，供应商所在地，库存量），函数亻衣赖集F： { 零件号零件名称，（零件号，供应商）库存量，供应商今供应商所在地 } 。零件关系p属于一54查询各种零件的平均库存量、最多库存量与最少库存量之间差值的SOL语句如下：SQL语言+DISTINCT：过滤重复的选项，只保留一条记录。0UNION：出现在两个SQL语句之间，将两个SQL语句的查询结果取或运算，即值存在于第一句或第二句都会被选出。对两个SQL语句的查询结果做与运算，即值同时存在于两个语句、MAX: 分组查询时的聚合函数SELECT零亻牛号，55FROMP5654、A．INFB．2NFC．3NFD4NF55、AAVG（库存量）AS平均库存量，MA × （库存量）一M库存量）AS差值B平均库存量ASAVG(库存量),差值ASMA × （库存量）一M库存量）cAVG库存量AS平均库存量，MA × 库存量一M丨N库存量AS差值D平均库存量ASAVG库存量，差值ASMA × 库存量一MIN库存量56、A．ORDERBY亻共应商c．GROUPBY供应商答．案：AAB．ORDERBY零亻牛．号D．GROUPBY零亻牛号解析：依题意，基于函数依赖集F，零件p关系中的（零件号，供应商）可决定零件p关系的所有属性，因此零件p关系的主键为（零件号，供应商）。又因为“（零件号，供应商）零件名称”，而“零件号兮零件名称”“供应商兮供应商所在地”，由此可知零件名称和供应商所在地都部分亻衣赖于码，所以关系模式PGINF。查询各种零件的平均库存量、最多库存量与最少库存量之间差值时，首先需要在结果列中的第一空缺处填入“AVG（库存量）AS平均库存量，MA × （库存量）一M | N（库存量）AS差值”。其次必须用分组语句按零件号分组，因第二空缺处应填入 "GROUPBY零件号”

## 第 26 页

若有关系R(ABCDE)和s（BCFG），则R和s自然连结运算后的属性列有（51）个，与表达式等价的SQL语句如下：SELECT（52）FROM（53）WHERE（54）且1，307 〔 0：（RooS））考试真题A.RCA（51）（52）（53）（54）答案：A.5A.A,R.C,F,GB.A,C,S.B,S.FC.7C.A,C,S.B,S ℃ C.RSD.9D.R.A,R.C,S.B,S ℃ D.R,SA.R.B=S.BANDR ℃ =S ℃ ANDR ℃ <S.BB.R.B=S.BANDR ℃ =S ℃ ANDR ℃ <S.FC.R.B=S.BORR ℃ =S ℃ ORR ℃ <S.BD.R.B=S.BORR ℃ =S ℃ ORR ℃ <S.F解析：自然连接后的属性列取两个表所有属性列，但相同属性列只显示一次，因此共7列；SELECT后是要查询显示的列，与投影且下标相同，将ABCDEFG七列从1开始编号，取第1，3，6，7列；FROM后面是要查询的表格，是R和s两张表，以逗号分开；WHERE后面是条件，自然连接取的是属性相同且值相同的记录，因此有R的B，c列与s的B，c列相等，表达式中的条件是第3列小于第6列，也加上。',
       category = '系统架构设计师', plan_date = @today + INTERVAL 3 DAY, status = 1, article_id = NULL
WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '架构学习卡片 03' OR title = '数据库系统' OR plan_date = @today + INTERVAL 3 DAY);
INSERT INTO learn_card (bootcamp_id, title, summary, content, category, plan_date, est_minutes, status, order_num)
SELECT @archBc, '数据库系统', '数据库系统', '## 第 1 页

数据库系统历年真题考情：本章节每年都考3一5分左右。第二版更新：第二版教材上对应23，3及6，主要考点在6，这里一起合并到本章节视频中，从历年真题考点来看无变化，按本视频学习即可。主要改动在数据设计，至于增加的N。SQL在案例专题有，这里不新增。数据库基本概数据库系统三级模式一两级映数据库设计E-R模型关系模型关系代数规范化和并发控制函数亻衣赖键与约束范式模式分解并发控制封锁协议数据库系统数据库新技术数据库安全分布式数据库数据仓库反规范化技术大数据SQL语言0数据：是数据库中存储的基本对象，是描述事物的符号记录。数据的种类：文本、图形、图像、音频、视频、学生的档案记录、货物的运输情况等。令数据库DB：是长期存储在计算机内、有组织的、可共享的大量数据的集合。0数据库的基本特征：数据按一定的数据模型组织、描述和存储；可为各种用户共享；冗余度较小．数据独立性较高，易扩展。

## 第 2 页

1数据库系统0数据库系统DBS：是一个采用了数据库技术，有组织地、动态地存储大量相关数据，方便多用户访问的计算机系统。其由下面四个部分组成：数据库（统一管理、长期存储在计算机内的，有组织的相关数据的集合）硬件（构成计算机系统包括存储数据所需的外部设备）软件（操作系统、数据库管理系统及应用程序）人员（系统分析和数据库设计人员、应用程序员、最终用户、数据库管理员DBA)0数据库管理系统DBMS的功能实现对共享数据有效的组织、管理和存取。包括数据定义、数据库操作、数据库运行管理、数据的存储管理、数据库的建立和维护等。2．三级模式一两级映像用户A丨语訁+DM外模式用尸A2用户A3主语言主语訁+DML+DMI外部视图A用户田主唐訁+DM用尸B2语訁汾．DM外部视图B外模式/概念模式外模式/概念模式映像A由数据库管理员建立和维护概念模式内模式映像B数据库管理系统DBM概念视图概念模弋内模式映像数据厍（内部视图）令内模式．管理如何存储物理的数据，对应具体物理存储文令模式：又称为概念模式，就是我们通常使用的基本表，根据应用、需求将物理数据划分成一张张表。令外模式：对应数据库中的视图这个级别，将表进行一定的处理后再提供给用户使用令外模式一模式映像是表和视图之间的映射，存在于概念级和外部级之间，若表中数据发生了修改，只需要修改此映射，而无需修改应用程序。令模式一内模式映像．是表和数据的物理存储之间的映射，存在于概念级和内部级之间，若修改了数据存储方式，只需要修改此映射，而不需要去修改应用程序。

## 第 3 页

数据库设计当前和未来应用的据要求需求分析结构设计据理要求数据流图数据字典需求说明书用户的数据型（即与无关的概念型）转换规则、规范化理论辑经构设计卜关系模式视图．完整性约束及应用处理说明书S特性理设考试真题（1）需求分析：即分析数据存储的要求，产出物有数据流图、数据字典、需求说明书。获得用户对系统的三个要求：信息要求、处理要求、系统要求。（2）概念结构设计：就是设计E一R图，也即实体一联系图。工作步骤包括：选择局部应用、逐一设计分E一R图、E一R图合并。分E-R图进行合并时，它们之间存在的冲突主要有以下3类。0属性冲突。同一属性可能会存在于不同的分E一R图中。令命名冲突。相同意义的属性，在不同的分E一R图上有着不同的命名，或是名称相同的属性在不同的分E一R图中代表着不同的意义。0结构冲突。同一实体在不同的分E一R图中有不同的属性，同一对象在某一分E一R图中被抽象为实体而在另一分E一R图中又被抽象为属性。（3）逻辑结构设计：将E-R图，转换成关系模式。工作步骤包括：确定数据模型、将E-R图转换成为指定的数据模型、确定完整性约束和确定用户视图。（4）物理设计．步骤包括确定数据分布、存储结构和访问方式。（5）数据库实施阶段。根据逻辑设计和物理设计阶段的结果建立数据库，编制与调试应用程序，组织数据入库，并进行试运行。（6）数据库运行和维护阶段。数据库应用系统经过试运行即可投入运行，但该阶段需要不断地对系统进行评价、调整与修改。在数据库系统中，数据库的视图、基本表和存储文件的结构分别与（）对应；数据的物理独立性和数据的逻辑独立性是分别通过修改（）来完成的。A，模式、外模式、内模式c．外模式、模式、内模式B．模式、内模式、外模式D．外模式、内模式、模式A，模式与内模式之间的映像、外模式与模式之间的映像B．外模式与内模式之间的映像、外模式与模式之间的映像c．外模式与模式之间的映像、模式与内模式之间的映像D，外模式与内模式之间的映像、模式与内模式之间的映像答案：CA在数据库逻辑结构设计阶段，需要（）阶段形成的()作为设计依据。B概念结构设计c物理结构设计A.需求分析A程序文档、数据字典和数据流图。B．需求说明文档、程序文档和数据流图c需求说明文档、数据字典和数据流图D需求说明文档、数据字典和程序文档答案：AD．数据库运行和维护

## 第 4 页

数据模型0关系模型是二维表的形式表示的实体一联系模型，是将实体一联系模型转换而来的，经过开发人员设计的；令概念模型是从用户的角度进行建模的，是现实世界到信息世界的第一抽象，是真正的实体一联系模型。0网状模型表示实体类型及其实体之间的联系，一个事物和另外几个都有联系，形成一张网。0面向对象模型是采用面向对象的方法设计数据库，以对象为单位，每个对象包括属性和方法，具有类和继承等特点。0数据模型三要素：数据结构（所研究的对象类型的集合）、数据操作（对数据库中各种对象的实例允许执行的操作的集合）、数据的约束条件（一组完整性规则的集合）数据模型0用E一R图来描述概念数据模型，世界是由一组称作实体的基本对象和这些对象之间的联系构成的。0在E一R模型中，使用椭圆表示属性（一般没有）、长方形表示实体、菱形表示联系，联系的两端要填写联系类型，示例如下图所属员工部门理业务员

## 第 5 页

44数据模型0实体：客观存在并可相互区别的事物。可以是具体的人、事、物或抽象概念。如人、汽车、图书、账户、贷款。0弱实体和强实体：弱实体亻衣赖于强实体的存在而存在。令实体集：具有相同类型和共享相同属性的实体的集合，如学生、课程。0属性：实体所具有的特性。令属性分类：简单属性和复合属性；单值属性和多值属性；NULL属性；派生属性。0域：属性的取值范围称为该属性的域。0码（key)：唯一标识实体的属性集。0联系：现实世界中事物内部以及事物之间的联系，在E一R图中反映为实体内部的联系和实体之间的联系。0联系类型：一对一1：1、一对多1：N、多对多M：N。数据模型0两个以上实体型的联系：1两个以上实休型间1：n联系两个以上实体型间m：n联系

## 第 6 页

44数据模型0关系模型中数据的逻辑结构是一张二维表，由行列组成。用表格结构表达实体集，用外键标识实体间的联系。如下图：属性姓名2m5佣4王小明黄大鹏张文斌年龄192018性别女男女系名社会子商品学法律元组年级2005200520050优点：建立在严格的数学概念基础上；概念单一、结构简单、清晰，用户易懂易用；存取路径对用户透明，从而数据独立性、安全性好，简化数据库开发工作。0缺点：由于存取路径透明，查询效率往往不如非关系数据模型。数据模型一R模型转换为关系模型：每个实体都对应一个关系模式，联系分为三种．1：1联系中，联系可以放到任意的两端实体中，作为一个属性（要保证1：1的两端关联），也可以转换为一个单独的关系模式；1：N的联系中，联系可以单独作为一个关系模式，也可以在N端中加入1端实体的主键M：N的联系中，联必须作为一个单独的关系模式，其主键是M和N端的联合主键。

## 第 7 页

考试真题某本科高校新建教务管理系统，支撑各学院正常的教学教务管理工作。经过初步分析，系统中包含的实体有学院、教师、学生、课程等。考虑需要将本科学生的考试成绩及时通报给学生家长，新增家长实体；考虑到夜大、网络教育学生管理方式的不同，需要额外的管理数据，新增进修学生实体：规定一个学生可以选择多门课程，每门课程可以被多名学生选修；一个教师可以教授多门课程，一门课程只能被一名教师讲授。（）实体之间为多对多联系，（）属于弱实体对强实体的亻衣赖联系。A、学生、学院c、学生、课程A、家长、学生c、学生、学院答案：CAB、教师、学院D、教师、课程B、学生、教师D、教师、学院解析：一个学生可以选择多门课程，每门课程可以被多名学生选修，因此学生和课程是多对多。弱实体亻衣赖于强实体的存在而存在，只有学生存在，其家长信息才会存在，否则单独的家长信息无意义。考试真题54一56，部门、员工和项目的关系模式及它们之间的E一R图如下所示，其中关系模式中带实下划线的属性表示主键属性。图中：部门（部门代码，部门名称，电话）员工（员工代码，姓名，部门代码，联系方式，薪资）项目（项目编号，项目名称，承担任务）部门员工项目若部门和员工关系进行自然连接运算，其结果为（54）元关系。由于员工和项目之间的联系类型为（55），所以员工和项目之间的联系需要转换成一个独立的关系模式，该关系模式的主键是（56）（54）A．5（55）A．1对1B．1对多（56）A．（项目名称，员工代码）c.（项目名称，部门代码）答案：cC.7c．多对1D.8D．多对多B.（项目编号，员工代码）D.（项目名称，承担任务）

## 第 8 页

关系代数0并：结果是两张表中所有记录数合并，相同记录只显示一0交：结果是两张表中相同的记录。0差：SI一S2，结果是SI表中有而S2表中没有的那些记录。55/人。N00U01 № 的羽N00《0N00001 № 佣的N00004CandyJam51ns2（交 } SI．（差 〕 Snamecan句JamSdeptISSdept5SdeptISN00001N000川N00021N00001N03N000NOO佣8N021关系52SnameMaryTomSIU52（荇 } SnameMaryCandyToSdeptISSdept5关系代数0笛卡尔积：SI*S2，产生的结果包括S1和S2的所有属性列，并且SI中每条记录依次和S2中所有记录组合成一条记录，最终属性列为SI+S2属性列，记录数为SI*S2记录数。0投影：实际是按条件选择某关系模式中的某列，列也可以用数字表示。令选择：实际是按条件选择某关系模式中的某条记录。SI 〖 笛卡尔积）5n0N1N003N00004N00001N。08No凹21关糹SIMaryJam，关系 $ 2SnamekatterTornSdept5SdeptNo01NOD001N羽1No《廬00刂 〕 00meJ•mJamJam后丐SnamelamN：00100021蜘0的1N00008 〕 」 21No 〔 心01N《021N3MarVsnameISSdept

## 第 9 页

关系代数5C.60自然连接的结果显示全部的属性列，但是相同属性列只显示一/人，显示两个关系模式中属性相同且值相同的记录设有关系R、s如下左图所示，自然连接结果如下右图所示：刁bdBafCgdbCfd(b)关系sDgg(a)关系R考试真题（歆s）等价的关系代数表达式为（B>S.E给定关系R(A，B,C，D)和关系S(),D,E)，对其进行自然连接运算s后的属性列为（B.D.1,2，3，47(RXS)b '' 2， > ，7，A3=5A4=6（02 > 7 ^ 3=5 ^ 4=6(RXS))vC.0答案：BD解析：对R与s做自然联接运算时，联接条件为：R ℃ =s ℃ andR.D=S.DO运算结果会自动去重复列，所以结果的列为：A、B、c、D、E,一共5列。

## 第 10 页

11函数亻衣赖0给定一个 × ，能唯一确定一个Y，就称x确定Y，或者说Y依赖于x，例如Y=X*X函数。函数亻衣赖又可扩展以下两种规则：0部分函数依赖：A可确定c，（A，B）也可确定c，（A，B）中的一部分（即A)可以确定c，称为部分函数亻衣赖。0传递函数依赖：当A和B不等价时，A可确定B，B可确定c，则A可确定c，是传递函数亻衣赖；若A和B等价，则不存在传递，直接就可确定c。AB传递函数部分函数依賴函数依赖C令函数亻衣赖的公理系统（Armstr。ng）设关系模式R < IJ，F>,IJ是关系模式R的属性全集，F是关系模式R的一个函数亻衣赖集。对于R < U，F > 来说有以下的：0自反律：若YCXCU，则 × Y为F所逻辑蕴含0增广律：若x兮Y为F所逻辑蕴含，且匹U，则XZ+YZ为F所逻辑蕴含0传递律：若 × 兮Y和Y兮z为F所逻辑蕴含，则x分z为F所逻辑蕴含令合并规则：0伪传递率：分解规则：若 × 兮Y，若 × 兮Y，若 × 今Y， × 今z，则xYZ为F所蕴涵WY—>Z,则xw兮z为F所蕴涵zcy，则 × 兮z为F所蕴涵

## 第 11 页

23键与约束0超键：能唯一标识此表的属性的组合。0候选键：超键中去掉冗余的属性，剩余的属性就是候选键。令主键：任选一个候选键，即可作为主键。令外键．其他表中的主键0主属性：候选键内的属性为主属性，其他属性为非主属性。0实体完整性约束：即主键约束，主键值不能为空，也不能重复0参照完整性约束：即外键约束，外键必须是其他表中已经存在的主键的值，或者为空0用户自定义完整性约束：自定义表达式约束，如设定年龄属性的值必须在0到150之间。范式0第一范式INF关系中的每一个分量必须是一个不可分的数据项。通俗地说，第一范式就是表中不允许有小表的存在。比如，对于如下的员工表，就不属于第一范式：员工编号，。员工姓名，。王红出生目期、，19900908，薪资/月，，基本工资/月、，900补贴/月100所属部门·，100

## 第 12 页

33范式令实例：用一个单一的关系模式学生来描述学校的教务系统：学生（学号，学生姓名，系号，系主任姓名，课程号，成绩）0亻衣赖关系（学生一 > 学号，学生一 > 学生姓名，学生一 > 系号，系号． > 系主任姓名，学生一 > 课程号，学生，课程号）一 > 成绩）学号，201102《 '' 20110詣20110詣201103“201104。学生姓名张明、，王红．，王红王红李青，，所在系计算机系。计算机系．，计算机系计算机系。机械系系主任姓名，课程号章三早．0早．00章三王五4，0406@ 09成绩70“60“80范式0第二范式如果关系R属于INF于2NF。且每一个非主属性完全函数亻衣赖于任何一个候选码，则R属通俗地说，2NF就是在INF的基础上，表中的每一个非主属性不会亻衣赖复合主键中的某一个列。按照定义，上面的学生表就不满足2NF，因为学号不能完全确定课程号和成绩（每个学生可以选多门课）。将学生表分解为学生（学号，学生姓名，系编号，系名，系主任）选课（学号，课程号，成绩）。每张表均属于2NF。

## 第 13 页

33范式令第三范式在满足INF的基础上，表中不存在非主属性对码的传递依赖。继续上面的实例，学生关系模式就不属于3NF，因为学生无法直接决定系主任和系名，是由学号一 > 系编号，再由系编号一 > 系主任，系编号一 > 系名，因此存在非主属性对主属性的传递亻衣赖，将学生表进一步分解为：学生（学号，学生姓名，系编号）系（系编号，系名，系主任）选课（学号，课程号，成绩）每张表都属于3NF。范式在第三范式的基础上进一步消除主属性对于码的部分函数0BC范式BCNF,是指依赖和传递亻衣赖0通俗的来说，就是在每一种情况下，每一个依赖的左边决定因素都必然包含候选键，如下：0上图中，候选键有两种情况：组合键(),T)或者(),J)，依赖集为 {SJ—T，T—J)，可知，STJ三个属性都是主属性，因此其达到了3NF（无非主属性），然而，第二种情况，即(S，J)为候选键的时候，对于依赖T一〉J，T在这种情况不是候选键，即T一J的决定因素不包含任意候选码，因此上图不是BCNF。0要使上图关系模式转换为BCNF也很简单，只需要将依赖T一 > J变为TS一〉J即可，这样其左边决定因素就包含了候选键之一S。

## 第 14 页

考试真题A，只有1个候选关键字ACBc有2个候选关键字ACD和ABDA．0个非主属性和4个主属性c，2个非主属性和2个主属性给定关系模式R（U，F），U={A,B,C,D},F={AB->C,CD->B}O关系R（），且分别有（）B，只有1个候选关键字BCDD．有2个候选关键字ACB和BCDB．1个非主属性和3个主属性D，3个非主属性和1个主属性候选关键字的求法：根据依赖集，找出从未在右边出现过的属性，必然是候选键之一，以该属性为基础，根据亻衣赖集依次扩展，看能否遍历所有属性，将无法遍历的加入候选键中。答案：CA设有关系模式R(),N，M，L,Q)，其函数依赖集为F： { EN，EM->Q,M->L}O则关系模式R达到；该关系模式了A.INFB.2NFC.3NFD.BCNFA.无需进行分解，因为已经达到了3NFB．无需进行分解，因为已经达到了BCNFc尽管不存在部分函数亻衣赖，但还存在传递亻衣赖，所以需要进行分解D需要进行分解，因为存在冗余、修改操作的不一致性、插入和删除异常答案：AD4模式分解0范式之间的转换一般都是通过拆分属性，即模式分解，将具有部分函数亻衣赖和传递依赖的属性分离出来，来达到一步步优化，一般分为以下两种：0保持函数依赖分解对于关系模式R，有依赖集F，若对R进行分解，分解出来的多个关系模式，保持原来的依赖集不变，则为保持函数依赖的分解。另外，注意要消除掉冗余亻衣赖（如传递依赖）。令实例：设原关系模式R（A，B，c），亻衣赖集F（A一 > B，B->C,A->C)，将其分解为两个关系模式RI(A,B)和R2(B,C),此时RI中保持依赖A一 > B，R2保持亻衣赖B一 > c，说明分解后的RI和R2是保持函数亻衣赖的分解，因为A一 > c这个函数亻衣赖实际是一个冗余亻衣赖，可以由前两个亻衣赖传递得到，因此不需要管。

## 第 15 页

模式分解令保持函数亻衣赖的判断（补充，第2点不强求）1、如果F上的每一个函数依赖都在其分解后的某一个关系上成立，则这个分解是保持亻衣赖的（这是一个充分条件）。也即我们课堂上说的简单方法，看函数每个依赖的左右两边属性是否都在同一个分解的模式中。2、如果上述判断失败，并不能断言分解不是保持依赖的，还要使用下面的通用方法来做进一步判断。该方法的表述如下：算法二对F上的每一个仪阝使用T面的过程result:=a; while(result发生变化)doforeach分解后的Rit=(resuItnRi)+nRiresult=resultCJt假设关系模式R（U，F)，属性集U= { A，B，c)，函数亻衣赖集F： { AB，B+C)。若将其分解为p={R1()1，(I),R2（lJ2，F2）），其中UI： { A，B)U2={A，C}O那么，分解p（）A．有损连接但保持函数依赖B．既无损连接又保持函数依赖c．有损连接且不保持函数亻衣赖D无损连接但不保持函数依赖答案：D解析：首先，该分解，UI保持了依赖A一 > B，然而B一 > c没有保持，因此针对B一 > c需要用第2点算法来判断．result=B，resultnU1=B，B+=BC，BCnU1=B,resuIt=BUB=B,result没变，然后，resu比再禾口U2交是空，结束了，不保持函数依赖。注意，这里B+，+的意思是代表由B能够推导出的其他所有属性的集合，这里，B->C，因此B+=BCO4模式分解思考题0无损分解：分解后的关系模式能够还原出原关系模式，就是无损分解，不能还原就是有损。0当分解为两个关系模式，可以通过以下定理判断是否无损分解：定理：如果R的分解为p： { RI，R2 } ，F为R所满足的函数依赖集合，分解p具有无损连接性的充分必要条件是R1nR2． > （RI．R2）或者R1nR2． > （R2一RI）。0当分解为三个及以上关系模式时，可以通过表格法求解，如下：初始表如下有关系模式：成绩（学号，姓名，课程号，课程名，分数）函数攸赖．学号乛姓名课程号-课程名，（学号，课程号）一分数若将其分解为：成缋（学号，课程号，分数）学生（学号，姓名）课程（课程号．课程名）请思考该分解是否为无损分解？由于有：学号一姓名》所以．成绩（学号，课程号分数，姓名）由于有：课程号-课程名，，以成绩（学号，程号．分数，姓名，课程名）学号姓名课程号课程名分数学生根据学号-姓名，对上表进行处理，将 × &成符号；然后考虑课程号-课程名，将 × 改为得下表学号姓名课程号课程名分数学生课程从上图中可以看出，第1行已全部为》因此本次R分解是无损联接分解。

## 第 16 页

考试真题给定关系模式R < U，F>,U={A，B，c，D，E} ，选关键字为（），分解p： {RI(ABCE)A ℃ DB.ABDC.ACDD.ADEA，具有无损连接性，且保持函数亻衣赖B，不具有无损连接性，但保持函数亻衣赖c．具有无损连接性，但不保持函数亻衣赖D，不具有无损连接性，也不保持函数依赖答案：AD5则R的候并发控制令事务：由一系列操作组成，这些操作，要么全做，要么全不做，拥有四种特性，详解如下：（操作）原子性，要么全做，要么全不做。事务发生后数据是一致的，例如银行转账，不会存在A账户转（数据）一致性出，但是B账户没收到的情况。（执行）隔离性：任一事务的更新操作直到其成功提交的整个过程对其他事务都是不可见的，不同事务之间是隔离的，互不干涉。（改变）持续性：事务操作的结果是持续性的。0事务是并发控制的前提条件，并发控制就是控制不同的事务并发执行系统效率，但是并发控制中存在下面三个问题

## 第 17 页

56并发控制0丢失更新事务1对数据A进行了修改并写回，事务2也对A进行了修改并写回，此时事务2写回的数据会覆盖事务1写回的数据，就丢失了事务1对A的更新。即对数据A的更新会被覆盖。事务2读A，而后事务1对数据A进行了修改并写回，此时若事务20不可重复读再读A，发现数据不对。即一个事务重复读A两次，会发现数据A有误。0读脏数据事务1对数据A进行了修改后，事务2读数据A，而后事务1回滚，数据A恢复了原来的值，那么事务2对数据A做的事是无效的，读到了脏数据。令丢失更新0读A=10读A-IO @A=A．5写回A=A．8与回封锁协议令不可重复读TI0读A=20读B=30求和=50读A=20A+—A+50写A=700读A=70读B=30求和=100（验算不对）今读“脏”数据TI @读A=20A+-A+50写回70读A=70 @ROLLBACKA复为200 × 锁是排它锁（写锁）若事务T对数据对象A加上 × 锁，则只允许T读取和修改其他事务都不能再对A加任何类型的锁，直到T释放A上的锁。A，0s锁是共享锁（读锁）。若事务T对数据对象A加上s锁，则只允许T读取A，但不能修改A，其他事务只能再对A加s锁（也即能读不能修改），直到T释放A上的s锁。0共分为三级封锁协议，如下：一级封锁协议：事务在修改数据R之前必须先对其加x锁，直到事务结束才释放。可解决丢失更新问题。TI．对A加写锁00读A=10 @A=A巧写回0释放对A的写锁0T2对A加写锁等待等待等待i±A=5A=A-8写回释放对A的写锁

## 第 18 页

66封锁协议0二级封锁协议：一级封锁协议的基础上加上事务T在读数据R之前必须先对其加s锁，读完后即可释放s锁。可解决丢失更新、读脏数据问题。TIO对A加写锁 @ 读A=20 @R—A+50 @ 写回70 @ ROLLBACK．A恢复为20封锁协议T2对A加读锁等待等待读A=20释放对A的读锁事务结束才释放TI对A与B加S锁〈读锁）读A=20读B=30求和=502 @读A=20读30求和=50釋放对A和B的读锁0三级封锁协议：一级封锁协议加上事务T在读取数据R之前先对其加s锁，直到可解决丢失更新、读脏数据、数据重复读问题。T2对A加 × 锁（与锁）注：由于A已加了读锁，所以等待等待等待等荷等待读A=20A<—A+50与A=70释放对A的写锁

## 第 19 页

“当多个事务并发执行时，任一事务的更新操作直到其成功提交的整个过程对其他事务都是不可考试真题事务本身的不可顶算术溢出、违反存见的”，这一性质通常被称为事务的0。A原子性B．一致性c隔离性答案：cD．持久性若事务TI对数据DI加了共享锁，事务T2、T3分别对数据D2、D3加了排它锁，则事务TI对数据0；事务T2对数据0A.D2、D3加排它锁都成功c.D2加共享锁成功，D3加排它锁失败A.DI、D3加共享锁都失败c.DI加共享锁成功，D3如排它锁失败答案：DC1B.D2、D3加共享锁都成功D.D2、D3加排它锁和共享锁都失败B.DI、D3加共享锁都成功D.DI加排它锁成功，D3加共享锁失败数据库安全措施用户标识和鉴定存取控制密码存儲和传输视的户故障关系事务本身的可预期期故障系统故障介质故障说明最外层的安全保护后施，可以使用用户帐户、口令及随机数检验等方式对用户进行授权，包括操作类型（如查找、插入、删除、修改等动作）和数据对象（主要是数范围）的权限·对远程终端信息用密码传输贝图进行授权使用一一个专用文件或数据库，自动将用户对数据库的所有操作记录下来故障原因本身逻辑系统停止运转外存被陂坏解决方法在程序中预先设置RoIback语句由DBMS的恢复子系统过日志，胤消事务对数据库的修改回退到事务初始状态通常用检0点法一般使用日志重做业务

## 第 20 页

1数据库安全0静态转储：即冷备份，指在转储期间不允许对数据库进行任何存取、修改操作；优点是非常快速的备份方法、容易归档（直接物理复制操作）·缺点是只能提供到某一时间点上的恢复，不能做其他工作，不能按表或按用户恢复。令动态转储：即热备份，在转储期间允许对数据库进行存取、修改操作，因此，转储和用户事务可并发执行；优点是可在表空间或数据库文件级备份，数据库扔可使用，可达到秒级恢复；缺点是不能出错，否则后果严重，若热备份不成功，所得结果几乎全部无效。0完全备份：备份所有数据。令差量备份：仅备份上一次完全备份之后变化的数据。令增量备份：备份上一次备份之后变化的数据。令日志文件：在事务处理过程中，DBMS把事务开始、事务结束以及对数据库的插入、删除和修改的每一次操作写入日志文件。一旦发生故障，DBMS的恢复子系统利用日志文件撤销事务对数据库的改变，回退到事务的初始状态。2·分布式数据库全局外模式全局部念楔式局部局邰内板式局部数据库全局外式全局念楱式分片楱式分布模式念模局邰内模式局据库全局外模式峽像1像2部概念楔局部内式分布式数（增加的）集中式数据〈原有的）令局部数据库位于不同的物理位置，使用一个全局DBMS将所有局部数据库联网管理，这就是分布式数据库。令分片模式水平分片：将表中水平的记录分别存放在不同的地方。垂直分片：将表中的垂直的列值分别存放在不同的地方。令分布透明性分片透明性：用户或应用程序不需要知道逻辑上访问的表具体是如何分块存储的位置透明性．应用程序不关心数据存储物理位置的改变逻辑透明性：用户或应用程序无需知道局部使用的是哪种数据模型复制透明性：用户或应用程序不关心复制的数据从何而来

## 第 21 页

仓库技术持管理决策。面向主题：按照一定的主题域进行组织的。数据仓库是一个面向主题的、集成的、非易失的、且随时间变化的数据集合，用于支集成的：数据仓库中的数据是在对原有分散的数据库数据抽取、清理的基础上经过系统加工、汇总和整理得到的，必须消除源数据中的不一致性，以保证数据仓库内的信息是关于整个企业的一致的全局信息。相对稳定的：数据仓库的数据主要供企业决策分析之用，所涉及的数据操作主要是数据查询，旦某个数据进入数据仓库以后，一般情况下将被长期保留，也就是数据仓库中一般有大量的查询操作，但修改和删除操作很少，通常只需要定期的加载、刷新。反映历史变化：数据仓库中的数据通常包含历史信息，系统记录了企业从过去某一时点（如开始应用数据仓库的时点）到目前的各个阶段的信息，通过这些信息，可以对企业的发展历程和未来趋势做出定量分析和预测。仓库技术数据仓库的结构通常包含四个层次，如下图所示1．数据源：是数据仓库系统的基础，是整个系统的数据源泉。2．数据的存储与管理：是整个数据仓库系统的核心3．OLAP（联机分析处理）服务器：对分析需要的数据进行有效集成，按多维模型组织，以便进行多角度、多层次的分析，并发现趋势。4．前端工具．主要包括各种报表工具、查询工具、数据分析工具、数据挖掘工具以及各种基于数据仓库或数据集市的应用开发工具。0装载、新数棚源据仓厍数集市过0000p务器000淞0：DL服务器數仓库处系构查洵工具报表工具分工具数挖

## 第 22 页

3商业厶匕曰目匕4数据仓库技术田系统主要包括数据预处理、建立数据仓库、数据分析和数据展现四个主要阶段。·数据预处理是整合企业原始数据的第一步，它包括数据的抽取(Extraction)、转换(Transformation)和加载(Load)三个过程(ETL过建立数据仓库则是处理海量数据的基础；·数据分析是体现系统智能的关键，一般采用联机分析处理(OLAP)和数据挖掘两大技术。联机分析处理不仅进行数据汇总/聚集，同时还提供切片、切块、下钻、上卷和旋转等数据分析功能，用户可以方便地对海量数据进行多维分析。数据挖掘的目标则是挖掘数据背后隐藏的知识，通过关联分析、聚类和分类等方法建立分析模型，预测企业未来发展趋势和将要面临的问题；·在海量数据和分析手段增多的情况下，数据展现则主要保障系统分析结果的可视化。反规范化技术令反规范化技术规范化设计后，数据库设计者希望牺牲部分规范化来提高性能令采用反规范化技术的益处．降低连接操作的需求、降低外码和索引的数目，还可能减少表的数目，能够提高查询效率令可能带来的问题数据的重复存储浪费了磁盘空间；可能出现数据的完整性问题，为了保障数据的一致性，增加了数据维护的复杂性，会降低修改速度。令具体方法：（1）增加冗余列：在多个表中保留相同的列，通过增加数据冗余减少或避免查询时的连接操作。（2）增加派生列：在表中增加可以由本表或其它表中数据计算生成的列，减少查询时的连接操作并避免计算或使用集合函数。（3）重新组表：如果许多用户需要查看两个表连接出来的结果数据，则把这两个表重新组成一个表来减少连接而提高性能（4）水平分割表：根据一列或多列数据的值，把数据放到多个独立的表中，主要用于表数据规模很大、表中数据相对独立或数据需要存放到多个介质上时使用。（5）垂直分割表：对表进行分割，将主键与部分列放到一个表中，主键与其它列放到另一个表中，在查询时减少次数。

## 第 23 页

5大数据0特点：大量化、多样化、价值密度低、快速化。令大数据和传统数据的比较如下：传统数据GBä%TB级PB级或以上数据分析需求硬件平台现有数据的分析与检测深度分忻（关联分听、回旧分忻）高端服务器集群平台令要处理大数据，一般使用集成平台，称为大数据处理系统，其特征为：0高度可扩展性、高性能、高度容错、支持异构环境、较短的分析延迟、易用且开放的接口、较低成本、向下兼容性。考试真题为了保证数据库中数据的安全可靠和正确有效，系统在进行事务处理时，对数据的插入、删除或修改的全部有关内容先写入0；当系统正常运行时，按一定的时间间隔，把数据库缓冲区内容写入()；当发生故障时，根据现场数据内容及相关文件来恢复系统的状态。A索引文件B数据文件c．日志文件D．数据字典A索引文件B数据文件c日志文件D．数据字典答案：CB解析：在数据库中引入了日志文件，记录系统进行事务处理时的一切操作，但只记录操作内容，数据是存放在数据文件中，恢复现场时，依据日志文件可知有哪些操作，依据数据文件可知操作的数据是哪些。数据仓库中数据（）的特点是指数据一旦进入数据仓库后，将被长期保留并定期加载和刷新，可以进行各种查询操作，但很少对数据进行修改和删除操作。A，面向主题B，集成性c湘对稳定性D，反映历史变化答案：c

## 第 24 页

66SQL语言令SQL语言中的语法关键字，不区分大小写创建表createtable；指定主键primarykey()；指定外3tforelgnkey()；修改表altertable; 删除表droptable；索引index,视图view；SQL语言CREATETABLESnoCHAR(5)NOTNULLUNIQUE，SnameCHAR(30)UNIQUE，StatusCHAR(8)，CityCHAR(20)PRIMARYKEY(Sno)); ALTERTABLESADDZapCHAR(6); DROPTABLEStudentCREATEUNIQUEINDEXS-SNOONS(Sno); CREATEVIEWCS-STUDENT0数据库查询select...from...where；0分组查询groupby，分组时要注意se》ect后的列名要适应分组，having为分组查询附加条件．selectsno,avg(score)fromstudentgroupbysnohaving(avg(score)>60)更名运算as：select '' 子万，fromtl00字符串匹配丨ike，％匹配多个字符串，匹配任意一个字符串：select*fromt1wheresnamelike0数据库插入inseinto...values()：insertintOtlvalues(''a'',66)0数据库删除de丨etefrom...where: deletetlwheresno=4数据库忄务改update...set...where：updatetlsetsname=''aa'' wheresno=300排序orderby，默认为升序，降序要加关键字DESC：select*froorderbysnodescSELECT[ALLIDISTINCTJ< 目标列表达式， < 目标列表达式 > ]“，FROM < 表名或视图名丬， < 表名或视图名 > ][WHERE < 条件表达式 > ][GROUPBY < 列名1 >[HAVING< 条件表达式 > ]][ORDERBY < 列名2>[ASCIDESCJ“刂

## 第 25 页

60INTERSECT：才被选出。令MIN、AVG考试真题某销售公司数据库的零件关系p（零件号，零件名称，供应商，供应商所在地，库存量），函数亻衣赖集F： { 零件号零件名称，（零件号，供应商）库存量，供应商今供应商所在地 } 。零件关系p属于一54查询各种零件的平均库存量、最多库存量与最少库存量之间差值的SOL语句如下：SQL语言+DISTINCT：过滤重复的选项，只保留一条记录。0UNION：出现在两个SQL语句之间，将两个SQL语句的查询结果取或运算，即值存在于第一句或第二句都会被选出。对两个SQL语句的查询结果做与运算，即值同时存在于两个语句、MAX: 分组查询时的聚合函数SELECT零亻牛号，55FROMP5654、A．INFB．2NFC．3NFD4NF55、AAVG（库存量）AS平均库存量，MA × （库存量）一M库存量）AS差值B平均库存量ASAVG(库存量),差值ASMA × （库存量）一M库存量）cAVG库存量AS平均库存量，MA × 库存量一M丨N库存量AS差值D平均库存量ASAVG库存量，差值ASMA × 库存量一MIN库存量56、A．ORDERBY亻共应商c．GROUPBY供应商答．案：AAB．ORDERBY零亻牛．号D．GROUPBY零亻牛号解析：依题意，基于函数依赖集F，零件p关系中的（零件号，供应商）可决定零件p关系的所有属性，因此零件p关系的主键为（零件号，供应商）。又因为“（零件号，供应商）零件名称”，而“零件号兮零件名称”“供应商兮供应商所在地”，由此可知零件名称和供应商所在地都部分亻衣赖于码，所以关系模式PGINF。查询各种零件的平均库存量、最多库存量与最少库存量之间差值时，首先需要在结果列中的第一空缺处填入“AVG（库存量）AS平均库存量，MA × （库存量）一M | N（库存量）AS差值”。其次必须用分组语句按零件号分组，因第二空缺处应填入 "GROUPBY零件号”

## 第 26 页

若有关系R(ABCDE)和s（BCFG），则R和s自然连结运算后的属性列有（51）个，与表达式等价的SQL语句如下：SELECT（52）FROM（53）WHERE（54）且1，307 〔 0：（RooS））考试真题A.RCA（51）（52）（53）（54）答案：A.5A.A,R.C,F,GB.A,C,S.B,S.FC.7C.A,C,S.B,S ℃ C.RSD.9D.R.A,R.C,S.B,S ℃ D.R,SA.R.B=S.BANDR ℃ =S ℃ ANDR ℃ <S.BB.R.B=S.BANDR ℃ =S ℃ ANDR ℃ <S.FC.R.B=S.BORR ℃ =S ℃ ORR ℃ <S.BD.R.B=S.BORR ℃ =S ℃ ORR ℃ <S.F解析：自然连接后的属性列取两个表所有属性列，但相同属性列只显示一次，因此共7列；SELECT后是要查询显示的列，与投影且下标相同，将ABCDEFG七列从1开始编号，取第1，3，6，7列；FROM后面是要查询的表格，是R和s两张表，以逗号分开；WHERE后面是条件，自然连接取的是属性相同且值相同的记录，因此有R的B，c列与s的B，c列相等，表达式中的条件是第3列小于第6列，也加上。', '系统架构设计师', @today + INTERVAL 3 DAY, 20, 1, 4
FROM DUAL WHERE @archBc IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM learn_card c WHERE c.bootcamp_id = @archBc AND c.is_deleted = 0
      AND (c.title = '数据库系统' OR c.plan_date = @today + INTERVAL 3 DAY)
  );
SET @archDay = (SELECT id FROM learn_card WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '数据库系统' OR plan_date = @today + INTERVAL 3 DAY) LIMIT 1);
INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status)
SELECT c.id, '系统架构设计师·数据库系统', 1, 3, 17, 1 FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM paper p WHERE p.name = '系统架构设计师·数据库系统' AND p.is_deleted = 0);
SET @archPaper = (SELECT id FROM paper WHERE name = '系统架构设计师·数据库系统' AND is_deleted = 0 LIMIT 1);
UPDATE paper SET question_total = 17, status = 1, paper_cate_id = (SELECT id FROM paper_cate WHERE name = '系统架构设计师' AND is_deleted = 0 LIMIT 1)
WHERE id = @archPaper;
UPDATE learn_card SET paper_id = @archPaper WHERE id = @archDay;
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构03-01', '数据库的基本特征是什么？数据库系统由哪几部分组成？', '按数据模型组织、可共享、冗余较小、独立性较高、便于扩展。系统由数据库、硬件、软件和人员组成。', '', 0, '数据库系统', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构03-01' AND q.is_deleted = 0);
UPDATE question SET intro = '数据库的基本特征是什么？数据库系统由哪几部分组成？', answer = '按数据模型组织、可共享、冗余较小、独立性较高、便于扩展。系统由数据库、硬件、软件和人员组成。', question_type = 0,
       knowledge_point = '数据库系统', exam_subject = '系统架构设计师'
WHERE name = '架构03-01' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第1题', 1 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构03-01' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构03-02', '三级模式中，外模式、模式、内模式分别对应什么？两级映像分别保证哪种数据独立性？', '外模式对应视图，模式对应基本表，内模式对应物理存储。外模式/模式映像支持逻辑独立性，模式/内模式映像支持物理独立性。', '', 0, '数据库系统', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构03-02' AND q.is_deleted = 0);
UPDATE question SET intro = '三级模式中，外模式、模式、内模式分别对应什么？两级映像分别保证哪种数据独立性？', answer = '外模式对应视图，模式对应基本表，内模式对应物理存储。外模式/模式映像支持逻辑独立性，模式/内模式映像支持物理独立性。', question_type = 0,
       knowledge_point = '数据库系统', exam_subject = '系统架构设计师'
WHERE name = '架构03-02' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第2题', 2 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构03-02' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构03-03', '数据库设计六个阶段里，概念结构设计和逻辑结构设计各产出什么？分 E-R 图合并时有哪三类冲突？', '概念设计得到 E-R 图；逻辑设计把 E-R 图转成关系模式，并确定约束和视图。合并冲突有属性冲突、命名冲突和结构冲突。', '', 0, '数据库系统', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构03-03' AND q.is_deleted = 0);
UPDATE question SET intro = '数据库设计六个阶段里，概念结构设计和逻辑结构设计各产出什么？分 E-R 图合并时有哪三类冲突？', answer = '概念设计得到 E-R 图；逻辑设计把 E-R 图转成关系模式，并确定约束和视图。合并冲突有属性冲突、命名冲突和结构冲突。', question_type = 0,
       knowledge_point = '数据库系统', exam_subject = '系统架构设计师'
WHERE name = '架构03-03' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第3题', 3 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构03-03' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构03-04', 'E-R 图中实体、属性、联系分别用什么图形表示？1:1、1:N、M:N 联系转换成关系模式时怎么处理？', '实体用矩形，属性用椭圆，联系用菱形。1:1 可把联系放到任一端或单独成表；1:N 常把 1 端主键放到 N 端；M:N 必须单独成表，主键由两端主键组成。', '', 0, '数据库系统', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构03-04' AND q.is_deleted = 0);
UPDATE question SET intro = 'E-R 图中实体、属性、联系分别用什么图形表示？1:1、1:N、M:N 联系转换成关系模式时怎么处理？', answer = '实体用矩形，属性用椭圆，联系用菱形。1:1 可把联系放到任一端或单独成表；1:N 常把 1 端主键放到 N 端；M:N 必须单独成表，主键由两端主键组成。', question_type = 0,
       knowledge_point = '数据库系统', exam_subject = '系统架构设计师'
WHERE name = '架构03-04' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第4题', 4 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构03-04' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构03-05', '弱实体和强实体是什么关系？课件例子里，家长相对学生为什么是弱实体？', '弱实体必须依赖强实体才有意义。家长信息依赖学生存在，学生不在则家长记录缺少依附对象。', '', 0, '数据库系统', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构03-05' AND q.is_deleted = 0);
UPDATE question SET intro = '弱实体和强实体是什么关系？课件例子里，家长相对学生为什么是弱实体？', answer = '弱实体必须依赖强实体才有意义。家长信息依赖学生存在，学生不在则家长记录缺少依附对象。', question_type = 0,
       knowledge_point = '数据库系统', exam_subject = '系统架构设计师'
WHERE name = '架构03-05' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第5题', 5 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构03-05' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构03-06', '并、交、差、笛卡尔积、投影、选择、自然连接各得到什么结果？', '并是两表记录的合并去重，交是共同记录，差是第一表有而第二表没有的记录。笛卡尔积是记录两两组合；投影取列，选择取行；自然连接按同名属性值相等合并，并去掉重复列。', '', 0, '数据库系统', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构03-06' AND q.is_deleted = 0);
UPDATE question SET intro = '并、交、差、笛卡尔积、投影、选择、自然连接各得到什么结果？', answer = '并是两表记录的合并去重，交是共同记录，差是第一表有而第二表没有的记录。笛卡尔积是记录两两组合；投影取列，选择取行；自然连接按同名属性值相等合并，并去掉重复列。', question_type = 0,
       knowledge_point = '数据库系统', exam_subject = '系统架构设计师'
WHERE name = '架构03-06' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第6题', 6 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构03-06' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构03-07', '部分函数依赖和传递函数依赖分别指什么？', '若 (A,B) 能决定 C，但单独 A 也能决定 C，则 C 部分依赖于 (A,B)。若 A 决定 B、B 决定 C，且 A 与 B 不等价，则 C 传递依赖于 A。', '', 0, '数据库系统', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构03-07' AND q.is_deleted = 0);
UPDATE question SET intro = '部分函数依赖和传递函数依赖分别指什么？', answer = '若 (A,B) 能决定 C，但单独 A 也能决定 C，则 C 部分依赖于 (A,B)。若 A 决定 B、B 决定 C，且 A 与 B 不等价，则 C 传递依赖于 A。', question_type = 0,
       knowledge_point = '数据库系统', exam_subject = '系统架构设计师'
WHERE name = '架构03-07' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第7题', 7 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构03-07' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构03-08', '超键、候选键、主键、外键、主属性如何区分？三类完整性约束各约束什么？', '超键能唯一标识一行；候选键是去掉冗余属性后的超键；主键是选定的一个候选键；外键引用其他表主键。主属性是候选键里的属性。实体完整性要求主键非空且不重复；参照完整性要求外键要么为空、要么等于被引用的主键；用户定义完整性是业务规则约束。', '', 0, '数据库系统', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构03-08' AND q.is_deleted = 0);
UPDATE question SET intro = '超键、候选键、主键、外键、主属性如何区分？三类完整性约束各约束什么？', answer = '超键能唯一标识一行；候选键是去掉冗余属性后的超键；主键是选定的一个候选键；外键引用其他表主键。主属性是候选键里的属性。实体完整性要求主键非空且不重复；参照完整性要求外键要么为空、要么等于被引用的主键；用户定义完整性是业务规则约束。', question_type = 0,
       knowledge_point = '数据库系统', exam_subject = '系统架构设计师'
WHERE name = '架构03-08' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第8题', 8 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构03-08' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构03-09', '1NF、2NF、3NF、BCNF 各要消除什么问题？', '1NF 要求每个分量不可再分；2NF 消除非主属性对候选键的部分依赖；3NF 再消除传递依赖；BCNF 要求每个决定因素都包含候选键。', '', 0, '数据库系统', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构03-09' AND q.is_deleted = 0);
UPDATE question SET intro = '1NF、2NF、3NF、BCNF 各要消除什么问题？', answer = '1NF 要求每个分量不可再分；2NF 消除非主属性对候选键的部分依赖；3NF 再消除传递依赖；BCNF 要求每个决定因素都包含候选键。', question_type = 0,
       knowledge_point = '数据库系统', exam_subject = '系统架构设计师'
WHERE name = '架构03-09' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第9题', 9 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构03-09' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构03-10', '什么是保持函数依赖的分解、无损连接分解？两个关系模式无损分解的判定条件是什么？', '保持依赖指原有函数依赖在分解后的某些子模式里仍然成立。无损连接指分解后能通过连接还原原关系。只分成两个模式时，公共属性必须能决定其中一个模式的其余属性。', '', 0, '数据库系统', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构03-10' AND q.is_deleted = 0);
UPDATE question SET intro = '什么是保持函数依赖的分解、无损连接分解？两个关系模式无损分解的判定条件是什么？', answer = '保持依赖指原有函数依赖在分解后的某些子模式里仍然成立。无损连接指分解后能通过连接还原原关系。只分成两个模式时，公共属性必须能决定其中一个模式的其余属性。', question_type = 0,
       knowledge_point = '数据库系统', exam_subject = '系统架构设计师'
WHERE name = '架构03-10' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第10题', 10 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构03-10' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构03-11', '事务的 ACID 分别指什么？丢失更新、不可重复读、读脏数据各是怎样发生的？', '原子性、一致性、隔离性、持续性。两个事务先后改同一数据并写回，后写的可能覆盖先写的，造成丢失更新；一个事务两次读取中间被别人改过，造成不可重复读；读到别人未提交又回滚的数据，就是脏读。', '', 0, '数据库系统', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构03-11' AND q.is_deleted = 0);
UPDATE question SET intro = '事务的 ACID 分别指什么？丢失更新、不可重复读、读脏数据各是怎样发生的？', answer = '原子性、一致性、隔离性、持续性。两个事务先后改同一数据并写回，后写的可能覆盖先写的，造成丢失更新；一个事务两次读取中间被别人改过，造成不可重复读；读到别人未提交又回滚的数据，就是脏读。', question_type = 0,
       knowledge_point = '数据库系统', exam_subject = '系统架构设计师'
WHERE name = '架构03-11' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第11题', 11 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构03-11' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构03-12', 'X 锁和 S 锁的规则是什么？三级封锁协议分别能解决哪些并发问题？', '加了 X 锁，其他事务不能再加任何锁；加了 S 锁，其他事务只能再加 S 锁。一级协议在修改前加 X 锁并保持到事务结束，防止丢失更新；二级再要求读前加 S 锁，读完可释放，从而也防止脏读；三级把 S 锁保持到事务结束，从而也能防止不可重复读。', '', 0, '数据库系统', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构03-12' AND q.is_deleted = 0);
UPDATE question SET intro = 'X 锁和 S 锁的规则是什么？三级封锁协议分别能解决哪些并发问题？', answer = '加了 X 锁，其他事务不能再加任何锁；加了 S 锁，其他事务只能再加 S 锁。一级协议在修改前加 X 锁并保持到事务结束，防止丢失更新；二级再要求读前加 S 锁，读完可释放，从而也防止脏读；三级把 S 锁保持到事务结束，从而也能防止不可重复读。', question_type = 0,
       knowledge_point = '数据库系统', exam_subject = '系统架构设计师'
WHERE name = '架构03-12' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第12题', 12 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构03-12' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构03-13', '静态转储和动态转储有何不同？完全备份、差量备份、增量备份的备份范围有何不同？日志在恢复中起什么作用？', '静态转储期间不允许访问数据库；动态转储允许边备份边使用。完全备份拷全部数据；差量备份拷自上次完全备份以来的变化；增量备份拷自上次任意备份以来的变化。日志记录事务操作，故障后用来撤销或重做。', '', 0, '数据库系统', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构03-13' AND q.is_deleted = 0);
UPDATE question SET intro = '静态转储和动态转储有何不同？完全备份、差量备份、增量备份的备份范围有何不同？日志在恢复中起什么作用？', answer = '静态转储期间不允许访问数据库；动态转储允许边备份边使用。完全备份拷全部数据；差量备份拷自上次完全备份以来的变化；增量备份拷自上次任意备份以来的变化。日志记录事务操作，故障后用来撤销或重做。', question_type = 0,
       knowledge_point = '数据库系统', exam_subject = '系统架构设计师'
WHERE name = '架构03-13' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第13题', 13 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构03-13' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构03-14', '分布式数据库的水平分片、垂直分片有何不同？分片透明性指什么？', '水平分片按行拆到不同场地，垂直分片按列拆。分片透明性指用户不必知道表是怎样被拆开存放的。', '', 0, '数据库系统', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构03-14' AND q.is_deleted = 0);
UPDATE question SET intro = '分布式数据库的水平分片、垂直分片有何不同？分片透明性指什么？', answer = '水平分片按行拆到不同场地，垂直分片按列拆。分片透明性指用户不必知道表是怎样被拆开存放的。', question_type = 0,
       knowledge_point = '数据库系统', exam_subject = '系统架构设计师'
WHERE name = '架构03-14' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第14题', 14 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构03-14' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构03-15', '数据仓库的四个特征是什么？它的结构通常分哪四层？', '面向主题、集成、相对稳定、反映历史变化。四层是数据源，存储与管理，OLAP 服务器，以及报表查询等前端工具。', '', 0, '数据库系统', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构03-15' AND q.is_deleted = 0);
UPDATE question SET intro = '数据仓库的四个特征是什么？它的结构通常分哪四层？', answer = '面向主题、集成、相对稳定、反映历史变化。四层是数据源，存储与管理，OLAP 服务器，以及报表查询等前端工具。', question_type = 0,
       knowledge_point = '数据库系统', exam_subject = '系统架构设计师'
WHERE name = '架构03-15' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第15题', 15 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构03-15' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构03-16', '反规范化可能带来什么好处和问题？大数据相对传统数据有哪些常见特点？', '好处是减少连接、降低外键和索引数量，提高查询效率。问题是数据重复、占用更多空间，维护一致性更难，修改可能变慢。大数据常见特点是规模大、类型多、价值密度低、产生和处理速度快。课件另处还提到大规模、高速度、多样化和复杂性等说法。', '', 0, '数据库系统', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构03-16' AND q.is_deleted = 0);
UPDATE question SET intro = '反规范化可能带来什么好处和问题？大数据相对传统数据有哪些常见特点？', answer = '好处是减少连接、降低外键和索引数量，提高查询效率。问题是数据重复、占用更多空间，维护一致性更难，修改可能变慢。大数据常见特点是规模大、类型多、价值密度低、产生和处理速度快。课件另处还提到大规模、高速度、多样化和复杂性等说法。', question_type = 0,
       knowledge_point = '数据库系统', exam_subject = '系统架构设计师'
WHERE name = '架构03-16' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第16题', 16 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构03-16' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构03-17', 'SQL 里 GROUP BY 和 HAVING 各做什么？按某列分组求平均库存时，SELECT 和 GROUP BY 应怎么写？', 'GROUP BY 按列分组，HAVING 给分组结果加条件。求各零件平均库存时，SELECT 写零件号和聚合结果，再用 GROUP BY 零件号。', '', 0, '数据库系统', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构03-17' AND q.is_deleted = 0);
UPDATE question SET intro = 'SQL 里 GROUP BY 和 HAVING 各做什么？按某列分组求平均库存时，SELECT 和 GROUP BY 应怎么写？', answer = 'GROUP BY 按列分组，HAVING 给分组结果加条件。求各零件平均库存时，SELECT 写零件号和聚合结果，再用 GROUP BY 零件号。', question_type = 0,
       knowledge_point = '数据库系统', exam_subject = '系统架构设计师'
WHERE name = '架构03-17' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第17题', 17 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构03-17' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '数据库三级模式里，视图、基本表、存储文件分别对应哪一级？', '视图对应外模式，基本表对应模式，存储文件对应内模式。', '系统架构设计师', 1 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '数据库三级模式里，视图、基本表、存储文件分别对应哪一级？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '视图对应外模式，基本表对应模式，存储文件对应内模式。', exam_subject = '系统架构设计师', order_num = 1, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '数据库三级模式里，视图、基本表、存储文件分别对应哪一级？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '数据的逻辑独立性和物理独立性分别靠哪级映像？', '逻辑独立性靠外模式/模式映像；物理独立性靠模式/内模式映像。', '系统架构设计师', 2 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '数据的逻辑独立性和物理独立性分别靠哪级映像？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '逻辑独立性靠外模式/模式映像；物理独立性靠模式/内模式映像。', exam_subject = '系统架构设计师', order_num = 2, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '数据的逻辑独立性和物理独立性分别靠哪级映像？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'M:N 联系转换成关系模式时必须怎样做？', '单独建一个关系，主键由两端实体的主键共同组成。', '系统架构设计师', 3 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'M:N 联系转换成关系模式时必须怎样做？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '单独建一个关系，主键由两端实体的主键共同组成。', exam_subject = '系统架构设计师', order_num = 3, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'M:N 联系转换成关系模式时必须怎样做？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '投影和选择在关系代数里分别做什么？', '投影取若干列，选择按条件取若干行。', '系统架构设计师', 4 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '投影和选择在关系代数里分别做什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '投影取若干列，选择按条件取若干行。', exam_subject = '系统架构设计师', order_num = 4, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '投影和选择在关系代数里分别做什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '2NF 要消除什么？', '非主属性对候选键的部分函数依赖。', '系统架构设计师', 5 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '2NF 要消除什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '非主属性对候选键的部分函数依赖。', exam_subject = '系统架构设计师', order_num = 5, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '2NF 要消除什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '3NF 在 2NF 之上还要消除什么？', '非主属性对候选键的传递依赖。', '系统架构设计师', 6 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '3NF 在 2NF 之上还要消除什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '非主属性对候选键的传递依赖。', exam_subject = '系统架构设计师', order_num = 6, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '3NF 在 2NF 之上还要消除什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '事务的隔离性是什么意思？', '一个事务的更新在成功提交前，对其他事务不可见。', '系统架构设计师', 7 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '事务的隔离性是什么意思？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '一个事务的更新在成功提交前，对其他事务不可见。', exam_subject = '系统架构设计师', order_num = 7, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '事务的隔离性是什么意思？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '一级封锁协议能解决什么问题？', '防止丢失更新。修改前加排它锁，直到事务结束才释放。', '系统架构设计师', 8 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '一级封锁协议能解决什么问题？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '防止丢失更新。修改前加排它锁，直到事务结束才释放。', exam_subject = '系统架构设计师', order_num = 8, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '一级封锁协议能解决什么问题？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '差量备份和增量备份差在哪里？', '差量备份针对上次完全备份之后的全部变化；增量备份只针对上次备份之后的变化。', '系统架构设计师', 9 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '差量备份和增量备份差在哪里？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '差量备份针对上次完全备份之后的全部变化；增量备份只针对上次备份之后的变化。', exam_subject = '系统架构设计师', order_num = 9, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '差量备份和增量备份差在哪里？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '数据仓库“相对稳定”指什么？', '数据进入仓库后会长期保存，主要供查询，很少修改和删除，通常定期加载刷新。', '系统架构设计师', 10 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '数据仓库“相对稳定”指什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '数据进入仓库后会长期保存，主要供查询，很少修改和删除，通常定期加载刷新。', exam_subject = '系统架构设计师', order_num = 10, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '数据仓库“相对稳定”指什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '水平分片和垂直分片分别按什么拆表？', '水平按记录行拆，垂直按属性列拆。', '系统架构设计师', 11 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '水平分片和垂直分片分别按什么拆表？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '水平按记录行拆，垂直按属性列拆。', exam_subject = '系统架构设计师', order_num = 11, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '水平分片和垂直分片分别按什么拆表？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '反规范化为什么可能提高查询速度？', '通过增加冗余列、派生列或合并表，减少查询时的连接。', '系统架构设计师', 12 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '反规范化为什么可能提高查询速度？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '通过增加冗余列、派生列或合并表，减少查询时的连接。', exam_subject = '系统架构设计师', order_num = 12, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '反规范化为什么可能提高查询速度？' AND is_deleted = 0;

-- 04 嵌入式技术
UPDATE learn_card SET title = '嵌入式技术', summary = '嵌入式技术', content = '## 第 1 页

嵌入式技术历年真题考情：本章节偶尔会考到，一般也是占3一5分。第二版更新：本章节之前考的时候就一直超纲，本来以为改版后会增加内容，谁知道第二版教材2．4关于嵌入式的描述十分简略，只介绍了基本概念，所以大家还是以我们视频为主了，但真的考到，估计还是会有50％超纲内容，只能通过每年直播讲题补充。主要变化在嵌入式系统组成和特点说法改变。嵌入式微处理器体系结构微处理器分类多核处理器嵌入式软件嵌入式系统栌嵌入式实时操作系统嵌入式软件设计软件开发工具1嵌入式微处理体系结构令冯诺依曼结构传统计算机采用冯·诺依曼(vonNeumann)结构，也称普林斯顿结构是一种将程序指令存储器和数据存储器合并在一起的存储器结构地址存储器程序计数器(PC)（指令）CPU0冯·诺依曼结构的计算机程序和数据共用一个存储空间，程序指令存储地址和数据存储地址指向同一个存储器的不同物理位置令本用单一的地址及数据总线，程序指令和数据的宽度相同。0处理器执行指令时，先从储存器中取出指令解码，再取操亻乍数执行运算，即使单条指令也要耗费丿个甚至几十个周期，在高速运算时，在传输通道上会出现瓶颈效应。

## 第 2 页

1嵌入式微处理体系结构0哈佛结构哈佛结构是一种并行体系结构，它的主要特点是将程序和数据存储在不同的存储空间中，即程序存储器和数据存储器是两个相互独立的存储器，每个存储器独立编址、独立访问地址程序计数器数据程序存储器（PC）CPU地址数据数据存储器令与两个存储器相对应的是系统中的两套独立的地址总线和数据总线0这种分离的程序总线和数据总线可允许在一个机器周期内同时获取指令字（来自程序存储器）和操作数（来自数据存储器），从而提高了执行速度，使数据的吞吐率提高了1倍。2微处理器分类令根据嵌入式微处理器的字长宽度，可分为4位、8位、16位、32位和64位。一般把16位及以下的称为嵌入式微控制器(EmbeddedMicrocontroller),32位及以上的称为嵌入式微处理器。令如果按系统集成度划分，可分为两类：一种是微处理器内部仅包含单纯的中央处理器单元，称为一般用途型微处理器：另一种则是将、ROM、及等部件集成到同一个芯片上，称为单芯片微控制器Microcontroller)0如果根据用途分类一般分为嵌入式微控制器MCU、嵌入式微处理器MPU、嵌入式数字信号处理器DSp、嵌入式片上系统soc等。0嵌入式微控制器MCU的典型代表是单片机其片上夕卜设资源比较丰富，适合于控制。MCIJ芯片内部集成 ℃ M/EPROM、RAM、总线、总线逻辑、定时/计数器、看门狗、I/O、串行口、脉宽调制输出、A/D、D/A、FlashRAM、EEPROM等各种必要功能和外设。和嵌入式微处理器相比，微控制器的最大特点是单片化，体积大大减小，从而使功耗和成本下降、可靠性提高，其片上夕卜设资源一般较丰富，适合于控制，是嵌入式系统工业的主儿。

## 第 3 页

23微处理器分类0嵌入式微处理器MPU由通用计算机中的演变而来。它的特征是具有32位以上的处理器，具有较高的性能，当然其价格也相应较高。但与计算机处理器不同的是，在实际嵌入式应用中，只保留和嵌入式应用紧密相关的功能硬件，去除其他的冗余功能部分，这样就以最低的功耗和资源实现嵌入式应用的特殊要求。与工业控制计算机相比，嵌入式微处理器具有体积小、重量轻、成本低、可靠性高的优点。目前常见的有ARM、MIPS、POWERpc等。令嵌入式数字信号处理器Dsp是专门用于信号处理方面的处理器其在系统纟吉构和指令算法方面进行了特殊设计，具有很高的编译效率和指令的执行速度采用哈佛结构，流水线处理，其处理速度比最决的CPIJ还快10．50倍。在数字滤波、FFT、谱分析等各种仪器上DSP获得了大规模的应用。0嵌入式片上系统soc,是追求产品系统最大包容的集成器件。s。c最大的特点是成功实现了软硬件无缝结合，直接在处理器片内嵌入操作系统的代码模块。是一个有专用目标的集成电路，其中包含完整系统并有嵌入软件的全部内容。多核处理器0多核指多个微处理器内核，是将两个或更多的微处理器封装在一起，集成在一个电路中。多核处理器是单枚芯片，能够直接捶入单一的处理器插槽中。多核与多CPU相比，很好的降低了计算机系统的功耗和体积。在多核技术中，由操作系统软件进行调度，多进程，多线程并发都可以2个或多个内核工作协调实现方式令对称多处理技术SMP：将2颗完全一样的处理器封装在一个芯片内，达到双倍或接近双倍的处理性能，节省运算资源。0非对称处理技术AMp2个处理内核彼此不同，各自处理和执行特定的功能，在软件的协调下分担不同的计算亻壬务。多核CPU的调度0多核cpIJ环境下进程的调度算法一般有全局队列调度和局部队列调度两种全局队列调度是指操作系统维护一个全局的任务等待队列，当系统中有一个空闲时，操作系统就从全局亻壬务等待队列中选取就绪任务开始执行，核心利用率高。0局部队列调度是操作系统为每个cpIJ内核维护一个局部的任务等待队列，当系统中有一个cpu内核空闲时，就从该核心的任务等待队列中选取适当的任务执行，优点是无需在多个CPU之间切换。

## 第 4 页

考试真题嵌入式处理器是嵌入式系统的核心部件，一般可分为嵌入式微处理器（MpU）、微控制器（MCU）、数字信号处理器（）和片上系统（soc）。以下叙述中，错误的是（）。A．MPIJ在安全和可靠性等方面进行增强，适用于运算量较大的智能系统B，MCU典型代表是单片机，体积小从而使功耗和成本下降c．DSp处理器对系统纟吉构和指令进行了特殊设计，适合数字信号处理D．soc是一个有专用目标的集成电路，其中包括完整系统并有嵌入式软件的全部内容答案：A以下关于多核处理器的说法中，不正确的是（）。采用多核处理器可以降低计算机系统的功耗和体积B、SMP、BMP和AMP是多核处理器系统通常采用的三种结构，采用哪种结构与应用场景相关，而无须考虑硬件的组成差异c、在多核处理器中，计算机可以同时执行多个进程，而操作系统中的多个线程也可以并行执行D、多核处理器是将两个或更多的独立处理器封装在一起，集成在一个电路中0木．1嵌入式软件令嵌入式软件是指应用在嵌入式计算机系统当中的各种软件，除了具有通用软件的一般特性，还具有一些与嵌入式系统相关的特点，包括：规模较小、开发难度大、实时性和可靠性要求高、要求固化存储嵌入式软件分类令系统软件，控制和管理嵌入式系统资源，为嵌入式应用提供支持的各种软件，如设备驱动程序、嵌入式操作系统、嵌入式中间件等。0应用软件：嵌入式系统中的上层软件，定义了嵌入式设备的主要功能和用途，并负责与用户交互，一般面向特定的应用领域，如飞行控制软件、手机软件、地图等。0支撑软件：辅助软件开发的工具软件，如系统分析设计工具、在线仿真工具、交叉编译器等。

## 第 5 页

1嵌入式软件0板级支持包(BSP)是介于主板硬件和操作系统中驱动层程序之间的一层般认为它属于操作系统一部分，主要是实现对操作系统的支持，为上层的驱动程序提供访问硬件设备寄存器的函数包，使之能够更好的运行于硬件主板。0具体功能包括：1．单板硬件初始化，主要是的初始化，为整个软件系统提供底层硬件支持2．为操作系统提供设备驱动程序和系统中断服务程序3．定制操作系统的功能，为软件系统提供一个实时多任务的运行环境4．初始化操作系统，为操作系统的正常运行做好准备。令主要具有以下两个特点。O硬件相关性，因为嵌入式实时系统的硬件环境具有应用相关生而作为上层软件与硬件平台之间的接口，需为操作系统提亻共操亻乍和控制具体硬件的方法。 @操作系统相关性，不同的操作系统具有各自的软件层次结构，因此不同操作系统具有特定的硬件接口形式。0一般来说，BSp主要包括两个方面的内容：引导加载程序B。。tL。ader和设备驱动程序1嵌入式软件BootLoadr是嵌入式系统加电后运行的第一段软件代码，是在操亻乍系统内核运行之前运行的一小段程序通过这段程序，可以初始化硬件设备、建立内存空间的映射图，从而将系统的软硬件环境设置到一个合适的状态，以便为最终调用操作系统内核做好准备一般包括以下功能．0片级初始化主要成微处理器的初始化，包括设置微处理器的核心寄存器和控制寄存器、微处理器的核心工作模式及其局部总线模式等。片级初始化把微处理器从上电时的默认状态逐步设置成系统所要求的工作状态。这是一个纟屯硬件的初始化过程。0板级初始化通过正确地设置各种寄存器的内容来完成微处理器以外的其他硬件设备的初始化。例如犭初始化LED显示设备、初始化定时器、设置中断控制寄存器、初始化串口通信、初始化内存控制器、建立内存空间的地址映射等。在此过程中，除了要设置各种硬件寄存器以夕卜，还要设置某些软件的数据结构和参数。因此，这是一 ^ 同时包含有软件和硬件在内的初始化过程。0加载内核（系统级初始化）丬夕操作系统和应用程序的映像从F《ash存储器复制到系统的内存当中，然后跳转到系统内核的第一条指令处继续执行。

## 第 6 页

1嵌入式软件0在一个嵌入式系统当中，操作系统是可能有也可能无的。但无论如何，设备驱动程序是必不可少的。所讠胃的设备驱动程序，就是一组库函数，用来对硬件进行初始化和管理，并向上层软件提供良好的访问接口令对于不同的硬件设备来说，它们的功能是不一样的，所以它们的设备驱动程序也是不一样的。但是一般来说，大多数的设备驱动程序都会具备以下的一些基本功能。硬件启动：在开机上电或系统重启的时候，对硬件进行初始化。硬件关闭：将硬件设置为关机状态。硬件停用：暂停使用这个硬件。硬件启用．重新启用这个硬件。读操作：从硬件中读取数据。写操作：往硬件中写入数据。嵌入式系统0嵌入式系统的组成：一般嵌入式系统由嵌入式处理器、相关支撑硬件、嵌入式操作系统、支撑软件以及应用软件一（1）嵌入式处理器。由于嵌入式系统一般是在恶劣的环境条件下工作，与一般处理器相比，嵌入式处理器应可抵抗恶劣环境的影响，比如高温、寒冷、电磁、加速度等环境因素。为适应恶劣环境，嵌入式处理器芯片除满足低功耗、体积小等需求夕卜，根据不同环境需求，其工艺可分为民用、工业和军用等三个档次。（2）相关支撑硬件。相关支撑硬件是指除嵌入式处理器以外的构成系统的其他硬件，包括存储器、定时器、总线、 ℃ 接口以及相关专用硬件。（3）嵌入式操作系统。嵌入式操作系统是指运行在嵌入式系统中的基础软件，主要用于管理计算机资源和应用软件。与通用操作系统不同，嵌入式操亻乍系统应具备实时生可剪裁性和安全性等特征。（4）支撑软件。支撑软件是指为应用软件开发与运行提供公共服务、软件开发、调试能力的软件，支撑软件的公共服务通常运行在操作系统之上，以库的方式被应用软亻牛所引用。（5）应用软件。应用软件是指为完成嵌入式系统的某一特定目标所开发的软件。

## 第 7 页

嵌入式系统令嵌入式系统应具备以下特性：（1）专用性强。嵌入式系统面向特定应用需求，能够把通用cpIJ中许多由板卡完成的任务集成在芯片内部，从而有利于嵌入式系统的小型化。（2）技术融合。嵌入式系统将先进的计算机技术、通信技术、半导体技术和电子技术与各个行业的具体应用相结合，是一个技术密集、资金密集、高度分散、不断创新的知识集成系统。（3）软硬一体软件为主。软件是嵌入式系统的主体，有甲核。嵌入式系统的硬件和软件都可以高效地设计，量体裁衣，去除冗余，可以在同样的硅片面积上实现更高的性能。（4）比通用计算机资源少。由于嵌入式系统通常只完成少数几个任务。设计时考虑到其经济性，不能使用通用这就意味着管理的资源少，成本低，结构更简单。程序代码固化在非易失存储器中。为了提高执行速度和系统可靠性，嵌入式系统中的软亻牛一般都固化在存储器芯片或单片机本身中，而不是存在磁盘中。需专门开发工具和环境。嵌入式系统本身不具备开发能力，即使设计完成以后，用户通常也不能对其中的程序功能进行修改，必须有一套开发工具和环境才能进行开发。体积小、价格低、工艺先进、性能价格比高、系统配置要求低、实时性强（8）对安全》生和可靠性的要求高。嵌入式系统0嵌入式系统分类根据不同用途可将嵌入式系统划分为嵌入式实时系统和嵌入式非实时系统两种，而实时系统又可分为强实时系统和弱实时系统。如果从安全茌要求看，嵌入式系统还可分为安全攸关系统和非安全攸关系统令嵌入式系统分为硬件层、抽象层、操作系统层、中间件层和应用层等5层。（1）硬件层。硬件层主要是为嵌入式系统提供运行支撑的硬件环境，其核心是微处理器、存储器(ROM、SDRAM、Flash等）、 | /0接口(A/D、D/A、 | /0等）和通用设备以及总线、电源、时钟等。（2）抽象层。在硬件层和软件层之间为抽象层，主要实现对硬件层的硬件进行抽象，为上层应用（操作系统〉提供虚拟的硬件资源：板级支持包（）是一种硬件驱动软件，它是面向硬件层的硬件芯片或电路进行驱动，为上层操作系统提供对硬件进行管理的支持。（3）操作系统层。操作系统层主要由嵌入式操作系统、文件系统、图形用户接口、网络系统和通用组件等可配置模块组成。（4）中间件层。中间亻牛层一般位于操作系统之上，管理计算机资源和网络通信，中间件层是连接两个独立应用的桥梁。（5）应用层。应用层是指嵌入式系统的具体应用，主要包括不同的应用软件。

## 第 8 页

22嵌入式系统令嵌入式数据库系统EDBMS1·使用环境的特点：（1）设备随时移动性。嵌入式数据库主要用在移动信息设备上，设备的位置经常随使用者一起移动。网络频繁断接。移动设备或移动终端在使用的过程中，位置经常发生变化，同时也受到使用方式、电源、无线通信和网络条件等因素的影响。所以，一般并不持续保持网络连接，而是经常主动或被动地间歇性断接和连接。（3）网络条件多样化。由于移动信息设备位置的经常变化，导致它们与数据库服务器在不同的时间可能通过不同的网络系统连接，这些网络在带宽、通信代价、网络延迟和Qos等方面可能有所差异。（4）通信能力不对称。由于受到移动设备资的源限制，移动设备与服务器之间的网络通信能力是非对称的。移动设备的发送能力都非常有限，使得数据库服务器到移动设备的下行通信带宽和移动设备到数据库服务器之间的上行带宽相差很大。嵌入式系统2·系统组成一个完整的EDBMS由若干子系统组成，包括主数据库、同步服务器、嵌入式数据库和连接网络等几个子系统：嵌入式移动数据库在实际应用中必须解决好数据的一致性（复制性）、高效的事务处理和数据的安全性等关键问题。网絡数#厍应敵据悫管地系统嵌人式敵揲嗥同步务器数服务器主数据库管0苁統主数据库

## 第 9 页

23嵌入式系统令嵌入式操作系统EOS与通用操作系统相比，EOS主要有以下特点，（1）微型化。的运行平台不是通用计算机，而是嵌入式系统。这类系统一般没有大容量的内存，几乎没有外存，因此，必须做得小巧以占用尽量少的系统资代码质量高。在大多数嵌入式应用中，存储空间依然是宝贵的资源，这就要求程序代码的质量要高，代码要尽量精简。（3）专业化。嵌入式系统的硬件平台多种多样，处理器的更新速度快，每种处理器都是针对不同的应用领域而专门设计的。因此，Eos要有很好适应性和移植性，还要支持多种开发平台。（4）实时性强。嵌入式系统广泛应用于过程控制、数据采集、通信、多媒体信息处理等要求实时响应的场合，因此，实时性成为EOS的又一特点。（5）可裁减和可配置。应用的多样性要求具有较强的适应能力，能够根据应用的特点和具体要求进行灵活配置和合理裁减，以适应微型化和专业化的要求。嵌入式实时操作系统0嵌入式实时系统是一种完全嵌入受控器件内部，为特定应用而设计的专用计算机系统。在嵌入式实时系统中，要求系统在投入运行前即具有确定性和可顺测性令可预测性是指系统在运行之前，其功能、响应特性和执行结果是可预测的令确定性是指系统在给定的初始状态和输入条件下，在确定的时间内给出确定的结果令实时操作系统（RTOS）的特点当外界事件或数据产生时，能够接受并以足够快的速度予以处理其处理的结果又能在规定的时间之内来控制生产过程或对处理系统做出快速响应，并控制所有实时任务协调一致运行。令因而，提供及时响应高可靠性是其主要特点。令实时操亻乍系统有硬实时和软实时之分，硬实时要求在规定的时间内必须完成操作，这是在操亻乍系统设计时保证的；软实时则只要按照任务的优先级，尽可能快地完成操作即可。

## 第 10 页

3嵌入式实时操作系统0实时操作系统的特征O高精度计时系统计时精度是影响实时陸的一个重要因素。在实时应用系统中，经常需要精确确定实时地操作某个设备或执行某个任务，或精确的计算一个时间函数。这些不仅依赖于一些硬件提供的时钟精度，也依赖于实时操作系统实现的高精度计时功能。 @多级中断机制一个实时应用系统通常需要处理多种外部信息或事件，但处理的紧迫程度有轻重缓急之分。有的必须立即作出反应，有的则可以延后处理。因此，需要建立多级中断嵌套处理机制，以确保对紧迫程度较高的实时事件进行及时响应和处理。O实时调度机制实时操亻乍系统不仅要及时响应实时事件中断，同时也要及时调度运行实时任务。但是，处理机调度并不能随心所欲的进行，因为涉及到两个进程之间的切换，只能在确保 " 安全切换 " 的时间点上进行，实时调度机制包括两个方面，一是在调度策略和算法上保证优先调度实时任务；二是建立更多 " 安全切换 " 时间点，保证及时调度实时任务。考试真题以下关于RTOs（实时操作系统）的叙述中，不正确的是（）。A．RTOs不能针对硬件变化进行结构与功能上的配置及裁剪B．RTOS可以根据应用环境的要求对内核进行裁剪和重配c，RTOS的首要任务是调度一切可利用的资源来完成实时控制任务D.RTOS实质上就是一个计算机资源管理程序，需要及时响应实时事件和中断凵木·以下描述中，（）不是嵌入式操作系统的特点。A．面向应用，可以进行裁剪和移植B．用于特定领域，不需要支持多任务c．可靠性高，无需人工干预独立运行，并处理各类事件和故障D．要求编码体积小，能够在嵌入式系统的有效存储空间内运行

## 第 11 页

嵌入式软件设计一个典型的交叉平台开发环境，包含三个高度集成的部分：（1）运行在宿主机和目标机上的强有力的交叉开发工具和实用程序（2）运行在目标机上的高性能、可裁剪的实时操亻乍系统（3）连接宿主机和目标机的多种通信方式，例如，以太网、、串口等。牯主机驻欤件与代码宿主机系统嵌入式软件设计拄留系统标机系统0交叉编译：嵌入式软件开发所采用的编译为交叉编译。所谓交叉编译就是在一个平台上生成可以在另一个平台上执行的代码。编译的最主要的工作就在将程序转化成运行该程序的cpIJ所能识别的机器代码，由于不同的体系纟吉构有不同的指令系统。因此，不同的CPU需要有相应的编译器，而交叉编译就如同翻译一样，扌巴相同的程序代码翻译成不同CPIJ的对应可执行二进制文件。嵌入式系统的开发需要借助宿主机（通用计算机）来编译出目标机的可执行代0交叉调试：嵌入式软件经过编译和链接后即进入调试阶段，调试是软件开发过程中必不可少的一个环节，嵌入式软件开发过程中的交叉调试与通用软件开发过程中的调试方式有很大的差别。在嵌入式软件开发中，调试时采用的是在宿主机和目标机之间进行的交叉调试调试器仍然运行在宿主机的通用操作系统之上，但被调试的进程却是运行在基于特定硬件平台的嵌入式操作系统中，调试器和被调试进程通过串口或者网络进行通信，调试器可以控制、访问被调试进程，读取被调试进程的当前状态，并能够改变被调试进程的运行状态。

## 第 12 页

2软件开发工具令嵌入式软件的开发可以分为几个阶段·编码、交叉编译、交叉调试。0编辑器：用于编写嵌入式源代码程序，从理论上来说，任何一个文本编辑器都可以用来编写源代码。各种集成开发环境会提供功能强大的编辑器，如vs系列、eclipse、keikcss等。常见的独显编辑器：UE、sourcelnsight、vim等。0编译器gcc：编译阶段的工作是用交叉编译工具处理源代码，生成可执行的目标文件，在嵌入式系统中，由于宿主机和目标机系统不一样，需要使用交叉编译，GNIJc/C++(gcc)是目前常用的一种交叉编译器，支持非常多的宿主机/目标机组合。令调试器gdb在开发嵌入式软件时，交叉调试是必不可少的一步。嵌入式软件调试特点．调试器运行在宿主机上，被调试程序运行在目标机上。调试器通过某种通信方式与目标机建立联系，如串口、并口、网络、JTAG等。在目标机上一般有调试器的某种代理，能配合调试器一起完成对目标机上运行程序的调试，可以是软件或支持调试的硬件。gdb是GNU开源组织发布的一个强大的程序调试工具。考试真题以下关于嵌入式系统开发的叙述，正确的是（）。A．宿主机与目标机之间只需要建立逻辑连接B，宿主机与目标机之间只能采用串口通信方式c．在宿主机上必须采用交叉编译器来生成目标机的可执行代码D，调试器与被调试程序必须安装在同一台机器上答案：c',
       category = '系统架构设计师', plan_date = @today + INTERVAL 4 DAY, status = 1, article_id = NULL
WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '架构学习卡片 04' OR title = '嵌入式技术' OR plan_date = @today + INTERVAL 4 DAY);
INSERT INTO learn_card (bootcamp_id, title, summary, content, category, plan_date, est_minutes, status, order_num)
SELECT @archBc, '嵌入式技术', '嵌入式技术', '## 第 1 页

嵌入式技术历年真题考情：本章节偶尔会考到，一般也是占3一5分。第二版更新：本章节之前考的时候就一直超纲，本来以为改版后会增加内容，谁知道第二版教材2．4关于嵌入式的描述十分简略，只介绍了基本概念，所以大家还是以我们视频为主了，但真的考到，估计还是会有50％超纲内容，只能通过每年直播讲题补充。主要变化在嵌入式系统组成和特点说法改变。嵌入式微处理器体系结构微处理器分类多核处理器嵌入式软件嵌入式系统栌嵌入式实时操作系统嵌入式软件设计软件开发工具1嵌入式微处理体系结构令冯诺依曼结构传统计算机采用冯·诺依曼(vonNeumann)结构，也称普林斯顿结构是一种将程序指令存储器和数据存储器合并在一起的存储器结构地址存储器程序计数器(PC)（指令）CPU0冯·诺依曼结构的计算机程序和数据共用一个存储空间，程序指令存储地址和数据存储地址指向同一个存储器的不同物理位置令本用单一的地址及数据总线，程序指令和数据的宽度相同。0处理器执行指令时，先从储存器中取出指令解码，再取操亻乍数执行运算，即使单条指令也要耗费丿个甚至几十个周期，在高速运算时，在传输通道上会出现瓶颈效应。

## 第 2 页

1嵌入式微处理体系结构0哈佛结构哈佛结构是一种并行体系结构，它的主要特点是将程序和数据存储在不同的存储空间中，即程序存储器和数据存储器是两个相互独立的存储器，每个存储器独立编址、独立访问地址程序计数器数据程序存储器（PC）CPU地址数据数据存储器令与两个存储器相对应的是系统中的两套独立的地址总线和数据总线0这种分离的程序总线和数据总线可允许在一个机器周期内同时获取指令字（来自程序存储器）和操作数（来自数据存储器），从而提高了执行速度，使数据的吞吐率提高了1倍。2微处理器分类令根据嵌入式微处理器的字长宽度，可分为4位、8位、16位、32位和64位。一般把16位及以下的称为嵌入式微控制器(EmbeddedMicrocontroller),32位及以上的称为嵌入式微处理器。令如果按系统集成度划分，可分为两类：一种是微处理器内部仅包含单纯的中央处理器单元，称为一般用途型微处理器：另一种则是将、ROM、及等部件集成到同一个芯片上，称为单芯片微控制器Microcontroller)0如果根据用途分类一般分为嵌入式微控制器MCU、嵌入式微处理器MPU、嵌入式数字信号处理器DSp、嵌入式片上系统soc等。0嵌入式微控制器MCU的典型代表是单片机其片上夕卜设资源比较丰富，适合于控制。MCIJ芯片内部集成 ℃ M/EPROM、RAM、总线、总线逻辑、定时/计数器、看门狗、I/O、串行口、脉宽调制输出、A/D、D/A、FlashRAM、EEPROM等各种必要功能和外设。和嵌入式微处理器相比，微控制器的最大特点是单片化，体积大大减小，从而使功耗和成本下降、可靠性提高，其片上夕卜设资源一般较丰富，适合于控制，是嵌入式系统工业的主儿。

## 第 3 页

23微处理器分类0嵌入式微处理器MPU由通用计算机中的演变而来。它的特征是具有32位以上的处理器，具有较高的性能，当然其价格也相应较高。但与计算机处理器不同的是，在实际嵌入式应用中，只保留和嵌入式应用紧密相关的功能硬件，去除其他的冗余功能部分，这样就以最低的功耗和资源实现嵌入式应用的特殊要求。与工业控制计算机相比，嵌入式微处理器具有体积小、重量轻、成本低、可靠性高的优点。目前常见的有ARM、MIPS、POWERpc等。令嵌入式数字信号处理器Dsp是专门用于信号处理方面的处理器其在系统纟吉构和指令算法方面进行了特殊设计，具有很高的编译效率和指令的执行速度采用哈佛结构，流水线处理，其处理速度比最决的CPIJ还快10．50倍。在数字滤波、FFT、谱分析等各种仪器上DSP获得了大规模的应用。0嵌入式片上系统soc,是追求产品系统最大包容的集成器件。s。c最大的特点是成功实现了软硬件无缝结合，直接在处理器片内嵌入操作系统的代码模块。是一个有专用目标的集成电路，其中包含完整系统并有嵌入软件的全部内容。多核处理器0多核指多个微处理器内核，是将两个或更多的微处理器封装在一起，集成在一个电路中。多核处理器是单枚芯片，能够直接捶入单一的处理器插槽中。多核与多CPU相比，很好的降低了计算机系统的功耗和体积。在多核技术中，由操作系统软件进行调度，多进程，多线程并发都可以2个或多个内核工作协调实现方式令对称多处理技术SMP：将2颗完全一样的处理器封装在一个芯片内，达到双倍或接近双倍的处理性能，节省运算资源。0非对称处理技术AMp2个处理内核彼此不同，各自处理和执行特定的功能，在软件的协调下分担不同的计算亻壬务。多核CPU的调度0多核cpIJ环境下进程的调度算法一般有全局队列调度和局部队列调度两种全局队列调度是指操作系统维护一个全局的任务等待队列，当系统中有一个空闲时，操作系统就从全局亻壬务等待队列中选取就绪任务开始执行，核心利用率高。0局部队列调度是操作系统为每个cpIJ内核维护一个局部的任务等待队列，当系统中有一个cpu内核空闲时，就从该核心的任务等待队列中选取适当的任务执行，优点是无需在多个CPU之间切换。

## 第 4 页

考试真题嵌入式处理器是嵌入式系统的核心部件，一般可分为嵌入式微处理器（MpU）、微控制器（MCU）、数字信号处理器（）和片上系统（soc）。以下叙述中，错误的是（）。A．MPIJ在安全和可靠性等方面进行增强，适用于运算量较大的智能系统B，MCU典型代表是单片机，体积小从而使功耗和成本下降c．DSp处理器对系统纟吉构和指令进行了特殊设计，适合数字信号处理D．soc是一个有专用目标的集成电路，其中包括完整系统并有嵌入式软件的全部内容答案：A以下关于多核处理器的说法中，不正确的是（）。采用多核处理器可以降低计算机系统的功耗和体积B、SMP、BMP和AMP是多核处理器系统通常采用的三种结构，采用哪种结构与应用场景相关，而无须考虑硬件的组成差异c、在多核处理器中，计算机可以同时执行多个进程，而操作系统中的多个线程也可以并行执行D、多核处理器是将两个或更多的独立处理器封装在一起，集成在一个电路中0木．1嵌入式软件令嵌入式软件是指应用在嵌入式计算机系统当中的各种软件，除了具有通用软件的一般特性，还具有一些与嵌入式系统相关的特点，包括：规模较小、开发难度大、实时性和可靠性要求高、要求固化存储嵌入式软件分类令系统软件，控制和管理嵌入式系统资源，为嵌入式应用提供支持的各种软件，如设备驱动程序、嵌入式操作系统、嵌入式中间件等。0应用软件：嵌入式系统中的上层软件，定义了嵌入式设备的主要功能和用途，并负责与用户交互，一般面向特定的应用领域，如飞行控制软件、手机软件、地图等。0支撑软件：辅助软件开发的工具软件，如系统分析设计工具、在线仿真工具、交叉编译器等。

## 第 5 页

1嵌入式软件0板级支持包(BSP)是介于主板硬件和操作系统中驱动层程序之间的一层般认为它属于操作系统一部分，主要是实现对操作系统的支持，为上层的驱动程序提供访问硬件设备寄存器的函数包，使之能够更好的运行于硬件主板。0具体功能包括：1．单板硬件初始化，主要是的初始化，为整个软件系统提供底层硬件支持2．为操作系统提供设备驱动程序和系统中断服务程序3．定制操作系统的功能，为软件系统提供一个实时多任务的运行环境4．初始化操作系统，为操作系统的正常运行做好准备。令主要具有以下两个特点。O硬件相关性，因为嵌入式实时系统的硬件环境具有应用相关生而作为上层软件与硬件平台之间的接口，需为操作系统提亻共操亻乍和控制具体硬件的方法。 @操作系统相关性，不同的操作系统具有各自的软件层次结构，因此不同操作系统具有特定的硬件接口形式。0一般来说，BSp主要包括两个方面的内容：引导加载程序B。。tL。ader和设备驱动程序1嵌入式软件BootLoadr是嵌入式系统加电后运行的第一段软件代码，是在操亻乍系统内核运行之前运行的一小段程序通过这段程序，可以初始化硬件设备、建立内存空间的映射图，从而将系统的软硬件环境设置到一个合适的状态，以便为最终调用操作系统内核做好准备一般包括以下功能．0片级初始化主要成微处理器的初始化，包括设置微处理器的核心寄存器和控制寄存器、微处理器的核心工作模式及其局部总线模式等。片级初始化把微处理器从上电时的默认状态逐步设置成系统所要求的工作状态。这是一个纟屯硬件的初始化过程。0板级初始化通过正确地设置各种寄存器的内容来完成微处理器以外的其他硬件设备的初始化。例如犭初始化LED显示设备、初始化定时器、设置中断控制寄存器、初始化串口通信、初始化内存控制器、建立内存空间的地址映射等。在此过程中，除了要设置各种硬件寄存器以夕卜，还要设置某些软件的数据结构和参数。因此，这是一 ^ 同时包含有软件和硬件在内的初始化过程。0加载内核（系统级初始化）丬夕操作系统和应用程序的映像从F《ash存储器复制到系统的内存当中，然后跳转到系统内核的第一条指令处继续执行。

## 第 6 页

1嵌入式软件0在一个嵌入式系统当中，操作系统是可能有也可能无的。但无论如何，设备驱动程序是必不可少的。所讠胃的设备驱动程序，就是一组库函数，用来对硬件进行初始化和管理，并向上层软件提供良好的访问接口令对于不同的硬件设备来说，它们的功能是不一样的，所以它们的设备驱动程序也是不一样的。但是一般来说，大多数的设备驱动程序都会具备以下的一些基本功能。硬件启动：在开机上电或系统重启的时候，对硬件进行初始化。硬件关闭：将硬件设置为关机状态。硬件停用：暂停使用这个硬件。硬件启用．重新启用这个硬件。读操作：从硬件中读取数据。写操作：往硬件中写入数据。嵌入式系统0嵌入式系统的组成：一般嵌入式系统由嵌入式处理器、相关支撑硬件、嵌入式操作系统、支撑软件以及应用软件一（1）嵌入式处理器。由于嵌入式系统一般是在恶劣的环境条件下工作，与一般处理器相比，嵌入式处理器应可抵抗恶劣环境的影响，比如高温、寒冷、电磁、加速度等环境因素。为适应恶劣环境，嵌入式处理器芯片除满足低功耗、体积小等需求夕卜，根据不同环境需求，其工艺可分为民用、工业和军用等三个档次。（2）相关支撑硬件。相关支撑硬件是指除嵌入式处理器以外的构成系统的其他硬件，包括存储器、定时器、总线、 ℃ 接口以及相关专用硬件。（3）嵌入式操作系统。嵌入式操作系统是指运行在嵌入式系统中的基础软件，主要用于管理计算机资源和应用软件。与通用操作系统不同，嵌入式操亻乍系统应具备实时生可剪裁性和安全性等特征。（4）支撑软件。支撑软件是指为应用软件开发与运行提供公共服务、软件开发、调试能力的软件，支撑软件的公共服务通常运行在操作系统之上，以库的方式被应用软亻牛所引用。（5）应用软件。应用软件是指为完成嵌入式系统的某一特定目标所开发的软件。

## 第 7 页

嵌入式系统令嵌入式系统应具备以下特性：（1）专用性强。嵌入式系统面向特定应用需求，能够把通用cpIJ中许多由板卡完成的任务集成在芯片内部，从而有利于嵌入式系统的小型化。（2）技术融合。嵌入式系统将先进的计算机技术、通信技术、半导体技术和电子技术与各个行业的具体应用相结合，是一个技术密集、资金密集、高度分散、不断创新的知识集成系统。（3）软硬一体软件为主。软件是嵌入式系统的主体，有甲核。嵌入式系统的硬件和软件都可以高效地设计，量体裁衣，去除冗余，可以在同样的硅片面积上实现更高的性能。（4）比通用计算机资源少。由于嵌入式系统通常只完成少数几个任务。设计时考虑到其经济性，不能使用通用这就意味着管理的资源少，成本低，结构更简单。程序代码固化在非易失存储器中。为了提高执行速度和系统可靠性，嵌入式系统中的软亻牛一般都固化在存储器芯片或单片机本身中，而不是存在磁盘中。需专门开发工具和环境。嵌入式系统本身不具备开发能力，即使设计完成以后，用户通常也不能对其中的程序功能进行修改，必须有一套开发工具和环境才能进行开发。体积小、价格低、工艺先进、性能价格比高、系统配置要求低、实时性强（8）对安全》生和可靠性的要求高。嵌入式系统0嵌入式系统分类根据不同用途可将嵌入式系统划分为嵌入式实时系统和嵌入式非实时系统两种，而实时系统又可分为强实时系统和弱实时系统。如果从安全茌要求看，嵌入式系统还可分为安全攸关系统和非安全攸关系统令嵌入式系统分为硬件层、抽象层、操作系统层、中间件层和应用层等5层。（1）硬件层。硬件层主要是为嵌入式系统提供运行支撑的硬件环境，其核心是微处理器、存储器(ROM、SDRAM、Flash等）、 | /0接口(A/D、D/A、 | /0等）和通用设备以及总线、电源、时钟等。（2）抽象层。在硬件层和软件层之间为抽象层，主要实现对硬件层的硬件进行抽象，为上层应用（操作系统〉提供虚拟的硬件资源：板级支持包（）是一种硬件驱动软件，它是面向硬件层的硬件芯片或电路进行驱动，为上层操作系统提供对硬件进行管理的支持。（3）操作系统层。操作系统层主要由嵌入式操作系统、文件系统、图形用户接口、网络系统和通用组件等可配置模块组成。（4）中间件层。中间亻牛层一般位于操作系统之上，管理计算机资源和网络通信，中间件层是连接两个独立应用的桥梁。（5）应用层。应用层是指嵌入式系统的具体应用，主要包括不同的应用软件。

## 第 8 页

22嵌入式系统令嵌入式数据库系统EDBMS1·使用环境的特点：（1）设备随时移动性。嵌入式数据库主要用在移动信息设备上，设备的位置经常随使用者一起移动。网络频繁断接。移动设备或移动终端在使用的过程中，位置经常发生变化，同时也受到使用方式、电源、无线通信和网络条件等因素的影响。所以，一般并不持续保持网络连接，而是经常主动或被动地间歇性断接和连接。（3）网络条件多样化。由于移动信息设备位置的经常变化，导致它们与数据库服务器在不同的时间可能通过不同的网络系统连接，这些网络在带宽、通信代价、网络延迟和Qos等方面可能有所差异。（4）通信能力不对称。由于受到移动设备资的源限制，移动设备与服务器之间的网络通信能力是非对称的。移动设备的发送能力都非常有限，使得数据库服务器到移动设备的下行通信带宽和移动设备到数据库服务器之间的上行带宽相差很大。嵌入式系统2·系统组成一个完整的EDBMS由若干子系统组成，包括主数据库、同步服务器、嵌入式数据库和连接网络等几个子系统：嵌入式移动数据库在实际应用中必须解决好数据的一致性（复制性）、高效的事务处理和数据的安全性等关键问题。网絡数#厍应敵据悫管地系统嵌人式敵揲嗥同步务器数服务器主数据库管0苁統主数据库

## 第 9 页

23嵌入式系统令嵌入式操作系统EOS与通用操作系统相比，EOS主要有以下特点，（1）微型化。的运行平台不是通用计算机，而是嵌入式系统。这类系统一般没有大容量的内存，几乎没有外存，因此，必须做得小巧以占用尽量少的系统资代码质量高。在大多数嵌入式应用中，存储空间依然是宝贵的资源，这就要求程序代码的质量要高，代码要尽量精简。（3）专业化。嵌入式系统的硬件平台多种多样，处理器的更新速度快，每种处理器都是针对不同的应用领域而专门设计的。因此，Eos要有很好适应性和移植性，还要支持多种开发平台。（4）实时性强。嵌入式系统广泛应用于过程控制、数据采集、通信、多媒体信息处理等要求实时响应的场合，因此，实时性成为EOS的又一特点。（5）可裁减和可配置。应用的多样性要求具有较强的适应能力，能够根据应用的特点和具体要求进行灵活配置和合理裁减，以适应微型化和专业化的要求。嵌入式实时操作系统0嵌入式实时系统是一种完全嵌入受控器件内部，为特定应用而设计的专用计算机系统。在嵌入式实时系统中，要求系统在投入运行前即具有确定性和可顺测性令可预测性是指系统在运行之前，其功能、响应特性和执行结果是可预测的令确定性是指系统在给定的初始状态和输入条件下，在确定的时间内给出确定的结果令实时操作系统（RTOS）的特点当外界事件或数据产生时，能够接受并以足够快的速度予以处理其处理的结果又能在规定的时间之内来控制生产过程或对处理系统做出快速响应，并控制所有实时任务协调一致运行。令因而，提供及时响应高可靠性是其主要特点。令实时操亻乍系统有硬实时和软实时之分，硬实时要求在规定的时间内必须完成操作，这是在操亻乍系统设计时保证的；软实时则只要按照任务的优先级，尽可能快地完成操作即可。

## 第 10 页

3嵌入式实时操作系统0实时操作系统的特征O高精度计时系统计时精度是影响实时陸的一个重要因素。在实时应用系统中，经常需要精确确定实时地操作某个设备或执行某个任务，或精确的计算一个时间函数。这些不仅依赖于一些硬件提供的时钟精度，也依赖于实时操作系统实现的高精度计时功能。 @多级中断机制一个实时应用系统通常需要处理多种外部信息或事件，但处理的紧迫程度有轻重缓急之分。有的必须立即作出反应，有的则可以延后处理。因此，需要建立多级中断嵌套处理机制，以确保对紧迫程度较高的实时事件进行及时响应和处理。O实时调度机制实时操亻乍系统不仅要及时响应实时事件中断，同时也要及时调度运行实时任务。但是，处理机调度并不能随心所欲的进行，因为涉及到两个进程之间的切换，只能在确保 " 安全切换 " 的时间点上进行，实时调度机制包括两个方面，一是在调度策略和算法上保证优先调度实时任务；二是建立更多 " 安全切换 " 时间点，保证及时调度实时任务。考试真题以下关于RTOs（实时操作系统）的叙述中，不正确的是（）。A．RTOs不能针对硬件变化进行结构与功能上的配置及裁剪B．RTOS可以根据应用环境的要求对内核进行裁剪和重配c，RTOS的首要任务是调度一切可利用的资源来完成实时控制任务D.RTOS实质上就是一个计算机资源管理程序，需要及时响应实时事件和中断凵木·以下描述中，（）不是嵌入式操作系统的特点。A．面向应用，可以进行裁剪和移植B．用于特定领域，不需要支持多任务c．可靠性高，无需人工干预独立运行，并处理各类事件和故障D．要求编码体积小，能够在嵌入式系统的有效存储空间内运行

## 第 11 页

嵌入式软件设计一个典型的交叉平台开发环境，包含三个高度集成的部分：（1）运行在宿主机和目标机上的强有力的交叉开发工具和实用程序（2）运行在目标机上的高性能、可裁剪的实时操亻乍系统（3）连接宿主机和目标机的多种通信方式，例如，以太网、、串口等。牯主机驻欤件与代码宿主机系统嵌入式软件设计拄留系统标机系统0交叉编译：嵌入式软件开发所采用的编译为交叉编译。所谓交叉编译就是在一个平台上生成可以在另一个平台上执行的代码。编译的最主要的工作就在将程序转化成运行该程序的cpIJ所能识别的机器代码，由于不同的体系纟吉构有不同的指令系统。因此，不同的CPU需要有相应的编译器，而交叉编译就如同翻译一样，扌巴相同的程序代码翻译成不同CPIJ的对应可执行二进制文件。嵌入式系统的开发需要借助宿主机（通用计算机）来编译出目标机的可执行代0交叉调试：嵌入式软件经过编译和链接后即进入调试阶段，调试是软件开发过程中必不可少的一个环节，嵌入式软件开发过程中的交叉调试与通用软件开发过程中的调试方式有很大的差别。在嵌入式软件开发中，调试时采用的是在宿主机和目标机之间进行的交叉调试调试器仍然运行在宿主机的通用操作系统之上，但被调试的进程却是运行在基于特定硬件平台的嵌入式操作系统中，调试器和被调试进程通过串口或者网络进行通信，调试器可以控制、访问被调试进程，读取被调试进程的当前状态，并能够改变被调试进程的运行状态。

## 第 12 页

2软件开发工具令嵌入式软件的开发可以分为几个阶段·编码、交叉编译、交叉调试。0编辑器：用于编写嵌入式源代码程序，从理论上来说，任何一个文本编辑器都可以用来编写源代码。各种集成开发环境会提供功能强大的编辑器，如vs系列、eclipse、keikcss等。常见的独显编辑器：UE、sourcelnsight、vim等。0编译器gcc：编译阶段的工作是用交叉编译工具处理源代码，生成可执行的目标文件，在嵌入式系统中，由于宿主机和目标机系统不一样，需要使用交叉编译，GNIJc/C++(gcc)是目前常用的一种交叉编译器，支持非常多的宿主机/目标机组合。令调试器gdb在开发嵌入式软件时，交叉调试是必不可少的一步。嵌入式软件调试特点．调试器运行在宿主机上，被调试程序运行在目标机上。调试器通过某种通信方式与目标机建立联系，如串口、并口、网络、JTAG等。在目标机上一般有调试器的某种代理，能配合调试器一起完成对目标机上运行程序的调试，可以是软件或支持调试的硬件。gdb是GNU开源组织发布的一个强大的程序调试工具。考试真题以下关于嵌入式系统开发的叙述，正确的是（）。A．宿主机与目标机之间只需要建立逻辑连接B，宿主机与目标机之间只能采用串口通信方式c．在宿主机上必须采用交叉编译器来生成目标机的可执行代码D，调试器与被调试程序必须安装在同一台机器上答案：c', '系统架构设计师', @today + INTERVAL 4 DAY, 20, 1, 5
FROM DUAL WHERE @archBc IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM learn_card c WHERE c.bootcamp_id = @archBc AND c.is_deleted = 0
      AND (c.title = '嵌入式技术' OR c.plan_date = @today + INTERVAL 4 DAY)
  );
SET @archDay = (SELECT id FROM learn_card WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '嵌入式技术' OR plan_date = @today + INTERVAL 4 DAY) LIMIT 1);
INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status)
SELECT c.id, '系统架构设计师·嵌入式技术', 1, 4, 14, 1 FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM paper p WHERE p.name = '系统架构设计师·嵌入式技术' AND p.is_deleted = 0);
SET @archPaper = (SELECT id FROM paper WHERE name = '系统架构设计师·嵌入式技术' AND is_deleted = 0 LIMIT 1);
UPDATE paper SET question_total = 14, status = 1, paper_cate_id = (SELECT id FROM paper_cate WHERE name = '系统架构设计师' AND is_deleted = 0 LIMIT 1)
WHERE id = @archPaper;
UPDATE learn_card SET paper_id = @archPaper WHERE id = @archDay;
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构04-01', '冯·诺依曼结构和哈佛结构在程序与数据的存放、总线上有何不同？哈佛结构为什么通常更快？', '冯·诺依曼结构让程序和数据共用同一存储空间和同一套总线；哈佛结构把程序存储器和数据存储器分开，各有独立总线。后者能在同一周期同时取指令和取操作数，吞吐更高。', '', 0, '嵌入式技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构04-01' AND q.is_deleted = 0);
UPDATE question SET intro = '冯·诺依曼结构和哈佛结构在程序与数据的存放、总线上有何不同？哈佛结构为什么通常更快？', answer = '冯·诺依曼结构让程序和数据共用同一存储空间和同一套总线；哈佛结构把程序存储器和数据存储器分开，各有独立总线。后者能在同一周期同时取指令和取操作数，吞吐更高。', question_type = 0,
       knowledge_point = '嵌入式技术', exam_subject = '系统架构设计师'
WHERE name = '架构04-01' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第1题', 1 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构04-01' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构04-02', '嵌入式微处理器按用途通常分成哪几类？MCU 和 MPU 的典型特点是什么？', 'MCU、MPU、DSP、SoC 等。MCU 以单片机为代表，片上外设多，适合控制；MPU 多为 32 位以上，性能较高，但会裁掉与嵌入式应用无关的硬件。', '', 0, '嵌入式技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构04-02' AND q.is_deleted = 0);
UPDATE question SET intro = '嵌入式微处理器按用途通常分成哪几类？MCU 和 MPU 的典型特点是什么？', answer = 'MCU、MPU、DSP、SoC 等。MCU 以单片机为代表，片上外设多，适合控制；MPU 多为 32 位以上，性能较高，但会裁掉与嵌入式应用无关的硬件。', question_type = 0,
       knowledge_point = '嵌入式技术', exam_subject = '系统架构设计师'
WHERE name = '架构04-02' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第2题', 2 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构04-02' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构04-03', 'DSP 为什么适合数字信号处理？SoC 的主要特点是什么？', 'DSP 在结构和指令上针对信号处理做了优化，常采用哈佛结构和流水线。SoC 把较完整的系统集成到专用芯片里，并包含嵌入软件。', '', 0, '嵌入式技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构04-03' AND q.is_deleted = 0);
UPDATE question SET intro = 'DSP 为什么适合数字信号处理？SoC 的主要特点是什么？', answer = 'DSP 在结构和指令上针对信号处理做了优化，常采用哈佛结构和流水线。SoC 把较完整的系统集成到专用芯片里，并包含嵌入软件。', question_type = 0,
       knowledge_point = '嵌入式技术', exam_subject = '系统架构设计师'
WHERE name = '架构04-03' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第3题', 3 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构04-03' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构04-04', 'SMP 和 AMP 有什么区别？多核调度里全局队列和局部队列各有什么特点？', 'SMP 把相同的处理核放在一起，由操作系统统一调度；AMP 的核彼此不同，各自承担特定任务。全局队列让空闲核从公共队列取任务，利用率高；局部队列每个核维护自己的任务队列，减少核间迁移。', '', 0, '嵌入式技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构04-04' AND q.is_deleted = 0);
UPDATE question SET intro = 'SMP 和 AMP 有什么区别？多核调度里全局队列和局部队列各有什么特点？', answer = 'SMP 把相同的处理核放在一起，由操作系统统一调度；AMP 的核彼此不同，各自承担特定任务。全局队列让空闲核从公共队列取任务，利用率高；局部队列每个核维护自己的任务队列，减少核间迁移。', question_type = 0,
       knowledge_point = '嵌入式技术', exam_subject = '系统架构设计师'
WHERE name = '架构04-04' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第4题', 4 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构04-04' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构04-05', '嵌入式软件相对通用软件有哪些特点？系统软件、应用软件、支撑软件各举课件中的例子。', '规模较小、开发难、实时性和可靠性要求高、常常固化存储。系统软件如驱动、嵌入式操作系统、中间件；应用软件如飞行控制、手机应用；支撑软件如交叉编译器、仿真工具。', '', 0, '嵌入式技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构04-05' AND q.is_deleted = 0);
UPDATE question SET intro = '嵌入式软件相对通用软件有哪些特点？系统软件、应用软件、支撑软件各举课件中的例子。', answer = '规模较小、开发难、实时性和可靠性要求高、常常固化存储。系统软件如驱动、嵌入式操作系统、中间件；应用软件如飞行控制、手机应用；支撑软件如交叉编译器、仿真工具。', question_type = 0,
       knowledge_point = '嵌入式技术', exam_subject = '系统架构设计师'
WHERE name = '架构04-05' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第5题', 5 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构04-05' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构04-06', 'BSP 位于哪两层之间？它通常包括哪两部分内容？', 'BSP 介于主板硬件和操作系统驱动层之间，向上层提供访问硬件寄存器的能力。它通常包括引导加载程序和设备驱动程序。', '', 0, '嵌入式技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构04-06' AND q.is_deleted = 0);
UPDATE question SET intro = 'BSP 位于哪两层之间？它通常包括哪两部分内容？', answer = 'BSP 介于主板硬件和操作系统驱动层之间，向上层提供访问硬件寄存器的能力。它通常包括引导加载程序和设备驱动程序。', question_type = 0,
       knowledge_point = '嵌入式技术', exam_subject = '系统架构设计师'
WHERE name = '架构04-06' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第6题', 6 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构04-06' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构04-07', 'BootLoader 的片级初始化、板级初始化和加载内核分别做什么？', '片级初始化设置处理器本身的寄存器和工作模式；板级初始化设置处理器以外的板级硬件；随后把操作系统映像装入内存并跳转到内核入口。', '', 0, '嵌入式技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构04-07' AND q.is_deleted = 0);
UPDATE question SET intro = 'BootLoader 的片级初始化、板级初始化和加载内核分别做什么？', answer = '片级初始化设置处理器本身的寄存器和工作模式；板级初始化设置处理器以外的板级硬件；随后把操作系统映像装入内存并跳转到内核入口。', question_type = 0,
       knowledge_point = '嵌入式技术', exam_subject = '系统架构设计师'
WHERE name = '架构04-07' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第7题', 7 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构04-07' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构04-08', '嵌入式系统一般由哪几部分组成？它有哪些主要特性？', '嵌入式处理器、支撑硬件、嵌入式操作系统、支撑软件和应用软件。特性包括专用性强、技术融合、软硬结合且以软件为主体、资源较少、程序常固化、需要专门开发环境、体积和成本受限、实时性以及较高的安全可靠性要求。', '', 0, '嵌入式技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构04-08' AND q.is_deleted = 0);
UPDATE question SET intro = '嵌入式系统一般由哪几部分组成？它有哪些主要特性？', answer = '嵌入式处理器、支撑硬件、嵌入式操作系统、支撑软件和应用软件。特性包括专用性强、技术融合、软硬结合且以软件为主体、资源较少、程序常固化、需要专门开发环境、体积和成本受限、实时性以及较高的安全可靠性要求。', question_type = 0,
       knowledge_point = '嵌入式技术', exam_subject = '系统架构设计师'
WHERE name = '架构04-08' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第8题', 8 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构04-08' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构04-09', '嵌入式系统五层结构从下到上是什么？抽象层的作用是什么？', '硬件层、抽象层、操作系统层、中间件层、应用层。抽象层把具体硬件抽象成上层可用的资源，BSP 属于这一层。', '', 0, '嵌入式技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构04-09' AND q.is_deleted = 0);
UPDATE question SET intro = '嵌入式系统五层结构从下到上是什么？抽象层的作用是什么？', answer = '硬件层、抽象层、操作系统层、中间件层、应用层。抽象层把具体硬件抽象成上层可用的资源，BSP 属于这一层。', question_type = 0,
       knowledge_point = '嵌入式技术', exam_subject = '系统架构设计师'
WHERE name = '架构04-09' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第9题', 9 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构04-09' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构04-10', '嵌入式数据库的使用环境有哪些特点？一个完整 EDBMS 通常包含哪些部分？', '设备常移动、网络经常断接、网络条件多样、上下行能力不对称。完整系统通常包括主数据库、同步服务器、嵌入式数据库和连接网络。', '', 0, '嵌入式技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构04-10' AND q.is_deleted = 0);
UPDATE question SET intro = '嵌入式数据库的使用环境有哪些特点？一个完整 EDBMS 通常包含哪些部分？', answer = '设备常移动、网络经常断接、网络条件多样、上下行能力不对称。完整系统通常包括主数据库、同步服务器、嵌入式数据库和连接网络。', question_type = 0,
       knowledge_point = '嵌入式技术', exam_subject = '系统架构设计师'
WHERE name = '架构04-10' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第10题', 10 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构04-10' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构04-11', '嵌入式操作系统 EOS 和实时操作系统 RTOS 各强调什么？硬实时和软实时有何不同？', 'EOS 强调微型化、专业化、实时、可裁剪。RTOS 强调及时响应和高可靠。硬实时必须在规定时间内完成；软实时按优先级尽快完成即可。', '', 0, '嵌入式技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构04-11' AND q.is_deleted = 0);
UPDATE question SET intro = '嵌入式操作系统 EOS 和实时操作系统 RTOS 各强调什么？硬实时和软实时有何不同？', answer = 'EOS 强调微型化、专业化、实时、可裁剪。RTOS 强调及时响应和高可靠。硬实时必须在规定时间内完成；软实时按优先级尽快完成即可。', question_type = 0,
       knowledge_point = '嵌入式技术', exam_subject = '系统架构设计师'
WHERE name = '架构04-11' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第11题', 11 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构04-11' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构04-12', '什么是交叉编译、交叉调试？宿主机和目标机分别承担什么角色？', '交叉编译是在一个平台上生成能在另一平台运行的代码；交叉调试是调试器在宿主机上，被调程序在目标机上。宿主机负责开发，目标机是最终运行的嵌入式设备。', '', 0, '嵌入式技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构04-12' AND q.is_deleted = 0);
UPDATE question SET intro = '什么是交叉编译、交叉调试？宿主机和目标机分别承担什么角色？', answer = '交叉编译是在一个平台上生成能在另一平台运行的代码；交叉调试是调试器在宿主机上，被调程序在目标机上。宿主机负责开发，目标机是最终运行的嵌入式设备。', question_type = 0,
       knowledge_point = '嵌入式技术', exam_subject = '系统架构设计师'
WHERE name = '架构04-12' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第12题', 12 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构04-12' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构04-13', '嵌入式软件开发通常经过哪几步？课件认为关于嵌入式开发哪项说法正确？', '编码、交叉编译、交叉调试。正确的是：必须在宿主机上用交叉编译器生成目标机可执行代码。', '', 0, '嵌入式技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构04-13' AND q.is_deleted = 0);
UPDATE question SET intro = '嵌入式软件开发通常经过哪几步？课件认为关于嵌入式开发哪项说法正确？', answer = '编码、交叉编译、交叉调试。正确的是：必须在宿主机上用交叉编译器生成目标机可执行代码。', question_type = 0,
       knowledge_point = '嵌入式技术', exam_subject = '系统架构设计师'
WHERE name = '架构04-13' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第13题', 13 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构04-13' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构04-14', 'gcc 和 gdb 在嵌入式开发里分别做什么？交叉调试时，目标机上通常还要有什么配合？', 'gcc 用来交叉编译，生成目标机可执行文件；gdb 用来交叉调试。目标机上通常还有调试代理，配合宿主机上的调试器完成调试。', '', 0, '嵌入式技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构04-14' AND q.is_deleted = 0);
UPDATE question SET intro = 'gcc 和 gdb 在嵌入式开发里分别做什么？交叉调试时，目标机上通常还要有什么配合？', answer = 'gcc 用来交叉编译，生成目标机可执行文件；gdb 用来交叉调试。目标机上通常还有调试代理，配合宿主机上的调试器完成调试。', question_type = 0,
       knowledge_point = '嵌入式技术', exam_subject = '系统架构设计师'
WHERE name = '架构04-14' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第14题', 14 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构04-14' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '哈佛结构与冯·诺依曼结构的关键差别是什么？', '哈佛结构把程序存储和数据存储分开，并使用独立总线。', '系统架构设计师', 1 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '哈佛结构与冯·诺依曼结构的关键差别是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '哈佛结构把程序存储和数据存储分开，并使用独立总线。', exam_subject = '系统架构设计师', order_num = 1, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '哈佛结构与冯·诺依曼结构的关键差别是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'MCU 的典型代表和主要长处是什么？', '单片机。单片化后体积、功耗和成本下降，片上外设较丰富，适合控制。', '系统架构设计师', 2 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'MCU 的典型代表和主要长处是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '单片机。单片化后体积、功耗和成本下降，片上外设较丰富，适合控制。', exam_subject = '系统架构设计师', order_num = 2, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'MCU 的典型代表和主要长处是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '什么是 SoC？', '面向专用目标、集成较完整系统并包含嵌入软件的芯片。', '系统架构设计师', 3 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '什么是 SoC？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '面向专用目标、集成较完整系统并包含嵌入软件的芯片。', exam_subject = '系统架构设计师', order_num = 3, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '什么是 SoC？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '多核的 SMP 和 AMP 有何不同？', 'SMP 使用相同的核；AMP 使用不同的核，分别处理特定任务。', '系统架构设计师', 4 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '多核的 SMP 和 AMP 有何不同？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = 'SMP 使用相同的核；AMP 使用不同的核，分别处理特定任务。', exam_subject = '系统架构设计师', order_num = 4, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '多核的 SMP 和 AMP 有何不同？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'BSP 的主要作用是什么？', '在硬件和操作系统之间提供支持，让驱动能够访问具体硬件。', '系统架构设计师', 5 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'BSP 的主要作用是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '在硬件和操作系统之间提供支持，让驱动能够访问具体硬件。', exam_subject = '系统架构设计师', order_num = 5, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'BSP 的主要作用是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'BootLoader 在嵌入式系统里何时运行？', '上电后、操作系统内核启动前。', '系统架构设计师', 6 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'BootLoader 在嵌入式系统里何时运行？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '上电后、操作系统内核启动前。', exam_subject = '系统架构设计师', order_num = 6, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'BootLoader 在嵌入式系统里何时运行？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '嵌入式系统为什么通常需要专门的开发环境？', '它自身一般不具备开发能力，程序也常固化，用户通常不能直接改程序。', '系统架构设计师', 7 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '嵌入式系统为什么通常需要专门的开发环境？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '它自身一般不具备开发能力，程序也常固化，用户通常不能直接改程序。', exam_subject = '系统架构设计师', order_num = 7, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '嵌入式系统为什么通常需要专门的开发环境？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '硬实时和软实时的差别是什么？', '硬实时必须在规定时间内完成；软实时按优先级尽快完成即可。', '系统架构设计师', 8 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '硬实时和软实时的差别是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '硬实时必须在规定时间内完成；软实时按优先级尽快完成即可。', exam_subject = '系统架构设计师', order_num = 8, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '硬实时和软实时的差别是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '交叉编译解决什么问题？', '在宿主机上生成能在不同体系结构的目标机上运行的代码。', '系统架构设计师', 9 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '交叉编译解决什么问题？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '在宿主机上生成能在不同体系结构的目标机上运行的代码。', exam_subject = '系统架构设计师', order_num = 9, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '交叉编译解决什么问题？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '交叉调试时，调试器和被调程序分别在哪里运行？', '调试器在宿主机，被调程序在目标机，二者通过串口或网络通信。', '系统架构设计师', 10 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '交叉调试时，调试器和被调程序分别在哪里运行？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '调试器在宿主机，被调程序在目标机，二者通过串口或网络通信。', exam_subject = '系统架构设计师', order_num = 10, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '交叉调试时，调试器和被调程序分别在哪里运行？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '嵌入式数据库面临的网络特点有哪些？', '设备会移动，连接经常中断，网络条件不固定，上下行能力不对称。', '系统架构设计师', 11 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '嵌入式数据库面临的网络特点有哪些？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '设备会移动，连接经常中断，网络条件不固定，上下行能力不对称。', exam_subject = '系统架构设计师', order_num = 11, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '嵌入式数据库面临的网络特点有哪些？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '嵌入式开发为什么必须使用交叉编译器？', '宿主机和目标机的指令系统往往不同，必须在宿主机上生成目标机 CPU 能执行的代码。', '系统架构设计师', 12 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '嵌入式开发为什么必须使用交叉编译器？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '宿主机和目标机的指令系统往往不同，必须在宿主机上生成目标机 CPU 能执行的代码。', exam_subject = '系统架构设计师', order_num = 12, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '嵌入式开发为什么必须使用交叉编译器？' AND is_deleted = 0;

-- 05 计算机网络
UPDATE learn_card SET title = '计算机网络', summary = '计算机网络', content = '## 第 1 页

计算机网络历年真题考情：本章节每年考3一5分左右。第二版更新：但本章节超纲率也有50％第二版教材改版后的25节，同样没有增加以往真题超纲的内容，比较坑人了，还是一些简单的介绍性内容，可能这个编写架构的人默认大家既然考高级，都具备基本的计算机知识能力吧。没有体系化的内容，也只能通过我们每年直播讲题来补充了。主要改变在于网络概述和协议。网络功能和分类0引七层模型TCP/甲协议传输介质通信方式和交换方式甲地址网络规划和设计网络存储技术其他考点补充网络功能和分类计算机网络是计算机技术与通信技术相结合的产物，它实现了远程通信、远程信息处理和资源共享。计算机网络的功能：数据通信、资源共享、管理集中化、实现分布式处理、负载均衡网络性萨指标：速率、带宽（频带宽度或传送线路速率）、吞吐量、时延、往返时间、利用率。网络非性能指标：费用、质量、标准化、可靠性、可扩展性、可升级性、易管理性和可维护性。计算机网络按分布范围和拓扑结构划分如下图所示．网络分类局域网城域网广域网MANWAN分布距离10m左右100m左右10m左右]0km100km以上计算机分布范围房间楼寓校园城市国家或全球传输速率范围4Mbps、IGbps50Kbps、l(K)Mbps9.6Kbps、45Mbps

## 第 2 页

网络功能和分类总线型（利用率低、干扰大、价格低）、星型（交换机形成的局域网、中央单元负荷大）、环型（流动方向固定、效率低扩充难）、树型（总线型的扩充、分级结构）、分布式（任意节点连接、米0管理难成本高）(a)总线型(d)树型通信技术(c)环型(b)星型(e)分布式计算机网络是利用通信技术将数据从一个结点传送到另一结点的过程。通信技术是计算机网络的基础。信道可分为物理信道和逻辑信道。物理信道由传输介质和设备组成，根据传输介质的不同，分为无线信道和有线信道。逻辑信道是指在数据发送端和接收端之间存在的一条虚拟线路，可以是有连接的或无连接的。逻辑信道以物理信道为载体。发信机进行的信号处理包括信源编码、信道编码、交织、脉冲成形和调制。相反地，收信机进行的信号处理包括解调、采样判决、去交织、信道译码和信源译码。如果同时传递多路数据就需要复用技术和多址技术。复用技术是指在一条信道上同时传输多路数据的技术，如TDM时分复用、FDM频分复用和CDM码分复用等。多址技术是指在一条线上同时传输多个用户数据的技术，在接收端把多个用户的数据分离（TDMA时分多址、FDMA频分多址和CDMA码分多址）。作力新一代的移动通信技术，5G特征体现在以下方面。1）基于OFDM优化的波形和多址接入3）OFDM加窗提高多路传输效率5）大规模M | M0：最多256根天线7）频谱共享5G网络的主要特征：服务化架构、网络切片。2）实现可扩展的OFDM间隔参数配直4）灵活框架设计6）毫米波：频率大于24GHz以上的频段8）先进的信道编码设计

## 第 3 页

0引七层模型““在链路上透明地传输位。需要完成的工作包括线路配置、确定数据传输模式、确定信号形式、对信号进行编码、连接传输介质。为此定义了建立、维护和拆除物理链路所具备的机械特性、电气特性、功能特性以及规程特性。单位比特甲分组数据E1A/T1ARS一232、RS一449、巴不可靠的信道变为可靠的信道。为此将比特组成帧，在链帧2·数据链路层路上提供点到点的帧传输，并进行差错控制、流量控制等。3．网络层 '' 在源节点一目的节点之间进行路由选择、拥塞控制、顺序控制、传送包，保证报文的正确性。网络层控制着通信子网的运行，因而它又称为通信子网层。4·传输层提供端一端间可靠的、透明的数据传输，保证报文顺序的正报文段确性、数据的完整性。5．会话层彐通信进程的逻辑名字与物理名字之间的联系提供进程之间建立、管理和终止会话的方法，处理同步与恢复问题。6．表示层见数据转换（包括格式转换、压缩、加密等），提供标准的应用接口、公用的通信服务、公共数据表示方法。V.35、SDLC、STP\\ ATMRARPTCP、RPCsJPEG\\ DESRJ一45、FDDIHDLC、LAPB、PPP、帧中继等、压EE802、 | CMP、丨GMP、ARP、UDPSQL、NFSASCIG下、MPEG、中继器集线器交换器、网桥路由器网关网关网关7·应用层对用户不透明的提供各种服务如E-mai | 。局域网和广域网协议以太网是一种计算机局域网组网技术以太网规范 | EEE802．3是重要的局域网协议，包括：Telnet、FTP、HTTP、SMTP、网关POP3、DNS、DHCP等《EEE802．3《EEE802．3u《EEE8023z《EEE802．3ae标准以太网10Mb/s快速以太网100Mb/s千兆以太网1000Mb/s万兆以太网10Gb/s传输介质为细同轴电缆双绞线光纤或双绞线光纤DMACSMACLength/TypeDATA/PADFCS图2．20以太帧结构上图亻衣次为：目的MAC地址、源MAC地址、长度/类型、数据填充、校验。最小帧长：64字节无线局域网WLAN技术标准：IEEE802．11在WLAN中，通常使用的拓扑结构主要有3种形式：点对点型、HUB型和全分布型。广域网相关技术：同步光网络(SONET，利用光纤进行数字化信息通信）、数字数据网(DDN，利用数字信道提供半永久性连接电路以传输数据）、帧中继()R，数据包交换技术）、异步传输技术(ATM，以信元为基础的面向连接的一种分组交换和复用技术）。

## 第 4 页

TCP/I协议网络协议三要素，语法、语义、时序。其中语法部分规定传输数据的格式，语义部分规定所要完成的功能，时序部分规定执行各种操作的条件、顺序关系等。TCPUDP应用层传输层lnternet层网络接凵层 @禾，《] @牌和-丨匚亘近]TCP/IP协议网络层协议：应用层表示层会话层传输层网络层数据链路层物理层0 | P：网络层最重要的核心协议，在源地址和目的地址之间传送数据报，无连接、不可靠。令 | CMP：因特网控制报文协议，用于在丨P主机、路由器之间传递控制消息。控制消息是指网络通不通、主机是否可达、路由是否可用等网络本身的消息。0ARP和RARP：地址解析协议，ARP是将丨P地址转换为物理地址，RARP是将物理地址转换为 | P地0 | GMP：网络组管理协议，允许因特网中的计算机参加多播，是计算机用做向相邻多目路由器报告多目组成员的协议，支持组播。传输层协议：0TCP：整个TCP/IP协议族中最重要的协议之一，在《P协议提供的不可靠数据数据基础上，采用了重发技术，为应用程序提供了一个可靠的、面向连接的、全双工的数据传输服务。一般用于传输数据量比较少，且对可靠性要求高的场合。0UDP：是一种不可靠、无连接的协议，有助于提高传输速率，一般用于传输数据量大，对可靠性要求不高，但要求速度快的场合。

## 第 5 页

TCP/I协议应用层协议：基于TCP的FTmHTTP等都是可靠传输。基于UDP的DHcmDNS等都是不可靠传输。0FTP：可靠的文件传输协议，用于因特网上的控制文件的双向传输。0HTTP：超文本传输协议，用于从www服务器传输超文本到本地浏览器的传输协议。使用SSL加密后的安全网页协议为HTTPS。0SMTP和POP3：简单邮件传输协议，是一组用于由源地址到目的地址传送邮件的规则，邮件报文采用AS格式表示。0Telnet：远程连接协议，是因特网远程登录服务的标准协议和主要方式。0TFTP：不可靠的、开销不大的小文件传输协议。0SNMP：简单网络管理协议，由一组网络管理的标准协议，包含一个应用层协议、数据库模型和一组资源对象。该协议能鸲支持网络管理系统，泳衣监测连接到网络上的设备是否有任何引起管理师行关注的情况。0DHCP：动态主机配置协议，基于UDP,基于C/S模型，为主机动态分配丨P地址，有三种方式：固定分配、动态分配、自动分配。0DNS：域名解析协议，通过域名解析出丨P地址。TCP/IP协议令协议端口号对照表202123672553服务文件任输协议（扌0文件传输韧议（控制 } Telnet终端仿真议DIICP《服务端，SMTPifiJ中件发议．域名服务器《DNS)端口80696816]162服务超文本传输韧议（田1肀POP3服务器（邮箱接收服务器）間单文僻传输协议过下的0DIICP《客户端）SNMP（轮询SNMP0 }

## 第 6 页

考试真题在0引参考模型中能实现路由选择、拥塞控制与互连功能的层是（）。A.传输层B应用层c.网络层D物理层答案：c在TCP/ | P体系结构中，将《P地址转化为MAC地址的协议是（）A．RARP答案：BB.ARPC. | CMPD.TCP解析：网络层协议ARP，地址转换协议，将网络层的丨P地址转换为物理MAC地址。下列网络互连设备中，属于物理层的是0。A.交换机答案：BB中继器c路由器D.网桥交换技术0数据在网络中转发通常离不开交换机。人们日常使用的计算机通常就是通过交换机接入网络的。令交换机功能包括：集线功能。提供大量可供线缆连接的端口达到部署星状拓扑网络的目的。中继功能。在转发帧时重新产生不失真的电信号桥接功能。在内置的端口上使用相同的转发和过滤逻辑。隔离冲突域功能。将部署好的局域网分为多个冲突域，而每个冲突域都有自己独立的带宽，以提高交换机整体宽带利用效率。令交换机需要实现的功能如下所述。（1）转发路径学习。根据收到数据帧中的源MAC地址建立该地址同交换机端口的映射，写入MAC地址表中。（2）数据转发。如果交换机根据数据帧中的目的MAC地址在建立好的MAC地址表中查询到了，就向对应端口进行转发。（3）数据泛洪。如果数据帧中的目的MAC地址不在MAC地址表中，则向所有端口转发，也就是泛洪。广播帧和组播帧向所有端口（不包括源端口）进行转发。（4）链路地址更新。MAC地址表会每隔一定时间（如300s）更新一次。

## 第 7 页

路由技术令路由功能由路由器来提供，具体包括：（1）异种网络互连，比如具有异种子网协议的网络互连：（2）子网协议转换，不同子网间包括局域网和广域网之间的协议转换：（3）数据路由，即将数据从一个网络依据路由规则转发到另一个网络：（4）速率适配，利用缓存和流控协议进行适配：（5）隔离网络，防止广播风暴，实现防火墙；（6）报文分片和重组，超过接口的MTU报文被分片，到达目的地之后的报文被重组：（7）备份、流量控制，如主备线路的切换和复杂流量控制等。令路由器工作在0引七层协议中的第3层，即网络层。其主要任务是接收来源于一个网络接口的数据包，通常根据此数据包的目地址决定待转发的下一个地址（即下一跳地址）。路由器中维持着数据转发所需的路由表，所有数据包的发送或转发都通过查找路由表来实现。这个路由表可以静态配置，也可以通过动态路由协议自动生成。0一般来说，路由协议可分为内部网关协议(IGP)和外部网关协议(EGP)两类。令网络建设工程可分为网络规划、网络设计和网络实施三个环节。传输介质0双绞线：将多根铜线按规则缠绕在一起，能鸲减少干扰；分为无屏蔽双绞线UTP和屏蔽双绞线，都是由一对铜线簇组成。也即我们常说的网线；双绞线的传输距离在100m以内。STP乙烯套层绝缘层卟解蔽双聚乙烯套层屏蔽层缘屏蔌双线令无屏蔽双绞线UTP：价格低，安装简单，但可靠性相对较低，分为CAT3（3类UTP，速率为CAT4（4类UTP,与3类差不多，无应用）、CAT5（5类UTP，速率为100Mbps，用于快速10Mbps)、以太网）、CAT5E（超5类UTP，速率为1000Mbps）、CAT6（6类UTP，用来替代CAT5E，速率也是1000Mbps)令屏蔽双绞线STP．比之UTP增加了一层屏蔽层，可以有效的提高可靠性，但对应的价格高，安装麻烦，一般用于对传输可靠性要求很高的场合。

## 第 8 页

传输介质令网线有如下两种安装标准：都是八根不同颜色的网线，按照不同的顺序排序，插入水晶头中，区分在第1236四根网线的位置不同琊首琊粽12345678T568A传输介质12345678T568B0光纤：由纤芯和包层组成，传输的光信号在纤芯中传输，然而从PC端出来的信号都是电信号，要经过光纤传输的话，就必须将电信号转换为光信号0多模光纤MMF：纤芯半径较大，因此可以同时传输多种不同的信号，光信号在光纤中以全反射的形式传输，采用发光二极管LED为光源，成本低，但是传输的效率和可靠性都较低，适合于短距离传输其传输距离与传输速率相关，速率为100Mbps时为2KM，速率为1佣0Mbps时为550m。紱人脲冲0单模光纤SMF．纤芯半径很小，一般只能传输一种信号，采用激光二极管LD作为光源，并且只支持激光信号的传播，同样是以全反射形式传播，只不过反射角很大，看起来像一条直线，成本高，但是传输距离远，可靠性高。传输距离可达5KM。输人脲冲出脉冲

## 第 9 页

传输介质0无线信道分为无线电波和红外光波中波无电超短波波地面微波卫星通信方式和交换方式近红外线红外中红外线光远红外线令通信方向：数据通信是指发送方发送数据到接收方，这个传输过程可以分类如下单工：只能由设备A发给设备B，即数据流只能单向流动。半双工：设备A和设备B可以互相通信，但是同一时刻数据流只能单向流动。全双工：设备A和设备B在任意时刻都能互相通信。设备A单向设备B单工， '' 设备A鋈方向，设备B半双工设备A双向设备B全双工

## 第 10 页

通信方式和交换方式同步方式令异步传输：发送方每发送一个字符，需要约定一个起始位和停止位插入到字符的起始和结尾处，这样当接收方接收到该字符时能够识别，但是这样会造成资源浪费，传输效率降低。令同步传输：以数据块为单位进行传输，当发送方要发送数据时，先发送一个同步帧，接收方收到后做好接收准备，开始接收数据块，结束后又会有结束帧确认，这样一次传输一个数据块，效率咼。令串行传输：只有一根数据线，数据只能lbit挨个排队传送，适合低速设备、远距离的传送，般用于广域网中。令并行传输：有多根数据线，可以同时传输多个bit数据，适合高速设备的传送，常用语计算机内部各硬件模块之间。通信方式和交换方式交换方式令电路交换：通信一方进行呼叫，另一方接收后，在二者之间会建立一个专用电路特占力面向连接、实时性高、链路利用率低，一般用于语音视频通信令报文交换：以报文为单位，存储转发模式，接收到数据后先存储，进行差错校验，没有错误则转发，有错误则丢弃，因此会有延时，但可性高，是面向无连接的令分组交换：以分组为单位，也是存储转发模式，因为分组的长度比报文小，所以时延小于报文交换，又可分为三种方式：一数据报是现在主流的交换方式，各个分组携带地址信息，自由的选择不同的路由路径传送到接收方，接收方接收到分组后再根据地址信息重新组装成原数据，是面向无连接的，但是不可靠的。一虚电路：发送方发送一个分组，接收方收到后二者之间就建立了一个虚拟的通信线路二者之间的分组数据交互都通过这条线路传送，在空闲的时候这条线路也可以传输其他数据，是面向连接的，可靠的。信元交换．异步传输模式ATM采用的交换方式，本质是按照虚电路方式进行转发，只不过信元是固定长度的分组共53B，其中5B为头部，48B为数据域，也是面向连接的，可靠的。

## 第 11 页

考试真题以下关于光纤的说法中，错误的是（）A.单模光纤的纤芯直径更细B.单模光纤采用LED作为光源C多模光纤比单模光纤的传输距离近D.多模光纤中光波在光导纤维中以多种模式传播 〖 答案 〗 B数据通信模型按照数据信息在传输链路上的传送方向，可以分为三类。下列选项中，这三类传输方式。A、单工通信：信号只能向一个方向传送B、半双工通信：信息的传递可以是双向的c、全双工通信：通信的双方可以同时发送和接收信息D、全单工通信：信号同时向两个方向传输答案：D（）不属于解析：根据数据信息在传输线上的传送方向，数据通信方式分为单工通信半双工通信和全双工通信3种。丨P地址表示0机器中存放的 | P地址是32位的二进制代码，每隔8位插入一个空格，可提高可读性，为了便于理解和设置，一般会采用点分十进制方法来表示：将32位二进制代码每8位二进制转换成十进制，就变成了4个十进制数而后在每个十进制数间隔中插入．，如下所示，最终为12811．3．31：100000000000101100000011000111111280因为每个十进制数都是由8个二进制数转换而来，因此每个十进制数的取值范围为0一255（掌握二进制转十进制的快速计算方法，牢记2的幂指数值，实现快速转换）。

## 第 12 页

丨P地址表示0分类 | P地址： | P地址分四段，每段八位，共32位二进制数组成。在逻辑上，这32位 | P地址分为网络号和主机号，亻衣据网络号位数的不同，可以将丨P地址分为以下几类：类别保留 | P地址表示点分十进制0，0，0，0127·255·255·255128．0．0．019L255，255，255192．0．0 ℃ 223·255．255·255224·0．0·0239．255．255庵255240·0 ℃ ·0255·255·25s·255最低最高最低最高最低最高最低最高最低最高000000000m00000000000000c00c1111111111111111111111111111111100000000佣000000000000000000c0010111111111111111111111111111111110000000000000000000000000c0011011111111111111111111111111111111000000c00000000c0000000000011101111111111111111111111111111111100000000000000000000000c00111111111111111111111111111111110无分类编址．即不按照ABc类规则，自动规定网络号，无分类编址格式为： | P地址/网络号，示例：128．168．0．11/20表示的 | P地址为128．168．0．11，其网络号占20位，因此主机号占32一20=12位，也可以划分子网。0特殊 | P地址公有地址通过它直接访问因特网。是全网唯一的《P地址。属于非注册地址，专门为组织机构内部使用，不能直接访问因特网，下表所示为私有地址范私有地址围：其他特殊地址如下表所示：全1Net-ID127169．210．0．0．0·10．25555．255．31．255．25S172．16．0．0·192．16&0．、192．1．255.25510172，16·17231192．1 ℃ ·192．1、255在本网络上的本主机在本网络上进行广256全1全1非全0或全1的数非全0或全1的数可以可以可以可以可以可以可以对net-ID上的所有主机进行广播用作本地软件环回瀏之用Windows主机DHCP服务器故障分配，

## 第 13 页

考试真题·把网络117．15．32．0/23划分为117．子网划分0子网划分：一般公司在申请网络时，会直接获得一个范围很大的网络，如一个B类地址，因为主机数之间相差的太大了，不利于分配，我们一般采用子网划分的方法来划分网络，即自定义网络号位数，就能自定义主机号位数，就能根据主机个数来划分出最适合的方案，不会造成资源的浪费令因此就有子网的概念，一般的》P地址按标准划分为ABc类后，可以进行再一步的划分，将主机号拿出几位作为子网号，就可以划分出多个子网，此时《P地址组成为：网络号+子网号+主机号令网络号和子网号都为1，主机号都为0，这样的地址为子网掩码。0要注意的是：子网号可以为全0和全1，主机号不能为全0或全1，因此，主机数需要一2，而子网数不用。令还可以聚合网络为超网，就是划分子网的逆过程，将网络号取出几位作为主机号，此时，这个网络内的主机数量就变多了，成为一个更大的网络。得到的子网是（）个，每个子网中可使用的主机地址是（）个·A.30·答案：cB.3115320/27，C.16CD3232D.34·解析：可知网络号从23变为27，说明拿出了4位作为子网号，可以划分出2 " 4=16个子网，此时，主机号是32一27=5位，共2 " 5一2=30个主机地址（主机地址不能为全0和全1）·分配给某公司网络的地址块是22017．192．0/20，该网络被划分为司网络的子网地址是·A．220．17．203．0·C．220．17．207．0。答案：c个C类子网，不属于该公D.32C.16B．220，17，205．0D．220．17．213．0·解析：共20位网络号，c类子网有24位网络号，因此可以从主机中取4位出来划分C类子网，共2 " 4=16个c类子网，不属于该公司网络子网，也即看前20位网络号是否相同，将选项一一转化为二进制即可。

## 第 14 页

| Pv60主要是为了解决 | pv4地址数不鸲用的情况而提出的设计方案，《pv6具有以下特性：0《Pv6地址长度为128位，地址空间增大了丆96倍；0灵活的 | P报文头部格式，使用一系列固定格式的扩展头部取代了 | Pv4中可变长度的选项字段。《Pv6中选项部分的出现方式也有所变化，使路由器可以简单撸过选项而不做任何处理，加快了报文处理速度；0《Pv6简化了报文头部格式，加快报文转发，提高了吞吐量，0提高安全性，身份认证和隐私权是《Pv6的关键特性；令支持更多的服务类型；0允许协议继续演变，增加新的功能，使之适应未来技术的发展。0《Pv4和 | Pv6的过渡期间，主要采用三种基本技术：（1）双协议栈：主机同时运行叩v4和丨Pv6两套协议栈，同时支持两套协议，一般来说 | Pv4和叩v6地址之间存在某种转换关系，如叩v6的低32位可以直接转换为 | Pv4地址，实现互相通信（2）隧道技术：这种机制用来在 | Pv4网络之上建立一条能够传输 | Pv6数据报的隧道，例如可以将丨Pv6数据报当做《Pv4数据报的数据部分加以封装，只需要加一个 | Pv4的首部，就能在《Pv4网络中传输 | Pv6报文。（3）翻译技术：利用一台专门的翻译设备（如转换网关），在纯 | Pv4和纯丨Pv6网络之间转换 | P报头的地址，同时根据协议不同对分组做相应的语义翻译，从而使纯 | Pv4和纯丨Pv6站点之间能够透明通信。网络规划与设计0三层模型将网络划分为核心层、汇聚层和接入层，每一层都有着特定的作用。0核心层提供不同区域之间的最佳路由和高速数据传送；令汇聚层将网络业务连接到接入层，并且实施与安全、流量、负载和路由相关的策略；0接入层为用户提供了在本地网段访问应用系统的能力，还要解决相邻用户之间的互访需要，接入层要负责一些用户信息（例如用户 | P地址、MAC地址和访问日志等）的收集工作和用户管理功能（包括认证和计费等）。lnternet汇聚交换机防火墙接入交换机接入交换机核心交换机汇聚交换机接入交换机接入交换机

## 第 15 页

网络规划与设计建筑物综合布线系统PDS：（1）工作区子系统：实现工作区终端设备到水平子系统的信息插座之间的互联。（2）水平布线子系统：实现信息插座和管理子系统之间的连接。（3）设备间子系统：实现中央主配线架与各种不同设备之间的连接。（4）垂直干线子系统：实现各楼层设备间子系统之间的互连。（5）管理子系统：连接各楼层水平布线子系统和垂直干缆线，负责连接控制其他子系统为连接其他子系统提供连接手段。（6）建筑群子系统：各个建筑物通信系统之间的互联。考试真题以下关于层次化局域网模型中核心层的叙述，正确的是A.为了保障安全性，对分组要进行有效性检查B．将分组从一个区域高速地转发到另一个区域c．由多台二三层交换机组成D．提供多条路径来缓解通信瓶颈答案：B结构化布线系统分为六个子系统，其中水平子系统（）。A由各种交叉连接设备以及集线器和交换机等设备组成管理了系作区子犟统水+忄子年没备回子图结构化布线示息图B连接了干线子系统和工作区子系统，C由终端设备到信息插座的整个区域组成D.实现各楼层设备间子系统之间的互连答案：B解析：水平子系统是指的，从楼层管理间到信息插口这一段，它连接了垂直干线子系统与工作区子系统。

## 第 16 页

廉价磁盘冗余阵列令RA《D即磁盘冗余阵列技术，将数据分散存储在不同磁盘中，可并行读取，可冗余存储，提高磁盘访问速度，保障数据安全性。0RA《D0将数据分散的存储在不同磁盘中，磁盘利用率100％，访问速度最快，但是没有提供冗余和错误修复技术；0RAIDI在成对的独立磁盘上产生互为备份的数据，增加存储可靠性，可以纠错，但磁盘利用率只有50％；RAID0A3Disk0Disk1廉价磁盘冗余阵列RAID1Disk0Disk10RA用2将数据条块化的分布于不同硬盘上，并使用海明码校验；0RA丨D3使用奇偶校验，并用单块磁盘存储奇偶校验信息（可靠性低于RA《D5）0RA用5在所有磁盘上交叉的存储数据及奇偶校验信息（所有校验信息存储总量为一个磁盘容量，但分布式存储在不同的磁盘上），读/写指针可同时操作；RAID5CIDisk0A2B2Disk1A3C2Disk2B3C3Disk3

## 第 17 页

廉价磁盘冗余阵列令RA《D0+1（是两个RA丨D0，若一个磁盘损坏，则当前RA丨D0无法工作，即有一半的磁盘无法工作）思令RA用1+0（是两个RA《DI，不允许同一组中的两个磁盘同时损坏）与RA《DI原理类似，磁盘利用率都只有50％，但安全性更高。RAID1+0剡00R ℃ 1RAID0+1RAID1R.AID1RAID0RAID004k00k1Disk205302Disk30、k0、k1网络存储技术直接附加存储(DAS)：是指将存储设备通过sc引接口直接连接到一台服务器上使用，其本身是硬件的堆叠，存储操作依赖于服务器，不带有任何存储操作系统。令存在问题：在传递距离、连接数量、传输速率等方面都受到限制。容量难以扩展升级；数据处理和传输能力降低；服务器异常会波及存储器。2．网络附加存储：通过网络接口与网络直接相连，由用户通过网络访问，有独立的存储系统。如下图所示。NAS存储设备类似于一个专用的文件服务器，去掉了通用服务器大多数计算功能，而仅仅提供文件系统功能。以数据为中心，将存储设备与服务器分离，其存储设备在功能上完全独立于网络中的主服务器。客户机与存储设备之间的数据访问不再需要文件服务器的干预，同时它允许客户机与存储设备之间进行直接的数据访问，所以不仅响应速度快，而且数据传输速率也很高。0NAS的性能特点是进行小文件级的共享存取；支持即插即用；可以很经济的解决存储容量不足的问题，但难以获得满意的性能。

## 第 18 页

网络存储技术NAS*处理器络接日服务器内存硬以接LITCP/IPß#å 地子系统服务服务器客户讥厴芻器FC交换扭NAS存储系统的结构磁盘阵叫磁盘阵列磁盘阵列磁芾庳SAN存储系统的结构3．存储区域网(SAN)：SAN是通过专用交换机将磁盘阵列与服务器连接起来的高速专用子网。它没有采用文件共享存取方式，而是采用块(block)级别存储。SAN是通过专用高速网将一个或多个网络存储设备和服务器连接起来的专用存储系统，其最大特点是将存储设备从传统的以太网中分离了出来，成为独立的存储区域网络SAN的系统结构。根据数据传输过程采用的协议，其技术划分为FCSAN（光纤通道）、 | PSAN()P网络）和田SAN（无线带宽）技术。其他考点0网络地址翻译NAT：公司内有很多电脑，在公司局域网内可以互联通信，但是要访问外部因特网时，只提供固定的少量p地址能够访问因特网，将公司所有电脑这个大的地址集合映射到能够访问因特网的少量丨P地址集合的过程就称为NAT。很明显，使用了NAT后，一个公司只有少量固定丨P地址可以上网，大大减少了 | P地址的使用量。令默认网关：一台主机可以有多个网关。默认网关的意思是一台主机如果找不到可用的网关，就把数据包发给默认指定的网关，由这个网关来处理数据包。现在主机使用的网关，一般指的是默认网关。默认网关的丨p地址必须与本机 | p地址在同一个网段内，即同网络号令虚拟局域网VLAN：是一组逻辑上的设备和用户，这些设备和用户并不受物理位置的限制，可以根据功能、部门及应用等因素将它们组织起来，相互之间的通信就好像它们在同一个网段中一样。令VLAN工作在0引参考模型的第2层和第3层，一个VLAN就是一 ^ 广播域，VLAN之间的通信是通过第3层的路由器来完成的。0与传统的局域网技术相比较，VLAN技术更加灵活，它具有以下优点：网络设备的移动、添加和修改的管理开销减少；可以控制广播活动；可提高网络的安全性。

## 第 19 页

其他考点令虚拟专用网VPN．是在公用网络上建立专用网络的技术。其之所以称为虚拟网，主要是因为整个VPN网络的任意两个节点之间的连接并没有传统专网所需的端到端的物理链路，而是架构在公用网络服务商所提供的网络平台，如《nternet、ATM（异步传输模式〉、FrameRelay（帧中继）等之上的逻辑网络，用户数据在逻辑链路中传输。令PPP安全认证介绍：ppp的NCP可以承载多种协议的三层数据包。PPP使用LCP控制多种链路的参数（建立、认证、压缩、回拨）令PPP的认证类型：pap认证是通过二次握手建立认证（明文不加密），chap挑战握手认证协议，通过三次握手建立认证（密文采用MD5加密）。PPP的双向验证，采用的是chap的主验证风格。PPP的加固验证，采用的是两种(pap,chap)验证同时使用0冲突域和广播域：路由器可以阻断广播域和冲突域，交换机只能阻断冲突域，因此一个路由器下可以划分多个广播域和多个冲突域；一个交换机下整体是一个广播域，但可以划分多个冲突域；而物理层设备集线器下整体作为一个冲突域和一个广播域。考试真题一个虚拟局域网是一个（A广播城答案：AB.冲突域c.组播域D.物理上隔离的区域解析：局域网是二层网络，无法隔离广播域，因此局域网整体是一个广播域。以下关于URL的说法中，错误的是A．使用www.abC.com和abC.com打开的是同一个页面B．在地址栏中输入www．abC.com默认使用http协议Cwww，abC.com中的 "www”是主机名D．www．abC.com中的 "abC.com”是域名试题分析：URL：协议：//域名：端口号/路径题中域名部分为：wwwabc.，其顶级域名为c。m，abcc。m为域名，“w为主机名。当URL地址中没有明确协议时，默认使用的http协议。abc.c。m一个域名，当使用abcc。m时解析到 | P地址时，可能解析出多个 | P地址，但不一定是网站服务器的《P地址（wwwabcc。m所对应的 | P地址）试题答案：A',
       category = '系统架构设计师', plan_date = @today + INTERVAL 5 DAY, status = 1, article_id = NULL
WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '架构学习卡片 05' OR title = '计算机网络' OR plan_date = @today + INTERVAL 5 DAY);
INSERT INTO learn_card (bootcamp_id, title, summary, content, category, plan_date, est_minutes, status, order_num)
SELECT @archBc, '计算机网络', '计算机网络', '## 第 1 页

计算机网络历年真题考情：本章节每年考3一5分左右。第二版更新：但本章节超纲率也有50％第二版教材改版后的25节，同样没有增加以往真题超纲的内容，比较坑人了，还是一些简单的介绍性内容，可能这个编写架构的人默认大家既然考高级，都具备基本的计算机知识能力吧。没有体系化的内容，也只能通过我们每年直播讲题来补充了。主要改变在于网络概述和协议。网络功能和分类0引七层模型TCP/甲协议传输介质通信方式和交换方式甲地址网络规划和设计网络存储技术其他考点补充网络功能和分类计算机网络是计算机技术与通信技术相结合的产物，它实现了远程通信、远程信息处理和资源共享。计算机网络的功能：数据通信、资源共享、管理集中化、实现分布式处理、负载均衡网络性萨指标：速率、带宽（频带宽度或传送线路速率）、吞吐量、时延、往返时间、利用率。网络非性能指标：费用、质量、标准化、可靠性、可扩展性、可升级性、易管理性和可维护性。计算机网络按分布范围和拓扑结构划分如下图所示．网络分类局域网城域网广域网MANWAN分布距离10m左右100m左右10m左右]0km100km以上计算机分布范围房间楼寓校园城市国家或全球传输速率范围4Mbps、IGbps50Kbps、l(K)Mbps9.6Kbps、45Mbps

## 第 2 页

网络功能和分类总线型（利用率低、干扰大、价格低）、星型（交换机形成的局域网、中央单元负荷大）、环型（流动方向固定、效率低扩充难）、树型（总线型的扩充、分级结构）、分布式（任意节点连接、米0管理难成本高）(a)总线型(d)树型通信技术(c)环型(b)星型(e)分布式计算机网络是利用通信技术将数据从一个结点传送到另一结点的过程。通信技术是计算机网络的基础。信道可分为物理信道和逻辑信道。物理信道由传输介质和设备组成，根据传输介质的不同，分为无线信道和有线信道。逻辑信道是指在数据发送端和接收端之间存在的一条虚拟线路，可以是有连接的或无连接的。逻辑信道以物理信道为载体。发信机进行的信号处理包括信源编码、信道编码、交织、脉冲成形和调制。相反地，收信机进行的信号处理包括解调、采样判决、去交织、信道译码和信源译码。如果同时传递多路数据就需要复用技术和多址技术。复用技术是指在一条信道上同时传输多路数据的技术，如TDM时分复用、FDM频分复用和CDM码分复用等。多址技术是指在一条线上同时传输多个用户数据的技术，在接收端把多个用户的数据分离（TDMA时分多址、FDMA频分多址和CDMA码分多址）。作力新一代的移动通信技术，5G特征体现在以下方面。1）基于OFDM优化的波形和多址接入3）OFDM加窗提高多路传输效率5）大规模M | M0：最多256根天线7）频谱共享5G网络的主要特征：服务化架构、网络切片。2）实现可扩展的OFDM间隔参数配直4）灵活框架设计6）毫米波：频率大于24GHz以上的频段8）先进的信道编码设计

## 第 3 页

0引七层模型““在链路上透明地传输位。需要完成的工作包括线路配置、确定数据传输模式、确定信号形式、对信号进行编码、连接传输介质。为此定义了建立、维护和拆除物理链路所具备的机械特性、电气特性、功能特性以及规程特性。单位比特甲分组数据E1A/T1ARS一232、RS一449、巴不可靠的信道变为可靠的信道。为此将比特组成帧，在链帧2·数据链路层路上提供点到点的帧传输，并进行差错控制、流量控制等。3．网络层 '' 在源节点一目的节点之间进行路由选择、拥塞控制、顺序控制、传送包，保证报文的正确性。网络层控制着通信子网的运行，因而它又称为通信子网层。4·传输层提供端一端间可靠的、透明的数据传输，保证报文顺序的正报文段确性、数据的完整性。5．会话层彐通信进程的逻辑名字与物理名字之间的联系提供进程之间建立、管理和终止会话的方法，处理同步与恢复问题。6．表示层见数据转换（包括格式转换、压缩、加密等），提供标准的应用接口、公用的通信服务、公共数据表示方法。V.35、SDLC、STP\\ ATMRARPTCP、RPCsJPEG\\ DESRJ一45、FDDIHDLC、LAPB、PPP、帧中继等、压EE802、 | CMP、丨GMP、ARP、UDPSQL、NFSASCIG下、MPEG、中继器集线器交换器、网桥路由器网关网关网关7·应用层对用户不透明的提供各种服务如E-mai | 。局域网和广域网协议以太网是一种计算机局域网组网技术以太网规范 | EEE802．3是重要的局域网协议，包括：Telnet、FTP、HTTP、SMTP、网关POP3、DNS、DHCP等《EEE802．3《EEE802．3u《EEE8023z《EEE802．3ae标准以太网10Mb/s快速以太网100Mb/s千兆以太网1000Mb/s万兆以太网10Gb/s传输介质为细同轴电缆双绞线光纤或双绞线光纤DMACSMACLength/TypeDATA/PADFCS图2．20以太帧结构上图亻衣次为：目的MAC地址、源MAC地址、长度/类型、数据填充、校验。最小帧长：64字节无线局域网WLAN技术标准：IEEE802．11在WLAN中，通常使用的拓扑结构主要有3种形式：点对点型、HUB型和全分布型。广域网相关技术：同步光网络(SONET，利用光纤进行数字化信息通信）、数字数据网(DDN，利用数字信道提供半永久性连接电路以传输数据）、帧中继()R，数据包交换技术）、异步传输技术(ATM，以信元为基础的面向连接的一种分组交换和复用技术）。

## 第 4 页

TCP/I协议网络协议三要素，语法、语义、时序。其中语法部分规定传输数据的格式，语义部分规定所要完成的功能，时序部分规定执行各种操作的条件、顺序关系等。TCPUDP应用层传输层lnternet层网络接凵层 @禾，《] @牌和-丨匚亘近]TCP/IP协议网络层协议：应用层表示层会话层传输层网络层数据链路层物理层0 | P：网络层最重要的核心协议，在源地址和目的地址之间传送数据报，无连接、不可靠。令 | CMP：因特网控制报文协议，用于在丨P主机、路由器之间传递控制消息。控制消息是指网络通不通、主机是否可达、路由是否可用等网络本身的消息。0ARP和RARP：地址解析协议，ARP是将丨P地址转换为物理地址，RARP是将物理地址转换为 | P地0 | GMP：网络组管理协议，允许因特网中的计算机参加多播，是计算机用做向相邻多目路由器报告多目组成员的协议，支持组播。传输层协议：0TCP：整个TCP/IP协议族中最重要的协议之一，在《P协议提供的不可靠数据数据基础上，采用了重发技术，为应用程序提供了一个可靠的、面向连接的、全双工的数据传输服务。一般用于传输数据量比较少，且对可靠性要求高的场合。0UDP：是一种不可靠、无连接的协议，有助于提高传输速率，一般用于传输数据量大，对可靠性要求不高，但要求速度快的场合。

## 第 5 页

TCP/I协议应用层协议：基于TCP的FTmHTTP等都是可靠传输。基于UDP的DHcmDNS等都是不可靠传输。0FTP：可靠的文件传输协议，用于因特网上的控制文件的双向传输。0HTTP：超文本传输协议，用于从www服务器传输超文本到本地浏览器的传输协议。使用SSL加密后的安全网页协议为HTTPS。0SMTP和POP3：简单邮件传输协议，是一组用于由源地址到目的地址传送邮件的规则，邮件报文采用AS格式表示。0Telnet：远程连接协议，是因特网远程登录服务的标准协议和主要方式。0TFTP：不可靠的、开销不大的小文件传输协议。0SNMP：简单网络管理协议，由一组网络管理的标准协议，包含一个应用层协议、数据库模型和一组资源对象。该协议能鸲支持网络管理系统，泳衣监测连接到网络上的设备是否有任何引起管理师行关注的情况。0DHCP：动态主机配置协议，基于UDP,基于C/S模型，为主机动态分配丨P地址，有三种方式：固定分配、动态分配、自动分配。0DNS：域名解析协议，通过域名解析出丨P地址。TCP/IP协议令协议端口号对照表202123672553服务文件任输协议（扌0文件传输韧议（控制 } Telnet终端仿真议DIICP《服务端，SMTPifiJ中件发议．域名服务器《DNS)端口80696816]162服务超文本传输韧议（田1肀POP3服务器（邮箱接收服务器）間单文僻传输协议过下的0DIICP《客户端）SNMP（轮询SNMP0 }

## 第 6 页

考试真题在0引参考模型中能实现路由选择、拥塞控制与互连功能的层是（）。A.传输层B应用层c.网络层D物理层答案：c在TCP/ | P体系结构中，将《P地址转化为MAC地址的协议是（）A．RARP答案：BB.ARPC. | CMPD.TCP解析：网络层协议ARP，地址转换协议，将网络层的丨P地址转换为物理MAC地址。下列网络互连设备中，属于物理层的是0。A.交换机答案：BB中继器c路由器D.网桥交换技术0数据在网络中转发通常离不开交换机。人们日常使用的计算机通常就是通过交换机接入网络的。令交换机功能包括：集线功能。提供大量可供线缆连接的端口达到部署星状拓扑网络的目的。中继功能。在转发帧时重新产生不失真的电信号桥接功能。在内置的端口上使用相同的转发和过滤逻辑。隔离冲突域功能。将部署好的局域网分为多个冲突域，而每个冲突域都有自己独立的带宽，以提高交换机整体宽带利用效率。令交换机需要实现的功能如下所述。（1）转发路径学习。根据收到数据帧中的源MAC地址建立该地址同交换机端口的映射，写入MAC地址表中。（2）数据转发。如果交换机根据数据帧中的目的MAC地址在建立好的MAC地址表中查询到了，就向对应端口进行转发。（3）数据泛洪。如果数据帧中的目的MAC地址不在MAC地址表中，则向所有端口转发，也就是泛洪。广播帧和组播帧向所有端口（不包括源端口）进行转发。（4）链路地址更新。MAC地址表会每隔一定时间（如300s）更新一次。

## 第 7 页

路由技术令路由功能由路由器来提供，具体包括：（1）异种网络互连，比如具有异种子网协议的网络互连：（2）子网协议转换，不同子网间包括局域网和广域网之间的协议转换：（3）数据路由，即将数据从一个网络依据路由规则转发到另一个网络：（4）速率适配，利用缓存和流控协议进行适配：（5）隔离网络，防止广播风暴，实现防火墙；（6）报文分片和重组，超过接口的MTU报文被分片，到达目的地之后的报文被重组：（7）备份、流量控制，如主备线路的切换和复杂流量控制等。令路由器工作在0引七层协议中的第3层，即网络层。其主要任务是接收来源于一个网络接口的数据包，通常根据此数据包的目地址决定待转发的下一个地址（即下一跳地址）。路由器中维持着数据转发所需的路由表，所有数据包的发送或转发都通过查找路由表来实现。这个路由表可以静态配置，也可以通过动态路由协议自动生成。0一般来说，路由协议可分为内部网关协议(IGP)和外部网关协议(EGP)两类。令网络建设工程可分为网络规划、网络设计和网络实施三个环节。传输介质0双绞线：将多根铜线按规则缠绕在一起，能鸲减少干扰；分为无屏蔽双绞线UTP和屏蔽双绞线，都是由一对铜线簇组成。也即我们常说的网线；双绞线的传输距离在100m以内。STP乙烯套层绝缘层卟解蔽双聚乙烯套层屏蔽层缘屏蔌双线令无屏蔽双绞线UTP：价格低，安装简单，但可靠性相对较低，分为CAT3（3类UTP，速率为CAT4（4类UTP,与3类差不多，无应用）、CAT5（5类UTP，速率为100Mbps，用于快速10Mbps)、以太网）、CAT5E（超5类UTP，速率为1000Mbps）、CAT6（6类UTP，用来替代CAT5E，速率也是1000Mbps)令屏蔽双绞线STP．比之UTP增加了一层屏蔽层，可以有效的提高可靠性，但对应的价格高，安装麻烦，一般用于对传输可靠性要求很高的场合。

## 第 8 页

传输介质令网线有如下两种安装标准：都是八根不同颜色的网线，按照不同的顺序排序，插入水晶头中，区分在第1236四根网线的位置不同琊首琊粽12345678T568A传输介质12345678T568B0光纤：由纤芯和包层组成，传输的光信号在纤芯中传输，然而从PC端出来的信号都是电信号，要经过光纤传输的话，就必须将电信号转换为光信号0多模光纤MMF：纤芯半径较大，因此可以同时传输多种不同的信号，光信号在光纤中以全反射的形式传输，采用发光二极管LED为光源，成本低，但是传输的效率和可靠性都较低，适合于短距离传输其传输距离与传输速率相关，速率为100Mbps时为2KM，速率为1佣0Mbps时为550m。紱人脲冲0单模光纤SMF．纤芯半径很小，一般只能传输一种信号，采用激光二极管LD作为光源，并且只支持激光信号的传播，同样是以全反射形式传播，只不过反射角很大，看起来像一条直线，成本高，但是传输距离远，可靠性高。传输距离可达5KM。输人脲冲出脉冲

## 第 9 页

传输介质0无线信道分为无线电波和红外光波中波无电超短波波地面微波卫星通信方式和交换方式近红外线红外中红外线光远红外线令通信方向：数据通信是指发送方发送数据到接收方，这个传输过程可以分类如下单工：只能由设备A发给设备B，即数据流只能单向流动。半双工：设备A和设备B可以互相通信，但是同一时刻数据流只能单向流动。全双工：设备A和设备B在任意时刻都能互相通信。设备A单向设备B单工， '' 设备A鋈方向，设备B半双工设备A双向设备B全双工

## 第 10 页

通信方式和交换方式同步方式令异步传输：发送方每发送一个字符，需要约定一个起始位和停止位插入到字符的起始和结尾处，这样当接收方接收到该字符时能够识别，但是这样会造成资源浪费，传输效率降低。令同步传输：以数据块为单位进行传输，当发送方要发送数据时，先发送一个同步帧，接收方收到后做好接收准备，开始接收数据块，结束后又会有结束帧确认，这样一次传输一个数据块，效率咼。令串行传输：只有一根数据线，数据只能lbit挨个排队传送，适合低速设备、远距离的传送，般用于广域网中。令并行传输：有多根数据线，可以同时传输多个bit数据，适合高速设备的传送，常用语计算机内部各硬件模块之间。通信方式和交换方式交换方式令电路交换：通信一方进行呼叫，另一方接收后，在二者之间会建立一个专用电路特占力面向连接、实时性高、链路利用率低，一般用于语音视频通信令报文交换：以报文为单位，存储转发模式，接收到数据后先存储，进行差错校验，没有错误则转发，有错误则丢弃，因此会有延时，但可性高，是面向无连接的令分组交换：以分组为单位，也是存储转发模式，因为分组的长度比报文小，所以时延小于报文交换，又可分为三种方式：一数据报是现在主流的交换方式，各个分组携带地址信息，自由的选择不同的路由路径传送到接收方，接收方接收到分组后再根据地址信息重新组装成原数据，是面向无连接的，但是不可靠的。一虚电路：发送方发送一个分组，接收方收到后二者之间就建立了一个虚拟的通信线路二者之间的分组数据交互都通过这条线路传送，在空闲的时候这条线路也可以传输其他数据，是面向连接的，可靠的。信元交换．异步传输模式ATM采用的交换方式，本质是按照虚电路方式进行转发，只不过信元是固定长度的分组共53B，其中5B为头部，48B为数据域，也是面向连接的，可靠的。

## 第 11 页

考试真题以下关于光纤的说法中，错误的是（）A.单模光纤的纤芯直径更细B.单模光纤采用LED作为光源C多模光纤比单模光纤的传输距离近D.多模光纤中光波在光导纤维中以多种模式传播 〖 答案 〗 B数据通信模型按照数据信息在传输链路上的传送方向，可以分为三类。下列选项中，这三类传输方式。A、单工通信：信号只能向一个方向传送B、半双工通信：信息的传递可以是双向的c、全双工通信：通信的双方可以同时发送和接收信息D、全单工通信：信号同时向两个方向传输答案：D（）不属于解析：根据数据信息在传输线上的传送方向，数据通信方式分为单工通信半双工通信和全双工通信3种。丨P地址表示0机器中存放的 | P地址是32位的二进制代码，每隔8位插入一个空格，可提高可读性，为了便于理解和设置，一般会采用点分十进制方法来表示：将32位二进制代码每8位二进制转换成十进制，就变成了4个十进制数而后在每个十进制数间隔中插入．，如下所示，最终为12811．3．31：100000000000101100000011000111111280因为每个十进制数都是由8个二进制数转换而来，因此每个十进制数的取值范围为0一255（掌握二进制转十进制的快速计算方法，牢记2的幂指数值，实现快速转换）。

## 第 12 页

丨P地址表示0分类 | P地址： | P地址分四段，每段八位，共32位二进制数组成。在逻辑上，这32位 | P地址分为网络号和主机号，亻衣据网络号位数的不同，可以将丨P地址分为以下几类：类别保留 | P地址表示点分十进制0，0，0，0127·255·255·255128．0．0．019L255，255，255192．0．0 ℃ 223·255．255·255224·0．0·0239．255．255庵255240·0 ℃ ·0255·255·25s·255最低最高最低最高最低最高最低最高最低最高000000000m00000000000000c00c1111111111111111111111111111111100000000佣000000000000000000c0010111111111111111111111111111111110000000000000000000000000c0011011111111111111111111111111111111000000c00000000c0000000000011101111111111111111111111111111111100000000000000000000000c00111111111111111111111111111111110无分类编址．即不按照ABc类规则，自动规定网络号，无分类编址格式为： | P地址/网络号，示例：128．168．0．11/20表示的 | P地址为128．168．0．11，其网络号占20位，因此主机号占32一20=12位，也可以划分子网。0特殊 | P地址公有地址通过它直接访问因特网。是全网唯一的《P地址。属于非注册地址，专门为组织机构内部使用，不能直接访问因特网，下表所示为私有地址范私有地址围：其他特殊地址如下表所示：全1Net-ID127169．210．0．0．0·10．25555．255．31．255．25S172．16．0．0·192．16&0．、192．1．255.25510172，16·17231192．1 ℃ ·192．1、255在本网络上的本主机在本网络上进行广256全1全1非全0或全1的数非全0或全1的数可以可以可以可以可以可以可以对net-ID上的所有主机进行广播用作本地软件环回瀏之用Windows主机DHCP服务器故障分配，

## 第 13 页

考试真题·把网络117．15．32．0/23划分为117．子网划分0子网划分：一般公司在申请网络时，会直接获得一个范围很大的网络，如一个B类地址，因为主机数之间相差的太大了，不利于分配，我们一般采用子网划分的方法来划分网络，即自定义网络号位数，就能自定义主机号位数，就能根据主机个数来划分出最适合的方案，不会造成资源的浪费令因此就有子网的概念，一般的》P地址按标准划分为ABc类后，可以进行再一步的划分，将主机号拿出几位作为子网号，就可以划分出多个子网，此时《P地址组成为：网络号+子网号+主机号令网络号和子网号都为1，主机号都为0，这样的地址为子网掩码。0要注意的是：子网号可以为全0和全1，主机号不能为全0或全1，因此，主机数需要一2，而子网数不用。令还可以聚合网络为超网，就是划分子网的逆过程，将网络号取出几位作为主机号，此时，这个网络内的主机数量就变多了，成为一个更大的网络。得到的子网是（）个，每个子网中可使用的主机地址是（）个·A.30·答案：cB.3115320/27，C.16CD3232D.34·解析：可知网络号从23变为27，说明拿出了4位作为子网号，可以划分出2 " 4=16个子网，此时，主机号是32一27=5位，共2 " 5一2=30个主机地址（主机地址不能为全0和全1）·分配给某公司网络的地址块是22017．192．0/20，该网络被划分为司网络的子网地址是·A．220．17．203．0·C．220．17．207．0。答案：c个C类子网，不属于该公D.32C.16B．220，17，205．0D．220．17．213．0·解析：共20位网络号，c类子网有24位网络号，因此可以从主机中取4位出来划分C类子网，共2 " 4=16个c类子网，不属于该公司网络子网，也即看前20位网络号是否相同，将选项一一转化为二进制即可。

## 第 14 页

| Pv60主要是为了解决 | pv4地址数不鸲用的情况而提出的设计方案，《pv6具有以下特性：0《Pv6地址长度为128位，地址空间增大了丆96倍；0灵活的 | P报文头部格式，使用一系列固定格式的扩展头部取代了 | Pv4中可变长度的选项字段。《Pv6中选项部分的出现方式也有所变化，使路由器可以简单撸过选项而不做任何处理，加快了报文处理速度；0《Pv6简化了报文头部格式，加快报文转发，提高了吞吐量，0提高安全性，身份认证和隐私权是《Pv6的关键特性；令支持更多的服务类型；0允许协议继续演变，增加新的功能，使之适应未来技术的发展。0《Pv4和 | Pv6的过渡期间，主要采用三种基本技术：（1）双协议栈：主机同时运行叩v4和丨Pv6两套协议栈，同时支持两套协议，一般来说 | Pv4和叩v6地址之间存在某种转换关系，如叩v6的低32位可以直接转换为 | Pv4地址，实现互相通信（2）隧道技术：这种机制用来在 | Pv4网络之上建立一条能够传输 | Pv6数据报的隧道，例如可以将丨Pv6数据报当做《Pv4数据报的数据部分加以封装，只需要加一个 | Pv4的首部，就能在《Pv4网络中传输 | Pv6报文。（3）翻译技术：利用一台专门的翻译设备（如转换网关），在纯 | Pv4和纯丨Pv6网络之间转换 | P报头的地址，同时根据协议不同对分组做相应的语义翻译，从而使纯 | Pv4和纯丨Pv6站点之间能够透明通信。网络规划与设计0三层模型将网络划分为核心层、汇聚层和接入层，每一层都有着特定的作用。0核心层提供不同区域之间的最佳路由和高速数据传送；令汇聚层将网络业务连接到接入层，并且实施与安全、流量、负载和路由相关的策略；0接入层为用户提供了在本地网段访问应用系统的能力，还要解决相邻用户之间的互访需要，接入层要负责一些用户信息（例如用户 | P地址、MAC地址和访问日志等）的收集工作和用户管理功能（包括认证和计费等）。lnternet汇聚交换机防火墙接入交换机接入交换机核心交换机汇聚交换机接入交换机接入交换机

## 第 15 页

网络规划与设计建筑物综合布线系统PDS：（1）工作区子系统：实现工作区终端设备到水平子系统的信息插座之间的互联。（2）水平布线子系统：实现信息插座和管理子系统之间的连接。（3）设备间子系统：实现中央主配线架与各种不同设备之间的连接。（4）垂直干线子系统：实现各楼层设备间子系统之间的互连。（5）管理子系统：连接各楼层水平布线子系统和垂直干缆线，负责连接控制其他子系统为连接其他子系统提供连接手段。（6）建筑群子系统：各个建筑物通信系统之间的互联。考试真题以下关于层次化局域网模型中核心层的叙述，正确的是A.为了保障安全性，对分组要进行有效性检查B．将分组从一个区域高速地转发到另一个区域c．由多台二三层交换机组成D．提供多条路径来缓解通信瓶颈答案：B结构化布线系统分为六个子系统，其中水平子系统（）。A由各种交叉连接设备以及集线器和交换机等设备组成管理了系作区子犟统水+忄子年没备回子图结构化布线示息图B连接了干线子系统和工作区子系统，C由终端设备到信息插座的整个区域组成D.实现各楼层设备间子系统之间的互连答案：B解析：水平子系统是指的，从楼层管理间到信息插口这一段，它连接了垂直干线子系统与工作区子系统。

## 第 16 页

廉价磁盘冗余阵列令RA《D即磁盘冗余阵列技术，将数据分散存储在不同磁盘中，可并行读取，可冗余存储，提高磁盘访问速度，保障数据安全性。0RA《D0将数据分散的存储在不同磁盘中，磁盘利用率100％，访问速度最快，但是没有提供冗余和错误修复技术；0RAIDI在成对的独立磁盘上产生互为备份的数据，增加存储可靠性，可以纠错，但磁盘利用率只有50％；RAID0A3Disk0Disk1廉价磁盘冗余阵列RAID1Disk0Disk10RA用2将数据条块化的分布于不同硬盘上，并使用海明码校验；0RA丨D3使用奇偶校验，并用单块磁盘存储奇偶校验信息（可靠性低于RA《D5）0RA用5在所有磁盘上交叉的存储数据及奇偶校验信息（所有校验信息存储总量为一个磁盘容量，但分布式存储在不同的磁盘上），读/写指针可同时操作；RAID5CIDisk0A2B2Disk1A3C2Disk2B3C3Disk3

## 第 17 页

廉价磁盘冗余阵列令RA《D0+1（是两个RA丨D0，若一个磁盘损坏，则当前RA丨D0无法工作，即有一半的磁盘无法工作）思令RA用1+0（是两个RA《DI，不允许同一组中的两个磁盘同时损坏）与RA《DI原理类似，磁盘利用率都只有50％，但安全性更高。RAID1+0剡00R ℃ 1RAID0+1RAID1R.AID1RAID0RAID004k00k1Disk205302Disk30、k0、k1网络存储技术直接附加存储(DAS)：是指将存储设备通过sc引接口直接连接到一台服务器上使用，其本身是硬件的堆叠，存储操作依赖于服务器，不带有任何存储操作系统。令存在问题：在传递距离、连接数量、传输速率等方面都受到限制。容量难以扩展升级；数据处理和传输能力降低；服务器异常会波及存储器。2．网络附加存储：通过网络接口与网络直接相连，由用户通过网络访问，有独立的存储系统。如下图所示。NAS存储设备类似于一个专用的文件服务器，去掉了通用服务器大多数计算功能，而仅仅提供文件系统功能。以数据为中心，将存储设备与服务器分离，其存储设备在功能上完全独立于网络中的主服务器。客户机与存储设备之间的数据访问不再需要文件服务器的干预，同时它允许客户机与存储设备之间进行直接的数据访问，所以不仅响应速度快，而且数据传输速率也很高。0NAS的性能特点是进行小文件级的共享存取；支持即插即用；可以很经济的解决存储容量不足的问题，但难以获得满意的性能。

## 第 18 页

网络存储技术NAS*处理器络接日服务器内存硬以接LITCP/IPß#å 地子系统服务服务器客户讥厴芻器FC交换扭NAS存储系统的结构磁盘阵叫磁盘阵列磁盘阵列磁芾庳SAN存储系统的结构3．存储区域网(SAN)：SAN是通过专用交换机将磁盘阵列与服务器连接起来的高速专用子网。它没有采用文件共享存取方式，而是采用块(block)级别存储。SAN是通过专用高速网将一个或多个网络存储设备和服务器连接起来的专用存储系统，其最大特点是将存储设备从传统的以太网中分离了出来，成为独立的存储区域网络SAN的系统结构。根据数据传输过程采用的协议，其技术划分为FCSAN（光纤通道）、 | PSAN()P网络）和田SAN（无线带宽）技术。其他考点0网络地址翻译NAT：公司内有很多电脑，在公司局域网内可以互联通信，但是要访问外部因特网时，只提供固定的少量p地址能够访问因特网，将公司所有电脑这个大的地址集合映射到能够访问因特网的少量丨P地址集合的过程就称为NAT。很明显，使用了NAT后，一个公司只有少量固定丨P地址可以上网，大大减少了 | P地址的使用量。令默认网关：一台主机可以有多个网关。默认网关的意思是一台主机如果找不到可用的网关，就把数据包发给默认指定的网关，由这个网关来处理数据包。现在主机使用的网关，一般指的是默认网关。默认网关的丨p地址必须与本机 | p地址在同一个网段内，即同网络号令虚拟局域网VLAN：是一组逻辑上的设备和用户，这些设备和用户并不受物理位置的限制，可以根据功能、部门及应用等因素将它们组织起来，相互之间的通信就好像它们在同一个网段中一样。令VLAN工作在0引参考模型的第2层和第3层，一个VLAN就是一 ^ 广播域，VLAN之间的通信是通过第3层的路由器来完成的。0与传统的局域网技术相比较，VLAN技术更加灵活，它具有以下优点：网络设备的移动、添加和修改的管理开销减少；可以控制广播活动；可提高网络的安全性。

## 第 19 页

其他考点令虚拟专用网VPN．是在公用网络上建立专用网络的技术。其之所以称为虚拟网，主要是因为整个VPN网络的任意两个节点之间的连接并没有传统专网所需的端到端的物理链路，而是架构在公用网络服务商所提供的网络平台，如《nternet、ATM（异步传输模式〉、FrameRelay（帧中继）等之上的逻辑网络，用户数据在逻辑链路中传输。令PPP安全认证介绍：ppp的NCP可以承载多种协议的三层数据包。PPP使用LCP控制多种链路的参数（建立、认证、压缩、回拨）令PPP的认证类型：pap认证是通过二次握手建立认证（明文不加密），chap挑战握手认证协议，通过三次握手建立认证（密文采用MD5加密）。PPP的双向验证，采用的是chap的主验证风格。PPP的加固验证，采用的是两种(pap,chap)验证同时使用0冲突域和广播域：路由器可以阻断广播域和冲突域，交换机只能阻断冲突域，因此一个路由器下可以划分多个广播域和多个冲突域；一个交换机下整体是一个广播域，但可以划分多个冲突域；而物理层设备集线器下整体作为一个冲突域和一个广播域。考试真题一个虚拟局域网是一个（A广播城答案：AB.冲突域c.组播域D.物理上隔离的区域解析：局域网是二层网络，无法隔离广播域，因此局域网整体是一个广播域。以下关于URL的说法中，错误的是A．使用www.abC.com和abC.com打开的是同一个页面B．在地址栏中输入www．abC.com默认使用http协议Cwww，abC.com中的 "www”是主机名D．www．abC.com中的 "abC.com”是域名试题分析：URL：协议：//域名：端口号/路径题中域名部分为：wwwabc.，其顶级域名为c。m，abcc。m为域名，“w为主机名。当URL地址中没有明确协议时，默认使用的http协议。abc.c。m一个域名，当使用abcc。m时解析到 | P地址时，可能解析出多个 | P地址，但不一定是网站服务器的《P地址（wwwabcc。m所对应的 | P地址）试题答案：A', '系统架构设计师', @today + INTERVAL 5 DAY, 20, 1, 6
FROM DUAL WHERE @archBc IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM learn_card c WHERE c.bootcamp_id = @archBc AND c.is_deleted = 0
      AND (c.title = '计算机网络' OR c.plan_date = @today + INTERVAL 5 DAY)
  );
SET @archDay = (SELECT id FROM learn_card WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '计算机网络' OR plan_date = @today + INTERVAL 5 DAY) LIMIT 1);
INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status)
SELECT c.id, '系统架构设计师·计算机网络', 1, 5, 14, 1 FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM paper p WHERE p.name = '系统架构设计师·计算机网络' AND p.is_deleted = 0);
SET @archPaper = (SELECT id FROM paper WHERE name = '系统架构设计师·计算机网络' AND is_deleted = 0 LIMIT 1);
UPDATE paper SET question_total = 14, status = 1, paper_cate_id = (SELECT id FROM paper_cate WHERE name = '系统架构设计师' AND is_deleted = 0 LIMIT 1)
WHERE id = @archPaper;
UPDATE learn_card SET paper_id = @archPaper WHERE id = @archDay;
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构05-01', '计算机网络的主要功能和性能指标有哪些？按分布范围通常分成哪几类？', '功能包括数据通信、资源共享、集中管理和分布式处理、负载均衡。性能指标有速率、带宽、吞吐量、时延、往返时间和利用率。按范围常分为局域网、城域网和广域网。', '', 0, '计算机网络', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构05-01' AND q.is_deleted = 0);
UPDATE question SET intro = '计算机网络的主要功能和性能指标有哪些？按分布范围通常分成哪几类？', answer = '功能包括数据通信、资源共享、集中管理和分布式处理、负载均衡。性能指标有速率、带宽、吞吐量、时延、往返时间和利用率。按范围常分为局域网、城域网和广域网。', question_type = 0,
       knowledge_point = '计算机网络', exam_subject = '系统架构设计师'
WHERE name = '架构05-01' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第1题', 1 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构05-01' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构05-02', 'OSI 七层从下到上是什么？物理层、数据链路层、网络层分别关心什么，对应哪些常见设备？', '物理、数据链路、网络、传输、会话、表示、应用。物理层负责比特传输；数据链路层把比特组成帧并做差错和流量控制；网络层负责路由和拥塞控制。物理层常见中继器、集线器，链路层常见网桥、交换机，网络层常见路由器。', '', 0, '计算机网络', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构05-02' AND q.is_deleted = 0);
UPDATE question SET intro = 'OSI 七层从下到上是什么？物理层、数据链路层、网络层分别关心什么，对应哪些常见设备？', answer = '物理、数据链路、网络、传输、会话、表示、应用。物理层负责比特传输；数据链路层把比特组成帧并做差错和流量控制；网络层负责路由和拥塞控制。物理层常见中继器、集线器，链路层常见网桥、交换机，网络层常见路由器。', question_type = 0,
       knowledge_point = '计算机网络', exam_subject = '系统架构设计师'
WHERE name = '架构05-02' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第2题', 2 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构05-02' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构05-03', 'TCP/IP 的网络层和传输层各有哪些主要协议？ARP、RARP、TCP、UDP 分别做什么？', '网络层核心是 IP，另外有 ICMP、ARP、RARP、IGMP。传输层有 TCP 和 UDP。ARP 把 IP 地址转成物理地址，RARP 方向相反。TCP 面向连接且可靠；UDP 无连接、开销小、速度较快。', '', 0, '计算机网络', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构05-03' AND q.is_deleted = 0);
UPDATE question SET intro = 'TCP/IP 的网络层和传输层各有哪些主要协议？ARP、RARP、TCP、UDP 分别做什么？', answer = '网络层核心是 IP，另外有 ICMP、ARP、RARP、IGMP。传输层有 TCP 和 UDP。ARP 把 IP 地址转成物理地址，RARP 方向相反。TCP 面向连接且可靠；UDP 无连接、开销小、速度较快。', question_type = 0,
       knowledge_point = '计算机网络', exam_subject = '系统架构设计师'
WHERE name = '架构05-03' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第3题', 3 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构05-03' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构05-04', '交换机有哪些主要功能？它如何学习转发路径，什么情况下会泛洪？', '交换机提供集线、中继、桥接，并能隔离冲突域。它根据源 MAC 学习端口映射，按目的 MAC 转发；表中没有目的地址时向除源端口外的端口泛洪。', '', 0, '计算机网络', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构05-04' AND q.is_deleted = 0);
UPDATE question SET intro = '交换机有哪些主要功能？它如何学习转发路径，什么情况下会泛洪？', answer = '交换机提供集线、中继、桥接，并能隔离冲突域。它根据源 MAC 学习端口映射，按目的 MAC 转发；表中没有目的地址时向除源端口外的端口泛洪。', question_type = 0,
       knowledge_point = '计算机网络', exam_subject = '系统架构设计师'
WHERE name = '架构05-04' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第4题', 4 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构05-04' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构05-05', '路由器工作在哪一层？它通常提供哪些路由功能？', '路由器工作在网络层。它互连不同网络、转换子网协议、按路由表转发，并能做速率适配、隔离广播、报文分片重组，以及备份和流量控制。', '', 0, '计算机网络', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构05-05' AND q.is_deleted = 0);
UPDATE question SET intro = '路由器工作在哪一层？它通常提供哪些路由功能？', answer = '路由器工作在网络层。它互连不同网络、转换子网协议、按路由表转发，并能做速率适配、隔离广播、报文分片重组，以及备份和流量控制。', question_type = 0,
       knowledge_point = '计算机网络', exam_subject = '系统架构设计师'
WHERE name = '架构05-05' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第5题', 5 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构05-05' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构05-06', '双绞线、多模光纤、单模光纤各适合什么距离？单模光纤用什么光源？', '双绞线一般不超过约 100 米。多模光纤适合较短距离，单模光纤适合更远距离。课件指出单模光纤使用激光二极管作为光源，不能说它使用 LED。', '', 0, '计算机网络', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构05-06' AND q.is_deleted = 0);
UPDATE question SET intro = '双绞线、多模光纤、单模光纤各适合什么距离？单模光纤用什么光源？', answer = '双绞线一般不超过约 100 米。多模光纤适合较短距离，单模光纤适合更远距离。课件指出单模光纤使用激光二极管作为光源，不能说它使用 LED。', question_type = 0,
       knowledge_point = '计算机网络', exam_subject = '系统架构设计师'
WHERE name = '架构05-06' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第6题', 6 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构05-06' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构05-07', '单工、半双工、全双工有何区别？电路交换、报文交换、分组交换各有什么特点？', '单工只能单向；半双工可以双向但不能同时；全双工可以同时双向。电路交换先建立专用通路；报文交换以整个报文存储转发；分组交换把数据拆成较短分组再转发，时延通常小于报文交换。', '', 0, '计算机网络', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构05-07' AND q.is_deleted = 0);
UPDATE question SET intro = '单工、半双工、全双工有何区别？电路交换、报文交换、分组交换各有什么特点？', answer = '单工只能单向；半双工可以双向但不能同时；全双工可以同时双向。电路交换先建立专用通路；报文交换以整个报文存储转发；分组交换把数据拆成较短分组再转发，时延通常小于报文交换。', question_type = 0,
       knowledge_point = '计算机网络', exam_subject = '系统架构设计师'
WHERE name = '架构05-07' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第7题', 7 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构05-07' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构05-08', 'IPv4 地址如何用点分十进制表示？A、B、C 类以及私有地址范围是什么？哪些特殊地址用于回环、广播或 DHCP 失败？', '32 位地址每 8 位转成一个 0 到 255 的十进制数。课件把 A、B、C 类按网络号位数区分，并给出私有地址 10/8、172.16/12、192.168/16。127 用于本地回环；主机号全 1 用于本网广播；169.254 常见于 DHCP 失败后的临时地址。', '', 0, '计算机网络', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构05-08' AND q.is_deleted = 0);
UPDATE question SET intro = 'IPv4 地址如何用点分十进制表示？A、B、C 类以及私有地址范围是什么？哪些特殊地址用于回环、广播或 DHCP 失败？', answer = '32 位地址每 8 位转成一个 0 到 255 的十进制数。课件把 A、B、C 类按网络号位数区分，并给出私有地址 10/8、172.16/12、192.168/16。127 用于本地回环；主机号全 1 用于本网广播；169.254 常见于 DHCP 失败后的临时地址。', question_type = 0,
       knowledge_point = '计算机网络', exam_subject = '系统架构设计师'
WHERE name = '架构05-08' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第8题', 8 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构05-08' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构05-09', '子网划分时，主机号为什么不能全 0 或全 1？把 /23 划成 /27 能得到多少个子网、每个子网多少可用主机？', '主机号全 0 表示网络本身，全 1 表示广播，所以可用主机数要减 2。网络号从 23 位增到 27 位，拿出 4 位作子网，得到 16 个子网；主机位剩 5 位，可用主机是 30 个。', '', 0, '计算机网络', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构05-09' AND q.is_deleted = 0);
UPDATE question SET intro = '子网划分时，主机号为什么不能全 0 或全 1？把 /23 划成 /27 能得到多少个子网、每个子网多少可用主机？', answer = '主机号全 0 表示网络本身，全 1 表示广播，所以可用主机数要减 2。网络号从 23 位增到 27 位，拿出 4 位作子网，得到 16 个子网；主机位剩 5 位，可用主机是 30 个。', question_type = 0,
       knowledge_point = '计算机网络', exam_subject = '系统架构设计师'
WHERE name = '架构05-09' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第9题', 9 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构05-09' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构05-10', 'IPv6 有哪些特点？从 IPv4 过渡到 IPv6 常用哪三种技术？', 'IPv6 地址为 128 位，头部更简洁，并增强安全和对更多服务的支持。过渡常用双协议栈、隧道技术和翻译技术。', '', 0, '计算机网络', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构05-10' AND q.is_deleted = 0);
UPDATE question SET intro = 'IPv6 有哪些特点？从 IPv4 过渡到 IPv6 常用哪三种技术？', answer = 'IPv6 地址为 128 位，头部更简洁，并增强安全和对更多服务的支持。过渡常用双协议栈、隧道技术和翻译技术。', question_type = 0,
       knowledge_point = '计算机网络', exam_subject = '系统架构设计师'
WHERE name = '架构05-10' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第10题', 10 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构05-10' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构05-11', '三层网络模型中，核心层、汇聚层、接入层分别做什么？水平布线子系统连接什么？', '核心层负责区域之间的高速转发和最佳路由；汇聚层连接接入层并实施安全、流量和路由策略；接入层让用户接入本地网段并收集用户信息。水平子系统连接信息插座和管理子系统。', '', 0, '计算机网络', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构05-11' AND q.is_deleted = 0);
UPDATE question SET intro = '三层网络模型中，核心层、汇聚层、接入层分别做什么？水平布线子系统连接什么？', answer = '核心层负责区域之间的高速转发和最佳路由；汇聚层连接接入层并实施安全、流量和路由策略；接入层让用户接入本地网段并收集用户信息。水平子系统连接信息插座和管理子系统。', question_type = 0,
       knowledge_point = '计算机网络', exam_subject = '系统架构设计师'
WHERE name = '架构05-11' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第11题', 11 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构05-11' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构05-12', 'RAID 0、1、3、5 的基本思路是什么？DAS、NAS、SAN 分别怎样使用存储？', 'RAID 0 把数据分散到多块盘，速度快但没有冗余；RAID 1 做镜像，可靠性高但利用率约一半；RAID 3 用单独一块盘保存奇偶校验；RAID 5 把数据和校验分散到各盘。', '', 0, '计算机网络', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构05-12' AND q.is_deleted = 0);
UPDATE question SET intro = 'RAID 0、1、3、5 的基本思路是什么？DAS、NAS、SAN 分别怎样使用存储？', answer = 'RAID 0 把数据分散到多块盘，速度快但没有冗余；RAID 1 做镜像，可靠性高但利用率约一半；RAID 3 用单独一块盘保存奇偶校验；RAID 5 把数据和校验分散到各盘。', question_type = 0,
       knowledge_point = '计算机网络', exam_subject = '系统架构设计师'
WHERE name = '架构05-12' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第12题', 12 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构05-12' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构05-13', 'NAT、默认网关、VLAN、VPN、PPP 认证分别解决什么问题？', 'NAT 把内部大量地址映射到少量公网地址。默认网关处理本机找不到其他出口的数据包，且须与本机同网段。VLAN 按逻辑组成广播域，不受物理位置限制。VPN 在公用网络上建立专用逻辑通道。PPP 的 PAP 用明文二次握手，CHAP 用加密的三次握手。', '', 0, '计算机网络', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构05-13' AND q.is_deleted = 0);
UPDATE question SET intro = 'NAT、默认网关、VLAN、VPN、PPP 认证分别解决什么问题？', answer = 'NAT 把内部大量地址映射到少量公网地址。默认网关处理本机找不到其他出口的数据包，且须与本机同网段。VLAN 按逻辑组成广播域，不受物理位置限制。VPN 在公用网络上建立专用逻辑通道。PPP 的 PAP 用明文二次握手，CHAP 用加密的三次握手。', question_type = 0,
       knowledge_point = '计算机网络', exam_subject = '系统架构设计师'
WHERE name = '架构05-13' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第13题', 13 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构05-13' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构05-14', '集线器、交换机、路由器分别能隔离冲突域和广播域到什么程度？一个 VLAN 对应什么域？', '集线器下通常仍是一个冲突域和一个广播域；交换机隔离冲突域，但不隔离广播域；路由器两者都能隔离。一个 VLAN 就是一个广播域，VLAN 之间的通信要经过三层设备。', '', 0, '计算机网络', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构05-14' AND q.is_deleted = 0);
UPDATE question SET intro = '集线器、交换机、路由器分别能隔离冲突域和广播域到什么程度？一个 VLAN 对应什么域？', answer = '集线器下通常仍是一个冲突域和一个广播域；交换机隔离冲突域，但不隔离广播域；路由器两者都能隔离。一个 VLAN 就是一个广播域，VLAN 之间的通信要经过三层设备。', question_type = 0,
       knowledge_point = '计算机网络', exam_subject = '系统架构设计师'
WHERE name = '架构05-14' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第14题', 14 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构05-14' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'OSI 模型里，路由选择主要发生在哪一层？', '网络层。它在源节点和目的节点之间选择路径并传送分组。', '系统架构设计师', 1 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'OSI 模型里，路由选择主要发生在哪一层？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '网络层。它在源节点和目的节点之间选择路径并传送分组。', exam_subject = '系统架构设计师', order_num = 1, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'OSI 模型里，路由选择主要发生在哪一层？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'ARP 协议做什么？', '把 IP 地址解析成对应的物理地址。', '系统架构设计师', 2 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'ARP 协议做什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '把 IP 地址解析成对应的物理地址。', exam_subject = '系统架构设计师', order_num = 2, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'ARP 协议做什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'TCP 和 UDP 在连接与可靠性上有何不同？', 'TCP 面向连接并且可靠；UDP 无连接，可靠性较低但开销更小。', '系统架构设计师', 3 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'TCP 和 UDP 在连接与可靠性上有何不同？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = 'TCP 面向连接并且可靠；UDP 无连接，可靠性较低但开销更小。', exam_subject = '系统架构设计师', order_num = 3, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'TCP 和 UDP 在连接与可靠性上有何不同？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '交换机在 MAC 地址表中找不到目的地址时会怎样？', '向除源端口以外的端口泛洪该帧。', '系统架构设计师', 4 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '交换机在 MAC 地址表中找不到目的地址时会怎样？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '向除源端口以外的端口泛洪该帧。', exam_subject = '系统架构设计师', order_num = 4, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '交换机在 MAC 地址表中找不到目的地址时会怎样？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '单模光纤使用什么光源？', '激光二极管。它适合更远距离传输。', '系统架构设计师', 5 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '单模光纤使用什么光源？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '激光二极管。它适合更远距离传输。', exam_subject = '系统架构设计师', order_num = 5, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '单模光纤使用什么光源？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '半双工通信是什么意思？', '双方都能发送和接收，但同一时刻只能有一个方向在传输。', '系统架构设计师', 6 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '半双工通信是什么意思？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '双方都能发送和接收，但同一时刻只能有一个方向在传输。', exam_subject = '系统架构设计师', order_num = 6, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '半双工通信是什么意思？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '分组交换相对报文交换为什么时延通常更小？', '分组比整份报文短，存储转发和重传的代价更小。', '系统架构设计师', 7 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '分组交换相对报文交换为什么时延通常更小？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '分组比整份报文短，存储转发和重传的代价更小。', exam_subject = '系统架构设计师', order_num = 7, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '分组交换相对报文交换为什么时延通常更小？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '子网中的可用主机为什么不能包含主机号全 0 和全 1？', '全 0 表示该网络本身，全 1 表示该网络的广播地址。', '系统架构设计师', 8 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '子网中的可用主机为什么不能包含主机号全 0 和全 1？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '全 0 表示该网络本身，全 1 表示该网络的广播地址。', exam_subject = '系统架构设计师', order_num = 8, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '子网中的可用主机为什么不能包含主机号全 0 和全 1？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'IPv6 过渡常用哪三种技术？', '双协议栈、隧道技术和翻译技术。', '系统架构设计师', 9 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'IPv6 过渡常用哪三种技术？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '双协议栈、隧道技术和翻译技术。', exam_subject = '系统架构设计师', order_num = 9, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'IPv6 过渡常用哪三种技术？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '三层模型中，核心层的主要职责是什么？', '在不同区域之间提供最佳路由和高速数据传送。', '系统架构设计师', 10 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '三层模型中，核心层的主要职责是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '在不同区域之间提供最佳路由和高速数据传送。', exam_subject = '系统架构设计师', order_num = 10, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '三层模型中，核心层的主要职责是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'RAID 5 的校验信息放在哪里？', '数据和奇偶校验信息交叉分布在阵列的各个磁盘上。', '系统架构设计师', 11 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'RAID 5 的校验信息放在哪里？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '数据和奇偶校验信息交叉分布在阵列的各个磁盘上。', exam_subject = '系统架构设计师', order_num = 11, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'RAID 5 的校验信息放在哪里？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '交换机和路由器对广播域的作用有何不同？', '交换机通常不隔离广播域；路由器可以隔离广播域。', '系统架构设计师', 12 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '交换机和路由器对广播域的作用有何不同？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '交换机通常不隔离广播域；路由器可以隔离广播域。', exam_subject = '系统架构设计师', order_num = 12, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '交换机和路由器对广播域的作用有何不同？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '一个 VLAN 对应什么域？', '一个广播域。不同 VLAN 之间通信需要经过三层设备。', '系统架构设计师', 13 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '一个 VLAN 对应什么域？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '一个广播域。不同 VLAN 之间通信需要经过三层设备。', exam_subject = '系统架构设计师', order_num = 13, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '一个 VLAN 对应什么域？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'NAT 的直接作用是什么？', '把内部大量地址映射到少量可访问外网的地址，减少公网地址占用。', '系统架构设计师', 14 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'NAT 的直接作用是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '把内部大量地址映射到少量可访问外网的地址，减少公网地址占用。', exam_subject = '系统架构设计师', order_num = 14, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'NAT 的直接作用是什么？' AND is_deleted = 0;

-- 06 其他计算机系统基础知识
UPDATE learn_card SET title = '其他计算机系统基础知识', summary = '其他计算机系统基础知识', content = '## 第 1 页

其他计算机系统基础知识历年真题考情：本章节应该几乎不考，仅作了解第二版更新：主要对应2．6一2．8三个小节，这块内容几乎不考，可以做个简单了解，如果说考的话，概率比较大的是系统工程内容。计算机语言计算机语言多媒体系统工程计算机语言是指用于人与计算机之间交流的一种语言，是人与计算机之间传递信息的媒介。计算机语言主要由一套指令组成，而这种指令一般包括表达式、流程控制和集合三大部分内容。表达式又包含变量、吊更、字面量和运算符流程控制有分支、循环、函数和异常集合包括字符串、数组、散列表等数据结构。计算机语言的分类1．机器语言最早使用，第一代计算机语言，计算机自身语言，二进制代码串。机器语言指令必须包括：操作码、操作数的地址、操作结果的存储地址、下条指令的地址。常见的指令格式三地址指令（2个操作数+1个结果地址）、二地址指令（1操作数+1操作数和结果地址）、单地址指令（1操作数+固定寄存器存放）、零地址指令（堆栈顶指示操作数和结果地址）、可变地址数指令（0一6个）。

## 第 2 页

计算机语言2汇编语言：用一些简洁的英文字母、符号串来替代一个特定指令的二进制串。第二代，仍然是面向机器的语言。通过汇编程序将汇编语言翻译成机器语言。汇编语言3种语句：扌匕 ^ （汇编后直接产生机器代码）、伪指令（指示汇编源程序时完成的操作，汇编后不产生机器代码）、宏指令（多次重复使用的程序段，宏的引用）。指令语句和伪指令语句格式：名字（标号，第一个字节单元地址）、操作符、操作数、注释。3．高级语言一类语言统称，符合人类习惯，如c、C++、Java\\ VB、C#xpython等。4．建模语言：主导地位是面向对象的建模技术，主要使用UML作为建模语言。5．形式化语言：形式化方法是把概念、判断、推理转化成特定的形式符号后，对形式符号表达系统进行研究的方法，是用具有精确语义的形式语言书写的程序功能描述，它是设计和编制程序的出发点，也是验证程序是否正确的亻衣据。形式化方法的开发过程：可行性分析、需求分析、体系结构设计、详细设计、编码、测试发布。多媒体媒体是承载信息的载体，即信息的表现形式（或者传播形式），如文字、声音、图像、动画和视频等。按照《TU-T建议的定义，媒体可分为感觉媒体、表示媒体、显示媒体、存储媒体和传输媒体（1）感觉媒体，指的是用户接触信息的感觉形式，如视觉、听觉和触觉等。（2）表示媒体，指的是信息的表示形式，如图像、声音、视频等。（3）表现媒体，也称为显示媒体，指表现和获取信息的物理设备如键盘、鼠标、扫描仪、话筒和摄像机等为输入媒体，显示器、打印机和音箱等为输出媒体。（4）存储媒体，指用于存储表示媒体的物理介质，如硬盘、软盘、磁盘、光盘、ROM及RAM等。（5）传输媒体，指传输表示媒体的物理介质，如电缆、光缆和电磁波等。多媒体有4个重要的特征。（1）多维化。多维化是指媒体的多样化。它提供了多维化信息空间下的交互能力和获得多维化信息空间的方法，如输入、输出、传输、存储和处理的手段与方法等。（2）集成性。集成性不仅指多媒体设备集成，而且指多媒体信息集成或表现集成。（3）交互性。交互性是人们获取和使用信息时变被动为主动的最重要的标志。交互性可向用户提供更有效地控制和使用信息的手段，可增加人们对信息的注意和理解。（4）实时性。实时性是指多媒体技术中涉及的一些媒体。例如，音频和视频信息具有很强的时间特性，会随着时间的变化而变化。

## 第 3 页

多媒体多媒体系统的基本组成多媒体硬件多媒体系统多媒体软件多媒体系统的关键技术多媒体计算机(MPC、图形工作站等）多媒体板卡（显示卡、音频卡、视频卡等）多媒体外部设备（触摸屏、扫描仪、摄像头等）多媒体驱动程序多媒体系统软件多媒体操作系统多媒体素材制作工具多媒体支持软件多媒体著作工具多媒体编程语言多媒体应用软件视音频技术：视频技术包括视频数字化和视频编码技术两个方面。音频技术包括音频数字化、语音处理、语音合成及语音识别4个方面。2通信技术是多媒体系统中的一项关键技术，是指将信息从一个地点传送到另一个地点所采取的方法和措施。通信技术通常包括了数据传输信道技术和数据传输技术。3数据压缩技术。数据压缩算法分为下面三类：多媒体（1）即时压缩和非即时压缩。即时/非即时压缩的区别在于信息在传输过程中被压缩还是信息压缩后再传输。即时压缩一般应用在影像、声音数据的传送中。即时压缩常用到专门的硬件设备，如压缩卡等。这些数据常常是时采集、（2）数据压缩和文件压缩。数据压缩是专指一些具有时间性的数据即时处理或传输的。而文件压缩是指对将要保存在磁盘等物理介质的数据进行压缩（3）无损压缩与有损压缩。无损压缩是利用数据的统计元余进行压缩，通常无损压缩的压缩比比较低。而有损压缩是利用了人类对视觉、听觉对图像、声音中的某些频率成分不敏感的特性，允许压缩的过程中损失一定的信息。压缩编码格式：联合图像专家小组标准(JPEG)、动态图像视频编码标准(MPEG)、视频编解码器标准().26L）4虚拟现实(VR)/增强现实(AR)技术VR是一种可以创建和体验虚拟世界的计算机仿真系统，它利用计算机生成一种模拟环境，使用户沉浸到该环境中，让人有种身临其境的感觉。VR采用计算机技术生成一个逼真的视觉、听觉、触觉、味觉及嗅觉的感知系统，用户可以用人的自然技能与这个生成的虚拟实体进行交互操作，其概念包含3层含义。虚拟实体是用计算机生成的一个逼真的实体用户可以通过人的自然技能（头部转动、眼动、手势或其他身体动作）与该环境交互。要借助一些三维传感设备来完成交互动作，常用的有头盔立体显示器、数据于套、数据服装和三维鼠标等。

## 第 4 页

多媒体增强现实技术是指把原本在现实世界的一定时间和空间范围内很难体验到的实体信息（视觉信息、声音、味道和触觉等），通过模拟仿真后，再叠加到现实世界中被人类感官所感知，从而达到超越现实的感官体验。包括下面技术：（1）计算机图形图像技术。增强现实的用户可以戴上透明的护目镜，透过它看到整个世界，连同计算机生成而投射到这一世界表面的图像，从而使物理世界的景象超出用户的日常经验之外。这种增强的信息可以是在真实环境中与之共存的虚拟物体，也可以是实际存在的物体的非几何信息。（2）空间定位技术。为了改善效果，增强现实所投射的图像必须在空间定位上与用户相关。当用户转动或移动头部时，视野变动，计算机产生的增强信息随之做相应的变化。（3）人文智能。该技术以将处理设备和人的身心能力结合起来为特点，井非仿真人的智能，而是试图发挥传感器、可穿戴计算等技术的优势，使人们能够捕获自己的日常经历、记忆及所见所闻，并与他人进行更有效的交/JIL0VR/AR技术主要分为桌面式、分布式、沉浸式和增强式名称桌面式VR分布式VR沉浸式VR增强式VR(AR)系统工程定义利用计算机形成三维交互场景，通过鼠标、力易实现、应用广泛、成本较低，但因会矩球等输入设备交互，由屏幕呈现出虚拟环境将VR与网络技术相融合，在同一VR环境下，多用户之间可以相互共享任何信息借助各类型输入设备与输出设备，给予用户一个可完全沉浸，全身心参与的环境将虚拟现实模拟仿真的世界与现实世界叠加到体验更完美，但对混合技术要求更高，一起，用户无须脱离真实世界即可提高感知特点受到环境干扰而缺乏体验感忽略地域限制因素，共享度高，同时研发成本极高，适合专业领域良好的实时交互性和体验感，但对硬件配置、混合技术要求较高，开发成本高开发成本高，起步晚令系统工程是利用计算机作为工具，对系统的结构、元素、信息和反馈等进行分析，以达到最优规划、最优设计、最优管理和最优控制的目的令系统之系统(sos)适用于其系统元素本身也是系统的情况。令系统工程方法是一种现代的科学决策方法，也是一门基本的决策技术。它针对主要问题、主要情况和全过程，运用有效工具进行全面的分析和处理。包括：1．霍尔的三维结构。集中体现了系统工程方法的系统化、综合化、最优化、程序化和标准化等特占是系统工程方法论的重要基础内容。令霍尔三维结构是将系统工程整个活动过程分为前后紧密衔接的7个阶段和7个步骤，同时还考虑了为完成这些阶段和步骤所需要的各种专业知识和技能。这样，就形成了由时间维、逻辑维和知识维组成的三维空间结构令其中，时间维表示系统工程活动从开始到结束按时间顺序排列的全过程，分为规划、拟订方案、研制、生产、安装、运行、更新7个时间阶段。令逻辑维是指时间维的每个阶段内所要进行的工作内容和应该遵循的思维程序包括明确问题、确定目标、系统综合、系统分析、优化、决策、实施7个逻辑步骤。0知识维需要运用包括工程、医学、建筑、商业、法律、管理、社会科学、艺术等各种知识和技能

## 第 5 页

系统工程2．切克兰德方法。社会经济系统中的问题往往很难和工程技术系统中的问题一样，事先将需求确定清楚，难以按价值系统的评价准则设计出符合这种需求的最优系统方案。切克兰德方法论的核心不是“最优化”而是“比较”与“探寻”从模型和现状的比较中来学习改善现状的途径切克兰德方法将工作过程分为7个步骤(I)认识问题。收集与问题有关的信息，表达问题现状，寻找构成和影响因素及其关系，以便明确系统问题结构、现存过程及其相互之间的不适应之处，确定有关的行为主体和利益主体。（2）根底定义。初步弄清、改善与现状有关的各种因素及其相互关系。根底定义的目的是弄清系统问题的关键要素以及关联因素，为系统的发展及其研究确立各种基本的看法，并尽可能选择出最合适的基本观点。（3）建立概念模型。在不能建立精确数学模型的情况下，用结构模型或语言模型来描述系统的现状。概念模型来自于根底定义，是通过系统化语言对问题抽象描述的结果，其结构及要素必须符合根底定义的思想，并能实现其要求。（4）比较及探寻。将现实问题和概念模型进行对比，找出符合决策者意图且可行的方案或途径。有时通过比较，需要对根底定义的结果进行适当修正。（5）选择。针对比较的结果，考虑有关人员的态度及其他社会、行为等因素，选出现实可行的改善方案。（6）设计与实施。通过详尽和有针对性的设计，形成具有可操作性的方案，并使得有关人员乐于接受和愿意为方案的实现竭尽全力。（7）评估与反馈。根据在实施过程中获得的新认识，修正问题描述、根底定义及概念模型等。系统工程3．并行工程方法。是对产品及其相关过程（包括制造过程和支持过程）进行并行、集成化处理的系统方法和综合技术。它要求产品开发人员从设计开始就考虑产品生命周期的全过程，不仅考虑产品的各项性能，如质量、成本和用户要求，还应考虑与产品有关的各工艺过程的质量及服务的质量。0并行工程的目标是提高质量、降低成本、缩短产品开发周期和产品上市时间并行工程强调以下3占（1）在产品的设计开发期间，将概念设计、结构设计、工艺设计、最终需求等结合起来，保证以最快的速度按要求的质量完成。（2）各项工作由与此相关的项目小组完成。进程中小组成员各自安排自身的工作，定期反馈信息，并对出现的问题协调解决。（3）依据适当的信息系统工具，反馈与协调整个项目的进行。利用现代引M技术与开发期间，辅助项目进程的并行化。但可以随时或在产品的研制

## 第 6 页

系统工程4．综合集成法。钱学森等首次把处理开放的复杂巨系统（子系统数量巨大、种类多关联复杂、开放）的方法命名为从定性到定量的综合集成法。综合集成是从整体上考虑并解决问题的方法论。是现代科学条件下认识方法论上的一次飞跃令开放的复杂巨系统的一般基本原则与一般系统论的原则相一致：一是整体论原则；二是相互联系的原则；三是有序性原则；四是动态原则。0开放的复杂巨系统主要性质：开放性、复杂性、进化与涌现性、层次性、巨量性令综合集成方法的主要特点有：（1）定性研究与定量研究有机结合，贯穿全过程。（2）科学理论与经验知识结合，把人们对客观事物的知识综合集成解决问题。（3）应用系统思想把多种学科结合起来进行综合研究。（4）根据复杂巨系统的层次结构，把宏观研究与微观研究统一起来。（5）必须有大型计算机系统支持，不仅有管理信息系统、决策支持系统等功能，而且还要有综合集成的功能。5WSR（物理一事理一人理）系统方法。WSR是物理、事理和人理三者如何巧妙配置、有效利用以解决问题的一种系统方法论。懂物理、明事理、通人理”就是WSR方法论的实践准则，0WSR方法论一般工作过程可理解为这样的7步：理解意图、制定目标、调查分析、构造策略、选择方案、协调关系和实现构想。系统工程0系统工程生命周期7阶段（1）探索性研究阶段：目的是识别利益攸关者的需求，探索创意和技术。（2）概念阶段：目的是细化利益攸关者的需求，探索可行概念，提出有望实现的解决方案（3）开发阶段：目的是细化系统需求，创建解决方案的描述，构建系统，验证并确认系统。（4）生产阶段．目的是生产系统并进行检验和验证。（5）使用阶段：目的是运行系统以满足用户需求。（6）保障阶段：目的是提供持续的系统能力。（7）退役阶段目的是存储、归档或退出系统。0生命周期方法（1）计划驱动方法特征在于整个过程始终遵守规定流程的系统化方法。特别关注文档的完整性、需求的可追溯性以及每种表示的事后验证。（2）渐进迭代式开发：允许为项目提供一个初始能力，随之提供连续交付以达到期望的系统。目标在于快速产生价值并提供快速响应能力。适合需求不清晰，较小的，不太复杂的系统。（3）精益开发精益思想是一种整体性的范式，聚焦于向客户交付最大价值并使浪费活动最小化是一个动态的、知识驱动的、以客户为中心的过程，通过这一过程使特定企业的所有人员以创造价值为目标不断地消除浪费。（4）敏捷开发敏捷的关键目标在于灵活性，当风险可接受时允许从序列中排除选定的事件。适用于系统工程的敏捷原则如下：

## 第 7 页

系统工程最高的优先级是通过尽早地和持续地交付有价值的软件来满足客户。欢迎需求变更，即使是在项目开发后期。敏捷流程利用需求变更帮助客户获得竞争优势。不断交付可用的软件，周期从几周到几个月不等，且越短越好。在项目中业务人员与开发人员每天在一起工作，业务人员始终参与到开发工作中。在开发团队内部和团队之间，传递信息最有效的方法是面对面交谈。工作软件是进展的主要度量。对技术的精益求精以及对设计的不断完善将提升敏捷性。简单性（尽最大可能减少不必要的工作的艺术）是精髓。最佳的架构、需求和设计出自于自组织的团队。团队要定期反省如何能够做到更加高效，并相应地调整团队的行为。令基于模型的系统工程(MBSE)疋建模方法的形式化应用，以使建模方法支持系统需求、分析、设计、验证和确认等活动这些活动从概念性设计阶段开始，持续贯穿到设计开发以及后来的所有生命周期阶段。令系统工程过程的三个阶段分别产生三种图形疒需求分析阶段，产生需求图、用例图及包图，在功能分析与分配阶段，产生顺序图、活动图及状态机图．在设计综合阶段，产生模块定义图、内部块图及参数图等。令MBSE的三大支柱分别是建模语言(SysML)、建模工具（支持系统建模语言画图的计算机和网络环境）和建模思路（如何利用建模语言的图形来建模）。考试真题系统工程利用计算机作为工具，对系统的结构、元素、（18）和反馈等进行分析，以达到最优（19）、最优设计、最优管理和最优控制的目的。霍尔().DHa凵）于1969年提出了系统方法的三维结构体系，通常称为霍尔三维结构，这是系统工程方法论的基础。霍尔三维结构以时间维、（20）维、知识维组成的立体结构概括性地表示出系统工程的各阶段、各步骤以及所涉及的知识范围。其中时间维是系统的工作进程，对于一个具体的工程项目，可以分为7个阶段，在（21）阶段会做出研制方案及生产计划。（18）（19）（20）（21）答案．A.知识A战略A.空间A.规划（18）D，（19）B，B.需求B规划B.结构B.拟定（20）D，c文档C.实现C.组织c研制（21）CD.信息D处理D逻辑D.生产',
       category = '系统架构设计师', plan_date = @today + INTERVAL 6 DAY, status = 1, article_id = NULL
WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '架构学习卡片 06' OR title = '其他计算机系统基础知识' OR plan_date = @today + INTERVAL 6 DAY);
INSERT INTO learn_card (bootcamp_id, title, summary, content, category, plan_date, est_minutes, status, order_num)
SELECT @archBc, '其他计算机系统基础知识', '其他计算机系统基础知识', '## 第 1 页

其他计算机系统基础知识历年真题考情：本章节应该几乎不考，仅作了解第二版更新：主要对应2．6一2．8三个小节，这块内容几乎不考，可以做个简单了解，如果说考的话，概率比较大的是系统工程内容。计算机语言计算机语言多媒体系统工程计算机语言是指用于人与计算机之间交流的一种语言，是人与计算机之间传递信息的媒介。计算机语言主要由一套指令组成，而这种指令一般包括表达式、流程控制和集合三大部分内容。表达式又包含变量、吊更、字面量和运算符流程控制有分支、循环、函数和异常集合包括字符串、数组、散列表等数据结构。计算机语言的分类1．机器语言最早使用，第一代计算机语言，计算机自身语言，二进制代码串。机器语言指令必须包括：操作码、操作数的地址、操作结果的存储地址、下条指令的地址。常见的指令格式三地址指令（2个操作数+1个结果地址）、二地址指令（1操作数+1操作数和结果地址）、单地址指令（1操作数+固定寄存器存放）、零地址指令（堆栈顶指示操作数和结果地址）、可变地址数指令（0一6个）。

## 第 2 页

计算机语言2汇编语言：用一些简洁的英文字母、符号串来替代一个特定指令的二进制串。第二代，仍然是面向机器的语言。通过汇编程序将汇编语言翻译成机器语言。汇编语言3种语句：扌匕 ^ （汇编后直接产生机器代码）、伪指令（指示汇编源程序时完成的操作，汇编后不产生机器代码）、宏指令（多次重复使用的程序段，宏的引用）。指令语句和伪指令语句格式：名字（标号，第一个字节单元地址）、操作符、操作数、注释。3．高级语言一类语言统称，符合人类习惯，如c、C++、Java\\ VB、C#xpython等。4．建模语言：主导地位是面向对象的建模技术，主要使用UML作为建模语言。5．形式化语言：形式化方法是把概念、判断、推理转化成特定的形式符号后，对形式符号表达系统进行研究的方法，是用具有精确语义的形式语言书写的程序功能描述，它是设计和编制程序的出发点，也是验证程序是否正确的亻衣据。形式化方法的开发过程：可行性分析、需求分析、体系结构设计、详细设计、编码、测试发布。多媒体媒体是承载信息的载体，即信息的表现形式（或者传播形式），如文字、声音、图像、动画和视频等。按照《TU-T建议的定义，媒体可分为感觉媒体、表示媒体、显示媒体、存储媒体和传输媒体（1）感觉媒体，指的是用户接触信息的感觉形式，如视觉、听觉和触觉等。（2）表示媒体，指的是信息的表示形式，如图像、声音、视频等。（3）表现媒体，也称为显示媒体，指表现和获取信息的物理设备如键盘、鼠标、扫描仪、话筒和摄像机等为输入媒体，显示器、打印机和音箱等为输出媒体。（4）存储媒体，指用于存储表示媒体的物理介质，如硬盘、软盘、磁盘、光盘、ROM及RAM等。（5）传输媒体，指传输表示媒体的物理介质，如电缆、光缆和电磁波等。多媒体有4个重要的特征。（1）多维化。多维化是指媒体的多样化。它提供了多维化信息空间下的交互能力和获得多维化信息空间的方法，如输入、输出、传输、存储和处理的手段与方法等。（2）集成性。集成性不仅指多媒体设备集成，而且指多媒体信息集成或表现集成。（3）交互性。交互性是人们获取和使用信息时变被动为主动的最重要的标志。交互性可向用户提供更有效地控制和使用信息的手段，可增加人们对信息的注意和理解。（4）实时性。实时性是指多媒体技术中涉及的一些媒体。例如，音频和视频信息具有很强的时间特性，会随着时间的变化而变化。

## 第 3 页

多媒体多媒体系统的基本组成多媒体硬件多媒体系统多媒体软件多媒体系统的关键技术多媒体计算机(MPC、图形工作站等）多媒体板卡（显示卡、音频卡、视频卡等）多媒体外部设备（触摸屏、扫描仪、摄像头等）多媒体驱动程序多媒体系统软件多媒体操作系统多媒体素材制作工具多媒体支持软件多媒体著作工具多媒体编程语言多媒体应用软件视音频技术：视频技术包括视频数字化和视频编码技术两个方面。音频技术包括音频数字化、语音处理、语音合成及语音识别4个方面。2通信技术是多媒体系统中的一项关键技术，是指将信息从一个地点传送到另一个地点所采取的方法和措施。通信技术通常包括了数据传输信道技术和数据传输技术。3数据压缩技术。数据压缩算法分为下面三类：多媒体（1）即时压缩和非即时压缩。即时/非即时压缩的区别在于信息在传输过程中被压缩还是信息压缩后再传输。即时压缩一般应用在影像、声音数据的传送中。即时压缩常用到专门的硬件设备，如压缩卡等。这些数据常常是时采集、（2）数据压缩和文件压缩。数据压缩是专指一些具有时间性的数据即时处理或传输的。而文件压缩是指对将要保存在磁盘等物理介质的数据进行压缩（3）无损压缩与有损压缩。无损压缩是利用数据的统计元余进行压缩，通常无损压缩的压缩比比较低。而有损压缩是利用了人类对视觉、听觉对图像、声音中的某些频率成分不敏感的特性，允许压缩的过程中损失一定的信息。压缩编码格式：联合图像专家小组标准(JPEG)、动态图像视频编码标准(MPEG)、视频编解码器标准().26L）4虚拟现实(VR)/增强现实(AR)技术VR是一种可以创建和体验虚拟世界的计算机仿真系统，它利用计算机生成一种模拟环境，使用户沉浸到该环境中，让人有种身临其境的感觉。VR采用计算机技术生成一个逼真的视觉、听觉、触觉、味觉及嗅觉的感知系统，用户可以用人的自然技能与这个生成的虚拟实体进行交互操作，其概念包含3层含义。虚拟实体是用计算机生成的一个逼真的实体用户可以通过人的自然技能（头部转动、眼动、手势或其他身体动作）与该环境交互。要借助一些三维传感设备来完成交互动作，常用的有头盔立体显示器、数据于套、数据服装和三维鼠标等。

## 第 4 页

多媒体增强现实技术是指把原本在现实世界的一定时间和空间范围内很难体验到的实体信息（视觉信息、声音、味道和触觉等），通过模拟仿真后，再叠加到现实世界中被人类感官所感知，从而达到超越现实的感官体验。包括下面技术：（1）计算机图形图像技术。增强现实的用户可以戴上透明的护目镜，透过它看到整个世界，连同计算机生成而投射到这一世界表面的图像，从而使物理世界的景象超出用户的日常经验之外。这种增强的信息可以是在真实环境中与之共存的虚拟物体，也可以是实际存在的物体的非几何信息。（2）空间定位技术。为了改善效果，增强现实所投射的图像必须在空间定位上与用户相关。当用户转动或移动头部时，视野变动，计算机产生的增强信息随之做相应的变化。（3）人文智能。该技术以将处理设备和人的身心能力结合起来为特点，井非仿真人的智能，而是试图发挥传感器、可穿戴计算等技术的优势，使人们能够捕获自己的日常经历、记忆及所见所闻，并与他人进行更有效的交/JIL0VR/AR技术主要分为桌面式、分布式、沉浸式和增强式名称桌面式VR分布式VR沉浸式VR增强式VR(AR)系统工程定义利用计算机形成三维交互场景，通过鼠标、力易实现、应用广泛、成本较低，但因会矩球等输入设备交互，由屏幕呈现出虚拟环境将VR与网络技术相融合，在同一VR环境下，多用户之间可以相互共享任何信息借助各类型输入设备与输出设备，给予用户一个可完全沉浸，全身心参与的环境将虚拟现实模拟仿真的世界与现实世界叠加到体验更完美，但对混合技术要求更高，一起，用户无须脱离真实世界即可提高感知特点受到环境干扰而缺乏体验感忽略地域限制因素，共享度高，同时研发成本极高，适合专业领域良好的实时交互性和体验感，但对硬件配置、混合技术要求较高，开发成本高开发成本高，起步晚令系统工程是利用计算机作为工具，对系统的结构、元素、信息和反馈等进行分析，以达到最优规划、最优设计、最优管理和最优控制的目的令系统之系统(sos)适用于其系统元素本身也是系统的情况。令系统工程方法是一种现代的科学决策方法，也是一门基本的决策技术。它针对主要问题、主要情况和全过程，运用有效工具进行全面的分析和处理。包括：1．霍尔的三维结构。集中体现了系统工程方法的系统化、综合化、最优化、程序化和标准化等特占是系统工程方法论的重要基础内容。令霍尔三维结构是将系统工程整个活动过程分为前后紧密衔接的7个阶段和7个步骤，同时还考虑了为完成这些阶段和步骤所需要的各种专业知识和技能。这样，就形成了由时间维、逻辑维和知识维组成的三维空间结构令其中，时间维表示系统工程活动从开始到结束按时间顺序排列的全过程，分为规划、拟订方案、研制、生产、安装、运行、更新7个时间阶段。令逻辑维是指时间维的每个阶段内所要进行的工作内容和应该遵循的思维程序包括明确问题、确定目标、系统综合、系统分析、优化、决策、实施7个逻辑步骤。0知识维需要运用包括工程、医学、建筑、商业、法律、管理、社会科学、艺术等各种知识和技能

## 第 5 页

系统工程2．切克兰德方法。社会经济系统中的问题往往很难和工程技术系统中的问题一样，事先将需求确定清楚，难以按价值系统的评价准则设计出符合这种需求的最优系统方案。切克兰德方法论的核心不是“最优化”而是“比较”与“探寻”从模型和现状的比较中来学习改善现状的途径切克兰德方法将工作过程分为7个步骤(I)认识问题。收集与问题有关的信息，表达问题现状，寻找构成和影响因素及其关系，以便明确系统问题结构、现存过程及其相互之间的不适应之处，确定有关的行为主体和利益主体。（2）根底定义。初步弄清、改善与现状有关的各种因素及其相互关系。根底定义的目的是弄清系统问题的关键要素以及关联因素，为系统的发展及其研究确立各种基本的看法，并尽可能选择出最合适的基本观点。（3）建立概念模型。在不能建立精确数学模型的情况下，用结构模型或语言模型来描述系统的现状。概念模型来自于根底定义，是通过系统化语言对问题抽象描述的结果，其结构及要素必须符合根底定义的思想，并能实现其要求。（4）比较及探寻。将现实问题和概念模型进行对比，找出符合决策者意图且可行的方案或途径。有时通过比较，需要对根底定义的结果进行适当修正。（5）选择。针对比较的结果，考虑有关人员的态度及其他社会、行为等因素，选出现实可行的改善方案。（6）设计与实施。通过详尽和有针对性的设计，形成具有可操作性的方案，并使得有关人员乐于接受和愿意为方案的实现竭尽全力。（7）评估与反馈。根据在实施过程中获得的新认识，修正问题描述、根底定义及概念模型等。系统工程3．并行工程方法。是对产品及其相关过程（包括制造过程和支持过程）进行并行、集成化处理的系统方法和综合技术。它要求产品开发人员从设计开始就考虑产品生命周期的全过程，不仅考虑产品的各项性能，如质量、成本和用户要求，还应考虑与产品有关的各工艺过程的质量及服务的质量。0并行工程的目标是提高质量、降低成本、缩短产品开发周期和产品上市时间并行工程强调以下3占（1）在产品的设计开发期间，将概念设计、结构设计、工艺设计、最终需求等结合起来，保证以最快的速度按要求的质量完成。（2）各项工作由与此相关的项目小组完成。进程中小组成员各自安排自身的工作，定期反馈信息，并对出现的问题协调解决。（3）依据适当的信息系统工具，反馈与协调整个项目的进行。利用现代引M技术与开发期间，辅助项目进程的并行化。但可以随时或在产品的研制

## 第 6 页

系统工程4．综合集成法。钱学森等首次把处理开放的复杂巨系统（子系统数量巨大、种类多关联复杂、开放）的方法命名为从定性到定量的综合集成法。综合集成是从整体上考虑并解决问题的方法论。是现代科学条件下认识方法论上的一次飞跃令开放的复杂巨系统的一般基本原则与一般系统论的原则相一致：一是整体论原则；二是相互联系的原则；三是有序性原则；四是动态原则。0开放的复杂巨系统主要性质：开放性、复杂性、进化与涌现性、层次性、巨量性令综合集成方法的主要特点有：（1）定性研究与定量研究有机结合，贯穿全过程。（2）科学理论与经验知识结合，把人们对客观事物的知识综合集成解决问题。（3）应用系统思想把多种学科结合起来进行综合研究。（4）根据复杂巨系统的层次结构，把宏观研究与微观研究统一起来。（5）必须有大型计算机系统支持，不仅有管理信息系统、决策支持系统等功能，而且还要有综合集成的功能。5WSR（物理一事理一人理）系统方法。WSR是物理、事理和人理三者如何巧妙配置、有效利用以解决问题的一种系统方法论。懂物理、明事理、通人理”就是WSR方法论的实践准则，0WSR方法论一般工作过程可理解为这样的7步：理解意图、制定目标、调查分析、构造策略、选择方案、协调关系和实现构想。系统工程0系统工程生命周期7阶段（1）探索性研究阶段：目的是识别利益攸关者的需求，探索创意和技术。（2）概念阶段：目的是细化利益攸关者的需求，探索可行概念，提出有望实现的解决方案（3）开发阶段：目的是细化系统需求，创建解决方案的描述，构建系统，验证并确认系统。（4）生产阶段．目的是生产系统并进行检验和验证。（5）使用阶段：目的是运行系统以满足用户需求。（6）保障阶段：目的是提供持续的系统能力。（7）退役阶段目的是存储、归档或退出系统。0生命周期方法（1）计划驱动方法特征在于整个过程始终遵守规定流程的系统化方法。特别关注文档的完整性、需求的可追溯性以及每种表示的事后验证。（2）渐进迭代式开发：允许为项目提供一个初始能力，随之提供连续交付以达到期望的系统。目标在于快速产生价值并提供快速响应能力。适合需求不清晰，较小的，不太复杂的系统。（3）精益开发精益思想是一种整体性的范式，聚焦于向客户交付最大价值并使浪费活动最小化是一个动态的、知识驱动的、以客户为中心的过程，通过这一过程使特定企业的所有人员以创造价值为目标不断地消除浪费。（4）敏捷开发敏捷的关键目标在于灵活性，当风险可接受时允许从序列中排除选定的事件。适用于系统工程的敏捷原则如下：

## 第 7 页

系统工程最高的优先级是通过尽早地和持续地交付有价值的软件来满足客户。欢迎需求变更，即使是在项目开发后期。敏捷流程利用需求变更帮助客户获得竞争优势。不断交付可用的软件，周期从几周到几个月不等，且越短越好。在项目中业务人员与开发人员每天在一起工作，业务人员始终参与到开发工作中。在开发团队内部和团队之间，传递信息最有效的方法是面对面交谈。工作软件是进展的主要度量。对技术的精益求精以及对设计的不断完善将提升敏捷性。简单性（尽最大可能减少不必要的工作的艺术）是精髓。最佳的架构、需求和设计出自于自组织的团队。团队要定期反省如何能够做到更加高效，并相应地调整团队的行为。令基于模型的系统工程(MBSE)疋建模方法的形式化应用，以使建模方法支持系统需求、分析、设计、验证和确认等活动这些活动从概念性设计阶段开始，持续贯穿到设计开发以及后来的所有生命周期阶段。令系统工程过程的三个阶段分别产生三种图形疒需求分析阶段，产生需求图、用例图及包图，在功能分析与分配阶段，产生顺序图、活动图及状态机图．在设计综合阶段，产生模块定义图、内部块图及参数图等。令MBSE的三大支柱分别是建模语言(SysML)、建模工具（支持系统建模语言画图的计算机和网络环境）和建模思路（如何利用建模语言的图形来建模）。考试真题系统工程利用计算机作为工具，对系统的结构、元素、（18）和反馈等进行分析，以达到最优（19）、最优设计、最优管理和最优控制的目的。霍尔().DHa凵）于1969年提出了系统方法的三维结构体系，通常称为霍尔三维结构，这是系统工程方法论的基础。霍尔三维结构以时间维、（20）维、知识维组成的立体结构概括性地表示出系统工程的各阶段、各步骤以及所涉及的知识范围。其中时间维是系统的工作进程，对于一个具体的工程项目，可以分为7个阶段，在（21）阶段会做出研制方案及生产计划。（18）（19）（20）（21）答案．A.知识A战略A.空间A.规划（18）D，（19）B，B.需求B规划B.结构B.拟定（20）D，c文档C.实现C.组织c研制（21）CD.信息D处理D逻辑D.生产', '系统架构设计师', @today + INTERVAL 6 DAY, 20, 1, 7
FROM DUAL WHERE @archBc IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM learn_card c WHERE c.bootcamp_id = @archBc AND c.is_deleted = 0
      AND (c.title = '其他计算机系统基础知识' OR c.plan_date = @today + INTERVAL 6 DAY)
  );
SET @archDay = (SELECT id FROM learn_card WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '其他计算机系统基础知识' OR plan_date = @today + INTERVAL 6 DAY) LIMIT 1);
INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status)
SELECT c.id, '系统架构设计师·其他计算机系统基础知识', 1, 6, 14, 1 FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM paper p WHERE p.name = '系统架构设计师·其他计算机系统基础知识' AND p.is_deleted = 0);
SET @archPaper = (SELECT id FROM paper WHERE name = '系统架构设计师·其他计算机系统基础知识' AND is_deleted = 0 LIMIT 1);
UPDATE paper SET question_total = 14, status = 1, paper_cate_id = (SELECT id FROM paper_cate WHERE name = '系统架构设计师' AND is_deleted = 0 LIMIT 1)
WHERE id = @archPaper;
UPDATE learn_card SET paper_id = @archPaper WHERE id = @archDay;
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构06-01', '计算机语言主要由哪几类指令内容组成？机器语言指令通常要包含哪些信息？', '主要由表达式、流程控制和集合组成。机器语言指令通常包括操作码、操作数地址、结果存放地址和下一条指令地址。', '', 0, '其他计算机系统基础知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构06-01' AND q.is_deleted = 0);
UPDATE question SET intro = '计算机语言主要由哪几类指令内容组成？机器语言指令通常要包含哪些信息？', answer = '主要由表达式、流程控制和集合组成。机器语言指令通常包括操作码、操作数地址、结果存放地址和下一条指令地址。', question_type = 0,
       knowledge_point = '其他计算机系统基础知识', exam_subject = '系统架构设计师'
WHERE name = '架构06-01' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第1题', 1 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构06-01' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构06-02', '汇编语言的三种语句是什么？伪指令和宏指令与普通指令有何不同？', '指令、伪指令和宏指令。指令汇编后直接产生机器代码；伪指令只指示汇编过程中要完成的操作，本身不产生机器代码；宏指令是可重复使用的程序段。', '', 0, '其他计算机系统基础知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构06-02' AND q.is_deleted = 0);
UPDATE question SET intro = '汇编语言的三种语句是什么？伪指令和宏指令与普通指令有何不同？', answer = '指令、伪指令和宏指令。指令汇编后直接产生机器代码；伪指令只指示汇编过程中要完成的操作，本身不产生机器代码；宏指令是可重复使用的程序段。', question_type = 0,
       knowledge_point = '其他计算机系统基础知识', exam_subject = '系统架构设计师'
WHERE name = '架构06-02' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第2题', 2 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构06-02' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构06-03', '课件把计算机语言分成哪几类？高级语言和建模语言各举什么例子？', '机器语言、汇编语言、高级语言、建模语言和形式化语言。高级语言如 C、C++、Java；建模语言以 UML 为代表。', '', 0, '其他计算机系统基础知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构06-03' AND q.is_deleted = 0);
UPDATE question SET intro = '课件把计算机语言分成哪几类？高级语言和建模语言各举什么例子？', answer = '机器语言、汇编语言、高级语言、建模语言和形式化语言。高级语言如 C、C++、Java；建模语言以 UML 为代表。', question_type = 0,
       knowledge_point = '其他计算机系统基础知识', exam_subject = '系统架构设计师'
WHERE name = '架构06-03' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第3题', 3 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构06-03' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构06-04', '媒体按用途分成哪五类？感觉媒体、表示媒体和表现媒体有何不同？', '感觉媒体、表示媒体、表现媒体、存储媒体和传输媒体。感觉媒体是人感知信息的形式，表示媒体是信息的编码形式，表现媒体是输入输出设备。', '', 0, '其他计算机系统基础知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构06-04' AND q.is_deleted = 0);
UPDATE question SET intro = '媒体按用途分成哪五类？感觉媒体、表示媒体和表现媒体有何不同？', answer = '感觉媒体、表示媒体、表现媒体、存储媒体和传输媒体。感觉媒体是人感知信息的形式，表示媒体是信息的编码形式，表现媒体是输入输出设备。', question_type = 0,
       knowledge_point = '其他计算机系统基础知识', exam_subject = '系统架构设计师'
WHERE name = '架构06-04' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第4题', 4 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构06-04' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构06-05', '多媒体的四个特征是什么？', '多维化、集成性、交互性和实时性。', '', 0, '其他计算机系统基础知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构06-05' AND q.is_deleted = 0);
UPDATE question SET intro = '多媒体的四个特征是什么？', answer = '多维化、集成性、交互性和实时性。', question_type = 0,
       knowledge_point = '其他计算机系统基础知识', exam_subject = '系统架构设计师'
WHERE name = '架构06-05' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第5题', 5 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构06-05' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构06-06', '数据压缩算法按课件可分成哪三类？无损压缩和有损压缩的依据有何不同？', '即时压缩与非即时压缩，数据压缩与文件压缩，无损压缩与有损压缩。无损压缩利用统计冗余，可以还原；有损压缩利用人对某些视听细节不敏感，允许丢失部分信息。', '', 0, '其他计算机系统基础知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构06-06' AND q.is_deleted = 0);
UPDATE question SET intro = '数据压缩算法按课件可分成哪三类？无损压缩和有损压缩的依据有何不同？', answer = '即时压缩与非即时压缩，数据压缩与文件压缩，无损压缩与有损压缩。无损压缩利用统计冗余，可以还原；有损压缩利用人对某些视听细节不敏感，允许丢失部分信息。', question_type = 0,
       knowledge_point = '其他计算机系统基础知识', exam_subject = '系统架构设计师'
WHERE name = '架构06-06' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第6题', 6 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构06-06' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构06-07', 'VR 概念包含哪三层含义？常见的三维传感设备有哪些？', '用计算机生成逼真的虚拟实体；用户用自然技能与环境交互；交互要借助三维传感设备，例如头盔显示器、数据手套、数据服装和三维鼠标。', '', 0, '其他计算机系统基础知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构06-07' AND q.is_deleted = 0);
UPDATE question SET intro = 'VR 概念包含哪三层含义？常见的三维传感设备有哪些？', answer = '用计算机生成逼真的虚拟实体；用户用自然技能与环境交互；交互要借助三维传感设备，例如头盔显示器、数据手套、数据服装和三维鼠标。', question_type = 0,
       knowledge_point = '其他计算机系统基础知识', exam_subject = '系统架构设计师'
WHERE name = '架构06-07' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第7题', 7 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构06-07' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构06-08', 'AR 和 VR 的关键差别是什么？AR 涉及哪些技术？', 'VR 让用户进入计算机生成的环境；AR 把仿真信息叠加到真实世界上，用户不必离开现实。AR 涉及图形图像、空间定位和人文智能等技术。', '', 0, '其他计算机系统基础知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构06-08' AND q.is_deleted = 0);
UPDATE question SET intro = 'AR 和 VR 的关键差别是什么？AR 涉及哪些技术？', answer = 'VR 让用户进入计算机生成的环境；AR 把仿真信息叠加到真实世界上，用户不必离开现实。AR 涉及图形图像、空间定位和人文智能等技术。', question_type = 0,
       knowledge_point = '其他计算机系统基础知识', exam_subject = '系统架构设计师'
WHERE name = '架构06-08' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第8题', 8 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构06-08' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构06-09', '霍尔三维结构的三个维度分别表示什么？时间维和逻辑维各有哪七项？', '时间维、逻辑维和知识维。时间维是规划、拟定方案、研制、生产、安装、运行、更新。逻辑维是明确问题、确定目标、系统综合、系统分析、优化、决策、实施。知识维是完成这些工作所需的各类专业知识。', '', 0, '其他计算机系统基础知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构06-09' AND q.is_deleted = 0);
UPDATE question SET intro = '霍尔三维结构的三个维度分别表示什么？时间维和逻辑维各有哪七项？', answer = '时间维、逻辑维和知识维。时间维是规划、拟定方案、研制、生产、安装、运行、更新。逻辑维是明确问题、确定目标、系统综合、系统分析、优化、决策、实施。知识维是完成这些工作所需的各类专业知识。', question_type = 0,
       knowledge_point = '其他计算机系统基础知识', exam_subject = '系统架构设计师'
WHERE name = '架构06-09' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第9题', 9 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构06-09' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构06-10', '切克兰德方法的核心是什么？它的工作过程分哪七步？', '核心是比较和探寻，而不是直接追求最优化。七步是认识问题、根底定义、建立概念模型、比较及探寻、选择、设计与实施、评估与反馈。', '', 0, '其他计算机系统基础知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构06-10' AND q.is_deleted = 0);
UPDATE question SET intro = '切克兰德方法的核心是什么？它的工作过程分哪七步？', answer = '核心是比较和探寻，而不是直接追求最优化。七步是认识问题、根底定义、建立概念模型、比较及探寻、选择、设计与实施、评估与反馈。', question_type = 0,
       knowledge_point = '其他计算机系统基础知识', exam_subject = '系统架构设计师'
WHERE name = '架构06-10' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第10题', 10 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构06-10' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构06-11', '并行工程强调哪三点？综合集成法用来处理什么系统？', '并行工程要求从设计开始就考虑产品全生命周期，相关工作由项目小组完成并定期反馈，并借助信息系统协调项目。综合集成法用来处理开放的复杂巨系统，把定性研究和定量研究结合起来。', '', 0, '其他计算机系统基础知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构06-11' AND q.is_deleted = 0);
UPDATE question SET intro = '并行工程强调哪三点？综合集成法用来处理什么系统？', answer = '并行工程要求从设计开始就考虑产品全生命周期，相关工作由项目小组完成并定期反馈，并借助信息系统协调项目。综合集成法用来处理开放的复杂巨系统，把定性研究和定量研究结合起来。', question_type = 0,
       knowledge_point = '其他计算机系统基础知识', exam_subject = '系统架构设计师'
WHERE name = '架构06-11' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第11题', 11 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构06-11' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构06-12', 'WSR 分别代表什么？它的工作过程分哪七步？', '物理、事理和人理。七步是理解意图、制定目标、调查分析、构造策略、选择方案、协调关系和实现构想。', '', 0, '其他计算机系统基础知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构06-12' AND q.is_deleted = 0);
UPDATE question SET intro = 'WSR 分别代表什么？它的工作过程分哪七步？', answer = '物理、事理和人理。七步是理解意图、制定目标、调查分析、构造策略、选择方案、协调关系和实现构想。', question_type = 0,
       knowledge_point = '其他计算机系统基础知识', exam_subject = '系统架构设计师'
WHERE name = '架构06-12' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第12题', 12 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构06-12' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构06-13', '系统工程生命周期有哪七个阶段？计划驱动、渐进迭代、精益和敏捷开发各强调什么？', '探索性研究、概念、开发、生产、使用、保障、退役。计划驱动强调流程、文档和可追溯；渐进迭代强调先交付初始能力再连续交付；精益强调交付价值并减少浪费；敏捷强调适应变化和灵活性。', '', 0, '其他计算机系统基础知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构06-13' AND q.is_deleted = 0);
UPDATE question SET intro = '系统工程生命周期有哪七个阶段？计划驱动、渐进迭代、精益和敏捷开发各强调什么？', answer = '探索性研究、概念、开发、生产、使用、保障、退役。计划驱动强调流程、文档和可追溯；渐进迭代强调先交付初始能力再连续交付；精益强调交付价值并减少浪费；敏捷强调适应变化和灵活性。', question_type = 0,
       knowledge_point = '其他计算机系统基础知识', exam_subject = '系统架构设计师'
WHERE name = '架构06-13' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第13题', 13 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构06-13' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构06-14', 'MBSE 是什么？它的三大支柱是什么？需求分析、功能分析和设计综合阶段分别产生哪些图？', 'MBSE 是把建模方法形式化地用于需求、分析、设计、验证和确认。三大支柱是建模语言 SysML、建模工具和建模思路。需求分析阶段产生需求图、用例图和包图；功能分析阶段产生顺序图、活动图和状态机图；设计综合阶段产生模块定义图、内部块图和参数图。', '', 0, '其他计算机系统基础知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构06-14' AND q.is_deleted = 0);
UPDATE question SET intro = 'MBSE 是什么？它的三大支柱是什么？需求分析、功能分析和设计综合阶段分别产生哪些图？', answer = 'MBSE 是把建模方法形式化地用于需求、分析、设计、验证和确认。三大支柱是建模语言 SysML、建模工具和建模思路。需求分析阶段产生需求图、用例图和包图；功能分析阶段产生顺序图、活动图和状态机图；设计综合阶段产生模块定义图、内部块图和参数图。', question_type = 0,
       knowledge_point = '其他计算机系统基础知识', exam_subject = '系统架构设计师'
WHERE name = '架构06-14' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第14题', 14 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构06-14' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '机器语言指令通常包含哪几类信息？', '操作码、操作数地址、结果存放地址，以及下一条指令的地址。', '系统架构设计师', 1 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '机器语言指令通常包含哪几类信息？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '操作码、操作数地址、结果存放地址，以及下一条指令的地址。', exam_subject = '系统架构设计师', order_num = 1, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '机器语言指令通常包含哪几类信息？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '汇编语言里的伪指令会不会产生机器代码？', '不会。它只指示汇编程序在汇编时完成某些操作。', '系统架构设计师', 2 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '汇编语言里的伪指令会不会产生机器代码？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '不会。它只指示汇编程序在汇编时完成某些操作。', exam_subject = '系统架构设计师', order_num = 2, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '汇编语言里的伪指令会不会产生机器代码？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '媒体的五类划分是什么？', '感觉媒体、表示媒体、表现媒体、存储媒体、传输媒体。', '系统架构设计师', 3 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '媒体的五类划分是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '感觉媒体、表示媒体、表现媒体、存储媒体、传输媒体。', exam_subject = '系统架构设计师', order_num = 3, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '媒体的五类划分是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '多媒体的四个特征是什么？', '多维化、集成性、交互性、实时性。', '系统架构设计师', 4 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '多媒体的四个特征是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '多维化、集成性、交互性、实时性。', exam_subject = '系统架构设计师', order_num = 4, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '多媒体的四个特征是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '有损压缩为什么可以压得更小？', '它利用人对某些图像或声音细节不敏感，允许丢掉一部分信息。', '系统架构设计师', 5 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '有损压缩为什么可以压得更小？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '它利用人对某些图像或声音细节不敏感，允许丢掉一部分信息。', exam_subject = '系统架构设计师', order_num = 5, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '有损压缩为什么可以压得更小？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'VR 概念的三层含义是什么？', '计算机生成逼真的虚拟实体，用户用自然技能与之交互，并借助三维传感设备完成动作。', '系统架构设计师', 6 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'VR 概念的三层含义是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '计算机生成逼真的虚拟实体，用户用自然技能与之交互，并借助三维传感设备完成动作。', exam_subject = '系统架构设计师', order_num = 6, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'VR 概念的三层含义是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'AR 与 VR 的主要差别是什么？', 'AR 把虚拟信息叠加到现实世界；VR 让用户沉浸在计算机生成的环境中。', '系统架构设计师', 7 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'AR 与 VR 的主要差别是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = 'AR 把虚拟信息叠加到现实世界；VR 让用户沉浸在计算机生成的环境中。', exam_subject = '系统架构设计师', order_num = 7, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'AR 与 VR 的主要差别是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '霍尔三维结构的三个维度是什么？', '时间维、逻辑维、知识维。', '系统架构设计师', 8 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '霍尔三维结构的三个维度是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '时间维、逻辑维、知识维。', exam_subject = '系统架构设计师', order_num = 8, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '霍尔三维结构的三个维度是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '切克兰德方法的核心是什么？', '比较和探寻，通过模型与现状的比较寻找改善途径。', '系统架构设计师', 9 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '切克兰德方法的核心是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '比较和探寻，通过模型与现状的比较寻找改善途径。', exam_subject = '系统架构设计师', order_num = 9, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '切克兰德方法的核心是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '并行工程要求从什么时候开始考虑制造和支持问题？', '从产品设计开始，就同时考虑产品全生命周期。', '系统架构设计师', 10 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '并行工程要求从什么时候开始考虑制造和支持问题？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '从产品设计开始，就同时考虑产品全生命周期。', exam_subject = '系统架构设计师', order_num = 10, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '并行工程要求从什么时候开始考虑制造和支持问题？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'WSR 中的物理、事理、人理分别指什么？', '物理关注客观规律，事理关注怎样把事情做成，人理关注人的因素。', '系统架构设计师', 11 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'WSR 中的物理、事理、人理分别指什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '物理关注客观规律，事理关注怎样把事情做成，人理关注人的因素。', exam_subject = '系统架构设计师', order_num = 11, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'WSR 中的物理、事理、人理分别指什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'MBSE 的三大支柱是什么？', '建模语言 SysML、建模工具、建模思路。', '系统架构设计师', 12 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'MBSE 的三大支柱是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '建模语言 SysML、建模工具、建模思路。', exam_subject = '系统架构设计师', order_num = 12, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'MBSE 的三大支柱是什么？' AND is_deleted = 0;

-- 07 系统配置与性能评价
UPDATE learn_card SET title = '系统配置与性能评价', summary = '系统配置与性能评价', content = '## 第 1 页

系统配置与性能评价历年真题考情：本章节偶尔会考到，考到的话是1一2分。第二版更新：对应第二版教材29，内容无变化，可直接学习。性能指标性能评价方法阿姆达尔解决方案1性能指标1．计算机对计算机评价的主要性能指标有．时钟频率（主频）；运算速度；运算精度；内存的存储容量；存储器的存取周期；数据处理速率PDR(processingdatarate)·吞吐率；各种响应时间；各种利用率；RASIs特性（即：可靠性Reliability、可用 ''&AvaiIability、．可纟隹扌户 ''&sericeability、完整 ''陸不日安全 ''&lntegraityandSecurity)平均故障响应时间；兼容性；可扩充性；性能价格比。2、路由器对路由器评价的主要性能指标有：设备吞吐量、端口吞吐量、全双工线速转发能力、皆靠背帧数、路由表能力、皆板能力、丢包率、时延、时延抖动、VPN支持能力、内部时钟精度、队列管理机制、端口硬件队列数、分类业务带宽保证、RS\\/P、IPDiffserv、CAR支持、冗余、热插拔组件、路由器冗余t力议、网管、基于web的管理、网管类型、带夕卜网管支持、网管粒度、计费能力/协议、分组语音支持方式、协议支持、语音压缩能力、端口密度、信令支持。

## 第 2 页

11性能指标3、交换机对交换机评价的主要性能指标有：交换机类型、配置、支持的网络类型、最大ATM端口数、最大SONET端口数、最大FDD《端口数、皆板吞吐量、缓冲区大小、最大MAC地址表大小、最大电源数、支持协议和标准、路由信息协议R甲、RlP2、开放式最短路径优先第2版、边界网关协议BGP、无类域间路由CIDR、互联网成组管理协议 ℃ MP、距离矢量多播路由协议DVMRP、开放式最短路径优先多播路由t''j''iYMOSPF、协议无关的多播协议PIM、资源预留协议、802．lp优先级标记，多队列、路由、支持第3层交换、支持多层（4到7层交换、支持多协议路由、支持路由缓存、可支持最大路由表数、VLAN、最大vLAN数量、网管、支持网管类型、支持端口像、Qos、支持基于策略的第2层交换、每端口最大优先级队列数、支持基于策略的第3层交换、支持基于策略的应用级Qos、支持最小/最大带宽分配、冗余、热交换组件（管理卡，交换结构，接口模块，电源，冷却系统、支持端口链路聚集协议、负载均衡。性能指标4、网络评价网络的性能指标有：设备级性能指标；网络级性能指标；应用级性能指标；用户级性能指标；吞吐量5、操作系统评价操作系统的性能指标有系统的可靠性、系统的吞吐率（量）、系统响应时间、系统资源利用率、可移植性6、数据库管理系统衡量数据库管理系统的主要性能指标包括数据库本身和管理系统两部分数据库的大小、数据库中表的数量、单个表的大小、表中允许的记录（行）数量、单个记录（行）的大小、表上所允许的索引数量、数据库所允许的索引数量、最大并发事务处理能力、负载均衡能力、最大连接数等等。7、WEB服务器评价web服务器的主要性能指标有：最大并发连接数、响应延迟、吞吐量

## 第 3 页

考试真题对计算机评价的主要性能指标有时钟频率、（）、运算精度和内存容量等。对数据库管理系统评价的主要性能指标有（）数据库所允许的索引数量和最大并发实物处理能力等。A．丢包率A，MIPSB．端口吞吐量c．可移植性D数据处理速率．支持协议和标准c．最大连接数D．时延抖动为了优化系统的性能，有时需要对系统进行调整。对于不同的系统，其调整参数也不尽相同。例如，对于数据库系统，主要包括CPU/内存使用状况、0、进程/线程使用状态、日志文件大小等。对于应用系统，主要包括应用系统的可用性、响应时间、0、特定应用资源占用等。A，数据丢包率B，端口吞吐量c数据处理速率D，查询语句性能A．并发用户数B．支持协议和标准c最大连接数D．时延抖动答案：D,A2性能评价方法令性能评测的常用方法（1）时钟频率一般来讲，主频越高，速度越快。（2）指令执行速度。讠十量亻立 ℃ PS、MIPSO（3）等效指令速度法。统计各类指令在程序中所占比例，并进行折算，是一种固定比例法。（4）数据处理速率(ProcessingDataRate,PDR)法。采用计算值的方法来衡量机器性能，PDR值越大，机器性能越好。PDR与每条指令和每个操作数的平均位数以及每条指令的平均运算速度有关。基准程序法(Benchmark)：把应用程序中用得最多、最频繁的那部分核心程序作为评亻介计算机性能的标准程序，称为基准测试程序(benchmark)。是目前被用户一致承认的测试性能的较好方法，有多种多样的基准程序，包括：

## 第 4 页

2性能评价方法（1）整数测试程序。同一厂家的机器，采用相同的体系结构，用相同的基准程序测试，得到的M《ps值越大，一般说明机器速度越快。浮点测试程序。指标MFLOPS（理论峰值浮点速度）（3）基准程序Benchmark)。重点面向处理器性能的基准程序集犭将被测计算机的执行时间标准化，即将被测计算机的执行时间除以一个参考处理器的执行时间，（4）TPC基准程序。用于评测计算机在事务处理、数据库处理、企业管理与决策支持系统等方面的性能。其中，TPC-C是在纟戋事务攵卜里(On-lineTransactionProcessing，OLTP)的基准程序，TPC-D是决策支持的基准程序。TPC-E作为大型企业信息服务的基准程序大多数情况下，为测试新系统的性能，用户必须依靠评价程序来评价机器的性能。下面列出了4种评亻介程序，它们评测的准确程度依次递减：真实的程序、核心程序、小型基准程序、合成基准程序考试真题把应用程序中应用最频繁的那部分核心程序作为评亻介计算机性能的标准程序，称为0程序。（）不是对web服务器进行性能评估的主要指标。A，仿真测试A．丢包率答案：cB．核心测试B，最大并发连接数c．基准测试c，响应延迟D．标准测试D，吞吐量在实际应用中，用户通常依靠评价程序来测试系统的性能。以下评价程序中，（）的评测准确程度最低。事务处理性能委员会（Transacti。nProcessingPerformancecouncil,Tpc）是制定商务应用基准程序(benchmark)标准规范、性能和价格度量，并里测试结果发布的非营利组织，其发布的TPC-c是（）的基准程序。A．核心程序A，决策支持答案：cB．真实程序c．合成基准程序D小型基准程序B．在线事务处理c．企业信息服务D.联机分析处理

## 第 5 页

3阿姆达尔解决方法阿姆达尔(Amdahl)定律主要用于系统性能改进的计算中。阿姆达尔定律是指计算机系统中对某一部件采用某种更快的执行方式所获得的系统性能改变程度，取决于这种方式被使用的频率，或所占总执行时间的比例。阿姆达尔定律定义了采用特定部件所取得的加速比。假定我亻门使用某种增强部件，计算机的性能就会得到提高，那么加速比就是下式所定义的比率：不使用增强部件时完成整个任务的时间加速比=使用增强部件时完成整个任务的时间原来的执行时间总加速比=新的执行时间考试真题1增强比例（1一增强比例）+增强加速比阿姆达尔(Amdahl)定律量化定义了通过改进系统中某个组件的性能，使系统整体性能提高的程度。假设某一功能的处理时间为整个系统运行时间的60％，若使该功能的处理速度提高至原来的5倍，则根据阿姆达尔定律，整个系统的处理速度可提高至原来的（）倍。A．1．333B．1．923答案：BC．1．5D．1．829解析：简单的数学问题，由题意，原系统处理时间可分为两个部分，可以优化的60％以及无法优化的40％，当60％的部分处理时间可以优化为5倍时，处理时间为60％/5：12％，此时优化后的总处理时间就为12％+40：52％，而优化前原时间为1，所以整个系统处理速度提高了1/0．52：1．923倍',
       category = '系统架构设计师', plan_date = @today + INTERVAL 7 DAY, status = 1, article_id = NULL
WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '架构学习卡片 07' OR title = '系统配置与性能评价' OR plan_date = @today + INTERVAL 7 DAY);
INSERT INTO learn_card (bootcamp_id, title, summary, content, category, plan_date, est_minutes, status, order_num)
SELECT @archBc, '系统配置与性能评价', '系统配置与性能评价', '## 第 1 页

系统配置与性能评价历年真题考情：本章节偶尔会考到，考到的话是1一2分。第二版更新：对应第二版教材29，内容无变化，可直接学习。性能指标性能评价方法阿姆达尔解决方案1性能指标1．计算机对计算机评价的主要性能指标有．时钟频率（主频）；运算速度；运算精度；内存的存储容量；存储器的存取周期；数据处理速率PDR(processingdatarate)·吞吐率；各种响应时间；各种利用率；RASIs特性（即：可靠性Reliability、可用 ''&AvaiIability、．可纟隹扌户 ''&sericeability、完整 ''陸不日安全 ''&lntegraityandSecurity)平均故障响应时间；兼容性；可扩充性；性能价格比。2、路由器对路由器评价的主要性能指标有：设备吞吐量、端口吞吐量、全双工线速转发能力、皆靠背帧数、路由表能力、皆板能力、丢包率、时延、时延抖动、VPN支持能力、内部时钟精度、队列管理机制、端口硬件队列数、分类业务带宽保证、RS\\/P、IPDiffserv、CAR支持、冗余、热插拔组件、路由器冗余t力议、网管、基于web的管理、网管类型、带夕卜网管支持、网管粒度、计费能力/协议、分组语音支持方式、协议支持、语音压缩能力、端口密度、信令支持。

## 第 2 页

11性能指标3、交换机对交换机评价的主要性能指标有：交换机类型、配置、支持的网络类型、最大ATM端口数、最大SONET端口数、最大FDD《端口数、皆板吞吐量、缓冲区大小、最大MAC地址表大小、最大电源数、支持协议和标准、路由信息协议R甲、RlP2、开放式最短路径优先第2版、边界网关协议BGP、无类域间路由CIDR、互联网成组管理协议 ℃ MP、距离矢量多播路由协议DVMRP、开放式最短路径优先多播路由t''j''iYMOSPF、协议无关的多播协议PIM、资源预留协议、802．lp优先级标记，多队列、路由、支持第3层交换、支持多层（4到7层交换、支持多协议路由、支持路由缓存、可支持最大路由表数、VLAN、最大vLAN数量、网管、支持网管类型、支持端口像、Qos、支持基于策略的第2层交换、每端口最大优先级队列数、支持基于策略的第3层交换、支持基于策略的应用级Qos、支持最小/最大带宽分配、冗余、热交换组件（管理卡，交换结构，接口模块，电源，冷却系统、支持端口链路聚集协议、负载均衡。性能指标4、网络评价网络的性能指标有：设备级性能指标；网络级性能指标；应用级性能指标；用户级性能指标；吞吐量5、操作系统评价操作系统的性能指标有系统的可靠性、系统的吞吐率（量）、系统响应时间、系统资源利用率、可移植性6、数据库管理系统衡量数据库管理系统的主要性能指标包括数据库本身和管理系统两部分数据库的大小、数据库中表的数量、单个表的大小、表中允许的记录（行）数量、单个记录（行）的大小、表上所允许的索引数量、数据库所允许的索引数量、最大并发事务处理能力、负载均衡能力、最大连接数等等。7、WEB服务器评价web服务器的主要性能指标有：最大并发连接数、响应延迟、吞吐量

## 第 3 页

考试真题对计算机评价的主要性能指标有时钟频率、（）、运算精度和内存容量等。对数据库管理系统评价的主要性能指标有（）数据库所允许的索引数量和最大并发实物处理能力等。A．丢包率A，MIPSB．端口吞吐量c．可移植性D数据处理速率．支持协议和标准c．最大连接数D．时延抖动为了优化系统的性能，有时需要对系统进行调整。对于不同的系统，其调整参数也不尽相同。例如，对于数据库系统，主要包括CPU/内存使用状况、0、进程/线程使用状态、日志文件大小等。对于应用系统，主要包括应用系统的可用性、响应时间、0、特定应用资源占用等。A，数据丢包率B，端口吞吐量c数据处理速率D，查询语句性能A．并发用户数B．支持协议和标准c最大连接数D．时延抖动答案：D,A2性能评价方法令性能评测的常用方法（1）时钟频率一般来讲，主频越高，速度越快。（2）指令执行速度。讠十量亻立 ℃ PS、MIPSO（3）等效指令速度法。统计各类指令在程序中所占比例，并进行折算，是一种固定比例法。（4）数据处理速率(ProcessingDataRate,PDR)法。采用计算值的方法来衡量机器性能，PDR值越大，机器性能越好。PDR与每条指令和每个操作数的平均位数以及每条指令的平均运算速度有关。基准程序法(Benchmark)：把应用程序中用得最多、最频繁的那部分核心程序作为评亻介计算机性能的标准程序，称为基准测试程序(benchmark)。是目前被用户一致承认的测试性能的较好方法，有多种多样的基准程序，包括：

## 第 4 页

2性能评价方法（1）整数测试程序。同一厂家的机器，采用相同的体系结构，用相同的基准程序测试，得到的M《ps值越大，一般说明机器速度越快。浮点测试程序。指标MFLOPS（理论峰值浮点速度）（3）基准程序Benchmark)。重点面向处理器性能的基准程序集犭将被测计算机的执行时间标准化，即将被测计算机的执行时间除以一个参考处理器的执行时间，（4）TPC基准程序。用于评测计算机在事务处理、数据库处理、企业管理与决策支持系统等方面的性能。其中，TPC-C是在纟戋事务攵卜里(On-lineTransactionProcessing，OLTP)的基准程序，TPC-D是决策支持的基准程序。TPC-E作为大型企业信息服务的基准程序大多数情况下，为测试新系统的性能，用户必须依靠评价程序来评价机器的性能。下面列出了4种评亻介程序，它们评测的准确程度依次递减：真实的程序、核心程序、小型基准程序、合成基准程序考试真题把应用程序中应用最频繁的那部分核心程序作为评亻介计算机性能的标准程序，称为0程序。（）不是对web服务器进行性能评估的主要指标。A，仿真测试A．丢包率答案：cB．核心测试B，最大并发连接数c．基准测试c，响应延迟D．标准测试D，吞吐量在实际应用中，用户通常依靠评价程序来测试系统的性能。以下评价程序中，（）的评测准确程度最低。事务处理性能委员会（Transacti。nProcessingPerformancecouncil,Tpc）是制定商务应用基准程序(benchmark)标准规范、性能和价格度量，并里测试结果发布的非营利组织，其发布的TPC-c是（）的基准程序。A．核心程序A，决策支持答案：cB．真实程序c．合成基准程序D小型基准程序B．在线事务处理c．企业信息服务D.联机分析处理

## 第 5 页

3阿姆达尔解决方法阿姆达尔(Amdahl)定律主要用于系统性能改进的计算中。阿姆达尔定律是指计算机系统中对某一部件采用某种更快的执行方式所获得的系统性能改变程度，取决于这种方式被使用的频率，或所占总执行时间的比例。阿姆达尔定律定义了采用特定部件所取得的加速比。假定我亻门使用某种增强部件，计算机的性能就会得到提高，那么加速比就是下式所定义的比率：不使用增强部件时完成整个任务的时间加速比=使用增强部件时完成整个任务的时间原来的执行时间总加速比=新的执行时间考试真题1增强比例（1一增强比例）+增强加速比阿姆达尔(Amdahl)定律量化定义了通过改进系统中某个组件的性能，使系统整体性能提高的程度。假设某一功能的处理时间为整个系统运行时间的60％，若使该功能的处理速度提高至原来的5倍，则根据阿姆达尔定律，整个系统的处理速度可提高至原来的（）倍。A．1．333B．1．923答案：BC．1．5D．1．829解析：简单的数学问题，由题意，原系统处理时间可分为两个部分，可以优化的60％以及无法优化的40％，当60％的部分处理时间可以优化为5倍时，处理时间为60％/5：12％，此时优化后的总处理时间就为12％+40：52％，而优化前原时间为1，所以整个系统处理速度提高了1/0．52：1．923倍', '系统架构设计师', @today + INTERVAL 7 DAY, 20, 1, 8
FROM DUAL WHERE @archBc IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM learn_card c WHERE c.bootcamp_id = @archBc AND c.is_deleted = 0
      AND (c.title = '系统配置与性能评价' OR c.plan_date = @today + INTERVAL 7 DAY)
  );
SET @archDay = (SELECT id FROM learn_card WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '系统配置与性能评价' OR plan_date = @today + INTERVAL 7 DAY) LIMIT 1);
INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status)
SELECT c.id, '系统架构设计师·系统配置与性能评价', 1, 7, 8, 1 FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM paper p WHERE p.name = '系统架构设计师·系统配置与性能评价' AND p.is_deleted = 0);
SET @archPaper = (SELECT id FROM paper WHERE name = '系统架构设计师·系统配置与性能评价' AND is_deleted = 0 LIMIT 1);
UPDATE paper SET question_total = 8, status = 1, paper_cate_id = (SELECT id FROM paper_cate WHERE name = '系统架构设计师' AND is_deleted = 0 LIMIT 1)
WHERE id = @archPaper;
UPDATE learn_card SET paper_id = @archPaper WHERE id = @archDay;
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构07-01', '评价计算机性能时，课件列出了哪些主要指标？RASIS 指什么？', '包括主频、运算速度、运算精度、内存容量、存取周期、数据处理速率、吞吐率、响应时间、利用率、RASIS、平均故障响应时间、兼容性、可扩充性和性能价格比。RASIS 指可靠性、可用性、可维护性、完整性和安全性。', '', 0, '系统配置与性能评价', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构07-01' AND q.is_deleted = 0);
UPDATE question SET intro = '评价计算机性能时，课件列出了哪些主要指标？RASIS 指什么？', answer = '包括主频、运算速度、运算精度、内存容量、存取周期、数据处理速率、吞吐率、响应时间、利用率、RASIS、平均故障响应时间、兼容性、可扩充性和性能价格比。RASIS 指可靠性、可用性、可维护性、完整性和安全性。', question_type = 0,
       knowledge_point = '系统配置与性能评价', exam_subject = '系统架构设计师'
WHERE name = '架构07-01' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第1题', 1 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构07-01' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构07-02', '评价路由器、网络、操作系统、数据库和 Web 服务器时，分别可以看哪些典型指标？', '路由器可看设备吞吐量、端口吞吐量、丢包率、时延和时延抖动等。网络可看设备级、网络级、应用级、用户级指标和吞吐量。操作系统可看可靠性、吞吐率、响应时间、资源利用率和可移植性。数据库可看库和表的规模、索引数量、并发事务能力和最大连接数等。Web 服务器可看最大并发连接数、响应延迟和吞吐量。', '', 0, '系统配置与性能评价', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构07-02' AND q.is_deleted = 0);
UPDATE question SET intro = '评价路由器、网络、操作系统、数据库和 Web 服务器时，分别可以看哪些典型指标？', answer = '路由器可看设备吞吐量、端口吞吐量、丢包率、时延和时延抖动等。网络可看设备级、网络级、应用级、用户级指标和吞吐量。操作系统可看可靠性、吞吐率、响应时间、资源利用率和可移植性。数据库可看库和表的规模、索引数量、并发事务能力和最大连接数等。Web 服务器可看最大并发连接数、响应延迟和吞吐量。', question_type = 0,
       knowledge_point = '系统配置与性能评价', exam_subject = '系统架构设计师'
WHERE name = '架构07-02' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第2题', 2 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构07-02' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构07-03', '性能评测的常用方法有哪些？等效指令速度法和 PDR 法各看什么？', '常用方法有主频、指令执行速度、等效指令速度、数据处理速率和基准程序。等效指令速度法按各类指令在程序中的比例折算；PDR 法根据指令和操作数的平均位数以及平均运算速度计算，数值越大表示性能越好。', '', 0, '系统配置与性能评价', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构07-03' AND q.is_deleted = 0);
UPDATE question SET intro = '性能评测的常用方法有哪些？等效指令速度法和 PDR 法各看什么？', answer = '常用方法有主频、指令执行速度、等效指令速度、数据处理速率和基准程序。等效指令速度法按各类指令在程序中的比例折算；PDR 法根据指令和操作数的平均位数以及平均运算速度计算，数值越大表示性能越好。', question_type = 0,
       knowledge_point = '系统配置与性能评价', exam_subject = '系统架构设计师'
WHERE name = '架构07-03' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第3题', 3 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构07-03' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构07-04', '什么是基准测试程序？为什么说它是目前较被认可的性能评价方法？', '基准测试程序是把应用程序中用得最多、最频繁的核心程序拿来作为评价标准。它比只看主频更接近真实负载，所以被广泛用来比较机器性能。', '', 0, '系统配置与性能评价', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构07-04' AND q.is_deleted = 0);
UPDATE question SET intro = '什么是基准测试程序？为什么说它是目前较被认可的性能评价方法？', answer = '基准测试程序是把应用程序中用得最多、最频繁的核心程序拿来作为评价标准。它比只看主频更接近真实负载，所以被广泛用来比较机器性能。', question_type = 0,
       knowledge_point = '系统配置与性能评价', exam_subject = '系统架构设计师'
WHERE name = '架构07-04' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第4题', 4 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构07-04' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构07-05', '整数测试、浮点测试、SPEC 和 TPC 分别侧重什么？TPC-C 和 TPC-D 各针对什么？', '整数测试常用 MIPS 比较同体系结构机器；浮点测试看 MFLOPS。SPEC 主要面向处理器性能。TPC 用于事务处理、数据库和企业管理等场景。TPC-C 是联机事务处理基准，TPC-D 是决策支持基准。', '', 0, '系统配置与性能评价', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构07-05' AND q.is_deleted = 0);
UPDATE question SET intro = '整数测试、浮点测试、SPEC 和 TPC 分别侧重什么？TPC-C 和 TPC-D 各针对什么？', answer = '整数测试常用 MIPS 比较同体系结构机器；浮点测试看 MFLOPS。SPEC 主要面向处理器性能。TPC 用于事务处理、数据库和企业管理等场景。TPC-C 是联机事务处理基准，TPC-D 是决策支持基准。', question_type = 0,
       knowledge_point = '系统配置与性能评价', exam_subject = '系统架构设计师'
WHERE name = '架构07-05' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第5题', 5 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构07-05' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构07-06', '四种评价程序按评测准确程度从高到低怎样排列？', '真实程序、核心程序、小型基准程序、合成基准程序。合成基准程序的准确程度最低。', '', 0, '系统配置与性能评价', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构07-06' AND q.is_deleted = 0);
UPDATE question SET intro = '四种评价程序按评测准确程度从高到低怎样排列？', answer = '真实程序、核心程序、小型基准程序、合成基准程序。合成基准程序的准确程度最低。', question_type = 0,
       knowledge_point = '系统配置与性能评价', exam_subject = '系统架构设计师'
WHERE name = '架构07-06' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第6题', 6 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构07-06' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构07-07', '阿姆达尔定律说明什么？加速比怎样由原来执行时间和新执行时间得到？', '整体性能提升取决于被改进部分原来占用的时间和它被加速的程度。加速比等于原来完成任务的时间除以改进后完成任务的时间。不能改进的部分会限制整体加速。', '', 0, '系统配置与性能评价', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构07-07' AND q.is_deleted = 0);
UPDATE question SET intro = '阿姆达尔定律说明什么？加速比怎样由原来执行时间和新执行时间得到？', answer = '整体性能提升取决于被改进部分原来占用的时间和它被加速的程度。加速比等于原来完成任务的时间除以改进后完成任务的时间。不能改进的部分会限制整体加速。', question_type = 0,
       knowledge_point = '系统配置与性能评价', exam_subject = '系统架构设计师'
WHERE name = '架构07-07' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第7题', 7 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构07-07' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构07-08', '某功能占系统运行时间的 60%，把它加速到原来的 5 倍，整个系统大约能快到原来的几倍？', '不能加速的部分仍占 40%，可加速部分变成 12%，合计 52%。整体速度约为原来的 1/0.52，即约 1.923 倍。', '', 0, '系统配置与性能评价', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构07-08' AND q.is_deleted = 0);
UPDATE question SET intro = '某功能占系统运行时间的 60%，把它加速到原来的 5 倍，整个系统大约能快到原来的几倍？', answer = '不能加速的部分仍占 40%，可加速部分变成 12%，合计 52%。整体速度约为原来的 1/0.52，即约 1.923 倍。', question_type = 0,
       knowledge_point = '系统配置与性能评价', exam_subject = '系统架构设计师'
WHERE name = '架构07-08' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第8题', 8 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构07-08' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'RASIS 包含哪些特性？', '可靠性、可用性、可维护性、完整性和安全性。', '系统架构设计师', 1 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'RASIS 包含哪些特性？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '可靠性、可用性、可维护性、完整性和安全性。', exam_subject = '系统架构设计师', order_num = 1, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'RASIS 包含哪些特性？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '评价 Web 服务器性能时，课件强调哪三个指标？', '最大并发连接数、响应延迟、吞吐量。', '系统架构设计师', 2 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '评价 Web 服务器性能时，课件强调哪三个指标？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '最大并发连接数、响应延迟、吞吐量。', exam_subject = '系统架构设计师', order_num = 2, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '评价 Web 服务器性能时，课件强调哪三个指标？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '基准测试程序是什么？', '把应用程序里使用最频繁的核心程序作为评价计算机性能的标准程序。', '系统架构设计师', 3 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '基准测试程序是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '把应用程序里使用最频繁的核心程序作为评价计算机性能的标准程序。', exam_subject = '系统架构设计师', order_num = 3, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '基准测试程序是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'TPC-C 针对哪类负载？', '联机事务处理。', '系统架构设计师', 4 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'TPC-C 针对哪类负载？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '联机事务处理。', exam_subject = '系统架构设计师', order_num = 4, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'TPC-C 针对哪类负载？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '评价程序里，哪一种的评测准确程度最低？', '合成基准程序。真实程序的准确程度最高。', '系统架构设计师', 5 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '评价程序里，哪一种的评测准确程度最低？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '合成基准程序。真实程序的准确程度最高。', exam_subject = '系统架构设计师', order_num = 5, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '评价程序里，哪一种的评测准确程度最低？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '阿姆达尔定律的核心意思是什么？', '改进某个部件带来的整体加速，取决于该部件原来占用的时间比例，未被改进的部分会限制整体提升。', '系统架构设计师', 6 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '阿姆达尔定律的核心意思是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '改进某个部件带来的整体加速，取决于该部件原来占用的时间比例，未被改进的部分会限制整体提升。', exam_subject = '系统架构设计师', order_num = 6, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '阿姆达尔定律的核心意思是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '加速比怎样计算？', '用原来完成任务的时间除以改进后完成任务的时间。', '系统架构设计师', 7 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '加速比怎样计算？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '用原来完成任务的时间除以改进后完成任务的时间。', exam_subject = '系统架构设计师', order_num = 7, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '加速比怎样计算？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '若某功能占运行时间 60%，并加速到原来的 5 倍，整体大约快多少？', '大约快到原来的 1.923 倍。不能加速的 40% 仍然要花原来的时间。', '系统架构设计师', 8 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '若某功能占运行时间 60%，并加速到原来的 5 倍，整体大约快多少？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '大约快到原来的 1.923 倍。不能加速的 40% 仍然要花原来的时间。', exam_subject = '系统架构设计师', order_num = 8, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '若某功能占运行时间 60%，并加速到原来的 5 倍，整体大约快多少？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'PDR 法怎样衡量机器性能？', '根据每条指令和每个操作数的平均位数，以及每条指令的平均运算速度计算；PDR 越大，性能越好。', '系统架构设计师', 9 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'PDR 法怎样衡量机器性能？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '根据每条指令和每个操作数的平均位数，以及每条指令的平均运算速度计算；PDR 越大，性能越好。', exam_subject = '系统架构设计师', order_num = 9, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'PDR 法怎样衡量机器性能？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '为什么不能只凭主频判断计算机快慢？', '主频只是指标之一，实际性能还要看运算速度、存储、吞吐和响应时间等因素。', '系统架构设计师', 10 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '为什么不能只凭主频判断计算机快慢？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '主频只是指标之一，实际性能还要看运算速度、存储、吞吐和响应时间等因素。', exam_subject = '系统架构设计师', order_num = 10, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '为什么不能只凭主频判断计算机快慢？' AND is_deleted = 0;

-- 08 信息系统基础知识
UPDATE learn_card SET title = '信息系统基础知识', summary = '信息系统基础知识', content = '## 第 1 页

信息系统基础知识历年真题考情：本章节每年会考3分左右，超纲率也有50％。第二版更新：第二版教材里对应第3章，相较于之前做了比较大的改动，然后改版之后的跟历年真题考点也是牛头不对马嘴的，真的很迷惑啊。本章节内容会先按第二版教材顺序讲解最新知讠囗占然后根据历年真题考察情况保留一些老的视频考占至于每年超纲的内容，还是得通过每年直播讲真题来补充了。信息系统概述业务处理系统管理信息系统决策支持系统专家系统办公自动化系统企业资源规划典型信息系统架构模型信息系统概述信息化战略体系信息系统战略规划客户关系管理CRM供应链管理SCM企业应用集成电子商务0信息系统是由计算机硬件、网络和通信设备、计算机软件、信息资源、信息用户和规章制度纟且成的以处理信息流为目的的人机一体化系统0信息系统的5个基本功能输入、存储、处理、输出和控制。0信息系统的性质影响着系统开发者和系统用户的知识需求。 " 以计算机为基础 " 要求系统设计者必须具备计算机及其在信息处理中的应用知识。 " 人机交互 " 要求系统设计者还需要了解人作为系统组成部分的能力以及人亻乍为信息使用者的各种行为。0诺兰模型．信息系统进化的阶段模型。将计算机信息系统的发展道路划分为6个阶段1初始阶段：计算机刚进入企业时只作为办公设备使用，应用非常少一般仅用于财务部门。传播阶段：企业对计算机有了一定了解，想利用计算机解决工作中的问题，比如进行更多的数据处理，给管理工作和业务带来便利。会大幅度增加软件投入，盲目投入产生问题，效率低3控制阶段：从整体上控制计算机信息系统的发展，在客观上要求组织协调、解决数据共享问题信息系统呈现单点、分散的特点，系统和资源利用率不高是计算机管理变为数据管理的关踺4，集成阶段：在控制的基础上，企业开始重新进行规划设计，建立基础数据库，并建成统一的信息管理系统。使人、财、物等资源信息能够在企业集成共享，更有效地利用现有的《T系统和资源。5数据管理阶段：企业高层意识到信息战略的重要，信息成为企业的重要资源，企业的信息化建设也真正进入到数据处理阶段。使用统一平台，各部门、各系统基本实现资源整合和信息共享成孰阶段：信息系统己经可以满足企业各个层次的需求，从简单的事务处理到支持高效管理的决6，策。企业真正把 | T与里过程结合起来，将组织内部、夕卜部的资源充分整合和利用。

## 第 2 页

信息系统概述令信息系统的分类（低级到高级）1业务（数据）处理系统(TPS/DPS)．随着企业业务需求的增长和技术条件的发展，人们逐步将计算机应用于企业局部业务（数据）的管理，如财会管理、钅肖售管理物资管理和生产管理等，即计算机应用发展到对企业的局部事务的管理。里信息系统(MIS)：由人和计算机等纟且成的，能进行管理信息的收集、传输、存储、加工、维2．护和使用的系统。形成了对企业全局性的、整体性的计算机应用。能提供企业各级领导从事管理需要的信息，但其收集信息的范围还更多地侧重于企业内部3决策支持系统(DSS)·帮助决策者利用数据和模型去解决半结构化决策问题和非结构化决策问题的交互式系统。服务于高层决策的管理信息系统，按功能可分为专用、工具和生成器。4专家系统(ES)一个智能计算机程序系统，其内部含有某个领域具有专家水平的大量矩识与经驻，能够利用人类专家的知识和解决问题的方法来处理该领域的问题。5办公自动化系统(OAS)人机结合的综合性的办公事务管理系统或称办公事务处理系统。该系统将当代各种先进技术和设备应用于办公室的办公活动中，使办公活动实现科学化、自动化，以达到改善工作环境、最大限度地提高办公事务工作质量和工作效率。信息系统概述令目前企业主要使用的信息化系统主要有ERp系统（企业资源管理）、WMS系统（仓储管理系统）、MES系统（也称之为，即制造过程管理系统）和产品数据管理系统(PDM)。·系统：主要管理公司的各种资源，负责处理进销存、供应链、生产计划Mps、MRP计算、生产订单、管理刽十，是财务数据的强力支撑。·系统：主要包括库房货位管理，主要有收发料，通过扫码进出库，对库存进行库位、先进先出与盘点；栈板出货管控、库龄管理等内容，主要是立体仓库或大扌比量仓库数据需求。·MES系统：负责生产过程和生产过程中防呆、自动化设备集成，是各个客户审核的重点，是生产全流程管控，也有企业称之为，其实大同小异，但是它是生产过程、生产工艺、生产设备、自动化生产直接的核心。·PDM系统．管理研发阶段的物料、BOM、工程变更数据，负责产品数据为主。PDM系统是产品研发全过程管理，主要涉及协同研发等能力。

## 第 3 页

信息系统概述令信息系统的生命周期（产生、开发、运行、消亡）1．信息系统的产生阶段，也是信息系统的概念阶段或者是信息系统的需求分析阶段。这一阶段又分为两个过程，一是概念的产生过程即根据企业经营管理的需要，提出建设信息系统的初步想法；二是需求分析过程，即对企业信息系统的需求进行深入地调研和分析，并形成需求分析报告2，信息系统的开发阶段：最重要、关腱的阶段包括总体规划、系统分析、系统设计、系统实施和系统验收这5个阶段。（1）总体规划阶段。信息系统总体规划是系统开发的起始阶段，它的基础是需求分析。作用主要有：指明信息系统在企业经营战略中的作用和地位；指导信息系统的开发；优化配置和利用各种资源，包括内部资源和夕卜部资源。总体规划产出包括信息系统的开发目标、信息系统的总体架构、信息系统的组织结构和里流程、信息系统的实施计划、信息系统的技术规范等。（2）系统分析阶段。目标是为系统设计阶段提供系统的逻辑模型。以企业的业务流程分析为基础，规划即将建设的信息系统的基本架构，它是企业的管理流程和信息流程的交汇点。内容主要包括一织结构及功能分析、业务流程分析、数据和数据流程分析、系统初步方案等。信息系统概述（3）系统设计阶段。根据系统分析的结果，设计出信息系统的实施方案。主要内容包括系统架构设计、数据库设计、处理流程设计功能模块设计、安全控制方案设计、系统组织和队伍设计、系统管理流程设计等。（4）系统实施阶段。将设计阶段的结果在计算机和网络上具体实现，也就是将设计文本变成能在计算机上运行的软件系统。由于系统实施阶段是对以前的全部工作的检验，因此，系统实施阶段用户的参与特别重要。系统实施阶段以后，用户逐步变为系统的主导地位。伟）系统验收阶段。信息系统实施阶段结束以后，系统就要进入试运行。通过试运行，系统性能的优劣以及是否做到了用户友好等问题都会暴露在用户面前，这时就进入了系统验收阶段。3．信息系统的运行阶段：当信息系统通过验收，正式移交给用户以后，系统就进入了运行阶段统维护包括即排错性维护、适应性维护、完善性维护和预防性维护。生信息系统的氵肖亡阶段：在信息系统建设的初期企业就应当注意系统的消亡条件和时机，以及由此而花费的成本。0信息系统建设的原则：高层里人员介入原贝刂、用户参与开发原则、自顶向下规划原则、工程化原则、其他原则（创新性，整体性，发展性，经济性等）

## 第 4 页

信息系统概述0信息系统开发方法1．结构化方法。结构是指系统内各个组成要素之间的相互联系、相互作用的框架。结构化方法是一种传统的信息系统开发方法，由结构化分析(SA)、结构化设计(SD)和结构化程序设计(sp)部分有机组合而成，其精髓是自顶向下、逐步求精和模块化设计0结构化方法的主要特点（1）开发目标清晰化。结构化方法的系统开发遵循“用户第一 " 的原则。（2）开发工作阶段化。每个阶段工作完成后，要根据阶段工作目标和要求进行审查，这使各阶段工作有条不紊地进行，便于项目管理与控制。（3）开发文档规范化。结构化方法每个阶段工作完成后，要按照要求完成相应的文档，以保证各个工作阶段的衔接与系统维护工作的遍历。（4）设计方氵去结构化。在系统分析与设计时，从整体和全局考虑，自顶向下地分解；在系统实现时，根据设计的要求，先编写各个具体的功能模块，然后自底向上逐步实现整个系统。令结构化方法的不足和局限按顺序经历各个阶段，直到实施阶段结束后，用户才能使用系统。（1）开发周期长难以适应需求变化·不适用于需求不明确或经常变更的项目。（3）很少考虑数据结构结构化方法是一种面向数据流的开发方法，很少考虑数据结构。令结构化方氵去一般利用图形表达用户需求，常用工具有数据流图、数据字典、结构化语言、判定表以及判定树等。信息系统概述2．原型化方法。也称为快速原型法，或者简称为原型法。它是一种根据用户初步需求，利用系统开发工具，快速地建立一个系统模型展示给用户，在此基础上与用户交流，最终实现用户需求的信息系统快速开发的方法。0按是否实现功能分类：分为水平原型（行为原型，功能的导航）、垂直原型（结构化原型，实现了部分功能）。0按最终结果分类：分为抛弃式原型、演化式原型。0原型法可以使系统开发的周期缩短、成本和风险降低、速度加快，获得较高的综合开发效益0原型法是以用户为中心来开发系统的，用户参与的程度大大提高，开发的系统符合用户的需求，因而增加了用户的满意度，提高了系统开发的成功率0由于用户参与了系统开发的全过程，对系统的功能和结构容易理解和接受，有利于系统的移交，有利于系统的运行与维护0原型法的不足之处：开发的环境要求高。里水平要求高0由以上的分析可以看出，原型法的优点主要在于能更有效地确认用户需求。从直观上来看，原型法适用于那些需求不明确的系统开发。事实上，对于分析层面难度大、技术层面难度不大的系统，适合于原型法开发。

## 第 5 页

信息系统概述3．面向对象方法。面向对象(oo)方法认为，客观世界是由各种对象组成的，任何事物都是对象，每一个对象都有自己的运动规律和内部状态，都属于某个对象类，是该对象类的一个元素。复杂的对象可由相对简单的各种对象以某种方式而构成，不同对象的组合及相互作用就构成了系统。令使用oo方法构造的系统具有更好的复用性，其关踺在于建立一个全面、合理、统一的模型。令00方法也划分阶段，但其中的系统分析、系统设计和系统实现三个阶段之间已经没有继隙也就是说，这三个阶段的界限变得不明确，某项工作既可以在前一个阶段完成，也可以在后一个阶段完成；前 | 阶段工作做得不够纟田，在后一个阶段可以补充。令面向对象方法可以普遍适用于各类信息系统的开发0面向对象方法的不足之处：必须依靠一定的面向对象技术支持在大型项目的开发上具有一定的局限性，不能涉足系统分析以前的开发环节。0当前，一些大型信息系统的开发，通常是将结构化方氵去和oo方氵去结合起来。首先，使用结构化方法进行自顶向下的整体划分；然后，自底向上地采用oo方法进行开发。因此，结构化方氵去和oo方法仍是两种在系统开发领域中相互依存的、不可替代的方法。信息系统概述4．面向服务的方法。面向服务(service-oriented，so）的方法：进一步将接口的定义与实现进行解耦，则催生了服务和面向服务(service-oriented，(o)的开发方法。0从应用的角度来看，组织内部、组织之间各种应用系统的互相通信和互操作性直接影响着组织对信息的掌握程度和处理速度。如何使信息系统快速响应需求与环境变化，提高系统可复用性、信息资源共享和系统之间的互操作性，成为影响信息化建设效率的关健问题，而so的思维方式恰好满足了这种需求。

## 第 6 页

业务处理系统TPS令又可称为电子数据处理系统(EDP)最初级形式的信息系统。针对管理中具体的事务（如财会、销售、库存等）来辅助管理人员将所发生的数据进行记录、传票、记账、统计和分类，并制成报表等活动，为经营决策提供有效信息的基于计算机的信息系统。令由于TPS的主要功能就是对企业里中日常事务所发生的数据进行输入、处理和输出因此，TPS的数据处理周期由5个阶段构成：数据输入、数据处理、数据库的维护、文件报表的生成和查询处理1．数据输入。主要解决如何将企业经营活动中产生的大量原始数据准确、迅速地输入到计算机系统中并存储起来，这是信息系统进行信息处理的 " 瓶颈 " 。因此，数据的输入方式和进度是这个阶段的关踺问题。常见的数据输入方式有3种，即人工、自动及二者结合。2数据处理。TPS中常见的数据处理方式有两种，一种是批处理方式（将事务数据积累到一段时间后进行定期处理）；另一种是联机事务处理方式(OLTP,实时处理）。3数据库的维护。一个组织的数据库通过来更新，以确保数据库中的数据能及时、正确地反映当前最新的经营状况，因此数据库的维护是的一项主要功能。对数据库的访问形式基本有4种：检索、修改、存入和删除。业务处理系统TPS4．文件报表的产生。的输出就是为终端用户提供所需的有关文件和报表，这些文件和报表根据其用途不同可分为：行动文件（该文件的接收者持有文件后可进行某项事务处理）、信息文件（类文件向其持有者表明某项业务己发生了）、周转文件（交给接受者之后通常还要返回到发送者手5，查询处理。Tps支持终端用户的批次查询或联机实时查询典型的查询方式是用户通过屏幕显示获得查询结果。0特点：是其他类型信息系统的信息产生器，企业在推进全面信息化的过程中往往是从开发TPS入手的。许多是处于企业系统的边界它是将企业与夕卜部环境联系起来的 " 桥梁 " 。因此，Tps性能的好坏将直接影响着组织的整体形象，是提高企业市场竞争力的重要因素。由于面对的是纟吉构化程度很高的管理问题，因此可以采用结构化生命周期法来进行开发。

## 第 7 页

管理信息系统M丨s令由业务处理系统发展而成的，是在TPS基础上引进大量管理方法对企业整体信息进行处理并利用信息进彳页测、控制、计划、辅助企业全面管理的信息系统。令里信息系统由四大部件组成，即信息源、信息处理器、信息用户和信息管理者令根据各部件之间的联系可分为开环（不收集外部信息不反馈）和闭环（不断收集信息反馈调整）。0根据处理的内容及决策的层次来看，我们可以把管理信息系统看成一个金字塔式的结构。分为战略计划、管理控制和运行控制3层令管理信息系统的功能职能的完成往往是通过 " 过程 " 实现，过程是逻辑上相关活动的集合而往往把管理信息系统的功能结构表示成功能一过程结构，如下图。主计划指令性计划订货3预测2订货服务4主生产计划细计划10采购及进货5库存管理6制造活动计划执行计划7发出工作令库房安排8工厂监督9包装运出各子系统成本计划与控制工程技术与生产数据管理管理信息系统M丨s0管理信息系统的组成（用功能/层次矩阵表示）工厂维护（1）销售市场子系统。它包括销售和推销，在运行控制方面包括雇用和训练销售人员、钅肖售和推销的日常调度，还包括按区域、产品、顾客钅肖售数量的定期分析等。（2）生产子系统。它包括产品设计、生产设备计划、生产设备的调度和运行、生产人员的雇用和训练、质量控制和检查等。（3）后勤子系统。它包括采购、收货、库存控制和分发。（4）人事子系统。它包括雇用、培训、考核记录、工资和解雇等。（5）财务和会计子系统。财务的目标是保证企业的财务要求，并使其花费尽可能的低；会计则是把财务业务分类、总结，填入标准财务报告，准备预算、成本数据的分析与分类等。（6）信息处理子系统。该系统的作用是保证企业的信息需要。典型的任务是处理请求、收集数据、改变数据和程序的请求、报告硬件和软件的故障及规划建议等。（7）高层管理子系统。为高层领导服务。业务包括查询信息和支持决策，编写文件和信件，向公司其他部门发送指令。销售生后人财务信息高层市场产勤事会计处理管理战略计划管理控制运行控制业务处理

## 第 8 页

决策支持系统DSS应当是一个交互式的、灵活的、适应性强的基于计算机的信息系统，能够为解决非结构化管理问题提供支持以改善决策的质量。基本模式反映的形式及其与 " 真实系统 " 、人和夕卜部环境的关系，如图所示。其中+DSS的理者处于核心地位，运用自己的知识和经验，结合决策支持系统提供的支持，对其管理的 " 真实系统 " 进行决策。0的两种基本结构形式是两库结构和基于知识的结构，实际中的由这两种基本结构通过分解或增加某些部件演变而来。两库结构由数据库子系统、模型库子系统和对话子系统形成三角形分布的结构．决策问题管理者操作实系决策与个人的行为有关的信息处理数据MIS信息外部信息协助人员响应对话子系统用户数据库子系统对话子系统模型库子系统数据库了系统模型库子系统决策支持系统DSS0决策支持系统的总体功能是支持各种层次的人们进行决策。具体可细分为．（1）决策支持系统用来整理和提供本系统与决策问题有关的各种数据。（2）决策支持系统要尽可能地收集、存储和及时提供与决策有关的夕卜部信息。（3）决策支持系统能及时收集和提供有关各项活动的反馈信息。（4）决策支持系统对各种与决策有关的模型具有存储和管理的能力。（5）决策支持系统提供对常用的数学方法、统计方法和运筹方法的存储和管理。（6）决策支持系统能对各种数据、模型、方法进行有效管理，为用户提供查找、变更、增加、删除等操作功能。（7）决策支持系统运用所提供的模型和方法对数据进行加工，并得出有效支持决策的信息。（8）决策支持系统具有人一机对话接口和图形加工、输出功能，不仅用户可以对所需要的数据进行查询，而且可以输出相应的图形。（9）决策支持系统应能支持分布使用方式，提供有效的传输功能，以保证分散在不同地点的用户能共享系统所提供的模型、方氵去和可共享的数据0决策支持系统的特点（1）决策支持系统面向决策者。（2）决策支持系统支持对半结构化问题的决策。（3）决策支持系统的作用是辅助决策者、支持决策者。（4）决策支持系统体现决策过程的动态性。（5）决策支持系统提倡交互式处理。

## 第 9 页

决策支持系统DSS0决策支持系统的组成1．数据的重组和确认。与决策支持系统相关的数据库的问题是，获得正确的数据井且可用理想的形式操亻乍这些数据。这个问题可以通过数据仓库的概念解决。2．数据字典的建立。数据仓库是一 ^ 与作业层系统分离存在的数据库。通过对数据仓库的存取，管理者可以做出以事实为根据的决策来解决许多业务问题。3．数据挖掘和智能体。一旦建成数据仓库，管理者们需要运用工具进行数据存取和查询，使用的工具称为智能体。数据挖掘的结果类型包括：（1）联合：扌巴各个事件联系在一起的过程。例如，将学生们经常同时选修的两门课程联系起来，以便这两门课程不被安排在同一时间。（2）定序：识别模式的过程。例如，识别学生们多个学期课程的次序。（3）分类：根据模式组织数据的过程。例如，以学生完成学业的时间（4年以内，4年以上）为标准分成几个小组。（4）聚类：推导特定小组与其他小组相区分的判断规则的过程。例如，通过兴趣、年龄、工作经验来划分学生。4．模型建立。模型管理的目的就是帮助决策者理解与选择有关的现象建立模型的方法有穷枚举法、算法、启发式和模拟法。专家系统ES令基于知识的专家系统简称为专家系统，是人工智能的一个重要分支。专家系统的能力来自于它所拥有的专家知识，知识的表示及推理的方氵去则提供了应用的机理。令专家系统不同于传统的应用程序和其他类型的人工智能问题求解程序。主要表现在以下5个方面。（1）专家系统属于人工智能范畴，其求解的问题是半结构化或非结构化问题。（2）专家系统模拟的是人类专家在问题领域的推理，而不是模拟问题领域本身。（3）专家系统由3个要素纟且成：描述问题状态的综合数据库、存放启发式经验知识的知识库和对知识库的知识进行推理的推理机三要素分别对应数据级、知识库级和控制级三级知识，而传统应用程序只有数据和程序两级结构。（4）专家系统处理的问题是实际的问题，而不是纯学术的问题。（5）从求解手段来看，专家系统专用性强，通用性差0人工智能(AI)旨在利用机械、电子、光电或生物器件等制造的装置或机器模仿人类的智能0研究的重点放在开发具有智能行为的计算机系统上，智能行为表现出以下5个特点。（1）从过去的事件或情形中汲取经验，并将从经验中得到的知识应用于新的环境和场景。（2）具有在缺乏重要信息时解决问题的能力。（3）具有处理和操纵各种符号、理解形象化图片（图像）的能力。（4）想象力和创造力（5）善于启发令人工智能是一个极为广泛的领域，AI的主要分支有专家系统、机器人技术、视觉系统、自然语言处理、学习系统和神经网络等。

## 第 10 页

专家系统ES令专家系统的特点．超越时间限制、操作成本低廉、易于传递与复制、处理手段一致（不会因人而异）、善于克服难题、适用特定领域。令专家系统的组成1知识库。用来存放系统求解实际问题的领域知识。知识库中的知识可分成两类：一类为事实性知另一类是启发性知识综合数据库。是专家系统在执行与推理过程中用以存放所需要和产生的各种信息的工作存储器2．因此，综合数据库又叫动态知识库，其内容在系统运行过程中是不断变化的。相应地扌巴专家系统的知识库称为静态知识库。二者一起构成完整知识库3推理机。推理机和知识库一起构成专家系统的核心。推理机也被称为控制结构或规则解释器，通常包括推理机制和控制策略，是一组用来控制系统的运行、执行各种任务、根据知识库进行各种搜索和推理的程序模块。4知识获取。主要有两方面功能：一是知识的编辑和求精，二是知识自学习5解释程序。是面向用户服务的，负责解答用户提出的各种问题6人机接口。通常包括两部分：一部分是专家系统与用户的接口另一部分是专家系统与领域专家和知识工程师的接口办公自动化系统OAS专家知识获取知识库用户人一机接口咨询建议推理机（专家系统核心）0办公自动化就是办公信息处理手段的自动化。OAS要解决的是包括数据、文字、声音、图像等信息的一体化处理问题。从本质上讲，办公自动化就是以先进的科学技术为基础，利用有关办公自动化设备协助办公人员管理各项办公信息，主要利用资源以提高办公效率和办公质量。计算机技术、通信技术、系统科学和行为科学是它的4大支柱。其中以行为科学为主导，系统科学为理论基础，结合运用计算机技术和通信技术令OAS的主要功能1．事务处理完成办公部分内的大量繁琐事情，又称为事务办公系统，分为单机处理系统和多机处理系统（通信、信息共享）。2．信息管理对信息流的控制里主要包括信息的收集、加工、传递、交流、存取、提供、分析、判断、应用和反馈那些办公人员的综合性工作。可称为管理型办公系统它能将事务型办公系统中各项孤立的事务处理通过信息交换和共享资源联系起来，获得准确、快捷、及时、优质的功效。管理型办公系统是一种分布式的处理系统，具有计算机通信和网络功能。3黼助决策。可称为决策型办公系统，以经理型办公系统提供的大量信息作为决策工作的基础，建立起能综合分析、预测发展、判断利弊的计算机可运行的决策模型，根据原始数据信息，自动做出比较符合实际的决策方案。令办公自动化系统的组成．计算机设备、办公设备、数据通信及网络设备、软件系统

## 第 11 页

企业资源规划ERP令企业资源规划是指建立在信息技术基础上，以系统化的管理思想，为企业提供决策和运营手段的管理平台。ERp系统是将企业所有资源进行集成整合，并进行全面、一体化管理的信息系统。0演变过程：物料需求计划（物料单系统）一一制造资源计划（增加库存、分销等）一一企业资源计划（打通了供应链，加入财务、人力资源、钅肖售管理等）。令企业有三大资源：物流（物流里）、资金流（财务里）、信息流（生产控制管理）、现在一般认为人力资源（人力资源管理）是企业第四大资源。企业的资源计划可从下面三点来理解：0管理思想：ERp首先是一种管理思想，将企业资源分类管理，是管理思想的变革。令软件产品：其次，ERP是个软件产品，为企业用户提供一体化的解决方案，不是买来直接用的，需要个性化的开发和部署。0里系统：ERp最后是一个管理系统，存在众多的子系统，这些子系统有统一的规划，是互联互通的，便于事前事中监控。企业资源规划ERP令的结构生产预测。市场需求是企业生存的基础，在中首先需要对市场进行较准确的预测。预测主要用于计划，在的5个层次的计划中，前3个层次计划，即经营计划、生产计划大纲和主生产计划的编制都离不开预测。销售管理（计划）。销售管理主要是针对企业的销售部门的相关业务进行里。综合信息经营管理生产预测销售管理财务管理成本管理基本数据主生产计划厂级生产计划采购管理客户关系管理供应链管理设备管理生产管理工具管理质量管理分销资源管理车间作业计划人事管理库存管理

## 第 12 页

企业资源规划ERP经营计划（生产计划大纲）。是根据经营计划的生产目标制定的，是对企业经营计划的细化用以描述企业在可用资源的条件下，在一定时期中的产量计划。主生产计划。是对企业生产计划大纲的细化，说明在一定时期内的下计划：生产什么，生产多少和什么时候交货。主生产计划的编制以生产大纲为准，其汇总结果应当等同于生产计划大纲物种需求计划。物料需求计划是对主生产计划的各个项目所需的全部制造件和全部采购件的网络支十划和时间进度计划。它根据主生产计划对最终产品的需求数量和交货期，推导出构成产品的零部件及材料的需求数量和需求时期，再导出自制零部件的制作订单下达日期和采购件的采购订单发送日期，并进行需求资源和可用能力之间的进一步平衡能力需求计划。是对物料需求计划所需能力进行核算的一种计划管理方法。旨在通过分析比较的需求和企业现有生产能力，及早发现能力的瓶颈所在，为实现企业的生产任务而提供能力方面的保障。车间作业计划。是在MRP所产生的加工制造订单（即自制零部件生产计划）的基础上，按照交货期的前后和生产优先级选择原则以及车间的生产资源情况（如设备、人员、物料的可用性、加工将零部件的生产计划以订单的形式下达给适当的车间能力的大小等）企业资源规划ERP采购与库存里。采购与库存管理是的基本模块，其中采购管理模块是对采购工作，即从耒购订单产生至货物收到的全过程进行组织、实施与控制，库存管理模块则是对企业物料的进、出、了进行管理。质量与设备里。质量里贯穿于企业管理的始终。设备管理是指依据企业的生产经营目标，通过一系列的技术、经济和组织措施，对设备寿命周期内的所有设备物资运动形态和价值运动形态进行的综合管理10）财务管理。会计工作是企业管理的重要组成部分，是以货币的形式反映和监督企业的日常经济活动，并对这些经济业务的数据进行分类、汇总，以便为企业管理和决策提供必要的信息支持。企业财务管理是企业会计工作和活动的统称11）有关扩展应用模块。如客户关系管理、分钅肖资氵原管理、供应链管理和电子商务等。这几个扩展模块本身也是一 ^ 独立的系统，在市场上它们常作为独立的软件产品进行出售和实施。0ERP的功能：支持决策的功能、为处于不同行业的企业提供有针对的 | T解决方案、从企业内部的供应链发展为全行业和跨行业的供应链

## 第 13 页

典型信息系统架构模型令政府信息化和电子政务令电子政务实质上是对现有的、工业时代形成的政府形态的一种改造，即利用信息技术和其他相关技术，将其管理和服务职能进行集成，在网络上实现政府组织结构和工作流程优化重组，超越时间、空间与部门分隔的制约，实现公务、政务、商务、事务的一体化管理与运行。电子政务主要包括3个组成部分．（1）政府部门内部的电子化和网络化办公。（2）政府部门之间通过计算机网络进行的信息共享和实时通信。（3）政府部门通过网络与居民之间进行的双向信息交流。令电子政务的内容．G2G、G2B、G2C、B2G、C2G0电子政务在世界范围内的发展有2个主要的特征：第1个特征是以互联网为基础设施，构造和发展电子政务。第2个特征是，就电子政务的内涵而言，更强调政府服务功能的发挥和完善包括政府对企业、对居民的服务以及政府各部门之间的相互服务。0电子政务的发展大致经历了4个阶段：起步阶段、政府与用户单向互动、政府与用户双向互动、网上事务处理。0电子政务的应用领域：面向社会、政府部门之间、政府部门内部的各类应用系统、涉及政府部门内部的各类核心数据的应用系统、政府电子化采购、电子社区。典型信息系统架构模型0企业信息化和电子商务0企业信息化就是企业利用现代信息技术，通过信息资源的深入开发和广泛利用，实现企业生产过程的自动化、里方式的网络化、决策支持的智能化和商务运营的电子化，不断提高生产、经营、管理、决策的效率和水平，进而提高企业经济效益和企业竞争力的过程。0企业信息化的具体目标是优化企业业务活动，使之更加有效，它的根本目的在于提高企业竞争能力使得企业具有平稳和有效的运作能力，对紧急肩况和机会做出快速反应，为企业内外部用户提供有价值的信息。包括技术创新、管理创新和制度创新0企业信息化一定要建立在企业战略规划基础之上，以企业战略规划为基础建立的企业里模式是建立企业战略数据模型的依据。令企业信息化就是技术和业务的融合。需要从3个层面来实现。（1）企业战略的层面。必须对企业目前的业务策略和未来的发展方向作深入分析。达到战略上的融口。（2）业务运作层面。针对企业所确定的业务战略，通过分析获得实现这些目标的关踺驱动力和实现这些目标的关键流程（3）管理运作层面。虽然这一层面从价值链的角度上来说，是属于辅助流程，但它对企业日常管理的科学性、高效陸是非常重要的。除了提出应用功能的需求外，还必须给出相应的信息技术体系，这些将确保管理模式和组织架构适应信息化的需要。

## 第 14 页

典型信息系统架构模型0企业战略数据模型分为数据库模型和数据仓库模型数据库模型用来描述日常事务处理中数据及其关系；数据仓库模型则描述企业高层管理决策者所需信息及其关系。令企业信息化方法（1）业务流程重构方法。对企业的组织结构和工作方法进行 " 彻底的、根本性的 " 重新设计。（2）核心业务应用方法。任何一家企业，要想在市场竞争的环境中生存发展，都必须有自己的核心业务。围绕核心业务应用计算机技术和网络技术是很多企业信息化成功的秘诀。（3）信息系统建设方法。对大多数企业来说，建设信息系统是企业信息化的重点和关踺。因此，信息系统建设成了最具普遍意义的企业信息化方法。（4）主题数据库方法。主题数据库就是面向企业业务主题的数据库，也就是面向企业的核心业务的数据库。资源管理方法。目前，流行的企业信息化的资源管理方法有很多，最常见的有企业资源计划(ERP)、供应链管理(SCM)等。人力资本投资方法。人力资本与人力资源的主要区另刂是人力资本理论把一部分企业的优秀员工看作是一种资本，能够取得投资收益。人力资本投资方氵去特别适用于那些依靠智力和知识而生存的企业。6信息化战略体系0企业战略规划利用机会和威胁评价现在和未来的环境，用优势和劣势评价企业现状，进而选择和确定企业的总体和长远目标，制定和抉择实现目标的行动方案。0信息系统战略规划关注如何通过信息系统来支撑业务流程的运作，进而实现企业的关键业务目标，其重点在于对信息系统远景、组成架构、各部分逻辑关系进行规划。单个系统开发企业战划BSP.SST、SCF企业信息化战略规划信息系统战规划方法ISSP战略数据规划方法SDP需求分析架构设计概要设计详细设计信息工程方法系统分析系统设计系统实施系统验收

## 第 15 页

6信息化战略体系令信息技术战略规划：通常简称为《T战略规划，是在信息系统规划的基础上支撑信息系统运行的硬件、软件、支撑环境等进行具体的规划，它更关心技术层面的问题。令信息资源规划是在以上规划的基础上，为开展具体的信息化建设项目而进行的数据需求分析、信息资源标准建立、信息资源整合工作令系统规划：单个项目的立项分析，是信息系统生命周期的第一个阶段，期任务是对企业的环境、目标及现有系统的状况进行初步调查，根据企业目标和发展战略，确定信息系统的发展战略，对建设新系统的需求做出分析和预测，同时考虑建设新系统所受的各种约束，研究建设新系统的必要性和可能性。考试真题电子政务是对现有的政府形态的一种改造，利用信息技术和其他相关技术，将其管理和服务职能进行集成，在网络上实现政府组织结构和工作流程优化重组。与电子政务相关的行为主体有三个，即政府、（）及居民。国家和地方人囗信息的采集、处理和利用，属于（）的电子政务活动。A.部门B.企（事）业单位A政府对政府B，政府对居民答案BAc．管理机构D．行政机关c．居民对居民D，居民对政府企业信息化规划是一项长期而艰巨的任务，是融合企业战略、管理规划、业务流程重组等内容的综合规划活动。其中（）战略规划是评价企业现状，选择和确定企业的总体和长远目标，制定和抉择实现目标的行动方案；（）战略规划关注的是如何通过信息系统来支撑业务流程的运作，进而实现企业的关键业务目标；（）战略规划对支撑信息系统运行的硬件、软件、支撑环境等进行具体的规划。（19）A信息资源B企业（20）A.信息系统B.企业技术（21）A信息资源B信息系统答案（19）B（20）A（21）CC.企业行动C.业务流程c信息技术D.业务D.业务指标D.信息环境

## 第 16 页

7信息系统战略规划个企业信息系统的战略规划可分为下面三个阶段．第一阶段以数据处理为核心围绕职能部门需求以企业内部M丨S为核心围绕企业整体需求第三阶段综合考虑企业内夕卜环境以集成为核心，围绕企业战略需求7·信息系统战略规划第一阶段：以数据处理为核心，围绕职能部门需求一（U矩阵战略集合转化法（SST）一企业模型建立、主题数据库信皂裁略规划、业务领域分析系统没计、系统构建战略栅格法（SG）价值链分析法（VCA）战略一致性模型〈SAM）0企业系统规划法BSP自上而下地识别企业目标、企业过程和数据，然后对数据进行分析，自下而上地设计=系统。重视数据的创建和使用，以数据的创建和使用归类，提供一个信息系统规划，建立CU矩阵（创建使用矩阵）0关键成功因素法CSF重视关键因素，每个企业在某阶段都有关键因素，抓住关键信息。0战略集合转化法SST：将企业的战略信息（环境、目标等）收集起来，当成一个“信息集合”并且转换为信息系统的战略信息全方位的注重企业的战略信息。第二阶段：以企业内部M（管理信息系统）为核心，围绕企业整体需求0战略数据规划法SDP．强调建立企业模型和主题数据库（重点和关键，是面向业务主题，整个企业的），数据类基本上是稳定的，而业务和流程是多变的0信息工程法0第一次提出以工程的方法来建立信息系统，。、工程是面向企业计算机信息系统建设，以数据为中心的开发方法。信息工程方法认为，与企业的信息系统密切相关的三要素是：企业的各种信息、企业的业务过程和企业采用的信息技术。信息工程自上而下地将整个信息系统的开发过程划分为四个实施阶段，分别是信息规划阶段、业务领域分析阶段、系统设计阶段和系统构建阶段。0战略栅格法SG，建立一个2*2的矩阵，每个矩阵元素代表过程对类的创建和使用等。栅格即划分矩阵。第三阶段综合考虑企业内外环境，以集成为核心，围绕企业战略需求0价值链分析法VCA：将所有对企业有影响的信息作为一个个活动，其都有可能对企业造成增值，分析其中对企业增值最大的信息0战略一致性模型SAM保证企业战略和信息系统战略要一致。

## 第 17 页

考试真题在综合考虑企业内外环境，以集成为核心，围绕企业战略需求进行信息系统规划时，适合于采用的方法是（）。A．战略栅格法B．价值链分析法c．信息工程法D．战略集合转化法答案：B用于管理信息系统规划的方法有很多，其中（）将整个过程看成是一个“信息集合 " ，并将组织的战略目标转变为管理信息系统的战略目标。（）通过自上而下地识别企业目标、企业过程和数据，然后对数据进行分析，自下而上地设计信息系统。A关键成功因素法B，战略目标集转化法A企业信息分析与集成法B，投资回收法答案：B3c．征费法D，零线预算法c．企业系统规划法D．阶石法客户关系管理CRM令客户关系管理CRM以客户为中心提高客户满意度、增加客户的忠诚度 ^ 集成化的信息管理系统，它存储了企业现有和潜在客户的信息CRM是一 | 且对这些信息进行自动的处理从而产生更人性化的市场管理策略。令CRM涵盖的要素主要有：第一，CRM以信息技术为手段，但是CRM绝不仅仅是某种信息技术的应用，它更疋种以客户为中心的商业策略，CRM注重的是与客户的交流，企业的经营是以客户为中心，而不是传统的以产品或以市场为中心。第二，CRM在注重提高客户的满意度的同时定要把帮助企业提高获取利润的能力作为重要指标。第三，CRM的实施要求企业对其业务功能进行重新设计并对工作流程进行重组(BPR)，将业务的中心转移到客户，同时要针对不同的客户群体有重点地采取不同的策略

## 第 18 页

3令CRM系统的主要模块包括销售自动化、营销自动化、客户服务与支持、商业智客户关系管理CRM3厶匕的功能令客户服务：是CRM的关键内容，对客户提供的服务，可以提高客户忠诚度。0市场营销：包括商机产生、商机获取和管理、商业活动管理和电话营销等；售人员与潜在客户的互动行为、将潜在客户发展为真正客户并保持其忠诚度是使企业赢利的核心因素。0共享的客户资料库：是企业的一种重要信息资源，将市场营销和客户服务连接起来。也是CRM的基础和依托。令分析能力：CRM的一个重要方面在于它具有使客户价值最大化的分析能力。对上述获取的资料库进行分析。0市场营销和客户服务是CRM的支柱性功能。客户关系管理CRM0一个有效的CRM解决方案应该具备以下要素畅通有效的客户交流渠道（触发中心）。对所获信息进行有效分析（挖掘中心）。CRM必须能与ERP很好地集成令CRM的实现过程客户服务与支持，即通过控制服务品质以赢得顾客的忠诚度。客户群维系，即通过与顾客的交流实现新的销售商机管理，即利用数据库开展销售。

## 第 19 页

44供应链管理SCM0供应链管理．是一种集成的管理思想和方法，是在满足服务水平要求的同时，为了使系统成本达到最低而采用的将供应商、制造商、仓库和商店有效地结合成一体来生产商品，有效地控制和管理各种信息流、资金流和物流把正确数量的商品在正确的时间配送到正确的地点的一套管理方法。（1）以客户为中心SCM追求的目标首先是满足客户的需求，衡量SCM绩效的最重要的指标就是客户满意度（2）集成化管理。SCM的本质在于集成化管理。（3）扩展性管理。现代的SCM使传统的企业向扩展性企业发展。（4）合作管理。SCM非常强调企业之间的合作，打破传统的封闭的经营意识，通过供应链中各个节点企业之间建立起新型的合作关系（5）多层次管理。包括公司战略层次、战术层次和作业层次上的活动，主要目标是通过系统的观占对多个职能和各个层次的供应商进行整合。供应链管理SCM0供应链节点．供应商、制造商、分销商、零售商、仓库、配送中心、客户等。0每个企业内部都有一条或者几条供应链，每个企业也都处于一条供应链的某个节点中，SCM要注意的就是供应网络的构造，处于供应链中的企业是利益共同体，如何实现协作运营。SCM包括计划、采购、制造、配送、退货五大基本内容。0计划：这是SCM的策略部分，企业需要有一个策略来管理所有的资源以满足客户对产品的需求。好的计划是建立一系列的方法监控供应链。令采购：选择能为企业提供产品和服务的供应商令制造：安排生产、测试、打包和准备送货所需的活动，是供应链中测量内容最多的部分。0配送：即物流，是调整用户的订单收据、建立仓库网络、拍递送人员提货并送货、建立产品计价系统、接收付款。0退货．是供应链中的问题处理部分

## 第 20 页

考试真题ERP(EnterpriseResourcePlanning)是建立在信息技术的基础上，利用现代企业的先进管理思想，对企业的物流、资金流和（）流进行全面集成管理的管理信息系统，为企业提供决策、计划、控制与经营业绩评估的全方位和系统化的管理平台。在ERP系统中，（）管理模块主要是对企业物料的进、出、存进行管理。（20）A产品B．人力资源（21）A库存B，物料答案：（20）c（21）Ac．信息D．加工c，采购D，销售供应链中的信息流覆盖了从供应商、制造商到分销商，再到零售商等供应链中的所有环节，其信急流分为需求信息流和供应信息流，（）属于需求信息流，（）属于供应信息流。（18）A.库存记录B．生产计划c．商品入库单D．提货发运单（19）A客户订单B．采购合同．完工报告单D，销售报告答案：（18）B（19）c需求信息（如客户定单、生产计划、采购合同等）。供应信息（如入库单、完工报告单、库存记录、可供销售量、提货发运单等）。考试真题在客户关系管理(CRM)系统将市场营销的科学管理理念通过信息技术的手段集成在软件上，能够帮助企业构建良好的客户关系。以下关于CRM系统的叙述中，错误的是（5）。A、销售自动化是CRM系统中最基本的模块营销自动化作为销售自动化的扩充，包括营销计划的编制和执行、计划结果分析c、CRM系统能鸲与ERP系统在财务、制造、库存等环节进行连接，但两者关系相对松散，一般不会形成闭环结构D、客户服务与支持是CRM系统的重要功能。目前，客户服务与支持的主要手段是通过呼叫中心和互联网来实现 〖 答案 〗 c 〖 解析 〗 CRM系统能与ERP系统在财务、制造、库存等环节进行连接，两者间会形成一定的闭环反馈结构（）不属于客户关系管理(CRM)系统的基本功能。m自动化销售B、自动化项目管理c、自动化市场营销D、自动化客户服务解析：CRM应用系统的实现还没有一个统一的标准，但是，合格的CRM系统至少需要包括以下几个比较基本的功能模块。（1）自动化的销售（2）自动化的市场营销（3）自动化的客户服务答案：B

## 第 21 页

88企业应用集成令企业应用集成EA | ，可以适用于大多数要实施电子商务的企业，以及企业之间的应用集成。（1）表示集成：即界面集成，是最原始的集成，黑盒集成。将多个信息系统的界面集成在一起，统一入口，为用户提供一个看上去统一，但是由多个系统组成的应用系统的集成，例如桌面。集成应用系统集成界面显示界面2应用子系统2显示界面《应用了系统1企业应用集成显示界面n-集成点应用子系统n（2）数据集成：白盒集成，把不同来源、格式、特点性质的数据在逻辑上或者物理上有机的集中，从而为企业提供全面的数据共享。如数据仓库。（3）控制集成（功能集成、应用集成）：黑盒集成，业务逻辑层次的集成以借助于远程过程调用或远程方法调用、面向消息的中间件等技术，将多个应用系统功能进行绑定，使之像一个实时运行的系统一样接受信息输入和产生数据输出，实现多个系统功能的叠加。如钉钉。表示层应用逻辑中间件己有应用数据表示层应用逻川集成点中间件已有用-集成点封式应用封装式应用数据数据集成示意图摔制集成示意图

## 第 22 页

8企业应用集成（4）业务流程集成：即过程集成，最彻底的、综合的集成，这种集成超越了数据和系统，由一系列基于标准的、统一数据格式的工作流组成。当进行业务流程集成时，企业必须对各种业务信息的交换进行定义、授权和管理，以便于改进操作、减少成本、提高响应速度。它包括应用集成、B2B集成、自动化业务流程管理、人工流程管理、企业门户，以及对所有应用系统和流程的管理和监控等。如电子购物网站一第三方支付平台一银行一物流等流程集成。考试真题EA | （企业应用集成）可以包括表示集成、数据集成、控制集成和业务流程集成等多个层次和方），适合于使用这种集成方式的情况是（面，下图所示的是（A表示集成c控制集成B数据集成D.业务流程集成A.要对多种信息源产生的数据进行综合分析和决策B为用户提供一个看上去统一，但是由多个系统组成的应用系c在现有的基于终端的应用系统上配置基于PC的用户界面D.当只有可能在显示界面上实现集成时答案：B己有应用数据表示层应用逻辑中间件一集成点封装式应用数据

## 第 23 页

88企业应用集成应用集成数据交换方式0共享数据库：在应用集成时，让多个应用系统通过直接共享数据库的方式，来进行数据交换，实时性强，可以频繁交互，属于同步方式；但是安全性、并发控制、死锁等问题突出。0消息传递：消息是软件对象之间进行交互和通信时所使用的一种数据结构，可以独立于软件平台而存在，适用于数据量小、但要求频繁、立即、可靠、异步地数据交换场合。0文件传输：是指在进行数据交换时，直接将数据文件传送到相应位置，让目标系统直接读取数据，可以一次性传送大量信息，但不适合频繁进行数据传送适用于数据量大、交换频度小、即时性要求低的情况。0企业集成平台集成平台是支持企业集成的支撑环境，包括硬件、软件、软件工具和系统过集成各种企业应用软件形成企业集成系统。由于硬件环境和应用软件的多样性，企业信息系统的功能和环境都非常复杂，因此，为了能鸲较好地满足企业的应用需求，作为企业集成系统支持环境的集成平台其基本功能主要有企业应用集成（1）通信服务它提供分布环境下透明的同步/异步通信服务功能，使用户和应用程序无需关心具体的操作系统和应用程序所处的网络物理位置，而以透明的函数调用或对象服务方式完成它们所需的通信服务要求。（2）信息集成服务它为应用提供透明的信息访问服务，通过实现异种数据库系统之间数据的交换、互操作、分布数据管理和共享信息模型定义（或共享信息数据库的建立），使集成平台上运行的应用、服务或用户端能够以一致的语义和接口实现对数据（数据库、数据文件、应用交互信息）的访问与控制。（3）应用集成服务它通过高层应用编程接口来实现对相应应用程序的访问些高层应用编程接口包含在不同的适配器或代理中，它们被用来连接不同的应用程序。（4）二次开发工具是集成平台提供的一组帮助用户开发特定应用程序（如实现数据转换的适配器或应用封装服务等）的支持工具，其目的是简化用户在企业集成平台实施过程中（特定应用程序接口）的开发工作。平台运行管理工具它是企业集成平台的运行管理和控制模块，丿、贝企业集成平台系统的静态和动态配置、集成平台应用运行管理和维护、事件管理和出错管理等。

## 第 24 页

8企业应用集成企业信息集成分为企业内部的信息集成和外部的信息集成两个方面。1．按集成内容，企业内部的信息集成一般可分为以下四个方面：技术平台的集成系统底层的体系结构、软件、硬件以及异构网络的特殊需求首先必须得到集成。（2）数据的集成为了完成应用集成和业务流程集成，需要解决数据和数据库的集成问题。数据集成的目的是实现不同系统的数据交流与共享，是进行其他更进一步集成的基础。（3）应用系统的集成疋头现不同系统之间的互操作，使得不同应用系统之间能够实现数据和方法的共享。它为进一步的过程集成打下了基础。（4）业务过程的集成使得在不同应用系统中的流程能够无缝连接，实现流程的协调运作和流程信息的充分共享。2企业外部的信息集成主要包括以下两个部分：（1）通过门户网站和互联网实现公众、社会团体、社会和客户的互动，实现企业内外部信息资源的有效交流和集成；（2）通过与合作伙伴信息系统的对接，建立动态的企业联盟，发展基于竞争合作机制的虚拟企业，重塑企业的战略模式和竞争优势。考试真题集成平台是支持企业信息集成的支撑环境，包括硬件、软件、软件工具和系统。集成平台的基本功能中，（）实现不同数据库系统之间的数据交换、互操作、分布数据管理和共享信息模型定义；（）能够为应用提供数据交换和访问操作，使各种不同的系统能够相互协作。A数据通信服务．信息集成服务c．应用集成服务D．操作集成服务A．数据通信服务B．信息集成服务c．应用集成服务D．操作集成服务答案：B企业信息集成按照组织范围分为企业内部的信息集成和外部的信息集成。在企业内部的信息集成中，（）实现了不同系统之间的互操作，使得不同系统之间能够实现数据和方法的共享：（）实现了不同应用系统之间的连接、协调运作和信息共享A技术平台集成B．数据集成c．应用系统集成D．业务过程集成A技术平台集成B，数据集成c．应用系统集成D，业务过程集成答案：c

## 第 25 页

9电子商务令电子商务分三个方面：电子商情广告、电子选购和交易；电子交易凭证的交换、电子支付与结算；网上售后服务等。令参与电子商务的实体有四类：顾客（个人消费者或集团购买）、商户（包括销售商、制造商和储运商）、银行（包括发卡行和收单行）及认证中心。令按照交易对象，电子商务模式包括：（1）B2B模式，企业对企业。（2）B2C模式，企业对消费者。（3）C2C，消费者对消费者。（4）020即0nlineT00ffline，含义是线上购买线下的商品和服务，实体店提货或享受服务。0电子商务的基础设施包括：网络基础设施、多媒体内容和网络出版的基础设施、报文和信息传播的基础设施、商业服务的基础设施。此外，技术标准，政策、法律等是电子商务系统的重要保障和应用环境。考试真题关于电子商务的描述，正确的是（）。A、团购网站、电话购物、网上书店属于现代电子商务概念B、某网站通过推广最新影讯信息及团购折扣活动促进影票销售，这种方式属于020模式c、某农产品在线交易网站，为某地区农产品公司和本地销售商提供线上交易和信息咨询等服务，这种方式属于模式D、消费者之间通过个人二手物品在线交易平台进行交易，这种商务模式属于B2C模式答案B电子商务系统中参与电子商务活动的实体包括（）。A客户、商户、银行和认证中心B．客户、银行、商户和政府机构c．客户、商户、银行和物流企业D客户、商户、政府和物流企业答案：A',
       category = '系统架构设计师', plan_date = @today + INTERVAL 8 DAY, status = 1, article_id = NULL
WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '架构学习卡片 08' OR title = '信息系统基础知识' OR plan_date = @today + INTERVAL 8 DAY);
INSERT INTO learn_card (bootcamp_id, title, summary, content, category, plan_date, est_minutes, status, order_num)
SELECT @archBc, '信息系统基础知识', '信息系统基础知识', '## 第 1 页

信息系统基础知识历年真题考情：本章节每年会考3分左右，超纲率也有50％。第二版更新：第二版教材里对应第3章，相较于之前做了比较大的改动，然后改版之后的跟历年真题考点也是牛头不对马嘴的，真的很迷惑啊。本章节内容会先按第二版教材顺序讲解最新知讠囗占然后根据历年真题考察情况保留一些老的视频考占至于每年超纲的内容，还是得通过每年直播讲真题来补充了。信息系统概述业务处理系统管理信息系统决策支持系统专家系统办公自动化系统企业资源规划典型信息系统架构模型信息系统概述信息化战略体系信息系统战略规划客户关系管理CRM供应链管理SCM企业应用集成电子商务0信息系统是由计算机硬件、网络和通信设备、计算机软件、信息资源、信息用户和规章制度纟且成的以处理信息流为目的的人机一体化系统0信息系统的5个基本功能输入、存储、处理、输出和控制。0信息系统的性质影响着系统开发者和系统用户的知识需求。 " 以计算机为基础 " 要求系统设计者必须具备计算机及其在信息处理中的应用知识。 " 人机交互 " 要求系统设计者还需要了解人作为系统组成部分的能力以及人亻乍为信息使用者的各种行为。0诺兰模型．信息系统进化的阶段模型。将计算机信息系统的发展道路划分为6个阶段1初始阶段：计算机刚进入企业时只作为办公设备使用，应用非常少一般仅用于财务部门。传播阶段：企业对计算机有了一定了解，想利用计算机解决工作中的问题，比如进行更多的数据处理，给管理工作和业务带来便利。会大幅度增加软件投入，盲目投入产生问题，效率低3控制阶段：从整体上控制计算机信息系统的发展，在客观上要求组织协调、解决数据共享问题信息系统呈现单点、分散的特点，系统和资源利用率不高是计算机管理变为数据管理的关踺4，集成阶段：在控制的基础上，企业开始重新进行规划设计，建立基础数据库，并建成统一的信息管理系统。使人、财、物等资源信息能够在企业集成共享，更有效地利用现有的《T系统和资源。5数据管理阶段：企业高层意识到信息战略的重要，信息成为企业的重要资源，企业的信息化建设也真正进入到数据处理阶段。使用统一平台，各部门、各系统基本实现资源整合和信息共享成孰阶段：信息系统己经可以满足企业各个层次的需求，从简单的事务处理到支持高效管理的决6，策。企业真正把 | T与里过程结合起来，将组织内部、夕卜部的资源充分整合和利用。

## 第 2 页

信息系统概述令信息系统的分类（低级到高级）1业务（数据）处理系统(TPS/DPS)．随着企业业务需求的增长和技术条件的发展，人们逐步将计算机应用于企业局部业务（数据）的管理，如财会管理、钅肖售管理物资管理和生产管理等，即计算机应用发展到对企业的局部事务的管理。里信息系统(MIS)：由人和计算机等纟且成的，能进行管理信息的收集、传输、存储、加工、维2．护和使用的系统。形成了对企业全局性的、整体性的计算机应用。能提供企业各级领导从事管理需要的信息，但其收集信息的范围还更多地侧重于企业内部3决策支持系统(DSS)·帮助决策者利用数据和模型去解决半结构化决策问题和非结构化决策问题的交互式系统。服务于高层决策的管理信息系统，按功能可分为专用、工具和生成器。4专家系统(ES)一个智能计算机程序系统，其内部含有某个领域具有专家水平的大量矩识与经驻，能够利用人类专家的知识和解决问题的方法来处理该领域的问题。5办公自动化系统(OAS)人机结合的综合性的办公事务管理系统或称办公事务处理系统。该系统将当代各种先进技术和设备应用于办公室的办公活动中，使办公活动实现科学化、自动化，以达到改善工作环境、最大限度地提高办公事务工作质量和工作效率。信息系统概述令目前企业主要使用的信息化系统主要有ERp系统（企业资源管理）、WMS系统（仓储管理系统）、MES系统（也称之为，即制造过程管理系统）和产品数据管理系统(PDM)。·系统：主要管理公司的各种资源，负责处理进销存、供应链、生产计划Mps、MRP计算、生产订单、管理刽十，是财务数据的强力支撑。·系统：主要包括库房货位管理，主要有收发料，通过扫码进出库，对库存进行库位、先进先出与盘点；栈板出货管控、库龄管理等内容，主要是立体仓库或大扌比量仓库数据需求。·MES系统：负责生产过程和生产过程中防呆、自动化设备集成，是各个客户审核的重点，是生产全流程管控，也有企业称之为，其实大同小异，但是它是生产过程、生产工艺、生产设备、自动化生产直接的核心。·PDM系统．管理研发阶段的物料、BOM、工程变更数据，负责产品数据为主。PDM系统是产品研发全过程管理，主要涉及协同研发等能力。

## 第 3 页

信息系统概述令信息系统的生命周期（产生、开发、运行、消亡）1．信息系统的产生阶段，也是信息系统的概念阶段或者是信息系统的需求分析阶段。这一阶段又分为两个过程，一是概念的产生过程即根据企业经营管理的需要，提出建设信息系统的初步想法；二是需求分析过程，即对企业信息系统的需求进行深入地调研和分析，并形成需求分析报告2，信息系统的开发阶段：最重要、关腱的阶段包括总体规划、系统分析、系统设计、系统实施和系统验收这5个阶段。（1）总体规划阶段。信息系统总体规划是系统开发的起始阶段，它的基础是需求分析。作用主要有：指明信息系统在企业经营战略中的作用和地位；指导信息系统的开发；优化配置和利用各种资源，包括内部资源和夕卜部资源。总体规划产出包括信息系统的开发目标、信息系统的总体架构、信息系统的组织结构和里流程、信息系统的实施计划、信息系统的技术规范等。（2）系统分析阶段。目标是为系统设计阶段提供系统的逻辑模型。以企业的业务流程分析为基础，规划即将建设的信息系统的基本架构，它是企业的管理流程和信息流程的交汇点。内容主要包括一织结构及功能分析、业务流程分析、数据和数据流程分析、系统初步方案等。信息系统概述（3）系统设计阶段。根据系统分析的结果，设计出信息系统的实施方案。主要内容包括系统架构设计、数据库设计、处理流程设计功能模块设计、安全控制方案设计、系统组织和队伍设计、系统管理流程设计等。（4）系统实施阶段。将设计阶段的结果在计算机和网络上具体实现，也就是将设计文本变成能在计算机上运行的软件系统。由于系统实施阶段是对以前的全部工作的检验，因此，系统实施阶段用户的参与特别重要。系统实施阶段以后，用户逐步变为系统的主导地位。伟）系统验收阶段。信息系统实施阶段结束以后，系统就要进入试运行。通过试运行，系统性能的优劣以及是否做到了用户友好等问题都会暴露在用户面前，这时就进入了系统验收阶段。3．信息系统的运行阶段：当信息系统通过验收，正式移交给用户以后，系统就进入了运行阶段统维护包括即排错性维护、适应性维护、完善性维护和预防性维护。生信息系统的氵肖亡阶段：在信息系统建设的初期企业就应当注意系统的消亡条件和时机，以及由此而花费的成本。0信息系统建设的原则：高层里人员介入原贝刂、用户参与开发原则、自顶向下规划原则、工程化原则、其他原则（创新性，整体性，发展性，经济性等）

## 第 4 页

信息系统概述0信息系统开发方法1．结构化方法。结构是指系统内各个组成要素之间的相互联系、相互作用的框架。结构化方法是一种传统的信息系统开发方法，由结构化分析(SA)、结构化设计(SD)和结构化程序设计(sp)部分有机组合而成，其精髓是自顶向下、逐步求精和模块化设计0结构化方法的主要特点（1）开发目标清晰化。结构化方法的系统开发遵循“用户第一 " 的原则。（2）开发工作阶段化。每个阶段工作完成后，要根据阶段工作目标和要求进行审查，这使各阶段工作有条不紊地进行，便于项目管理与控制。（3）开发文档规范化。结构化方法每个阶段工作完成后，要按照要求完成相应的文档，以保证各个工作阶段的衔接与系统维护工作的遍历。（4）设计方氵去结构化。在系统分析与设计时，从整体和全局考虑，自顶向下地分解；在系统实现时，根据设计的要求，先编写各个具体的功能模块，然后自底向上逐步实现整个系统。令结构化方法的不足和局限按顺序经历各个阶段，直到实施阶段结束后，用户才能使用系统。（1）开发周期长难以适应需求变化·不适用于需求不明确或经常变更的项目。（3）很少考虑数据结构结构化方法是一种面向数据流的开发方法，很少考虑数据结构。令结构化方氵去一般利用图形表达用户需求，常用工具有数据流图、数据字典、结构化语言、判定表以及判定树等。信息系统概述2．原型化方法。也称为快速原型法，或者简称为原型法。它是一种根据用户初步需求，利用系统开发工具，快速地建立一个系统模型展示给用户，在此基础上与用户交流，最终实现用户需求的信息系统快速开发的方法。0按是否实现功能分类：分为水平原型（行为原型，功能的导航）、垂直原型（结构化原型，实现了部分功能）。0按最终结果分类：分为抛弃式原型、演化式原型。0原型法可以使系统开发的周期缩短、成本和风险降低、速度加快，获得较高的综合开发效益0原型法是以用户为中心来开发系统的，用户参与的程度大大提高，开发的系统符合用户的需求，因而增加了用户的满意度，提高了系统开发的成功率0由于用户参与了系统开发的全过程，对系统的功能和结构容易理解和接受，有利于系统的移交，有利于系统的运行与维护0原型法的不足之处：开发的环境要求高。里水平要求高0由以上的分析可以看出，原型法的优点主要在于能更有效地确认用户需求。从直观上来看，原型法适用于那些需求不明确的系统开发。事实上，对于分析层面难度大、技术层面难度不大的系统，适合于原型法开发。

## 第 5 页

信息系统概述3．面向对象方法。面向对象(oo)方法认为，客观世界是由各种对象组成的，任何事物都是对象，每一个对象都有自己的运动规律和内部状态，都属于某个对象类，是该对象类的一个元素。复杂的对象可由相对简单的各种对象以某种方式而构成，不同对象的组合及相互作用就构成了系统。令使用oo方法构造的系统具有更好的复用性，其关踺在于建立一个全面、合理、统一的模型。令00方法也划分阶段，但其中的系统分析、系统设计和系统实现三个阶段之间已经没有继隙也就是说，这三个阶段的界限变得不明确，某项工作既可以在前一个阶段完成，也可以在后一个阶段完成；前 | 阶段工作做得不够纟田，在后一个阶段可以补充。令面向对象方法可以普遍适用于各类信息系统的开发0面向对象方法的不足之处：必须依靠一定的面向对象技术支持在大型项目的开发上具有一定的局限性，不能涉足系统分析以前的开发环节。0当前，一些大型信息系统的开发，通常是将结构化方氵去和oo方氵去结合起来。首先，使用结构化方法进行自顶向下的整体划分；然后，自底向上地采用oo方法进行开发。因此，结构化方氵去和oo方法仍是两种在系统开发领域中相互依存的、不可替代的方法。信息系统概述4．面向服务的方法。面向服务(service-oriented，so）的方法：进一步将接口的定义与实现进行解耦，则催生了服务和面向服务(service-oriented，(o)的开发方法。0从应用的角度来看，组织内部、组织之间各种应用系统的互相通信和互操作性直接影响着组织对信息的掌握程度和处理速度。如何使信息系统快速响应需求与环境变化，提高系统可复用性、信息资源共享和系统之间的互操作性，成为影响信息化建设效率的关健问题，而so的思维方式恰好满足了这种需求。

## 第 6 页

业务处理系统TPS令又可称为电子数据处理系统(EDP)最初级形式的信息系统。针对管理中具体的事务（如财会、销售、库存等）来辅助管理人员将所发生的数据进行记录、传票、记账、统计和分类，并制成报表等活动，为经营决策提供有效信息的基于计算机的信息系统。令由于TPS的主要功能就是对企业里中日常事务所发生的数据进行输入、处理和输出因此，TPS的数据处理周期由5个阶段构成：数据输入、数据处理、数据库的维护、文件报表的生成和查询处理1．数据输入。主要解决如何将企业经营活动中产生的大量原始数据准确、迅速地输入到计算机系统中并存储起来，这是信息系统进行信息处理的 " 瓶颈 " 。因此，数据的输入方式和进度是这个阶段的关踺问题。常见的数据输入方式有3种，即人工、自动及二者结合。2数据处理。TPS中常见的数据处理方式有两种，一种是批处理方式（将事务数据积累到一段时间后进行定期处理）；另一种是联机事务处理方式(OLTP,实时处理）。3数据库的维护。一个组织的数据库通过来更新，以确保数据库中的数据能及时、正确地反映当前最新的经营状况，因此数据库的维护是的一项主要功能。对数据库的访问形式基本有4种：检索、修改、存入和删除。业务处理系统TPS4．文件报表的产生。的输出就是为终端用户提供所需的有关文件和报表，这些文件和报表根据其用途不同可分为：行动文件（该文件的接收者持有文件后可进行某项事务处理）、信息文件（类文件向其持有者表明某项业务己发生了）、周转文件（交给接受者之后通常还要返回到发送者手5，查询处理。Tps支持终端用户的批次查询或联机实时查询典型的查询方式是用户通过屏幕显示获得查询结果。0特点：是其他类型信息系统的信息产生器，企业在推进全面信息化的过程中往往是从开发TPS入手的。许多是处于企业系统的边界它是将企业与夕卜部环境联系起来的 " 桥梁 " 。因此，Tps性能的好坏将直接影响着组织的整体形象，是提高企业市场竞争力的重要因素。由于面对的是纟吉构化程度很高的管理问题，因此可以采用结构化生命周期法来进行开发。

## 第 7 页

管理信息系统M丨s令由业务处理系统发展而成的，是在TPS基础上引进大量管理方法对企业整体信息进行处理并利用信息进彳页测、控制、计划、辅助企业全面管理的信息系统。令里信息系统由四大部件组成，即信息源、信息处理器、信息用户和信息管理者令根据各部件之间的联系可分为开环（不收集外部信息不反馈）和闭环（不断收集信息反馈调整）。0根据处理的内容及决策的层次来看，我们可以把管理信息系统看成一个金字塔式的结构。分为战略计划、管理控制和运行控制3层令管理信息系统的功能职能的完成往往是通过 " 过程 " 实现，过程是逻辑上相关活动的集合而往往把管理信息系统的功能结构表示成功能一过程结构，如下图。主计划指令性计划订货3预测2订货服务4主生产计划细计划10采购及进货5库存管理6制造活动计划执行计划7发出工作令库房安排8工厂监督9包装运出各子系统成本计划与控制工程技术与生产数据管理管理信息系统M丨s0管理信息系统的组成（用功能/层次矩阵表示）工厂维护（1）销售市场子系统。它包括销售和推销，在运行控制方面包括雇用和训练销售人员、钅肖售和推销的日常调度，还包括按区域、产品、顾客钅肖售数量的定期分析等。（2）生产子系统。它包括产品设计、生产设备计划、生产设备的调度和运行、生产人员的雇用和训练、质量控制和检查等。（3）后勤子系统。它包括采购、收货、库存控制和分发。（4）人事子系统。它包括雇用、培训、考核记录、工资和解雇等。（5）财务和会计子系统。财务的目标是保证企业的财务要求，并使其花费尽可能的低；会计则是把财务业务分类、总结，填入标准财务报告，准备预算、成本数据的分析与分类等。（6）信息处理子系统。该系统的作用是保证企业的信息需要。典型的任务是处理请求、收集数据、改变数据和程序的请求、报告硬件和软件的故障及规划建议等。（7）高层管理子系统。为高层领导服务。业务包括查询信息和支持决策，编写文件和信件，向公司其他部门发送指令。销售生后人财务信息高层市场产勤事会计处理管理战略计划管理控制运行控制业务处理

## 第 8 页

决策支持系统DSS应当是一个交互式的、灵活的、适应性强的基于计算机的信息系统，能够为解决非结构化管理问题提供支持以改善决策的质量。基本模式反映的形式及其与 " 真实系统 " 、人和夕卜部环境的关系，如图所示。其中+DSS的理者处于核心地位，运用自己的知识和经验，结合决策支持系统提供的支持，对其管理的 " 真实系统 " 进行决策。0的两种基本结构形式是两库结构和基于知识的结构，实际中的由这两种基本结构通过分解或增加某些部件演变而来。两库结构由数据库子系统、模型库子系统和对话子系统形成三角形分布的结构．决策问题管理者操作实系决策与个人的行为有关的信息处理数据MIS信息外部信息协助人员响应对话子系统用户数据库子系统对话子系统模型库子系统数据库了系统模型库子系统决策支持系统DSS0决策支持系统的总体功能是支持各种层次的人们进行决策。具体可细分为．（1）决策支持系统用来整理和提供本系统与决策问题有关的各种数据。（2）决策支持系统要尽可能地收集、存储和及时提供与决策有关的夕卜部信息。（3）决策支持系统能及时收集和提供有关各项活动的反馈信息。（4）决策支持系统对各种与决策有关的模型具有存储和管理的能力。（5）决策支持系统提供对常用的数学方法、统计方法和运筹方法的存储和管理。（6）决策支持系统能对各种数据、模型、方法进行有效管理，为用户提供查找、变更、增加、删除等操作功能。（7）决策支持系统运用所提供的模型和方法对数据进行加工，并得出有效支持决策的信息。（8）决策支持系统具有人一机对话接口和图形加工、输出功能，不仅用户可以对所需要的数据进行查询，而且可以输出相应的图形。（9）决策支持系统应能支持分布使用方式，提供有效的传输功能，以保证分散在不同地点的用户能共享系统所提供的模型、方氵去和可共享的数据0决策支持系统的特点（1）决策支持系统面向决策者。（2）决策支持系统支持对半结构化问题的决策。（3）决策支持系统的作用是辅助决策者、支持决策者。（4）决策支持系统体现决策过程的动态性。（5）决策支持系统提倡交互式处理。

## 第 9 页

决策支持系统DSS0决策支持系统的组成1．数据的重组和确认。与决策支持系统相关的数据库的问题是，获得正确的数据井且可用理想的形式操亻乍这些数据。这个问题可以通过数据仓库的概念解决。2．数据字典的建立。数据仓库是一 ^ 与作业层系统分离存在的数据库。通过对数据仓库的存取，管理者可以做出以事实为根据的决策来解决许多业务问题。3．数据挖掘和智能体。一旦建成数据仓库，管理者们需要运用工具进行数据存取和查询，使用的工具称为智能体。数据挖掘的结果类型包括：（1）联合：扌巴各个事件联系在一起的过程。例如，将学生们经常同时选修的两门课程联系起来，以便这两门课程不被安排在同一时间。（2）定序：识别模式的过程。例如，识别学生们多个学期课程的次序。（3）分类：根据模式组织数据的过程。例如，以学生完成学业的时间（4年以内，4年以上）为标准分成几个小组。（4）聚类：推导特定小组与其他小组相区分的判断规则的过程。例如，通过兴趣、年龄、工作经验来划分学生。4．模型建立。模型管理的目的就是帮助决策者理解与选择有关的现象建立模型的方法有穷枚举法、算法、启发式和模拟法。专家系统ES令基于知识的专家系统简称为专家系统，是人工智能的一个重要分支。专家系统的能力来自于它所拥有的专家知识，知识的表示及推理的方氵去则提供了应用的机理。令专家系统不同于传统的应用程序和其他类型的人工智能问题求解程序。主要表现在以下5个方面。（1）专家系统属于人工智能范畴，其求解的问题是半结构化或非结构化问题。（2）专家系统模拟的是人类专家在问题领域的推理，而不是模拟问题领域本身。（3）专家系统由3个要素纟且成：描述问题状态的综合数据库、存放启发式经验知识的知识库和对知识库的知识进行推理的推理机三要素分别对应数据级、知识库级和控制级三级知识，而传统应用程序只有数据和程序两级结构。（4）专家系统处理的问题是实际的问题，而不是纯学术的问题。（5）从求解手段来看，专家系统专用性强，通用性差0人工智能(AI)旨在利用机械、电子、光电或生物器件等制造的装置或机器模仿人类的智能0研究的重点放在开发具有智能行为的计算机系统上，智能行为表现出以下5个特点。（1）从过去的事件或情形中汲取经验，并将从经验中得到的知识应用于新的环境和场景。（2）具有在缺乏重要信息时解决问题的能力。（3）具有处理和操纵各种符号、理解形象化图片（图像）的能力。（4）想象力和创造力（5）善于启发令人工智能是一个极为广泛的领域，AI的主要分支有专家系统、机器人技术、视觉系统、自然语言处理、学习系统和神经网络等。

## 第 10 页

专家系统ES令专家系统的特点．超越时间限制、操作成本低廉、易于传递与复制、处理手段一致（不会因人而异）、善于克服难题、适用特定领域。令专家系统的组成1知识库。用来存放系统求解实际问题的领域知识。知识库中的知识可分成两类：一类为事实性知另一类是启发性知识综合数据库。是专家系统在执行与推理过程中用以存放所需要和产生的各种信息的工作存储器2．因此，综合数据库又叫动态知识库，其内容在系统运行过程中是不断变化的。相应地扌巴专家系统的知识库称为静态知识库。二者一起构成完整知识库3推理机。推理机和知识库一起构成专家系统的核心。推理机也被称为控制结构或规则解释器，通常包括推理机制和控制策略，是一组用来控制系统的运行、执行各种任务、根据知识库进行各种搜索和推理的程序模块。4知识获取。主要有两方面功能：一是知识的编辑和求精，二是知识自学习5解释程序。是面向用户服务的，负责解答用户提出的各种问题6人机接口。通常包括两部分：一部分是专家系统与用户的接口另一部分是专家系统与领域专家和知识工程师的接口办公自动化系统OAS专家知识获取知识库用户人一机接口咨询建议推理机（专家系统核心）0办公自动化就是办公信息处理手段的自动化。OAS要解决的是包括数据、文字、声音、图像等信息的一体化处理问题。从本质上讲，办公自动化就是以先进的科学技术为基础，利用有关办公自动化设备协助办公人员管理各项办公信息，主要利用资源以提高办公效率和办公质量。计算机技术、通信技术、系统科学和行为科学是它的4大支柱。其中以行为科学为主导，系统科学为理论基础，结合运用计算机技术和通信技术令OAS的主要功能1．事务处理完成办公部分内的大量繁琐事情，又称为事务办公系统，分为单机处理系统和多机处理系统（通信、信息共享）。2．信息管理对信息流的控制里主要包括信息的收集、加工、传递、交流、存取、提供、分析、判断、应用和反馈那些办公人员的综合性工作。可称为管理型办公系统它能将事务型办公系统中各项孤立的事务处理通过信息交换和共享资源联系起来，获得准确、快捷、及时、优质的功效。管理型办公系统是一种分布式的处理系统，具有计算机通信和网络功能。3黼助决策。可称为决策型办公系统，以经理型办公系统提供的大量信息作为决策工作的基础，建立起能综合分析、预测发展、判断利弊的计算机可运行的决策模型，根据原始数据信息，自动做出比较符合实际的决策方案。令办公自动化系统的组成．计算机设备、办公设备、数据通信及网络设备、软件系统

## 第 11 页

企业资源规划ERP令企业资源规划是指建立在信息技术基础上，以系统化的管理思想，为企业提供决策和运营手段的管理平台。ERp系统是将企业所有资源进行集成整合，并进行全面、一体化管理的信息系统。0演变过程：物料需求计划（物料单系统）一一制造资源计划（增加库存、分销等）一一企业资源计划（打通了供应链，加入财务、人力资源、钅肖售管理等）。令企业有三大资源：物流（物流里）、资金流（财务里）、信息流（生产控制管理）、现在一般认为人力资源（人力资源管理）是企业第四大资源。企业的资源计划可从下面三点来理解：0管理思想：ERp首先是一种管理思想，将企业资源分类管理，是管理思想的变革。令软件产品：其次，ERP是个软件产品，为企业用户提供一体化的解决方案，不是买来直接用的，需要个性化的开发和部署。0里系统：ERp最后是一个管理系统，存在众多的子系统，这些子系统有统一的规划，是互联互通的，便于事前事中监控。企业资源规划ERP令的结构生产预测。市场需求是企业生存的基础，在中首先需要对市场进行较准确的预测。预测主要用于计划，在的5个层次的计划中，前3个层次计划，即经营计划、生产计划大纲和主生产计划的编制都离不开预测。销售管理（计划）。销售管理主要是针对企业的销售部门的相关业务进行里。综合信息经营管理生产预测销售管理财务管理成本管理基本数据主生产计划厂级生产计划采购管理客户关系管理供应链管理设备管理生产管理工具管理质量管理分销资源管理车间作业计划人事管理库存管理

## 第 12 页

企业资源规划ERP经营计划（生产计划大纲）。是根据经营计划的生产目标制定的，是对企业经营计划的细化用以描述企业在可用资源的条件下，在一定时期中的产量计划。主生产计划。是对企业生产计划大纲的细化，说明在一定时期内的下计划：生产什么，生产多少和什么时候交货。主生产计划的编制以生产大纲为准，其汇总结果应当等同于生产计划大纲物种需求计划。物料需求计划是对主生产计划的各个项目所需的全部制造件和全部采购件的网络支十划和时间进度计划。它根据主生产计划对最终产品的需求数量和交货期，推导出构成产品的零部件及材料的需求数量和需求时期，再导出自制零部件的制作订单下达日期和采购件的采购订单发送日期，并进行需求资源和可用能力之间的进一步平衡能力需求计划。是对物料需求计划所需能力进行核算的一种计划管理方法。旨在通过分析比较的需求和企业现有生产能力，及早发现能力的瓶颈所在，为实现企业的生产任务而提供能力方面的保障。车间作业计划。是在MRP所产生的加工制造订单（即自制零部件生产计划）的基础上，按照交货期的前后和生产优先级选择原则以及车间的生产资源情况（如设备、人员、物料的可用性、加工将零部件的生产计划以订单的形式下达给适当的车间能力的大小等）企业资源规划ERP采购与库存里。采购与库存管理是的基本模块，其中采购管理模块是对采购工作，即从耒购订单产生至货物收到的全过程进行组织、实施与控制，库存管理模块则是对企业物料的进、出、了进行管理。质量与设备里。质量里贯穿于企业管理的始终。设备管理是指依据企业的生产经营目标，通过一系列的技术、经济和组织措施，对设备寿命周期内的所有设备物资运动形态和价值运动形态进行的综合管理10）财务管理。会计工作是企业管理的重要组成部分，是以货币的形式反映和监督企业的日常经济活动，并对这些经济业务的数据进行分类、汇总，以便为企业管理和决策提供必要的信息支持。企业财务管理是企业会计工作和活动的统称11）有关扩展应用模块。如客户关系管理、分钅肖资氵原管理、供应链管理和电子商务等。这几个扩展模块本身也是一 ^ 独立的系统，在市场上它们常作为独立的软件产品进行出售和实施。0ERP的功能：支持决策的功能、为处于不同行业的企业提供有针对的 | T解决方案、从企业内部的供应链发展为全行业和跨行业的供应链

## 第 13 页

典型信息系统架构模型令政府信息化和电子政务令电子政务实质上是对现有的、工业时代形成的政府形态的一种改造，即利用信息技术和其他相关技术，将其管理和服务职能进行集成，在网络上实现政府组织结构和工作流程优化重组，超越时间、空间与部门分隔的制约，实现公务、政务、商务、事务的一体化管理与运行。电子政务主要包括3个组成部分．（1）政府部门内部的电子化和网络化办公。（2）政府部门之间通过计算机网络进行的信息共享和实时通信。（3）政府部门通过网络与居民之间进行的双向信息交流。令电子政务的内容．G2G、G2B、G2C、B2G、C2G0电子政务在世界范围内的发展有2个主要的特征：第1个特征是以互联网为基础设施，构造和发展电子政务。第2个特征是，就电子政务的内涵而言，更强调政府服务功能的发挥和完善包括政府对企业、对居民的服务以及政府各部门之间的相互服务。0电子政务的发展大致经历了4个阶段：起步阶段、政府与用户单向互动、政府与用户双向互动、网上事务处理。0电子政务的应用领域：面向社会、政府部门之间、政府部门内部的各类应用系统、涉及政府部门内部的各类核心数据的应用系统、政府电子化采购、电子社区。典型信息系统架构模型0企业信息化和电子商务0企业信息化就是企业利用现代信息技术，通过信息资源的深入开发和广泛利用，实现企业生产过程的自动化、里方式的网络化、决策支持的智能化和商务运营的电子化，不断提高生产、经营、管理、决策的效率和水平，进而提高企业经济效益和企业竞争力的过程。0企业信息化的具体目标是优化企业业务活动，使之更加有效，它的根本目的在于提高企业竞争能力使得企业具有平稳和有效的运作能力，对紧急肩况和机会做出快速反应，为企业内外部用户提供有价值的信息。包括技术创新、管理创新和制度创新0企业信息化一定要建立在企业战略规划基础之上，以企业战略规划为基础建立的企业里模式是建立企业战略数据模型的依据。令企业信息化就是技术和业务的融合。需要从3个层面来实现。（1）企业战略的层面。必须对企业目前的业务策略和未来的发展方向作深入分析。达到战略上的融口。（2）业务运作层面。针对企业所确定的业务战略，通过分析获得实现这些目标的关踺驱动力和实现这些目标的关键流程（3）管理运作层面。虽然这一层面从价值链的角度上来说，是属于辅助流程，但它对企业日常管理的科学性、高效陸是非常重要的。除了提出应用功能的需求外，还必须给出相应的信息技术体系，这些将确保管理模式和组织架构适应信息化的需要。

## 第 14 页

典型信息系统架构模型0企业战略数据模型分为数据库模型和数据仓库模型数据库模型用来描述日常事务处理中数据及其关系；数据仓库模型则描述企业高层管理决策者所需信息及其关系。令企业信息化方法（1）业务流程重构方法。对企业的组织结构和工作方法进行 " 彻底的、根本性的 " 重新设计。（2）核心业务应用方法。任何一家企业，要想在市场竞争的环境中生存发展，都必须有自己的核心业务。围绕核心业务应用计算机技术和网络技术是很多企业信息化成功的秘诀。（3）信息系统建设方法。对大多数企业来说，建设信息系统是企业信息化的重点和关踺。因此，信息系统建设成了最具普遍意义的企业信息化方法。（4）主题数据库方法。主题数据库就是面向企业业务主题的数据库，也就是面向企业的核心业务的数据库。资源管理方法。目前，流行的企业信息化的资源管理方法有很多，最常见的有企业资源计划(ERP)、供应链管理(SCM)等。人力资本投资方法。人力资本与人力资源的主要区另刂是人力资本理论把一部分企业的优秀员工看作是一种资本，能够取得投资收益。人力资本投资方氵去特别适用于那些依靠智力和知识而生存的企业。6信息化战略体系0企业战略规划利用机会和威胁评价现在和未来的环境，用优势和劣势评价企业现状，进而选择和确定企业的总体和长远目标，制定和抉择实现目标的行动方案。0信息系统战略规划关注如何通过信息系统来支撑业务流程的运作，进而实现企业的关键业务目标，其重点在于对信息系统远景、组成架构、各部分逻辑关系进行规划。单个系统开发企业战划BSP.SST、SCF企业信息化战略规划信息系统战规划方法ISSP战略数据规划方法SDP需求分析架构设计概要设计详细设计信息工程方法系统分析系统设计系统实施系统验收

## 第 15 页

6信息化战略体系令信息技术战略规划：通常简称为《T战略规划，是在信息系统规划的基础上支撑信息系统运行的硬件、软件、支撑环境等进行具体的规划，它更关心技术层面的问题。令信息资源规划是在以上规划的基础上，为开展具体的信息化建设项目而进行的数据需求分析、信息资源标准建立、信息资源整合工作令系统规划：单个项目的立项分析，是信息系统生命周期的第一个阶段，期任务是对企业的环境、目标及现有系统的状况进行初步调查，根据企业目标和发展战略，确定信息系统的发展战略，对建设新系统的需求做出分析和预测，同时考虑建设新系统所受的各种约束，研究建设新系统的必要性和可能性。考试真题电子政务是对现有的政府形态的一种改造，利用信息技术和其他相关技术，将其管理和服务职能进行集成，在网络上实现政府组织结构和工作流程优化重组。与电子政务相关的行为主体有三个，即政府、（）及居民。国家和地方人囗信息的采集、处理和利用，属于（）的电子政务活动。A.部门B.企（事）业单位A政府对政府B，政府对居民答案BAc．管理机构D．行政机关c．居民对居民D，居民对政府企业信息化规划是一项长期而艰巨的任务，是融合企业战略、管理规划、业务流程重组等内容的综合规划活动。其中（）战略规划是评价企业现状，选择和确定企业的总体和长远目标，制定和抉择实现目标的行动方案；（）战略规划关注的是如何通过信息系统来支撑业务流程的运作，进而实现企业的关键业务目标；（）战略规划对支撑信息系统运行的硬件、软件、支撑环境等进行具体的规划。（19）A信息资源B企业（20）A.信息系统B.企业技术（21）A信息资源B信息系统答案（19）B（20）A（21）CC.企业行动C.业务流程c信息技术D.业务D.业务指标D.信息环境

## 第 16 页

7信息系统战略规划个企业信息系统的战略规划可分为下面三个阶段．第一阶段以数据处理为核心围绕职能部门需求以企业内部M丨S为核心围绕企业整体需求第三阶段综合考虑企业内夕卜环境以集成为核心，围绕企业战略需求7·信息系统战略规划第一阶段：以数据处理为核心，围绕职能部门需求一（U矩阵战略集合转化法（SST）一企业模型建立、主题数据库信皂裁略规划、业务领域分析系统没计、系统构建战略栅格法（SG）价值链分析法（VCA）战略一致性模型〈SAM）0企业系统规划法BSP自上而下地识别企业目标、企业过程和数据，然后对数据进行分析，自下而上地设计=系统。重视数据的创建和使用，以数据的创建和使用归类，提供一个信息系统规划，建立CU矩阵（创建使用矩阵）0关键成功因素法CSF重视关键因素，每个企业在某阶段都有关键因素，抓住关键信息。0战略集合转化法SST：将企业的战略信息（环境、目标等）收集起来，当成一个“信息集合”并且转换为信息系统的战略信息全方位的注重企业的战略信息。第二阶段：以企业内部M（管理信息系统）为核心，围绕企业整体需求0战略数据规划法SDP．强调建立企业模型和主题数据库（重点和关键，是面向业务主题，整个企业的），数据类基本上是稳定的，而业务和流程是多变的0信息工程法0第一次提出以工程的方法来建立信息系统，。、工程是面向企业计算机信息系统建设，以数据为中心的开发方法。信息工程方法认为，与企业的信息系统密切相关的三要素是：企业的各种信息、企业的业务过程和企业采用的信息技术。信息工程自上而下地将整个信息系统的开发过程划分为四个实施阶段，分别是信息规划阶段、业务领域分析阶段、系统设计阶段和系统构建阶段。0战略栅格法SG，建立一个2*2的矩阵，每个矩阵元素代表过程对类的创建和使用等。栅格即划分矩阵。第三阶段综合考虑企业内外环境，以集成为核心，围绕企业战略需求0价值链分析法VCA：将所有对企业有影响的信息作为一个个活动，其都有可能对企业造成增值，分析其中对企业增值最大的信息0战略一致性模型SAM保证企业战略和信息系统战略要一致。

## 第 17 页

考试真题在综合考虑企业内外环境，以集成为核心，围绕企业战略需求进行信息系统规划时，适合于采用的方法是（）。A．战略栅格法B．价值链分析法c．信息工程法D．战略集合转化法答案：B用于管理信息系统规划的方法有很多，其中（）将整个过程看成是一个“信息集合 " ，并将组织的战略目标转变为管理信息系统的战略目标。（）通过自上而下地识别企业目标、企业过程和数据，然后对数据进行分析，自下而上地设计信息系统。A关键成功因素法B，战略目标集转化法A企业信息分析与集成法B，投资回收法答案：B3c．征费法D，零线预算法c．企业系统规划法D．阶石法客户关系管理CRM令客户关系管理CRM以客户为中心提高客户满意度、增加客户的忠诚度 ^ 集成化的信息管理系统，它存储了企业现有和潜在客户的信息CRM是一 | 且对这些信息进行自动的处理从而产生更人性化的市场管理策略。令CRM涵盖的要素主要有：第一，CRM以信息技术为手段，但是CRM绝不仅仅是某种信息技术的应用，它更疋种以客户为中心的商业策略，CRM注重的是与客户的交流，企业的经营是以客户为中心，而不是传统的以产品或以市场为中心。第二，CRM在注重提高客户的满意度的同时定要把帮助企业提高获取利润的能力作为重要指标。第三，CRM的实施要求企业对其业务功能进行重新设计并对工作流程进行重组(BPR)，将业务的中心转移到客户，同时要针对不同的客户群体有重点地采取不同的策略

## 第 18 页

3令CRM系统的主要模块包括销售自动化、营销自动化、客户服务与支持、商业智客户关系管理CRM3厶匕的功能令客户服务：是CRM的关键内容，对客户提供的服务，可以提高客户忠诚度。0市场营销：包括商机产生、商机获取和管理、商业活动管理和电话营销等；售人员与潜在客户的互动行为、将潜在客户发展为真正客户并保持其忠诚度是使企业赢利的核心因素。0共享的客户资料库：是企业的一种重要信息资源，将市场营销和客户服务连接起来。也是CRM的基础和依托。令分析能力：CRM的一个重要方面在于它具有使客户价值最大化的分析能力。对上述获取的资料库进行分析。0市场营销和客户服务是CRM的支柱性功能。客户关系管理CRM0一个有效的CRM解决方案应该具备以下要素畅通有效的客户交流渠道（触发中心）。对所获信息进行有效分析（挖掘中心）。CRM必须能与ERP很好地集成令CRM的实现过程客户服务与支持，即通过控制服务品质以赢得顾客的忠诚度。客户群维系，即通过与顾客的交流实现新的销售商机管理，即利用数据库开展销售。

## 第 19 页

44供应链管理SCM0供应链管理．是一种集成的管理思想和方法，是在满足服务水平要求的同时，为了使系统成本达到最低而采用的将供应商、制造商、仓库和商店有效地结合成一体来生产商品，有效地控制和管理各种信息流、资金流和物流把正确数量的商品在正确的时间配送到正确的地点的一套管理方法。（1）以客户为中心SCM追求的目标首先是满足客户的需求，衡量SCM绩效的最重要的指标就是客户满意度（2）集成化管理。SCM的本质在于集成化管理。（3）扩展性管理。现代的SCM使传统的企业向扩展性企业发展。（4）合作管理。SCM非常强调企业之间的合作，打破传统的封闭的经营意识，通过供应链中各个节点企业之间建立起新型的合作关系（5）多层次管理。包括公司战略层次、战术层次和作业层次上的活动，主要目标是通过系统的观占对多个职能和各个层次的供应商进行整合。供应链管理SCM0供应链节点．供应商、制造商、分销商、零售商、仓库、配送中心、客户等。0每个企业内部都有一条或者几条供应链，每个企业也都处于一条供应链的某个节点中，SCM要注意的就是供应网络的构造，处于供应链中的企业是利益共同体，如何实现协作运营。SCM包括计划、采购、制造、配送、退货五大基本内容。0计划：这是SCM的策略部分，企业需要有一个策略来管理所有的资源以满足客户对产品的需求。好的计划是建立一系列的方法监控供应链。令采购：选择能为企业提供产品和服务的供应商令制造：安排生产、测试、打包和准备送货所需的活动，是供应链中测量内容最多的部分。0配送：即物流，是调整用户的订单收据、建立仓库网络、拍递送人员提货并送货、建立产品计价系统、接收付款。0退货．是供应链中的问题处理部分

## 第 20 页

考试真题ERP(EnterpriseResourcePlanning)是建立在信息技术的基础上，利用现代企业的先进管理思想，对企业的物流、资金流和（）流进行全面集成管理的管理信息系统，为企业提供决策、计划、控制与经营业绩评估的全方位和系统化的管理平台。在ERP系统中，（）管理模块主要是对企业物料的进、出、存进行管理。（20）A产品B．人力资源（21）A库存B，物料答案：（20）c（21）Ac．信息D．加工c，采购D，销售供应链中的信息流覆盖了从供应商、制造商到分销商，再到零售商等供应链中的所有环节，其信急流分为需求信息流和供应信息流，（）属于需求信息流，（）属于供应信息流。（18）A.库存记录B．生产计划c．商品入库单D．提货发运单（19）A客户订单B．采购合同．完工报告单D，销售报告答案：（18）B（19）c需求信息（如客户定单、生产计划、采购合同等）。供应信息（如入库单、完工报告单、库存记录、可供销售量、提货发运单等）。考试真题在客户关系管理(CRM)系统将市场营销的科学管理理念通过信息技术的手段集成在软件上，能够帮助企业构建良好的客户关系。以下关于CRM系统的叙述中，错误的是（5）。A、销售自动化是CRM系统中最基本的模块营销自动化作为销售自动化的扩充，包括营销计划的编制和执行、计划结果分析c、CRM系统能鸲与ERP系统在财务、制造、库存等环节进行连接，但两者关系相对松散，一般不会形成闭环结构D、客户服务与支持是CRM系统的重要功能。目前，客户服务与支持的主要手段是通过呼叫中心和互联网来实现 〖 答案 〗 c 〖 解析 〗 CRM系统能与ERP系统在财务、制造、库存等环节进行连接，两者间会形成一定的闭环反馈结构（）不属于客户关系管理(CRM)系统的基本功能。m自动化销售B、自动化项目管理c、自动化市场营销D、自动化客户服务解析：CRM应用系统的实现还没有一个统一的标准，但是，合格的CRM系统至少需要包括以下几个比较基本的功能模块。（1）自动化的销售（2）自动化的市场营销（3）自动化的客户服务答案：B

## 第 21 页

88企业应用集成令企业应用集成EA | ，可以适用于大多数要实施电子商务的企业，以及企业之间的应用集成。（1）表示集成：即界面集成，是最原始的集成，黑盒集成。将多个信息系统的界面集成在一起，统一入口，为用户提供一个看上去统一，但是由多个系统组成的应用系统的集成，例如桌面。集成应用系统集成界面显示界面2应用子系统2显示界面《应用了系统1企业应用集成显示界面n-集成点应用子系统n（2）数据集成：白盒集成，把不同来源、格式、特点性质的数据在逻辑上或者物理上有机的集中，从而为企业提供全面的数据共享。如数据仓库。（3）控制集成（功能集成、应用集成）：黑盒集成，业务逻辑层次的集成以借助于远程过程调用或远程方法调用、面向消息的中间件等技术，将多个应用系统功能进行绑定，使之像一个实时运行的系统一样接受信息输入和产生数据输出，实现多个系统功能的叠加。如钉钉。表示层应用逻辑中间件己有应用数据表示层应用逻川集成点中间件已有用-集成点封式应用封装式应用数据数据集成示意图摔制集成示意图

## 第 22 页

8企业应用集成（4）业务流程集成：即过程集成，最彻底的、综合的集成，这种集成超越了数据和系统，由一系列基于标准的、统一数据格式的工作流组成。当进行业务流程集成时，企业必须对各种业务信息的交换进行定义、授权和管理，以便于改进操作、减少成本、提高响应速度。它包括应用集成、B2B集成、自动化业务流程管理、人工流程管理、企业门户，以及对所有应用系统和流程的管理和监控等。如电子购物网站一第三方支付平台一银行一物流等流程集成。考试真题EA | （企业应用集成）可以包括表示集成、数据集成、控制集成和业务流程集成等多个层次和方），适合于使用这种集成方式的情况是（面，下图所示的是（A表示集成c控制集成B数据集成D.业务流程集成A.要对多种信息源产生的数据进行综合分析和决策B为用户提供一个看上去统一，但是由多个系统组成的应用系c在现有的基于终端的应用系统上配置基于PC的用户界面D.当只有可能在显示界面上实现集成时答案：B己有应用数据表示层应用逻辑中间件一集成点封装式应用数据

## 第 23 页

88企业应用集成应用集成数据交换方式0共享数据库：在应用集成时，让多个应用系统通过直接共享数据库的方式，来进行数据交换，实时性强，可以频繁交互，属于同步方式；但是安全性、并发控制、死锁等问题突出。0消息传递：消息是软件对象之间进行交互和通信时所使用的一种数据结构，可以独立于软件平台而存在，适用于数据量小、但要求频繁、立即、可靠、异步地数据交换场合。0文件传输：是指在进行数据交换时，直接将数据文件传送到相应位置，让目标系统直接读取数据，可以一次性传送大量信息，但不适合频繁进行数据传送适用于数据量大、交换频度小、即时性要求低的情况。0企业集成平台集成平台是支持企业集成的支撑环境，包括硬件、软件、软件工具和系统过集成各种企业应用软件形成企业集成系统。由于硬件环境和应用软件的多样性，企业信息系统的功能和环境都非常复杂，因此，为了能鸲较好地满足企业的应用需求，作为企业集成系统支持环境的集成平台其基本功能主要有企业应用集成（1）通信服务它提供分布环境下透明的同步/异步通信服务功能，使用户和应用程序无需关心具体的操作系统和应用程序所处的网络物理位置，而以透明的函数调用或对象服务方式完成它们所需的通信服务要求。（2）信息集成服务它为应用提供透明的信息访问服务，通过实现异种数据库系统之间数据的交换、互操作、分布数据管理和共享信息模型定义（或共享信息数据库的建立），使集成平台上运行的应用、服务或用户端能够以一致的语义和接口实现对数据（数据库、数据文件、应用交互信息）的访问与控制。（3）应用集成服务它通过高层应用编程接口来实现对相应应用程序的访问些高层应用编程接口包含在不同的适配器或代理中，它们被用来连接不同的应用程序。（4）二次开发工具是集成平台提供的一组帮助用户开发特定应用程序（如实现数据转换的适配器或应用封装服务等）的支持工具，其目的是简化用户在企业集成平台实施过程中（特定应用程序接口）的开发工作。平台运行管理工具它是企业集成平台的运行管理和控制模块，丿、贝企业集成平台系统的静态和动态配置、集成平台应用运行管理和维护、事件管理和出错管理等。

## 第 24 页

8企业应用集成企业信息集成分为企业内部的信息集成和外部的信息集成两个方面。1．按集成内容，企业内部的信息集成一般可分为以下四个方面：技术平台的集成系统底层的体系结构、软件、硬件以及异构网络的特殊需求首先必须得到集成。（2）数据的集成为了完成应用集成和业务流程集成，需要解决数据和数据库的集成问题。数据集成的目的是实现不同系统的数据交流与共享，是进行其他更进一步集成的基础。（3）应用系统的集成疋头现不同系统之间的互操作，使得不同应用系统之间能够实现数据和方法的共享。它为进一步的过程集成打下了基础。（4）业务过程的集成使得在不同应用系统中的流程能够无缝连接，实现流程的协调运作和流程信息的充分共享。2企业外部的信息集成主要包括以下两个部分：（1）通过门户网站和互联网实现公众、社会团体、社会和客户的互动，实现企业内外部信息资源的有效交流和集成；（2）通过与合作伙伴信息系统的对接，建立动态的企业联盟，发展基于竞争合作机制的虚拟企业，重塑企业的战略模式和竞争优势。考试真题集成平台是支持企业信息集成的支撑环境，包括硬件、软件、软件工具和系统。集成平台的基本功能中，（）实现不同数据库系统之间的数据交换、互操作、分布数据管理和共享信息模型定义；（）能够为应用提供数据交换和访问操作，使各种不同的系统能够相互协作。A数据通信服务．信息集成服务c．应用集成服务D．操作集成服务A．数据通信服务B．信息集成服务c．应用集成服务D．操作集成服务答案：B企业信息集成按照组织范围分为企业内部的信息集成和外部的信息集成。在企业内部的信息集成中，（）实现了不同系统之间的互操作，使得不同系统之间能够实现数据和方法的共享：（）实现了不同应用系统之间的连接、协调运作和信息共享A技术平台集成B．数据集成c．应用系统集成D．业务过程集成A技术平台集成B，数据集成c．应用系统集成D，业务过程集成答案：c

## 第 25 页

9电子商务令电子商务分三个方面：电子商情广告、电子选购和交易；电子交易凭证的交换、电子支付与结算；网上售后服务等。令参与电子商务的实体有四类：顾客（个人消费者或集团购买）、商户（包括销售商、制造商和储运商）、银行（包括发卡行和收单行）及认证中心。令按照交易对象，电子商务模式包括：（1）B2B模式，企业对企业。（2）B2C模式，企业对消费者。（3）C2C，消费者对消费者。（4）020即0nlineT00ffline，含义是线上购买线下的商品和服务，实体店提货或享受服务。0电子商务的基础设施包括：网络基础设施、多媒体内容和网络出版的基础设施、报文和信息传播的基础设施、商业服务的基础设施。此外，技术标准，政策、法律等是电子商务系统的重要保障和应用环境。考试真题关于电子商务的描述，正确的是（）。A、团购网站、电话购物、网上书店属于现代电子商务概念B、某网站通过推广最新影讯信息及团购折扣活动促进影票销售，这种方式属于020模式c、某农产品在线交易网站，为某地区农产品公司和本地销售商提供线上交易和信息咨询等服务，这种方式属于模式D、消费者之间通过个人二手物品在线交易平台进行交易，这种商务模式属于B2C模式答案B电子商务系统中参与电子商务活动的实体包括（）。A客户、商户、银行和认证中心B．客户、银行、商户和政府机构c．客户、商户、银行和物流企业D客户、商户、政府和物流企业答案：A', '系统架构设计师', @today + INTERVAL 8 DAY, 20, 1, 9
FROM DUAL WHERE @archBc IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM learn_card c WHERE c.bootcamp_id = @archBc AND c.is_deleted = 0
      AND (c.title = '信息系统基础知识' OR c.plan_date = @today + INTERVAL 8 DAY)
  );
SET @archDay = (SELECT id FROM learn_card WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '信息系统基础知识' OR plan_date = @today + INTERVAL 8 DAY) LIMIT 1);
INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status)
SELECT c.id, '系统架构设计师·信息系统基础知识', 1, 8, 16, 1 FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM paper p WHERE p.name = '系统架构设计师·信息系统基础知识' AND p.is_deleted = 0);
SET @archPaper = (SELECT id FROM paper WHERE name = '系统架构设计师·信息系统基础知识' AND is_deleted = 0 LIMIT 1);
UPDATE paper SET question_total = 16, status = 1, paper_cate_id = (SELECT id FROM paper_cate WHERE name = '系统架构设计师' AND is_deleted = 0 LIMIT 1)
WHERE id = @archPaper;
UPDATE learn_card SET paper_id = @archPaper WHERE id = @archDay;
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构08-01', '信息系统由哪些部分组成？它有哪五项基本功能？', '由计算机硬件、网络和通信设备、计算机软件、信息资源、信息用户和规章制度组成。基本功能是输入、存储、处理、输出和控制。', '', 0, '信息系统基础知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构08-01' AND q.is_deleted = 0);
UPDATE question SET intro = '信息系统由哪些部分组成？它有哪五项基本功能？', answer = '由计算机硬件、网络和通信设备、计算机软件、信息资源、信息用户和规章制度组成。基本功能是输入、存储、处理、输出和控制。', question_type = 0,
       knowledge_point = '信息系统基础知识', exam_subject = '系统架构设计师'
WHERE name = '架构08-01' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第1题', 1 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构08-01' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构08-02', '诺兰模型的六个阶段是什么？控制和集成阶段分别解决什么问题？', '初始、传播、控制、集成、数据管理、成熟。控制阶段开始从整体上约束信息系统发展并协调数据共享；集成阶段重新规划，建立基础数据库和统一的信息管理系统。', '', 0, '信息系统基础知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构08-02' AND q.is_deleted = 0);
UPDATE question SET intro = '诺兰模型的六个阶段是什么？控制和集成阶段分别解决什么问题？', answer = '初始、传播、控制、集成、数据管理、成熟。控制阶段开始从整体上约束信息系统发展并协调数据共享；集成阶段重新规划，建立基础数据库和统一的信息管理系统。', question_type = 0,
       knowledge_point = '信息系统基础知识', exam_subject = '系统架构设计师'
WHERE name = '架构08-02' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第2题', 2 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构08-02' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构08-03', '从低到高，信息系统通常分成哪几类？TPS、MIS、DSS、ES、OAS 各服务什么？', '业务处理系统、管理信息系统、决策支持系统、专家系统、办公自动化系统。TPS 记录和处理日常事务；MIS 面向企业内部的整体管理；DSS 帮助处理半结构化和非结构化决策；ES 用专家知识做推理；OAS 处理办公事务。', '', 0, '信息系统基础知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构08-03' AND q.is_deleted = 0);
UPDATE question SET intro = '从低到高，信息系统通常分成哪几类？TPS、MIS、DSS、ES、OAS 各服务什么？', answer = '业务处理系统、管理信息系统、决策支持系统、专家系统、办公自动化系统。TPS 记录和处理日常事务；MIS 面向企业内部的整体管理；DSS 帮助处理半结构化和非结构化决策；ES 用专家知识做推理；OAS 处理办公事务。', question_type = 0,
       knowledge_point = '信息系统基础知识', exam_subject = '系统架构设计师'
WHERE name = '架构08-03' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第3题', 3 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构08-03' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构08-04', '信息系统生命周期包括产生、开发、运行和消亡。开发阶段又分成哪五个阶段？', '总体规划、系统分析、系统设计、系统实施、系统验收。', '', 0, '信息系统基础知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构08-04' AND q.is_deleted = 0);
UPDATE question SET intro = '信息系统生命周期包括产生、开发、运行和消亡。开发阶段又分成哪五个阶段？', answer = '总体规划、系统分析、系统设计、系统实施、系统验收。', question_type = 0,
       knowledge_point = '信息系统基础知识', exam_subject = '系统架构设计师'
WHERE name = '架构08-04' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第4题', 4 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构08-04' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构08-05', '结构化方法、原型法、面向对象方法和面向服务方法各有什么特点？', '结构化方法强调自顶向下、逐步求精和模块化，适合需求较清楚的项目，但周期长。原型法先快速做出模型再和用户确认，适合需求一开始不清楚的情况。面向对象方法按对象组织分析、设计和实现。面向服务方法把接口的定义和实现分开，便于系统之间协作。', '', 0, '信息系统基础知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构08-05' AND q.is_deleted = 0);
UPDATE question SET intro = '结构化方法、原型法、面向对象方法和面向服务方法各有什么特点？', answer = '结构化方法强调自顶向下、逐步求精和模块化，适合需求较清楚的项目，但周期长。原型法先快速做出模型再和用户确认，适合需求一开始不清楚的情况。面向对象方法按对象组织分析、设计和实现。面向服务方法把接口的定义和实现分开，便于系统之间协作。', question_type = 0,
       knowledge_point = '信息系统基础知识', exam_subject = '系统架构设计师'
WHERE name = '架构08-05' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第5题', 5 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构08-05' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构08-06', 'TPS 的数据处理周期分哪五个阶段？批处理和联机事务处理有何不同？', '数据输入、数据处理、数据库维护、文件报表生成和查询处理。批处理把数据积累一段时间后再处理；联机事务处理则实时处理。', '', 0, '信息系统基础知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构08-06' AND q.is_deleted = 0);
UPDATE question SET intro = 'TPS 的数据处理周期分哪五个阶段？批处理和联机事务处理有何不同？', answer = '数据输入、数据处理、数据库维护、文件报表生成和查询处理。批处理把数据积累一段时间后再处理；联机事务处理则实时处理。', question_type = 0,
       knowledge_point = '信息系统基础知识', exam_subject = '系统架构设计师'
WHERE name = '架构08-06' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第6题', 6 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构08-06' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构08-07', 'MIS 由哪四个部件组成？按决策层次可分成哪三层？', '信息源、信息处理器、信息用户和信息管理者。三层是战略计划、管理控制和运行控制。', '', 0, '信息系统基础知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构08-07' AND q.is_deleted = 0);
UPDATE question SET intro = 'MIS 由哪四个部件组成？按决策层次可分成哪三层？', answer = '信息源、信息处理器、信息用户和信息管理者。三层是战略计划、管理控制和运行控制。', question_type = 0,
       knowledge_point = '信息系统基础知识', exam_subject = '系统架构设计师'
WHERE name = '架构08-07' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第7题', 7 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构08-07' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构08-08', 'DSS 的两库结构包含哪些部分？它主要支持哪类决策问题？', '两库结构包括数据库子系统、模型库子系统和对话子系统。它主要支持半结构化和非结构化问题的决策。', '', 0, '信息系统基础知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构08-08' AND q.is_deleted = 0);
UPDATE question SET intro = 'DSS 的两库结构包含哪些部分？它主要支持哪类决策问题？', answer = '两库结构包括数据库子系统、模型库子系统和对话子系统。它主要支持半结构化和非结构化问题的决策。', question_type = 0,
       knowledge_point = '信息系统基础知识', exam_subject = '系统架构设计师'
WHERE name = '架构08-08' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第8题', 8 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构08-08' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构08-09', '专家系统和传统程序有什么不同？它通常由哪些部分组成？', '专家系统求解半结构化或非结构化问题，模拟的是专家推理，而不是问题本身。它通常包括知识库、综合数据库、推理机、知识获取、解释程序和人机接口。', '', 0, '信息系统基础知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构08-09' AND q.is_deleted = 0);
UPDATE question SET intro = '专家系统和传统程序有什么不同？它通常由哪些部分组成？', answer = '专家系统求解半结构化或非结构化问题，模拟的是专家推理，而不是问题本身。它通常包括知识库、综合数据库、推理机、知识获取、解释程序和人机接口。', question_type = 0,
       knowledge_point = '信息系统基础知识', exam_subject = '系统架构设计师'
WHERE name = '架构08-09' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第9题', 9 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构08-09' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构08-10', 'OAS 的三大功能和四大支柱是什么？', '功能是事务处理、信息管理和辅助决策。支柱是计算机技术、通信技术、系统科学和行为科学。', '', 0, '信息系统基础知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构08-10' AND q.is_deleted = 0);
UPDATE question SET intro = 'OAS 的三大功能和四大支柱是什么？', answer = '功能是事务处理、信息管理和辅助决策。支柱是计算机技术、通信技术、系统科学和行为科学。', question_type = 0,
       knowledge_point = '信息系统基础知识', exam_subject = '系统架构设计师'
WHERE name = '架构08-10' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第10题', 10 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构08-10' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构08-11', 'ERP 可以从哪三个角度理解？它由物料需求计划怎样演变而来？', '可以从管理思想、软件产品和管理系统三个角度理解。演变顺序是物料需求计划、制造资源计划，再到企业资源计划。', '', 0, '信息系统基础知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构08-11' AND q.is_deleted = 0);
UPDATE question SET intro = 'ERP 可以从哪三个角度理解？它由物料需求计划怎样演变而来？', answer = '可以从管理思想、软件产品和管理系统三个角度理解。演变顺序是物料需求计划、制造资源计划，再到企业资源计划。', question_type = 0,
       knowledge_point = '信息系统基础知识', exam_subject = '系统架构设计师'
WHERE name = '架构08-11' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第11题', 11 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构08-11' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构08-12', '电子政务的三个组成部分和常见交互类型是什么？企业信息化要在哪三个层面融合？', '政府内部办公电子化、政府部门之间的信息共享和通信、政府与居民的双向交流。交互类型包括 G2G、G2B、G2C、B2G、C2G。企业信息化要在企业战略、业务运作和管理运作三个层面把技术与业务结合起来。', '', 0, '信息系统基础知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构08-12' AND q.is_deleted = 0);
UPDATE question SET intro = '电子政务的三个组成部分和常见交互类型是什么？企业信息化要在哪三个层面融合？', answer = '政府内部办公电子化、政府部门之间的信息共享和通信、政府与居民的双向交流。交互类型包括 G2G、G2B、G2C、B2G、C2G。企业信息化要在企业战略、业务运作和管理运作三个层面把技术与业务结合起来。', question_type = 0,
       knowledge_point = '信息系统基础知识', exam_subject = '系统架构设计师'
WHERE name = '架构08-12' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第12题', 12 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构08-12' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构08-13', 'BSP、CSF、SST、SDP、信息工程、价值链分析分别从哪里入手做规划？', 'BSP 自上而下识别目标、过程和数据；CSF 抓住关键成功因素；SST 把企业战略信息转成信息系统战略；SDP 强调企业模型和主题数据库；信息工程以数据为中心、按工程方法建设系统；价值链分析关注哪些活动能给企业带来最大增值。', '', 0, '信息系统基础知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构08-13' AND q.is_deleted = 0);
UPDATE question SET intro = 'BSP、CSF、SST、SDP、信息工程、价值链分析分别从哪里入手做规划？', answer = 'BSP 自上而下识别目标、过程和数据；CSF 抓住关键成功因素；SST 把企业战略信息转成信息系统战略；SDP 强调企业模型和主题数据库；信息工程以数据为中心、按工程方法建设系统；价值链分析关注哪些活动能给企业带来最大增值。', question_type = 0,
       knowledge_point = '信息系统基础知识', exam_subject = '系统架构设计师'
WHERE name = '架构08-13' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第13题', 13 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构08-13' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构08-14', 'CRM 的支柱功能是什么？SCM 的五项基本内容是什么？', '市场营销和客户服务是 CRM 的支柱功能。SCM 的基本内容是计划、采购、制造、配送和退货。', '', 0, '信息系统基础知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构08-14' AND q.is_deleted = 0);
UPDATE question SET intro = 'CRM 的支柱功能是什么？SCM 的五项基本内容是什么？', answer = '市场营销和客户服务是 CRM 的支柱功能。SCM 的基本内容是计划、采购、制造、配送和退货。', question_type = 0,
       knowledge_point = '信息系统基础知识', exam_subject = '系统架构设计师'
WHERE name = '架构08-14' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第14题', 14 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构08-14' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构08-15', '企业应用集成的四个层次是什么？共享数据库、消息传递和文件传输各适合什么交换？', '表示集成、数据集成、控制集成和业务流程集成。共享数据库适合需要频繁、实时交换的情况；消息传递适合数据量小但要求及时可靠的异步交换；文件传输适合数据量大、交换不频繁、即时性要求低的情况。', '', 0, '信息系统基础知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构08-15' AND q.is_deleted = 0);
UPDATE question SET intro = '企业应用集成的四个层次是什么？共享数据库、消息传递和文件传输各适合什么交换？', answer = '表示集成、数据集成、控制集成和业务流程集成。共享数据库适合需要频繁、实时交换的情况；消息传递适合数据量小但要求及时可靠的异步交换；文件传输适合数据量大、交换不频繁、即时性要求低的情况。', question_type = 0,
       knowledge_point = '信息系统基础知识', exam_subject = '系统架构设计师'
WHERE name = '架构08-15' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第15题', 15 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构08-15' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构08-16', '电子商务有哪些交易模式？参与实体通常有哪四类？', '常见模式有 B2B、B2C、C2C 和 O2O。参与实体通常包括顾客、商户、银行和认证中心。', '', 0, '信息系统基础知识', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构08-16' AND q.is_deleted = 0);
UPDATE question SET intro = '电子商务有哪些交易模式？参与实体通常有哪四类？', answer = '常见模式有 B2B、B2C、C2C 和 O2O。参与实体通常包括顾客、商户、银行和认证中心。', question_type = 0,
       knowledge_point = '信息系统基础知识', exam_subject = '系统架构设计师'
WHERE name = '架构08-16' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第16题', 16 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构08-16' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '诺兰模型的六个阶段是什么？', '初始、传播、控制、集成、数据管理和成熟。', '系统架构设计师', 1 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '诺兰模型的六个阶段是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '初始、传播、控制、集成、数据管理和成熟。', exam_subject = '系统架构设计师', order_num = 1, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '诺兰模型的六个阶段是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '信息系统的五项基本功能是什么？', '输入、存储、处理、输出、控制。', '系统架构设计师', 2 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '信息系统的五项基本功能是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '输入、存储、处理、输出、控制。', exam_subject = '系统架构设计师', order_num = 2, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '信息系统的五项基本功能是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'TPS 和 DSS 分别主要做什么？', 'TPS 处理日常业务数据；DSS 用数据和模型支持半结构化和非结构化决策。', '系统架构设计师', 3 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'TPS 和 DSS 分别主要做什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = 'TPS 处理日常业务数据；DSS 用数据和模型支持半结构化和非结构化决策。', exam_subject = '系统架构设计师', order_num = 3, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'TPS 和 DSS 分别主要做什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '结构化开发方法的主要特点是什么？', '自顶向下、逐步求精，并按阶段推进和形成规范文档。', '系统架构设计师', 4 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '结构化开发方法的主要特点是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '自顶向下、逐步求精，并按阶段推进和形成规范文档。', exam_subject = '系统架构设计师', order_num = 4, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '结构化开发方法的主要特点是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '原型法最适合什么项目？', '需求一开始不够明确，需要先做出模型再逐步确认的项目。', '系统架构设计师', 5 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '原型法最适合什么项目？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '需求一开始不够明确，需要先做出模型再逐步确认的项目。', exam_subject = '系统架构设计师', order_num = 5, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '原型法最适合什么项目？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'DSS 的两库结构包含哪三部分？', '数据库子系统、模型库子系统、对话子系统。', '系统架构设计师', 6 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'DSS 的两库结构包含哪三部分？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '数据库子系统、模型库子系统、对话子系统。', exam_subject = '系统架构设计师', order_num = 6, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'DSS 的两库结构包含哪三部分？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '专家系统的核心通常由什么组成？', '知识库和推理机。', '系统架构设计师', 7 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '专家系统的核心通常由什么组成？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '知识库和推理机。', exam_subject = '系统架构设计师', order_num = 7, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '专家系统的核心通常由什么组成？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'ERP 由哪条线索演变而来？', '从物料需求计划到制造资源计划，再到企业资源计划。', '系统架构设计师', 8 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'ERP 由哪条线索演变而来？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '从物料需求计划到制造资源计划，再到企业资源计划。', exam_subject = '系统架构设计师', order_num = 8, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'ERP 由哪条线索演变而来？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'BSP 方法怎样规划信息系统？', '自上而下识别企业目标、企业过程和数据，再自下而上设计系统。', '系统架构设计师', 9 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'BSP 方法怎样规划信息系统？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '自上而下识别企业目标、企业过程和数据，再自下而上设计系统。', exam_subject = '系统架构设计师', order_num = 9, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'BSP 方法怎样规划信息系统？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'CRM 的两项支柱功能是什么？', '市场营销和客户服务。', '系统架构设计师', 10 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'CRM 的两项支柱功能是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '市场营销和客户服务。', exam_subject = '系统架构设计师', order_num = 10, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'CRM 的两项支柱功能是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'SCM 的五项基本内容是什么？', '计划、采购、制造、配送、退货。', '系统架构设计师', 11 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'SCM 的五项基本内容是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '计划、采购、制造、配送、退货。', exam_subject = '系统架构设计师', order_num = 11, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'SCM 的五项基本内容是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '企业应用集成的四个层次从浅到深是什么？', '表示集成、数据集成、控制集成、业务流程集成。', '系统架构设计师', 12 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '企业应用集成的四个层次从浅到深是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '表示集成、数据集成、控制集成、业务流程集成。', exam_subject = '系统架构设计师', order_num = 12, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '企业应用集成的四个层次从浅到深是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '文件传输适合怎样的数据交换？', '数据量大、交换次数少、对即时性要求不高的情况。', '系统架构设计师', 13 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '文件传输适合怎样的数据交换？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '数据量大、交换次数少、对即时性要求不高的情况。', exam_subject = '系统架构设计师', order_num = 13, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '文件传输适合怎样的数据交换？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'B2B、B2C、C2C、O2O 分别是什么交易关系？', '企业对企业、企业对消费者、消费者对消费者，以及线上购买线下商品或服务。', '系统架构设计师', 14 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'B2B、B2C、C2C、O2O 分别是什么交易关系？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '企业对企业、企业对消费者、消费者对消费者，以及线上购买线下商品或服务。', exam_subject = '系统架构设计师', order_num = 14, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'B2B、B2C、C2C、O2O 分别是什么交易关系？' AND is_deleted = 0;

-- 09 系统安全
UPDATE learn_card SET title = '系统安全', summary = '系统安全', content = '## 第 1 页

系统安全历年真题考情：本章节每年会考2一4分左右，基本无超纲。第二版更新：第二版教材里对应第4章，改动的不多，经常考的信息安全属性、信息安全技术还是原来那些，只有细微变化，不影响做题，此外，就是新增了一些抗攻击技术，以及组织框架，安全架构，风险评估等文科性质内容。信息安全基础安全系统组成框架信息安全技术信息安全的抗攻击技术信息安全的保证体系和评估方法网络安全技术网络安全协议信息安全基础知识0信息安全包括5个基本要素：机密性、完整性、可用性、可控性与可审查性。（1）机密性：确保信息不暴露给未授权的实体或进程。（2）完整性：只有得到允许的人才能修改数据，井且能够判别出数据是否己被篡改（3）可用性：得到授权的实体在需要时可访问数据，即攻击者不能占用所有的资源而阻碍授权者的工作。（4）可控性：可以控制授权范围内的信息流向及行为方式（5）可审查性：对出现的信息安全问题提供调查的亻衣据和手段。0信息安全的范围包括：设备安全、数据安全、内容安全和行为安全（1）信息系统设备的安全是信息系统安全的首要问题，是信息系统安全的物质基础，它包括3个方面：设备的稳定性、可靠性、可用性。（2）数据安全即采取措施确保数据免受未授权的泄露、篡改和毁坏，包括3个方面：数据的秘密性、完整性、可用性。（3）内容安全是信息安全在政治、法律、道德层次上的要求包括3个方面：信息内容政治上健康、符合国家法律法规、符合道德规范。（4）信息系统的服务功能是指最终通过行为提供给用户，确保信息系统的行为安全，才能最终确保系统的信息安全。行为安全的特性包括：行为的秘密性、完整性、可控性。

## 第 2 页

信息安全基础知识0信息的存储安全包括信息使用的安全、系统安全监控、计算机病毒防治、数据的加密和防止非法的攻击等。（1）信息使用的安全。包括用户的标识与验证、用户存取权限限制。（2）系统安全监控。系统必须建立一套安全监控系统，全面监控系统的活动，并随时检查系统的使用情况，一旦有非法入侵者进入系统，能及时发现并采取相应措施，确定和填补安全及保密的漏洞。还应当建立完善的审计系统和日志管理系统，利用日志和审计功能对系统进行安全监控。（3）计算机网络服务器必须加装网络病毒自动检测系统，以保护网络系统的安全，防范计算机病毒的侵袭，并且必须定期更新网络病毒检测系统。令网络安全0网络安全阝急患体现在：物理安全性、软件安全漏洞、不兼容使用安全漏洞、选择合适的安全哲理。0网络安全威胁：非授权的访问、信息泄露或丢失、破坏数据完整性、拒绝服务攻击、利用网络传播病毒。0安全措施的目标：访问控制、认证、完整性、审计、保密信息安全系统的组成框架令技术体系：从实现技术上来看，信息安全系统涉及以下技术：（1）基础安全设备包括密码芯片、加密卡、身份识别卡等，此外还涵盖运用到物理安全的物理环境保障技术，建筑物、机房条件及硬件设备条件满足信息系统的机械防护安全，通过对电力供应设备以及信息系统组件的抗电磁干扰和电磁泄漏性能的选择性措施达到相应的安全目的。（2）计算机网络安全指信息在网络传输过程中的安全防范，用于防止和监控未经授权破坏、更改和盗取数据的行为。通常涉及物理隔离，防火墙及访问控制，加密传输、认证、数字签名、摘要，隧道及 \\/PN技术，病毒防范及上网行为管理，安全审计等实现技术（3）操作系统安全是指操作系统的无错误配置、无漏洞、无后门、无特洛伊木马等，能防止非法用户对计算机资源的非法存取，一般用来表达对操作系统的安全需求。操作系统的安全机制包括标识与鉴别机制、访问控制机制、最小特权管理、可信通路机制、运行保障机制、存储保护机制、文件保护机制、安全审计机制，等等。（4）数据库安全可粗略划分为数据库管理系统安全和数据库应用系统安全两个部分，主要涉及物理数据库的完整性、逻辑数据库的完整性、元素安全性、可审计性、访问控制、身份认证、可用性、推理控制、多级保护以及消除隐通道等相关技术。终端安全设备从电信网终端设备的角度分为电话密码机、传真密码机、异步数据密码机等。

## 第 3 页

考试真题在进行软件系统安全性分折时，（）保证信息不泄露给未授权的用户、实体或过程；完整性保证信息的完整和准确，防止信息被非法修改；（）保证对信息的传播及内容具有控制的能力，防止为非法者所用。A完整性A完整性答案：DDB不可否认性c可控性D机密性B安全审计c.加密性D可控性完整的信息安全系统至少包含三类措施，即技术方面的安全措施、管理方面的安全措施和相应的（）。其中，信息安全的技术措施主要有：信息加密、数字签名、身份鉴别、访问控制、网络控制技术、反病毒技术、（）。A.用户需求B政策法律A数据备份和数据测试C.数据备份和灾难恢复答案：Bc.市场需求B数据迁移和数据备份D数据迁移和数据测试D.领域需求文2．信息安全技术攻击明文长加0密钥安全信道密钥K解密密钥《令加密技术一个密码系统，通常简称为密码体制(Cryptosystem)，由五部分组成：（1）明文空间M，它是全体明文的集合。（2）密文空间，它是全体密文的集合。（3）密钥空间K，它是全体密钥的集合。其中每一个密钥K均由加密密钥Ke和解密密钥Kd组成，即K=< Ke，Kd>O〈4）加密算法E，它是一组由M至c的加密变换。（5）解密算法D，它是一组由c到M的解密变换。令对于明文空间M中的每一个明文M，加密算法E在密钥Ke的控制下将明文M加密成密文c：c=E(),Ke）令而解密算法D在密钥Kd的控制下将密文c解密出同一明文M：

## 第 4 页

22信息安全技术0对称加密技术数据的加密和解密的密钥（密码）是相同的，属于不公开密钥加密算法。其缺点是加密强度不高（因为密钥位数少），且密钥分发困难（因为密钥还需要传输给接收方，也要考虑保密性等问题）。优点是加密速度快，适合加密大数据0常见的对称密钥加密算法如下：DES：替换+移位、56位密钥、64位数据块、速度快，密钥易产生。3DES: 三重DES，两个56位密钥KI、K20加密：KI加密一 > K2解密一 > KI加密。解密：KI解密． > K2加密一 > KI解密AES：是美国联邦政府采用的一种区块加密标准，这个标准用来替代原先的DES。对其的要求是“至少像3DES一样安全”RC-5：RSA数据安全公司的很多产品都使用了Rc-50IDEA：128位密钥，64位数据块，比DES的加密性好，对计算机功能要求相对低。信息安全技术令非对称加密技术数据的加密解密的密钥是不同的，分为公钥和私钥。是公开密钥加密算法苴缺点是加密速度慢。优点是安全性高，不容易破解令非对称技术的原理是：发送者发送数据时使用接收者的公钥作加密密钥，私钥作解密密钥，这样只有接收者才能解密密文得到明文。安全性更高，因为无需传输密钥。但无法保证完整性。如下：者8pkø 令常见的非对称加密算法如下：RSA：512位（或1024位）密钥，计算机量极大，难破解。ElgamaÅ ECC（椭圆曲线算法）、背包舁法、Rabin、D-H等。

## 第 5 页

22信息安全技术0相比较可知，对称加密算法密钥一般只有56位，因此加密过程简单，适合加密大数据，也因此加密强度不高；而非对称加密算法密钥有1024位，相应的解密计算量庞大，难以破解，却不适合加密大数据一般用来加密对称算法的密钥，这样，就将两个技术组合使用了，这也是数字信封的原理令数字信封原理：信是对称加密的密钥，数字信封就是对此密钥进行非对称加密，具体过程：发送方将数据用对称密钥加密传输，而将对称密钥用接收方公钥加密发送给对方。接收方收到数字信封，用自己的私钥解密信封，取出对称密钥解密得原文。0数字信封运用了对称加密技术和非对称加密技术，本质是使用对称密钥加密数据，非对称密钥加密对称密钥，解决了对称密钥的传输问题信息安全技术0信息摘要所谓信息摘要，就是一段数据的特征信息当数据发生了改变，信息摘要也会发生改变，发送方会将数据和信息摘要一起传给接收方，接收方会根据接收到的数据重新生成一个信息摘要，若此摘要和接收到的摘要相同，则说明数据正确。信息摘要是由哈希函数生成的。令信息摘要的特点：不算数据多长，都会产生固定长度的信息摘要，任何不同的输入数据，都会产生不同的信息摘要，单向性，即只能由数据生成信息摘要，不能由信息摘要还原数据令信息摘要算法：MD5（产生128位的输出）、SHA-I（安全散列算法，产生160位的输出，安全性更高）。

## 第 6 页

22信息安全技术0数字签名：唯一标识一个发送方发送者发送数据时，使用发送者的私钥进行加密接收者收到数据后，只能使用发送者的公钥进行解密，这样就能唯一确定发送方，这也是数字签名的过程。日无法保证机密性。如下：签名的法信息安全技术密码分析者接收者80公钥基础设施PK是以不对称密钥加密技术为基础以数据机密性、完整性、身份认证和行为不可抵赖性为安全目的，来实施和提供安全服务的具有普适性的安全基础设施。（1）数字证书一个数据结构，是一种由一个可信任的权威机构签署的信息集。在不同的应用中有不同的证书。如 × ，509证书必须包含下列信息：（1）版本号（2）序列号（3）签名算法标识符（4）认证机构（5）有效期限（6）主题信息（7）认证机构的数字签名（8）公钥信息。公钥证书主要用于确保公钥及其与用户绑定关系的安全。这个公钥就是证书所标识的那个主体的合法的公钥。任何一个用户只要知道签证机构的公钥，就能检查对证书的签名的合法性。如果检查正确，那么用户就可以相信那个证书所携带的公钥是真实的，而且这个公钥就是证书所标识的那个主体的合法的公钥。例如驾照。（2）签证机构CA主签发证书、管理和撤销证书。是所有注册用户所信赖的权威机构，CA在给用户签发证书时要加上自己的数字签名，以保证证书信息的真实性。任何机构可以用CA的公钥来验证该证书的合法性。

## 第 7 页

考试真题数字签名技术属于信息系统安全管理中保证信息（）的技术。A、保密性B、可用性c、完整性D、可靠性 〖 答案 〗 c 〖 解析 〗 数字签名是保证信息传输的完整性、发送者的身份认证、防止交易中的抵赖发生。为保障数据的存储和运输安全，防止信息泄露，需要对一些数据进行加密。由于对称密码算法（），所以特别适合对大量的数据进行加密。A、比非对称密码算法更安全c、比非对称密码算法效率更高 〖 答案 〗 c考试真题B、比非对称密码算法密钥更长D、还能同时用于身份认证假设A和B之间要进行加密通信，则正确的非对称加密流程是（）．A和B都要产生一对用于加密和解密的加密密钥和解密密钥 @A将公钥传送给B，将私钥自己保存，B将公钥传送给A，将私钥自己保存OA发送消息给B时，先用B的公钥对信息进行加密，再将密文发送给B @B收到A发来的消息时，用自己的私钥解密 〖 答案 〗 A甲向乙发送其数据签名，要验证该签名，乙可使用0对该签名进行解密。A.甲的私钥B．甲的公钥c.乙的私钥D.乙的公钥 〖 答案 〗 B

## 第 8 页

信息安全技术0访问控制是指主体亻衣据某些控制策略或权限对客体本身或是其资源进行的不同授权访问。访问控制包括3个要素，即主体、客体禾控制策略令访问控制包括认证、控制策略实现和审计3方面的内容。（1）访问控制矩阵(ACM)。是通过矩阵形式表示访问控制规则和授权用户权限的方法。主体作为行，客体作为列。elUsa1User2User3fi1e2e3（2）访问控制表(ACL)。目前最流行、使用最多的访问控制实现技术。每个客体有一个访问控制表，是系统中每一个有权访问这个客体的主体的信息。这种实现技术实际上是按列保存访问矩阵（3）能力表。对应于访问控制表，这种实现技术实际上是按行保存访问矩阵。每个主体有一个能力表，是该主体对系统中每一个客体的访问权限信息。使用能力表实现的访问控制系统可以很方便地查询某一个主体的所有访问权限。User1User2User3User1厘ele3（4）授权关系表。每一行（或者说元组）就是访问矩阵中的一个非空元素，是某一个主体对应于某一个客体的访问权限信息。如果授权关系表按主体排序，查询时就可以得到能力表的效率；如果按客体排序，查询时就可以得到访问控制表的效率。信息安全的抗攻击技术0为对抗攻击者的攻击，密钥生成需要考虑3个方面的因素增大密钥空间、选择强钥（复杂的）、密钥的随机性（使用随机数）。0拒绝服务攻击有许多种，网络的内外部用户都可以发动这种攻击。内部用户可以通过长时间占用系统的内存、CPU处理时间使其他用户不能及时得到这些资源，而引起拒绝服务攻击；外部黑客也可以通过占用网络连接使其他用户得不到网络服务。0外部用户针对网络连接发动拒绝服务攻击主要有以下几种模式：消耗资源、破坏或更改配置信息、物理破坏或改变网络部件、利用服务程序中的处理错误使服务失效分布式拒绝服务DD。s攻击是传统D。s攻击的发展，攻击者首先侵入并控制一些计算机，然后控制这些计算机同时向一个特定的目标发起拒绝服务攻击。克服了传统DOS受网络资源的限制和隐蔽性两大缺点令拒绝服务攻击的防御方式加强对数据包的特征识别，攻击者发送的数据包中是有一些特征字符串。通过搜寻这些特征字符串，就可以确定攻击服务器和攻击者的位置。（2）设置防火墙监视本地主机端口的使用情况。如果发现端口处于监听状态，则系统很可能受到攻击。（3）对通信数据量进行统计也可获得有关攻击系统的位置和数量信息。在攻击时，攻击数据的来源地址会发出超出正常极限的数据量。（4）尽可能的修正己经发现的问题和系统漏洞

## 第 9 页

信息安全的抗攻击技术0ARP欺骗正常ARP原理：如图所示，主机A想知道局域网内主机B的MAC地址，那么主机A就广播发送ARP请求分组，局域网内主机都会收到，但只有B收到解析后知道是请求自己的MAC地址，所以只有B会返回单播的响应分组，告诉A自己的MAC地址。A收到响应分组后，会建立一个B的甲地址和MAC地址映射，这个映射是动态存在的，如果一定时间AB不再通信，那么就会清空这个地址映射，下次如果还要通信，则重复这个过程。令ARP欺骗原理．上述过程主机A是不管其有没有发送过请求广播分组的，而是只要收到了返回的分组信息，就会刷新《p地址和MAC地址的映射关系这样就存在安全隐患，假设有主机c，模拟返回分组格式，构造正确的 | p地址和自己的MAC地址映射，A收到后也会刷新映射关系，那么当A再次向B发送信息时，实际就发送到了c的MAC地址，数据就被c监听到了。主机A广发送ARP请求分组ARP请求是20900．5，硬件地址是00刁0．C壟15-AO-13我想知道主机20900．6的硬件地址ARP话求。0900500C1孓AD．18主机B向A发送ARP响应分组叼9．0．0．500CO．1孓AD．18ARP20g00．6我是209．006硬件地遼是03．00．200．EE-OA209．0．0．6000．200．EE．OA信息安全的抗攻击技术0ARP欺骗的防范措施：．在win × p下输入命令：arp-sgate-way-ipgate-way-mac固化arp表，阻止arp欺骗 @使用ARP服务器。通过该服务器查找自己的ARP转换表来响应其他机器的ARP广播。确保这台ARP服务器不被黑。O采用双向绑定的方法解决并且防止ARP欺骗。 @ARP防护软件——ARPGuard0通过系统底层核心驱动，无须安装其他任何第三方软件（如WinPcap)以服务及进程并存的形式随系统启动并运行，不占用计算机系统资源。无需对计算机进行 | p地址及MAC地址绑定，从而避免了大量且无效的工作量。也不用担心计算机会在重启后新建ARP缓存列表，因为此软件是以服务与进程相结合的形式存在于计算机中，当计算机重启后软件的防护功能也会随操作系统自动启动并工作。

## 第 10 页

信息安全的抗攻击技术0DNS欺骗首先是冒充域名服务器，然后把查询的》p地址设为攻击者的甲地址，这样的话，用户上网就只能看到攻击者的主页，而不是用户想要取得的网站的主页了，这就是DNS欺骗的基本原理。也即改掉了域名和丨p地址的对应关系。黑客是通过冒充DNS服务器回复查询甲的，如下图所示：、V、、乁VXXX.COmIP：202、1．2．2DNS服务器0DNS查询l.vwvv.xxx.com伊：200，1.1.1ts202．1．1．1wmv、hetke.com令DNS欺骗的检测：：200、1.1彐w．詛1 ℃ om．被动监听检测：通过旁路监听的方式，捕获所有DNS请求和应答数据包，并为其建立一个请求应答映射表。如果在一定的时间间隔内，一个请求对应两个或两个以上结果不同的应答包，则怀疑受到了DNS欺骗攻击。2虚假报文探测：采用主动发送探测包的手段来检测网络内是否存在DNS欺骗攻击者。如果向一个非DNS服务器发送请求包，正常来说不会收到任何应答，如果收到了应答包，则说明受到了攻击。O交叉检查查询：在客户端收到DNS应答包之后，向DNS服务器反向查询应答包中返回的地址所对应的DNS名字，如果二者一致说明没有受到攻击，否则说明被欺骗。信息安全的抗攻击技术令甲欺骗的原理和流程．首先使被冒充主机h。stb的网络暂时瘫痪，以免对攻击造成干扰；2尸连接到目标机hosta的某个端口来猜测 | SN基值和增加规律O接下来把源址址伪装成被冒充主机h。stb,发送带有SYN标志的数据段请求连接 @然后等待目标机h。sta发送SYN+ACK包给已经瘫痪的主机，因为现在看不到这个包最后再次伪装成主机h。stb向目标主机hosta发送的ACK，此时发送的数据段带有预测的目标机的《SN+1，连接建立，发送命令请求。令 | p欺骗的防范：虽然甲欺骗攻击有着相当难度，但这种攻击非常广泛，入侵往往由这里开始。预防这种攻击可以删除UNI × 中所有的/etc/hosts.equiv、 $HOME/.rhosts文件，修改/etc/inetd.conf文件，使得RPC机制无法应用。另外，还可以通过设置防火墙过滤来自外部而信源地址却是内部 | p的报文。

## 第 11 页

信息安全的抗攻击技术令端口扫描就是尝试与目标主机的某些端囗建立连接，如果目标主机该端口有囗复（见三次握手中的第二次），则说明该端口开放即为“活动端口”令扫描原理分类：全TCP连接。这种扫描方法使用三次握手，与目标计算机建立标准的TCP连接。（2）半打开式扫描（SYN扫描）。在这种扫描技术中，扫描主机自动向目标计算机的指定端口发送SYN数据段，表示发送建立连接请求。·如果目标计算机的回应报文中SYN=1ACK=I，则说明该端囗是活动的，接着扫描主机传送一个RST给目标主机拒绝建立连接，从而导致三次握手的过程失败。如果目标计算机的回应是RST，则表示该端口为“死端口”这种情况下，扫描主机不用做任何回应。（3）扫描。亻衣罪发送FIN来判断目标计算机的指定端口是否是活动的。发送一个FIN=I的TCP报文到一个关闭的端口时，该报文会被丢掉，并返回一个RST报文但是，如果当FIN报文到一个活动的端口时，该报文只是被简单的丢掉，不会返回任何回应从扫描可以看出，这种扫描没有涉及任何连接部分。因此，这种扫描比前两种都安全，可以称之为秘密扫描。（4）第三方扫描。第三方扫描又称“代理扫描”，这种扫描是利用第三方主机来代替入侵者进行扫描这个第三方主机一般是入侵者通过入侵其他计算机而得到的，该“第三方”主机常被入侵者称之为 '' '' 肉鸡”。这些“肉鸡”一般为安全防御系数极低的个人计算机。信息安全的抗攻击技术令强化TCP,刀p堆栈以抵御拒绝服务攻击1．同步包风暴（SYNFlooding)：利用TCP协议缺陷发送大量伪造的TCP连接请求，使得被攻击者资源耗尽。三次握手，进行了两次，不进行第三次握手，连接队列处于等待状态，大量这样的等待，会占满全部队列空间，使得系统挂起。可以通过修改注册表防御SYNFlooding攻击。2． ℃ MP攻击。 ℃ MP协议本身的特点决定了它非常容易被用于攻击网络上的路由器和主机。比如，前面就是利用操作系统规定的 ℃ 数据包的最大尺寸不超过这一规定，达提到的PingofDeath " 攻击到使TCP/IP堆栈崩溃、主机死机的效果。可以通过修改注册表防御 ℃ MP攻击。3.SNMP攻击。SNMP还能被用于控制这些设备和产品，重定向通信流，改变通信数据包的优先级，甚至断开通信连接。总之，入侵者如果具备相应能力，就能完全接管你的网络可以通过修改注册表项防御。系统漏洞扫描指对重要计算机信息系统进行检查，发现其中可能被黑客利用的漏洞。包括基于网络的漏洞扫描（通过网络远程扫描主机）、基于主机的漏洞扫描（在目标系统安装了代理扫描）。

## 第 12 页

考试真题SYNFlooding攻击的原理是0。A.利用TCP三次握手，恶意造成大量TCP半连接，耗尽服务器资源，导致系统拒绝服务B操作系统在实现TCP/丨p协议栈时，不能很好地处理TCP报文的序列号紊乱问题，导致系统崩溃C.操作系统在实现TCP/丨P协议栈时，不能很好地处理 | P分片包的重叠情况，导致系统崩溃D.操作系统协议栈在处理丨P分片时，对于重组后超大的丨P数据包不能很好地处理，导致缓存溢出而系统朋冫贝参考答案（64）A信息安全的保证体系和评估方法令GB17859一999标准规定了计算机系统安全保护能力的五个等级第一级用户自主保护级：本级的计算机信息系统可信计算基通过隔离用户与数据，使用户具备自主安全保护的能力。本级实施的是自主访问控制，即计算机信息系统可信计算机定义和控制系统中命名用户对命名客体的访问。第二级系统审计保护级：本级的计算机信息系统可信计算基实施了粒度更细的自主访问控制，它通过登录规程、审计安全性相关事件和隔离资源，使用户对自己的行为负责。在自主访问控制的基础上控制访问权限扩散第三级安全标记保护级：本级的计算机信息系统可信计算基具有系统审计保护级所有功能。此外，还提供有关安全策略模型、数据标记以及主体对客体强制访问控制的非形式化描述；具有准确地标记输出信息的能力；消除通过测试发现的任何错误。本级的主要特征是计算机信息系统可信计算基对所有主体及其所控制的客体（例如：进程、文件、段、设备）实施强制访问控制。0第四级结构化保护级：本级的计算机信息系统可信计算基建立于一个明确定义的形式化安全策略模型之上，它要求将第三级系统中的自主和强制访问控制扩展到所有主体与客体。此外，还要考虑隐蔽通道。对外部主体能鸲直接或间接访问的所有资源（例如：主体、存储客体和输入输出资源）实施强制访问控制。本级的计算机信息系统可信计算基满足访问监控器需求。访问监控器仲裁主体0第五级访问验证保护级对客体的全部访问。访问监控器本身是抗篡改的；必须足够小，能够分析和测试。与第四级相比，自主访问控制机制根据用户指定方式或默认方式，阻止非授权用户访问客体。访问控制的粒度是单个用户。访问控制能够为每个命名客体指定命名用户和用户组，并规定他们对客体的访问模式。没有存取权的用户只允许由授权用户指定对客体的访问权。

## 第 13 页

信息安全的保证体系和评估方法令安全风险管理令在风险评估实施前，应该考虑（1）确定风险评估的范围。（2）确定风险评估的目标。（3）建立适当的组织结构。（4）建立系统性的风险评估方法。（5）获得最高管理者对风险评估策划的批准。令风险评估的基本要素为脆弱性、资产、威胁、风险和安全措施，与这些要素相关的属性分别为业务战略、资产价值、安全需求、安全事件和残余风险，这些也是风险评估要素的一部分。令风险计算模型包含信息资产、弱点/脆弱性、威胁等关键要素。每个要素有各自的属性，信息资产的属性是资产价值，弱点的属性是弱点被威胁利用后对资产带来的影响的严重程度，威胁的属性是威胁发生的可能性。风险计算的过程如下。(1)对信息资产进行识别，并对资产贝武值。（2）对威胁进行分析，并对威胁发生的可能性賦值。（3）识别信息资产的脆弱性，并对弱点的严重程度赋值。（4）根据威胁和脆弱性计算安全事件发生的可能性。（5）结合信息资产的重要性和发生安全事件的可能性，计算信息资产的风险值。3网络安全技术0防火墙是在内部网络和外部因特网之间增加的一道安全防护措施，分为网络级防火墙和应用级防火墙。0网络级防火墙层次低，但是效率高，因为其使用包过滤和状态监测手段，般只检验网络包外在（起始地址、状态）属性是否异常，若异常，则过滤掉，不与内网通信，因此对应用和用户是透明的。令但是这样的问题是，如果遇到伪装的危险数据包就没办法过滤，此时，就要亻衣靠应用级防火墙，层次高，效率低，因为应用级防火墙会将网络包拆开，具体检查里面的数据是否有问题，会消耗大量时间，造成效率低下，但是安全强

## 第 14 页

3令入侵检测系统》防火墙技术主要是分隔来自外网的威胁，却对来自内网的直接攻击无能为力此时就要用到入侵检测IDS技术，位于防火墙之后的第二道屏障，作为防火墙技术的补充。0原理：监控当前系统/用户行为，使用入侵检测分析引擎进行分析，这里包含一个知识库系统，囊括了历史行为、特定行为模式等操作，将当前行为和知识库进行匹配，就能检测出当前行为是否是入侵行为，如果是入侵，则记录证据并上报给系统和防火墙，交由它们处理。令不同于防火墙，IDS入侵检测系统是一个监听设备，没有跨接在任何链路上无须网络流量流经它便可以工作。因此，对 | DS的部署，唯一的要求是：IDS应当挂接在所有所关注流量都必须流经的链路上。因此，》DS在交换式网络中的位置借此了解黑客攻击的手段和原理，从而对安全系统进行升级和优化。网络安全技术3一般选择在：（1）尽可能靠近攻击源（2）尽可能靠近受保护资源网络安全技术令入侵防御系统《ps丨DS和防火墙技术都是在入侵行为已经发生后所做的检测和分析，而 | PS是鸲提前发现入侵行为，在其还没有进入安全网络之前就防御疒安全网络之前的链路上挂载入侵防御系统《ps，可以实时检测入侵行为，并直接进行阻断这是与IDS的区别，要注意。令杀软件用于检测和解决计算机病毒，与防火墙和IDS要区分，计算机病毒要靠杀毒软件，防火墙是处理网络上的非法攻击。0蜜罐系统伪造一个蜜罐网络引诱黑客攻击，蜜罐网络被攻击不影响安全网络，并且可以

## 第 15 页

34网络安全技术0网络攻击和威胁攻击类型攻击名称窃昕（网监）用各种可合法《法的手段取系统中的信息资源和敏感信息·被动攻击业务流分折非法假冒身份旁路《击逼过对系统进行长期监．利用统计分析方法对诸如信頻透信的信息酮、通倌总量的殳化等叁敵进行研究．从而发现有价值的息和现能有些将这种方式归为掖动攻击方式·過过傖统（或用户）达到非法用户冒充成为合法用户·或者特权刂啲用户冒充成为特权大的用户的目的·黑客大多是采用假冒进行攻击·这是一种来自用户击比如否认自己苤发布过的某条消息．伪造一扮对方来等·攻击利用系支全缺陷或竇金性上的脆弱之处荻得菲授权的权利或特所截荻的某次合法的過信数掘拷贝．出于非法的目的而0新发送．拒绝服务（DOS)对信息或其它瓷的合法访同帔无条地詛止．网络安全协议0物理层主要使用物理手段，隔离、屏蔽物理设备等，其它层都是靠协议来保证传输的安全，具体如下图所示：SSL亠亠应用层表示层会话层传输层网络层数据链路层物理层

## 第 16 页

44网络安全协议+SSL协议：安全套接字协议，被设计为加强web安全传输（HTTP/HTTPS/）的协议安全性高，和HTTP结合之后，形成HTTPS安全协议，端口号为443，0SSH协议：安全外壳协议，被设计为加强Te | net/FTP安全的传输协议0SET协议：安全电子交易协议主要应用于B2C模式（电子商务）中保障支付信息的安全性。SET协议本身比较复杂，设计比较严格，安全性高，它能保证信息传输的机密性、真实性、完整性和不可否认性。SET协议是PK | 框架下的一个典型实现，同时也在不断升级和完善，如SET2．0将支持借记卡电子交易。0Kerberos协议：是一种网络身份认证协议，该协议的基础是基于信任第三方，它提供了在开放型网络中进行身份认证的方法，认证实体可以是用户也可以是用户服务。这种认证不亻衣赖宿主机的操作系统或计算机的《p地址，不需要保证网络上所有计算机的物理安全性，并且假定数据包在传输中可被随机窃取和篡改。网络安全协议令PGP协议：使用RSA公钥证书进行身份认证，使用IDEA（128位密钥）进行数据加密，使用MD5进行数据完整性验证。发送方A有三个密钥：A的私钥、B的公钥、A生成的一次性对称密钥；接收方B有两个密钥：B的私钥、A的公钥。0跹密加密的f'' ：0耳菪接收一次密A的公钥B的私钥T笊到乛艹到

## 第 17 页

A．RSA答案：D考试真题下面可提供安全电子邮件服务的是（）。B.SSLC.SETD.S/MIME解析MlME(MultipurposelnternetMailExtensions)中文名为：多用途互联网邮件扩展类型。S/MIME(SecureMuItipurposelnternetMaiIExtensions)是对MIME在安全方面的扩展。以下关于第三方认证服务的叙述中，正确的是（）。AKerberos认证服务中保存数字证书的服务器叫CAB，第三方认证服务的两种体制分别是Kerberos和p ℃ c．p ℃ 体制中保存数字证书的服务器叫KDCD，Kerberos的中文全称是“公钥基础设施 " 答案：B网络管理员通过命令行方式对路由器进行管理，要确保旧，的访问方式是（）。口令和会话话内存的保密性，应采取A控制台C.TELNET答案：DB.AUXD.SSH',
       category = '系统架构设计师', plan_date = @today + INTERVAL 9 DAY, status = 1, article_id = NULL
WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '架构学习卡片 09' OR title = '系统安全' OR plan_date = @today + INTERVAL 9 DAY);
INSERT INTO learn_card (bootcamp_id, title, summary, content, category, plan_date, est_minutes, status, order_num)
SELECT @archBc, '系统安全', '系统安全', '## 第 1 页

系统安全历年真题考情：本章节每年会考2一4分左右，基本无超纲。第二版更新：第二版教材里对应第4章，改动的不多，经常考的信息安全属性、信息安全技术还是原来那些，只有细微变化，不影响做题，此外，就是新增了一些抗攻击技术，以及组织框架，安全架构，风险评估等文科性质内容。信息安全基础安全系统组成框架信息安全技术信息安全的抗攻击技术信息安全的保证体系和评估方法网络安全技术网络安全协议信息安全基础知识0信息安全包括5个基本要素：机密性、完整性、可用性、可控性与可审查性。（1）机密性：确保信息不暴露给未授权的实体或进程。（2）完整性：只有得到允许的人才能修改数据，井且能够判别出数据是否己被篡改（3）可用性：得到授权的实体在需要时可访问数据，即攻击者不能占用所有的资源而阻碍授权者的工作。（4）可控性：可以控制授权范围内的信息流向及行为方式（5）可审查性：对出现的信息安全问题提供调查的亻衣据和手段。0信息安全的范围包括：设备安全、数据安全、内容安全和行为安全（1）信息系统设备的安全是信息系统安全的首要问题，是信息系统安全的物质基础，它包括3个方面：设备的稳定性、可靠性、可用性。（2）数据安全即采取措施确保数据免受未授权的泄露、篡改和毁坏，包括3个方面：数据的秘密性、完整性、可用性。（3）内容安全是信息安全在政治、法律、道德层次上的要求包括3个方面：信息内容政治上健康、符合国家法律法规、符合道德规范。（4）信息系统的服务功能是指最终通过行为提供给用户，确保信息系统的行为安全，才能最终确保系统的信息安全。行为安全的特性包括：行为的秘密性、完整性、可控性。

## 第 2 页

信息安全基础知识0信息的存储安全包括信息使用的安全、系统安全监控、计算机病毒防治、数据的加密和防止非法的攻击等。（1）信息使用的安全。包括用户的标识与验证、用户存取权限限制。（2）系统安全监控。系统必须建立一套安全监控系统，全面监控系统的活动，并随时检查系统的使用情况，一旦有非法入侵者进入系统，能及时发现并采取相应措施，确定和填补安全及保密的漏洞。还应当建立完善的审计系统和日志管理系统，利用日志和审计功能对系统进行安全监控。（3）计算机网络服务器必须加装网络病毒自动检测系统，以保护网络系统的安全，防范计算机病毒的侵袭，并且必须定期更新网络病毒检测系统。令网络安全0网络安全阝急患体现在：物理安全性、软件安全漏洞、不兼容使用安全漏洞、选择合适的安全哲理。0网络安全威胁：非授权的访问、信息泄露或丢失、破坏数据完整性、拒绝服务攻击、利用网络传播病毒。0安全措施的目标：访问控制、认证、完整性、审计、保密信息安全系统的组成框架令技术体系：从实现技术上来看，信息安全系统涉及以下技术：（1）基础安全设备包括密码芯片、加密卡、身份识别卡等，此外还涵盖运用到物理安全的物理环境保障技术，建筑物、机房条件及硬件设备条件满足信息系统的机械防护安全，通过对电力供应设备以及信息系统组件的抗电磁干扰和电磁泄漏性能的选择性措施达到相应的安全目的。（2）计算机网络安全指信息在网络传输过程中的安全防范，用于防止和监控未经授权破坏、更改和盗取数据的行为。通常涉及物理隔离，防火墙及访问控制，加密传输、认证、数字签名、摘要，隧道及 \\/PN技术，病毒防范及上网行为管理，安全审计等实现技术（3）操作系统安全是指操作系统的无错误配置、无漏洞、无后门、无特洛伊木马等，能防止非法用户对计算机资源的非法存取，一般用来表达对操作系统的安全需求。操作系统的安全机制包括标识与鉴别机制、访问控制机制、最小特权管理、可信通路机制、运行保障机制、存储保护机制、文件保护机制、安全审计机制，等等。（4）数据库安全可粗略划分为数据库管理系统安全和数据库应用系统安全两个部分，主要涉及物理数据库的完整性、逻辑数据库的完整性、元素安全性、可审计性、访问控制、身份认证、可用性、推理控制、多级保护以及消除隐通道等相关技术。终端安全设备从电信网终端设备的角度分为电话密码机、传真密码机、异步数据密码机等。

## 第 3 页

考试真题在进行软件系统安全性分折时，（）保证信息不泄露给未授权的用户、实体或过程；完整性保证信息的完整和准确，防止信息被非法修改；（）保证对信息的传播及内容具有控制的能力，防止为非法者所用。A完整性A完整性答案：DDB不可否认性c可控性D机密性B安全审计c.加密性D可控性完整的信息安全系统至少包含三类措施，即技术方面的安全措施、管理方面的安全措施和相应的（）。其中，信息安全的技术措施主要有：信息加密、数字签名、身份鉴别、访问控制、网络控制技术、反病毒技术、（）。A.用户需求B政策法律A数据备份和数据测试C.数据备份和灾难恢复答案：Bc.市场需求B数据迁移和数据备份D数据迁移和数据测试D.领域需求文2．信息安全技术攻击明文长加0密钥安全信道密钥K解密密钥《令加密技术一个密码系统，通常简称为密码体制(Cryptosystem)，由五部分组成：（1）明文空间M，它是全体明文的集合。（2）密文空间，它是全体密文的集合。（3）密钥空间K，它是全体密钥的集合。其中每一个密钥K均由加密密钥Ke和解密密钥Kd组成，即K=< Ke，Kd>O〈4）加密算法E，它是一组由M至c的加密变换。（5）解密算法D，它是一组由c到M的解密变换。令对于明文空间M中的每一个明文M，加密算法E在密钥Ke的控制下将明文M加密成密文c：c=E(),Ke）令而解密算法D在密钥Kd的控制下将密文c解密出同一明文M：

## 第 4 页

22信息安全技术0对称加密技术数据的加密和解密的密钥（密码）是相同的，属于不公开密钥加密算法。其缺点是加密强度不高（因为密钥位数少），且密钥分发困难（因为密钥还需要传输给接收方，也要考虑保密性等问题）。优点是加密速度快，适合加密大数据0常见的对称密钥加密算法如下：DES：替换+移位、56位密钥、64位数据块、速度快，密钥易产生。3DES: 三重DES，两个56位密钥KI、K20加密：KI加密一 > K2解密一 > KI加密。解密：KI解密． > K2加密一 > KI解密AES：是美国联邦政府采用的一种区块加密标准，这个标准用来替代原先的DES。对其的要求是“至少像3DES一样安全”RC-5：RSA数据安全公司的很多产品都使用了Rc-50IDEA：128位密钥，64位数据块，比DES的加密性好，对计算机功能要求相对低。信息安全技术令非对称加密技术数据的加密解密的密钥是不同的，分为公钥和私钥。是公开密钥加密算法苴缺点是加密速度慢。优点是安全性高，不容易破解令非对称技术的原理是：发送者发送数据时使用接收者的公钥作加密密钥，私钥作解密密钥，这样只有接收者才能解密密文得到明文。安全性更高，因为无需传输密钥。但无法保证完整性。如下：者8pkø 令常见的非对称加密算法如下：RSA：512位（或1024位）密钥，计算机量极大，难破解。ElgamaÅ ECC（椭圆曲线算法）、背包舁法、Rabin、D-H等。

## 第 5 页

22信息安全技术0相比较可知，对称加密算法密钥一般只有56位，因此加密过程简单，适合加密大数据，也因此加密强度不高；而非对称加密算法密钥有1024位，相应的解密计算量庞大，难以破解，却不适合加密大数据一般用来加密对称算法的密钥，这样，就将两个技术组合使用了，这也是数字信封的原理令数字信封原理：信是对称加密的密钥，数字信封就是对此密钥进行非对称加密，具体过程：发送方将数据用对称密钥加密传输，而将对称密钥用接收方公钥加密发送给对方。接收方收到数字信封，用自己的私钥解密信封，取出对称密钥解密得原文。0数字信封运用了对称加密技术和非对称加密技术，本质是使用对称密钥加密数据，非对称密钥加密对称密钥，解决了对称密钥的传输问题信息安全技术0信息摘要所谓信息摘要，就是一段数据的特征信息当数据发生了改变，信息摘要也会发生改变，发送方会将数据和信息摘要一起传给接收方，接收方会根据接收到的数据重新生成一个信息摘要，若此摘要和接收到的摘要相同，则说明数据正确。信息摘要是由哈希函数生成的。令信息摘要的特点：不算数据多长，都会产生固定长度的信息摘要，任何不同的输入数据，都会产生不同的信息摘要，单向性，即只能由数据生成信息摘要，不能由信息摘要还原数据令信息摘要算法：MD5（产生128位的输出）、SHA-I（安全散列算法，产生160位的输出，安全性更高）。

## 第 6 页

22信息安全技术0数字签名：唯一标识一个发送方发送者发送数据时，使用发送者的私钥进行加密接收者收到数据后，只能使用发送者的公钥进行解密，这样就能唯一确定发送方，这也是数字签名的过程。日无法保证机密性。如下：签名的法信息安全技术密码分析者接收者80公钥基础设施PK是以不对称密钥加密技术为基础以数据机密性、完整性、身份认证和行为不可抵赖性为安全目的，来实施和提供安全服务的具有普适性的安全基础设施。（1）数字证书一个数据结构，是一种由一个可信任的权威机构签署的信息集。在不同的应用中有不同的证书。如 × ，509证书必须包含下列信息：（1）版本号（2）序列号（3）签名算法标识符（4）认证机构（5）有效期限（6）主题信息（7）认证机构的数字签名（8）公钥信息。公钥证书主要用于确保公钥及其与用户绑定关系的安全。这个公钥就是证书所标识的那个主体的合法的公钥。任何一个用户只要知道签证机构的公钥，就能检查对证书的签名的合法性。如果检查正确，那么用户就可以相信那个证书所携带的公钥是真实的，而且这个公钥就是证书所标识的那个主体的合法的公钥。例如驾照。（2）签证机构CA主签发证书、管理和撤销证书。是所有注册用户所信赖的权威机构，CA在给用户签发证书时要加上自己的数字签名，以保证证书信息的真实性。任何机构可以用CA的公钥来验证该证书的合法性。

## 第 7 页

考试真题数字签名技术属于信息系统安全管理中保证信息（）的技术。A、保密性B、可用性c、完整性D、可靠性 〖 答案 〗 c 〖 解析 〗 数字签名是保证信息传输的完整性、发送者的身份认证、防止交易中的抵赖发生。为保障数据的存储和运输安全，防止信息泄露，需要对一些数据进行加密。由于对称密码算法（），所以特别适合对大量的数据进行加密。A、比非对称密码算法更安全c、比非对称密码算法效率更高 〖 答案 〗 c考试真题B、比非对称密码算法密钥更长D、还能同时用于身份认证假设A和B之间要进行加密通信，则正确的非对称加密流程是（）．A和B都要产生一对用于加密和解密的加密密钥和解密密钥 @A将公钥传送给B，将私钥自己保存，B将公钥传送给A，将私钥自己保存OA发送消息给B时，先用B的公钥对信息进行加密，再将密文发送给B @B收到A发来的消息时，用自己的私钥解密 〖 答案 〗 A甲向乙发送其数据签名，要验证该签名，乙可使用0对该签名进行解密。A.甲的私钥B．甲的公钥c.乙的私钥D.乙的公钥 〖 答案 〗 B

## 第 8 页

信息安全技术0访问控制是指主体亻衣据某些控制策略或权限对客体本身或是其资源进行的不同授权访问。访问控制包括3个要素，即主体、客体禾控制策略令访问控制包括认证、控制策略实现和审计3方面的内容。（1）访问控制矩阵(ACM)。是通过矩阵形式表示访问控制规则和授权用户权限的方法。主体作为行，客体作为列。elUsa1User2User3fi1e2e3（2）访问控制表(ACL)。目前最流行、使用最多的访问控制实现技术。每个客体有一个访问控制表，是系统中每一个有权访问这个客体的主体的信息。这种实现技术实际上是按列保存访问矩阵（3）能力表。对应于访问控制表，这种实现技术实际上是按行保存访问矩阵。每个主体有一个能力表，是该主体对系统中每一个客体的访问权限信息。使用能力表实现的访问控制系统可以很方便地查询某一个主体的所有访问权限。User1User2User3User1厘ele3（4）授权关系表。每一行（或者说元组）就是访问矩阵中的一个非空元素，是某一个主体对应于某一个客体的访问权限信息。如果授权关系表按主体排序，查询时就可以得到能力表的效率；如果按客体排序，查询时就可以得到访问控制表的效率。信息安全的抗攻击技术0为对抗攻击者的攻击，密钥生成需要考虑3个方面的因素增大密钥空间、选择强钥（复杂的）、密钥的随机性（使用随机数）。0拒绝服务攻击有许多种，网络的内外部用户都可以发动这种攻击。内部用户可以通过长时间占用系统的内存、CPU处理时间使其他用户不能及时得到这些资源，而引起拒绝服务攻击；外部黑客也可以通过占用网络连接使其他用户得不到网络服务。0外部用户针对网络连接发动拒绝服务攻击主要有以下几种模式：消耗资源、破坏或更改配置信息、物理破坏或改变网络部件、利用服务程序中的处理错误使服务失效分布式拒绝服务DD。s攻击是传统D。s攻击的发展，攻击者首先侵入并控制一些计算机，然后控制这些计算机同时向一个特定的目标发起拒绝服务攻击。克服了传统DOS受网络资源的限制和隐蔽性两大缺点令拒绝服务攻击的防御方式加强对数据包的特征识别，攻击者发送的数据包中是有一些特征字符串。通过搜寻这些特征字符串，就可以确定攻击服务器和攻击者的位置。（2）设置防火墙监视本地主机端口的使用情况。如果发现端口处于监听状态，则系统很可能受到攻击。（3）对通信数据量进行统计也可获得有关攻击系统的位置和数量信息。在攻击时，攻击数据的来源地址会发出超出正常极限的数据量。（4）尽可能的修正己经发现的问题和系统漏洞

## 第 9 页

信息安全的抗攻击技术0ARP欺骗正常ARP原理：如图所示，主机A想知道局域网内主机B的MAC地址，那么主机A就广播发送ARP请求分组，局域网内主机都会收到，但只有B收到解析后知道是请求自己的MAC地址，所以只有B会返回单播的响应分组，告诉A自己的MAC地址。A收到响应分组后，会建立一个B的甲地址和MAC地址映射，这个映射是动态存在的，如果一定时间AB不再通信，那么就会清空这个地址映射，下次如果还要通信，则重复这个过程。令ARP欺骗原理．上述过程主机A是不管其有没有发送过请求广播分组的，而是只要收到了返回的分组信息，就会刷新《p地址和MAC地址的映射关系这样就存在安全隐患，假设有主机c，模拟返回分组格式，构造正确的 | p地址和自己的MAC地址映射，A收到后也会刷新映射关系，那么当A再次向B发送信息时，实际就发送到了c的MAC地址，数据就被c监听到了。主机A广发送ARP请求分组ARP请求是20900．5，硬件地址是00刁0．C壟15-AO-13我想知道主机20900．6的硬件地址ARP话求。0900500C1孓AD．18主机B向A发送ARP响应分组叼9．0．0．500CO．1孓AD．18ARP20g00．6我是209．006硬件地遼是03．00．200．EE-OA209．0．0．6000．200．EE．OA信息安全的抗攻击技术0ARP欺骗的防范措施：．在win × p下输入命令：arp-sgate-way-ipgate-way-mac固化arp表，阻止arp欺骗 @使用ARP服务器。通过该服务器查找自己的ARP转换表来响应其他机器的ARP广播。确保这台ARP服务器不被黑。O采用双向绑定的方法解决并且防止ARP欺骗。 @ARP防护软件——ARPGuard0通过系统底层核心驱动，无须安装其他任何第三方软件（如WinPcap)以服务及进程并存的形式随系统启动并运行，不占用计算机系统资源。无需对计算机进行 | p地址及MAC地址绑定，从而避免了大量且无效的工作量。也不用担心计算机会在重启后新建ARP缓存列表，因为此软件是以服务与进程相结合的形式存在于计算机中，当计算机重启后软件的防护功能也会随操作系统自动启动并工作。

## 第 10 页

信息安全的抗攻击技术0DNS欺骗首先是冒充域名服务器，然后把查询的》p地址设为攻击者的甲地址，这样的话，用户上网就只能看到攻击者的主页，而不是用户想要取得的网站的主页了，这就是DNS欺骗的基本原理。也即改掉了域名和丨p地址的对应关系。黑客是通过冒充DNS服务器回复查询甲的，如下图所示：、V、、乁VXXX.COmIP：202、1．2．2DNS服务器0DNS查询l.vwvv.xxx.com伊：200，1.1.1ts202．1．1．1wmv、hetke.com令DNS欺骗的检测：：200、1.1彐w．詛1 ℃ om．被动监听检测：通过旁路监听的方式，捕获所有DNS请求和应答数据包，并为其建立一个请求应答映射表。如果在一定的时间间隔内，一个请求对应两个或两个以上结果不同的应答包，则怀疑受到了DNS欺骗攻击。2虚假报文探测：采用主动发送探测包的手段来检测网络内是否存在DNS欺骗攻击者。如果向一个非DNS服务器发送请求包，正常来说不会收到任何应答，如果收到了应答包，则说明受到了攻击。O交叉检查查询：在客户端收到DNS应答包之后，向DNS服务器反向查询应答包中返回的地址所对应的DNS名字，如果二者一致说明没有受到攻击，否则说明被欺骗。信息安全的抗攻击技术令甲欺骗的原理和流程．首先使被冒充主机h。stb的网络暂时瘫痪，以免对攻击造成干扰；2尸连接到目标机hosta的某个端口来猜测 | SN基值和增加规律O接下来把源址址伪装成被冒充主机h。stb,发送带有SYN标志的数据段请求连接 @然后等待目标机h。sta发送SYN+ACK包给已经瘫痪的主机，因为现在看不到这个包最后再次伪装成主机h。stb向目标主机hosta发送的ACK，此时发送的数据段带有预测的目标机的《SN+1，连接建立，发送命令请求。令 | p欺骗的防范：虽然甲欺骗攻击有着相当难度，但这种攻击非常广泛，入侵往往由这里开始。预防这种攻击可以删除UNI × 中所有的/etc/hosts.equiv、 $HOME/.rhosts文件，修改/etc/inetd.conf文件，使得RPC机制无法应用。另外，还可以通过设置防火墙过滤来自外部而信源地址却是内部 | p的报文。

## 第 11 页

信息安全的抗攻击技术令端口扫描就是尝试与目标主机的某些端囗建立连接，如果目标主机该端口有囗复（见三次握手中的第二次），则说明该端口开放即为“活动端口”令扫描原理分类：全TCP连接。这种扫描方法使用三次握手，与目标计算机建立标准的TCP连接。（2）半打开式扫描（SYN扫描）。在这种扫描技术中，扫描主机自动向目标计算机的指定端口发送SYN数据段，表示发送建立连接请求。·如果目标计算机的回应报文中SYN=1ACK=I，则说明该端囗是活动的，接着扫描主机传送一个RST给目标主机拒绝建立连接，从而导致三次握手的过程失败。如果目标计算机的回应是RST，则表示该端口为“死端口”这种情况下，扫描主机不用做任何回应。（3）扫描。亻衣罪发送FIN来判断目标计算机的指定端口是否是活动的。发送一个FIN=I的TCP报文到一个关闭的端口时，该报文会被丢掉，并返回一个RST报文但是，如果当FIN报文到一个活动的端口时，该报文只是被简单的丢掉，不会返回任何回应从扫描可以看出，这种扫描没有涉及任何连接部分。因此，这种扫描比前两种都安全，可以称之为秘密扫描。（4）第三方扫描。第三方扫描又称“代理扫描”，这种扫描是利用第三方主机来代替入侵者进行扫描这个第三方主机一般是入侵者通过入侵其他计算机而得到的，该“第三方”主机常被入侵者称之为 '' '' 肉鸡”。这些“肉鸡”一般为安全防御系数极低的个人计算机。信息安全的抗攻击技术令强化TCP,刀p堆栈以抵御拒绝服务攻击1．同步包风暴（SYNFlooding)：利用TCP协议缺陷发送大量伪造的TCP连接请求，使得被攻击者资源耗尽。三次握手，进行了两次，不进行第三次握手，连接队列处于等待状态，大量这样的等待，会占满全部队列空间，使得系统挂起。可以通过修改注册表防御SYNFlooding攻击。2． ℃ MP攻击。 ℃ MP协议本身的特点决定了它非常容易被用于攻击网络上的路由器和主机。比如，前面就是利用操作系统规定的 ℃ 数据包的最大尺寸不超过这一规定，达提到的PingofDeath " 攻击到使TCP/IP堆栈崩溃、主机死机的效果。可以通过修改注册表防御 ℃ MP攻击。3.SNMP攻击。SNMP还能被用于控制这些设备和产品，重定向通信流，改变通信数据包的优先级，甚至断开通信连接。总之，入侵者如果具备相应能力，就能完全接管你的网络可以通过修改注册表项防御。系统漏洞扫描指对重要计算机信息系统进行检查，发现其中可能被黑客利用的漏洞。包括基于网络的漏洞扫描（通过网络远程扫描主机）、基于主机的漏洞扫描（在目标系统安装了代理扫描）。

## 第 12 页

考试真题SYNFlooding攻击的原理是0。A.利用TCP三次握手，恶意造成大量TCP半连接，耗尽服务器资源，导致系统拒绝服务B操作系统在实现TCP/丨p协议栈时，不能很好地处理TCP报文的序列号紊乱问题，导致系统崩溃C.操作系统在实现TCP/丨P协议栈时，不能很好地处理 | P分片包的重叠情况，导致系统崩溃D.操作系统协议栈在处理丨P分片时，对于重组后超大的丨P数据包不能很好地处理，导致缓存溢出而系统朋冫贝参考答案（64）A信息安全的保证体系和评估方法令GB17859一999标准规定了计算机系统安全保护能力的五个等级第一级用户自主保护级：本级的计算机信息系统可信计算基通过隔离用户与数据，使用户具备自主安全保护的能力。本级实施的是自主访问控制，即计算机信息系统可信计算机定义和控制系统中命名用户对命名客体的访问。第二级系统审计保护级：本级的计算机信息系统可信计算基实施了粒度更细的自主访问控制，它通过登录规程、审计安全性相关事件和隔离资源，使用户对自己的行为负责。在自主访问控制的基础上控制访问权限扩散第三级安全标记保护级：本级的计算机信息系统可信计算基具有系统审计保护级所有功能。此外，还提供有关安全策略模型、数据标记以及主体对客体强制访问控制的非形式化描述；具有准确地标记输出信息的能力；消除通过测试发现的任何错误。本级的主要特征是计算机信息系统可信计算基对所有主体及其所控制的客体（例如：进程、文件、段、设备）实施强制访问控制。0第四级结构化保护级：本级的计算机信息系统可信计算基建立于一个明确定义的形式化安全策略模型之上，它要求将第三级系统中的自主和强制访问控制扩展到所有主体与客体。此外，还要考虑隐蔽通道。对外部主体能鸲直接或间接访问的所有资源（例如：主体、存储客体和输入输出资源）实施强制访问控制。本级的计算机信息系统可信计算基满足访问监控器需求。访问监控器仲裁主体0第五级访问验证保护级对客体的全部访问。访问监控器本身是抗篡改的；必须足够小，能够分析和测试。与第四级相比，自主访问控制机制根据用户指定方式或默认方式，阻止非授权用户访问客体。访问控制的粒度是单个用户。访问控制能够为每个命名客体指定命名用户和用户组，并规定他们对客体的访问模式。没有存取权的用户只允许由授权用户指定对客体的访问权。

## 第 13 页

信息安全的保证体系和评估方法令安全风险管理令在风险评估实施前，应该考虑（1）确定风险评估的范围。（2）确定风险评估的目标。（3）建立适当的组织结构。（4）建立系统性的风险评估方法。（5）获得最高管理者对风险评估策划的批准。令风险评估的基本要素为脆弱性、资产、威胁、风险和安全措施，与这些要素相关的属性分别为业务战略、资产价值、安全需求、安全事件和残余风险，这些也是风险评估要素的一部分。令风险计算模型包含信息资产、弱点/脆弱性、威胁等关键要素。每个要素有各自的属性，信息资产的属性是资产价值，弱点的属性是弱点被威胁利用后对资产带来的影响的严重程度，威胁的属性是威胁发生的可能性。风险计算的过程如下。(1)对信息资产进行识别，并对资产贝武值。（2）对威胁进行分析，并对威胁发生的可能性賦值。（3）识别信息资产的脆弱性，并对弱点的严重程度赋值。（4）根据威胁和脆弱性计算安全事件发生的可能性。（5）结合信息资产的重要性和发生安全事件的可能性，计算信息资产的风险值。3网络安全技术0防火墙是在内部网络和外部因特网之间增加的一道安全防护措施，分为网络级防火墙和应用级防火墙。0网络级防火墙层次低，但是效率高，因为其使用包过滤和状态监测手段，般只检验网络包外在（起始地址、状态）属性是否异常，若异常，则过滤掉，不与内网通信，因此对应用和用户是透明的。令但是这样的问题是，如果遇到伪装的危险数据包就没办法过滤，此时，就要亻衣靠应用级防火墙，层次高，效率低，因为应用级防火墙会将网络包拆开，具体检查里面的数据是否有问题，会消耗大量时间，造成效率低下，但是安全强

## 第 14 页

3令入侵检测系统》防火墙技术主要是分隔来自外网的威胁，却对来自内网的直接攻击无能为力此时就要用到入侵检测IDS技术，位于防火墙之后的第二道屏障，作为防火墙技术的补充。0原理：监控当前系统/用户行为，使用入侵检测分析引擎进行分析，这里包含一个知识库系统，囊括了历史行为、特定行为模式等操作，将当前行为和知识库进行匹配，就能检测出当前行为是否是入侵行为，如果是入侵，则记录证据并上报给系统和防火墙，交由它们处理。令不同于防火墙，IDS入侵检测系统是一个监听设备，没有跨接在任何链路上无须网络流量流经它便可以工作。因此，对 | DS的部署，唯一的要求是：IDS应当挂接在所有所关注流量都必须流经的链路上。因此，》DS在交换式网络中的位置借此了解黑客攻击的手段和原理，从而对安全系统进行升级和优化。网络安全技术3一般选择在：（1）尽可能靠近攻击源（2）尽可能靠近受保护资源网络安全技术令入侵防御系统《ps丨DS和防火墙技术都是在入侵行为已经发生后所做的检测和分析，而 | PS是鸲提前发现入侵行为，在其还没有进入安全网络之前就防御疒安全网络之前的链路上挂载入侵防御系统《ps，可以实时检测入侵行为，并直接进行阻断这是与IDS的区别，要注意。令杀软件用于检测和解决计算机病毒，与防火墙和IDS要区分，计算机病毒要靠杀毒软件，防火墙是处理网络上的非法攻击。0蜜罐系统伪造一个蜜罐网络引诱黑客攻击，蜜罐网络被攻击不影响安全网络，并且可以

## 第 15 页

34网络安全技术0网络攻击和威胁攻击类型攻击名称窃昕（网监）用各种可合法《法的手段取系统中的信息资源和敏感信息·被动攻击业务流分折非法假冒身份旁路《击逼过对系统进行长期监．利用统计分析方法对诸如信頻透信的信息酮、通倌总量的殳化等叁敵进行研究．从而发现有价值的息和现能有些将这种方式归为掖动攻击方式·過过傖统（或用户）达到非法用户冒充成为合法用户·或者特权刂啲用户冒充成为特权大的用户的目的·黑客大多是采用假冒进行攻击·这是一种来自用户击比如否认自己苤发布过的某条消息．伪造一扮对方来等·攻击利用系支全缺陷或竇金性上的脆弱之处荻得菲授权的权利或特所截荻的某次合法的過信数掘拷贝．出于非法的目的而0新发送．拒绝服务（DOS)对信息或其它瓷的合法访同帔无条地詛止．网络安全协议0物理层主要使用物理手段，隔离、屏蔽物理设备等，其它层都是靠协议来保证传输的安全，具体如下图所示：SSL亠亠应用层表示层会话层传输层网络层数据链路层物理层

## 第 16 页

44网络安全协议+SSL协议：安全套接字协议，被设计为加强web安全传输（HTTP/HTTPS/）的协议安全性高，和HTTP结合之后，形成HTTPS安全协议，端口号为443，0SSH协议：安全外壳协议，被设计为加强Te | net/FTP安全的传输协议0SET协议：安全电子交易协议主要应用于B2C模式（电子商务）中保障支付信息的安全性。SET协议本身比较复杂，设计比较严格，安全性高，它能保证信息传输的机密性、真实性、完整性和不可否认性。SET协议是PK | 框架下的一个典型实现，同时也在不断升级和完善，如SET2．0将支持借记卡电子交易。0Kerberos协议：是一种网络身份认证协议，该协议的基础是基于信任第三方，它提供了在开放型网络中进行身份认证的方法，认证实体可以是用户也可以是用户服务。这种认证不亻衣赖宿主机的操作系统或计算机的《p地址，不需要保证网络上所有计算机的物理安全性，并且假定数据包在传输中可被随机窃取和篡改。网络安全协议令PGP协议：使用RSA公钥证书进行身份认证，使用IDEA（128位密钥）进行数据加密，使用MD5进行数据完整性验证。发送方A有三个密钥：A的私钥、B的公钥、A生成的一次性对称密钥；接收方B有两个密钥：B的私钥、A的公钥。0跹密加密的f'' ：0耳菪接收一次密A的公钥B的私钥T笊到乛艹到

## 第 17 页

A．RSA答案：D考试真题下面可提供安全电子邮件服务的是（）。B.SSLC.SETD.S/MIME解析MlME(MultipurposelnternetMailExtensions)中文名为：多用途互联网邮件扩展类型。S/MIME(SecureMuItipurposelnternetMaiIExtensions)是对MIME在安全方面的扩展。以下关于第三方认证服务的叙述中，正确的是（）。AKerberos认证服务中保存数字证书的服务器叫CAB，第三方认证服务的两种体制分别是Kerberos和p ℃ c．p ℃ 体制中保存数字证书的服务器叫KDCD，Kerberos的中文全称是“公钥基础设施 " 答案：B网络管理员通过命令行方式对路由器进行管理，要确保旧，的访问方式是（）。口令和会话话内存的保密性，应采取A控制台C.TELNET答案：DB.AUXD.SSH', '系统架构设计师', @today + INTERVAL 9 DAY, 20, 1, 10
FROM DUAL WHERE @archBc IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM learn_card c WHERE c.bootcamp_id = @archBc AND c.is_deleted = 0
      AND (c.title = '系统安全' OR c.plan_date = @today + INTERVAL 9 DAY)
  );
SET @archDay = (SELECT id FROM learn_card WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '系统安全' OR plan_date = @today + INTERVAL 9 DAY) LIMIT 1);
INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status)
SELECT c.id, '系统架构设计师·系统安全', 1, 9, 13, 1 FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM paper p WHERE p.name = '系统架构设计师·系统安全' AND p.is_deleted = 0);
SET @archPaper = (SELECT id FROM paper WHERE name = '系统架构设计师·系统安全' AND is_deleted = 0 LIMIT 1);
UPDATE paper SET question_total = 13, status = 1, paper_cate_id = (SELECT id FROM paper_cate WHERE name = '系统架构设计师' AND is_deleted = 0 LIMIT 1)
WHERE id = @archPaper;
UPDATE learn_card SET paper_id = @archPaper WHERE id = @archDay;
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构09-01', '信息安全的五个基本要素是什么？信息安全的范围包括哪四个方面？', '机密性、完整性、可用性、可控性和可审查性。范围包括设备安全、数据安全、内容安全和行为安全。', '', 0, '系统安全', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构09-01' AND q.is_deleted = 0);
UPDATE question SET intro = '信息安全的五个基本要素是什么？信息安全的范围包括哪四个方面？', answer = '机密性、完整性、可用性、可控性和可审查性。范围包括设备安全、数据安全、内容安全和行为安全。', question_type = 0,
       knowledge_point = '系统安全', exam_subject = '系统架构设计师'
WHERE name = '架构09-01' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第1题', 1 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构09-01' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构09-02', '一个密码体制由哪五部分组成？对称加密和非对称加密各有什么优缺点？', '明文空间、密文空间、密钥空间、加密算法和解密算法。对称加密双方使用同一密钥，速度快，适合大数据，但密钥分发困难。非对称加密使用公钥和私钥，安全性高、便于分发，但速度慢，不适合直接加密大量数据。', '', 0, '系统安全', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构09-02' AND q.is_deleted = 0);
UPDATE question SET intro = '一个密码体制由哪五部分组成？对称加密和非对称加密各有什么优缺点？', answer = '明文空间、密文空间、密钥空间、加密算法和解密算法。对称加密双方使用同一密钥，速度快，适合大数据，但密钥分发困难。非对称加密使用公钥和私钥，安全性高、便于分发，但速度慢，不适合直接加密大量数据。', question_type = 0,
       knowledge_point = '系统安全', exam_subject = '系统架构设计师'
WHERE name = '架构09-02' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第2题', 2 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构09-02' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构09-03', '课件列出的常见对称算法和非对称算法有哪些？', '对称算法包括 DES、3DES、AES、RC-5 和 IDEA。非对称算法包括 RSA、ElGamal、ECC、背包算法、Rabin 和 Diffie-Hellman 等。', '', 0, '系统安全', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构09-03' AND q.is_deleted = 0);
UPDATE question SET intro = '课件列出的常见对称算法和非对称算法有哪些？', answer = '对称算法包括 DES、3DES、AES、RC-5 和 IDEA。非对称算法包括 RSA、ElGamal、ECC、背包算法、Rabin 和 Diffie-Hellman 等。', question_type = 0,
       knowledge_point = '系统安全', exam_subject = '系统架构设计师'
WHERE name = '架构09-03' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第3题', 3 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构09-03' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构09-04', '数字信封怎样同时使用对称加密和非对称加密？', '先用对称密钥加密数据，再用接收方公钥加密这把对称密钥。接收方用自己的私钥取出对称密钥，再解密数据。这样既保持了对称加密的速度，又解决了对称密钥的传递问题。', '', 0, '系统安全', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构09-04' AND q.is_deleted = 0);
UPDATE question SET intro = '数字信封怎样同时使用对称加密和非对称加密？', answer = '先用对称密钥加密数据，再用接收方公钥加密这把对称密钥。接收方用自己的私钥取出对称密钥，再解密数据。这样既保持了对称加密的速度，又解决了对称密钥的传递问题。', question_type = 0,
       knowledge_point = '系统安全', exam_subject = '系统架构设计师'
WHERE name = '架构09-04' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第4题', 4 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构09-04' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构09-05', '信息摘要有哪些特点？MD5 和 SHA-1 分别输出多少位？', '无论原文多长，摘要长度固定；不同输入应得到不同摘要；只能由数据生成摘要，不能由摘要还原原文。MD5 输出 128 位，SHA-1 输出 160 位。', '', 0, '系统安全', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构09-05' AND q.is_deleted = 0);
UPDATE question SET intro = '信息摘要有哪些特点？MD5 和 SHA-1 分别输出多少位？', answer = '无论原文多长，摘要长度固定；不同输入应得到不同摘要；只能由数据生成摘要，不能由摘要还原原文。MD5 输出 128 位，SHA-1 输出 160 位。', question_type = 0,
       knowledge_point = '系统安全', exam_subject = '系统架构设计师'
WHERE name = '架构09-05' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第5题', 5 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构09-05' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构09-06', '数字签名使用谁的哪把密钥？它主要保证什么，不能单独保证什么？', '发送方用自己的私钥签名，接收方用发送方的公钥验证。它主要保证完整性和身份确认，并防止抵赖；课件指出它本身不能保证机密性。', '', 0, '系统安全', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构09-06' AND q.is_deleted = 0);
UPDATE question SET intro = '数字签名使用谁的哪把密钥？它主要保证什么，不能单独保证什么？', answer = '发送方用自己的私钥签名，接收方用发送方的公钥验证。它主要保证完整性和身份确认，并防止抵赖；课件指出它本身不能保证机密性。', question_type = 0,
       knowledge_point = '系统安全', exam_subject = '系统架构设计师'
WHERE name = '架构09-06' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第6题', 6 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构09-06' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构09-07', 'PKI 中的数字证书和 CA 分别做什么？', '数字证书把主体身份和公钥绑定，并由可信机构签名。CA 负责签发、管理和撤销证书，其他人用 CA 的公钥检查证书是否可信。', '', 0, '系统安全', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构09-07' AND q.is_deleted = 0);
UPDATE question SET intro = 'PKI 中的数字证书和 CA 分别做什么？', answer = '数字证书把主体身份和公钥绑定，并由可信机构签名。CA 负责签发、管理和撤销证书，其他人用 CA 的公钥检查证书是否可信。', question_type = 0,
       knowledge_point = '系统安全', exam_subject = '系统架构设计师'
WHERE name = '架构09-07' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第7题', 7 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构09-07' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构09-08', '访问控制的三个要素是什么？访问控制矩阵、访问控制表和能力表分别按什么方式保存权限？', '主体、客体和控制策略。矩阵用行表示主体、列表示客体；访问控制表按客体保存有权访问它的主体；能力表按主体保存它对各个客体的权限。', '', 0, '系统安全', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构09-08' AND q.is_deleted = 0);
UPDATE question SET intro = '访问控制的三个要素是什么？访问控制矩阵、访问控制表和能力表分别按什么方式保存权限？', answer = '主体、客体和控制策略。矩阵用行表示主体、列表示客体；访问控制表按客体保存有权访问它的主体；能力表按主体保存它对各个客体的权限。', question_type = 0,
       knowledge_point = '系统安全', exam_subject = '系统架构设计师'
WHERE name = '架构09-08' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第8题', 8 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构09-08' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构09-09', '拒绝服务、ARP 欺骗、DNS 欺骗、IP 欺骗和端口扫描分别怎样实施？', '拒绝服务通过耗尽资源使合法用户得不到服务。ARP 欺骗伪造地址映射，让主机把数据发到攻击者。DNS 欺骗篡改域名和 IP 的对应关系。IP 欺骗冒充其他主机地址。端口扫描尝试连接目标端口，根据响应判断端口是否开放。', '', 0, '系统安全', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构09-09' AND q.is_deleted = 0);
UPDATE question SET intro = '拒绝服务、ARP 欺骗、DNS 欺骗、IP 欺骗和端口扫描分别怎样实施？', answer = '拒绝服务通过耗尽资源使合法用户得不到服务。ARP 欺骗伪造地址映射，让主机把数据发到攻击者。DNS 欺骗篡改域名和 IP 的对应关系。IP 欺骗冒充其他主机地址。端口扫描尝试连接目标端口，根据响应判断端口是否开放。', question_type = 0,
       knowledge_point = '系统安全', exam_subject = '系统架构设计师'
WHERE name = '架构09-09' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第9题', 9 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构09-09' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构09-10', 'GB 17859 的五个安全保护等级是什么？', '用户自主保护级、系统审计保护级、安全标记保护级、结构化保护级、访问验证保护级。', '', 0, '系统安全', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构09-10' AND q.is_deleted = 0);
UPDATE question SET intro = 'GB 17859 的五个安全保护等级是什么？', answer = '用户自主保护级、系统审计保护级、安全标记保护级、结构化保护级、访问验证保护级。', question_type = 0,
       knowledge_point = '系统安全', exam_subject = '系统架构设计师'
WHERE name = '架构09-10' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第10题', 10 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构09-10' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构09-11', '风险评估的基本要素有哪些？风险值通常怎样逐步计算？', '基本要素包括脆弱性、资产、威胁、风险和安全措施。通常先给资产赋值，再评估威胁可能性和脆弱性严重程度，据此计算安全事件可能性，最后结合资产重要性得到风险值。', '', 0, '系统安全', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构09-11' AND q.is_deleted = 0);
UPDATE question SET intro = '风险评估的基本要素有哪些？风险值通常怎样逐步计算？', answer = '基本要素包括脆弱性、资产、威胁、风险和安全措施。通常先给资产赋值，再评估威胁可能性和脆弱性严重程度，据此计算安全事件可能性，最后结合资产重要性得到风险值。', question_type = 0,
       knowledge_point = '系统安全', exam_subject = '系统架构设计师'
WHERE name = '架构09-11' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第11题', 11 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构09-11' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构09-12', '网络级防火墙和应用级防火墙有何不同？IDS 和 IPS 有何不同？', '网络级防火墙层次较低、效率较高，主要检查数据包的外部属性；应用级防火墙会检查内容，更安全但更慢。IDS 在发现入侵后记录和告警；IPS 部署在链路中，发现入侵后可以直接阻断。', '', 0, '系统安全', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构09-12' AND q.is_deleted = 0);
UPDATE question SET intro = '网络级防火墙和应用级防火墙有何不同？IDS 和 IPS 有何不同？', answer = '网络级防火墙层次较低、效率较高，主要检查数据包的外部属性；应用级防火墙会检查内容，更安全但更慢。IDS 在发现入侵后记录和告警；IPS 部署在链路中，发现入侵后可以直接阻断。', question_type = 0,
       knowledge_point = '系统安全', exam_subject = '系统架构设计师'
WHERE name = '架构09-12' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第12题', 12 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构09-12' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构09-13', 'SSL、SSH、SET、Kerberos、PGP 分别用于什么场景？', 'SSL 保护 Web 安全传输，和 HTTP 结合形成 HTTPS。SSH 保护远程登录等传输。SET 用于电子商务支付。Kerberos 基于可信第三方做身份认证。PGP 用于电子邮件的加密、签名和完整性检查。', '', 0, '系统安全', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构09-13' AND q.is_deleted = 0);
UPDATE question SET intro = 'SSL、SSH、SET、Kerberos、PGP 分别用于什么场景？', answer = 'SSL 保护 Web 安全传输，和 HTTP 结合形成 HTTPS。SSH 保护远程登录等传输。SET 用于电子商务支付。Kerberos 基于可信第三方做身份认证。PGP 用于电子邮件的加密、签名和完整性检查。', question_type = 0,
       knowledge_point = '系统安全', exam_subject = '系统架构设计师'
WHERE name = '架构09-13' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第13题', 13 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构09-13' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '信息安全的五个基本要素是什么？', '机密性、完整性、可用性、可控性、可审查性。', '系统架构设计师', 1 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '信息安全的五个基本要素是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '机密性、完整性、可用性、可控性、可审查性。', exam_subject = '系统架构设计师', order_num = 1, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '信息安全的五个基本要素是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '对称加密适合什么场景，主要困难是什么？', '适合加密大量数据，速度快；主要困难是双方必须安全地共享同一把密钥。', '系统架构设计师', 2 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '对称加密适合什么场景，主要困难是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '适合加密大量数据，速度快；主要困难是双方必须安全地共享同一把密钥。', exam_subject = '系统架构设计师', order_num = 2, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '对称加密适合什么场景，主要困难是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '数字信封怎样保护对称密钥？', '用接收方的公钥加密对称密钥，只有持有对应私钥的一方能打开。', '系统架构设计师', 3 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '数字信封怎样保护对称密钥？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '用接收方的公钥加密对称密钥，只有持有对应私钥的一方能打开。', exam_subject = '系统架构设计师', order_num = 3, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '数字信封怎样保护对称密钥？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'MD5 和 SHA-1 的摘要长度分别是多少？', 'MD5 是 128 位，SHA-1 是 160 位。', '系统架构设计师', 4 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'MD5 和 SHA-1 的摘要长度分别是多少？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = 'MD5 是 128 位，SHA-1 是 160 位。', exam_subject = '系统架构设计师', order_num = 4, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'MD5 和 SHA-1 的摘要长度分别是多少？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '验证数字签名时使用谁的哪把密钥？', '使用签名者的公钥。', '系统架构设计师', 5 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '验证数字签名时使用谁的哪把密钥？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '使用签名者的公钥。', exam_subject = '系统架构设计师', order_num = 5, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '验证数字签名时使用谁的哪把密钥？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'CA 的主要职责是什么？', '签发、管理和撤销数字证书，并用自己的签名保证证书内容可信。', '系统架构设计师', 6 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'CA 的主要职责是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '签发、管理和撤销数字证书，并用自己的签名保证证书内容可信。', exam_subject = '系统架构设计师', order_num = 6, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'CA 的主要职责是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '访问控制表和能力表分别按什么组织权限？', '访问控制表按客体保存；能力表按主体保存。', '系统架构设计师', 7 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '访问控制表和能力表分别按什么组织权限？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '访问控制表按客体保存；能力表按主体保存。', exam_subject = '系统架构设计师', order_num = 7, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '访问控制表和能力表分别按什么组织权限？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'ARP 欺骗利用了什么漏洞？', '主机收到伪造的地址应答后，会刷新 IP 与 MAC 的对应关系，从而把流量引向攻击者。', '系统架构设计师', 8 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'ARP 欺骗利用了什么漏洞？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '主机收到伪造的地址应答后，会刷新 IP 与 MAC 的对应关系，从而把流量引向攻击者。', exam_subject = '系统架构设计师', order_num = 8, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'ARP 欺骗利用了什么漏洞？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'GB 17859 的五个保护等级从低到高是什么？', '用户自主保护、系统审计保护、安全标记保护、结构化保护、访问验证保护。', '系统架构设计师', 9 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'GB 17859 的五个保护等级从低到高是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '用户自主保护、系统审计保护、安全标记保护、结构化保护、访问验证保护。', exam_subject = '系统架构设计师', order_num = 9, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'GB 17859 的五个保护等级从低到高是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '网络级防火墙为什么可能漏掉伪装攻击？', '它主要检查数据包的外部属性，不深入检查包内数据。', '系统架构设计师', 10 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '网络级防火墙为什么可能漏掉伪装攻击？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '它主要检查数据包的外部属性，不深入检查包内数据。', exam_subject = '系统架构设计师', order_num = 10, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '网络级防火墙为什么可能漏掉伪装攻击？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'IDS 和 IPS 的关键差别是什么？', 'IDS 主要检测和告警；IPS 还能在入侵进入受保护网络前直接阻断。', '系统架构设计师', 11 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'IDS 和 IPS 的关键差别是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = 'IDS 主要检测和告警；IPS 还能在入侵进入受保护网络前直接阻断。', exam_subject = '系统架构设计师', order_num = 11, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'IDS 和 IPS 的关键差别是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'PGP 分别用什么做认证、加密和完整性检查？', '用 RSA 公钥证书做身份认证，用 IDEA 加密数据，用 MD5 检查完整性。', '系统架构设计师', 12 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'PGP 分别用什么做认证、加密和完整性检查？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '用 RSA 公钥证书做身份认证，用 IDEA 加密数据，用 MD5 检查完整性。', exam_subject = '系统架构设计师', order_num = 12, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'PGP 分别用什么做认证、加密和完整性检查？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'Kerberos 的认证基础是什么？', '依赖可信的第三方完成身份认证。', '系统架构设计师', 13 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'Kerberos 的认证基础是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '依赖可信的第三方完成身份认证。', exam_subject = '系统架构设计师', order_num = 13, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'Kerberos 的认证基础是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'HTTPS 默认使用哪个端口？', '443。它是 HTTP 与 SSL 结合后的安全网页协议。', '系统架构设计师', 14 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'HTTPS 默认使用哪个端口？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '443。它是 HTTP 与 SSL 结合后的安全网页协议。', exam_subject = '系统架构设计师', order_num = 14, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'HTTPS 默认使用哪个端口？' AND is_deleted = 0;

-- 10 软件工程
UPDATE learn_card SET title = '软件工程', summary = '软件工程', content = '## 第 1 页

软件工程基础知识历年真题考情：本章节每年会考12一15分左右。第二版更新：第二版教材里对应第5章，相关概念和定义改动的比较多，尤其是对于软件工程阶段的划分，传统的软件设计的阶段划分等，新教材里都删除了，也缺少了测试用例设计、运行维护阶段内容，这会导致大家做历年真题感觉陌生，这块的话我们会给大家按最新教材内容录制，同时通过每年最新直播讲题来讲往年真题的老的知讠囗占本章节对应57项目管理单独独立为一个章节，不在这里赘述。软件工程概述能力成熟度模型软件过程模型逆向工程需求工程系统设计测试基础知识系统运行与维护净室软件工程基于构件的软件工程软件工程概述（原）0软件开发生命周期：0软件定义时期：包括可彳亍研究和详细需求分析过程，任务是确定软件开发工程必须完成的总目标，具体可分成问题定义、可行性研究、需求分析等。0软件开发时期．就是软件的设计与实现，可分成概要设计、详细设计、编码、测试等。0软件运行和维护．就是扌巴软件产品移交给用户使用0软件系统的文档可以分为用户文档和系统文档两类，用户文档主要描述系统功能和使用方法，并不关系这些功能是怎样实现的；系统文档描述系统设计、实现和测试等各方面的内容0软件工程过程是指为获得软件产品包括以下4个方面活动：（1）p旧an）一一软件规格说明。规定软件的功能及其运行时的限制。（2）D（D。）一一软件开发。开发出满足规格说明的软件。（3）c(Check)——软件确认。确认开发的软件能够满足用户的需求。（4）A(Action)——软件演进。软件在运行过程中不断改进以满足客户新的需求。0软件系统工具通常可以按软件过程活动将软件工具分为：软件开发工具需求分析工具、设计工具、编码与排错工具、测试工具等。软件维护工具：版本控制工具、文档分析工具、开发信息库工具、逆向工程工具、再工程工具。软件里和软件支持工具：项目管理工具、配置管理工具、软件评价工具、软件开发工具的评价和选择。0软件设计四个活动：数据设计、架构（体系结构）设计、人机界面（接口）设计和过程设计

## 第 2 页

关键过。区域能力成熟度模型0能力成熟度模型CMM初始级(lnitia可重复级（Repeatable)fined)已管理级(Managed)优化级(optimized)软件过程的特点是杂乱无章，有时甚至很混乱，几乎没有明确定义的步骤，项目的成功完全依赖个人的努力和英雎式核心人物的作用建了基本的项目管理过程和实践来跟软件配置管理、软件质量保证、踪项目费用、进度和功能特性，有的过程准则来重复以前在同类项目中的与监督、软件项目策划、软件需成功。管理和工程两方面的软件过程已经文档化、标准化，并综合成整个软件开发组工程、集成软件管理、培训大纲织的标准软件过程。所有项目都采用根组织过程定义、组织过程集点据实际情况修改后得到的标准软件过程来发和维护软件软件子合同管理、软件项目跟踪求管理同行评审、组间协调、软件产品制定了软件过程和产品质量的详细度量软件质量管理和定量过程管理对软件过程和产品质量有定量的理解和控制。加强了定量分析，通过来自过程质量反过程更改管理、技术改革管理和馈和来自新观念、新技术的反馈使过程缺陷预防厶匕匕不断持续地改进。2能力成熟度模型0能力成熟度模型集成CMM | 疋若干过程模型的综合和改进，不仅仅软件，而是支持多个工程学科和领域的系统的、一致的过程改进框架，能适应现代工程的特点和需要，能提高过程的质量和工作效率。CMM俩种表示方法：（1）阶段式模型：类似于CMM，它关注组织的成熟度，五个成熟度模型如下：能力等幺初级已管理级特点过程不可预测且缺乏控制过程为项目服务过程为组织服务一过程已度量和控制优化级集中于过程改进和优化关键过程区域需求管理、项目计划、配置管理、项目监督与控制、供应商合同管理、度量和分析、过程和产品质量保证需求开发、技术解决方案、产品集成、验证、确认组织级过程焦点、组织级过程定义、组织级培训、集成项目管理、风险管理、集成化的团队、决策分析和解决方案、组织级集成环境组织过程性能、定量项目管理组织级改革与实施、因果分析和解决方案

## 第 3 页

2能力成熟度模型0其中2一5级对应的过程域如下图所示：度级己理级已义级定量營理级优化级过程域需求苣理、顶目计划，配首管理、顶目监督与控制、供应商合同理、度量和分折、过程和产品赓量保证求丹发，术解决方、产品隼成、验证、确认组织组过程焦点、组织级过程定义、组织级培训、隼成顶目笞理、风险管理、集成化的团队、决芾分析和解决方组织级集成环墳组织级过程性能、定黾顶目苣理组织改革与因果分析和鯤决方案2．连续式模型：关注每个过程域的能力，一个组织对不同的过程域可以达到不同的过程域能力等级。3．软件过程模型宝义阶段需乖分析设计开发阶段的码测试护阶段 '' 云行堆令瀑布模型（SDLC）：瀑布模型是一个经典的软件生命周期模型，般将软件开发分为可行性分析（计划）、需求分析、软件设计（概要设计、详细设计）、编码（含单元测试）、测试、运行维护等几个阶段。令瀑布模型特点（1）从上一项开发活动接受该项活动的工作对象作为输入（2）利用这一输入，实施该项活动应完成的工作内容（3）给出该项活动的工作成果作为输出传给下一项开发活动。（4）对该项活动的实施工作成果进行评审。若其工作成果得到确认，则继续进行下一项开发活动；否则返回前一项，甚至更前项的活动。尽量减少多个阶段间的反复。以相对来说较小的费用来开发软件

## 第 4 页

3．软件过程模型制过计划决定目际方案到阳制0市客户了估后险分析评百方案。讠只别思阝瓠消除阶风险分凰論分忻風陰分丨、型[0型2原型3生存期求磊#产详细橙计计划与的试计确 ` 《组装：0试：实理1试13开发《骑厑下二一产品令螺旋模型是一个演化软件过程模型，将原型实现的迭代特征与线性顺序（瀑布）模型中控制的和系统化的方面结合起来。在螺旋模型中，软件开发是一系列的增量发布0开发过程具有周期性重复的螺旋线状。四个象限分别标志每个周期所划分的四阶段：制订计划、风险分析、实施工程和客户评估。螺旋模型强调了风险分析，特另适用于庞大而复杂的、高风险的系统软件过程模型0原型化模型第一步就是创建一个快速原型，能够满足项目干系人与未来的用户可以与原型进行交互，再通过与相关干系人进行充分的讨论和分析，曰王取一丶丿肀清楚当前系统的需求，进行了充分的了解之后，在原型的基础上开发出用户满0原型法认为在很难一下子全面准确地提出用户需求的情况下，原型应当具备的特点如下。实际可行（2）具有最终系统的基本特征（3）构造方便、快速，造价低。原型法的特点在于原型法对用户的需求是动态响应、逐步纳入的。

## 第 5 页

33软件过程模型令增量模型．首先开发核心模块功能，而后与用户确认，之后再开发次核心模块的功能，即每次开发一部分功能，并与用户需求确认，最终完成项目开发，优先级最高的服务最先交付令特点：但由于并不是从系统整体角度规划各个模块，因此不利于模块划分。难点在于如何将客户需求划分为多个增量。与原型不用的是增量模型的每一次增量版本都可作为独立可操作的作品而原型的构造一般是为了演示。增量1分析增量2分析增量3分析设计设计设计编码编码编码设计增量1测试交付客户增量2瀏试交付客户增量3测试增量”分析软件过程模型编码交付客户增量“测试交付客户0喷泉模型：是一种以用户需求为动力，以对象作为驱动的模型，适合于面向对象的开发方法。使开发过程具有迭代性和无间隙性。0基于构件的开发模型CBSD：利用预先包装的构件来构造应用系统。构件可以是组织内部开发的构件，也可以是商品化成品软件构件。特点是增强了复用性，在系统开发过程中，会构建一个构件库，供其他系统复用，因此可以提高可靠性，节省时间和成本。令形式化方法模型：建立在严格数学基础上的一种软件开发方法，主要活动是生成计算机软件形式化的数学规格说明。

## 第 6 页

考试真题假设某软件公司与客户签订合同开发一个软件系统，系统的功能有较清晰的定义，且客户对交付时间有严格要求，则该系统的开发最适宜采用A.瀑布模型B原型模型cv模型答案：AD．螺旋模型解析：功能清晰，也即需求较明确，有这样的关键字都是考察瀑布模型，牢记总结的记忆关键字。以下关于螺旋模型的叙述中，不正确的是0A．它是风险驱动的，要求开发人员必须具有丰富的风险评估知识和经验B．它可以降低过多测试或测试不足带来的风险c，它包含维护周期，因此维护和开发之间没有本质区别D，它不适用于大型软件开发答案：D解析：螺旋模型的特点是风险分析，应对风险的都正确，螺旋模型适合大型软件开发。软件过程模型令敏捷模型开发宣一合同谈判、响应变化胜过遵循计划。个体和交互胜过过程和工具、可以工作的软件胜过面面俱到的文档、客户合作胜过短平快的会议孑小型版本发布少的文档合作为重 '' 客户直与、自动化试“适应性计胭整孬结对以 '' 试驱动开发自适应开发 '' 水晶方法基本原赃特征驱动开发多SCRUM，极限程4大价5大原则12个最佳实践/快速反简弟慳晟设逐步优质工作计划氵小型发布“体代码所有制等周工作4叼、时 '' 码怵佳令敏捷方法区别于其他方法的两个特点．（1）是 " 适应性 " 而非 " 预设性 '' （2）是 '' 面向人的 " 而非 " 面向过程的 '' 0敏捷方法的核心思想：（1）敏捷方法是适应型而非可预测型。拥抱变化，适应变化。（2）敏捷方法是以人为本，而非以过程为本。发挥人的特性。（3）迭代增量式的开发过程。以原型开发思想为基础，采用法代增量式开发，发行版本小型化。

## 第 7 页

软件过程模型0主要敏捷方法：（1）极限编程(xp)。基础和亻介值观是交流、朴素、反馈和勇气，即任何一个软件项目都可以从4个方面入手进行改善加强交流：从简单做起：寻求反馈；勇于实事求是0xp是一种近螺旋式的开发方法，它将复杂的开发过程分解为一个个相对比较简单的小周期通过积极的交流、反馈以及其他一系列的方法，开发人员和客户可以非常清楚开发进度、变化、待解决的问题和潜在的困难等，并根据实际情况及时地调整开发过程。令 × p提倡测试先行为了将以后出现bug的几率降到最低。（2）水晶系列方法。与 × p方法一样，都有以人为中心的理念，但在实践上有所不同。其目的是发展一种提倡 " 机动性的 " 方法，包含具有共陸的核心元素，每个都含有独特的角色、过程模式、工作产品和实践（3）并列争球法(scrum)。是一种迭代的增量化过程，扌巴每段时间（如30天）一次的迭代称为女需求的优先级别来实现产品，多个自组织和自治的小组并行地递增 " 冲刺 " (Sprint)实现产品。（4）特性驱动开发方法(FDD)。是一个 〕 一代的开发模型。认为有效的软件开发需要3个要素：人、过程和技术。有5个核心过程：开发整体对象模型、构造正列表、计划特征开发、特征设计和特征构建软件过程模型令统一过程模型(wp)令描述了如何有效地利用商业的、可靠的方氵去开发和部署软件重量级过程。RUP类似一个在线的指导者，它可以为所有方面和层次的程序开发提供指导方针、模版以及事例支持令软件开发生命周期是一个二维的软件开发模型，RUP中有9个核心工作流，如下：，业务建模理解待开发系统所在的机构及其商业运作，确保所有参与人员对待开发系统所在的机构有共同的认识，评估待开发系统对所在机构的影响。：定义系统功能及用户界面，使客户知道系统的功能，使开发人员理解系统的需求，为项目预算及计划提供基础。，分析与设计·把需求分析的结果转化为分析与设计模型。，实现：把设计模型转换为实现结果，对开发的代码做单元测试，将不同实现人员开发的模块集成为可执行系统。，测试：检查各子系统之间的交互、集成，验证所有需求是否均被正确实现，对发现的软件质量上的缺陷进行归档，对软件质量提出改进建议。打包、分发、安装软件，升级旧系统；培训用户及销售人员，并提供技术支持。，部署，配置与变更管理：跟踪并维护系统开发过程中产生的所有制品的完整性和一致性。，项目管理·为软件开发项目提供计划、人员分配、执行、监控等方面的指导，为风险管理提供框架。．环境为软件开发机构提供软件开发环境，即提供过程管理和工具的支持。

## 第 8 页

软件过程模型令把软件开发生命周期划分为多个循环每个循环生成产品的一个新的版本，每个循环依次由4个连续的阶段组成，每个阶段完成确定的任务。这4个阶段如下。初始阶段定义最终产品视图和业务模型，并确定系统范围细化阶段设计及确定系统的体系结构，制订工作计划及资源要求。构造阶段构造产品并继续演进需求体系结构、计划直至产品提交。移交阶段·把产品提交给用户使用令RUP中定义了如下一些核心概念理解这些概念对于理解RIJp很有帮助。角色：的问题。角色描述某个人或一个小组的行为与职责。预先定义了很多角色，如体系结构师、设计人员、实现人员、测试员和配置管理人员等，并对每一个角色的工作和职责都做了详尽的说明。How的问题活动是一个有明确目的的独立工作单元。制品What的问题。制品是活动生成、创建或修改的一段信息。．工作流：When的问题。工作流描述了一个有意义的连续的活动序列，每个工作流产生一些有价值的产品，并显示了角色之间的关系。软件过程模型令RUP的特点（1）用例驱动需求分析、设计、实现和测试等活动都是用例驱动的。（2）以体系结构为中心．包括系统的总体组织和全局控制、通信忄力议等。是一个多维的结构，会采用多个视图来描述。在典型的4+1视图模型中：令分析人员和测试人员关心的是系统的行为，会侧重于用例视图；令最终用户关心的是系统的功能，会侧重于逻辑视图；令程序员关心的是系统的配置、装配等问题，会侧重于实现视图；令系统集成人员关心的是系统的性能、可伸缩性、吞吐率等问题，会侧重于进程视图，令系统工程师关心的是系统的发布、安装、拓扑结构等问题，会侧重于部署视图。逻辑视图（LogicaIV1ew）进程视图（ProcessView)实现视图（lmplementationVrew）用例视图(UseCaseView）部署视图（DepIoymentView)（3）迭代与增量。把整个项目开发分为多个迭代过程。在每次选代中，只考虑系统的一部分需求，进行分析、设计、实现、测试和部署等过程；每次迭代是在己完成部分的基础上进行的，每次增加一些新的功能实现，以此进行下去，直至最后项目的完成。

## 第 9 页

66逆向工程0软件复用是将已有软件的各种有关知识用于建立新的软件，以缩减软件开发和维护的花费。软件复用是提高软件生产力和质量的一种重要技术。早期的软件复用主要是代码级复用，被复用的知识专指程序，后来扩大到包括领域知识、开发经验、设计决定、体系结构、需求、设计、代码和文档等一切有关方面逆向工程：软件的逆向工程是分析程序，力图在比源代码更高抽象层次上建立程序的表示过程逆向工程是设计的恢复过程。逆向工程的四个级别：实现级：包括程序的抽象语法树、符号表、过程的设计表示。结构级：包括反映程序分量之间相互亻衣赖关系的信息，例如调用图、结构图、程序和数据结构。功能级．包括反映程序段功能及程序段之间关系的信息，例如数据和控制流模型。领域级．包括反映程序分量或程序诸实体与应用领域概念之间对应关系的信息，例如E一R模型。其中，领域级抽象级别最高，完备性最低，实现级抽象级别最低，完备性最高逆向工程令与逆向工程相关的概念有重构、设计恢复、再工程和正向工程。（1）重构是指在同一抽象级别上转换系统描述形式（2）设计恢复是指借助工具从已有程序中抽象出有关数据设计、总体结构设计和过程设计等方面的信息。（3）再工程是指在逆向工程所获得信息的基础上修改或重构已有的系统，产生系统的一个新版本。再工程是对现有系统的重新开发过程包括逆向工程、新需求的考虑过程和正向工程三个步骤。它不仅能从已存在的程序中重新获得设计信息，而且还能使用这些信息来重构现有系统，以改进它的综合质量。在利用再工程重构现有系统的同时，一般会增加新的需求，包括增加新的功能和改善系统的性能。（4）正向工程是指不仅从现有系统中恢复设计信息，而且使用该信息去改变或重构现有系统以改善其整体质量。

## 第 10 页

考试真题应用系统构建中可以采用多种不同的技术，（）可以将软件某种形式的描述转换为更高级的抽象表现形式，而利用这些获取的信息，（）能够对现有系统进行修改或重构，从而产生系统的一个新版本。A．逆向工程((ReverseEngineering)B．系统改进(Systemlmprovement)c．设计恢复(DesignRecovery）D.再工程(Re-engineering)A．逆向工程((ReverseEngineering)B，系统改进（Systemlmprovement)c．设计恢复(DesignRecovery）D.再工程(Re-engineering)答案：A在软件系统工具中，版本控制工具属于（），软件评价工具属于（）。A．软件开发工具B．软件维护工具c编码与排错工具D，软件管理和软件支持工具A逆向工程工具，开发信息库工具c，编码与排错工具D，软件管理和软件支持工具答案：B解析：软件系统工具通常可以按软件过程活动将软件工具分为软件开发工具、软件维护工具、软件管理和软件支持工具。软件开发工具：需求分析工具、设计工具、编码与排错工具。软件维护工具：版本控制工具、文档分析工具、开发信息库工具、逆向工程工具、再工程工具。软件管理和软件支持工具：项目管理工具、配置管理工具、软件评价工具、软件开发工具的评价和选择。1软件需求令软件需求是指用户对系统在功能、行为、性能、设计约束等方面的期望是指用户解决问题或达到目标所需的条件或能力是系统或系统部件要满足合同、标准、规范或其他正式规定文档所需具有的条件或能力，以及反映这些条件或能力的文档说明。令分力需求开发和需求管理两大过程，如下所示：需求开发需求管理求获取/需求分析/需求定义儒求规格说书）/求验证求基线/变更控制/腼本控制/求跟踪需求状态跟踪

## 第 11 页

1软件需求令业务需求：反映企业或客户对系统高层次的目标要求，通常来自项目投资人、客户、市场营销部门或产品策划部门。通过业务需求可以确定项目视图和范围。0用户需求：描述的是用户的具体目标，或用户要求系统必须能完成的任务。即描述了用户能使用系统来做什么。通常采取用户访谈和问卷调查等方式，对用户使用的场景进行整理，从而建立用户需求。令系统需求从系统的角度来说明软件的需求包括功能需求、非功能需求和设计约束等。1）功能需求：也称为行为需求，规定了开发人员必须在系统中实现的软件功能用户利用这些功能来完成任务，满足业务需要。2）非功能需求：指系统必须具备的属性或品质，又可以细分为软件质量属性（如可维护性、可靠性、效率等）和其他非功能需求。3）设计约束：也称为限制条件或补充规约，通常是对系统的一些约束说明如必须采用国有自主知识产权的数据库系统，必须运行在UN丨x操作系统之下等。考试真题软件需求开发是指从情况收集、分析和评价到编写文档、评审等一系列产生需求的活动，分为获取情况、分析、（）和评审四个阶段。A，制订规格说明B，形成需求基线答案Ac．跟踪需求变更D，控制需求版本某软件公司正在承担开发一个字处理器的任务。在需求分析阶段，公司的相关人员整理出一些相关的系统需求，其中，“找出文档中的拼写错误并提供一个替换项列表来供选择替换拼错的词”“显示提供替换词的对话框以及实现整个文档范围的替换”属于（）；“用户能有效地纠正文档中的拼写错误”属于（）。A，业务需求A，业务需求A，业务需求答案：BB．用户需求B，用户需求B，用户需求c．功能需求c，功能需求c．功能需求D．性能需求D，性能需求D．性能需求

## 第 12 页

2需求获取是一个确定和理解不同的项目干系人的需求和约束的过程。0需求获取令常见的需求获取法包括：（1）用户访谈：1对1一3，有代表性的用户。其形式包括结构化和非结构化两种。（2）问卷调查：用户多，无法一一访谈。（3）采样：从种群中系统地选出有代表性的样本集的过程。样本数量：0．25*（可信度因子/错误率）2（4）情节串联板：一系列图片，通过这些图片来讲故事。（5）联合需求计划(JRP)：通过联合各个关键用户代表、系统分析师、开发团队代表一起，通过有组织的会议来讨论需求。（6）需求记录技术：任务卡片、场景说明、用户故事、volere白卡。考试真题需求获取是确定和理解不同的项目干系人的需求和约束的过程，需求获取是否科学、准备充分，对获取出来的结果影响很大。在多种需求获取方式中，（）方法具有良好的灵活性，有较宽广的应用范围，但存在获取需求时信息量大、记录较为困难、需要足鸲的领域知识等问题。（）方法基于数理统计原理，不仅可以用于收集数据，还可以用于采集访谈用户或者是采集观察用户，并可以减少数据收集偏差。（）方法通过高度组织的群体会议来分析企业内的问题，并从中获取系统需求。A．用户访谈A，用户访谈A，用户访谈答案：AB．问卷调查B，问卷调查B．问卷调查c．联合需求计划c．联合需求计划c，联合需求计划D．采样D，采样D．采样

## 第 13 页

需求分析0需求分析一个好的需求应该具有无二义性、完整性、一致性、可测试性、确定性、可跟踪性、正确性、必要性等特性，因此，需要分析人员把杂乱无章的用户要求和期望转化为用户需求，这就是需求分析的工作。需求分析的任务（1）绘制系统上下文范围关系图（2）创建用户界面原型（3）分析需求的可行性（4）确定需求的优先级（5）为需求建立模型（6）创建数据字典（7）使用QFD（质量功能部署）需求分析0结构化的需求分析结构化特点：自顶向下，逐步分解，面向数据三大模型：功能模型（数据流图）、行为模型（状态转换图）、数据模型(E-R图）以及数据字典。状态转换(STD)行为型/数据流/加工/数据存储/外部实体字典功能型数据流图(DFD)数据模型/状态（初态、终态）/事件/数据元素/数据结构孑数据流孑数据存储工逻辑实体联系图/外部实体〈ER）/实体/联系

## 第 14 页

需求分析0数据流图DFD基本图形元素：外部实体、加工、数据存储、数据流。(a）外部实体(b)加工或(c)数据存储〈忪s《艹）(d)数据流(DataF10w)3．需求分析1）数据流：由一组固定成分的数据组成，表示数据的流向。会员应用这个加工没有输出现有账号会员账号雇员账目数据从哪里来银行结算表3彐彐生成雇员银行结算表3．1一2创建新的会员账号这个加工没有输入冻结会员账号员状态雇员地址雇员信息表冻结账号通知应收账部门在DFD中，数据流的流向必须经过加工。2）加工：描述了输入数据流到输出数据流之间的变换，数据流图中常见的三种错误如图所示加工3．1，2有输入但是没有输出，称之为 '' 黑洞”加工3，1，3有输出但没有输入。称之为“奇迹”加工3．1.1中输入不足以产生输出，我们称之为“灰洞，3）数据存储：用来存储数据。4）外部实体（外部主体）：是指存在于软件系统之外的人员或组织，它指出系统所需数据的发源地（源）和系统所产生的数据的归宿地（宿）。

## 第 15 页

需求分析令分层数据流图小合格报名单考生报名单通知单分析表考试中心合格标准不合格报名单误成清单清单检验成绩单报名单合格1.1检查报名表考生名册编准考证号正式报名单登记考生报名单不合格1报名单报名登记表生考生通知单2统计成绩统计分析表成错误成格绩绩消单正确成绩清单(c)加工1的1层图合格标谁审定合格者生绩满误名成消单单阅卷站(a)顶层图2．3考生通知单制作通知单考生名册〈b)0层图需求分析令数据字典DD试题得分清单难度分析度分析考生名册分类统计分类统计表(d)加工2的1层图数据流图描述了系统的分解，但没有对图中各成分进行说明。数据字典就是为数据流图中的每个数据流、文件、加工，以及组成数据流或文件的数据项做出说明数据字典有以下4类条目：数据流、数据项、数据存储和基本加工。与或重复加工逻辑也称为“小说明，和判定树3种举例及说明+b，表小x由a和b红L成砂]，表示x山口或b组成艹 { a } ，表示x山0个或多个a纟月成常用的加工逻辑描述方法有结构化语言、判定表

## 第 16 页

45需求定义0需求定义（软件需求规格说明书SRS）是需求开发活动的产物，编制该文档的目的是使项目干系人与开发团队对系统的初始规定有一个共同的理解，使之成力整个开发工作的基础。SRS是软件开发过程中最重要的文档之一，对于任何规模和性质的软件项目都不应该缺少。令需求定义方法（1）严格定义也称为预先定义，需求的严格定义建立在以下的基本假设所有需求都能够被预先定义开发人员与用户之间能够准确而清晰地交流。采用图形（或文字）可以充分体现最终系统。（2）原型方法，迭代的循环型开发方式，需要注意的问题：并非所有的需求都能在系统开发前被准确地说明。项目干系人之间通常都存在交流上的困难，原型提供了克该服困难的一个手段。特点：需要实际的、可供用户参与的系统模型。有合适的系统开发环境。反复是完全需要和值得提倡的，需求一旦确定，就应遵从严格的方法。需求验证0需求验证：也称为需求确认，目的是与用户一起确认需求无误，对需求规格说明书SAS进行评审和测试，包括两个步骤需求评审：正式评审和非正式评审。需求测试：设计概念测试用例。0需求验证通过后，要请用户签字确认，作为验收标准之一，此时，这个需求规格说明书就是需求基线，不可以再随意更新，如果需要更改必须走需求变更冫月礻王0

## 第 17 页

6需求管理0定义需求基线：通过了评审的需求说明书就是需求基线，下次如果需要变更需求，就需要按照流程来一步步进行。需求的流程及状态如下图所示：设计完成编码完成通过通过单元测 '' 评审通过集通过用户验被建议未通过评审被拒絶6．需求管理被实现被验0被交付取消取消被丢亓图11一17需求状态的变化0需求变更和风险变更请求PM和团队评估影响将评估结果通知项目干系人（客户）审批执行变更记录变更实施情况分发新文档同意不同意取消变更主要关心需求变更过程中的需求风险管理，带有风险的做法有：无足鸲用户参与、忽略了用户分类、用户需求的不断增加、模棱两可的需求、不必要的特性、过于精简的SRS,不准确的估算。0变更产生的原因：外部环境的变化、需求和设计做的不够完整、新技术的出现、公司机构重组造成业务流程的变化0变更控制委员会CCB也称为配置控制委员会，其任务时对建议的配置项变更做出评价、审批，以及监督已经批准变更的实施。

## 第 18 页

6需求管理0双向跟踪，两个层次，如下图所示：跟踪正向跟踪软件原始需求需求反向跟踪用例UC-I原始FR-IFR-2FR-mU02UC-3UC-n正向跟踪下游工作反向跟踪0正向跟踪表示用户原始需求是否都实现了，反向跟踪表示软件实现的是否都是用户要求的，不多不少，可以用原始需求和用例表格（需求跟踪矩阵）来表0若原始需求和用例有对应，则在对应栏打对号，若某行都没有对号，表明原始需求未实现，正向跟踪发现问题；若某列都没有对号，表明有多余功能用例，软件实现了多余功能，反向跟踪发现问题。考试真题（）是关于需求管理正确的说法。A为达到过程能力成熟度模型第二级，组织机构必须具有3个关键过程域B．需求的稳定性不属于需求属性c．需求变更的管理过程遵循变更分析和成本计算、问题分析和变更描述、变更实现的顺序D．变更控制委员会对项目中任何基线工作产品的变更都可以做出决定答案：D在结构化分析中，用数据流图描述（）。当采用数据流图对一个图书馆管理系统进行分析时，（）是一个外部实体。A数据对象之间的关系，用于对数据建模B数据在系统中如何被传送或变换，以及如何对数据流进行变换的功能或子功能，用于对功能建模c．系统对外部事件如何响应，如何动作，用于对行为建模D数据流图中的各个组成部分A.读者B．图书c．借书证D．借阅答案：BA

## 第 19 页

输入NMod(N，I)=0？是否I=I+I直到I>N“0．5或K=I是K打印 " 素纩打印 " 非素数m。0d00讼的《《urn以曰：《0．PADFI*IU.11处理流程设计0流程表示工具程序流程图（programFIOWDiagram，PFD)用一些图框表示各种操作，它独立于任何一种程序设计语言，比较直观、清晰，易于学习掌握。任何复杂的程序流程图都应该由顺序、选择和循环结构组合或嵌套而成。也是流程描述工具，用来描述构成软件系统的每个模块的输入、输出和数IPO图据加工Ns图容易表示嵌套和层次关系，并具有强烈的结构化特征。但是当问题很复杂时，N一s图可能很大，因此不适合于复杂程序的设计问题分析图(PAD)是一种支持结构化程序设计的图形工具。PAD具有清晰的逻辑结构、标准化的图形等优点，更重要的是，它引导设计人员使用结构化程序设计方法，从而提高程序的质量。处理流程设计令业务流程重组BPRBPR是对企业的业务流程进行根本性的再思考和彻底性的再设计，从而获得可以用诸如成本、质量、服务和速度等方面的业绩来衡量的显著性的成就。BPR设计原则、系统规划和步骤如下图所示/以流程为中心的原则/团队管理原则丿认为本）/以客户为导向的原则战略规划》项目的启动基本原则/流规划基于BPR的系统规划/数据规划/功能规划系统实施》拟订变革计划 > 建立项目团队 > 分析目标流程》重新设计目标流程》实施新的设计》扌卖改进 > 新开始

## 第 20 页

1处理流程设计0业务流程管理BPMBPM是一种以规范化的构造端到端的卓越业务流程为中心，以持续的提高组织业务绩效为目的的系统化方法。BPM与BPR管理思想最根本的不同就在于流程管理并不要求对所有的流程进行再。构造卓越的业务流程并不是流程再造，而是根据现有流程的具体情况，对流程进行规范化的设计流程管理包含三个层面：规范流程、优化流程和再造流程考试真题流程设计的任务是设计出系统所有模块和它们之间的相互关系，并具体设计出每个模块内部的功能和处理过程。以下关于流程设计的叙述，正确的是（）A．任何复杂的程序流程图都应该由顺序、选择、循环结构构成B 」 po图不适合用来进行流程设计c．PAD图是一种支持原型化设计方法的图形工具D．N一s图容易表示嵌套关系和层次关系，特别适合于设计非常复杂的流程答案：A业务流程重组(BusinessProcessReengineering,BPR）是针对企业业务流程的基本问题进行回顾，其核心思路是对业务流程的（）改造，BPR过程通常以（）为中心。A、增量式A、流程答案：BAB、根本性B、需求c、迭代式C、组织D、保守式D、资源

## 第 21 页

22系统设计令系统设计主要目的：为系统制定蓝图，在各种技术和实施方法中权衡利弊，精心设计，合理地使用各种资源，最终勾画出新系统的详细设计方法。0系统设计方法：结构化设计方法，面向对象设计方法令系统设计的主要内容，概要设计、详细设计0概要设计基本任务：又称为系统总体结构设计是将系统的功能需求分配给软件模块，确定每个模块的功能和调用关系，形成软件的模块结构图，即系统结构图0详细设计的基本任务：模块内详细算法设计、模块内数据结构设计、数据库的物理设计、其他设计（代码、输入/输出格式、用户界面）、编写详细设计说明书、评审系统设计0系统设计基本原理抽象化；自顶而下，逐步求精；信息隐蔽；模块独立（高内聚，低耦合）。0系统设计原则保持模块的大小适中；尽可能减少调用的深度；多扇入，少扇出；单入口，单出口；模块的作用域应该在模块之内；功能应该是可预测的。

## 第 22 页

系统设计2令系统设计基本原理抽象、模块化、信息隐蔽、模块独立。衡量模块独立程度的标准有两个：耦合性和内聚性。内聚程度从低到高如下表坝序执行、输入为输其同作用、缺一不可所示：内聚分类偶然内聚逻辑内聚通訁内0宇内康功能内聚定义一个模块内的各处元素之间没有任何联系模块内执行若十个过辑上相似的功能，通过逻辑相似、参数决定 ` ，参数确定该模块只成殛一个功矜时间内漾把需要同时执行的动作组合在一起形成的模块。过程内船。一个模块完成多个任务，这些任务必须按指定的过程执彳0模块内的所有处理元素都在同一个数据结构上揉作，或者各处过使用相同的输入数据或者产生相同的输数据、！，一个模块中的．各个处翌兀素都密切相关于同一功能且须顺序执0前一个功能元素的輸出就是下一个功能元素的輸 № 最强的内，模块内的所有元素其同作用完2成一个功能，缺一不可．，系统设计0耦合程度从低到高如下表所示：《耦合分类定义无直接耦合，，两个模块之间没有直接的关系，它们分别数据耦合标记耦合控制耦合外部耦合公共耦合内容耦合从属于不同模块的控制与调用，不传递任何信息两个模块之间有调用关系，传递的是简单的数据值，相当于高级语言中的值传递．，两个模块之间传递的是数据结构．：，一个模块调用另一个模块时，传递的是控制变量被调用模块通过该控制变量的值有选择的执行模块内的某一功能模块间通过软件之外的环境联合（如I/O将模块耦合到特定的设备、格式、通信协议上）时。通过一个公共数据环境相互作用的那些模块间的耦合． 〕 当一个模块直接使用另一个模块的内部数据，或通过非正常入囗转入另一个模块内部时：记忆关键字无直接关系同时执彳指定的过程顺宇、相同据结构、相同输入输：记忆关键字无接关系传递数据值调用传递数据结构．：，控制变量、选择执行某一功能软件外部环境“公共数据结构． 〕 模块内部关联，，

## 第 23 页

考试真题某模块中各个处理元素都密切相关于同一功能且必须顺序执行，前一处理元素的输出就是下一处理元素的输入，则该模块的内聚类型为（）内聚A、过程答案：cB、时间c、顺序D、逻辑已知模块A给模块B传递数据结构x，则这两个模块的耦合类型为（）。A．数据耦合B．公共耦合c．外部耦合D．标记耦合答案：D解析．特别说明是数据结构，不是数据，数据结构是标记耦合考试真题系统设计是根据系统分析的结果，完成系统的构建过程。系统设计的主要内容包括（），系统总体结构设计的主要任务是将系统的功能需求分配给软件模块，确定每个模块的功能和调用关系，形成软件的（）。A，概要设计和详细设计c，部署设计和用例设计A，用例图答案：AB，模块结构图B．架构设计和对象设计D，功能设计和模块设计c，系统部署图D，类图以下关于软件系统模块结构设计的叙述中，正确的是（）。A，当模块扇出过大时，应把下级模块进一步分解为若干个子模块B．当模块扇出过小时，应适当增加中间的控制模块c，模块的扇入大，表示模块的复杂度较高D，模块的扇入大，表示模块的复用程度高答案：D

## 第 24 页

31人机界面设计0人机界面设计三大黄金原则：置于用户控制之下减少用户的记忆负担保持界面的一致性·以不强迫用户进入不必要的或不希望的动作的方式来定义交互方式·提供灵活的交互·允许用户交互可以被中断和消·当技能级别增加时可以使交互流水化并允许定制交互．使用户隔内部枝术细节·设计应允许用户和出现在屏上的对象直接交互·减少对短期记忆的要求·建立有意义的省·定义直觉性的捷径·界面的视觉布咼应该基于真实世界的隐喻·以不断进屐的方式揭示信息·允许用户将当前任务放入有意义的语境·在应用糸列内保持一致性·如过去的交互型已建立起了用户期望，除非有迫不得已的理由，不要改变它测试原则和方法令系统测试是为了发现错误而执行程序的过程发现的错误的测试测试原则：0应尽早并不断的进行测试；成功的测试是发现了至今尚未0测试工作应该避免由原开发软件的人或小组承担；0在设计测试方案时，不仅要确定输入数据，而且要根据系统功能确定预期的输出结果；0既包含有效、合理的测试用例，也包含不合理、失效的用例；0检验程序是否做了该做的事，且是否做了不该做的事；0严格按照测试计划进行，0妥善保存测试计划和测试用例；0测试用例可以重复使用或追加测试。

## 第 25 页

12测试原则和方法0软件测试方法可分为静态测试和动态测试。令静态测试：指被测试程序不在机器上运行而采用人工检测和计算机辅助静态分析的手段对程序进行检测，包括对文档的静态测试和对代码的静态测试。对文档的静态测试主要以检杳单的形式进行，而对代码的静态测试，包括桌前检查、代码审查、代码走查的方式。使用这种方法能够有效地发现30％一70％的逻辑设计和编码错误。令动态测试：指在计算机上实际运行程序进行软件测试，一般采用白盒测试和盒测试方法。黑盒测试法：功能性测试，不了解软件代码结构，根据功能设计用例，测试软件功能。白盒测试法：结构性测试，明确代码流程，根据代码逻辑设计用例，进行用例覆盖。测试阶段（1）单元测试：也称为模块测试，测试的对象是可独立编译或汇编的程序模块软件构件或00软件中的类（统称为模块），测试亻衣据是软件详细设计说明书。（2）集成测试：目的是检查模块之间，以及模块和已集成的软件之间的接口关系并验证已集成的软件是否符合设计要求。测试亻衣据是软件概要设计文档（3）确认测试：主要用于验证软件的功能、性能和其他特性是否与用户需求一致。根据用户的参与程度，通常包括以下类型：内部确认测试：主要由软件开发组织内部按照SRS进行测试Alpha测试：用户在开发环境下进行测试。Beta测试：用户在实际使用环境下进行测试，通过改测试后，产品才能交付用户。验收测试：针对SRS，在交付前以用户为主进行的测试。其测试对象为完整的、集成的计算机系统。验收测试的目的是，在真实的用户工作环境下，检验软件系统是否满足开发技术合同或SRS。验收测试的结论是用户确定是否接收该软件的主要亻衣据。除应满足一般测试的准入条件外，在进行验收测试之前，应确认被测软件系统已通过系统测试。

## 第 26 页

2测试阶段（4）系统测试．测试对象是完整的、集成的计算机系统；测试的目的是在真实系统工作环境下，验证完成的软件配置项能否和系统正确连接，并满足系统/子系统设计文档和软件开发合同规定的要求。测试亻衣据是用户需求或开发合同。主要内容包括功能测试、健壮性测试、性能测试、用户界面测试、安全性测试、安装与反安装测试等，其中，最重要的工作是进行功能测试与性能测试。功能测试主要采用黑盒测试方法；性能测试主要指标有响应时间、吞吐量、并发用户数和资源利用率等。（5）配置项测试：测试对象是软件配置项，测试目的是检验软件配置项与SRS的致性。测试的亻衣据是SRS。在此之间，应确认被测软件配置项已通过单元测试和集成测试。（6）回归测试：测试目的是测试软件变更之后，变更部分的正确性和对变更需求的符合性，以及软件原有的、正确的功能、性能和其他规定的要求的不损害性考试真题软件确认测试也称为有效性测试，主要验证（）。确认测试计划通常是在需求分析阶段完成的。根据用户的参与程度不同，软件确认测试通常包括（）。A系统中各个单元模块之间的协作性B．软件与硬件在实际运行环境中能否有效集成c，软件功能、性能及其它特性是否与用户需求一致D，程序模块能否正确实现详细设计说明中的功能、性能和设计约束等要求A.黑盒测试和白盒测试B．一次性组装测试和增量式组装测试c．内部测试、Beta和验收测试D，功能测试、性能测试、用户界面测试和安全性测试答案：c软件测试一般分为两个大类：动态测试和静态测试。前者通过运行程序发现错误，包括（）等方法；后者采用人工和计算机辅助静态分析的手段对程序进行检测，包括0等方法。A，边界值分析、逻辑覆盖、基本路径B．桌面检查、逻辑覆盖、错误推测c．桌面检查、代码审查、代码走查D，错误推测、代码审查、基本路径A．边界值分析、逻辑覆盖、基本路径B．桌面检查、逻辑覆盖、错误推测c．桌面检查、代码审查、代码走查D．错误推测、代码审查、基本路径答案：A，C

## 第 27 页

33测试用例的设计0黑盒测试用例：将程序看做一个黑盒子，只知道输入输出，不知道内部代码，由此设计出测试用例，分为下面几类．令等价类划分：把所有的数据按照某种特性进行归类，而后在每类的数据里选取一个即可。等价类测试用例的设计原则：设计一个新的测试用例，使其尽可能多地覆盖尚未被覆盖的有效等价类，重复这一步，直到所有的有效等价类都被覆盖为止；设计一个新的测试用例，使其仅覆盖一个尚未被覆盖的无效等价类，重复这一步，直到所有的无效等价类都被覆盖为止。0边界值划分：将每类的边界值作为测试用例，边界值一般为范围的两端值以及在此范围之外的与此范围间隔最小的两个值，如年龄范围为0一150，边界值为一1，151四个。0，150，0错误推测：没有固定的方法，凭经验而言，来推测有可能产生问题的地方，作为测试用例进行测试。0因果图：由一个结果来反推原因的方法，具体结果具体分析，没有固定方法。测试用例的设计白盒测试用例：知道程序的代码逻辑，按照程序的代码语句，来设计覆盖代码分支的测试用例，覆盖级别从低至高分为下面几种：（1）语句覆盖sc，逻辑代码中的所有语句都要被执行一遍，覆盖层级最低为执行了所有的语句，不代表执行了所有的条件判断。（2）判定覆盖DC．逻辑代码中的所有判断语句的条件的真假分支都要覆盖一次。句覆盖（SC） × =4，Y=2，Z0sacbed又分支罱蓋=1Yå Z=O（X=3，Y=2，Z=Isabedby > 1）&（y=詈2）

## 第 28 页

测试用例的设计（3）条件覆盖cc：针对每一个判断条件内的每一个独立条件都要执行一遍真和（4）条件判定组合覆盖CDC：同时满足判定覆盖和条件覆盖 × =1，Y=2，Z=Osacbed × =2·Y=I，Z=《sabedZ条件判定组合盖（（），丫，Z=Isabd测试用例的设计（5）路径覆盖：逻辑代码中的所有可行路径都覆盖了，覆盖层级最高路径覆盖 × =3·Y=2·Z=O0Z=Isabdsacbedsacbdsabed

## 第 29 页

考试真题招聘系统要求求职的人年龄在20岁到60岁之间（含），学历为本科、硕士或者博士，专业为计算机科学与技术、通信工程或者电子工程。其中（）不是好的测试用例。A.（20，本科，电子工程）c.（18，大专，电子工程）答案：c以下关于测试的叙述中，正确的是（）。B.（18，本科，通信工程）D.（25，硕士，生物学）A．实际上，可以采用穷举测试来发现软件中的所有错误B．错误很多的程序段在修改后错误一般会非常少c，测试可以用来证明软件没有错误D．白盒测试技术中，路径覆盖法往往能比语句覆盖法发现更多的错误答案：D考试真题采用白盒测试方法对下图进行测试，设计了4个测试用例：．（ × ：0，y=3),（ × =1，y=2），O（ × ：一1，y=2), @(x=3.y=1)0至少需要测试用例．@才能完成（35）覆盖，至少需要测试用例．@0或．@ @才能完成（36）覆盖。A.讠吾句c判定/条件A语句c判定/条件答案：ADB条件D．路径B条件D．路径语句A(Y>2)x < 1月(y=l)语句B解析：可根据问题将测试用例代入执行，．@会执行语句A和语句B，但只覆盖第一个条件，因此是语句覆盖；．2覆盖了第一个条件的真假，执行了第一个条件的Y和N以及第二个条件的N，而O或者@又执行到了第二个条件的Y，因此流程中所有分支都走到了，是路径覆盖。

## 第 30 页

45调试令测试是发现错误，调试是找出错误的代码和原因令调试需要确定错误的准确位置；确定问题的原因并设法改正；改正后要进行回归测试。令调试的方法有：蛮力法、回溯法（从出错的地方开始，向回找）、原因排除法（找出所有可能的原因，逐一进行排除，具体包括演绎法、归纳法、二分软件度量令软件的两种属性外部属性指面向管理者和用户的属性，可直接测量为性能指标。内部属性指软件产品本身的的属性，如可靠性等，只能间接测量令McCabe度量法·又称为环路复杂度，假设有向图中有向边数为m，节点数为n，则此有向图的环路复杂度为m一n+2．注意m和n代表的含义不能混淆，可以用一个最简单的环路来做特殊值记忆此公式，另外，针对一个程序流程图，每一个分支边（连线）就是一条有向边，每一条语句（语句框）就是一个顶点。

## 第 31 页

考试真题下图用白盒测试方法进行测试，图中有（）条路径，采用McCabe度量计算该程序图的环路复杂性为（）D、6答案：BB1·系统转换集成高水平低价值、低水平低价值淘汰水平高价值业务价值低水干高价值继承0遗留系统是指任何基本上不能进行修改和演化以满足新它通常具有以下特占的变化了的业务需求的信息系统（1）系统虽然完成企业中许多重要的业务管理工作，但仍然不能完全满足要求一般实现业务处理电子化及部分企业管理功能，很少涉及经营决策。（2）系统在性能上已经落后，采用的技术已经过时。例如，多采用主机/终端形式或小型机系统，软件使用汇编语言或第三代程序设计语言的早期版本开发，使用文件系统而不是数据库。（3）通常是大型的软件系统，已经融入企业的业务运作和决策管理机制之中，维护工作十分困难。（4）没有使用现代信息系统建设方法进行管理和开发，现在基本上已经没有文档，很难理解

## 第 32 页

12系统转换0系统转换是指新系统开发完毕，投入运行，取代现有系统的过程，需要考虑多方面的问题，以实现与老系统的交接，有以下三种转换计划．令直接转换现有系统被新系统直接取代了，风险很大，适用于新系统不复杂，或者现有系统已经不能使用的情况。优点是节省成本。令并行转换新系统和老系统并行工作一段时间，新系统经过试运行后再取代，若新系统在试运行过程中有问题，也不影响现有系统的运行，风险极小，在试运行过程中还可以比较新老系统的性能，适用于大型系统。缺点是耗费人力和时间资源，难以控制两个系统间的数据转换。令分段转换分期分批逐步转换，是直接和并行转换的集合，将大型系统分为多个子系统，依次试运行每个子系统，成熟一个子系统，就转换一个子系统。同样适用于大型项目，只是更耗时，而且现有系统和新系统间混合使用，需要协调好接口等问题。令数据转换与迁移：将数据从旧数据库迁移到新数据库中。有三种方法：系统切换前通过工具迁移、系统切换前采用手工录入系统切换后通过新系统生成。系统维护0系统的可维护性可以定义为维护人员理解、改正、改动和改进这个软件的难易程度，其评价指标如下：（1）易分析性。软件产品诊断软件中的缺陷或失效原因或识别待修改部分的能力。（2）易改变性。软件产品使指定的修改可以被实现的能力，实现包括编码、设计和文档的更改。（3）稳定性。软件产品避免由于软件修改而造成意外结果的能力。（4）易测试性。软件产品使已修改软件能被确认的能力。（5）维护性的亻衣从性。软件产品遵循与维护性相关的标准或约定的能力。0系统维护包括硬件维护、软件维护和数据维护苴中软件维护类型如下正确性维护发现了bug而进行的修改。适应性维护．由于外部环境发生了改变，被动进行的对软件的修改和升级。完善性维护．基于用户主动对软件提出更多的需求，修改软件，增加更多的功能，使其比之前的软件功能、性能更高，更加完善。预防性维护．对未来可能发生的bug进行预防性的修改。

## 第 33 页

考试真题化策略为（）。A．淘汰B，继承c，改造D．集成答案：D考试真题对于遗留系统的评价框架如下图所示，那么处于“高水平、低价值 " 区的遗留系统适合于采用的演高水平低价值低水平低价值高水平高价值业务价值低水平高价值以下关于软件维护和可维护性的叙述中，不正确的是0。A软件维护要解决软件产品交付用户之后运行中发生的各种问题B软件的维护期通常比开发期长得多，其投入也大得多c进行质量保证审查可以提高软件产品的可维护性D提高可维护性是在软件维护阶段考虑的问题答案：D某企业由于外部市场环境和管理需求的变化对现有软件系统提出新的需求，则对该软件系统进行的维护属于维护。A正确性答案：cB完善性c适应性D预防性

## 第 34 页

净室软件工程0净室软件工程是一种应用数学与统计学理论以经济的方式生产高质量软件的工程技术力图通寸严格的工程化的软件过程达到开发中的零缺陷或接近零缺陷。净室方法不是先制作一个产品，再去氵肖除缺陷，而是要求在规约和设计中氵肖除错误，然后以 " 净 " 的方式制作，可以降低软件开发中的风险，以合理的成本开发出高质量的软件。令在净室软件工程背后的哲学是：通过在第1次正确地书写代码增量，并在测试前验证它们的正确性，来避免对成本很高的错误氵肖除过程的依赖。它的过程模型是在代码增量积聚到系统的过程的同时，进行代码增量的统计质量验证。它甚至提倡开发者不需要进行单元测试而是进行正确性验证和统计质量控制。0净室软件工程(CSE)的理论基础主要是函数理论和抽样理论令净室软件工程应用技术手段1．统计过程控制下的增量式开发。2．基于函数的规范与设计。3．正确性验证。的核心4．统计测试和软件认证。令净室软件工程在使用过程的一些缺点（1）太理论化，需要更多的数学知识。其正确性验证的步骤比较困难且比较耗时。（2）csE开发小组不进行传统的模块测试，这是不现实的。（3）csE也会带有传统软件工程的一些弊端。基于构件的软件工程令基于构件的软件工程(CBSE)是一种基于分布对象技术、强调通过可复用构件设计与构造软件系统的软件复用途径。CBSE体现了购买而不是重新构造的哲学，将软件开发的重点从程序编写转移到了基于己有构件的组装。用于的构件应该具备以下特征。（1）可组装型对于可组装的构件，所有夕卜部交互必须通过公开定义的接口进行。同时它还必须对自身信息的外部访问。可部署性：软件必须是自包含的，必须能作为一个独立实体在扌是供其构件模型实现的构件平台上运行。构件总是二进制形式，无须在部署前编译。（3）文档化构件必须是完全文档化的，用户根据文档来判断构件是否满足需求。（4）独立性．构件应该是独立的，应该可以在无其他特殊构件的情况下进行组装和部署，如确实需要其他构件提供服务，则应显示声明。（5）标准化构件标准化意味着在cBSE过程中使用的构件必须符合某种标准化的构件模型。构件模型定义了构件实现、文档化以及开发的标准，其包含的模型要素为：令接口。构件通过构件接口来定义，构件模型规定应如何定义构件接口以及在接口定义中应该包含的要素，如操作名、参数以及异常等。0使用信息。为使构件远程分布和访问，必须给构件一个特定的、全局唯一的名字或句柄。构件元数据是构件本身相关的数据，比如构件的接口和属性信息。令部署。构件模型包括一个规格说明，指出应该如何打包构件使其部署成为一个犭虫立的可执行实体。部署信息中包含有关包中内容的信息和它的二进制构成的信息。

## 第 35 页

基于构件的软件工程0构件模型提亻共了一组被构件使用的通用服务，这种服务包括以下两种。平台服务允许构件在分布式环境下通信和互操作。支持服务，这是很多构件需要的共性服务。例如，构件都需要的身份认证服务。中间件实现共性的构件服务，并提供这些服务的接口。0cBSE过程是支持基于构件组装的软件开发过程，过程中的6个主要活动．系统需求概览、识别候选构件、根据发现的构件修改需求、体系结构设计、构件定制与适配、组装构件创建系统0CBSE过程与传统软件开发过程不同点（1）早期需要完整的需求，以便尽可能多地识别出可复用的构件。（2）在过程早期阶段根据可利用的构件来细化和修改需求。如果可利用的构件不能满足用户需求，就应该考虑由复用构亻牛支持的相关需求。（3）在系统体系结构设计完成后，会有一个进一步的对构件搜索及设计精化的活动。可能需要为某些构件寻找备用构件，或者修改构件以适合功能和架构的要求。（4）开发就是将己经找到的构件集成在一起的组装过程基于构件的软件工程令构件组装是指构件相互直接集成或是用专门编写的 " 胶水代码 " 将它们整合在一起来创造一个系统或另一个构件的过程。常见的组装构亻牛有以下3种组装方式。·顺序组装通过按顺序调用己经存在的构件，可以用两个已经存在的构件来创造一个新的构件。1如上一个构件输出作为下一个构件的输入。2层次组装。这种情况发生在一个构件直接调用自另一个构亻牛所提供的服务时。被调用的构件为调用的构件提供所需的服务。二者之间接口匹配兼容。3叠加组装。这种情况发生在两个或两个以上构件放在一起来创建一个新构件的时候。这个新构件合并了原构件的功能，从而对夕卜提供了新的接囗。夕卜部应用可以通过新接口来调用原有构件的接口，而原有构件不互相依赖，也不互相调用。这种组装类型适合于构件是程序单元或者构件是服务的情况。0构件组装的三种不兼容问题（通过编写适配器解决）（1）参数不兼容。接口每一侧的操作有相同的名字，但参数类型或参数个数不相同。（2）操作不兼容。提供接口和请求接囗的操作名不同。（3）操作不完备一 ^ 构件的提供接口是另一个构件请求接口的一个子集，或者相反。',
       category = '系统架构设计师', plan_date = @today + INTERVAL 10 DAY, status = 1, article_id = NULL
WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '架构学习卡片 10' OR title = '软件工程' OR plan_date = @today + INTERVAL 10 DAY);
INSERT INTO learn_card (bootcamp_id, title, summary, content, category, plan_date, est_minutes, status, order_num)
SELECT @archBc, '软件工程', '软件工程', '## 第 1 页

软件工程基础知识历年真题考情：本章节每年会考12一15分左右。第二版更新：第二版教材里对应第5章，相关概念和定义改动的比较多，尤其是对于软件工程阶段的划分，传统的软件设计的阶段划分等，新教材里都删除了，也缺少了测试用例设计、运行维护阶段内容，这会导致大家做历年真题感觉陌生，这块的话我们会给大家按最新教材内容录制，同时通过每年最新直播讲题来讲往年真题的老的知讠囗占本章节对应57项目管理单独独立为一个章节，不在这里赘述。软件工程概述能力成熟度模型软件过程模型逆向工程需求工程系统设计测试基础知识系统运行与维护净室软件工程基于构件的软件工程软件工程概述（原）0软件开发生命周期：0软件定义时期：包括可彳亍研究和详细需求分析过程，任务是确定软件开发工程必须完成的总目标，具体可分成问题定义、可行性研究、需求分析等。0软件开发时期．就是软件的设计与实现，可分成概要设计、详细设计、编码、测试等。0软件运行和维护．就是扌巴软件产品移交给用户使用0软件系统的文档可以分为用户文档和系统文档两类，用户文档主要描述系统功能和使用方法，并不关系这些功能是怎样实现的；系统文档描述系统设计、实现和测试等各方面的内容0软件工程过程是指为获得软件产品包括以下4个方面活动：（1）p旧an）一一软件规格说明。规定软件的功能及其运行时的限制。（2）D（D。）一一软件开发。开发出满足规格说明的软件。（3）c(Check)——软件确认。确认开发的软件能够满足用户的需求。（4）A(Action)——软件演进。软件在运行过程中不断改进以满足客户新的需求。0软件系统工具通常可以按软件过程活动将软件工具分为：软件开发工具需求分析工具、设计工具、编码与排错工具、测试工具等。软件维护工具：版本控制工具、文档分析工具、开发信息库工具、逆向工程工具、再工程工具。软件里和软件支持工具：项目管理工具、配置管理工具、软件评价工具、软件开发工具的评价和选择。0软件设计四个活动：数据设计、架构（体系结构）设计、人机界面（接口）设计和过程设计

## 第 2 页

关键过。区域能力成熟度模型0能力成熟度模型CMM初始级(lnitia可重复级（Repeatable)fined)已管理级(Managed)优化级(optimized)软件过程的特点是杂乱无章，有时甚至很混乱，几乎没有明确定义的步骤，项目的成功完全依赖个人的努力和英雎式核心人物的作用建了基本的项目管理过程和实践来跟软件配置管理、软件质量保证、踪项目费用、进度和功能特性，有的过程准则来重复以前在同类项目中的与监督、软件项目策划、软件需成功。管理和工程两方面的软件过程已经文档化、标准化，并综合成整个软件开发组工程、集成软件管理、培训大纲织的标准软件过程。所有项目都采用根组织过程定义、组织过程集点据实际情况修改后得到的标准软件过程来发和维护软件软件子合同管理、软件项目跟踪求管理同行评审、组间协调、软件产品制定了软件过程和产品质量的详细度量软件质量管理和定量过程管理对软件过程和产品质量有定量的理解和控制。加强了定量分析，通过来自过程质量反过程更改管理、技术改革管理和馈和来自新观念、新技术的反馈使过程缺陷预防厶匕匕不断持续地改进。2能力成熟度模型0能力成熟度模型集成CMM | 疋若干过程模型的综合和改进，不仅仅软件，而是支持多个工程学科和领域的系统的、一致的过程改进框架，能适应现代工程的特点和需要，能提高过程的质量和工作效率。CMM俩种表示方法：（1）阶段式模型：类似于CMM，它关注组织的成熟度，五个成熟度模型如下：能力等幺初级已管理级特点过程不可预测且缺乏控制过程为项目服务过程为组织服务一过程已度量和控制优化级集中于过程改进和优化关键过程区域需求管理、项目计划、配置管理、项目监督与控制、供应商合同管理、度量和分析、过程和产品质量保证需求开发、技术解决方案、产品集成、验证、确认组织级过程焦点、组织级过程定义、组织级培训、集成项目管理、风险管理、集成化的团队、决策分析和解决方案、组织级集成环境组织过程性能、定量项目管理组织级改革与实施、因果分析和解决方案

## 第 3 页

2能力成熟度模型0其中2一5级对应的过程域如下图所示：度级己理级已义级定量營理级优化级过程域需求苣理、顶目计划，配首管理、顶目监督与控制、供应商合同理、度量和分折、过程和产品赓量保证求丹发，术解决方、产品隼成、验证、确认组织组过程焦点、组织级过程定义、组织级培训、隼成顶目笞理、风险管理、集成化的团队、决芾分析和解决方组织级集成环墳组织级过程性能、定黾顶目苣理组织改革与因果分析和鯤决方案2．连续式模型：关注每个过程域的能力，一个组织对不同的过程域可以达到不同的过程域能力等级。3．软件过程模型宝义阶段需乖分析设计开发阶段的码测试护阶段 '' 云行堆令瀑布模型（SDLC）：瀑布模型是一个经典的软件生命周期模型，般将软件开发分为可行性分析（计划）、需求分析、软件设计（概要设计、详细设计）、编码（含单元测试）、测试、运行维护等几个阶段。令瀑布模型特点（1）从上一项开发活动接受该项活动的工作对象作为输入（2）利用这一输入，实施该项活动应完成的工作内容（3）给出该项活动的工作成果作为输出传给下一项开发活动。（4）对该项活动的实施工作成果进行评审。若其工作成果得到确认，则继续进行下一项开发活动；否则返回前一项，甚至更前项的活动。尽量减少多个阶段间的反复。以相对来说较小的费用来开发软件

## 第 4 页

3．软件过程模型制过计划决定目际方案到阳制0市客户了估后险分析评百方案。讠只别思阝瓠消除阶风险分凰論分忻風陰分丨、型[0型2原型3生存期求磊#产详细橙计计划与的试计确 ` 《组装：0试：实理1试13开发《骑厑下二一产品令螺旋模型是一个演化软件过程模型，将原型实现的迭代特征与线性顺序（瀑布）模型中控制的和系统化的方面结合起来。在螺旋模型中，软件开发是一系列的增量发布0开发过程具有周期性重复的螺旋线状。四个象限分别标志每个周期所划分的四阶段：制订计划、风险分析、实施工程和客户评估。螺旋模型强调了风险分析，特另适用于庞大而复杂的、高风险的系统软件过程模型0原型化模型第一步就是创建一个快速原型，能够满足项目干系人与未来的用户可以与原型进行交互，再通过与相关干系人进行充分的讨论和分析，曰王取一丶丿肀清楚当前系统的需求，进行了充分的了解之后，在原型的基础上开发出用户满0原型法认为在很难一下子全面准确地提出用户需求的情况下，原型应当具备的特点如下。实际可行（2）具有最终系统的基本特征（3）构造方便、快速，造价低。原型法的特点在于原型法对用户的需求是动态响应、逐步纳入的。

## 第 5 页

33软件过程模型令增量模型．首先开发核心模块功能，而后与用户确认，之后再开发次核心模块的功能，即每次开发一部分功能，并与用户需求确认，最终完成项目开发，优先级最高的服务最先交付令特点：但由于并不是从系统整体角度规划各个模块，因此不利于模块划分。难点在于如何将客户需求划分为多个增量。与原型不用的是增量模型的每一次增量版本都可作为独立可操作的作品而原型的构造一般是为了演示。增量1分析增量2分析增量3分析设计设计设计编码编码编码设计增量1测试交付客户增量2瀏试交付客户增量3测试增量”分析软件过程模型编码交付客户增量“测试交付客户0喷泉模型：是一种以用户需求为动力，以对象作为驱动的模型，适合于面向对象的开发方法。使开发过程具有迭代性和无间隙性。0基于构件的开发模型CBSD：利用预先包装的构件来构造应用系统。构件可以是组织内部开发的构件，也可以是商品化成品软件构件。特点是增强了复用性，在系统开发过程中，会构建一个构件库，供其他系统复用，因此可以提高可靠性，节省时间和成本。令形式化方法模型：建立在严格数学基础上的一种软件开发方法，主要活动是生成计算机软件形式化的数学规格说明。

## 第 6 页

考试真题假设某软件公司与客户签订合同开发一个软件系统，系统的功能有较清晰的定义，且客户对交付时间有严格要求，则该系统的开发最适宜采用A.瀑布模型B原型模型cv模型答案：AD．螺旋模型解析：功能清晰，也即需求较明确，有这样的关键字都是考察瀑布模型，牢记总结的记忆关键字。以下关于螺旋模型的叙述中，不正确的是0A．它是风险驱动的，要求开发人员必须具有丰富的风险评估知识和经验B．它可以降低过多测试或测试不足带来的风险c，它包含维护周期，因此维护和开发之间没有本质区别D，它不适用于大型软件开发答案：D解析：螺旋模型的特点是风险分析，应对风险的都正确，螺旋模型适合大型软件开发。软件过程模型令敏捷模型开发宣一合同谈判、响应变化胜过遵循计划。个体和交互胜过过程和工具、可以工作的软件胜过面面俱到的文档、客户合作胜过短平快的会议孑小型版本发布少的文档合作为重 '' 客户直与、自动化试“适应性计胭整孬结对以 '' 试驱动开发自适应开发 '' 水晶方法基本原赃特征驱动开发多SCRUM，极限程4大价5大原则12个最佳实践/快速反简弟慳晟设逐步优质工作计划氵小型发布“体代码所有制等周工作4叼、时 '' 码怵佳令敏捷方法区别于其他方法的两个特点．（1）是 " 适应性 " 而非 " 预设性 '' （2）是 '' 面向人的 " 而非 " 面向过程的 '' 0敏捷方法的核心思想：（1）敏捷方法是适应型而非可预测型。拥抱变化，适应变化。（2）敏捷方法是以人为本，而非以过程为本。发挥人的特性。（3）迭代增量式的开发过程。以原型开发思想为基础，采用法代增量式开发，发行版本小型化。

## 第 7 页

软件过程模型0主要敏捷方法：（1）极限编程(xp)。基础和亻介值观是交流、朴素、反馈和勇气，即任何一个软件项目都可以从4个方面入手进行改善加强交流：从简单做起：寻求反馈；勇于实事求是0xp是一种近螺旋式的开发方法，它将复杂的开发过程分解为一个个相对比较简单的小周期通过积极的交流、反馈以及其他一系列的方法，开发人员和客户可以非常清楚开发进度、变化、待解决的问题和潜在的困难等，并根据实际情况及时地调整开发过程。令 × p提倡测试先行为了将以后出现bug的几率降到最低。（2）水晶系列方法。与 × p方法一样，都有以人为中心的理念，但在实践上有所不同。其目的是发展一种提倡 " 机动性的 " 方法，包含具有共陸的核心元素，每个都含有独特的角色、过程模式、工作产品和实践（3）并列争球法(scrum)。是一种迭代的增量化过程，扌巴每段时间（如30天）一次的迭代称为女需求的优先级别来实现产品，多个自组织和自治的小组并行地递增 " 冲刺 " (Sprint)实现产品。（4）特性驱动开发方法(FDD)。是一个 〕 一代的开发模型。认为有效的软件开发需要3个要素：人、过程和技术。有5个核心过程：开发整体对象模型、构造正列表、计划特征开发、特征设计和特征构建软件过程模型令统一过程模型(wp)令描述了如何有效地利用商业的、可靠的方氵去开发和部署软件重量级过程。RUP类似一个在线的指导者，它可以为所有方面和层次的程序开发提供指导方针、模版以及事例支持令软件开发生命周期是一个二维的软件开发模型，RUP中有9个核心工作流，如下：，业务建模理解待开发系统所在的机构及其商业运作，确保所有参与人员对待开发系统所在的机构有共同的认识，评估待开发系统对所在机构的影响。：定义系统功能及用户界面，使客户知道系统的功能，使开发人员理解系统的需求，为项目预算及计划提供基础。，分析与设计·把需求分析的结果转化为分析与设计模型。，实现：把设计模型转换为实现结果，对开发的代码做单元测试，将不同实现人员开发的模块集成为可执行系统。，测试：检查各子系统之间的交互、集成，验证所有需求是否均被正确实现，对发现的软件质量上的缺陷进行归档，对软件质量提出改进建议。打包、分发、安装软件，升级旧系统；培训用户及销售人员，并提供技术支持。，部署，配置与变更管理：跟踪并维护系统开发过程中产生的所有制品的完整性和一致性。，项目管理·为软件开发项目提供计划、人员分配、执行、监控等方面的指导，为风险管理提供框架。．环境为软件开发机构提供软件开发环境，即提供过程管理和工具的支持。

## 第 8 页

软件过程模型令把软件开发生命周期划分为多个循环每个循环生成产品的一个新的版本，每个循环依次由4个连续的阶段组成，每个阶段完成确定的任务。这4个阶段如下。初始阶段定义最终产品视图和业务模型，并确定系统范围细化阶段设计及确定系统的体系结构，制订工作计划及资源要求。构造阶段构造产品并继续演进需求体系结构、计划直至产品提交。移交阶段·把产品提交给用户使用令RUP中定义了如下一些核心概念理解这些概念对于理解RIJp很有帮助。角色：的问题。角色描述某个人或一个小组的行为与职责。预先定义了很多角色，如体系结构师、设计人员、实现人员、测试员和配置管理人员等，并对每一个角色的工作和职责都做了详尽的说明。How的问题活动是一个有明确目的的独立工作单元。制品What的问题。制品是活动生成、创建或修改的一段信息。．工作流：When的问题。工作流描述了一个有意义的连续的活动序列，每个工作流产生一些有价值的产品，并显示了角色之间的关系。软件过程模型令RUP的特点（1）用例驱动需求分析、设计、实现和测试等活动都是用例驱动的。（2）以体系结构为中心．包括系统的总体组织和全局控制、通信忄力议等。是一个多维的结构，会采用多个视图来描述。在典型的4+1视图模型中：令分析人员和测试人员关心的是系统的行为，会侧重于用例视图；令最终用户关心的是系统的功能，会侧重于逻辑视图；令程序员关心的是系统的配置、装配等问题，会侧重于实现视图；令系统集成人员关心的是系统的性能、可伸缩性、吞吐率等问题，会侧重于进程视图，令系统工程师关心的是系统的发布、安装、拓扑结构等问题，会侧重于部署视图。逻辑视图（LogicaIV1ew）进程视图（ProcessView)实现视图（lmplementationVrew）用例视图(UseCaseView）部署视图（DepIoymentView)（3）迭代与增量。把整个项目开发分为多个迭代过程。在每次选代中，只考虑系统的一部分需求，进行分析、设计、实现、测试和部署等过程；每次迭代是在己完成部分的基础上进行的，每次增加一些新的功能实现，以此进行下去，直至最后项目的完成。

## 第 9 页

66逆向工程0软件复用是将已有软件的各种有关知识用于建立新的软件，以缩减软件开发和维护的花费。软件复用是提高软件生产力和质量的一种重要技术。早期的软件复用主要是代码级复用，被复用的知识专指程序，后来扩大到包括领域知识、开发经验、设计决定、体系结构、需求、设计、代码和文档等一切有关方面逆向工程：软件的逆向工程是分析程序，力图在比源代码更高抽象层次上建立程序的表示过程逆向工程是设计的恢复过程。逆向工程的四个级别：实现级：包括程序的抽象语法树、符号表、过程的设计表示。结构级：包括反映程序分量之间相互亻衣赖关系的信息，例如调用图、结构图、程序和数据结构。功能级．包括反映程序段功能及程序段之间关系的信息，例如数据和控制流模型。领域级．包括反映程序分量或程序诸实体与应用领域概念之间对应关系的信息，例如E一R模型。其中，领域级抽象级别最高，完备性最低，实现级抽象级别最低，完备性最高逆向工程令与逆向工程相关的概念有重构、设计恢复、再工程和正向工程。（1）重构是指在同一抽象级别上转换系统描述形式（2）设计恢复是指借助工具从已有程序中抽象出有关数据设计、总体结构设计和过程设计等方面的信息。（3）再工程是指在逆向工程所获得信息的基础上修改或重构已有的系统，产生系统的一个新版本。再工程是对现有系统的重新开发过程包括逆向工程、新需求的考虑过程和正向工程三个步骤。它不仅能从已存在的程序中重新获得设计信息，而且还能使用这些信息来重构现有系统，以改进它的综合质量。在利用再工程重构现有系统的同时，一般会增加新的需求，包括增加新的功能和改善系统的性能。（4）正向工程是指不仅从现有系统中恢复设计信息，而且使用该信息去改变或重构现有系统以改善其整体质量。

## 第 10 页

考试真题应用系统构建中可以采用多种不同的技术，（）可以将软件某种形式的描述转换为更高级的抽象表现形式，而利用这些获取的信息，（）能够对现有系统进行修改或重构，从而产生系统的一个新版本。A．逆向工程((ReverseEngineering)B．系统改进(Systemlmprovement)c．设计恢复(DesignRecovery）D.再工程(Re-engineering)A．逆向工程((ReverseEngineering)B，系统改进（Systemlmprovement)c．设计恢复(DesignRecovery）D.再工程(Re-engineering)答案：A在软件系统工具中，版本控制工具属于（），软件评价工具属于（）。A．软件开发工具B．软件维护工具c编码与排错工具D，软件管理和软件支持工具A逆向工程工具，开发信息库工具c，编码与排错工具D，软件管理和软件支持工具答案：B解析：软件系统工具通常可以按软件过程活动将软件工具分为软件开发工具、软件维护工具、软件管理和软件支持工具。软件开发工具：需求分析工具、设计工具、编码与排错工具。软件维护工具：版本控制工具、文档分析工具、开发信息库工具、逆向工程工具、再工程工具。软件管理和软件支持工具：项目管理工具、配置管理工具、软件评价工具、软件开发工具的评价和选择。1软件需求令软件需求是指用户对系统在功能、行为、性能、设计约束等方面的期望是指用户解决问题或达到目标所需的条件或能力是系统或系统部件要满足合同、标准、规范或其他正式规定文档所需具有的条件或能力，以及反映这些条件或能力的文档说明。令分力需求开发和需求管理两大过程，如下所示：需求开发需求管理求获取/需求分析/需求定义儒求规格说书）/求验证求基线/变更控制/腼本控制/求跟踪需求状态跟踪

## 第 11 页

1软件需求令业务需求：反映企业或客户对系统高层次的目标要求，通常来自项目投资人、客户、市场营销部门或产品策划部门。通过业务需求可以确定项目视图和范围。0用户需求：描述的是用户的具体目标，或用户要求系统必须能完成的任务。即描述了用户能使用系统来做什么。通常采取用户访谈和问卷调查等方式，对用户使用的场景进行整理，从而建立用户需求。令系统需求从系统的角度来说明软件的需求包括功能需求、非功能需求和设计约束等。1）功能需求：也称为行为需求，规定了开发人员必须在系统中实现的软件功能用户利用这些功能来完成任务，满足业务需要。2）非功能需求：指系统必须具备的属性或品质，又可以细分为软件质量属性（如可维护性、可靠性、效率等）和其他非功能需求。3）设计约束：也称为限制条件或补充规约，通常是对系统的一些约束说明如必须采用国有自主知识产权的数据库系统，必须运行在UN丨x操作系统之下等。考试真题软件需求开发是指从情况收集、分析和评价到编写文档、评审等一系列产生需求的活动，分为获取情况、分析、（）和评审四个阶段。A，制订规格说明B，形成需求基线答案Ac．跟踪需求变更D，控制需求版本某软件公司正在承担开发一个字处理器的任务。在需求分析阶段，公司的相关人员整理出一些相关的系统需求，其中，“找出文档中的拼写错误并提供一个替换项列表来供选择替换拼错的词”“显示提供替换词的对话框以及实现整个文档范围的替换”属于（）；“用户能有效地纠正文档中的拼写错误”属于（）。A，业务需求A，业务需求A，业务需求答案：BB．用户需求B，用户需求B，用户需求c．功能需求c，功能需求c．功能需求D．性能需求D，性能需求D．性能需求

## 第 12 页

2需求获取是一个确定和理解不同的项目干系人的需求和约束的过程。0需求获取令常见的需求获取法包括：（1）用户访谈：1对1一3，有代表性的用户。其形式包括结构化和非结构化两种。（2）问卷调查：用户多，无法一一访谈。（3）采样：从种群中系统地选出有代表性的样本集的过程。样本数量：0．25*（可信度因子/错误率）2（4）情节串联板：一系列图片，通过这些图片来讲故事。（5）联合需求计划(JRP)：通过联合各个关键用户代表、系统分析师、开发团队代表一起，通过有组织的会议来讨论需求。（6）需求记录技术：任务卡片、场景说明、用户故事、volere白卡。考试真题需求获取是确定和理解不同的项目干系人的需求和约束的过程，需求获取是否科学、准备充分，对获取出来的结果影响很大。在多种需求获取方式中，（）方法具有良好的灵活性，有较宽广的应用范围，但存在获取需求时信息量大、记录较为困难、需要足鸲的领域知识等问题。（）方法基于数理统计原理，不仅可以用于收集数据，还可以用于采集访谈用户或者是采集观察用户，并可以减少数据收集偏差。（）方法通过高度组织的群体会议来分析企业内的问题，并从中获取系统需求。A．用户访谈A，用户访谈A，用户访谈答案：AB．问卷调查B，问卷调查B．问卷调查c．联合需求计划c．联合需求计划c，联合需求计划D．采样D，采样D．采样

## 第 13 页

需求分析0需求分析一个好的需求应该具有无二义性、完整性、一致性、可测试性、确定性、可跟踪性、正确性、必要性等特性，因此，需要分析人员把杂乱无章的用户要求和期望转化为用户需求，这就是需求分析的工作。需求分析的任务（1）绘制系统上下文范围关系图（2）创建用户界面原型（3）分析需求的可行性（4）确定需求的优先级（5）为需求建立模型（6）创建数据字典（7）使用QFD（质量功能部署）需求分析0结构化的需求分析结构化特点：自顶向下，逐步分解，面向数据三大模型：功能模型（数据流图）、行为模型（状态转换图）、数据模型(E-R图）以及数据字典。状态转换(STD)行为型/数据流/加工/数据存储/外部实体字典功能型数据流图(DFD)数据模型/状态（初态、终态）/事件/数据元素/数据结构孑数据流孑数据存储工逻辑实体联系图/外部实体〈ER）/实体/联系

## 第 14 页

需求分析0数据流图DFD基本图形元素：外部实体、加工、数据存储、数据流。(a）外部实体(b)加工或(c)数据存储〈忪s《艹）(d)数据流(DataF10w)3．需求分析1）数据流：由一组固定成分的数据组成，表示数据的流向。会员应用这个加工没有输出现有账号会员账号雇员账目数据从哪里来银行结算表3彐彐生成雇员银行结算表3．1一2创建新的会员账号这个加工没有输入冻结会员账号员状态雇员地址雇员信息表冻结账号通知应收账部门在DFD中，数据流的流向必须经过加工。2）加工：描述了输入数据流到输出数据流之间的变换，数据流图中常见的三种错误如图所示加工3．1，2有输入但是没有输出，称之为 '' 黑洞”加工3，1，3有输出但没有输入。称之为“奇迹”加工3．1.1中输入不足以产生输出，我们称之为“灰洞，3）数据存储：用来存储数据。4）外部实体（外部主体）：是指存在于软件系统之外的人员或组织，它指出系统所需数据的发源地（源）和系统所产生的数据的归宿地（宿）。

## 第 15 页

需求分析令分层数据流图小合格报名单考生报名单通知单分析表考试中心合格标准不合格报名单误成清单清单检验成绩单报名单合格1.1检查报名表考生名册编准考证号正式报名单登记考生报名单不合格1报名单报名登记表生考生通知单2统计成绩统计分析表成错误成格绩绩消单正确成绩清单(c)加工1的1层图合格标谁审定合格者生绩满误名成消单单阅卷站(a)顶层图2．3考生通知单制作通知单考生名册〈b)0层图需求分析令数据字典DD试题得分清单难度分析度分析考生名册分类统计分类统计表(d)加工2的1层图数据流图描述了系统的分解，但没有对图中各成分进行说明。数据字典就是为数据流图中的每个数据流、文件、加工，以及组成数据流或文件的数据项做出说明数据字典有以下4类条目：数据流、数据项、数据存储和基本加工。与或重复加工逻辑也称为“小说明，和判定树3种举例及说明+b，表小x由a和b红L成砂]，表示x山口或b组成艹 { a } ，表示x山0个或多个a纟月成常用的加工逻辑描述方法有结构化语言、判定表

## 第 16 页

45需求定义0需求定义（软件需求规格说明书SRS）是需求开发活动的产物，编制该文档的目的是使项目干系人与开发团队对系统的初始规定有一个共同的理解，使之成力整个开发工作的基础。SRS是软件开发过程中最重要的文档之一，对于任何规模和性质的软件项目都不应该缺少。令需求定义方法（1）严格定义也称为预先定义，需求的严格定义建立在以下的基本假设所有需求都能够被预先定义开发人员与用户之间能够准确而清晰地交流。采用图形（或文字）可以充分体现最终系统。（2）原型方法，迭代的循环型开发方式，需要注意的问题：并非所有的需求都能在系统开发前被准确地说明。项目干系人之间通常都存在交流上的困难，原型提供了克该服困难的一个手段。特点：需要实际的、可供用户参与的系统模型。有合适的系统开发环境。反复是完全需要和值得提倡的，需求一旦确定，就应遵从严格的方法。需求验证0需求验证：也称为需求确认，目的是与用户一起确认需求无误，对需求规格说明书SAS进行评审和测试，包括两个步骤需求评审：正式评审和非正式评审。需求测试：设计概念测试用例。0需求验证通过后，要请用户签字确认，作为验收标准之一，此时，这个需求规格说明书就是需求基线，不可以再随意更新，如果需要更改必须走需求变更冫月礻王0

## 第 17 页

6需求管理0定义需求基线：通过了评审的需求说明书就是需求基线，下次如果需要变更需求，就需要按照流程来一步步进行。需求的流程及状态如下图所示：设计完成编码完成通过通过单元测 '' 评审通过集通过用户验被建议未通过评审被拒絶6．需求管理被实现被验0被交付取消取消被丢亓图11一17需求状态的变化0需求变更和风险变更请求PM和团队评估影响将评估结果通知项目干系人（客户）审批执行变更记录变更实施情况分发新文档同意不同意取消变更主要关心需求变更过程中的需求风险管理，带有风险的做法有：无足鸲用户参与、忽略了用户分类、用户需求的不断增加、模棱两可的需求、不必要的特性、过于精简的SRS,不准确的估算。0变更产生的原因：外部环境的变化、需求和设计做的不够完整、新技术的出现、公司机构重组造成业务流程的变化0变更控制委员会CCB也称为配置控制委员会，其任务时对建议的配置项变更做出评价、审批，以及监督已经批准变更的实施。

## 第 18 页

6需求管理0双向跟踪，两个层次，如下图所示：跟踪正向跟踪软件原始需求需求反向跟踪用例UC-I原始FR-IFR-2FR-mU02UC-3UC-n正向跟踪下游工作反向跟踪0正向跟踪表示用户原始需求是否都实现了，反向跟踪表示软件实现的是否都是用户要求的，不多不少，可以用原始需求和用例表格（需求跟踪矩阵）来表0若原始需求和用例有对应，则在对应栏打对号，若某行都没有对号，表明原始需求未实现，正向跟踪发现问题；若某列都没有对号，表明有多余功能用例，软件实现了多余功能，反向跟踪发现问题。考试真题（）是关于需求管理正确的说法。A为达到过程能力成熟度模型第二级，组织机构必须具有3个关键过程域B．需求的稳定性不属于需求属性c．需求变更的管理过程遵循变更分析和成本计算、问题分析和变更描述、变更实现的顺序D．变更控制委员会对项目中任何基线工作产品的变更都可以做出决定答案：D在结构化分析中，用数据流图描述（）。当采用数据流图对一个图书馆管理系统进行分析时，（）是一个外部实体。A数据对象之间的关系，用于对数据建模B数据在系统中如何被传送或变换，以及如何对数据流进行变换的功能或子功能，用于对功能建模c．系统对外部事件如何响应，如何动作，用于对行为建模D数据流图中的各个组成部分A.读者B．图书c．借书证D．借阅答案：BA

## 第 19 页

输入NMod(N，I)=0？是否I=I+I直到I>N“0．5或K=I是K打印 " 素纩打印 " 非素数m。0d00讼的《《urn以曰：《0．PADFI*IU.11处理流程设计0流程表示工具程序流程图（programFIOWDiagram，PFD)用一些图框表示各种操作，它独立于任何一种程序设计语言，比较直观、清晰，易于学习掌握。任何复杂的程序流程图都应该由顺序、选择和循环结构组合或嵌套而成。也是流程描述工具，用来描述构成软件系统的每个模块的输入、输出和数IPO图据加工Ns图容易表示嵌套和层次关系，并具有强烈的结构化特征。但是当问题很复杂时，N一s图可能很大，因此不适合于复杂程序的设计问题分析图(PAD)是一种支持结构化程序设计的图形工具。PAD具有清晰的逻辑结构、标准化的图形等优点，更重要的是，它引导设计人员使用结构化程序设计方法，从而提高程序的质量。处理流程设计令业务流程重组BPRBPR是对企业的业务流程进行根本性的再思考和彻底性的再设计，从而获得可以用诸如成本、质量、服务和速度等方面的业绩来衡量的显著性的成就。BPR设计原则、系统规划和步骤如下图所示/以流程为中心的原则/团队管理原则丿认为本）/以客户为导向的原则战略规划》项目的启动基本原则/流规划基于BPR的系统规划/数据规划/功能规划系统实施》拟订变革计划 > 建立项目团队 > 分析目标流程》重新设计目标流程》实施新的设计》扌卖改进 > 新开始

## 第 20 页

1处理流程设计0业务流程管理BPMBPM是一种以规范化的构造端到端的卓越业务流程为中心，以持续的提高组织业务绩效为目的的系统化方法。BPM与BPR管理思想最根本的不同就在于流程管理并不要求对所有的流程进行再。构造卓越的业务流程并不是流程再造，而是根据现有流程的具体情况，对流程进行规范化的设计流程管理包含三个层面：规范流程、优化流程和再造流程考试真题流程设计的任务是设计出系统所有模块和它们之间的相互关系，并具体设计出每个模块内部的功能和处理过程。以下关于流程设计的叙述，正确的是（）A．任何复杂的程序流程图都应该由顺序、选择、循环结构构成B 」 po图不适合用来进行流程设计c．PAD图是一种支持原型化设计方法的图形工具D．N一s图容易表示嵌套关系和层次关系，特别适合于设计非常复杂的流程答案：A业务流程重组(BusinessProcessReengineering,BPR）是针对企业业务流程的基本问题进行回顾，其核心思路是对业务流程的（）改造，BPR过程通常以（）为中心。A、增量式A、流程答案：BAB、根本性B、需求c、迭代式C、组织D、保守式D、资源

## 第 21 页

22系统设计令系统设计主要目的：为系统制定蓝图，在各种技术和实施方法中权衡利弊，精心设计，合理地使用各种资源，最终勾画出新系统的详细设计方法。0系统设计方法：结构化设计方法，面向对象设计方法令系统设计的主要内容，概要设计、详细设计0概要设计基本任务：又称为系统总体结构设计是将系统的功能需求分配给软件模块，确定每个模块的功能和调用关系，形成软件的模块结构图，即系统结构图0详细设计的基本任务：模块内详细算法设计、模块内数据结构设计、数据库的物理设计、其他设计（代码、输入/输出格式、用户界面）、编写详细设计说明书、评审系统设计0系统设计基本原理抽象化；自顶而下，逐步求精；信息隐蔽；模块独立（高内聚，低耦合）。0系统设计原则保持模块的大小适中；尽可能减少调用的深度；多扇入，少扇出；单入口，单出口；模块的作用域应该在模块之内；功能应该是可预测的。

## 第 22 页

系统设计2令系统设计基本原理抽象、模块化、信息隐蔽、模块独立。衡量模块独立程度的标准有两个：耦合性和内聚性。内聚程度从低到高如下表坝序执行、输入为输其同作用、缺一不可所示：内聚分类偶然内聚逻辑内聚通訁内0宇内康功能内聚定义一个模块内的各处元素之间没有任何联系模块内执行若十个过辑上相似的功能，通过逻辑相似、参数决定 ` ，参数确定该模块只成殛一个功矜时间内漾把需要同时执行的动作组合在一起形成的模块。过程内船。一个模块完成多个任务，这些任务必须按指定的过程执彳0模块内的所有处理元素都在同一个数据结构上揉作，或者各处过使用相同的输入数据或者产生相同的输数据、！，一个模块中的．各个处翌兀素都密切相关于同一功能且须顺序执0前一个功能元素的輸出就是下一个功能元素的輸 № 最强的内，模块内的所有元素其同作用完2成一个功能，缺一不可．，系统设计0耦合程度从低到高如下表所示：《耦合分类定义无直接耦合，，两个模块之间没有直接的关系，它们分别数据耦合标记耦合控制耦合外部耦合公共耦合内容耦合从属于不同模块的控制与调用，不传递任何信息两个模块之间有调用关系，传递的是简单的数据值，相当于高级语言中的值传递．，两个模块之间传递的是数据结构．：，一个模块调用另一个模块时，传递的是控制变量被调用模块通过该控制变量的值有选择的执行模块内的某一功能模块间通过软件之外的环境联合（如I/O将模块耦合到特定的设备、格式、通信协议上）时。通过一个公共数据环境相互作用的那些模块间的耦合． 〕 当一个模块直接使用另一个模块的内部数据，或通过非正常入囗转入另一个模块内部时：记忆关键字无直接关系同时执彳指定的过程顺宇、相同据结构、相同输入输：记忆关键字无接关系传递数据值调用传递数据结构．：，控制变量、选择执行某一功能软件外部环境“公共数据结构． 〕 模块内部关联，，

## 第 23 页

考试真题某模块中各个处理元素都密切相关于同一功能且必须顺序执行，前一处理元素的输出就是下一处理元素的输入，则该模块的内聚类型为（）内聚A、过程答案：cB、时间c、顺序D、逻辑已知模块A给模块B传递数据结构x，则这两个模块的耦合类型为（）。A．数据耦合B．公共耦合c．外部耦合D．标记耦合答案：D解析．特别说明是数据结构，不是数据，数据结构是标记耦合考试真题系统设计是根据系统分析的结果，完成系统的构建过程。系统设计的主要内容包括（），系统总体结构设计的主要任务是将系统的功能需求分配给软件模块，确定每个模块的功能和调用关系，形成软件的（）。A，概要设计和详细设计c，部署设计和用例设计A，用例图答案：AB，模块结构图B．架构设计和对象设计D，功能设计和模块设计c，系统部署图D，类图以下关于软件系统模块结构设计的叙述中，正确的是（）。A，当模块扇出过大时，应把下级模块进一步分解为若干个子模块B．当模块扇出过小时，应适当增加中间的控制模块c，模块的扇入大，表示模块的复杂度较高D，模块的扇入大，表示模块的复用程度高答案：D

## 第 24 页

31人机界面设计0人机界面设计三大黄金原则：置于用户控制之下减少用户的记忆负担保持界面的一致性·以不强迫用户进入不必要的或不希望的动作的方式来定义交互方式·提供灵活的交互·允许用户交互可以被中断和消·当技能级别增加时可以使交互流水化并允许定制交互．使用户隔内部枝术细节·设计应允许用户和出现在屏上的对象直接交互·减少对短期记忆的要求·建立有意义的省·定义直觉性的捷径·界面的视觉布咼应该基于真实世界的隐喻·以不断进屐的方式揭示信息·允许用户将当前任务放入有意义的语境·在应用糸列内保持一致性·如过去的交互型已建立起了用户期望，除非有迫不得已的理由，不要改变它测试原则和方法令系统测试是为了发现错误而执行程序的过程发现的错误的测试测试原则：0应尽早并不断的进行测试；成功的测试是发现了至今尚未0测试工作应该避免由原开发软件的人或小组承担；0在设计测试方案时，不仅要确定输入数据，而且要根据系统功能确定预期的输出结果；0既包含有效、合理的测试用例，也包含不合理、失效的用例；0检验程序是否做了该做的事，且是否做了不该做的事；0严格按照测试计划进行，0妥善保存测试计划和测试用例；0测试用例可以重复使用或追加测试。

## 第 25 页

12测试原则和方法0软件测试方法可分为静态测试和动态测试。令静态测试：指被测试程序不在机器上运行而采用人工检测和计算机辅助静态分析的手段对程序进行检测，包括对文档的静态测试和对代码的静态测试。对文档的静态测试主要以检杳单的形式进行，而对代码的静态测试，包括桌前检查、代码审查、代码走查的方式。使用这种方法能够有效地发现30％一70％的逻辑设计和编码错误。令动态测试：指在计算机上实际运行程序进行软件测试，一般采用白盒测试和盒测试方法。黑盒测试法：功能性测试，不了解软件代码结构，根据功能设计用例，测试软件功能。白盒测试法：结构性测试，明确代码流程，根据代码逻辑设计用例，进行用例覆盖。测试阶段（1）单元测试：也称为模块测试，测试的对象是可独立编译或汇编的程序模块软件构件或00软件中的类（统称为模块），测试亻衣据是软件详细设计说明书。（2）集成测试：目的是检查模块之间，以及模块和已集成的软件之间的接口关系并验证已集成的软件是否符合设计要求。测试亻衣据是软件概要设计文档（3）确认测试：主要用于验证软件的功能、性能和其他特性是否与用户需求一致。根据用户的参与程度，通常包括以下类型：内部确认测试：主要由软件开发组织内部按照SRS进行测试Alpha测试：用户在开发环境下进行测试。Beta测试：用户在实际使用环境下进行测试，通过改测试后，产品才能交付用户。验收测试：针对SRS，在交付前以用户为主进行的测试。其测试对象为完整的、集成的计算机系统。验收测试的目的是，在真实的用户工作环境下，检验软件系统是否满足开发技术合同或SRS。验收测试的结论是用户确定是否接收该软件的主要亻衣据。除应满足一般测试的准入条件外，在进行验收测试之前，应确认被测软件系统已通过系统测试。

## 第 26 页

2测试阶段（4）系统测试．测试对象是完整的、集成的计算机系统；测试的目的是在真实系统工作环境下，验证完成的软件配置项能否和系统正确连接，并满足系统/子系统设计文档和软件开发合同规定的要求。测试亻衣据是用户需求或开发合同。主要内容包括功能测试、健壮性测试、性能测试、用户界面测试、安全性测试、安装与反安装测试等，其中，最重要的工作是进行功能测试与性能测试。功能测试主要采用黑盒测试方法；性能测试主要指标有响应时间、吞吐量、并发用户数和资源利用率等。（5）配置项测试：测试对象是软件配置项，测试目的是检验软件配置项与SRS的致性。测试的亻衣据是SRS。在此之间，应确认被测软件配置项已通过单元测试和集成测试。（6）回归测试：测试目的是测试软件变更之后，变更部分的正确性和对变更需求的符合性，以及软件原有的、正确的功能、性能和其他规定的要求的不损害性考试真题软件确认测试也称为有效性测试，主要验证（）。确认测试计划通常是在需求分析阶段完成的。根据用户的参与程度不同，软件确认测试通常包括（）。A系统中各个单元模块之间的协作性B．软件与硬件在实际运行环境中能否有效集成c，软件功能、性能及其它特性是否与用户需求一致D，程序模块能否正确实现详细设计说明中的功能、性能和设计约束等要求A.黑盒测试和白盒测试B．一次性组装测试和增量式组装测试c．内部测试、Beta和验收测试D，功能测试、性能测试、用户界面测试和安全性测试答案：c软件测试一般分为两个大类：动态测试和静态测试。前者通过运行程序发现错误，包括（）等方法；后者采用人工和计算机辅助静态分析的手段对程序进行检测，包括0等方法。A，边界值分析、逻辑覆盖、基本路径B．桌面检查、逻辑覆盖、错误推测c．桌面检查、代码审查、代码走查D，错误推测、代码审查、基本路径A．边界值分析、逻辑覆盖、基本路径B．桌面检查、逻辑覆盖、错误推测c．桌面检查、代码审查、代码走查D．错误推测、代码审查、基本路径答案：A，C

## 第 27 页

33测试用例的设计0黑盒测试用例：将程序看做一个黑盒子，只知道输入输出，不知道内部代码，由此设计出测试用例，分为下面几类．令等价类划分：把所有的数据按照某种特性进行归类，而后在每类的数据里选取一个即可。等价类测试用例的设计原则：设计一个新的测试用例，使其尽可能多地覆盖尚未被覆盖的有效等价类，重复这一步，直到所有的有效等价类都被覆盖为止；设计一个新的测试用例，使其仅覆盖一个尚未被覆盖的无效等价类，重复这一步，直到所有的无效等价类都被覆盖为止。0边界值划分：将每类的边界值作为测试用例，边界值一般为范围的两端值以及在此范围之外的与此范围间隔最小的两个值，如年龄范围为0一150，边界值为一1，151四个。0，150，0错误推测：没有固定的方法，凭经验而言，来推测有可能产生问题的地方，作为测试用例进行测试。0因果图：由一个结果来反推原因的方法，具体结果具体分析，没有固定方法。测试用例的设计白盒测试用例：知道程序的代码逻辑，按照程序的代码语句，来设计覆盖代码分支的测试用例，覆盖级别从低至高分为下面几种：（1）语句覆盖sc，逻辑代码中的所有语句都要被执行一遍，覆盖层级最低为执行了所有的语句，不代表执行了所有的条件判断。（2）判定覆盖DC．逻辑代码中的所有判断语句的条件的真假分支都要覆盖一次。句覆盖（SC） × =4，Y=2，Z0sacbed又分支罱蓋=1Yå Z=O（X=3，Y=2，Z=Isabedby > 1）&（y=詈2）

## 第 28 页

测试用例的设计（3）条件覆盖cc：针对每一个判断条件内的每一个独立条件都要执行一遍真和（4）条件判定组合覆盖CDC：同时满足判定覆盖和条件覆盖 × =1，Y=2，Z=Osacbed × =2·Y=I，Z=《sabedZ条件判定组合盖（（），丫，Z=Isabd测试用例的设计（5）路径覆盖：逻辑代码中的所有可行路径都覆盖了，覆盖层级最高路径覆盖 × =3·Y=2·Z=O0Z=Isabdsacbedsacbdsabed

## 第 29 页

考试真题招聘系统要求求职的人年龄在20岁到60岁之间（含），学历为本科、硕士或者博士，专业为计算机科学与技术、通信工程或者电子工程。其中（）不是好的测试用例。A.（20，本科，电子工程）c.（18，大专，电子工程）答案：c以下关于测试的叙述中，正确的是（）。B.（18，本科，通信工程）D.（25，硕士，生物学）A．实际上，可以采用穷举测试来发现软件中的所有错误B．错误很多的程序段在修改后错误一般会非常少c，测试可以用来证明软件没有错误D．白盒测试技术中，路径覆盖法往往能比语句覆盖法发现更多的错误答案：D考试真题采用白盒测试方法对下图进行测试，设计了4个测试用例：．（ × ：0，y=3),（ × =1，y=2），O（ × ：一1，y=2), @(x=3.y=1)0至少需要测试用例．@才能完成（35）覆盖，至少需要测试用例．@0或．@ @才能完成（36）覆盖。A.讠吾句c判定/条件A语句c判定/条件答案：ADB条件D．路径B条件D．路径语句A(Y>2)x < 1月(y=l)语句B解析：可根据问题将测试用例代入执行，．@会执行语句A和语句B，但只覆盖第一个条件，因此是语句覆盖；．2覆盖了第一个条件的真假，执行了第一个条件的Y和N以及第二个条件的N，而O或者@又执行到了第二个条件的Y，因此流程中所有分支都走到了，是路径覆盖。

## 第 30 页

45调试令测试是发现错误，调试是找出错误的代码和原因令调试需要确定错误的准确位置；确定问题的原因并设法改正；改正后要进行回归测试。令调试的方法有：蛮力法、回溯法（从出错的地方开始，向回找）、原因排除法（找出所有可能的原因，逐一进行排除，具体包括演绎法、归纳法、二分软件度量令软件的两种属性外部属性指面向管理者和用户的属性，可直接测量为性能指标。内部属性指软件产品本身的的属性，如可靠性等，只能间接测量令McCabe度量法·又称为环路复杂度，假设有向图中有向边数为m，节点数为n，则此有向图的环路复杂度为m一n+2．注意m和n代表的含义不能混淆，可以用一个最简单的环路来做特殊值记忆此公式，另外，针对一个程序流程图，每一个分支边（连线）就是一条有向边，每一条语句（语句框）就是一个顶点。

## 第 31 页

考试真题下图用白盒测试方法进行测试，图中有（）条路径，采用McCabe度量计算该程序图的环路复杂性为（）D、6答案：BB1·系统转换集成高水平低价值、低水平低价值淘汰水平高价值业务价值低水干高价值继承0遗留系统是指任何基本上不能进行修改和演化以满足新它通常具有以下特占的变化了的业务需求的信息系统（1）系统虽然完成企业中许多重要的业务管理工作，但仍然不能完全满足要求一般实现业务处理电子化及部分企业管理功能，很少涉及经营决策。（2）系统在性能上已经落后，采用的技术已经过时。例如，多采用主机/终端形式或小型机系统，软件使用汇编语言或第三代程序设计语言的早期版本开发，使用文件系统而不是数据库。（3）通常是大型的软件系统，已经融入企业的业务运作和决策管理机制之中，维护工作十分困难。（4）没有使用现代信息系统建设方法进行管理和开发，现在基本上已经没有文档，很难理解

## 第 32 页

12系统转换0系统转换是指新系统开发完毕，投入运行，取代现有系统的过程，需要考虑多方面的问题，以实现与老系统的交接，有以下三种转换计划．令直接转换现有系统被新系统直接取代了，风险很大，适用于新系统不复杂，或者现有系统已经不能使用的情况。优点是节省成本。令并行转换新系统和老系统并行工作一段时间，新系统经过试运行后再取代，若新系统在试运行过程中有问题，也不影响现有系统的运行，风险极小，在试运行过程中还可以比较新老系统的性能，适用于大型系统。缺点是耗费人力和时间资源，难以控制两个系统间的数据转换。令分段转换分期分批逐步转换，是直接和并行转换的集合，将大型系统分为多个子系统，依次试运行每个子系统，成熟一个子系统，就转换一个子系统。同样适用于大型项目，只是更耗时，而且现有系统和新系统间混合使用，需要协调好接口等问题。令数据转换与迁移：将数据从旧数据库迁移到新数据库中。有三种方法：系统切换前通过工具迁移、系统切换前采用手工录入系统切换后通过新系统生成。系统维护0系统的可维护性可以定义为维护人员理解、改正、改动和改进这个软件的难易程度，其评价指标如下：（1）易分析性。软件产品诊断软件中的缺陷或失效原因或识别待修改部分的能力。（2）易改变性。软件产品使指定的修改可以被实现的能力，实现包括编码、设计和文档的更改。（3）稳定性。软件产品避免由于软件修改而造成意外结果的能力。（4）易测试性。软件产品使已修改软件能被确认的能力。（5）维护性的亻衣从性。软件产品遵循与维护性相关的标准或约定的能力。0系统维护包括硬件维护、软件维护和数据维护苴中软件维护类型如下正确性维护发现了bug而进行的修改。适应性维护．由于外部环境发生了改变，被动进行的对软件的修改和升级。完善性维护．基于用户主动对软件提出更多的需求，修改软件，增加更多的功能，使其比之前的软件功能、性能更高，更加完善。预防性维护．对未来可能发生的bug进行预防性的修改。

## 第 33 页

考试真题化策略为（）。A．淘汰B，继承c，改造D．集成答案：D考试真题对于遗留系统的评价框架如下图所示，那么处于“高水平、低价值 " 区的遗留系统适合于采用的演高水平低价值低水平低价值高水平高价值业务价值低水平高价值以下关于软件维护和可维护性的叙述中，不正确的是0。A软件维护要解决软件产品交付用户之后运行中发生的各种问题B软件的维护期通常比开发期长得多，其投入也大得多c进行质量保证审查可以提高软件产品的可维护性D提高可维护性是在软件维护阶段考虑的问题答案：D某企业由于外部市场环境和管理需求的变化对现有软件系统提出新的需求，则对该软件系统进行的维护属于维护。A正确性答案：cB完善性c适应性D预防性

## 第 34 页

净室软件工程0净室软件工程是一种应用数学与统计学理论以经济的方式生产高质量软件的工程技术力图通寸严格的工程化的软件过程达到开发中的零缺陷或接近零缺陷。净室方法不是先制作一个产品，再去氵肖除缺陷，而是要求在规约和设计中氵肖除错误，然后以 " 净 " 的方式制作，可以降低软件开发中的风险，以合理的成本开发出高质量的软件。令在净室软件工程背后的哲学是：通过在第1次正确地书写代码增量，并在测试前验证它们的正确性，来避免对成本很高的错误氵肖除过程的依赖。它的过程模型是在代码增量积聚到系统的过程的同时，进行代码增量的统计质量验证。它甚至提倡开发者不需要进行单元测试而是进行正确性验证和统计质量控制。0净室软件工程(CSE)的理论基础主要是函数理论和抽样理论令净室软件工程应用技术手段1．统计过程控制下的增量式开发。2．基于函数的规范与设计。3．正确性验证。的核心4．统计测试和软件认证。令净室软件工程在使用过程的一些缺点（1）太理论化，需要更多的数学知识。其正确性验证的步骤比较困难且比较耗时。（2）csE开发小组不进行传统的模块测试，这是不现实的。（3）csE也会带有传统软件工程的一些弊端。基于构件的软件工程令基于构件的软件工程(CBSE)是一种基于分布对象技术、强调通过可复用构件设计与构造软件系统的软件复用途径。CBSE体现了购买而不是重新构造的哲学，将软件开发的重点从程序编写转移到了基于己有构件的组装。用于的构件应该具备以下特征。（1）可组装型对于可组装的构件，所有夕卜部交互必须通过公开定义的接口进行。同时它还必须对自身信息的外部访问。可部署性：软件必须是自包含的，必须能作为一个独立实体在扌是供其构件模型实现的构件平台上运行。构件总是二进制形式，无须在部署前编译。（3）文档化构件必须是完全文档化的，用户根据文档来判断构件是否满足需求。（4）独立性．构件应该是独立的，应该可以在无其他特殊构件的情况下进行组装和部署，如确实需要其他构件提供服务，则应显示声明。（5）标准化构件标准化意味着在cBSE过程中使用的构件必须符合某种标准化的构件模型。构件模型定义了构件实现、文档化以及开发的标准，其包含的模型要素为：令接口。构件通过构件接口来定义，构件模型规定应如何定义构件接口以及在接口定义中应该包含的要素，如操作名、参数以及异常等。0使用信息。为使构件远程分布和访问，必须给构件一个特定的、全局唯一的名字或句柄。构件元数据是构件本身相关的数据，比如构件的接口和属性信息。令部署。构件模型包括一个规格说明，指出应该如何打包构件使其部署成为一个犭虫立的可执行实体。部署信息中包含有关包中内容的信息和它的二进制构成的信息。

## 第 35 页

基于构件的软件工程0构件模型提亻共了一组被构件使用的通用服务，这种服务包括以下两种。平台服务允许构件在分布式环境下通信和互操作。支持服务，这是很多构件需要的共性服务。例如，构件都需要的身份认证服务。中间件实现共性的构件服务，并提供这些服务的接口。0cBSE过程是支持基于构件组装的软件开发过程，过程中的6个主要活动．系统需求概览、识别候选构件、根据发现的构件修改需求、体系结构设计、构件定制与适配、组装构件创建系统0CBSE过程与传统软件开发过程不同点（1）早期需要完整的需求，以便尽可能多地识别出可复用的构件。（2）在过程早期阶段根据可利用的构件来细化和修改需求。如果可利用的构件不能满足用户需求，就应该考虑由复用构亻牛支持的相关需求。（3）在系统体系结构设计完成后，会有一个进一步的对构件搜索及设计精化的活动。可能需要为某些构件寻找备用构件，或者修改构件以适合功能和架构的要求。（4）开发就是将己经找到的构件集成在一起的组装过程基于构件的软件工程令构件组装是指构件相互直接集成或是用专门编写的 " 胶水代码 " 将它们整合在一起来创造一个系统或另一个构件的过程。常见的组装构亻牛有以下3种组装方式。·顺序组装通过按顺序调用己经存在的构件，可以用两个已经存在的构件来创造一个新的构件。1如上一个构件输出作为下一个构件的输入。2层次组装。这种情况发生在一个构件直接调用自另一个构亻牛所提供的服务时。被调用的构件为调用的构件提供所需的服务。二者之间接口匹配兼容。3叠加组装。这种情况发生在两个或两个以上构件放在一起来创建一个新构件的时候。这个新构件合并了原构件的功能，从而对夕卜提供了新的接囗。夕卜部应用可以通过新接口来调用原有构件的接口，而原有构件不互相依赖，也不互相调用。这种组装类型适合于构件是程序单元或者构件是服务的情况。0构件组装的三种不兼容问题（通过编写适配器解决）（1）参数不兼容。接口每一侧的操作有相同的名字，但参数类型或参数个数不相同。（2）操作不兼容。提供接口和请求接囗的操作名不同。（3）操作不完备一 ^ 构件的提供接口是另一个构件请求接口的一个子集，或者相反。', '系统架构设计师', @today + INTERVAL 10 DAY, 20, 1, 11
FROM DUAL WHERE @archBc IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM learn_card c WHERE c.bootcamp_id = @archBc AND c.is_deleted = 0
      AND (c.title = '软件工程' OR c.plan_date = @today + INTERVAL 10 DAY)
  );
SET @archDay = (SELECT id FROM learn_card WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '软件工程' OR plan_date = @today + INTERVAL 10 DAY) LIMIT 1);
INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status)
SELECT c.id, '系统架构设计师·软件工程', 1, 10, 15, 1 FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM paper p WHERE p.name = '系统架构设计师·软件工程' AND p.is_deleted = 0);
SET @archPaper = (SELECT id FROM paper WHERE name = '系统架构设计师·软件工程' AND is_deleted = 0 LIMIT 1);
UPDATE paper SET question_total = 15, status = 1, paper_cate_id = (SELECT id FROM paper_cate WHERE name = '系统架构设计师' AND is_deleted = 0 LIMIT 1)
WHERE id = @archPaper;
UPDATE learn_card SET paper_id = @archPaper WHERE id = @archDay;
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构10-01', '软件定义、开发和运行维护三个时期各包含哪些工作？PDCA 在软件工程过程中分别代表什么？', '定义时期包括可行性研究和需求分析；开发时期包括设计、编码和测试；运行维护时期把软件交给用户使用并持续维护。P 是制定规格说明，D 是开发，C 是确认，A 是演进。', '', 0, '软件工程', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构10-01' AND q.is_deleted = 0);
UPDATE question SET intro = '软件定义、开发和运行维护三个时期各包含哪些工作？PDCA 在软件工程过程中分别代表什么？', answer = '定义时期包括可行性研究和需求分析；开发时期包括设计、编码和测试；运行维护时期把软件交给用户使用并持续维护。P 是制定规格说明，D 是开发，C 是确认，A 是演进。', question_type = 0,
       knowledge_point = '软件工程', exam_subject = '系统架构设计师'
WHERE name = '架构10-01' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第1题', 1 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构10-01' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构10-02', 'CMM 的五个成熟度等级是什么？CMMI 和 CMM 有何不同？', '初始级、可重复级、已定义级、已管理级、优化级。CMMI 不只针对软件，而是面向多个工程领域的过程改进框架。', '', 0, '软件工程', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构10-02' AND q.is_deleted = 0);
UPDATE question SET intro = 'CMM 的五个成熟度等级是什么？CMMI 和 CMM 有何不同？', answer = '初始级、可重复级、已定义级、已管理级、优化级。CMMI 不只针对软件，而是面向多个工程领域的过程改进框架。', question_type = 0,
       knowledge_point = '软件工程', exam_subject = '系统架构设计师'
WHERE name = '架构10-02' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第2题', 2 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构10-02' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构10-03', '瀑布、螺旋、原型、增量、喷泉模型各适合什么情况？', '瀑布适合需求清楚、阶段分明的项目；螺旋强调风险分析，适合大型高风险系统；原型适合一开始说不清需求的项目；增量先交付优先级最高的功能；喷泉以对象为驱动，适合面向对象开发。', '', 0, '软件工程', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构10-03' AND q.is_deleted = 0);
UPDATE question SET intro = '瀑布、螺旋、原型、增量、喷泉模型各适合什么情况？', answer = '瀑布适合需求清楚、阶段分明的项目；螺旋强调风险分析，适合大型高风险系统；原型适合一开始说不清需求的项目；增量先交付优先级最高的功能；喷泉以对象为驱动，适合面向对象开发。', question_type = 0,
       knowledge_point = '软件工程', exam_subject = '系统架构设计师'
WHERE name = '架构10-03' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第3题', 3 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构10-03' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构10-04', '敏捷方法的两个特点和三条核心思想是什么？常见敏捷方法有哪些？', '两个特点是适应变化，以及面向人而不是只面向过程。核心思想是适应变化、以人为本、迭代增量开发。常见方法包括极限编程、水晶方法、Scrum 和特性驱动开发。', '', 0, '软件工程', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构10-04' AND q.is_deleted = 0);
UPDATE question SET intro = '敏捷方法的两个特点和三条核心思想是什么？常见敏捷方法有哪些？', answer = '两个特点是适应变化，以及面向人而不是只面向过程。核心思想是适应变化、以人为本、迭代增量开发。常见方法包括极限编程、水晶方法、Scrum 和特性驱动开发。', question_type = 0,
       knowledge_point = '软件工程', exam_subject = '系统架构设计师'
WHERE name = '架构10-04' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第4题', 4 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构10-04' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构10-05', 'RUP 的三个特点和四个阶段是什么？', '用例驱动、以体系结构为中心、迭代与增量。四个阶段是初始、细化、构造和移交。', '', 0, '软件工程', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构10-05' AND q.is_deleted = 0);
UPDATE question SET intro = 'RUP 的三个特点和四个阶段是什么？', answer = '用例驱动、以体系结构为中心、迭代与增量。四个阶段是初始、细化、构造和移交。', question_type = 0,
       knowledge_point = '软件工程', exam_subject = '系统架构设计师'
WHERE name = '架构10-05' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第5题', 5 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构10-05' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构10-06', '逆向工程的四个抽象级别从低到高是什么？重构、再工程和正向工程有何不同？', '实现级、结构级、功能级、领域级。重构是在同一抽象级别上变换描述；再工程先做逆向工程，再结合新需求做正向工程，得到新版本；正向工程则利用恢复出的设计信息去改进现有系统。', '', 0, '软件工程', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构10-06' AND q.is_deleted = 0);
UPDATE question SET intro = '逆向工程的四个抽象级别从低到高是什么？重构、再工程和正向工程有何不同？', answer = '实现级、结构级、功能级、领域级。重构是在同一抽象级别上变换描述；再工程先做逆向工程，再结合新需求做正向工程，得到新版本；正向工程则利用恢复出的设计信息去改进现有系统。', question_type = 0,
       knowledge_point = '软件工程', exam_subject = '系统架构设计师'
WHERE name = '架构10-06' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第6题', 6 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构10-06' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构10-07', '业务需求、用户需求和系统需求有何区别？系统需求又分成哪几类？', '业务需求是高层次目标；用户需求说明用户要用系统完成什么任务；系统需求从系统角度描述软件应满足的要求。系统需求包括功能需求、非功能需求和设计约束。', '', 0, '软件工程', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构10-07' AND q.is_deleted = 0);
UPDATE question SET intro = '业务需求、用户需求和系统需求有何区别？系统需求又分成哪几类？', answer = '业务需求是高层次目标；用户需求说明用户要用系统完成什么任务；系统需求从系统角度描述软件应满足的要求。系统需求包括功能需求、非功能需求和设计约束。', question_type = 0,
       knowledge_point = '软件工程', exam_subject = '系统架构设计师'
WHERE name = '架构10-07' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第7题', 7 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构10-07' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构10-08', '常见需求获取方法有哪些？结构化分析的三大模型是什么？', '用户访谈、问卷调查、采样、情节串联板、联合需求计划和需求记录技术。三大模型是功能模型、行为模型和数据模型，常用数据流图、状态转换图和实体联系图表示。', '', 0, '软件工程', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构10-08' AND q.is_deleted = 0);
UPDATE question SET intro = '常见需求获取方法有哪些？结构化分析的三大模型是什么？', answer = '用户访谈、问卷调查、采样、情节串联板、联合需求计划和需求记录技术。三大模型是功能模型、行为模型和数据模型，常用数据流图、状态转换图和实体联系图表示。', question_type = 0,
       knowledge_point = '软件工程', exam_subject = '系统架构设计师'
WHERE name = '架构10-08' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第8题', 8 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构10-08' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构10-09', '数据流图的四种基本元素是什么？黑洞、奇迹和灰洞分别指什么？', '外部实体、加工、数据存储和数据流。只有输入没有输出叫黑洞；只有输出没有输入叫奇迹；输入不足以产生输出叫灰洞。', '', 0, '软件工程', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构10-09' AND q.is_deleted = 0);
UPDATE question SET intro = '数据流图的四种基本元素是什么？黑洞、奇迹和灰洞分别指什么？', answer = '外部实体、加工、数据存储和数据流。只有输入没有输出叫黑洞；只有输出没有输入叫奇迹；输入不足以产生输出叫灰洞。', question_type = 0,
       knowledge_point = '软件工程', exam_subject = '系统架构设计师'
WHERE name = '架构10-09' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第9题', 9 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构10-09' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构10-10', '内聚从低到高、耦合从低到高分别怎样排列？', '内聚从低到高是偶然、逻辑、时间、过程、通信、顺序、功能。耦合从低到高是无直接耦合、数据、标记、控制、外部、公共、内容。', '', 0, '软件工程', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构10-10' AND q.is_deleted = 0);
UPDATE question SET intro = '内聚从低到高、耦合从低到高分别怎样排列？', answer = '内聚从低到高是偶然、逻辑、时间、过程、通信、顺序、功能。耦合从低到高是无直接耦合、数据、标记、控制、外部、公共、内容。', question_type = 0,
       knowledge_point = '软件工程', exam_subject = '系统架构设计师'
WHERE name = '架构10-10' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第10题', 10 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构10-10' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构10-11', '静态测试和动态测试有何不同？单元、集成、确认和系统测试分别依据什么？', '静态测试不运行程序，靠审查文档和代码；动态测试实际运行程序，常用黑盒和白盒方法。单元测试依据详细设计，集成测试依据概要设计，确认测试依据需求规格说明，系统测试依据用户需求或开发合同。', '', 0, '软件工程', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构10-11' AND q.is_deleted = 0);
UPDATE question SET intro = '静态测试和动态测试有何不同？单元、集成、确认和系统测试分别依据什么？', answer = '静态测试不运行程序，靠审查文档和代码；动态测试实际运行程序，常用黑盒和白盒方法。单元测试依据详细设计，集成测试依据概要设计，确认测试依据需求规格说明，系统测试依据用户需求或开发合同。', question_type = 0,
       knowledge_point = '软件工程', exam_subject = '系统架构设计师'
WHERE name = '架构10-11' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第11题', 11 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构10-11' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构10-12', '黑盒测试有哪些常用方法？白盒覆盖从低到高通常怎样排列？', '黑盒常用等价类划分、边界值分析、错误推测和因果图。白盒覆盖从低到高通常是语句覆盖、判定覆盖、条件覆盖、条件判定组合覆盖、路径覆盖。', '', 0, '软件工程', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构10-12' AND q.is_deleted = 0);
UPDATE question SET intro = '黑盒测试有哪些常用方法？白盒覆盖从低到高通常怎样排列？', answer = '黑盒常用等价类划分、边界值分析、错误推测和因果图。白盒覆盖从低到高通常是语句覆盖、判定覆盖、条件覆盖、条件判定组合覆盖、路径覆盖。', question_type = 0,
       knowledge_point = '软件工程', exam_subject = '系统架构设计师'
WHERE name = '架构10-12' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第12题', 12 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构10-12' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构10-13', 'McCabe 环路复杂度怎样计算？它和测试路径有什么关系？', '有向边数减去节点数再加 2。复杂度越大，独立路径通常越多，需要覆盖的测试路径也越多。', '', 0, '软件工程', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构10-13' AND q.is_deleted = 0);
UPDATE question SET intro = 'McCabe 环路复杂度怎样计算？它和测试路径有什么关系？', answer = '有向边数减去节点数再加 2。复杂度越大，独立路径通常越多，需要覆盖的测试路径也越多。', question_type = 0,
       knowledge_point = '软件工程', exam_subject = '系统架构设计师'
WHERE name = '架构10-13' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第13题', 13 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构10-13' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构10-14', '新旧系统转换有哪三种方式？软件维护分成哪四类？', '直接转换、并行转换和分段转换。维护分为正确性、适应性、完善性和预防性维护。', '', 0, '软件工程', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构10-14' AND q.is_deleted = 0);
UPDATE question SET intro = '新旧系统转换有哪三种方式？软件维护分成哪四类？', answer = '直接转换、并行转换和分段转换。维护分为正确性、适应性、完善性和预防性维护。', question_type = 0,
       knowledge_point = '软件工程', exam_subject = '系统架构设计师'
WHERE name = '架构10-14' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第14题', 14 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构10-14' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构10-15', '净室软件工程和基于构件的软件工程各强调什么？构件应具备哪些特征？', '净室方法强调在规约和设计阶段消除缺陷，并用统计方法验证质量。CBSE 强调用可复用构件组装系统。构件应可组装、可部署、有完整文档、相对独立，并符合标准化的构件模型。', '', 0, '软件工程', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构10-15' AND q.is_deleted = 0);
UPDATE question SET intro = '净室软件工程和基于构件的软件工程各强调什么？构件应具备哪些特征？', answer = '净室方法强调在规约和设计阶段消除缺陷，并用统计方法验证质量。CBSE 强调用可复用构件组装系统。构件应可组装、可部署、有完整文档、相对独立，并符合标准化的构件模型。', question_type = 0,
       knowledge_point = '软件工程', exam_subject = '系统架构设计师'
WHERE name = '架构10-15' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第15题', 15 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构10-15' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'CMM 的五个成熟度等级从低到高是什么？', '初始级、可重复级、已定义级、已管理级、优化级。', '系统架构设计师', 1 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'CMM 的五个成熟度等级从低到高是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '初始级、可重复级、已定义级、已管理级、优化级。', exam_subject = '系统架构设计师', order_num = 1, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'CMM 的五个成熟度等级从低到高是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '瀑布模型最适合什么需求状况？', '功能定义比较清楚，并且阶段可以按顺序推进的项目。', '系统架构设计师', 2 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '瀑布模型最适合什么需求状况？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '功能定义比较清楚，并且阶段可以按顺序推进的项目。', exam_subject = '系统架构设计师', order_num = 2, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '瀑布模型最适合什么需求状况？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '螺旋模型特别强调什么？', '风险分析。它适合庞大、复杂、风险较高的系统。', '系统架构设计师', 3 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '螺旋模型特别强调什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '风险分析。它适合庞大、复杂、风险较高的系统。', exam_subject = '系统架构设计师', order_num = 3, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '螺旋模型特别强调什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '敏捷方法的两个特点是什么？', '适应变化，以及以人为本。', '系统架构设计师', 4 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '敏捷方法的两个特点是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '适应变化，以及以人为本。', exam_subject = '系统架构设计师', order_num = 4, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '敏捷方法的两个特点是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'RUP 的三个特点是什么？', '用例驱动、以体系结构为中心、迭代与增量。', '系统架构设计师', 5 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'RUP 的三个特点是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '用例驱动、以体系结构为中心、迭代与增量。', exam_subject = '系统架构设计师', order_num = 5, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'RUP 的三个特点是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '逆向工程的四个级别从低到高是什么？', '实现级、结构级、功能级、领域级。', '系统架构设计师', 6 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '逆向工程的四个级别从低到高是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '实现级、结构级、功能级、领域级。', exam_subject = '系统架构设计师', order_num = 6, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '逆向工程的四个级别从低到高是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '功能需求和非功能需求有何不同？', '功能需求说明系统必须实现哪些功能；非功能需求说明质量属性和其他约束。', '系统架构设计师', 7 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '功能需求和非功能需求有何不同？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '功能需求说明系统必须实现哪些功能；非功能需求说明质量属性和其他约束。', exam_subject = '系统架构设计师', order_num = 7, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '功能需求和非功能需求有何不同？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '数据流图中的黑洞、奇迹分别指什么？', '黑洞是只有输入没有输出的加工；奇迹是只有输出没有输入的加工。', '系统架构设计师', 8 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '数据流图中的黑洞、奇迹分别指什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '黑洞是只有输入没有输出的加工；奇迹是只有输出没有输入的加工。', exam_subject = '系统架构设计师', order_num = 8, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '数据流图中的黑洞、奇迹分别指什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '功能内聚和顺序内聚有何区别？', '功能内聚是所有元素共同完成一个功能；顺序内聚是前一个处理的输出正好作为后一个处理的输入。', '系统架构设计师', 9 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '功能内聚和顺序内聚有何区别？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '功能内聚是所有元素共同完成一个功能；顺序内聚是前一个处理的输出正好作为后一个处理的输入。', exam_subject = '系统架构设计师', order_num = 9, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '功能内聚和顺序内聚有何区别？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '确认测试主要验证什么？', '软件的功能、性能和其他特性是否与用户需求一致。', '系统架构设计师', 10 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '确认测试主要验证什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '软件的功能、性能和其他特性是否与用户需求一致。', exam_subject = '系统架构设计师', order_num = 10, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '确认测试主要验证什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '白盒测试里，路径覆盖为什么通常强于语句覆盖？', '语句覆盖只要求每条语句执行一次；路径覆盖要求覆盖所有可行路径。', '系统架构设计师', 11 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '白盒测试里，路径覆盖为什么通常强于语句覆盖？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '语句覆盖只要求每条语句执行一次；路径覆盖要求覆盖所有可行路径。', exam_subject = '系统架构设计师', order_num = 11, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '白盒测试里，路径覆盖为什么通常强于语句覆盖？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'McCabe 环路复杂度的公式是什么？', '有向边数减去节点数，再加 2。', '系统架构设计师', 12 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'McCabe 环路复杂度的公式是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '有向边数减去节点数，再加 2。', exam_subject = '系统架构设计师', order_num = 12, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'McCabe 环路复杂度的公式是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '并行转换为什么风险较小？', '新旧系统同时运行一段时间，新系统出问题也不至于立刻中断原有业务。', '系统架构设计师', 13 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '并行转换为什么风险较小？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '新旧系统同时运行一段时间，新系统出问题也不至于立刻中断原有业务。', exam_subject = '系统架构设计师', order_num = 13, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '并行转换为什么风险较小？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '完善性维护针对什么？', '用户主动提出的新需求，用来增加功能或提高性能。', '系统架构设计师', 14 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '完善性维护针对什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '用户主动提出的新需求，用来增加功能或提高性能。', exam_subject = '系统架构设计师', order_num = 14, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '完善性维护针对什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'CBSE 的开发重点从哪里转到哪里？', '从重新编写程序，转到组装已有的可复用构件。', '系统架构设计师', 15 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'CBSE 的开发重点从哪里转到哪里？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '从重新编写程序，转到组装已有的可复用构件。', exam_subject = '系统架构设计师', order_num = 15, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'CBSE 的开发重点从哪里转到哪里？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '净室软件工程希望在什么阶段消除缺陷？', '在规约和设计阶段消除错误，再以较少缺陷的方式实现和验证。', '系统架构设计师', 16 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '净室软件工程希望在什么阶段消除缺陷？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '在规约和设计阶段消除错误，再以较少缺陷的方式实现和验证。', exam_subject = '系统架构设计师', order_num = 16, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '净室软件工程希望在什么阶段消除缺陷？' AND is_deleted = 0;

-- 11 面向对象技术
UPDATE learn_card SET title = '面向对象技术', summary = '面向对象技术', content = '## 第 1 页

面向对象技术历年真题考情：本章节每年考察3一5分左右。第二版更新：对应第二版教材5．3．2（面向对象基础、分析设计）小节以及26．2里的4，建模语言(UML)，有了比较大变动，原版教材是单独个章节，而新版没有单独章节，内容也都是分散的，而且还缺少了历年真题常考的UML图、设计模式、设计原则等种重要内容，这里我们还是必须保留这些内容，不然没法做面向对象开发统一建模语言UML设计模式真题了。1面向对象开发（1）对象：由数据及其操作所构成的封装体，是系统中用来描述客观事务的一个实体，是构成系统的一个基本单位。一个对象通常可以由对象名、属性和方法3个部分组成。（2）类：现实世界中实体的形式化描述，类将该实体的属性（数据）和操作（函数）封装在一起。对象是类的实例，类是对象的模板0类可以分为三种：实体类、接口类（边界类）和控制类。实体类的对象表示现实世界中真实的实体，如人、物等。接口类（边界类）的对象为用户提供一种与系统合作交互的方式，分为人和系统两大类，其中人的接口可以是显示屏、窗口、web窗体、对话框、菜单、列表框、其他显示控制、条形码、二维码或者用户与系统交互的其他方法。系统接口涉及到把数据发送到其他系统，或者从其他系统接收数据。控制类的对象用来控制活动流，充当协调者（3）抽象：通过特定的实例抽取共同特征以后形成概念的过程。它强调主要特征，忽略次要特征。一个对象是现实世界中一个实体的抽象，一个类是一组对象的抽象，抽象是一种单一化的描述，它强调给出与应用相关的特性，抛弃不相关的特性。

## 第 2 页

11面向对象开发（4）封装：是一种信息隐蔽技术，将相关的概念组成一个单元模块，并通过一个名称来引用。面向对象封装是将数据和基于数据的操作封装成一个整体对象，对数据的访问或修改只能通过对象对外提供的接口进行。（5）继承：表示类之间的层次关系（父类与子类），这种关系使得某类对象可以继承另外一类对象的特征，又可分为单继承和多继承。（6）多态不同的对象收到同一个消息时产生完全不同的结果包括参数多态（不同类型参数多种结构类型）、包含多态（父子类型关系）、过载多态（类似于重载，一个名字不同含义）、强制多态（强制类型转换）四种类型。多态由继承机制支持，将通用消息放在抽象层，具体不同的功能实现放在低层。面向对象开发（7）接口：描述对操作规范的说明，其只说明操作应该做什么，并没有定义操作如何做。（8）消息：体现对象间的交互，通过它向目标对象发送操作请求。（9）覆盖：子类在原有父类接口的基础上，用适合于自己要求的实现去置换父类中的相应实现。即在子类中重定义一个与父类同名同参的方法。（10）函数重载：与覆盖要区分开，函数重载与子类父类无关，且函数是同名不同参数。（11）绑定是一个把过程调用和响应调用所需要执行的代码加以结合的过程。在一般的程序设计语言中，绑定是在编译时进行的，叫作静态绑定。动态绑定则是在运行时进行的因此，一个给定的过程调用和代码的结合直到调用发生时才进行。

## 第 3 页

称为（）。A．方法标记答案：c考试真题在某销售系统中，客户采用扫描二维码进行支付。若采用面向对象方法开发该销售系统，则客户一个类中可以拥有多个名称相同而参数表（参数类型或参数个数或参数类型顺序）不同的方法，B．方法调用c．方法重载D，方法覆盖类属于（）类，二维码类属于（）类。A．接口B.实体A．接口B.实体1c.控制D.状态c.控制D.状态面向对象开发0面向对象的分析：是为了确定问题域，理解问题。包含五个活动：认定对象、组织对象、描述对象间的相互作用、确定对象的操作、定义对象的内部信息令面向对象需求建模：用例模型分析模型/识别参与者/合并需求获得用例/细化用例述/调整用例型·包含关系·扩展关系·泛化关系定义概念类识别类之间的关系/为类添加职贲/建立交互图·依赖关系·关联关系．聚合关系·组合关系·泛化关系·实现关系·例名称·筒要说明·事件流·非功能需求·前置条件·后置条件·扩展点·优先级

## 第 4 页

11面向对象开发令面向对象的设计：是设计分析模型和实现相应源代码，设计问题域的解决方案，与技术相关。OOD同样应遵循抽象、信息隐蔽、功能独立、模块化等设计准则。0面向对象的分析模型主要由顶层架构图、用例与用例图、领域概念模型构成设计模型丿包含以包图表示的软件体系结构图、以交互图表示的用例实现图、完整精确的类图、针对复杂对象的状态图和用以描述流程化处理过程的活动图等。分析模型 @计师鈧十用户界面：设计校类图（亮整．礴）面向对象开发0面向对象的设计原则：单一责任原则。就一个类而言，应该仅有一个引起它变化的原因。即，当需要修改某个类的时候原因有且只有一个，让一个类只做一种类型责任。（2）开放一封闭原则。软件实体（类、模块、函数等）应该是可以扩展的，即开放的；但是不可修改的，即封闭的（3）里氏替换原则。子类型必须能鸲替换掉他们的基类型。即，在任何父类可以出现的地方，都可以用子类的实例来赋值给父类型的引用。（4）亻衣赖倒置原则。抽象不应该依赖于细节，细节应该依赖于抽象。即，高层模块不应该亻衣赖于低层模块，二者都应该亻衣赖于抽象。（5）接口分离原则。不应该强迫客户依赖于它们不用的方法。接口属于客户，不属于它所在的类层次结构。即：亻衣赖于抽象，不要亻衣赖于具体，同时在抽象级别不应该有对于细节的亻衣赖。这样做的好处就在于可以最大限度地应对可能的变化。

## 第 5 页

1面向对象开发0一般来说，对面向对象软件的测试可分为下列4个层次进行。（1）算法层。/则试类中定义的每个方法，基本上相当于传统软件测试中的单元测试。（2）类层。测试封装在同一个类中的所有方法与属性之间的相互作用。在向面对象软件中类是基本模块，因此可以认为这是面向对象测试中所特有的模块测试。（3）模板层。测试一组协同工作的类之间的相互作用，大体上相当于传统软件测试中的集成测试，但是也有面向对象软件的特点（例如，对象之间通过发送消息相互作用）。（4）系统层巴各个子系统组装成完整的面向对象软件系统，在组装过程中同时进行测试。考试真题面向对象的分析模型主要由顶层架构图、用例与用例图和（）构成：设计模型则包含以（）表示的软件体系机构图、以交互图表示的用例实现图、完整精确的类图、描述复杂对象的（）和用以描述流程化处理过程的活动图等。A数据流模型A模型视图控制器A序列图答案：BB，领域概念模型c，功能分解图B，组件图B，协作图c，包图c，流程图D，功能需求模型D．2层、3层或N层D状态图在面向对象设计的原则中、（）原则是指抽象不应该亻衣赖予细节，细节应该亻衣赖于抽象，即应针对接口编程，而不是针对实现编程。A开闭B．里氏替换c．最少知识D．依赖倒置答案：D

## 第 6 页

2统一建模语言UML种可视化的建模语言，而非程序设计语言+UML（统一建模语言）持从需求分析开始的软件开发的全过程。0从总体上来看，UML的结构包括构造块、规则和公共机制三个部分。（1）构造块。UML有三种基本的构造块，分别是事物(thing)、关系。事物是UML的重要组成部分，关系把事物紧(relationship)和图(diagram)密联系在一起，图是多个相互关联的事物的集合。（2）公共机制。公共机制是指达到特定目标的公共UML方法。（3）规则。规则是构造块如何放在一起的规定。Q昌主动类．属性+方法0主动类display模型的解释部分，亻衣附于一个元素或消息2．统一建模语言UM接囗构件者构件状态协作名冫协作 «artifact» 制品名制品7．5注解用例名用例结点名结点动作令结构事物：模型的静态部分，如类、接口、用例、构件等；令行为事物：模型的动态部分，如交互、活动、状态机；令分组事物模型的组织部分，如包；令注释事物一组元素之上对其进行约束或解释的简单符号。

## 第 7 页

2统一建模语言UML0依赖：一个事物的语义亻衣赖于另一个事物的语义的变化而变化0关联：是一种结构关系，描述了一组链，链是对象之间的连接。分为组合和聚合都是部分和整体的关系，其中组合事物之间关系更强。两个类之间的关联，实际上是两个类所扮演角色的关联，因此，两个类之间可以有多个由不同角色标识的关联。0泛化：一般/特殊的关系，子类和父类之间的关系0实现：一个类元指定了另一个类元保证执行的契约。（的关联系巛 〗 聚合关考试真题(composition)关系。A，汽车和座位B．汽车和车窗答案：B 〔 0合关系（的泛化关系（0实现关系采用面向对象方法进行软件开发时，将汽车作为一个系统。以下（）之间不属于组成c．汽车和发动机D．汽车和音乐系统如图所示的UML类图中，Shop和Magazine之间为（）关系，Magazine和page之间为（）关系。UML类图通常不用于对（）进行建模。ShopB．依赖B．依赖A．关联A．关联A．系统的词汇c．逻辑数据库模式答案：AC0c．组合c．组合B．简单的协作D．对象快照，叩阳g00》D．继承D．继承

## 第 8 页

统一建模语言UML+UML2．0图，书上是13种，有的说法还包含制品图，分类如下：UML图22一共14种，了解即可，交互图静态图构图）虍例图：系统与外望券与者的交互动态图〈行为图）类图：一组类、接口、协作和它们之间的关系对象：一绢对象及它们之间的关系构件图：一个封装的类和它的接口望署图：软硬件之河映射短品图：系统的物理结构包图：由棂型本身分解而成的组织单元，以及他们之间的依赖关系相合结构图统一建模语言UML顺序图：强调按时河顺序通倌图（协作图）定时图：强调实际时间交互概览劇状态图：状态转换变迁活动图：类似程序流程图，并行行为0类图：静态图，为系统的静态设计视图，展现一组对象、接口、协作和它们之间的关系。UML类图如下．nanw:Na.me角name:Name属性操作get外．P楠回图10．11聚集关联address:Stnng依赖texID:Integer司ary：R曰UML类图多重度泛化

## 第 9 页

20对象图：静态图，展现某一时刻一组对象及它们之间的关系，为类图的某一快照。在没有类图的前提下，对象图就是静态设计视图。如下：erm= "Fa11" Term一 "Spnng统一建模语言UMLStudent对象Zhang；StudentLi：Student匿名对象= " 计算机导论 " 属性值链2统一建模语言UML0用例图：静态图，展现了一组用例、参与者以及它们之间的关系。用例图中的参与者是人、硬件或其他系统可以扮演的角色；用例是参与者完成的一系列操作，用例之间的关系有扩展、包含、泛化。如下：用例幽信息改0信皂0记外信息参与者诽与／用户0轟询外信

## 第 10 页

22统一建模语言UML0序列图：即顺序图，动态图，是场景的图形化表示，描述了以时间顺序组织的对象之间的交互活动。有同步消息（进行阻塞调用，调用者中止执行，等待控制权返回，需要等待返回消息，用实心三角箭头表示），异步消息（发出消息后继续执行，不引起调用者阻塞，也不等待返回消息，由空心箭头表示）、返回消息（由从右到左的虚线箭头表示）三种。如下．对象p：ODBCProxy啁用消息返回消息对象生命线setAction(a,d，0）setVaIues（3，4）commited对象销毁异步消息统一建模语言UML令通信图对象动态图，即协作图，强调参加交互的对象的组织。如下：2．setA以晒(a,d,o)3：紀oy0消息0OPB(、Proxy序号20 :setValues（d，3．4）．2．2message

## 第 11 页

22ReceiveOrder统一建模语言UML0状态图．动态图，展现了一个状态机，描述单个对象在多个用例中的行为包括简单状态和组合状态。转换可以通过事件触发器触发，事件触发后相应的监护条件会进行检查。状态图中转换和状态是两个独立的概念，如下．图中方框代表状态，箭头上的代表触发事件，实心圆点为起点和终占组合状态嵌套状态ldleProcessingTransmitingCleaningUp转换事件统一建模语言UML开始FillOrder分支lnotletel[elselDelivery监护表达式并发分岔S< lnvoiceReceivePayment动作0活动图：动态图，是一种特殊的状态图，展现了在系统内从一个活动到另一个活动的流程动的分岔和汇合线是一条水平粗线。牢记下图中并发分岔、并发汇合、监护表达式、分支、流等名词及含义。每个分岔的分支数代表了可同时运行的线程数。活动图中能鸲并行执行的是在一个分岔粗线下的分支上的活动并发汇合CI0Order结束

## 第 12 页

统一建模语言UML220构件图（组件图）：静态图，力统静态实现视图，展现了一组构件之间的组织和依赖。如下．OrderSystemProduccessorcomponent» ：entorySyst供接囗CustomerLookupS" 依赖／CustomerL00kup需接口 «component» 圈CustomerRev»sitory构件统一建模语言UML令部署图．静态图，为系统静态部署视图阝署图物理模块的节点分布。它与构件图相关，通常一个结点包含一个或多个构件。其依赖关系类似于包依赖，因此部署组件之间的亻衣赖是单向的类似于包含关系。如下： :DBServer «artifact”巴MySQLWebServer «artifact»bWebsite：UserClient．BrowserHTML5

## 第 13 页

2统一建模语言UML展现系统功能系娩分析、设计人昊逻辑视图（、）源代码结构程序员实现（implementationview）物理代码文僻和组件用例（use-caseview)隔求分析系统毳人员进程（processviea)线程、讲程、并发鈄发与同步鲶构系礻睏络工程师部（view)软件构件到物理结点咴射考试真题+UML4+1视图（1）逻辑视图。逻辑视图也称为设计视图它表示了设计模型中在架构方面具有重要意义的部分，即类、子系统、包和用例实现的子集（2）进程视图。进程视图是可执行线程和进程作为活动类的建模，匕是逻辑视图的一次执行实例，描述了并发与同步结构（3）实现视图。实现视图对组成基于系统的物理代码的文件和构件进行建模（4）部署视图。部署视图把构件部署到一组物理节点上表示软件到硬件的映射和分布结构。（5）用例视图。用例视图是最基本的需求分析模型用例(usecase)用来描述系统对事件做出响应时所采取的行动。用例之间是具有相关性的。在一个会员管理系统中，会员注册时可以采用电话和邮件两种方式。用例“会员注册 " 和 " 电话注册气“邮件注册 " 之间是（）关系。A．包含(include)B.扩展(extend)c，泛化(generalize)D，亻衣赖(dependson)答案：c以下关于UML状态图的叙述中，不正确的是（）A、活动可以在状态内执行，也可以在迁移时执行B、若事件触发一个没有特定监护条件的迁移，则对象离开当前状态c、迁移可以包含事件触发器，监护条件和状态D、事件触发迁移答案：B

## 第 14 页

考试真题在UML提供的系统视图中，（）是逻辑视图的一次执行实例，描述了并发与同步结构；（）是最基本的需求分析模型。A进程视图B．实现视图c．部署视图D，用例视图A进程视图B．实现视图．部署视图D．用例视图答案A如下所示的UML图是（），图中（I）表示0，（II）表示（）。ReceiveOrderA序列图B．状态图A合并分叉B分支B监护表达式A分支条件答案：DA3．设计模式创建型模式结构型模行为型模式 ÅR*fE(chainOf式命 $(command)*ä 式%**(interpreter)*äit/迭代器（@@婶r）模式中hß(mediator)**式备忘N(mement0)**式、／ "*ß(observer)*ä 式、／状态（state）模式*äfifi;i(templatemethod)iä 式、 '' 访问者（visit。r）模式c．通信图C．合并汇合c．动作名D．活动图D．/丿儿D．流名称FillOrder[mtcompletel[elselDeIIverySendlnvoiceReceivePayment、／T厂method)tä 式、／柚象工厂(abstractfactoryEt，/原型(prot0type)E式单例(singIeton)E式构建器（bui尾er）模式adarff}&(bridge)t*it组合式装n(decorator)E式、／享元(flyweight)模式代理（pro）模式有下划红的表示既可以是类模，也可以是对象模；无下划线的示只是对象式Close0rder令架构模式：软件设计中的吉尸决策，例如c／s结构就属于架构模式，架构模式反映了开发软件系统过程中所作的基本设计决策。0设计模式：每一个设计模式描述了一个在我们周围不断重复发生的问题，以及该问题的解决方案的核心样，你就能一次又一次地使用该方案而不必做重复劳动。设计模式的核心在于提供了相关问题的解决方案，使得人们可以更加简单方便的复用成功的的设计和体系结构。四个基本要素：模式名称、问题（应该在何时使用模式）、解决方案（设计的内容）、效果（模式应用的效令惯用法：是最低层的模式，关注软件系统的设计与实现，实现时通过某种特定的程序设计语言来描述构件与构件之间的关系。每种编程语言都有它自己特定的模式，即语言的惯用法。例如引用一计数就是c++语言中的一种惯用法。

## 第 15 页

33设计模式创建型设计模AbstractFactory抽象工厂模式Builder构建器模式FactoryMeth0d工厂方法模式Prototype原型模式Singleton单例模式定义提供一个接口，可以创建一系列相关或相互亻衣抽象接口赖的对象，而无需指定它们具体的类将一个复杂类的表示与其构造相分离，使得相类和构造分离同的构建过程能鸲得出不同的表示定义一个创建对象的接口，但由子类决定需要子类决定实例实例化哪一个类。使得子类实例化过程推迟用原型实例指定创建对象的类型，并且通过拷原型实例，拷贝这个原型来创建新的对象。保证一个类只有一个实例，并提供一个访问它唯一实例记忆关键字化0的全局访问点设计模式结构型设计定义记忆关键字转换，兼容接口Adapter适配器模式Bridge桥接模式Composite组合模式Decorator装饰模式Fagade外观模式FIyweight享元模式Proxy代理模式将一个类的接口转换成用户希望得到的另一种接口。它使原本不相容的接口得以协同工作将类的抽象部分和它的实现部分分离开来，使它们可抽象和实现分离以独立的变化将对象组合成树型结构以表示“整体一部分”的层次整体一部分，树形结构，使得用户对单个对象和组合对象的使用具有一结构致性附加职责动态的给一个对象添加一些额外的职责。它提供了用子类扩展功能的一个灵活的替代，比派生一个子类更加灵活定义一个高层接口，为子系统中的一组接口提供一个对外统一接囗一致的外观，从而简化了该子系统的使用提供支持大量细粒度对象共享的有效方法细粒度，共享为其他对象提供一种代理以控制这个对象的访问代理控制

## 第 16 页

33设计模式记忆关键字行为型设计ChainofResponsibiIity职责链模式Command命令模式lnterpreter解释器模式lterator迭代器模式Mediator中介者模式定义通过给多个对象处理请求的机会，减少请求的发送者传递请求、职责，与接收者之间的耦合。将接收对象链接起来，在链中链接传递请求，直到有一个对象处理这个请求将一个请求封装为一个对象，从而可用不同的请求对日志记录、可撤客户进行参数化，将请求排队或记录请求日志，支持销可撤销的操作给定一种语言，定义它的文法表示，并定义一个解释解释器，虚拟机器，该解释器用来根据文法表示来解释语言中的句子提供一种方法来顺序访问一个聚合对象中的各个元素顺序访问，不暴而不需要暴露该对象的内部表示露内部0用一个中介对象来封装一系列的对象交互。它使各对不直接引用象不需要显式地相互调用，从而达到低耦合，还可以独立的改变对象间的交互设计模式记忆关键字行为型设计模式Memento备忘录模式Observer观察者模式State状态模式Strategy策略模式TemplateMethod模板方法模式Visitor访问者模式定义在不破坏封装性的前提下，捕获一个对象的内部状态，保存，恢复并在该对象之外保存这个状态，从而可以在以后将该对象恢复到原先保存的状态定义对象间的一种一对多的亻衣赖关系，当一个对象的状通知、自动更新态发生改变时，所有依赖于它的对象都得到通知并自动更新允许一个对象在其内部状态改变时改变它的行为状态变成类定义一系列算法，把它们一个个封装起来，并且使它们算法替换之间可互相替换，从而让算法可以独立于使用它的用户而变化定义一个操作中的算法骨架，而将一些步骤延迟到子类中，使得子类可以不改变一个算法的结构即可重新定义算法的某些特定步骤表示一个作用于某对象结构中的各元素的操作，使得在数据和操作分离不改变各元素的类的前提下定义作用于这些元素的新操

## 第 17 页

考试真题设计模式描述了一个出现在特定设计语境中的设计再现问题，并为它的解决方案提供了一个经过充分验证的通用方案，不同的设计模式关注解决不同的问题。例如，抽象工厂模式提供一个接囗，可以创建一系列相关或相互亻衣赖的对象，而无需指定它们具体的类，它是一种（54）模式；（55）模式将类的抽象部分和它的实现部分分离出来，使它们可以独立变化，它属于（56）模式；（57）模式将一个请求封装为一个对象，从而可用不同的请求对客户进行参数化，将请求排队或记录请求日志，支持可撤销的操作。（54）A．组合型B．结构型c．行为型D．创建型（55）A.BridgeD.AdapterB．ProxyC.Prototype（56）A．组合型B．结构型c．行为型D，创建型（57）A ℃ ommandB.FacadeC.MementoD.Visitor答案：（54）D，（55）A,（56）B，（57）A考试真题欲开发一个绘图软件，要求使用不同的绘图程序绘制不同的图形，该绘图软件的扩展性要求将不断扩充新的图形和新的绘图程序，以绘制直线和图形为例，得到如下图所示的类图，该设计采用（）模式将抽象部分与其实现部分分离，使它们都可以独立的变化。其中（）定义了实现类接口，该模式适用于（）的情况，该模式属于（）模式。m适配器（adapten)c、桥接(Bridge)ShapeB、装饰（Decorator)D、组合（composite）B、Circle和RectangIeVIDrawing*QV2DrawingD、Drawingm不希望在抽象和它的实现部分之间有一个固定判定关系B、想表示对象的部分一整体层次结构，c、想使用一个已经存在的类，而它的接口不符合要求tdrav0D、在不影响其他对象的情况下，以动态透明的方式给单个tdradine()tdra•L•oe()tdrav0li艹0tdra•Circle()tdra•l.tne()对象添加职责A、创建型对象c、行为型对象答案：CDB、结构型对象D、结构型类',
       category = '系统架构设计师', plan_date = @today + INTERVAL 11 DAY, status = 1, article_id = NULL
WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '架构学习卡片 11' OR title = '面向对象技术' OR plan_date = @today + INTERVAL 11 DAY);
INSERT INTO learn_card (bootcamp_id, title, summary, content, category, plan_date, est_minutes, status, order_num)
SELECT @archBc, '面向对象技术', '面向对象技术', '## 第 1 页

面向对象技术历年真题考情：本章节每年考察3一5分左右。第二版更新：对应第二版教材5．3．2（面向对象基础、分析设计）小节以及26．2里的4，建模语言(UML)，有了比较大变动，原版教材是单独个章节，而新版没有单独章节，内容也都是分散的，而且还缺少了历年真题常考的UML图、设计模式、设计原则等种重要内容，这里我们还是必须保留这些内容，不然没法做面向对象开发统一建模语言UML设计模式真题了。1面向对象开发（1）对象：由数据及其操作所构成的封装体，是系统中用来描述客观事务的一个实体，是构成系统的一个基本单位。一个对象通常可以由对象名、属性和方法3个部分组成。（2）类：现实世界中实体的形式化描述，类将该实体的属性（数据）和操作（函数）封装在一起。对象是类的实例，类是对象的模板0类可以分为三种：实体类、接口类（边界类）和控制类。实体类的对象表示现实世界中真实的实体，如人、物等。接口类（边界类）的对象为用户提供一种与系统合作交互的方式，分为人和系统两大类，其中人的接口可以是显示屏、窗口、web窗体、对话框、菜单、列表框、其他显示控制、条形码、二维码或者用户与系统交互的其他方法。系统接口涉及到把数据发送到其他系统，或者从其他系统接收数据。控制类的对象用来控制活动流，充当协调者（3）抽象：通过特定的实例抽取共同特征以后形成概念的过程。它强调主要特征，忽略次要特征。一个对象是现实世界中一个实体的抽象，一个类是一组对象的抽象，抽象是一种单一化的描述，它强调给出与应用相关的特性，抛弃不相关的特性。

## 第 2 页

11面向对象开发（4）封装：是一种信息隐蔽技术，将相关的概念组成一个单元模块，并通过一个名称来引用。面向对象封装是将数据和基于数据的操作封装成一个整体对象，对数据的访问或修改只能通过对象对外提供的接口进行。（5）继承：表示类之间的层次关系（父类与子类），这种关系使得某类对象可以继承另外一类对象的特征，又可分为单继承和多继承。（6）多态不同的对象收到同一个消息时产生完全不同的结果包括参数多态（不同类型参数多种结构类型）、包含多态（父子类型关系）、过载多态（类似于重载，一个名字不同含义）、强制多态（强制类型转换）四种类型。多态由继承机制支持，将通用消息放在抽象层，具体不同的功能实现放在低层。面向对象开发（7）接口：描述对操作规范的说明，其只说明操作应该做什么，并没有定义操作如何做。（8）消息：体现对象间的交互，通过它向目标对象发送操作请求。（9）覆盖：子类在原有父类接口的基础上，用适合于自己要求的实现去置换父类中的相应实现。即在子类中重定义一个与父类同名同参的方法。（10）函数重载：与覆盖要区分开，函数重载与子类父类无关，且函数是同名不同参数。（11）绑定是一个把过程调用和响应调用所需要执行的代码加以结合的过程。在一般的程序设计语言中，绑定是在编译时进行的，叫作静态绑定。动态绑定则是在运行时进行的因此，一个给定的过程调用和代码的结合直到调用发生时才进行。

## 第 3 页

称为（）。A．方法标记答案：c考试真题在某销售系统中，客户采用扫描二维码进行支付。若采用面向对象方法开发该销售系统，则客户一个类中可以拥有多个名称相同而参数表（参数类型或参数个数或参数类型顺序）不同的方法，B．方法调用c．方法重载D，方法覆盖类属于（）类，二维码类属于（）类。A．接口B.实体A．接口B.实体1c.控制D.状态c.控制D.状态面向对象开发0面向对象的分析：是为了确定问题域，理解问题。包含五个活动：认定对象、组织对象、描述对象间的相互作用、确定对象的操作、定义对象的内部信息令面向对象需求建模：用例模型分析模型/识别参与者/合并需求获得用例/细化用例述/调整用例型·包含关系·扩展关系·泛化关系定义概念类识别类之间的关系/为类添加职贲/建立交互图·依赖关系·关联关系．聚合关系·组合关系·泛化关系·实现关系·例名称·筒要说明·事件流·非功能需求·前置条件·后置条件·扩展点·优先级

## 第 4 页

11面向对象开发令面向对象的设计：是设计分析模型和实现相应源代码，设计问题域的解决方案，与技术相关。OOD同样应遵循抽象、信息隐蔽、功能独立、模块化等设计准则。0面向对象的分析模型主要由顶层架构图、用例与用例图、领域概念模型构成设计模型丿包含以包图表示的软件体系结构图、以交互图表示的用例实现图、完整精确的类图、针对复杂对象的状态图和用以描述流程化处理过程的活动图等。分析模型 @计师鈧十用户界面：设计校类图（亮整．礴）面向对象开发0面向对象的设计原则：单一责任原则。就一个类而言，应该仅有一个引起它变化的原因。即，当需要修改某个类的时候原因有且只有一个，让一个类只做一种类型责任。（2）开放一封闭原则。软件实体（类、模块、函数等）应该是可以扩展的，即开放的；但是不可修改的，即封闭的（3）里氏替换原则。子类型必须能鸲替换掉他们的基类型。即，在任何父类可以出现的地方，都可以用子类的实例来赋值给父类型的引用。（4）亻衣赖倒置原则。抽象不应该依赖于细节，细节应该依赖于抽象。即，高层模块不应该亻衣赖于低层模块，二者都应该亻衣赖于抽象。（5）接口分离原则。不应该强迫客户依赖于它们不用的方法。接口属于客户，不属于它所在的类层次结构。即：亻衣赖于抽象，不要亻衣赖于具体，同时在抽象级别不应该有对于细节的亻衣赖。这样做的好处就在于可以最大限度地应对可能的变化。

## 第 5 页

1面向对象开发0一般来说，对面向对象软件的测试可分为下列4个层次进行。（1）算法层。/则试类中定义的每个方法，基本上相当于传统软件测试中的单元测试。（2）类层。测试封装在同一个类中的所有方法与属性之间的相互作用。在向面对象软件中类是基本模块，因此可以认为这是面向对象测试中所特有的模块测试。（3）模板层。测试一组协同工作的类之间的相互作用，大体上相当于传统软件测试中的集成测试，但是也有面向对象软件的特点（例如，对象之间通过发送消息相互作用）。（4）系统层巴各个子系统组装成完整的面向对象软件系统，在组装过程中同时进行测试。考试真题面向对象的分析模型主要由顶层架构图、用例与用例图和（）构成：设计模型则包含以（）表示的软件体系机构图、以交互图表示的用例实现图、完整精确的类图、描述复杂对象的（）和用以描述流程化处理过程的活动图等。A数据流模型A模型视图控制器A序列图答案：BB，领域概念模型c，功能分解图B，组件图B，协作图c，包图c，流程图D，功能需求模型D．2层、3层或N层D状态图在面向对象设计的原则中、（）原则是指抽象不应该亻衣赖予细节，细节应该亻衣赖于抽象，即应针对接口编程，而不是针对实现编程。A开闭B．里氏替换c．最少知识D．依赖倒置答案：D

## 第 6 页

2统一建模语言UML种可视化的建模语言，而非程序设计语言+UML（统一建模语言）持从需求分析开始的软件开发的全过程。0从总体上来看，UML的结构包括构造块、规则和公共机制三个部分。（1）构造块。UML有三种基本的构造块，分别是事物(thing)、关系。事物是UML的重要组成部分，关系把事物紧(relationship)和图(diagram)密联系在一起，图是多个相互关联的事物的集合。（2）公共机制。公共机制是指达到特定目标的公共UML方法。（3）规则。规则是构造块如何放在一起的规定。Q昌主动类．属性+方法0主动类display模型的解释部分，亻衣附于一个元素或消息2．统一建模语言UM接囗构件者构件状态协作名冫协作 «artifact» 制品名制品7．5注解用例名用例结点名结点动作令结构事物：模型的静态部分，如类、接口、用例、构件等；令行为事物：模型的动态部分，如交互、活动、状态机；令分组事物模型的组织部分，如包；令注释事物一组元素之上对其进行约束或解释的简单符号。

## 第 7 页

2统一建模语言UML0依赖：一个事物的语义亻衣赖于另一个事物的语义的变化而变化0关联：是一种结构关系，描述了一组链，链是对象之间的连接。分为组合和聚合都是部分和整体的关系，其中组合事物之间关系更强。两个类之间的关联，实际上是两个类所扮演角色的关联，因此，两个类之间可以有多个由不同角色标识的关联。0泛化：一般/特殊的关系，子类和父类之间的关系0实现：一个类元指定了另一个类元保证执行的契约。（的关联系巛 〗 聚合关考试真题(composition)关系。A，汽车和座位B．汽车和车窗答案：B 〔 0合关系（的泛化关系（0实现关系采用面向对象方法进行软件开发时，将汽车作为一个系统。以下（）之间不属于组成c．汽车和发动机D．汽车和音乐系统如图所示的UML类图中，Shop和Magazine之间为（）关系，Magazine和page之间为（）关系。UML类图通常不用于对（）进行建模。ShopB．依赖B．依赖A．关联A．关联A．系统的词汇c．逻辑数据库模式答案：AC0c．组合c．组合B．简单的协作D．对象快照，叩阳g00》D．继承D．继承

## 第 8 页

统一建模语言UML+UML2．0图，书上是13种，有的说法还包含制品图，分类如下：UML图22一共14种，了解即可，交互图静态图构图）虍例图：系统与外望券与者的交互动态图〈行为图）类图：一组类、接口、协作和它们之间的关系对象：一绢对象及它们之间的关系构件图：一个封装的类和它的接口望署图：软硬件之河映射短品图：系统的物理结构包图：由棂型本身分解而成的组织单元，以及他们之间的依赖关系相合结构图统一建模语言UML顺序图：强调按时河顺序通倌图（协作图）定时图：强调实际时间交互概览劇状态图：状态转换变迁活动图：类似程序流程图，并行行为0类图：静态图，为系统的静态设计视图，展现一组对象、接口、协作和它们之间的关系。UML类图如下．nanw:Na.me角name:Name属性操作get外．P楠回图10．11聚集关联address:Stnng依赖texID:Integer司ary：R曰UML类图多重度泛化

## 第 9 页

20对象图：静态图，展现某一时刻一组对象及它们之间的关系，为类图的某一快照。在没有类图的前提下，对象图就是静态设计视图。如下：erm= "Fa11" Term一 "Spnng统一建模语言UMLStudent对象Zhang；StudentLi：Student匿名对象= " 计算机导论 " 属性值链2统一建模语言UML0用例图：静态图，展现了一组用例、参与者以及它们之间的关系。用例图中的参与者是人、硬件或其他系统可以扮演的角色；用例是参与者完成的一系列操作，用例之间的关系有扩展、包含、泛化。如下：用例幽信息改0信皂0记外信息参与者诽与／用户0轟询外信

## 第 10 页

22统一建模语言UML0序列图：即顺序图，动态图，是场景的图形化表示，描述了以时间顺序组织的对象之间的交互活动。有同步消息（进行阻塞调用，调用者中止执行，等待控制权返回，需要等待返回消息，用实心三角箭头表示），异步消息（发出消息后继续执行，不引起调用者阻塞，也不等待返回消息，由空心箭头表示）、返回消息（由从右到左的虚线箭头表示）三种。如下．对象p：ODBCProxy啁用消息返回消息对象生命线setAction(a,d，0）setVaIues（3，4）commited对象销毁异步消息统一建模语言UML令通信图对象动态图，即协作图，强调参加交互的对象的组织。如下：2．setA以晒(a,d,o)3：紀oy0消息0OPB(、Proxy序号20 :setValues（d，3．4）．2．2message

## 第 11 页

22ReceiveOrder统一建模语言UML0状态图．动态图，展现了一个状态机，描述单个对象在多个用例中的行为包括简单状态和组合状态。转换可以通过事件触发器触发，事件触发后相应的监护条件会进行检查。状态图中转换和状态是两个独立的概念，如下．图中方框代表状态，箭头上的代表触发事件，实心圆点为起点和终占组合状态嵌套状态ldleProcessingTransmitingCleaningUp转换事件统一建模语言UML开始FillOrder分支lnotletel[elselDelivery监护表达式并发分岔S< lnvoiceReceivePayment动作0活动图：动态图，是一种特殊的状态图，展现了在系统内从一个活动到另一个活动的流程动的分岔和汇合线是一条水平粗线。牢记下图中并发分岔、并发汇合、监护表达式、分支、流等名词及含义。每个分岔的分支数代表了可同时运行的线程数。活动图中能鸲并行执行的是在一个分岔粗线下的分支上的活动并发汇合CI0Order结束

## 第 12 页

统一建模语言UML220构件图（组件图）：静态图，力统静态实现视图，展现了一组构件之间的组织和依赖。如下．OrderSystemProduccessorcomponent» ：entorySyst供接囗CustomerLookupS" 依赖／CustomerL00kup需接口 «component» 圈CustomerRev»sitory构件统一建模语言UML令部署图．静态图，为系统静态部署视图阝署图物理模块的节点分布。它与构件图相关，通常一个结点包含一个或多个构件。其依赖关系类似于包依赖，因此部署组件之间的亻衣赖是单向的类似于包含关系。如下： :DBServer «artifact”巴MySQLWebServer «artifact»bWebsite：UserClient．BrowserHTML5

## 第 13 页

2统一建模语言UML展现系统功能系娩分析、设计人昊逻辑视图（、）源代码结构程序员实现（implementationview）物理代码文僻和组件用例（use-caseview)隔求分析系统毳人员进程（processviea)线程、讲程、并发鈄发与同步鲶构系礻睏络工程师部（view)软件构件到物理结点咴射考试真题+UML4+1视图（1）逻辑视图。逻辑视图也称为设计视图它表示了设计模型中在架构方面具有重要意义的部分，即类、子系统、包和用例实现的子集（2）进程视图。进程视图是可执行线程和进程作为活动类的建模，匕是逻辑视图的一次执行实例，描述了并发与同步结构（3）实现视图。实现视图对组成基于系统的物理代码的文件和构件进行建模（4）部署视图。部署视图把构件部署到一组物理节点上表示软件到硬件的映射和分布结构。（5）用例视图。用例视图是最基本的需求分析模型用例(usecase)用来描述系统对事件做出响应时所采取的行动。用例之间是具有相关性的。在一个会员管理系统中，会员注册时可以采用电话和邮件两种方式。用例“会员注册 " 和 " 电话注册气“邮件注册 " 之间是（）关系。A．包含(include)B.扩展(extend)c，泛化(generalize)D，亻衣赖(dependson)答案：c以下关于UML状态图的叙述中，不正确的是（）A、活动可以在状态内执行，也可以在迁移时执行B、若事件触发一个没有特定监护条件的迁移，则对象离开当前状态c、迁移可以包含事件触发器，监护条件和状态D、事件触发迁移答案：B

## 第 14 页

考试真题在UML提供的系统视图中，（）是逻辑视图的一次执行实例，描述了并发与同步结构；（）是最基本的需求分析模型。A进程视图B．实现视图c．部署视图D，用例视图A进程视图B．实现视图．部署视图D．用例视图答案A如下所示的UML图是（），图中（I）表示0，（II）表示（）。ReceiveOrderA序列图B．状态图A合并分叉B分支B监护表达式A分支条件答案：DA3．设计模式创建型模式结构型模行为型模式 ÅR*fE(chainOf式命 $(command)*ä 式%**(interpreter)*äit/迭代器（@@婶r）模式中hß(mediator)**式备忘N(mement0)**式、／ "*ß(observer)*ä 式、／状态（state）模式*äfifi;i(templatemethod)iä 式、 '' 访问者（visit。r）模式c．通信图C．合并汇合c．动作名D．活动图D．/丿儿D．流名称FillOrder[mtcompletel[elselDeIIverySendlnvoiceReceivePayment、／T厂method)tä 式、／柚象工厂(abstractfactoryEt，/原型(prot0type)E式单例(singIeton)E式构建器（bui尾er）模式adarff}&(bridge)t*it组合式装n(decorator)E式、／享元(flyweight)模式代理（pro）模式有下划红的表示既可以是类模，也可以是对象模；无下划线的示只是对象式Close0rder令架构模式：软件设计中的吉尸决策，例如c／s结构就属于架构模式，架构模式反映了开发软件系统过程中所作的基本设计决策。0设计模式：每一个设计模式描述了一个在我们周围不断重复发生的问题，以及该问题的解决方案的核心样，你就能一次又一次地使用该方案而不必做重复劳动。设计模式的核心在于提供了相关问题的解决方案，使得人们可以更加简单方便的复用成功的的设计和体系结构。四个基本要素：模式名称、问题（应该在何时使用模式）、解决方案（设计的内容）、效果（模式应用的效令惯用法：是最低层的模式，关注软件系统的设计与实现，实现时通过某种特定的程序设计语言来描述构件与构件之间的关系。每种编程语言都有它自己特定的模式，即语言的惯用法。例如引用一计数就是c++语言中的一种惯用法。

## 第 15 页

33设计模式创建型设计模AbstractFactory抽象工厂模式Builder构建器模式FactoryMeth0d工厂方法模式Prototype原型模式Singleton单例模式定义提供一个接口，可以创建一系列相关或相互亻衣抽象接口赖的对象，而无需指定它们具体的类将一个复杂类的表示与其构造相分离，使得相类和构造分离同的构建过程能鸲得出不同的表示定义一个创建对象的接口，但由子类决定需要子类决定实例实例化哪一个类。使得子类实例化过程推迟用原型实例指定创建对象的类型，并且通过拷原型实例，拷贝这个原型来创建新的对象。保证一个类只有一个实例，并提供一个访问它唯一实例记忆关键字化0的全局访问点设计模式结构型设计定义记忆关键字转换，兼容接口Adapter适配器模式Bridge桥接模式Composite组合模式Decorator装饰模式Fagade外观模式FIyweight享元模式Proxy代理模式将一个类的接口转换成用户希望得到的另一种接口。它使原本不相容的接口得以协同工作将类的抽象部分和它的实现部分分离开来，使它们可抽象和实现分离以独立的变化将对象组合成树型结构以表示“整体一部分”的层次整体一部分，树形结构，使得用户对单个对象和组合对象的使用具有一结构致性附加职责动态的给一个对象添加一些额外的职责。它提供了用子类扩展功能的一个灵活的替代，比派生一个子类更加灵活定义一个高层接口，为子系统中的一组接口提供一个对外统一接囗一致的外观，从而简化了该子系统的使用提供支持大量细粒度对象共享的有效方法细粒度，共享为其他对象提供一种代理以控制这个对象的访问代理控制

## 第 16 页

33设计模式记忆关键字行为型设计ChainofResponsibiIity职责链模式Command命令模式lnterpreter解释器模式lterator迭代器模式Mediator中介者模式定义通过给多个对象处理请求的机会，减少请求的发送者传递请求、职责，与接收者之间的耦合。将接收对象链接起来，在链中链接传递请求，直到有一个对象处理这个请求将一个请求封装为一个对象，从而可用不同的请求对日志记录、可撤客户进行参数化，将请求排队或记录请求日志，支持销可撤销的操作给定一种语言，定义它的文法表示，并定义一个解释解释器，虚拟机器，该解释器用来根据文法表示来解释语言中的句子提供一种方法来顺序访问一个聚合对象中的各个元素顺序访问，不暴而不需要暴露该对象的内部表示露内部0用一个中介对象来封装一系列的对象交互。它使各对不直接引用象不需要显式地相互调用，从而达到低耦合，还可以独立的改变对象间的交互设计模式记忆关键字行为型设计模式Memento备忘录模式Observer观察者模式State状态模式Strategy策略模式TemplateMethod模板方法模式Visitor访问者模式定义在不破坏封装性的前提下，捕获一个对象的内部状态，保存，恢复并在该对象之外保存这个状态，从而可以在以后将该对象恢复到原先保存的状态定义对象间的一种一对多的亻衣赖关系，当一个对象的状通知、自动更新态发生改变时，所有依赖于它的对象都得到通知并自动更新允许一个对象在其内部状态改变时改变它的行为状态变成类定义一系列算法，把它们一个个封装起来，并且使它们算法替换之间可互相替换，从而让算法可以独立于使用它的用户而变化定义一个操作中的算法骨架，而将一些步骤延迟到子类中，使得子类可以不改变一个算法的结构即可重新定义算法的某些特定步骤表示一个作用于某对象结构中的各元素的操作，使得在数据和操作分离不改变各元素的类的前提下定义作用于这些元素的新操

## 第 17 页

考试真题设计模式描述了一个出现在特定设计语境中的设计再现问题，并为它的解决方案提供了一个经过充分验证的通用方案，不同的设计模式关注解决不同的问题。例如，抽象工厂模式提供一个接囗，可以创建一系列相关或相互亻衣赖的对象，而无需指定它们具体的类，它是一种（54）模式；（55）模式将类的抽象部分和它的实现部分分离出来，使它们可以独立变化，它属于（56）模式；（57）模式将一个请求封装为一个对象，从而可用不同的请求对客户进行参数化，将请求排队或记录请求日志，支持可撤销的操作。（54）A．组合型B．结构型c．行为型D．创建型（55）A.BridgeD.AdapterB．ProxyC.Prototype（56）A．组合型B．结构型c．行为型D，创建型（57）A ℃ ommandB.FacadeC.MementoD.Visitor答案：（54）D，（55）A,（56）B，（57）A考试真题欲开发一个绘图软件，要求使用不同的绘图程序绘制不同的图形，该绘图软件的扩展性要求将不断扩充新的图形和新的绘图程序，以绘制直线和图形为例，得到如下图所示的类图，该设计采用（）模式将抽象部分与其实现部分分离，使它们都可以独立的变化。其中（）定义了实现类接口，该模式适用于（）的情况，该模式属于（）模式。m适配器（adapten)c、桥接(Bridge)ShapeB、装饰（Decorator)D、组合（composite）B、Circle和RectangIeVIDrawing*QV2DrawingD、Drawingm不希望在抽象和它的实现部分之间有一个固定判定关系B、想表示对象的部分一整体层次结构，c、想使用一个已经存在的类，而它的接口不符合要求tdrav0D、在不影响其他对象的情况下，以动态透明的方式给单个tdradine()tdra•L•oe()tdrav0li艹0tdra•Circle()tdra•l.tne()对象添加职责A、创建型对象c、行为型对象答案：CDB、结构型对象D、结构型类', '系统架构设计师', @today + INTERVAL 11 DAY, 20, 1, 12
FROM DUAL WHERE @archBc IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM learn_card c WHERE c.bootcamp_id = @archBc AND c.is_deleted = 0
      AND (c.title = '面向对象技术' OR c.plan_date = @today + INTERVAL 11 DAY)
  );
SET @archDay = (SELECT id FROM learn_card WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '面向对象技术' OR plan_date = @today + INTERVAL 11 DAY) LIMIT 1);
INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status)
SELECT c.id, '系统架构设计师·面向对象技术', 1, 11, 13, 1 FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM paper p WHERE p.name = '系统架构设计师·面向对象技术' AND p.is_deleted = 0);
SET @archPaper = (SELECT id FROM paper WHERE name = '系统架构设计师·面向对象技术' AND is_deleted = 0 LIMIT 1);
UPDATE paper SET question_total = 13, status = 1, paper_cate_id = (SELECT id FROM paper_cate WHERE name = '系统架构设计师' AND is_deleted = 0 LIMIT 1)
WHERE id = @archPaper;
UPDATE learn_card SET paper_id = @archPaper WHERE id = @archDay;
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构11-01', '对象、类、抽象、封装、继承和多态分别是什么意思？多态有哪四种类型？', '对象是数据和操作的封装体；类是对一组对象的抽象模板；抽象是抽出主要特征、忽略次要特征；封装把数据和操作放在一起，外部只能通过接口访问；继承表示类之间的层次关系；多态是不同对象收到同一消息后产生不同结果。四种多态是参数多态、包含多态、过载多态和强制多态。', '', 0, '面向对象技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构11-01' AND q.is_deleted = 0);
UPDATE question SET intro = '对象、类、抽象、封装、继承和多态分别是什么意思？多态有哪四种类型？', answer = '对象是数据和操作的封装体；类是对一组对象的抽象模板；抽象是抽出主要特征、忽略次要特征；封装把数据和操作放在一起，外部只能通过接口访问；继承表示类之间的层次关系；多态是不同对象收到同一消息后产生不同结果。四种多态是参数多态、包含多态、过载多态和强制多态。', question_type = 0,
       knowledge_point = '面向对象技术', exam_subject = '系统架构设计师'
WHERE name = '架构11-01' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第1题', 1 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构11-01' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构11-02', '接口、消息、覆盖、重载和绑定各指什么？静态绑定和动态绑定有何不同？', '接口只说明操作做什么，不说明怎么做。消息是对象之间的交互请求。覆盖是子类重定义与父类同名同参的方法。重载是同名但参数不同的方法，和父子类无关。绑定是把过程调用和实际执行代码结合起来；编译时完成叫静态绑定，运行时完成叫动态绑定。', '', 0, '面向对象技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构11-02' AND q.is_deleted = 0);
UPDATE question SET intro = '接口、消息、覆盖、重载和绑定各指什么？静态绑定和动态绑定有何不同？', answer = '接口只说明操作做什么，不说明怎么做。消息是对象之间的交互请求。覆盖是子类重定义与父类同名同参的方法。重载是同名但参数不同的方法，和父子类无关。绑定是把过程调用和实际执行代码结合起来；编译时完成叫静态绑定，运行时完成叫动态绑定。', question_type = 0,
       knowledge_point = '面向对象技术', exam_subject = '系统架构设计师'
WHERE name = '架构11-02' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第2题', 2 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构11-02' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构11-03', '实体类、接口类和控制类分别承担什么职责？', '实体类表示现实中的人、物等对象；接口类负责与用户或其他系统交互；控制类负责协调活动流程。', '', 0, '面向对象技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构11-03' AND q.is_deleted = 0);
UPDATE question SET intro = '实体类、接口类和控制类分别承担什么职责？', answer = '实体类表示现实中的人、物等对象；接口类负责与用户或其他系统交互；控制类负责协调活动流程。', question_type = 0,
       knowledge_point = '面向对象技术', exam_subject = '系统架构设计师'
WHERE name = '架构11-03' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第3题', 3 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构11-03' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构11-04', '面向对象分析通常包含哪五个活动？面向对象设计应遵循哪些准则？', '认定对象、组织对象、描述对象间的相互作用、确定对象的操作、定义对象的内部信息。设计仍应遵循抽象、信息隐蔽、功能独立和模块化。', '', 0, '面向对象技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构11-04' AND q.is_deleted = 0);
UPDATE question SET intro = '面向对象分析通常包含哪五个活动？面向对象设计应遵循哪些准则？', answer = '认定对象、组织对象、描述对象间的相互作用、确定对象的操作、定义对象的内部信息。设计仍应遵循抽象、信息隐蔽、功能独立和模块化。', question_type = 0,
       knowledge_point = '面向对象技术', exam_subject = '系统架构设计师'
WHERE name = '架构11-04' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第4题', 4 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构11-04' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构11-05', '单一责任、开放封闭、里氏替换、依赖倒置和接口分离原则各要求什么？', '一个类只应有一个引起变化的原因；软件实体应对扩展开放、对修改封闭；子类对象应能替换父类对象；抽象不应依赖细节，细节应依赖抽象；不应强迫客户依赖它用不到的方法。', '', 0, '面向对象技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构11-05' AND q.is_deleted = 0);
UPDATE question SET intro = '单一责任、开放封闭、里氏替换、依赖倒置和接口分离原则各要求什么？', answer = '一个类只应有一个引起变化的原因；软件实体应对扩展开放、对修改封闭；子类对象应能替换父类对象；抽象不应依赖细节，细节应依赖抽象；不应强迫客户依赖它用不到的方法。', question_type = 0,
       knowledge_point = '面向对象技术', exam_subject = '系统架构设计师'
WHERE name = '架构11-05' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第5题', 5 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构11-05' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构11-06', '面向对象测试的四个层次是什么？它们和传统单元测试、集成测试如何对应？', '算法层、类层、模板层和系统层。算法层接近单元测试，模板层接近集成测试，系统层把子系统组装成完整系统并测试。', '', 0, '面向对象技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构11-06' AND q.is_deleted = 0);
UPDATE question SET intro = '面向对象测试的四个层次是什么？它们和传统单元测试、集成测试如何对应？', answer = '算法层、类层、模板层和系统层。算法层接近单元测试，模板层接近集成测试，系统层把子系统组装成完整系统并测试。', question_type = 0,
       knowledge_point = '面向对象技术', exam_subject = '系统架构设计师'
WHERE name = '架构11-06' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第6题', 6 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构11-06' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构11-07', 'UML 的三种构造块是什么？结构事物、行为事物、分组事物和注释事物各举例子。', '事物、关系和图。结构事物如类、接口、用例、构件；行为事物如交互、活动和状态机；分组事物如包；注释事物用于约束或解释其他元素。', '', 0, '面向对象技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构11-07' AND q.is_deleted = 0);
UPDATE question SET intro = 'UML 的三种构造块是什么？结构事物、行为事物、分组事物和注释事物各举例子。', answer = '事物、关系和图。结构事物如类、接口、用例、构件；行为事物如交互、活动和状态机；分组事物如包；注释事物用于约束或解释其他元素。', question_type = 0,
       knowledge_point = '面向对象技术', exam_subject = '系统架构设计师'
WHERE name = '架构11-07' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第7题', 7 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构11-07' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构11-08', '依赖、关联、聚合、组合、泛化和实现有何区别？组合为什么比聚合更强？', '依赖表示一个事物的变化会影响另一个事物。关联描述对象之间的结构连接。聚合和组合都是整体与部分，但组合的部分不能脱离整体独立存在，关系更强。泛化是一般与特殊。实现是一个类元兑现另一个类元规定的契约。', '', 0, '面向对象技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构11-08' AND q.is_deleted = 0);
UPDATE question SET intro = '依赖、关联、聚合、组合、泛化和实现有何区别？组合为什么比聚合更强？', answer = '依赖表示一个事物的变化会影响另一个事物。关联描述对象之间的结构连接。聚合和组合都是整体与部分，但组合的部分不能脱离整体独立存在，关系更强。泛化是一般与特殊。实现是一个类元兑现另一个类元规定的契约。', question_type = 0,
       knowledge_point = '面向对象技术', exam_subject = '系统架构设计师'
WHERE name = '架构11-08' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第8题', 8 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构11-08' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构11-09', '类图、对象图、用例图、顺序图、通信图、状态图和活动图分别描述什么？', '类图描述静态结构；对象图是某一时刻的对象快照；用例图描述参与者与系统功能的交互；顺序图按时间顺序描述对象交互；通信图强调对象之间的组织关系；状态图描述对象状态变迁；活动图描述活动流程，并可表示并发。', '', 0, '面向对象技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构11-09' AND q.is_deleted = 0);
UPDATE question SET intro = '类图、对象图、用例图、顺序图、通信图、状态图和活动图分别描述什么？', answer = '类图描述静态结构；对象图是某一时刻的对象快照；用例图描述参与者与系统功能的交互；顺序图按时间顺序描述对象交互；通信图强调对象之间的组织关系；状态图描述对象状态变迁；活动图描述活动流程，并可表示并发。', question_type = 0,
       knowledge_point = '面向对象技术', exam_subject = '系统架构设计师'
WHERE name = '架构11-09' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第9题', 9 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构11-09' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构11-10', '用例之间的包含、扩展和泛化有何不同？', '包含表示一个用例必然复用另一个用例的行为。扩展表示在特定条件下插入额外行为。泛化表示特殊用例继承一般用例。', '', 0, '面向对象技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构11-10' AND q.is_deleted = 0);
UPDATE question SET intro = '用例之间的包含、扩展和泛化有何不同？', answer = '包含表示一个用例必然复用另一个用例的行为。扩展表示在特定条件下插入额外行为。泛化表示特殊用例继承一般用例。', question_type = 0,
       knowledge_point = '面向对象技术', exam_subject = '系统架构设计师'
WHERE name = '架构11-10' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第10题', 10 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构11-10' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构11-11', '4+1 视图分别是什么？进程视图和用例视图各描述什么？', '逻辑视图、进程视图、实现视图、部署视图和用例视图。进程视图是逻辑视图的一次执行实例，描述并发与同步；用例视图是最基本的需求分析模型。', '', 0, '面向对象技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构11-11' AND q.is_deleted = 0);
UPDATE question SET intro = '4+1 视图分别是什么？进程视图和用例视图各描述什么？', answer = '逻辑视图、进程视图、实现视图、部署视图和用例视图。进程视图是逻辑视图的一次执行实例，描述并发与同步；用例视图是最基本的需求分析模型。', question_type = 0,
       knowledge_point = '面向对象技术', exam_subject = '系统架构设计师'
WHERE name = '架构11-11' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第11题', 11 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构11-11' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构11-12', '架构模式、设计模式和惯用法分别处在什么层次？设计模式的四个基本要素是什么？', '架构模式是系统级的高层设计决策；设计模式描述反复出现的问题和可复用方案；惯用法是特定编程语言中的低层模式。四个要素是模式名称、问题、解决方案和效果。', '', 0, '面向对象技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构11-12' AND q.is_deleted = 0);
UPDATE question SET intro = '架构模式、设计模式和惯用法分别处在什么层次？设计模式的四个基本要素是什么？', answer = '架构模式是系统级的高层设计决策；设计模式描述反复出现的问题和可复用方案；惯用法是特定编程语言中的低层模式。四个要素是模式名称、问题、解决方案和效果。', question_type = 0,
       knowledge_point = '面向对象技术', exam_subject = '系统架构设计师'
WHERE name = '架构11-12' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第12题', 12 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构11-12' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构11-13', '创建型、结构型和行为型模式各解决什么问题？请各举两个课件中的例子。', '创建型模式处理对象创建，例如抽象工厂和单例。结构型模式处理类和对象的组合，例如适配器和桥接。行为型模式处理对象之间的职责和交互，例如命令和观察者。', '', 0, '面向对象技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构11-13' AND q.is_deleted = 0);
UPDATE question SET intro = '创建型、结构型和行为型模式各解决什么问题？请各举两个课件中的例子。', answer = '创建型模式处理对象创建，例如抽象工厂和单例。结构型模式处理类和对象的组合，例如适配器和桥接。行为型模式处理对象之间的职责和交互，例如命令和观察者。', question_type = 0,
       knowledge_point = '面向对象技术', exam_subject = '系统架构设计师'
WHERE name = '架构11-13' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第13题', 13 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构11-13' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '对象通常由哪三部分组成？', '对象名、属性和方法。', '系统架构设计师', 1 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '对象通常由哪三部分组成？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '对象名、属性和方法。', exam_subject = '系统架构设计师', order_num = 1, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '对象通常由哪三部分组成？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '封装之后，外部怎样访问对象内部数据？', '只能通过对象对外提供的接口访问或修改。', '系统架构设计师', 2 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '封装之后，外部怎样访问对象内部数据？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '只能通过对象对外提供的接口访问或修改。', exam_subject = '系统架构设计师', order_num = 2, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '封装之后，外部怎样访问对象内部数据？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '覆盖和重载有何不同？', '覆盖发生在子类重定义父类同名同参方法；重载是同一类中同名但参数不同的方法。', '系统架构设计师', 3 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '覆盖和重载有何不同？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '覆盖发生在子类重定义父类同名同参方法；重载是同一类中同名但参数不同的方法。', exam_subject = '系统架构设计师', order_num = 3, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '覆盖和重载有何不同？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '动态绑定在什么时候完成？', '在运行时，等到调用真正发生时才把调用和具体代码结合起来。', '系统架构设计师', 4 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '动态绑定在什么时候完成？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '在运行时，等到调用真正发生时才把调用和具体代码结合起来。', exam_subject = '系统架构设计师', order_num = 4, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '动态绑定在什么时候完成？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '依赖倒置原则要求什么？', '高层和低层都应依赖抽象，不应让抽象依赖细节。', '系统架构设计师', 5 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '依赖倒置原则要求什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '高层和低层都应依赖抽象，不应让抽象依赖细节。', exam_subject = '系统架构设计师', order_num = 5, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '依赖倒置原则要求什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '面向对象测试里，类层测试相当于什么？', '测试同一个类中方法和属性的相互作用，可看作面向对象中的模块测试。', '系统架构设计师', 6 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '面向对象测试里，类层测试相当于什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '测试同一个类中方法和属性的相互作用，可看作面向对象中的模块测试。', exam_subject = '系统架构设计师', order_num = 6, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '面向对象测试里，类层测试相当于什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '组合和聚合有什么区别？', '二者都是整体与部分，但组合关系更强，部分通常不能脱离整体独立存在。', '系统架构设计师', 7 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '组合和聚合有什么区别？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '二者都是整体与部分，但组合关系更强，部分通常不能脱离整体独立存在。', exam_subject = '系统架构设计师', order_num = 7, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '组合和聚合有什么区别？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '顺序图强调什么？', '对象之间按时间顺序发生的交互。', '系统架构设计师', 8 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '顺序图强调什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '对象之间按时间顺序发生的交互。', exam_subject = '系统架构设计师', order_num = 8, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '顺序图强调什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '活动图里的并发分岔表示什么？', '分岔后的多个分支可以同时执行。', '系统架构设计师', 9 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '活动图里的并发分岔表示什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '分岔后的多个分支可以同时执行。', exam_subject = '系统架构设计师', order_num = 9, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '活动图里的并发分岔表示什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '4+1 视图中，哪个视图是最基本的需求分析模型？', '用例视图。', '系统架构设计师', 10 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '4+1 视图中，哪个视图是最基本的需求分析模型？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '用例视图。', exam_subject = '系统架构设计师', order_num = 10, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '4+1 视图中，哪个视图是最基本的需求分析模型？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '设计模式的四个基本要素是什么？', '模式名称、问题、解决方案、效果。', '系统架构设计师', 11 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '设计模式的四个基本要素是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '模式名称、问题、解决方案、效果。', exam_subject = '系统架构设计师', order_num = 11, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '设计模式的四个基本要素是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '桥接模式要分离什么？', '把抽象部分和实现部分分开，使它们可以独立变化。', '系统架构设计师', 12 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '桥接模式要分离什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '把抽象部分和实现部分分开，使它们可以独立变化。', exam_subject = '系统架构设计师', order_num = 12, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '桥接模式要分离什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '观察者模式描述什么关系？', '一个对象状态改变时，依赖它的多个对象都会得到通知并更新。', '系统架构设计师', 13 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '观察者模式描述什么关系？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '一个对象状态改变时，依赖它的多个对象都会得到通知并更新。', exam_subject = '系统架构设计师', order_num = 13, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '观察者模式描述什么关系？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '单例模式保证什么？', '一个类只有一个实例，并提供全局访问点。', '系统架构设计师', 14 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '单例模式保证什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '一个类只有一个实例，并提供全局访问点。', exam_subject = '系统架构设计师', order_num = 14, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '单例模式保证什么？' AND is_deleted = 0;

-- 12 项目管理
UPDATE learn_card SET title = '项目管理', summary = '项目管理', content = '## 第 1 页

项目管理历年真题考情：本章节近几年都没怎么考到，以后也应该不第二版更新：第二版教材里对应第57节，但是描述很少，也只有进度、配置、质量、风险四个管理，每个管理都只介绍了基本定义，像老早会考到的范围、需求都给删了，也没有配置风险具体内容，更没有进度关键路径计算那些了，而且真题也没考了，所以本章节做了大量删减，剩下的大家看看就可以，不用在意。进度管理软件配置管理质量管理风险管理2进度管理令进度管理就是采用科学的方法，确定进度目标，编制进度计划和资源供应计划，进行进度控制，在与质量、成本目标协调的基础上，实现工期目标。0具体来说，包括以下过程（1）活动定义：确定完成项目各项可交付成果而需要开展的具体活动（2）活动排序：识别和记录各项活动之间的先后关系和逻辑关系。（3）活动资源估算：估算完成各项活动所需要的资源类型和效益（4）活动历时估算：估算完成各项活动所需要的具体时间（5）进度计划编制：分析活动顺序、活动持续时间、资源要求和进度制约因素，制订项目进度计划。（6）进度控制：根据进度计划开展项目活动，如果发现偏差，则分析原因或进行调整

## 第 2 页

进度管理令进度安排的常用图形描述方法有Gantt图（甘特图）禾项目计划评审技术(ProgramEvaluation&ReviewTechnique，PERT)图时间任务任务1任务2任务3图例1月2月2m8年3月4月5月6月7月8月9月一己完成的任务一未完成的任务今天旦52110月11月12月4訂T2进度管理令关键路径法35423360关键路径：是项目的最短工期，但却是从开始到结束时间最长的路径。进度网络图中可能有多条关键路径，因为活动会变化，因此关键路径也在不断变化中。关键活动：关键路径上的活动，最早开始时间：最晚开始时间。通常，每个节点的活动会有如下几个时间：最早开始时间(ES)某项活动能够开始的最早时间。（2）最早结束时间(EF)某项活动能够完成的最早时间。EF=ES+工期（3）最迟结束时间(LF)为了使项目按时完成，某项活动必须完成的最迟时（4）最迟开始时间(LS)。为了使项目按时完成，某项活动必须开始的最迟时间。LS=LF-工期

## 第 3 页

22进度管理0这几个时间通常作为每个节点的组成部分，如图所示：顺推：最早开始ES：所有前置活动最早完成EF的最大值；最早完成EF：最早开始ES+持续时间。逆推：最晚完成LF：所有后续活动最晚开始LS的最小值；最晚开始LS：最晚完成LF一持续事件。下面教材原图有误，视频里有详细勘误。18503053030巧巧52閌00最早开始时间最迟开始时间20222227 | 805202022巧5202的2閌2D02003502352353030 | 700工期活动名称总浮动时间最早完成时间吊迟完成时间进度管理0总浮动时间：在不延误项目完工时间且不违反进度制约因素的前提下，活动可以从最早开始时间推迟或拖延的时间量，就是该活动的进度灵活性。正常情况下，关键活动的总浮动时间为零。0总浮动时间：最迟开始LS·最早开始ES或最迟完成LF．最早完成EF或关键路径非关键路径时长。令自由浮动时间：是指在不延误任何紧后活动的最早开始时间且不违反进度制约因素的前提下，活动可以从最早开始时间推迟或拖延的时间量令自由浮动时间：紧后活动最早开始时间的最小值．本活动的最早完成时间

## 第 4 页

下图中（单位周）显示的项目历时总时长是0周。在项目实施过程中，活动d-i比计划延期了2周，活动a一c实际工期是6周，活动f一h比计划提前了1周，此时该项目的历时总时长为（）周。考试真题C.16C16A.14A.14 〖 答案 〗 CCB.18B18D.13D.17 〖 解析 〗 关键路径是最长的一条路径。题干的图示并不复杂，所以直接可以数出来，发现路径adfhjk是最长的，所以他是关键路径，总时长用路径的活动周期相加即可，等于16。题干所说的实施过程，影响了3条路径，分别是acik，adik和原来的关键路径adfhjk。按照其调整，三条路径的时长分别是：acik=15，adik=16，adfhjk=15，故项目历时总时长还是16周。考试真题某项目包含A、B、c、D、E、F、G七个活动，各活动的历时估算和逻辑关系如下表所示，则活动c的总浮动时间是（）天，项目工期是（）天。B、1A、14B、15C、16D、17 〖 答案 〗 DD紧前活活2456463 〖 解析 〗 建议选择题的这种表格题，逻辑关系清晰的，可以直接根据表格列举出各路径长度，找出最长的。逻辑关系不清晰的，根据表格画出网络图，ACEG=2+5+4+3=14；ADFG=2+6+6+3=17活动C的总浮动=17—C历时然后再找。ABEG=2+4+4十3=13；活动所在路径的最长路径14=3。

## 第 5 页

44软件配置管理0配置管理是为了系统地控制配置变更，在系统的整个生命周期中维持配置的完整性和可跟踪性，而标识系统在不同时间点上配置的学科。0在GB/T11457一2006中将“配置管理”正式定义为：“应用技术的和管理的指导和监控方法以标识和说明配置项的功能和物理特征，控制这些特征的变更，记录和报告变更处理和实现状态并验证与规定的需求的遵循性。令配置管理包括6个主要活动：制订配置管理计划、配置标识、配置控制、配置状态报告、配置审计、发布管理和交付。软件配置管理令配置项：GB/T11457一2006对配置项的定义为：为配置管理设计的硬件、软件或二者的集合，在配置管理过程中作为一个单个实体来对待”令以下内容都可以作为配置项进行管理：外部交付的软件产品和数据、指定的内部软件工作产品和数据指定的用于创建或支持软件产品的支持工具、供方/供应商提供的软件和客户提供的设备/软件。0典型配置项包括项目计划书、需求文档、设计文档、源代码、可执行代码、测试用例、运行软件所需的各种数据，它们经评审和检查通过后进入配置管理。0每个配置项的主要属性有：名称、标识符、文件状态、版本、作者、日期等。0配置项可以分为基线配置项和非基线配置项两类，例如，基线配置项可能包括所有的设计文档和源程序等；非基线配置项可能包括项目的各类计划报告等。0所有配置项的操作权限应由CMO（配置管理员）严格管理，基本原则是：基线配置项向开发人员开放读取的权限，非基线配置项向PM、CCB及相关人员开放

## 第 6 页

44软件配置管理0配置项的状态可分为“草稿 " “正式 " 和“修改 " 三种。配置项刚建立时，其状态为配置项通过评审后，其状态变为“正式 " 。此后若更改配置项，则其状态“草稿 " 变为“修改 " 。当配置项修改完毕并重新通过评审时，其状态又变为“正式 " 。如图所示0改草幅匍社审0吏制正这修改次通过评审软件配置管理0配置项版本号（1）处于“草稿 " 状态的配置项的版本号格式为0．YZ，YZ的数字范围为01一99。随着草稿的修正，YZ的取值应递增。YZ的初值和增幅由用户自己把握（2）处于 " 正式 " 状态的配置项的版本号格式为x．Y，x为主版本号，取值范围为1一9。Y为次版本号，取值范围为0一9。配置项第一次成为“正式”文件时，版本号为1．0。如果配置项升级幅度比较小，可以将变动部分制作成配置项的附件，附件版本依次为1．0，当附件的变动积累到一定程度时，配置项的Y值可适量增加，Y值增加一定程度时，1．1．．x值将适量增加。当配置项升级幅度比较大时，才允许直接增大 × 值。（3）处于“修改 " 状态的配置项的版本号格式为 × ．YZ。配置项正在修改时，一般只增大z值 × ．Y值保持不变。当配置项修改完毕，状态成为“正式 " 时，将z值设置为0，增加 × ．Y值。参见上述规则（2）。令配置项版本管理：在项目开发过程中，绝大部分的配置项都要经过多次的修改才能最终确定下来。对配置项的任何修改都将产生新的版本。由于我们不能保证新版本一定比旧版本“好 " ，所以不能抛弃旧版本。版本管理的目的是按照一定的规则保存配置项的所有版本避免发生版本丢失或混淆等现象，并且可以快速准确地查找到配置项的任何版本

## 第 7 页

56质量管理0质量是软件产品特性的综合表丁软件产品满足明确（基本需求）或隐含（期望需求）要求的能力。质量管理是指确定质量方针、目标和职责，并通过质量体系中的质量计划、质量控制、质量保证和质量改进来使其实现的所有管理职能的全部活动；令主要包括以下过程．（1）质量规划：识别项目及其产品的质量要求和标准，并书面描述项目将如何达到这些要求和标准的过程。（2）质量保证：一般是每隔一定时间（例如，每个阶段末）进行的，主要通过统的质量审计（软件评审）和过程分析来保证项目的质量。（3）质量控制：实时监控项目的具体结果，以判断它们是否符合相关质量标准制订有效方案，以消除产生质量问题的原因。风险管理0风险管理就是要对项目风险进行认真的分析和科学的管理，这样，是能鸲避开不利条件、少受损失、取得预期的结果并实现项目目标的，能够争取避免风险的发生或尽量减小风险发生后的影响。但是，完全避开或消除风险，或者只享受权益而不承担风险是不可能的0风险管理计划编制：如何安排与实施项目的风险管理，制定下列各步的计划。令风险识别：识别出项目中已知和可预测的风险，确定风险的来源、产生的条件、描述风险的特征以及哪些项目可以产生风险，形成一个风险列表。0风险定性分析对已经识别的风险进行排序，确定风险可能性与影响、确定风险优先级、确定风险类型。令风险定量分析：进一步了解风险发生的可能性具体由多大，后果具体由多严重。包括灵敏度分析、期望货币价值分析、决策树分析、蒙特卡罗模拟。0风险应对计划编制：对每一个识别出来的风险来分别制定应对措施，这些措施组成的文档称为风险应对计划。包括消极风险（避免策略、转移策略、减轻策略）；积极风险（开拓、分享、强大）。0风险监控：监控风险计划的执行，检测残余风险，识别新的风险，保证风险计划的执行，并评价这些计划对减少风险的有效性。

## 第 8 页

6风险管理0在信息系统项目中，从宏观上来看，风险可以分为项目风险、技术风险和商业风险0项目风险疋扌潜在的预算、进度、个人（包括人员和组织）、资源、用户和需求方面的问题，以及它们对项目的影响。项目复杂性、规模和结构的不确定性也构成项目的（估算）风险因素。项目风险威胁到项目计划，一旦项目风险成为现实，可能会拖延项目进度，增加项目的成本。0技术风险是指潜在的设计、实现、接口、测试和维护方面的问题。此外，规格说明的多义性、技术上的不确定性、技术陈旧、最新技术（不成熟）也是风险因素。技术风险威胁到待开发系统的质量和预定的交付时间。如果技术风险成为现实，开发工作可能会变得很困难或根本不可能。0商业风险威胁到待开发系统的生存能力，主要有以下5种不同的商业风险：（1）市场风险。开发的系统虽然很优秀但不是市场真正所想要的。（2）策略风险。开发的系统不再符合企业的信息系统战略。（3）销售风险。开发了销售部门不清楚如何推销的系统。（4）管理风险。由于重点转移或人员变动而失去上级管理部门的支持。（5）预算风险。开发过程没有得到预算或人员的保证。',
       category = '系统架构设计师', plan_date = @today + INTERVAL 12 DAY, status = 1, article_id = NULL
WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '架构学习卡片 12' OR title = '项目管理' OR plan_date = @today + INTERVAL 12 DAY);
INSERT INTO learn_card (bootcamp_id, title, summary, content, category, plan_date, est_minutes, status, order_num)
SELECT @archBc, '项目管理', '项目管理', '## 第 1 页

项目管理历年真题考情：本章节近几年都没怎么考到，以后也应该不第二版更新：第二版教材里对应第57节，但是描述很少，也只有进度、配置、质量、风险四个管理，每个管理都只介绍了基本定义，像老早会考到的范围、需求都给删了，也没有配置风险具体内容，更没有进度关键路径计算那些了，而且真题也没考了，所以本章节做了大量删减，剩下的大家看看就可以，不用在意。进度管理软件配置管理质量管理风险管理2进度管理令进度管理就是采用科学的方法，确定进度目标，编制进度计划和资源供应计划，进行进度控制，在与质量、成本目标协调的基础上，实现工期目标。0具体来说，包括以下过程（1）活动定义：确定完成项目各项可交付成果而需要开展的具体活动（2）活动排序：识别和记录各项活动之间的先后关系和逻辑关系。（3）活动资源估算：估算完成各项活动所需要的资源类型和效益（4）活动历时估算：估算完成各项活动所需要的具体时间（5）进度计划编制：分析活动顺序、活动持续时间、资源要求和进度制约因素，制订项目进度计划。（6）进度控制：根据进度计划开展项目活动，如果发现偏差，则分析原因或进行调整

## 第 2 页

进度管理令进度安排的常用图形描述方法有Gantt图（甘特图）禾项目计划评审技术(ProgramEvaluation&ReviewTechnique，PERT)图时间任务任务1任务2任务3图例1月2月2m8年3月4月5月6月7月8月9月一己完成的任务一未完成的任务今天旦52110月11月12月4訂T2进度管理令关键路径法35423360关键路径：是项目的最短工期，但却是从开始到结束时间最长的路径。进度网络图中可能有多条关键路径，因为活动会变化，因此关键路径也在不断变化中。关键活动：关键路径上的活动，最早开始时间：最晚开始时间。通常，每个节点的活动会有如下几个时间：最早开始时间(ES)某项活动能够开始的最早时间。（2）最早结束时间(EF)某项活动能够完成的最早时间。EF=ES+工期（3）最迟结束时间(LF)为了使项目按时完成，某项活动必须完成的最迟时（4）最迟开始时间(LS)。为了使项目按时完成，某项活动必须开始的最迟时间。LS=LF-工期

## 第 3 页

22进度管理0这几个时间通常作为每个节点的组成部分，如图所示：顺推：最早开始ES：所有前置活动最早完成EF的最大值；最早完成EF：最早开始ES+持续时间。逆推：最晚完成LF：所有后续活动最晚开始LS的最小值；最晚开始LS：最晚完成LF一持续事件。下面教材原图有误，视频里有详细勘误。18503053030巧巧52閌00最早开始时间最迟开始时间20222227 | 805202022巧5202的2閌2D02003502352353030 | 700工期活动名称总浮动时间最早完成时间吊迟完成时间进度管理0总浮动时间：在不延误项目完工时间且不违反进度制约因素的前提下，活动可以从最早开始时间推迟或拖延的时间量，就是该活动的进度灵活性。正常情况下，关键活动的总浮动时间为零。0总浮动时间：最迟开始LS·最早开始ES或最迟完成LF．最早完成EF或关键路径非关键路径时长。令自由浮动时间：是指在不延误任何紧后活动的最早开始时间且不违反进度制约因素的前提下，活动可以从最早开始时间推迟或拖延的时间量令自由浮动时间：紧后活动最早开始时间的最小值．本活动的最早完成时间

## 第 4 页

下图中（单位周）显示的项目历时总时长是0周。在项目实施过程中，活动d-i比计划延期了2周，活动a一c实际工期是6周，活动f一h比计划提前了1周，此时该项目的历时总时长为（）周。考试真题C.16C16A.14A.14 〖 答案 〗 CCB.18B18D.13D.17 〖 解析 〗 关键路径是最长的一条路径。题干的图示并不复杂，所以直接可以数出来，发现路径adfhjk是最长的，所以他是关键路径，总时长用路径的活动周期相加即可，等于16。题干所说的实施过程，影响了3条路径，分别是acik，adik和原来的关键路径adfhjk。按照其调整，三条路径的时长分别是：acik=15，adik=16，adfhjk=15，故项目历时总时长还是16周。考试真题某项目包含A、B、c、D、E、F、G七个活动，各活动的历时估算和逻辑关系如下表所示，则活动c的总浮动时间是（）天，项目工期是（）天。B、1A、14B、15C、16D、17 〖 答案 〗 DD紧前活活2456463 〖 解析 〗 建议选择题的这种表格题，逻辑关系清晰的，可以直接根据表格列举出各路径长度，找出最长的。逻辑关系不清晰的，根据表格画出网络图，ACEG=2+5+4+3=14；ADFG=2+6+6+3=17活动C的总浮动=17—C历时然后再找。ABEG=2+4+4十3=13；活动所在路径的最长路径14=3。

## 第 5 页

44软件配置管理0配置管理是为了系统地控制配置变更，在系统的整个生命周期中维持配置的完整性和可跟踪性，而标识系统在不同时间点上配置的学科。0在GB/T11457一2006中将“配置管理”正式定义为：“应用技术的和管理的指导和监控方法以标识和说明配置项的功能和物理特征，控制这些特征的变更，记录和报告变更处理和实现状态并验证与规定的需求的遵循性。令配置管理包括6个主要活动：制订配置管理计划、配置标识、配置控制、配置状态报告、配置审计、发布管理和交付。软件配置管理令配置项：GB/T11457一2006对配置项的定义为：为配置管理设计的硬件、软件或二者的集合，在配置管理过程中作为一个单个实体来对待”令以下内容都可以作为配置项进行管理：外部交付的软件产品和数据、指定的内部软件工作产品和数据指定的用于创建或支持软件产品的支持工具、供方/供应商提供的软件和客户提供的设备/软件。0典型配置项包括项目计划书、需求文档、设计文档、源代码、可执行代码、测试用例、运行软件所需的各种数据，它们经评审和检查通过后进入配置管理。0每个配置项的主要属性有：名称、标识符、文件状态、版本、作者、日期等。0配置项可以分为基线配置项和非基线配置项两类，例如，基线配置项可能包括所有的设计文档和源程序等；非基线配置项可能包括项目的各类计划报告等。0所有配置项的操作权限应由CMO（配置管理员）严格管理，基本原则是：基线配置项向开发人员开放读取的权限，非基线配置项向PM、CCB及相关人员开放

## 第 6 页

44软件配置管理0配置项的状态可分为“草稿 " “正式 " 和“修改 " 三种。配置项刚建立时，其状态为配置项通过评审后，其状态变为“正式 " 。此后若更改配置项，则其状态“草稿 " 变为“修改 " 。当配置项修改完毕并重新通过评审时，其状态又变为“正式 " 。如图所示0改草幅匍社审0吏制正这修改次通过评审软件配置管理0配置项版本号（1）处于“草稿 " 状态的配置项的版本号格式为0．YZ，YZ的数字范围为01一99。随着草稿的修正，YZ的取值应递增。YZ的初值和增幅由用户自己把握（2）处于 " 正式 " 状态的配置项的版本号格式为x．Y，x为主版本号，取值范围为1一9。Y为次版本号，取值范围为0一9。配置项第一次成为“正式”文件时，版本号为1．0。如果配置项升级幅度比较小，可以将变动部分制作成配置项的附件，附件版本依次为1．0，当附件的变动积累到一定程度时，配置项的Y值可适量增加，Y值增加一定程度时，1．1．．x值将适量增加。当配置项升级幅度比较大时，才允许直接增大 × 值。（3）处于“修改 " 状态的配置项的版本号格式为 × ．YZ。配置项正在修改时，一般只增大z值 × ．Y值保持不变。当配置项修改完毕，状态成为“正式 " 时，将z值设置为0，增加 × ．Y值。参见上述规则（2）。令配置项版本管理：在项目开发过程中，绝大部分的配置项都要经过多次的修改才能最终确定下来。对配置项的任何修改都将产生新的版本。由于我们不能保证新版本一定比旧版本“好 " ，所以不能抛弃旧版本。版本管理的目的是按照一定的规则保存配置项的所有版本避免发生版本丢失或混淆等现象，并且可以快速准确地查找到配置项的任何版本

## 第 7 页

56质量管理0质量是软件产品特性的综合表丁软件产品满足明确（基本需求）或隐含（期望需求）要求的能力。质量管理是指确定质量方针、目标和职责，并通过质量体系中的质量计划、质量控制、质量保证和质量改进来使其实现的所有管理职能的全部活动；令主要包括以下过程．（1）质量规划：识别项目及其产品的质量要求和标准，并书面描述项目将如何达到这些要求和标准的过程。（2）质量保证：一般是每隔一定时间（例如，每个阶段末）进行的，主要通过统的质量审计（软件评审）和过程分析来保证项目的质量。（3）质量控制：实时监控项目的具体结果，以判断它们是否符合相关质量标准制订有效方案，以消除产生质量问题的原因。风险管理0风险管理就是要对项目风险进行认真的分析和科学的管理，这样，是能鸲避开不利条件、少受损失、取得预期的结果并实现项目目标的，能够争取避免风险的发生或尽量减小风险发生后的影响。但是，完全避开或消除风险，或者只享受权益而不承担风险是不可能的0风险管理计划编制：如何安排与实施项目的风险管理，制定下列各步的计划。令风险识别：识别出项目中已知和可预测的风险，确定风险的来源、产生的条件、描述风险的特征以及哪些项目可以产生风险，形成一个风险列表。0风险定性分析对已经识别的风险进行排序，确定风险可能性与影响、确定风险优先级、确定风险类型。令风险定量分析：进一步了解风险发生的可能性具体由多大，后果具体由多严重。包括灵敏度分析、期望货币价值分析、决策树分析、蒙特卡罗模拟。0风险应对计划编制：对每一个识别出来的风险来分别制定应对措施，这些措施组成的文档称为风险应对计划。包括消极风险（避免策略、转移策略、减轻策略）；积极风险（开拓、分享、强大）。0风险监控：监控风险计划的执行，检测残余风险，识别新的风险，保证风险计划的执行，并评价这些计划对减少风险的有效性。

## 第 8 页

6风险管理0在信息系统项目中，从宏观上来看，风险可以分为项目风险、技术风险和商业风险0项目风险疋扌潜在的预算、进度、个人（包括人员和组织）、资源、用户和需求方面的问题，以及它们对项目的影响。项目复杂性、规模和结构的不确定性也构成项目的（估算）风险因素。项目风险威胁到项目计划，一旦项目风险成为现实，可能会拖延项目进度，增加项目的成本。0技术风险是指潜在的设计、实现、接口、测试和维护方面的问题。此外，规格说明的多义性、技术上的不确定性、技术陈旧、最新技术（不成熟）也是风险因素。技术风险威胁到待开发系统的质量和预定的交付时间。如果技术风险成为现实，开发工作可能会变得很困难或根本不可能。0商业风险威胁到待开发系统的生存能力，主要有以下5种不同的商业风险：（1）市场风险。开发的系统虽然很优秀但不是市场真正所想要的。（2）策略风险。开发的系统不再符合企业的信息系统战略。（3）销售风险。开发了销售部门不清楚如何推销的系统。（4）管理风险。由于重点转移或人员变动而失去上级管理部门的支持。（5）预算风险。开发过程没有得到预算或人员的保证。', '系统架构设计师', @today + INTERVAL 12 DAY, 20, 1, 13
FROM DUAL WHERE @archBc IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM learn_card c WHERE c.bootcamp_id = @archBc AND c.is_deleted = 0
      AND (c.title = '项目管理' OR c.plan_date = @today + INTERVAL 12 DAY)
  );
SET @archDay = (SELECT id FROM learn_card WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '项目管理' OR plan_date = @today + INTERVAL 12 DAY) LIMIT 1);
INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status)
SELECT c.id, '系统架构设计师·项目管理', 1, 12, 12, 1 FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM paper p WHERE p.name = '系统架构设计师·项目管理' AND p.is_deleted = 0);
SET @archPaper = (SELECT id FROM paper WHERE name = '系统架构设计师·项目管理' AND is_deleted = 0 LIMIT 1);
UPDATE paper SET question_total = 12, status = 1, paper_cate_id = (SELECT id FROM paper_cate WHERE name = '系统架构设计师' AND is_deleted = 0 LIMIT 1)
WHERE id = @archPaper;
UPDATE learn_card SET paper_id = @archPaper WHERE id = @archDay;
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构12-01', '进度管理包括哪六个过程？', '活动定义、活动排序、活动资源估算、活动历时估算、进度计划编制和进度控制。', '', 0, '项目管理', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构12-01' AND q.is_deleted = 0);
UPDATE question SET intro = '进度管理包括哪六个过程？', answer = '活动定义、活动排序、活动资源估算、活动历时估算、进度计划编制和进度控制。', question_type = 0,
       knowledge_point = '项目管理', exam_subject = '系统架构设计师'
WHERE name = '架构12-01' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第1题', 1 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构12-01' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构12-02', '甘特图和 PERT 图分别适合怎样描述进度？', '甘特图用横轴表示时间、纵轴表示任务，便于看各项任务的起止和完成情况。PERT 用网络图表示活动之间的逻辑关系和时间。', '', 0, '项目管理', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构12-02' AND q.is_deleted = 0);
UPDATE question SET intro = '甘特图和 PERT 图分别适合怎样描述进度？', answer = '甘特图用横轴表示时间、纵轴表示任务，便于看各项任务的起止和完成情况。PERT 用网络图表示活动之间的逻辑关系和时间。', question_type = 0,
       knowledge_point = '项目管理', exam_subject = '系统架构设计师'
WHERE name = '架构12-02' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第2题', 2 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构12-02' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构12-03', '关键路径为什么是项目的最短工期？关键活动有什么时间特征？', '关键路径是从开始到结束耗时最长的路径，它决定项目至少需要多长时间，所以也就是项目的最短工期。关键路径上的活动，最早开始时间等于最晚开始时间。', '', 0, '项目管理', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构12-03' AND q.is_deleted = 0);
UPDATE question SET intro = '关键路径为什么是项目的最短工期？关键活动有什么时间特征？', answer = '关键路径是从开始到结束耗时最长的路径，它决定项目至少需要多长时间，所以也就是项目的最短工期。关键路径上的活动，最早开始时间等于最晚开始时间。', question_type = 0,
       knowledge_point = '项目管理', exam_subject = '系统架构设计师'
WHERE name = '架构12-03' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第3题', 3 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构12-03' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构12-04', '最早开始、最早结束、最迟结束、最迟开始如何计算？', '最早开始取所有前置活动最早完成时间的最大值；最早结束等于最早开始加持续时间。最迟结束取所有后续活动最迟开始时间的最小值；最迟开始等于最迟结束减持续时间。', '', 0, '项目管理', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构12-04' AND q.is_deleted = 0);
UPDATE question SET intro = '最早开始、最早结束、最迟结束、最迟开始如何计算？', answer = '最早开始取所有前置活动最早完成时间的最大值；最早结束等于最早开始加持续时间。最迟结束取所有后续活动最迟开始时间的最小值；最迟开始等于最迟结束减持续时间。', question_type = 0,
       knowledge_point = '项目管理', exam_subject = '系统架构设计师'
WHERE name = '架构12-04' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第4题', 4 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构12-04' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构12-05', '总浮动时间和自由浮动时间有何不同？关键活动的总浮动时间通常是多少？', '总浮动时间是在不推迟项目完工的前提下，活动可以拖延的时间。自由浮动时间是在不影响任何紧后活动最早开始的前提下，活动可以拖延的时间。关键活动的总浮动时间通常为零。', '', 0, '项目管理', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构12-05' AND q.is_deleted = 0);
UPDATE question SET intro = '总浮动时间和自由浮动时间有何不同？关键活动的总浮动时间通常是多少？', answer = '总浮动时间是在不推迟项目完工的前提下，活动可以拖延的时间。自由浮动时间是在不影响任何紧后活动最早开始的前提下，活动可以拖延的时间。关键活动的总浮动时间通常为零。', question_type = 0,
       knowledge_point = '项目管理', exam_subject = '系统架构设计师'
WHERE name = '架构12-05' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第5题', 5 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构12-05' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构12-06', '若一条路径上的活动延期，项目工期一定会变长吗？应怎样重新判断？', '不一定。要重新计算各条路径的长度，项目工期取决于当时最长的那条路径。非关键路径延期后，如果仍不超过关键路径，总工期可以不变。', '', 0, '项目管理', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构12-06' AND q.is_deleted = 0);
UPDATE question SET intro = '若一条路径上的活动延期，项目工期一定会变长吗？应怎样重新判断？', answer = '不一定。要重新计算各条路径的长度，项目工期取决于当时最长的那条路径。非关键路径延期后，如果仍不超过关键路径，总工期可以不变。', question_type = 0,
       knowledge_point = '项目管理', exam_subject = '系统架构设计师'
WHERE name = '架构12-06' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第6题', 6 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构12-06' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构12-07', '配置管理的目的是什么？它包括哪六个主要活动？', '目的是在整个生命周期中控制配置变更，并保持配置的完整性和可跟踪性。活动包括制定配置管理计划、配置标识、配置控制、配置状态报告、配置审计，以及发布管理和交付。', '', 0, '项目管理', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构12-07' AND q.is_deleted = 0);
UPDATE question SET intro = '配置管理的目的是什么？它包括哪六个主要活动？', answer = '目的是在整个生命周期中控制配置变更，并保持配置的完整性和可跟踪性。活动包括制定配置管理计划、配置标识、配置控制、配置状态报告、配置审计，以及发布管理和交付。', question_type = 0,
       knowledge_point = '项目管理', exam_subject = '系统架构设计师'
WHERE name = '架构12-07' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第7题', 7 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构12-07' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构12-08', '哪些东西可以作为配置项？基线配置项和非基线配置项有何不同？', '交付产品、内部工作产品、支持工具、供应商软件和客户提供的设备软件等都可以作为配置项。基线配置项通常是已评审通过的设计和源程序等；非基线配置项可以是各类计划报告。基线配置项一般只向开发人员开放读取权限。', '', 0, '项目管理', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构12-08' AND q.is_deleted = 0);
UPDATE question SET intro = '哪些东西可以作为配置项？基线配置项和非基线配置项有何不同？', answer = '交付产品、内部工作产品、支持工具、供应商软件和客户提供的设备软件等都可以作为配置项。基线配置项通常是已评审通过的设计和源程序等；非基线配置项可以是各类计划报告。基线配置项一般只向开发人员开放读取权限。', question_type = 0,
       knowledge_point = '项目管理', exam_subject = '系统架构设计师'
WHERE name = '架构12-08' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第8题', 8 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构12-08' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构12-09', '配置项的草稿、正式、修改三种状态如何转换？草稿、正式、修改状态的版本号格式分别是什么？', '新建时是草稿；评审通过后变为正式；正式项被修改时变为修改；修改完成并再次评审通过后回到正式。草稿版本号是 0.YZ，正式是 X.Y，修改是 X.YZ。', '', 0, '项目管理', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构12-09' AND q.is_deleted = 0);
UPDATE question SET intro = '配置项的草稿、正式、修改三种状态如何转换？草稿、正式、修改状态的版本号格式分别是什么？', answer = '新建时是草稿；评审通过后变为正式；正式项被修改时变为修改；修改完成并再次评审通过后回到正式。草稿版本号是 0.YZ，正式是 X.Y，修改是 X.YZ。', question_type = 0,
       knowledge_point = '项目管理', exam_subject = '系统架构设计师'
WHERE name = '架构12-09' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第9题', 9 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构12-09' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构12-10', '质量规划、质量保证和质量控制分别做什么？', '质量规划识别质量要求和标准，并说明如何达到。质量保证通常按阶段做质量审计和过程分析。质量控制实时检查具体结果是否符合标准，并消除产生质量问题的原因。', '', 0, '项目管理', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构12-10' AND q.is_deleted = 0);
UPDATE question SET intro = '质量规划、质量保证和质量控制分别做什么？', answer = '质量规划识别质量要求和标准，并说明如何达到。质量保证通常按阶段做质量审计和过程分析。质量控制实时检查具体结果是否符合标准，并消除产生质量问题的原因。', question_type = 0,
       knowledge_point = '项目管理', exam_subject = '系统架构设计师'
WHERE name = '架构12-10' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第10题', 10 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构12-10' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构12-11', '风险管理包括哪些过程？风险定性分析和定量分析有何不同？', '风险管理计划编制、风险识别、定性分析、定量分析、应对计划编制和风险监控。定性分析给风险排序并确定优先级；定量分析进一步估计发生可能性和后果大小，可用灵敏度分析、期望货币价值、决策树和蒙特卡罗模拟。', '', 0, '项目管理', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构12-11' AND q.is_deleted = 0);
UPDATE question SET intro = '风险管理包括哪些过程？风险定性分析和定量分析有何不同？', answer = '风险管理计划编制、风险识别、定性分析、定量分析、应对计划编制和风险监控。定性分析给风险排序并确定优先级；定量分析进一步估计发生可能性和后果大小，可用灵敏度分析、期望货币价值、决策树和蒙特卡罗模拟。', question_type = 0,
       knowledge_point = '项目管理', exam_subject = '系统架构设计师'
WHERE name = '架构12-11' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第11题', 11 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构12-11' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构12-12', '项目风险、技术风险和商业风险分别威胁什么？五种商业风险是什么？', '项目风险威胁进度和成本；技术风险威胁系统质量和交付时间；商业风险威胁系统的生存能力。五种商业风险是市场风险、策略风险、销售风险、管理风险和预算风险。', '', 0, '项目管理', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构12-12' AND q.is_deleted = 0);
UPDATE question SET intro = '项目风险、技术风险和商业风险分别威胁什么？五种商业风险是什么？', answer = '项目风险威胁进度和成本；技术风险威胁系统质量和交付时间；商业风险威胁系统的生存能力。五种商业风险是市场风险、策略风险、销售风险、管理风险和预算风险。', question_type = 0,
       knowledge_point = '项目管理', exam_subject = '系统架构设计师'
WHERE name = '架构12-12' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第12题', 12 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构12-12' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '进度管理的六个过程是什么？', '活动定义、活动排序、资源估算、历时估算、进度计划编制、进度控制。', '系统架构设计师', 1 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '进度管理的六个过程是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '活动定义、活动排序、资源估算、历时估算、进度计划编制、进度控制。', exam_subject = '系统架构设计师', order_num = 1, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '进度管理的六个过程是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '关键路径为什么决定项目工期？', '它是从开始到结束耗时最长的路径，项目最早也只能在这条路径完成时结束。', '系统架构设计师', 2 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '关键路径为什么决定项目工期？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '它是从开始到结束耗时最长的路径，项目最早也只能在这条路径完成时结束。', exam_subject = '系统架构设计师', order_num = 2, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '关键路径为什么决定项目工期？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '最早结束时间怎样计算？', '最早开始时间加上该活动的持续时间。', '系统架构设计师', 3 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '最早结束时间怎样计算？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '最早开始时间加上该活动的持续时间。', exam_subject = '系统架构设计师', order_num = 3, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '最早结束时间怎样计算？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '总浮动时间和自由浮动时间有何不同？', '总浮动看会不会推迟整个项目完工；自由浮动看会不会推迟紧后活动的最早开始。', '系统架构设计师', 4 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '总浮动时间和自由浮动时间有何不同？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '总浮动看会不会推迟整个项目完工；自由浮动看会不会推迟紧后活动的最早开始。', exam_subject = '系统架构设计师', order_num = 4, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '总浮动时间和自由浮动时间有何不同？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '关键活动的总浮动时间通常是多少？', '零。', '系统架构设计师', 5 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '关键活动的总浮动时间通常是多少？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '零。', exam_subject = '系统架构设计师', order_num = 5, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '关键活动的总浮动时间通常是多少？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '非关键活动延期后，项目工期一定变长吗？', '不一定。要重新比较各条路径，看最长路径是否变长。', '系统架构设计师', 6 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '非关键活动延期后，项目工期一定变长吗？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '不一定。要重新比较各条路径，看最长路径是否变长。', exam_subject = '系统架构设计师', order_num = 6, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '非关键活动延期后，项目工期一定变长吗？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '配置管理的目的是什么？', '控制系统配置的变更，并在生命周期中保持配置的完整性和可跟踪性。', '系统架构设计师', 7 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '配置管理的目的是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '控制系统配置的变更，并在生命周期中保持配置的完整性和可跟踪性。', exam_subject = '系统架构设计师', order_num = 7, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '配置管理的目的是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '配置项从草稿到正式要经过什么？', '通过评审。之后若再修改，状态变为修改，改完并重新评审后再回到正式。', '系统架构设计师', 8 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '配置项从草稿到正式要经过什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '通过评审。之后若再修改，状态变为修改，改完并重新评审后再回到正式。', exam_subject = '系统架构设计师', order_num = 8, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '配置项从草稿到正式要经过什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '正式配置项第一次发布时的版本号是什么？', '1.0。', '系统架构设计师', 9 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '正式配置项第一次发布时的版本号是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '1.0。', exam_subject = '系统架构设计师', order_num = 9, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '正式配置项第一次发布时的版本号是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '质量保证和质量控制有何不同？', '质量保证按阶段做审计和过程分析；质量控制实时检查具体结果是否符合标准。', '系统架构设计师', 10 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '质量保证和质量控制有何不同？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '质量保证按阶段做审计和过程分析；质量控制实时检查具体结果是否符合标准。', exam_subject = '系统架构设计师', order_num = 10, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '质量保证和质量控制有何不同？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '风险定性分析和定量分析有何不同？', '定性分析给风险排序并确定优先级；定量分析进一步估计可能性和后果的大小。', '系统架构设计师', 11 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '风险定性分析和定量分析有何不同？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '定性分析给风险排序并确定优先级；定量分析进一步估计可能性和后果的大小。', exam_subject = '系统架构设计师', order_num = 11, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '风险定性分析和定量分析有何不同？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '五种商业风险是什么？', '市场风险、策略风险、销售风险、管理风险、预算风险。', '系统架构设计师', 12 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '五种商业风险是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '市场风险、策略风险、销售风险、管理风险、预算风险。', exam_subject = '系统架构设计师', order_num = 12, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '五种商业风险是什么？' AND is_deleted = 0;

-- 13 系统架构设计
UPDATE learn_card SET title = '系统架构设计', summary = '系统架构设计', content = '## 第 1 页

系统架构设计历年真题考情：本章节每年考察20分左右。第二版更新：第二版教材对应第7，8两章，是整个架构考试里最重要的章节，其内容不仅在选择题占大头，案例论文也是每年都考。本章节选择题，除了教材上有的架构基本概念、架构风格、DSSmABSD、质量属性和架构评估外，还涉及到了很多教材上没有的内容，如构件和连接件、中间件、构件开发等，这些内容在老版教材是有单独的章节，但是第二版教材已经都删除了，这里的话我们根据历年真题会做适当补充，大家遇到构件等真题不会也无需担心，趋势应该是慢慢不考了。软件架构概述软件架构风格软件架构复用DSSAABSD质量属性架构评估中间件技术1软件架构概述0从需求分析到软件设计之间的过渡过程称为软件架构。只要软件架构设计好了，整个软件就不会出现坍塌性的错误，即不会朋溃。0架构设计就是需求分配，将满足需求的职责分配到组件上0软件架构为软件系统提供了一个士构、行为和属性的高级抽象，由构件的描述、构件的相互作用（连接件）、指导构件集成的模式以及这些模式的约束成。0软件架构不仅指定了系统的组织结构和拓扑结构，并且显示了，、统需求和构件之间的对应关系提供了一些设计决策的基本原理。0解决好软件的复用、质量和维护问题，是研究软件架构的根本目的

## 第 2 页

1软件架构概述令软件架构设计包括提出架构模型，产生架构设计和进行设计评审等活动，是一个迭代的过程。架构设计主要关注软件组件的结构、属性和交互作用，并通过多种视图全面描述特定系统的架构0软件架构能够在设计变更相对容易的阶段，考虑系统结构的可选方案，便于技术人员与非技术人员就软件设计进行交互能够展现软件的结构、属性与内部交互关系0软件架构是项目干系人进行交流的手段，明确了对系统实现的约束条件，决定了开发和维护组织的组织结构，制约着系统的质量属性。0软件架构使推理和控制的更改更加简单，有助于循序渐进的原型设计，可以作为培训的基础。0软件架构是可传递和可复用的模型，通过研究软件架构可能预测软件的质量2·软件架构设计与生命周期1．需求分析阶段。需求分析和SA设计面临的是不同的对象：一个是问题空间力《疋解空间。从软件需求模型向SA模型的转换主要关注两个问题．如何根据需求模型构建SA模型。如何保证模型转换的可追踪性2，设计阶段。是SA研究关注的最早和最多的阶段，这一阶段的SA研究主要包括：SA模型的描述、SA模型的设计与分析方法，以及对SA设计经验的总结与复用等。有关SA模型描述的研究分为3个层次：SA的基本概念（构件和连接子）、体系结构描述语言ADL、SA模型的多视图表示。3，实现阶段。最初SA研究往往只关注较高层次的系统设计、描述和验证。为了有效实现SA设计向实现的转换，实现阶段的体系结构研究表现在以下几个方面。（1）研究基于SA的开发过程支持，如项目组织结构、配置管理等。（2）寻求从SA向实现过渡的途径，如将程序设计语言元素引入SA阶段、模型映射、构件组装、复用中间件平台等。（3）研究基于SA的测试技术4，构件组装阶段。在SA设计模型的指导下，可复用构件的组装可以在较高层次上实现系统，并能够提高系统实现的效率。在构件组装的过程中，SA设计模型起到了系统蓝图的作用。研究内容包括如下两个方面。

## 第 3 页

2·软件架构设计与生命周期（1）如何支持可复用构件的互联，即对SA设计模型中规约的连接子的实现提供支持。（2）在组装过程中，如何检测并消除体系结构失配问题在构件组装阶段的失配问题主要包括：由构件引起的失配、由连接子引起的失配、由于系统成分对全局体系结构的假设存在冲突弓丨起的失配等。5．部署阶段。SA对软件部署作用如下。（1）提供高层的体系结构视图来描述部署阶段的软硬件模型。（2）基于SA模型可以分析部署方案的质量属性，从而选择合理的部署方案。6，后开发阶段。是指软件部署安装之后的阶段。这一阶段的SA研究主要围绕维护、演化、复用等方面来进行。典型的研究方向包括动态软件体系结构、体系结构恢复与重建等。（1）动态软件体系结构。现实中的软亻牛具有动态性，体系结构会在运行时发生改变运行时变化包括两类：软件内部执行所导致的体系结构改变；软件系统夕卜部的请求对软件进行的重配置。包括两个部分的研究：体系结构设计阶段的支持、运行时刻基础设施的支持。体系结构恢复与重建。对于现有系统在开发时候没有考虑SA的情况，从这些系统中恢复或重购体系纟吉构。从已有的系统中获取体系纟吉构的重建方法分为4类，手工体系结构重建、工具支持的手工重建、通过查询语言来自动建立聚集、使用其他技术（如数据挖掘等）。3构件令构件是一个独立可交付的功能单元，外界通过接口访问思是供的服务令构件由一组通常需要同时部署的原子构件组成一个原子构件是一个模块和一组资源。原子构件是部署、版本控制和替换的基本单位。原子构件通常成组地部署，但是它也能够被单独部署。令构件和原子构件之间的区别在于，大多数原子构亻牛永远都不会被单独部署尽管它们可以被单独部署。相反，大多数原子构件都属于一个构件家族，一次部署往往涉及整个家族0一个模块是不带单独资源的原子构件令一个单独的包被编译成多个单独的类文件一一每个公共类都有一个。0模块是一组类和可能的非面向对象的结构体，比如过程或者函数。

## 第 4 页

33构件令构件的特性是：（1）独立部署单元（2）作为第三方的组装单元（3）没有（外部的）可见状态一个构件可以包含多个类元素，但是一个类元素只能属于一个构件将一个类拆分进行部署通常没什么意义。0对象的特性是：（1）一个实例单元，具有唯一的标志。（2）可能具有状态，此状态外部可见。（3）封装了自己的状态和行为构件令构件接口接口标准化是对接口中氵肖息的格式、模式和协议的标准化。它不是要丬妾口格式化为参数化操作的集合，而是关注输入输出的消息的标准化，它强调当机器在网络中互连时，标准的消息模式、格式、协议的重要性。0面向构件的编程(cop)关主于如何支持建立面向构件的解决方案 " 面向构件的编程需要下列基本的支持．一多态性（可替代陸）·一模块封装性（高层次信息的隐藏），一后期的绑定和装载（部署独立性），一安全陸（类型和模块安全性）。

## 第 5 页

31构件0构件技术就是利用某种编程手段，将一些人们所关心的，但又不便于让最终用户去直接操作的细节进行了封装，同时对各种业务逻辑规则进行了实现，用于处理用户的内部操作细节。目前，国际上常用的构件标准主要有三大流派：0EJB(EnterpriseJavaBean)规范由sun公司制定，有三种类型的EJB，分别是Bean(SessionBean)、实体Bean(EntityBean)*Q氵肖息马区动Bean(Message-drivenBean)应用中关踺的业务逻辑，创建基于构件的企业级应用程序EJB实现0COM、DCOM、COM+：COM是彳敖车欠么 \\ 司的。DCOM是COM的进一步扩展，具有位置独立性和语言无关性。coM+并不是coM的新版本，是coM的新发展或是更高层次的应用。0COBRA标准主要分为三个层次：对象请求代理、公共对象服务和公共设施最底层是对象请求代理oRB，规定了分布对象的定义（接口）和语言映射，实现对象间的通讯和互操作，是分布对象系统中的“软总线 " 在oRB之上定义了很多公共服务，可以提供诸如并发服务、名字服务、事务（交易）服务、安全服务等各种各样的服务；最上层的公共设施则定义了组件框架，提供可直接为业务对象使用的服务，规定业务对象有效协作所需的协定规则。软件架构风格0软件体系结构风格是描述某一特定应用领域中系统组织方式的惯用模式构风格定义一个系统家族，即一个架构定义、一个词汇表和一组约束。词汇表中包含一些构件和连接件类型，而这组约束指出系统是如何将这些构件和连接件组合起来的0架构风格反映了领域中众多系统所共有的结构和语义特性，并指导如何将各个模块和子系统有效地组纟只成一个完整的系统。对软件架构风格的研究和实践促进对设计的重用，一些经过实践证实的解决方案也可以可靠地用于解决新的问题。0架构设计的一个核心问题是能否达到架构级的软件复用0架构风格定义了用于描述系统的术语表和一组指导构建系统的规则。

## 第 6 页

11软件架构风格0数据流风格：面向数据流，按照一定的顺序从前向后执行程序，代表的风格有批处理序列、管道．过滤器令调用/返回风格．构件之间存在互相调用的关系，一般是显式的调用，代表的风格有主程序/子程序、面向对象、层次结构令独立构件风格：构件之间是互相独立的，不存在显式的调用关系，而是通过某个事件触发、异步的方式来执行，代表的风格有进程通信、事件驱动系统（隐式调用）0虚拟机风格，自定义了一套规则供使用者使用，使用者基于这个规则来开发构件，能够跨平台适配，代表的风格有解释器、基于规则的系统令仓库风格：以数据为中心，所有的操作都是围绕建立的数据中心进行的，代表的风格有数据库系统、超文本系统、黑板系统软件架构风格数据流风格令批处理序列：构件为一系列固定顺序的计算单元，构件之间只通过数据传递交互。每个处理步骤是一个独立的程序，每一步必须在其前一步结束后才能开始，数据必须是完整的，以整体的方式传递。0管道一过滤器：每个构件都有一组输入和输出，构件读取输入的数据流，经过内部处理，产生输出数据一个构件的输出作为后一个构件的输入，前后/丿山。数据流关联。过滤器就是构件，连接件就是管道。0早期编译器就是采用的这种架构，要一步一步处理的，均可考虑此架构风格。0二者区别在于批处理前后构件不一定有关联，并且是作为整体传递，即必须前一个执行完才能执行下一个。管道一过滤器是前一个输出作为后一个输入，前面执行到部分可以开始下一个的执行

## 第 7 页

11软件架构风格调用/返回风格0主程序/子程序：单线程控制，把问题划分为若干个处理步骤，构件即为主程序和子程序，子程序通常可合成为模块。过程调用作为交互机制，充当连接件的角色令面向对象：构件是对象，对象是抽象数据类型的实例。连接件即使对象间交互的方式对象是通过函数和过程的调用来交互的0层次结构：构件组成一个层次结构，连接件通过决定层间如何交互的协议来定义。每层为上一层提供服务，使用下一层的服务，只能见到与自己邻接的层。修改某一层，最多影响其相邻的两层通常只能影响上层0层次结构优点：1、支持基于可增加抽象层的设计，允许将一个复杂问题分解成一个增量步骤序列的实现2、不同的层次处于不同的抽象级别，越靠近底层，抽象级别越高3、由于每一层最多只影响两层，同时只要给相邻层提供相同的接口，允许每层用不同的方法实现，同样为软件复用提供了强大的支持0缺点．并不是每个系统都可以很容易的划分为分层的模式很难找到一个合适的、正确的层次抽象方法。软件架构风格独立构件风格0进程通信：构件是独立的进程，连接件是消息传递。构件通常是命名过程，消息传递的方式可以是点对点、异步或同步方式，以及远程过程（方法）调用等。令事件驱动系统（隐式调用）构件不直接调用一个过程，而是触发或广播一个或多个事件。构件中的过程在一个或多个事件中注册，当某个事件被触发时，系统自动调用在这个事件中注册的所有过程一 ^ 事件的触发就导致了另一个模块中的过程调用。这种风格中的构件是匿名的过程它们之间交互的连接件往往是以过程之间的隐式调用来实现的。令主要优点是为软件复用提供了强大的支持，为构件的维护和演化带来了方便；缺点是构件放弃了对系统计算的控制。

## 第 8 页

11软件架构风格虚拟机风格0解释器．通常包括一个完成解释工作的解释引擎、一个包含将被解释的代码的存储区、一个记录解释引擎当前工作状态的数据结构，以一个记录源代码被解释执行的进度的数据结构。具有解释器风格的软件中含有一个虚拟机，可以仿真硬件的执行过程和一些关踺应用，缺点是执行效率低0基于规则的系统：包括规则集、规则解释器、规则/数据选择器和工作内存般用在人工智能领域和中。软件架构风格仓库（数据共享）风格0数据库系统：构件主要有两大类，一类是中央共享数据源，保存当前系统的数据状态；另一类是多个独立处理单元，处理单元对数据元素进行操作。0黑板系统：包括知识源、黑板和控制三部分。知识源包括若干独立计算的不同单元，提供解决问题的知识。知识源响应黑板的变化，也只修改黑板；黑板是一个全局数据库，包含问题域解空间的全部状态，是知识源相互作用的唯一媒介；知识源响应是通过黑板状态的变化来控制的。黑板系统通常应用在对于解决问题没有确定性算法的软件中（信号处理、问题规划和编译器优化等）。0超文本系统：构件以网状链接方式相互连接，用户可以在构件之间进行按照人类的联想思维方式任意跳转到相关构件。是一种非线性的网状信息组织方法，它以节点为基本单位，链作为节点之间的联想式关联。通常应用在互联网领域。0现亻弋编译器的集成开发环境一般采用数据仓库（即以数据为中心的架构风格）架构风格进行开发，其中心数据就是程序的语氵去树。

## 第 9 页

11软件架构风格0闭环控制当软件被用来操亻乍一个物理系统时，软件与硬件之间可以粗略的表示为一个反馈循环这个反馈循环通过接受一定的输入，确定一系列的输出，最终使环境达到一个新的状态，适合于嵌入式系统，涉及连续的动作与状态。蛤定值比絞器给定直反懊量执行器以累统被控对象干扰控制器控制量执行器反环节以系统软件架构风格令C2体系结构风格可以概括为．通过连接件绑定在一起的按照一组规则运作的并行构件网络。C2风格中的系统组织规则如下．（1）系统中的构件和连接件都有一个顶部和一个底部构件的顶部应连接到某连接件的底部，构件的底部则应连接到某连接件的顶部而构件与构亻牛之间的直接连接是不允许的（3）一个连接件可以和任意数目的其它构件和连接件连接；（4）当两个连接件进行直接连接时，必须由其中一个的底部到另一个的顶部。诖接件恂件让接件让接件连接件连件连件构件

## 第 10 页

1软件架构风格架构风格名常考关键字及实例数据流·批处理传统编译器，每个阶段产生的数据流·管道．过滤器．，结果作为下一个阶段的输入，区别在于整体。调用/返回．主程序/子程序调用/返回．面向对象调用/返回·层次结构独立构亻 '' 卜进程通信事件触发推动动作，如程序语独立构件·事件驱动〈隐式调用）言的语法高亮、语法错误提示．，虚拟机．解释器自定义流程，按流程执行，规则随时改变，灵活定义，业务灵活组合、，虚拟机．规则系统机器人。仓库．数据库现代编译器的集成开发环境IDE，以数据为中心。仓库．超文本又称为数据共享风格、，仓库．黑板闭环．过程控制汽车巡航定速，空调温度调节，设定参数，并不断调整。风格构件和连接件、顶部和底部，。考试真题简介一个接一个，以整体为单位。一个接一个，前一个输出是后一个输入。显示调用，主程序直接调用子程序。对象是构件，通过对象调用封装的方法和属性。分层，每层最多影响其上下两层，有调用关系。进程间独立的消息传递，同步异步。不直接调用，通过事件驱动。解释自定义的规则，解释引擎、存储区、数据结构。规则集、规则解释器、选择器和工作内存，用于DSS和人工智能、专家系统。中央共享数据源，独立处理单元。网状链接，多用于互联网。语音识别、知识推理等问题复杂、解空间很大、求解过程不确定的这一类软件系统，黑板、知识源、控制。发出控制命令并接受反馈，循环往复达到平衡。通过连接件绑定在一起按照一组规则运作的并行构件网络，，软件架构风格是描述某一特定应用领域中系统组织方式的惯用模式。架构风格反映领域中众多系统所共有的结构和（），强调对架构（）的重用。A，语义特性B．功能需求c．质量属性D．业务规则A．分析．设计c．实现D．评估答案：A以下关于软件架构风格与系统性能的关系叙述中，错误的是（）。A．对于采用层次化架构风格的系统，划分的层次越多，系统的性能越差B．对于采用隐式调用架构风格的系统，可以通过处理函数的并发调用提高系统处理性能c．采用面向对象架构风格的系统，可以通过引入对象管理层提高系统性能D．对于采用解释器架构风格的系统，可以通过部分解释代码预先编译的方式提高系统性能解析：引入对象管理层不但不能提高性能，反而会降低系统性能。这个道理与分层模型中增加层次是一样的。

## 第 11 页

考试真题某公司拟开发一个v | 里系统，系统需要根据不同商场活动，不定期更新v甲会员的审核标准和折扣系统。针对上述需求，采用（）架构风格最为合适。A，规则系统B过程控制c．分层D.管道一过滤器答案A解析：根据题目的意思，拟开发的v | p管理系统中v | p会员审核标准要能随时改变，灵活定义。在这方面虚拟机风格最为擅长，而属于虚拟机风格的只有A选项。（）架构风格可以概括为通过连接件绑定在一起按照一组规则运作的并行构件。A，C2B，黑板系统c．规则系统D.虚拟机考试真题某公司拟为某种新型可编程机器人开发相应的编译器。该编译过程包括词法分析、语法分析、语义分析和代码生成四个阶段，每个阶段产生的结果作为下一个阶段的输入，且需独立存储。针对上述描述，该集成开发环境应采用（）架构风格最为合适。A，管道一过滤器B．数据仓储c．主程序一子程序答案：AD．解释器解析： " 每个阶段产生的结果作为下一个阶段的输入 " 是典型的数据流架构风格的特点，选项中，仅有管道一过滤器属于这种风格。某企业内部现有的主要业务功能已封装成为web服务。为了拓展业务范围，需要将现有的业务功能进行多种组合，形成新的业务功能。针对业务灵活组合这一要求，采用0架构风格最为合适。A．规则系统B．面向对象c黑板D.解释器答案．D解析：根据题意，要求对业务功能灵活组合形成新的业务功能，就是有自定义类型的业务。自定义的业务能正常执行，需要有虚扌以机架构的支撑。目前备选答案中A与D都是虚拟机风格。而A主要适合于专家系统，所以应选D。

## 第 12 页

层次架构风格韉人出啹表亍层SQL请丰开 〔 ·执行头LNL谲绍束戩退层22业务处理溝下和业务处理所的生部 ^ 啹金处理束啹登/更新/读99溝据昃/更祈/读嗰的结里0两层C/S架构：客户端和服务器都有处理功能，现在已经不常用，原因有：开发成本较高、客户端程序设计复杂、信息内容和形式单一、用户界面风格不一软件移植困难、软件维护和升级困难、新技术不能轻易应用、安全性问题、服务器端压力大难以复用。业务处理开鮐韭务处理和业务处理所需金邰入骸据出骸据NL请丰开始0S执行．请中缌萆据层层次架构风格金部处理中哐存型溝务处理结中北务处伴业务处理开据存取中业务处理结束据亨取稃务处理开业处结中业务，程序务处理开哐存取溝务处结束0存程序的层0三层C/S架构：将处理功能独立出来，表示层和数据层都变得简单。表示层在客户机上，功能层在应用服务器上，数据层在数据库服务器上。即将两层C/S架构中的数据从服务器中独立出来了。其优点下面四点：令各层在逻辑上保持相对独立，整个系统的逻辑结构更为清晰，能提高系统和软件的可维护性和可扩展性；0允许灵活有效的选用相应的平台和硬件系统具有良好的可升级性和开放性；各层也可以选择各自最适合的开发语0各层可以并行开发0功能层有效的隔离表示层与数据层，为严格的安全管理奠定了坚实的基础，整个系统的管理层次也更加合理和可控制。令三层C/S架构设计的关键在于各层之间的通信效率，要慎重考虑三层间的通信方法、通信频度和数据量，否则即使分配给各层的硬件能力很强，性能也不高。

## 第 13 页

22层次架构风格0三层B/S架构是三层C/S架构的变种，将客户端变为用户客户端上的浏览器，将应用服务器变为网络上的WEB服务器，又称为0客户端架构虽然不用开发客户端，但有很多0B/S架构缺乏对动态页面的支持能力，没有集成有效的数据库处理功能；令安全难以控制；令在数据查询等响应速度上，要远远低于C/S架构；0数据提交一般以页面为单位，数据的动态交互性不强，不利于OLTP应用。0混合架构风格内外有别模型：企业内部使用C/S，外部人员访问使用B/SO查改有别模型：采用B/S查询，采用C/S修改。混合架构实现困难，且成本高。层次架构风格富互联网应用R | A0弥补三层B/S架构存在的问题，R丨A是一种用户接口，比用HTML实现的接口更加健壮，且有可视化内容，本质还是网站模式，其优点如下：0R丨A结合了C/S架构反应速度快、交互性强的优点与B/S架构传播范围广及容易传播的特性，0R《A简化并改进了B/S架构的用户交互0数据能够被缓存在客户端，从而可以实现一个比基于HTML的响应速度更快且数据往返于服务器的次数更少的用户界面。0本质还是0客户端，借助于高速网速实现必要插件在本地的快速缓存，增强页面对动态页面的支持能力，典型的如小程序。

## 第 14 页

2层次架构风格MVC架构（1）控制器(controller)：是应用程序中处理用户交互的部分。通常控制器负责从视图读取数据，控制用户输入，并向模型发送数据。（2）模型(Model)：是应用程序中用于处理应用程序数据逻辑的部分。通常模型对象负责在数据库中存取数据。模型表示业务数据和业务逻辑。（3）视图(View)：是应用程序中处理数据显示的部分。通常视图是依据模型数据创建的。是用户看到并与之交互的界面。视图向用户显示相关的数据，并能接收用户的输入数据，但是它并不进行任何实际的业务处理．ViewController层次架构风格ModelViewPresenter2ModelMVP：MVP是扌巴MVC中的controller换成了presenter（呈现），目的就由Presenter充当桥梁，做到是为了完全切断 \\/iew跟M。de之间的联系View一Mode之间通信的完全隔离。M\\/P特点：1、M、v、p之间双向通信。2、View与不通信，都通过presenter传递。presenter完全扌巴Model$QView进行了分离，主要的程序逻辑在presenter里实现。3、View非常薄，不部署任何业务逻辑，称为 " 被动视图 " (PassiveView)，即没有任何主动性，而常厚，所有逻辑都部署在那里。4、presenter与具体的View是没有直接关联的，而是通过定义好的接口进行交互，从而使得在变更View时候可以保持Presenter的不变，这样就可以重用。

## 第 15 页

2View1ViewModel3层次架构风格ModelMVVM：MvvM模式和MVC模式类似，主要目的是分离视图(View)和模型(Model)，有几大优点．1、低耦合，视图(View)可以独立于M。de丨变化和修改，一个ViewModelöJ以绑定到不同的 " View" 上，当View变化的时候M。de可以不变，当M。de | 变化的时候View也可以不变。2、可重用性，可以扌巴一些视图逻辑放在一个ViewM。de | 里面，让很多view重用这段视图逻辑。3、独立开发，开发人员可以专注于业务逻辑和数据的开发(ViewModel)，设计人员可以专注于页面设计。4、可测试，界面向来是比较难于测试的，而现在测试可以针对ViewModel来写。面向服务的架构风格0SOA是一种粗粒度、松耦合服务架构，服务之间通过简单、精确定义接口进行通信，不涉及底层编程接口和通信模型。令在SOA中，服务是一种为了满足某项业务需求的操作、规则等的逻辑组合它包含一系列有序活动的交互，为实现用户目标提供支持。0SOA并不仅仅是一种开发方法，还具有管理上的优占管理员可直接管理开发人员所构建的相同服务。多个服务通过企业服务总线提出服务请求，由应用管理来进行处理，如下．应配置服务1簸务2典型的SOA结构鈍的冯就趵同的支坌和喜瑶处理0处应用管理评服务4服务5历过留系的atfi服务3服务总线（ESB）服务6单个服务内部结构

## 第 16 页

33面向服务的架构风格0实施SOA的关健目标是实现企业阡资产重用的最大化，在实施SOA过程中要牢记以下特征．可从企业外部访问、随时可用（服务请求能被及时响应）、粗粒度接口（粗粒度提供一项特定的业务功能，而细粒度服务代表了技术构件方法）、服务分级、松散耦合（服务提供者和服务使用者分离）、可重用的服务及服务接口设计里、标准化的接口(WSDL、SOAP、 × ML是核心）、支持各种消息模式、精确定义的服务接口0从基于对象到基于构件再到基于服务，架构越来越松散耦合，粒度越来越粗，接口越来越标准令基于服务的构件与传统构件的区别有四点：服务构件粗粒度，传统构件细粒度居多，服务构件的接口是标准的，主要是WSDL接口，而传统构件常以具体AP | 形式出服务构件的实现与语言是无关的，而传统构件常绑定某种特定的语言；服务构件可以通过构件容器提供QoS的服务，而传统构件完全由程序代码直接控制。面向服务的架构风格SOA中应用的关漣技术如下表。功能发现服务描述服务消息格式层编码格式层传输协议层UDDI&DISCOWSDLSXMLSchemaSOAP、RESTXML（DOM，SAX）HTTP、TCP/IP、SMTP等UDDI：是一套基于WEB的、分布式的、为WebService提亻共的、信息注册中心的实现标准规范，同时也包含一组使企业能将自身提供的webService注册，以使别的企业能够发现的访问协议的实现标准，用于WEB服务注册统一描述、发现及集成WSDL(Webservice描述语言）将web服务描述定义为一组服务访问点，凵户端可以通过这些服务访问点对包含面向文档信息或面向过程调用的服务进行访问（类似远程调用），用于描述服务0SOAP（简单对象访问协议）：是用于交换XML编码信息的轻量级协议，用于传递信息0XML（可扩展标记语言）：是WebService平台中表示数据的基本格式，用于数据交换

## 第 17 页

面向服务的架构风格令WEBService服务请求者APPAppAPP服务注册中心APPESBApp3务描述3服务滿述服务提供者、服务注册中心（中介，提供交易平台，可有可无）、服务请求者。服务提供者将服务描述发布到服务注册中心，供服务请求者查找，查找到后，服务请求者将绑定查找结果。如图令服务注册表应用开发者（服务提供者）在注册表中公布服务1服务注册的功能。（2）服务位置．服务使用者（服务应用开发者），帮助他们查询注册服务，寻找符合自身要求的服务。服务绑定服务使用者利用检索到的服务接口来编与代码，所编写的代码将与注册的服务绑定，调用注册的服务，以及与它们实现互动。面向服务的架构风格APPAPPAPP0企业服务总线ESB：简单来说是一根管道，用来连接各个服务节点。ESB的存在是为了集成基于不同协议的不同服务，ESB做了消息的转化、解释以及路由的工作，以此来让不同的服务互联互通0包括：客户端（服务请求者）、基础架构服务（中间件）、核心集成服务（提供服务）0ESB特点：1、SOA的一种实现方式，ESB在面向服务的架构中起到的是总线作用将各种服务进行连接与整合2、描述服务的元数据和服务注册管理3、在服务请求者和提供者之间传递数据，以及对这些数据进行转换的能力，并支持由实践中总结出来的一些模式如同步模式、异步模式等；发现、路由、匹配和选择的能力，以支持服务之间的动态交互，解耦服务请4、求者和服务提供者。高级一些的能力，包括对安全的支持、服务质量保证、可管理性和负载平衡等。

## 第 18 页

考试真题面向服务系统构建过程中，（）用于实现web服务的远程调用，务组织成一个复杂的有机应用。A．UDDI(UniversalDescription,Discoveryandlntegration）B.WSDL(WebServiceDescriptionLanguage)C.SOAP(SimpleObjectAccessProtocol)D.BPEL(BusinessProcessExecutionLanguage)A．UDDI(UniversalDescription,Discoveryandlntegration）B.WSDL(WebServiceDescriptionLanguage)C.SOAP(SimpleObjectAccessProtocol)D.BPEL(BusinessProcessExecutionLanguage)答案：c（）用来将分散的、功能单一的web服解析：UDDI(UniversalDescription，Discovery&lntegration)，UDD | 用于web服务注册和服务查找，WSDL(webserviceDescriptionLanguage)，WSDL用于描述web服务的接口和操作功能；SOAP(Simple，SOAP为建立web服务和服务请求之间的通信提供支持。ObjectAccessProtocol)BPEL(BusinessProcessExecutionLanguageFOrWebServices)翻讠兰成中文的意，思是面向Web月反务的业务流程执行语言，也有的文献简与成BPEL4WS，它是一种使用b服务定义和执行业务流程的语言。使用BPEL,用户可以通过组合、编排和协调web服务自上而下地实现面向服务的体系结构（SOA）。BPEL扌是供了一种相对简单易懂的方法，可将多个web服务组合到一个新的复合服务（称作业务流程）中。1·软件架构复用令软件产品线是指一组软件密集型系统，它们共享一个公共的、可管理的特性集，满足某个特定市场或任务的具体需要，是以规定的方式用公共的核心资产集成开发出来的。即围绕核心资产库进行管理、复用、集成新的系统。令软件架构复用的类型包括机会复用和系统复用。机会复用是指开发过程中，只要发现有可复用的资产，就对其进行复用。系统复用是指在开发之前，就要进行规划，以决定哪些需要复用。令可复用的资产包括：需求、架构设计、元素、建模与分析、测试、项目规划、过程方法和工具、人、样本系统、缺陷消除。令复用的基本过程主要包括3个阶段：首先构造/获取可复用的软件资产，其次管理这些资产（构件库），最后针对特定的需求，从这些资产中选择可复用的部分，以开发满足需求的应用系统

## 第 19 页

22特定领域软件架构+DSSA就是专用于一类特定类型的任务（领域）的、在整个领域中能有效地使用的、为成功构造应用系统限定了标准的组合结构的软件构件的集合0DSSA就是一个特定的问题领域中支持一组应用的领域模型、参考需求、参考架构等组成的开发基础，其目标就是支持在一个特定领域中多个应用的生成0垂直域：在一个特定领域中的通用的软件架构，是一个完整的架构0水平域：在多个不同的特定领域之间的相同的部分的小工具（如购物和教育都有收费系统，收费系统即是水平域）。特定领域软件架构令DSSA的三个基本活动这个阶段的主要目标是获得领域模型（领域需求）识另刂信息源领域分析即整个领域工程过程中信息的来源，可能的信息源包括现存系统、技术文献、问题域和系统开发的专家、用户调查和市场分析、领域演化的历史记录等，在此基础上就可以分析领域中系统的需求，确定哪些需求是领域中的系统广泛共享的，从而建立领域模型这个阶段的目标是获得DSSA。DSSA描述在领域模型中表示的需求领域设计它不是单个系统的表示，而是能够适应领域中多个系统的需求的的解决方案一个高层次的十。建立了领域模型之后，就可以派生出满足这些被建模的领域需求DSSAO领域实现·这个阶段的主要目标是依据领域模型和DSSA开发和组织可重用信息这些可重用信息可能是从现有系统中提取得到，也可能需要通过新的开发得到。

## 第 20 页

2定义领域特定的元素．建立领域的字典，归纳领域中的术语，识别出领域中相特定领域软件架构20参与DSSA的四种角色人员领域专家包括该领域中系统的有经验的用户、从事该领域中系统的需求分析、设计、实现以及项目里的有经验的软件工程师等。提供关于领域中系统的需求规约和实现的知识，帮助组织规范的、一致的领域字典，帮助选择样本系统作为领域工程的依据，复审领域模型、DSSA等领域工程产品，等等。领域分析人员由有知识工程背景的有经验的系统分析员来担任。控制整个领域分析过程，进行知识获取，将获取的知识组织到领域模型中。领域设计人员由有经验的软件设计人员来担任。根据领域模型和现有系统开发出DSSA,并对DSSA的准确性和一致性进行验证。领域实现人员·由有经验的程序设计人员来担任。根据领域模型和DSSA，开发构件。特定领域软件架构0建立DSSA的过程定义领域范围·领域中的应用要满足用户一系列的需求。同和不相同的元素。定义领域特定的设计和实现需求的约束识别领域中的所有约束，这些约束对领域的设计和实现会造成什么后果。定义领域模型和架构：产生一般的架构，并描述其构件说明。产生、搜集可复用的产品单元·为DSSA增加复用构件，使可用于新的系统。以上过程是并发的、递归的、反复的、螺旋型的。

## 第 21 页

2特定领域软件架构三层次模型领域开发环境：领域架构师决定核心架构，产出参考结构、参考需求、架构、领域模型、开发工具0领域特定的应用开发环境．应用工程师根据具体环境来将核心架构实例化。令应用执行环境操作员实现实例化后的架构。领域榘构师应用工程师揉作员考试真题领域开发环境领域特定的应用开发环境实例化的架构应用执行环境DSSA是在一个特定应用领域中为一组应用提供组织结构参考的软件体系结构，参与DSSA的人员可以划分为4种角色，包括领域专家、领域设计人员、领域实现人员和（），其基本活动包括领域分析、领域设计和（）。A，领域测试人员A．领域建模答案：CB．领域顾问B．架构设计c．领域分析师c．领域实现D．领域经理D．领域评亻古特定领域软件架构(DomainSpecificsoftwareArchitecture,DSSA)以一个特定问题领域为对象，形成由领域参考模型，参考需求，0等组成的开发基础架构，支持一个特定领域中多个应用的生成。DSSA的基本活动包括领域分析、领域设计和领域实现。其中领域分析的主要目的是获得0，从而描述领域中系统之间共同的需求，即领域需求；领域设计的主要目标是获得0，从而描述领域模型中表示需求的解决方案；领域实现的主要目标是开发和组织可重用信息，并实现基础软件架构。A，参考设计B．参考规约A．领域边界B．领域信息c．参考架构c，领域对象D．参考实现D．领域模型A．特点领域软件需求B，特定领域软件架构c．特定领域软件设计模型D．特定领域软件重用模型凵木·

## 第 22 页

3基于架构的软件开发+ABSD方法是架构驱动，强调由业务、质量和功能需求的组合驱动架构设计它强调采用视角和视图来描述软件架构，采用用例和质量属性场景来描述需求进一步来说，用例描述的是功能需求，质量属性场景描述的是质量需求（或侧重于非功能需求）。0使用ABSD方法，设计活动可以从项目总体功能框架明确就开始这意味着需求获取和分析还没有完成，就开始了软件设计。0ABSD方法有三个基础。第一个基础是功能的分解，使用已有的基于模块的内聚和耦合技术；第二个基础是通过选择架构风格来实现质量和业务需求，第三个基础是软件模板的使用，软件模板利用了一些软件系统的结构。0ABSD方法是递归的，且迭代的每一个步骤都是清晰定义的。因此，不管设计是否完成，架构总是清晰的，有助于降低架构设计的随意性。3基于架构的软件开发0基于架构的软件开发过程可分为下列六步：体系结构需求体系结构设计体系结构文档化钵系结构复审钵系结构实砚体系结构濱化0：N

## 第 23 页

33基于架构的软件开发（1）架构需求：重在掌握标识构件的三步，如下左图。（2）架构设计：将需求阶段的标识构件映射成构件，进行分析，如下右图。（3）架构（体系结构）文档化：主要产出两种文档，即架构（体系结构）规格说明，测试架构（体系结构）需求的质量设讠兑明书。文档是至关重要的，是所有人员通信的手段，关系开发的成败。需求获取生成类图对类进行分鉬把打包成构件需求评市构过程构过程基于架构的软件开发提出架构黑映射构件分析构件相互作用产生架构设计评审（4）架构复审：由夕卜部人员（独立于开发组织之夕卜的人，如用户代表和领域专家等）参加的复审，复审架构是否满足需求，质量问题，构件划分合理性等。若复审不过，则返回架构设计阶段进行重新设计、文档化，再复审。（5）架构实现：用实体来显示出架构。实现构件，构件组装成系统，如下左图：（6）架构演化：对架构进行改变，按需求增删构件，使架构可复用，如下右图：复雨后的皇档化的和分斬与设让樗濱化构现过程构化过程O:N丰变化矣聖濱化计划更新构件的相互作用构僻蛆与瀏斌濱化后的架和

## 第 24 页

考试真题用（）来描述质量需求。在基于体系结构的软亻牛设计方法中，采用（）来描述软件架构，采用（）来描述功能需求，采c，构件和类图c，用例c．质量场景A．类图和序列图A．类图A，连接件答案：BB，视角与视图B，视角B．用例D．构件与功能D．质量场景D．质量属性体系结构文档化有助于辅助系统分析人员和程序员去实现体系结构。体系结构文档化过程的主要输出包括（）。A．体系结构规格说明、测试体系结构需求的质量设计说明书B．质量属性说明书、体系结构描述c．体系结构规格说明、软件功能需求说明D．多视图体系结构模型、体系结构验证说明答案：A软件系统的质量属性令可以将软件系统的质量属性分为开发期质量属性和运行期质量属性2个部分。1．开发期质量属性主要指在软件开发阶段所关注的质量属性，主要包含6个方面。（1）易理解性：指设计被开发人员理解的难易程度。（2）可扩展性：软件因适应新需求或需求变化而增加新功能的能力，也称为灵活性。（3）可重用性：指重用软件系统或某一部分的难易程度。（4）可测试性：对软件测试以证明其满足需求规范的难易程度。（5）可维护性：当需要修改缺陷、增加功能、提高质量属性时，识别修改点并实施修改的难易程度。（6）可移植性：将软件系统从一个运行环境转移到另一个不同的运行环境的难易程度。2．运行期质量属性主要指在软件运行阶段所关注的质量属性，主要包含7个方面。（1）性能：性能是指软件系统及时提供相应服务的能力，如速度、吞吐量和容量等的要求。（2）安全生指软件系统同时兼顾向合法用户提供服务，以及阻止非授权使用的能力。（3）可伸缩性：指当用户数和数据量增加时，软件系统维持高服务质量的能力。例如，通过增加服务器来提高能力。（4）互操作性：指本软件系统与其亻也系统交换数据和相互调用服务的难易程度。（5）可靠性：软件系统在一定的时间内持续无故障运行的能力。（6）可用性．指系统在一定时间内正常工作的时间所占的比例。可用性会受到系统错误，恶意攻击，高负载等问题的影响。（7）鲁棒性：是指软件系统在非正常情况（如用户进行了非法操作、相关的软硬件系统发生了故障等）下仍能够正常运行的能力，也称健壮或容错性。

## 第 25 页

44软件架构评估0质量属性1、性能：指系统的响应能力，即要经过多长时间才能对某个事件做出响应，或者在某段时间内系统所能处理的事件的个数。如响应时间、吞吐量设计策略：优先级队列、增加计算资源、减少计算开销、引入并发机制、采用资源调度2、可靠性：是软件系统在应用或系统错误面前，在意夕卜或错误使用的情况下维持软件系统的功能特性的基本能力。如MTTF、MTBF、MTTR设计策略．心跳、Ping/Echo、冗余、选举3、可用性：是系统能够正常运行的时间比例，经常用两次故障之间的时间长度或在出现故障时系统能够恢复正常的速度来表示。如故障间隔时间设计策略：心跳、Ping/Echo、冗余、选举4、安全生是指系统在向合法用户提供服务的同时能够阻止非授权用户使用的企图或拒绝服务的能力。如保密性、完整性、不可抵赖性、可控设计策略：入侵检测、用户认证、用户授杈、追踪审计软件架构评估5、可修改性：指能够快速的以较高的性能亻介格比对系统进行变更的能力。通常以某些具体的变更为基准，通过考察这些变更的代价衡量。设计策略接口一实现分类、抽象、信息隐藏6、功能性：是系统所能完成所期望的工作的能力一项任务的完成需要系统中许多或大多数构件的相互协作。7、可变性：指体系结构经扩充或变更而成为新体系结构的能力。这种新体系结构应该符合预先定义的规则，在某些具体方面不同于原有的体系结构。当要将某个体系结构作为一系列相关产品的基础时，可变性是很重要的。8、互操作生作为系统组成部分的软件不是独立存在的，经常与其他系统或自身环境相互作用。为了支持互操作性，软件体系结构必须为外部可视的功能特性和数据结构提供精心设计的软件入口。程序和用其他编程语言编写的软件系统的交互作用就是互操作性的问题，也影响应用的软件体系结构。

## 第 26 页

软件系统的质量属性0质量属性场景是一种面向特定质量属性的需求。它由6部分纟且成．．刺激源(source)：这是某个生成该刺激的实体（人、计算机系统或者任何其他刺激器）。·刺激(Stimulus)：该刺激是当刺激到达系统时需要考虑的条件环境(Environment)：该刺激在某些条件内发生。当激励发生时，系统可能处于过载、运行或者其他肩况。．制品(Artifact)：某个制品被激励。这可能是整个系统，也可能是系统的一部分。·响应(Response)：该响应是在激励到达后所采取的行动．响应度量(Measurement)：当响应发生时，应当能够以某种方式对其进行度量以对需求进行测试。可修改性质量属性场景描述实例：场景要素刺激源刺激环境制品响应可能的情况最终用户、开发人员、系统管理员希望增加、删除、修改、改变功能、质量属性、容量等系统设计时、编译时、构建时、运行时系统用户界面、平台、环境或与目标系统交互的系统查找架构中需要修改的位置，进行修改且不会影响其他功能·对所做的修改进行测试，部署所做的修改根据所影响元素的数量度量的成本、努力、资金；该修改对其他功能或质量属性所造成影响应度量4响的程度软件架构评估0敏感点：是指为了实现某种特定的质量属性一个或多个构件所具有的特性。0权衡点：是影响多个质量属性的特性，是多个质量属性的敏感点。令风险点与非风险点不是以标准专业术语形式出现的，只是一个常规概念，即可能引起风险的因素，可称为风险点。某个做法如果有隐患，有可能导致一些问题，则为风险点；而如果某件事是可行的可接受的，则为非风险点令软件架构评估在架构设计之后，系统设计之前，因此与设计、实现、测试都没有关系。评估的目的是为了评估所采用的架构是否能解决软件系统需求但不是单纯的确定是否满足需求。

## 第 27 页

4软件架构评估三种常用的评估方式0基于调查问卷（检查表）的方式类似于需求获取中的问卷调查方式，只不过是架构方面的问卷，要求评估人员对领域熟悉。令基于度量的方式．制定一定量指标来度量架构，如代码行数等。要制定质量属性和度量纟吉果之间的映射，要求评估人员对架构熟悉。0基于场景的方式：主要方法。首先要确定应用领域的功能和软件架构的结构之间的映射，然后要设计用于体现待评估质量属性的场景（即4+1视图中的场景），最后分析软件架构对场景的支持程度。要求评估人员即对领域熟悉，也对架构熟悉。从三个方面对场景进行设计．刺激（事件）；环境（事件发生的环境）；响应（架构响应刺激的过程）调查间卷或检青表评估方式通用性评估者对架的了解程度实施段客观性软件架构评估0基于场景的架构分析方法SAAM调查间卷通用粗略了解早主观检查表特定领无阳制中场景定系统中等了解较主观度量通用或持定领域确了解较客观SAAM是一种非功能质量属性的架构分析方法，是早形成文档并得到广泛应用的软件架构分析方法。0特定目标。SAAM的目标是对描述应用程序属性的文档，验证基本的架构假设和原则。0质量属性。这一方法的基本特点是把任何形式的质量属性都具体化为场景，但可修改性是SAAM分析的主要质量属性。0架构描述。SAAM用于架构的最后版本，但早于详细设计。架构的描述形式应当被所有参与者理解。0功能、结构和分配被定义为描述架构的3个主要方面。0方法活动。SAAM的主要输入是问题描述、需求声明和架构描述。下图描绘了SAAM分析活动的相关输入及评估过程。包括5个步骤，即场景开发、架构描述、单个场景评估、场景交互和总体评估问题描述需求分析需求说明SAAM体系结构设计体系结构描述场景迭代场景开发单个场景评估场景交互评估单个体系结构评估体系结构描述ORI总体评估：比较多个体系结构

## 第 28 页

4评估小组负责人：评估方氵去首席刊的勾软件架构评估方洙描述业务动机确定架方法占小组、设计小组、管理人员和客户代表：生成质發属性效用树1分项目决策者业务角度勾十师评估小组勾十师项目干系人．投票评估小组负责人：评估方4分析架方法《讨论场置和对场景分级分析榘构方法藉评估结果软件架构评估0架构权衡分析法ATAM，让架构师参与者明确如何权衡多个质量目标有评亻古小组、项目决策者和其他项目相关人。0ATAM被分为四个主要的活动领域，分别是场景和需求收集、体系结构视图和场景实现、属性模型构造和分析、折中。整个评估过程强调以属性作为架构评估的核心概念。主要针对能、可用性、安全和可修改性，在系统开发之前，对这些质量属性进行评价和折中。0成本效益分析法CBAM，用来对架构建立的成本来进行设计和建模，让决策者根据投资收益率来选择合适的架构可以看做对ATAM的补充，在ATAM确定质量合理的基础上，再对效益进行分析。有下列步骤．0整理场景（确定场景，并确定优先级，选择三分之一优先级最高的场景进行分析），0对场景进行细化（对每个场景详细分析，确定最好、最坏的情况），0确定场景的优先级（项目干系人对场景投票，根据投票结果确定优先级），0分配效用（对场景响应级另刂确定效用表，建立策略、场景、响应级别的表0形成 " 策略一场景一响应级别的对应关系 " 0确定期望的质量属性响应级别的效用（根据效用表确定所对应的具体场景的效用表），0计算各架构策略的总收益；0根据受成本限制影响的投资报酬率选择架构策略（估算成本，用上一步的收益减去成本，得出收益，并选择收益最高的架构策略）。

## 第 29 页

4·软件架构评估0其他评估方法（仅了解）SAEM方法。将软件架构看作一个最终产品以及设计过程中的一个中间产品，从外部质量属性1．内部质量属性两个角度来阐述它的评估模型，旨在为软件架构的质量评估创建一个基础框架。而内高瞩性指开发者决定的质量属性。该软件架构评估模型0外部属性指用户定义的质量属性包含以下几个流程。（1）对待评估的质量属性进行规约建模（2）为夕卜立阝和内部的质量属性创建度量准则，先从评估目的（如软件架构比较、最终产品的质量预测），评估角度（如开发者、用户、维护者），评亻古环境（架构作为最终产品或设计中间产品）出发来定义架构评估的目标，再根据目标相关的属性来提出问题，然后回答每个问题并提出相应的度量准则。（3）评估质量属性，包括数据收集、度量和结果分析3个活动。。疋种用来表达和使用定性知识以辅助架构的定性评估。该方法来源于人工智能，2SAABNet方．法允许不确定、不完整矩识的推理。该方法使用BBN来表示和使用开发过程中的知识，包含定性和定量的描述，其中定性的描述是所有结点的图，定量的描述是每个纟吉点状态相关的条件概率。其中的变量可分为3类，即架构质量属性变量（如可维护性、灵活性等）、质量属性的度量准则变量（如容错性、响应性等）和架构特征变量（如继承深度、编程语言等），高层抽象的质量属性变量分解为低层抽象的度量准则变量，度量准则变量则分解为更低层抽象的架构特征变量。4·软件架构评估3.SACMM方法。是一种软件架构修改的度量方法。4.SASAM方法。通过对预期架构（架构设计阶段的相关描述材料）和实际架构（源代码中执行的架构）进行映射和比较来静态地评估软件架构5.ALRRA方法。是一种软件架构可靠性风险评估方法，该方法使用动态复杂度准则和动态耦合度准则来定义组件和连接件的复杂性因素，其中，动态复杂度准则在某个场景的执行中分析组件的动态行为来度量组件的复杂生动态耦合度准则在某个场景的执行中分析连接件的消息传递协议来度量连接件的复杂性。利用失效模式和影响分析(FMEA)技术。6.AHP（层次分析法）方法。是对定性问题进行定量分析的一种简便、灵活而又实用的多准则决策方法。AHP方法的特点是扌巴复杂问题中的各种因素通过划分为相联系的有序层次使之条理化，并在一般情况下通过两两对比，根据一定客观现实的主观判断结构，把专家意见和分析者的客观判断结果直接、有效地结合起来，将一定层次上元素的某些重要性进行定量描述，之后利用数学方法计算反映每一层次元素的相对重要性次序的权值，并最后通过所有层次之间的总排序计算所有元素的相对权重及对权重进行排序。7 ℃ OSM ℃ +UML方法。基于度量模型来评估软件架构可维护性的方法。针对不同表达方式的软件架构，采用统一的软亻牛度量COSM ℃ 方法来进行度量和评估。该方法主要是为了辅助分析软件架构的演化方案是否可行，并在开源软件DCMMS的软件架构IJML组件图上得以验证。

## 第 30 页

考试真题某公司欲开发一个在线交易网站，在架构设计阶段，公司的架构师识别出3个核心质量属性场景其中 " 网站正常运行时，用户发起的交易请求应该在3秒内完成 " 主要与伟8）质量属性相关，通常可采用（59）架构策略实现该属性； " 在线交易主站宕机后，能够在3秒内自动切换至备用站点并恢复正常运行 " 主要与（60）质量属性相关，通常可采用（61）架构策略实现该属性； " 系统应该具备一定的安全保护措施，从而能够抵挡恶意的入侵破坏行为，并对所有针对网站的攻击行为进行报警和记录 " 主要与（62）质量属性相关，通常可采用（63）架构策略实现该属性。（62）（58）A．可用性（59）A．抽象接口（60）A．可测试性（61）A．记录/回放A．可用性（63）A·追踪审计B信息隐藏B，易用性B.操作串行化B.安全性B.Ping/Ech0（58）B（59）D（60）c（61）c（62）B（63）Ac.易用性c.主动冗余c.可用性c心跳c.可测试性c，选举考试真题D.可修改性D.资源调度D.互操作D.增加计算资源D.可修改性D.维护现有接口架构权衡分析方法(ArchitectureTradeoffAnalysisMethod,ATAM)是一种系统架构评估方法，主要在系统开发之前，针对陸能、（57）、安全和可修改性等质量属性进行评亻介和折中。ATAM可以分为4个主要的活动阶段，包括需求收集、（58）描述、属性模型构造和分析、架构决策与折中，整个评估过程强调以（59）作为架构评估的核心概念。某软件公司采用ATAM进行软件架构评估，在评估过程中识别出了多个关于质量属性的描述。其中，“系统在进行文亻牛保存操作时，应该与windows系统的操作方式保扌寺一致，主要与（60）质量属性相关：“系统应该提供一个开放的AP | 接口，支持远程对系统的行为进行控制与调试，主要与（61）质量属性相关。在识别出上述描述后，通常采用（62）对质量属性的描述进行刻画与排序。在评估过程中，（63）是一个会影响多个质量属性的架构设计决策。（57）A．可测试性（58）A．架构视图（59）A·用例（60）A．可测试性（61）A．可测试性B．可移植性B，架构排序B，视图B·互操作性B，互操作性c．可用性c，架构风格c，属性c．可移植性c，可移植性（62）A．期望管理矩阵B．决策表c．优先队列（63）A．风险点B．决策点c．权衡点答案：（57）c（58）A（59）c（60）D（61）A（62）D（63）D．易用性D架构策略D．模型D．易用性D，易用性D效用树D．敏感点

## 第 31 页

11中间件技术令中间件：在一个分布式系统环境中处于操作系统和应用程序之间的软件，可以在不同的技术之间共享资源，将不同的操作系统、数据库、异构的网络环境以及若干应用结合成一个有机的协同工作整体0中间件位于客户机/服务器的操作系统之上管理计算机资源和网络通信，有如下特点（1）中间件是一类软件，而非一种软件；（2）中间亻牛不仅仅实现互连，还要实现应用之间的互操作（3）中间件是基于分布式处理的软件，最突出的特点是其网络通信功能令中间件的任务是使应用程序开发变得更容易通过提供统一的程序抽象，隐藏异构系统和分布式系统下低级别编程的复杂度中间件技术主要的中间件有五类：令数据库访问中间件：通过一个抽象层访问数据库，从而允许使用相同或相似的代码访问不同的数据库资源。典型的技术如Wind。ws平台的ODBC和Java平台的等。JDBC令远程过程调用(RPC)·是一种广泛使用的分布式应用程序处理方法。一个应用程序使用Rpc来“远程 " 执行一个位于不同地址空间内的过程从效果上看和执行本地调用相同。令面向消息中间件（MOM）：利用高效可靠的消息传递机制进行平台无关的数据六并可基于数据通信进行分布系统的集成。通过提供消息传递和消息排队夕、儿模型，可在分布环境下扩展进程间的通信，并支持多种通信协议晤画、用程序、硬件和软件平台。典型的产品如IBM的MQSeries0分布式对象中间件，随着对象技术与分布式计算技术的发展，两者相互结合形成了分布式对象技术，并发展成为当今软件技术的主流方向。典型的产品如OMGä 勺CORBA、Sun的RMI/EJB、Microsoft的DCOM等。令事务中间件：也称事务处理监控器(TPM)最早出现在大型机上。事务处理监控程序位于客户和服务器之间完成事务管理与协调、负载平衡、失效恢复等任务，提高系统的整体陸能

## 第 32 页

2·典型应用架构J2EE核心技术0J2EE平台采用了多层分布式应用程序模型，实现不同逻辑功能的应用程序被封装到不同的构件中，处于不同层次的构件被分另刂部署到不同的机器中。四层结构客户层客户应用Web层业务层企业信息系统层web浏览器动态网页Java服务器页而客户机J2旺服务器数据存储服务0客户层组件． 」 2EE应用程序可以是基于web方式的，也可以是基于传统方式的静态的HTML（标准通用标记语言下的一个应用）页面和Applets是客户层组件0web层组件：J2EEweb层组件可以是 」 sp页面或Servlet00业务层组件：业务层代码的逻辑用来满足特定领域的业务逻辑处理。企业信息系统层处理企业信息系统0信息系统层软件包括企业基础建设系统例如企业资源计划(ERP)，大型机事务处理，数据库系统，和其它的遗留信息系统．例如，J2EE应用组件可能为了数据库连接需要访问企业信息系统。2·典型应用架构JSP+Servlet+JavaBean+DAO令JSP.用于显示、收集数据的部分。作为MVC中的视图v0Servlet: 作为业务逻辑层，用于处理复杂的业务逻辑，如验证数据、实例化JavaBean、调用DAO连接数据库等。作为M\\/C中的控制器c。在其中会调用service方法处理服务。令JavaBean：用于数据的封装，方便将查询结果在rvlet与p页面之间进行传递等。0DAO：用于连接数据库及进行数据库的操作如：查询、删除、更改等。DA05JavaBean合在一起为M\\/C中的模型M令基本流程：JSP发一个数据到servlet,serv | et收到后做下解析再根据数据调用相应的service去服务，service如果有要调用数据库就通过DAO跟数据库交互，使用javaBean完成封装，返回结果给servlet,servlet再回纟 åJSP0重量级与轻量级之争0重量级框架占用资源过多，在开发的过程中效率很低；大部分时间花在配置、运行的过程上，修改复杂；单元测试也比较麻烦。但在大量运行过程中会表现出优异的效果，也即开发麻烦，运彳亍能高0轻量级框架提高了开发的速度；立即可以看到结果；做单元测试非常简单；大量线程可供参考的开源代码。开发简单，但运行性能低

## 第 33 页

2·典型应用架构 •.NET平台．NET框架处于操作系统和．NET应用语言之间，只适用于微软系统，而 」 2EE支持跨平台，任何安装了 」 VM的平台。 •.NET和J2EE之争1、JVM（将所有JAVA代码都编译为字节码，由JVM解释执行）和CLR（．NET核心技术，类似于 」 \\/M，生成中间代码CLR，编译执行）。2、对多层分布式应用的支持，二者都支持多层分布式应用程序的开发：在表示层的平台支持上， 」 2EE客户端支持多个平台，．NET只能在微软系统上运行，也正是因此，NET会对微软系统上的应用进行优化，在业务层， 」 2EE占优势，因为有许多开源的项目和代码供参考，开发就变得简单；在数据层，二者都支持多种数据库，都非常优秀。3、安全生由于 」 A\\/A在．NET之后出来，借鉴了，NET优点，JAVA在运行时动态验证/．NET是静态全面验证，二者都非常优秀，不分上下。4、应用程序的部署， 」 2EE的部署相对来说较复杂，针对不同的系统要特别布置。5、可移植性，显然 」 2EE占优势，一次开发，到处运行。6、夕卜部支持： 」 2EE占优势，得到了很多厂家的支持，．NET只是微软一家。',
       category = '系统架构设计师', plan_date = @today + INTERVAL 13 DAY, status = 1, article_id = NULL
WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '架构学习卡片 13' OR title = '系统架构设计' OR plan_date = @today + INTERVAL 13 DAY);
INSERT INTO learn_card (bootcamp_id, title, summary, content, category, plan_date, est_minutes, status, order_num)
SELECT @archBc, '系统架构设计', '系统架构设计', '## 第 1 页

系统架构设计历年真题考情：本章节每年考察20分左右。第二版更新：第二版教材对应第7，8两章，是整个架构考试里最重要的章节，其内容不仅在选择题占大头，案例论文也是每年都考。本章节选择题，除了教材上有的架构基本概念、架构风格、DSSmABSD、质量属性和架构评估外，还涉及到了很多教材上没有的内容，如构件和连接件、中间件、构件开发等，这些内容在老版教材是有单独的章节，但是第二版教材已经都删除了，这里的话我们根据历年真题会做适当补充，大家遇到构件等真题不会也无需担心，趋势应该是慢慢不考了。软件架构概述软件架构风格软件架构复用DSSAABSD质量属性架构评估中间件技术1软件架构概述0从需求分析到软件设计之间的过渡过程称为软件架构。只要软件架构设计好了，整个软件就不会出现坍塌性的错误，即不会朋溃。0架构设计就是需求分配，将满足需求的职责分配到组件上0软件架构为软件系统提供了一个士构、行为和属性的高级抽象，由构件的描述、构件的相互作用（连接件）、指导构件集成的模式以及这些模式的约束成。0软件架构不仅指定了系统的组织结构和拓扑结构，并且显示了，、统需求和构件之间的对应关系提供了一些设计决策的基本原理。0解决好软件的复用、质量和维护问题，是研究软件架构的根本目的

## 第 2 页

1软件架构概述令软件架构设计包括提出架构模型，产生架构设计和进行设计评审等活动，是一个迭代的过程。架构设计主要关注软件组件的结构、属性和交互作用，并通过多种视图全面描述特定系统的架构0软件架构能够在设计变更相对容易的阶段，考虑系统结构的可选方案，便于技术人员与非技术人员就软件设计进行交互能够展现软件的结构、属性与内部交互关系0软件架构是项目干系人进行交流的手段，明确了对系统实现的约束条件，决定了开发和维护组织的组织结构，制约着系统的质量属性。0软件架构使推理和控制的更改更加简单，有助于循序渐进的原型设计，可以作为培训的基础。0软件架构是可传递和可复用的模型，通过研究软件架构可能预测软件的质量2·软件架构设计与生命周期1．需求分析阶段。需求分析和SA设计面临的是不同的对象：一个是问题空间力《疋解空间。从软件需求模型向SA模型的转换主要关注两个问题．如何根据需求模型构建SA模型。如何保证模型转换的可追踪性2，设计阶段。是SA研究关注的最早和最多的阶段，这一阶段的SA研究主要包括：SA模型的描述、SA模型的设计与分析方法，以及对SA设计经验的总结与复用等。有关SA模型描述的研究分为3个层次：SA的基本概念（构件和连接子）、体系结构描述语言ADL、SA模型的多视图表示。3，实现阶段。最初SA研究往往只关注较高层次的系统设计、描述和验证。为了有效实现SA设计向实现的转换，实现阶段的体系结构研究表现在以下几个方面。（1）研究基于SA的开发过程支持，如项目组织结构、配置管理等。（2）寻求从SA向实现过渡的途径，如将程序设计语言元素引入SA阶段、模型映射、构件组装、复用中间件平台等。（3）研究基于SA的测试技术4，构件组装阶段。在SA设计模型的指导下，可复用构件的组装可以在较高层次上实现系统，并能够提高系统实现的效率。在构件组装的过程中，SA设计模型起到了系统蓝图的作用。研究内容包括如下两个方面。

## 第 3 页

2·软件架构设计与生命周期（1）如何支持可复用构件的互联，即对SA设计模型中规约的连接子的实现提供支持。（2）在组装过程中，如何检测并消除体系结构失配问题在构件组装阶段的失配问题主要包括：由构件引起的失配、由连接子引起的失配、由于系统成分对全局体系结构的假设存在冲突弓丨起的失配等。5．部署阶段。SA对软件部署作用如下。（1）提供高层的体系结构视图来描述部署阶段的软硬件模型。（2）基于SA模型可以分析部署方案的质量属性，从而选择合理的部署方案。6，后开发阶段。是指软件部署安装之后的阶段。这一阶段的SA研究主要围绕维护、演化、复用等方面来进行。典型的研究方向包括动态软件体系结构、体系结构恢复与重建等。（1）动态软件体系结构。现实中的软亻牛具有动态性，体系结构会在运行时发生改变运行时变化包括两类：软件内部执行所导致的体系结构改变；软件系统夕卜部的请求对软件进行的重配置。包括两个部分的研究：体系结构设计阶段的支持、运行时刻基础设施的支持。体系结构恢复与重建。对于现有系统在开发时候没有考虑SA的情况，从这些系统中恢复或重购体系纟吉构。从已有的系统中获取体系纟吉构的重建方法分为4类，手工体系结构重建、工具支持的手工重建、通过查询语言来自动建立聚集、使用其他技术（如数据挖掘等）。3构件令构件是一个独立可交付的功能单元，外界通过接口访问思是供的服务令构件由一组通常需要同时部署的原子构件组成一个原子构件是一个模块和一组资源。原子构件是部署、版本控制和替换的基本单位。原子构件通常成组地部署，但是它也能够被单独部署。令构件和原子构件之间的区别在于，大多数原子构亻牛永远都不会被单独部署尽管它们可以被单独部署。相反，大多数原子构件都属于一个构件家族，一次部署往往涉及整个家族0一个模块是不带单独资源的原子构件令一个单独的包被编译成多个单独的类文件一一每个公共类都有一个。0模块是一组类和可能的非面向对象的结构体，比如过程或者函数。

## 第 4 页

33构件令构件的特性是：（1）独立部署单元（2）作为第三方的组装单元（3）没有（外部的）可见状态一个构件可以包含多个类元素，但是一个类元素只能属于一个构件将一个类拆分进行部署通常没什么意义。0对象的特性是：（1）一个实例单元，具有唯一的标志。（2）可能具有状态，此状态外部可见。（3）封装了自己的状态和行为构件令构件接口接口标准化是对接口中氵肖息的格式、模式和协议的标准化。它不是要丬妾口格式化为参数化操作的集合，而是关注输入输出的消息的标准化，它强调当机器在网络中互连时，标准的消息模式、格式、协议的重要性。0面向构件的编程(cop)关主于如何支持建立面向构件的解决方案 " 面向构件的编程需要下列基本的支持．一多态性（可替代陸）·一模块封装性（高层次信息的隐藏），一后期的绑定和装载（部署独立性），一安全陸（类型和模块安全性）。

## 第 5 页

31构件0构件技术就是利用某种编程手段，将一些人们所关心的，但又不便于让最终用户去直接操作的细节进行了封装，同时对各种业务逻辑规则进行了实现，用于处理用户的内部操作细节。目前，国际上常用的构件标准主要有三大流派：0EJB(EnterpriseJavaBean)规范由sun公司制定，有三种类型的EJB，分别是Bean(SessionBean)、实体Bean(EntityBean)*Q氵肖息马区动Bean(Message-drivenBean)应用中关踺的业务逻辑，创建基于构件的企业级应用程序EJB实现0COM、DCOM、COM+：COM是彳敖车欠么 \\ 司的。DCOM是COM的进一步扩展，具有位置独立性和语言无关性。coM+并不是coM的新版本，是coM的新发展或是更高层次的应用。0COBRA标准主要分为三个层次：对象请求代理、公共对象服务和公共设施最底层是对象请求代理oRB，规定了分布对象的定义（接口）和语言映射，实现对象间的通讯和互操作，是分布对象系统中的“软总线 " 在oRB之上定义了很多公共服务，可以提供诸如并发服务、名字服务、事务（交易）服务、安全服务等各种各样的服务；最上层的公共设施则定义了组件框架，提供可直接为业务对象使用的服务，规定业务对象有效协作所需的协定规则。软件架构风格0软件体系结构风格是描述某一特定应用领域中系统组织方式的惯用模式构风格定义一个系统家族，即一个架构定义、一个词汇表和一组约束。词汇表中包含一些构件和连接件类型，而这组约束指出系统是如何将这些构件和连接件组合起来的0架构风格反映了领域中众多系统所共有的结构和语义特性，并指导如何将各个模块和子系统有效地组纟只成一个完整的系统。对软件架构风格的研究和实践促进对设计的重用，一些经过实践证实的解决方案也可以可靠地用于解决新的问题。0架构设计的一个核心问题是能否达到架构级的软件复用0架构风格定义了用于描述系统的术语表和一组指导构建系统的规则。

## 第 6 页

11软件架构风格0数据流风格：面向数据流，按照一定的顺序从前向后执行程序，代表的风格有批处理序列、管道．过滤器令调用/返回风格．构件之间存在互相调用的关系，一般是显式的调用，代表的风格有主程序/子程序、面向对象、层次结构令独立构件风格：构件之间是互相独立的，不存在显式的调用关系，而是通过某个事件触发、异步的方式来执行，代表的风格有进程通信、事件驱动系统（隐式调用）0虚拟机风格，自定义了一套规则供使用者使用，使用者基于这个规则来开发构件，能够跨平台适配，代表的风格有解释器、基于规则的系统令仓库风格：以数据为中心，所有的操作都是围绕建立的数据中心进行的，代表的风格有数据库系统、超文本系统、黑板系统软件架构风格数据流风格令批处理序列：构件为一系列固定顺序的计算单元，构件之间只通过数据传递交互。每个处理步骤是一个独立的程序，每一步必须在其前一步结束后才能开始，数据必须是完整的，以整体的方式传递。0管道一过滤器：每个构件都有一组输入和输出，构件读取输入的数据流，经过内部处理，产生输出数据一个构件的输出作为后一个构件的输入，前后/丿山。数据流关联。过滤器就是构件，连接件就是管道。0早期编译器就是采用的这种架构，要一步一步处理的，均可考虑此架构风格。0二者区别在于批处理前后构件不一定有关联，并且是作为整体传递，即必须前一个执行完才能执行下一个。管道一过滤器是前一个输出作为后一个输入，前面执行到部分可以开始下一个的执行

## 第 7 页

11软件架构风格调用/返回风格0主程序/子程序：单线程控制，把问题划分为若干个处理步骤，构件即为主程序和子程序，子程序通常可合成为模块。过程调用作为交互机制，充当连接件的角色令面向对象：构件是对象，对象是抽象数据类型的实例。连接件即使对象间交互的方式对象是通过函数和过程的调用来交互的0层次结构：构件组成一个层次结构，连接件通过决定层间如何交互的协议来定义。每层为上一层提供服务，使用下一层的服务，只能见到与自己邻接的层。修改某一层，最多影响其相邻的两层通常只能影响上层0层次结构优点：1、支持基于可增加抽象层的设计，允许将一个复杂问题分解成一个增量步骤序列的实现2、不同的层次处于不同的抽象级别，越靠近底层，抽象级别越高3、由于每一层最多只影响两层，同时只要给相邻层提供相同的接口，允许每层用不同的方法实现，同样为软件复用提供了强大的支持0缺点．并不是每个系统都可以很容易的划分为分层的模式很难找到一个合适的、正确的层次抽象方法。软件架构风格独立构件风格0进程通信：构件是独立的进程，连接件是消息传递。构件通常是命名过程，消息传递的方式可以是点对点、异步或同步方式，以及远程过程（方法）调用等。令事件驱动系统（隐式调用）构件不直接调用一个过程，而是触发或广播一个或多个事件。构件中的过程在一个或多个事件中注册，当某个事件被触发时，系统自动调用在这个事件中注册的所有过程一 ^ 事件的触发就导致了另一个模块中的过程调用。这种风格中的构件是匿名的过程它们之间交互的连接件往往是以过程之间的隐式调用来实现的。令主要优点是为软件复用提供了强大的支持，为构件的维护和演化带来了方便；缺点是构件放弃了对系统计算的控制。

## 第 8 页

11软件架构风格虚拟机风格0解释器．通常包括一个完成解释工作的解释引擎、一个包含将被解释的代码的存储区、一个记录解释引擎当前工作状态的数据结构，以一个记录源代码被解释执行的进度的数据结构。具有解释器风格的软件中含有一个虚拟机，可以仿真硬件的执行过程和一些关踺应用，缺点是执行效率低0基于规则的系统：包括规则集、规则解释器、规则/数据选择器和工作内存般用在人工智能领域和中。软件架构风格仓库（数据共享）风格0数据库系统：构件主要有两大类，一类是中央共享数据源，保存当前系统的数据状态；另一类是多个独立处理单元，处理单元对数据元素进行操作。0黑板系统：包括知识源、黑板和控制三部分。知识源包括若干独立计算的不同单元，提供解决问题的知识。知识源响应黑板的变化，也只修改黑板；黑板是一个全局数据库，包含问题域解空间的全部状态，是知识源相互作用的唯一媒介；知识源响应是通过黑板状态的变化来控制的。黑板系统通常应用在对于解决问题没有确定性算法的软件中（信号处理、问题规划和编译器优化等）。0超文本系统：构件以网状链接方式相互连接，用户可以在构件之间进行按照人类的联想思维方式任意跳转到相关构件。是一种非线性的网状信息组织方法，它以节点为基本单位，链作为节点之间的联想式关联。通常应用在互联网领域。0现亻弋编译器的集成开发环境一般采用数据仓库（即以数据为中心的架构风格）架构风格进行开发，其中心数据就是程序的语氵去树。

## 第 9 页

11软件架构风格0闭环控制当软件被用来操亻乍一个物理系统时，软件与硬件之间可以粗略的表示为一个反馈循环这个反馈循环通过接受一定的输入，确定一系列的输出，最终使环境达到一个新的状态，适合于嵌入式系统，涉及连续的动作与状态。蛤定值比絞器给定直反懊量执行器以累统被控对象干扰控制器控制量执行器反环节以系统软件架构风格令C2体系结构风格可以概括为．通过连接件绑定在一起的按照一组规则运作的并行构件网络。C2风格中的系统组织规则如下．（1）系统中的构件和连接件都有一个顶部和一个底部构件的顶部应连接到某连接件的底部，构件的底部则应连接到某连接件的顶部而构件与构亻牛之间的直接连接是不允许的（3）一个连接件可以和任意数目的其它构件和连接件连接；（4）当两个连接件进行直接连接时，必须由其中一个的底部到另一个的顶部。诖接件恂件让接件让接件连接件连件连件构件

## 第 10 页

1软件架构风格架构风格名常考关键字及实例数据流·批处理传统编译器，每个阶段产生的数据流·管道．过滤器．，结果作为下一个阶段的输入，区别在于整体。调用/返回．主程序/子程序调用/返回．面向对象调用/返回·层次结构独立构亻 '' 卜进程通信事件触发推动动作，如程序语独立构件·事件驱动〈隐式调用）言的语法高亮、语法错误提示．，虚拟机．解释器自定义流程，按流程执行，规则随时改变，灵活定义，业务灵活组合、，虚拟机．规则系统机器人。仓库．数据库现代编译器的集成开发环境IDE，以数据为中心。仓库．超文本又称为数据共享风格、，仓库．黑板闭环．过程控制汽车巡航定速，空调温度调节，设定参数，并不断调整。风格构件和连接件、顶部和底部，。考试真题简介一个接一个，以整体为单位。一个接一个，前一个输出是后一个输入。显示调用，主程序直接调用子程序。对象是构件，通过对象调用封装的方法和属性。分层，每层最多影响其上下两层，有调用关系。进程间独立的消息传递，同步异步。不直接调用，通过事件驱动。解释自定义的规则，解释引擎、存储区、数据结构。规则集、规则解释器、选择器和工作内存，用于DSS和人工智能、专家系统。中央共享数据源，独立处理单元。网状链接，多用于互联网。语音识别、知识推理等问题复杂、解空间很大、求解过程不确定的这一类软件系统，黑板、知识源、控制。发出控制命令并接受反馈，循环往复达到平衡。通过连接件绑定在一起按照一组规则运作的并行构件网络，，软件架构风格是描述某一特定应用领域中系统组织方式的惯用模式。架构风格反映领域中众多系统所共有的结构和（），强调对架构（）的重用。A，语义特性B．功能需求c．质量属性D．业务规则A．分析．设计c．实现D．评估答案：A以下关于软件架构风格与系统性能的关系叙述中，错误的是（）。A．对于采用层次化架构风格的系统，划分的层次越多，系统的性能越差B．对于采用隐式调用架构风格的系统，可以通过处理函数的并发调用提高系统处理性能c．采用面向对象架构风格的系统，可以通过引入对象管理层提高系统性能D．对于采用解释器架构风格的系统，可以通过部分解释代码预先编译的方式提高系统性能解析：引入对象管理层不但不能提高性能，反而会降低系统性能。这个道理与分层模型中增加层次是一样的。

## 第 11 页

考试真题某公司拟开发一个v | 里系统，系统需要根据不同商场活动，不定期更新v甲会员的审核标准和折扣系统。针对上述需求，采用（）架构风格最为合适。A，规则系统B过程控制c．分层D.管道一过滤器答案A解析：根据题目的意思，拟开发的v | p管理系统中v | p会员审核标准要能随时改变，灵活定义。在这方面虚拟机风格最为擅长，而属于虚拟机风格的只有A选项。（）架构风格可以概括为通过连接件绑定在一起按照一组规则运作的并行构件。A，C2B，黑板系统c．规则系统D.虚拟机考试真题某公司拟为某种新型可编程机器人开发相应的编译器。该编译过程包括词法分析、语法分析、语义分析和代码生成四个阶段，每个阶段产生的结果作为下一个阶段的输入，且需独立存储。针对上述描述，该集成开发环境应采用（）架构风格最为合适。A，管道一过滤器B．数据仓储c．主程序一子程序答案：AD．解释器解析： " 每个阶段产生的结果作为下一个阶段的输入 " 是典型的数据流架构风格的特点，选项中，仅有管道一过滤器属于这种风格。某企业内部现有的主要业务功能已封装成为web服务。为了拓展业务范围，需要将现有的业务功能进行多种组合，形成新的业务功能。针对业务灵活组合这一要求，采用0架构风格最为合适。A．规则系统B．面向对象c黑板D.解释器答案．D解析：根据题意，要求对业务功能灵活组合形成新的业务功能，就是有自定义类型的业务。自定义的业务能正常执行，需要有虚扌以机架构的支撑。目前备选答案中A与D都是虚拟机风格。而A主要适合于专家系统，所以应选D。

## 第 12 页

层次架构风格韉人出啹表亍层SQL请丰开 〔 ·执行头LNL谲绍束戩退层22业务处理溝下和业务处理所的生部 ^ 啹金处理束啹登/更新/读99溝据昃/更祈/读嗰的结里0两层C/S架构：客户端和服务器都有处理功能，现在已经不常用，原因有：开发成本较高、客户端程序设计复杂、信息内容和形式单一、用户界面风格不一软件移植困难、软件维护和升级困难、新技术不能轻易应用、安全性问题、服务器端压力大难以复用。业务处理开鮐韭务处理和业务处理所需金邰入骸据出骸据NL请丰开始0S执行．请中缌萆据层层次架构风格金部处理中哐存型溝务处理结中北务处伴业务处理开据存取中业务处理结束据亨取稃务处理开业处结中业务，程序务处理开哐存取溝务处结束0存程序的层0三层C/S架构：将处理功能独立出来，表示层和数据层都变得简单。表示层在客户机上，功能层在应用服务器上，数据层在数据库服务器上。即将两层C/S架构中的数据从服务器中独立出来了。其优点下面四点：令各层在逻辑上保持相对独立，整个系统的逻辑结构更为清晰，能提高系统和软件的可维护性和可扩展性；0允许灵活有效的选用相应的平台和硬件系统具有良好的可升级性和开放性；各层也可以选择各自最适合的开发语0各层可以并行开发0功能层有效的隔离表示层与数据层，为严格的安全管理奠定了坚实的基础，整个系统的管理层次也更加合理和可控制。令三层C/S架构设计的关键在于各层之间的通信效率，要慎重考虑三层间的通信方法、通信频度和数据量，否则即使分配给各层的硬件能力很强，性能也不高。

## 第 13 页

22层次架构风格0三层B/S架构是三层C/S架构的变种，将客户端变为用户客户端上的浏览器，将应用服务器变为网络上的WEB服务器，又称为0客户端架构虽然不用开发客户端，但有很多0B/S架构缺乏对动态页面的支持能力，没有集成有效的数据库处理功能；令安全难以控制；令在数据查询等响应速度上，要远远低于C/S架构；0数据提交一般以页面为单位，数据的动态交互性不强，不利于OLTP应用。0混合架构风格内外有别模型：企业内部使用C/S，外部人员访问使用B/SO查改有别模型：采用B/S查询，采用C/S修改。混合架构实现困难，且成本高。层次架构风格富互联网应用R | A0弥补三层B/S架构存在的问题，R丨A是一种用户接口，比用HTML实现的接口更加健壮，且有可视化内容，本质还是网站模式，其优点如下：0R丨A结合了C/S架构反应速度快、交互性强的优点与B/S架构传播范围广及容易传播的特性，0R《A简化并改进了B/S架构的用户交互0数据能够被缓存在客户端，从而可以实现一个比基于HTML的响应速度更快且数据往返于服务器的次数更少的用户界面。0本质还是0客户端，借助于高速网速实现必要插件在本地的快速缓存，增强页面对动态页面的支持能力，典型的如小程序。

## 第 14 页

2层次架构风格MVC架构（1）控制器(controller)：是应用程序中处理用户交互的部分。通常控制器负责从视图读取数据，控制用户输入，并向模型发送数据。（2）模型(Model)：是应用程序中用于处理应用程序数据逻辑的部分。通常模型对象负责在数据库中存取数据。模型表示业务数据和业务逻辑。（3）视图(View)：是应用程序中处理数据显示的部分。通常视图是依据模型数据创建的。是用户看到并与之交互的界面。视图向用户显示相关的数据，并能接收用户的输入数据，但是它并不进行任何实际的业务处理．ViewController层次架构风格ModelViewPresenter2ModelMVP：MVP是扌巴MVC中的controller换成了presenter（呈现），目的就由Presenter充当桥梁，做到是为了完全切断 \\/iew跟M。de之间的联系View一Mode之间通信的完全隔离。M\\/P特点：1、M、v、p之间双向通信。2、View与不通信，都通过presenter传递。presenter完全扌巴Model$QView进行了分离，主要的程序逻辑在presenter里实现。3、View非常薄，不部署任何业务逻辑，称为 " 被动视图 " (PassiveView)，即没有任何主动性，而常厚，所有逻辑都部署在那里。4、presenter与具体的View是没有直接关联的，而是通过定义好的接口进行交互，从而使得在变更View时候可以保持Presenter的不变，这样就可以重用。

## 第 15 页

2View1ViewModel3层次架构风格ModelMVVM：MvvM模式和MVC模式类似，主要目的是分离视图(View)和模型(Model)，有几大优点．1、低耦合，视图(View)可以独立于M。de丨变化和修改，一个ViewModelöJ以绑定到不同的 " View" 上，当View变化的时候M。de可以不变，当M。de | 变化的时候View也可以不变。2、可重用性，可以扌巴一些视图逻辑放在一个ViewM。de | 里面，让很多view重用这段视图逻辑。3、独立开发，开发人员可以专注于业务逻辑和数据的开发(ViewModel)，设计人员可以专注于页面设计。4、可测试，界面向来是比较难于测试的，而现在测试可以针对ViewModel来写。面向服务的架构风格0SOA是一种粗粒度、松耦合服务架构，服务之间通过简单、精确定义接口进行通信，不涉及底层编程接口和通信模型。令在SOA中，服务是一种为了满足某项业务需求的操作、规则等的逻辑组合它包含一系列有序活动的交互，为实现用户目标提供支持。0SOA并不仅仅是一种开发方法，还具有管理上的优占管理员可直接管理开发人员所构建的相同服务。多个服务通过企业服务总线提出服务请求，由应用管理来进行处理，如下．应配置服务1簸务2典型的SOA结构鈍的冯就趵同的支坌和喜瑶处理0处应用管理评服务4服务5历过留系的atfi服务3服务总线（ESB）服务6单个服务内部结构

## 第 16 页

33面向服务的架构风格0实施SOA的关健目标是实现企业阡资产重用的最大化，在实施SOA过程中要牢记以下特征．可从企业外部访问、随时可用（服务请求能被及时响应）、粗粒度接口（粗粒度提供一项特定的业务功能，而细粒度服务代表了技术构件方法）、服务分级、松散耦合（服务提供者和服务使用者分离）、可重用的服务及服务接口设计里、标准化的接口(WSDL、SOAP、 × ML是核心）、支持各种消息模式、精确定义的服务接口0从基于对象到基于构件再到基于服务，架构越来越松散耦合，粒度越来越粗，接口越来越标准令基于服务的构件与传统构件的区别有四点：服务构件粗粒度，传统构件细粒度居多，服务构件的接口是标准的，主要是WSDL接口，而传统构件常以具体AP | 形式出服务构件的实现与语言是无关的，而传统构件常绑定某种特定的语言；服务构件可以通过构件容器提供QoS的服务，而传统构件完全由程序代码直接控制。面向服务的架构风格SOA中应用的关漣技术如下表。功能发现服务描述服务消息格式层编码格式层传输协议层UDDI&DISCOWSDLSXMLSchemaSOAP、RESTXML（DOM，SAX）HTTP、TCP/IP、SMTP等UDDI：是一套基于WEB的、分布式的、为WebService提亻共的、信息注册中心的实现标准规范，同时也包含一组使企业能将自身提供的webService注册，以使别的企业能够发现的访问协议的实现标准，用于WEB服务注册统一描述、发现及集成WSDL(Webservice描述语言）将web服务描述定义为一组服务访问点，凵户端可以通过这些服务访问点对包含面向文档信息或面向过程调用的服务进行访问（类似远程调用），用于描述服务0SOAP（简单对象访问协议）：是用于交换XML编码信息的轻量级协议，用于传递信息0XML（可扩展标记语言）：是WebService平台中表示数据的基本格式，用于数据交换

## 第 17 页

面向服务的架构风格令WEBService服务请求者APPAppAPP服务注册中心APPESBApp3务描述3服务滿述服务提供者、服务注册中心（中介，提供交易平台，可有可无）、服务请求者。服务提供者将服务描述发布到服务注册中心，供服务请求者查找，查找到后，服务请求者将绑定查找结果。如图令服务注册表应用开发者（服务提供者）在注册表中公布服务1服务注册的功能。（2）服务位置．服务使用者（服务应用开发者），帮助他们查询注册服务，寻找符合自身要求的服务。服务绑定服务使用者利用检索到的服务接口来编与代码，所编写的代码将与注册的服务绑定，调用注册的服务，以及与它们实现互动。面向服务的架构风格APPAPPAPP0企业服务总线ESB：简单来说是一根管道，用来连接各个服务节点。ESB的存在是为了集成基于不同协议的不同服务，ESB做了消息的转化、解释以及路由的工作，以此来让不同的服务互联互通0包括：客户端（服务请求者）、基础架构服务（中间件）、核心集成服务（提供服务）0ESB特点：1、SOA的一种实现方式，ESB在面向服务的架构中起到的是总线作用将各种服务进行连接与整合2、描述服务的元数据和服务注册管理3、在服务请求者和提供者之间传递数据，以及对这些数据进行转换的能力，并支持由实践中总结出来的一些模式如同步模式、异步模式等；发现、路由、匹配和选择的能力，以支持服务之间的动态交互，解耦服务请4、求者和服务提供者。高级一些的能力，包括对安全的支持、服务质量保证、可管理性和负载平衡等。

## 第 18 页

考试真题面向服务系统构建过程中，（）用于实现web服务的远程调用，务组织成一个复杂的有机应用。A．UDDI(UniversalDescription,Discoveryandlntegration）B.WSDL(WebServiceDescriptionLanguage)C.SOAP(SimpleObjectAccessProtocol)D.BPEL(BusinessProcessExecutionLanguage)A．UDDI(UniversalDescription,Discoveryandlntegration）B.WSDL(WebServiceDescriptionLanguage)C.SOAP(SimpleObjectAccessProtocol)D.BPEL(BusinessProcessExecutionLanguage)答案：c（）用来将分散的、功能单一的web服解析：UDDI(UniversalDescription，Discovery&lntegration)，UDD | 用于web服务注册和服务查找，WSDL(webserviceDescriptionLanguage)，WSDL用于描述web服务的接口和操作功能；SOAP(Simple，SOAP为建立web服务和服务请求之间的通信提供支持。ObjectAccessProtocol)BPEL(BusinessProcessExecutionLanguageFOrWebServices)翻讠兰成中文的意，思是面向Web月反务的业务流程执行语言，也有的文献简与成BPEL4WS，它是一种使用b服务定义和执行业务流程的语言。使用BPEL,用户可以通过组合、编排和协调web服务自上而下地实现面向服务的体系结构（SOA）。BPEL扌是供了一种相对简单易懂的方法，可将多个web服务组合到一个新的复合服务（称作业务流程）中。1·软件架构复用令软件产品线是指一组软件密集型系统，它们共享一个公共的、可管理的特性集，满足某个特定市场或任务的具体需要，是以规定的方式用公共的核心资产集成开发出来的。即围绕核心资产库进行管理、复用、集成新的系统。令软件架构复用的类型包括机会复用和系统复用。机会复用是指开发过程中，只要发现有可复用的资产，就对其进行复用。系统复用是指在开发之前，就要进行规划，以决定哪些需要复用。令可复用的资产包括：需求、架构设计、元素、建模与分析、测试、项目规划、过程方法和工具、人、样本系统、缺陷消除。令复用的基本过程主要包括3个阶段：首先构造/获取可复用的软件资产，其次管理这些资产（构件库），最后针对特定的需求，从这些资产中选择可复用的部分，以开发满足需求的应用系统

## 第 19 页

22特定领域软件架构+DSSA就是专用于一类特定类型的任务（领域）的、在整个领域中能有效地使用的、为成功构造应用系统限定了标准的组合结构的软件构件的集合0DSSA就是一个特定的问题领域中支持一组应用的领域模型、参考需求、参考架构等组成的开发基础，其目标就是支持在一个特定领域中多个应用的生成0垂直域：在一个特定领域中的通用的软件架构，是一个完整的架构0水平域：在多个不同的特定领域之间的相同的部分的小工具（如购物和教育都有收费系统，收费系统即是水平域）。特定领域软件架构令DSSA的三个基本活动这个阶段的主要目标是获得领域模型（领域需求）识另刂信息源领域分析即整个领域工程过程中信息的来源，可能的信息源包括现存系统、技术文献、问题域和系统开发的专家、用户调查和市场分析、领域演化的历史记录等，在此基础上就可以分析领域中系统的需求，确定哪些需求是领域中的系统广泛共享的，从而建立领域模型这个阶段的目标是获得DSSA。DSSA描述在领域模型中表示的需求领域设计它不是单个系统的表示，而是能够适应领域中多个系统的需求的的解决方案一个高层次的十。建立了领域模型之后，就可以派生出满足这些被建模的领域需求DSSAO领域实现·这个阶段的主要目标是依据领域模型和DSSA开发和组织可重用信息这些可重用信息可能是从现有系统中提取得到，也可能需要通过新的开发得到。

## 第 20 页

2定义领域特定的元素．建立领域的字典，归纳领域中的术语，识别出领域中相特定领域软件架构20参与DSSA的四种角色人员领域专家包括该领域中系统的有经验的用户、从事该领域中系统的需求分析、设计、实现以及项目里的有经验的软件工程师等。提供关于领域中系统的需求规约和实现的知识，帮助组织规范的、一致的领域字典，帮助选择样本系统作为领域工程的依据，复审领域模型、DSSA等领域工程产品，等等。领域分析人员由有知识工程背景的有经验的系统分析员来担任。控制整个领域分析过程，进行知识获取，将获取的知识组织到领域模型中。领域设计人员由有经验的软件设计人员来担任。根据领域模型和现有系统开发出DSSA,并对DSSA的准确性和一致性进行验证。领域实现人员·由有经验的程序设计人员来担任。根据领域模型和DSSA，开发构件。特定领域软件架构0建立DSSA的过程定义领域范围·领域中的应用要满足用户一系列的需求。同和不相同的元素。定义领域特定的设计和实现需求的约束识别领域中的所有约束，这些约束对领域的设计和实现会造成什么后果。定义领域模型和架构：产生一般的架构，并描述其构件说明。产生、搜集可复用的产品单元·为DSSA增加复用构件，使可用于新的系统。以上过程是并发的、递归的、反复的、螺旋型的。

## 第 21 页

2特定领域软件架构三层次模型领域开发环境：领域架构师决定核心架构，产出参考结构、参考需求、架构、领域模型、开发工具0领域特定的应用开发环境．应用工程师根据具体环境来将核心架构实例化。令应用执行环境操作员实现实例化后的架构。领域榘构师应用工程师揉作员考试真题领域开发环境领域特定的应用开发环境实例化的架构应用执行环境DSSA是在一个特定应用领域中为一组应用提供组织结构参考的软件体系结构，参与DSSA的人员可以划分为4种角色，包括领域专家、领域设计人员、领域实现人员和（），其基本活动包括领域分析、领域设计和（）。A，领域测试人员A．领域建模答案：CB．领域顾问B．架构设计c．领域分析师c．领域实现D．领域经理D．领域评亻古特定领域软件架构(DomainSpecificsoftwareArchitecture,DSSA)以一个特定问题领域为对象，形成由领域参考模型，参考需求，0等组成的开发基础架构，支持一个特定领域中多个应用的生成。DSSA的基本活动包括领域分析、领域设计和领域实现。其中领域分析的主要目的是获得0，从而描述领域中系统之间共同的需求，即领域需求；领域设计的主要目标是获得0，从而描述领域模型中表示需求的解决方案；领域实现的主要目标是开发和组织可重用信息，并实现基础软件架构。A，参考设计B．参考规约A．领域边界B．领域信息c．参考架构c，领域对象D．参考实现D．领域模型A．特点领域软件需求B，特定领域软件架构c．特定领域软件设计模型D．特定领域软件重用模型凵木·

## 第 22 页

3基于架构的软件开发+ABSD方法是架构驱动，强调由业务、质量和功能需求的组合驱动架构设计它强调采用视角和视图来描述软件架构，采用用例和质量属性场景来描述需求进一步来说，用例描述的是功能需求，质量属性场景描述的是质量需求（或侧重于非功能需求）。0使用ABSD方法，设计活动可以从项目总体功能框架明确就开始这意味着需求获取和分析还没有完成，就开始了软件设计。0ABSD方法有三个基础。第一个基础是功能的分解，使用已有的基于模块的内聚和耦合技术；第二个基础是通过选择架构风格来实现质量和业务需求，第三个基础是软件模板的使用，软件模板利用了一些软件系统的结构。0ABSD方法是递归的，且迭代的每一个步骤都是清晰定义的。因此，不管设计是否完成，架构总是清晰的，有助于降低架构设计的随意性。3基于架构的软件开发0基于架构的软件开发过程可分为下列六步：体系结构需求体系结构设计体系结构文档化钵系结构复审钵系结构实砚体系结构濱化0：N

## 第 23 页

33基于架构的软件开发（1）架构需求：重在掌握标识构件的三步，如下左图。（2）架构设计：将需求阶段的标识构件映射成构件，进行分析，如下右图。（3）架构（体系结构）文档化：主要产出两种文档，即架构（体系结构）规格说明，测试架构（体系结构）需求的质量设讠兑明书。文档是至关重要的，是所有人员通信的手段，关系开发的成败。需求获取生成类图对类进行分鉬把打包成构件需求评市构过程构过程基于架构的软件开发提出架构黑映射构件分析构件相互作用产生架构设计评审（4）架构复审：由夕卜部人员（独立于开发组织之夕卜的人，如用户代表和领域专家等）参加的复审，复审架构是否满足需求，质量问题，构件划分合理性等。若复审不过，则返回架构设计阶段进行重新设计、文档化，再复审。（5）架构实现：用实体来显示出架构。实现构件，构件组装成系统，如下左图：（6）架构演化：对架构进行改变，按需求增删构件，使架构可复用，如下右图：复雨后的皇档化的和分斬与设让樗濱化构现过程构化过程O:N丰变化矣聖濱化计划更新构件的相互作用构僻蛆与瀏斌濱化后的架和

## 第 24 页

考试真题用（）来描述质量需求。在基于体系结构的软亻牛设计方法中，采用（）来描述软件架构，采用（）来描述功能需求，采c，构件和类图c，用例c．质量场景A．类图和序列图A．类图A，连接件答案：BB，视角与视图B，视角B．用例D．构件与功能D．质量场景D．质量属性体系结构文档化有助于辅助系统分析人员和程序员去实现体系结构。体系结构文档化过程的主要输出包括（）。A．体系结构规格说明、测试体系结构需求的质量设计说明书B．质量属性说明书、体系结构描述c．体系结构规格说明、软件功能需求说明D．多视图体系结构模型、体系结构验证说明答案：A软件系统的质量属性令可以将软件系统的质量属性分为开发期质量属性和运行期质量属性2个部分。1．开发期质量属性主要指在软件开发阶段所关注的质量属性，主要包含6个方面。（1）易理解性：指设计被开发人员理解的难易程度。（2）可扩展性：软件因适应新需求或需求变化而增加新功能的能力，也称为灵活性。（3）可重用性：指重用软件系统或某一部分的难易程度。（4）可测试性：对软件测试以证明其满足需求规范的难易程度。（5）可维护性：当需要修改缺陷、增加功能、提高质量属性时，识别修改点并实施修改的难易程度。（6）可移植性：将软件系统从一个运行环境转移到另一个不同的运行环境的难易程度。2．运行期质量属性主要指在软件运行阶段所关注的质量属性，主要包含7个方面。（1）性能：性能是指软件系统及时提供相应服务的能力，如速度、吞吐量和容量等的要求。（2）安全生指软件系统同时兼顾向合法用户提供服务，以及阻止非授权使用的能力。（3）可伸缩性：指当用户数和数据量增加时，软件系统维持高服务质量的能力。例如，通过增加服务器来提高能力。（4）互操作性：指本软件系统与其亻也系统交换数据和相互调用服务的难易程度。（5）可靠性：软件系统在一定的时间内持续无故障运行的能力。（6）可用性．指系统在一定时间内正常工作的时间所占的比例。可用性会受到系统错误，恶意攻击，高负载等问题的影响。（7）鲁棒性：是指软件系统在非正常情况（如用户进行了非法操作、相关的软硬件系统发生了故障等）下仍能够正常运行的能力，也称健壮或容错性。

## 第 25 页

44软件架构评估0质量属性1、性能：指系统的响应能力，即要经过多长时间才能对某个事件做出响应，或者在某段时间内系统所能处理的事件的个数。如响应时间、吞吐量设计策略：优先级队列、增加计算资源、减少计算开销、引入并发机制、采用资源调度2、可靠性：是软件系统在应用或系统错误面前，在意夕卜或错误使用的情况下维持软件系统的功能特性的基本能力。如MTTF、MTBF、MTTR设计策略．心跳、Ping/Echo、冗余、选举3、可用性：是系统能够正常运行的时间比例，经常用两次故障之间的时间长度或在出现故障时系统能够恢复正常的速度来表示。如故障间隔时间设计策略：心跳、Ping/Echo、冗余、选举4、安全生是指系统在向合法用户提供服务的同时能够阻止非授权用户使用的企图或拒绝服务的能力。如保密性、完整性、不可抵赖性、可控设计策略：入侵检测、用户认证、用户授杈、追踪审计软件架构评估5、可修改性：指能够快速的以较高的性能亻介格比对系统进行变更的能力。通常以某些具体的变更为基准，通过考察这些变更的代价衡量。设计策略接口一实现分类、抽象、信息隐藏6、功能性：是系统所能完成所期望的工作的能力一项任务的完成需要系统中许多或大多数构件的相互协作。7、可变性：指体系结构经扩充或变更而成为新体系结构的能力。这种新体系结构应该符合预先定义的规则，在某些具体方面不同于原有的体系结构。当要将某个体系结构作为一系列相关产品的基础时，可变性是很重要的。8、互操作生作为系统组成部分的软件不是独立存在的，经常与其他系统或自身环境相互作用。为了支持互操作性，软件体系结构必须为外部可视的功能特性和数据结构提供精心设计的软件入口。程序和用其他编程语言编写的软件系统的交互作用就是互操作性的问题，也影响应用的软件体系结构。

## 第 26 页

软件系统的质量属性0质量属性场景是一种面向特定质量属性的需求。它由6部分纟且成．．刺激源(source)：这是某个生成该刺激的实体（人、计算机系统或者任何其他刺激器）。·刺激(Stimulus)：该刺激是当刺激到达系统时需要考虑的条件环境(Environment)：该刺激在某些条件内发生。当激励发生时，系统可能处于过载、运行或者其他肩况。．制品(Artifact)：某个制品被激励。这可能是整个系统，也可能是系统的一部分。·响应(Response)：该响应是在激励到达后所采取的行动．响应度量(Measurement)：当响应发生时，应当能够以某种方式对其进行度量以对需求进行测试。可修改性质量属性场景描述实例：场景要素刺激源刺激环境制品响应可能的情况最终用户、开发人员、系统管理员希望增加、删除、修改、改变功能、质量属性、容量等系统设计时、编译时、构建时、运行时系统用户界面、平台、环境或与目标系统交互的系统查找架构中需要修改的位置，进行修改且不会影响其他功能·对所做的修改进行测试，部署所做的修改根据所影响元素的数量度量的成本、努力、资金；该修改对其他功能或质量属性所造成影响应度量4响的程度软件架构评估0敏感点：是指为了实现某种特定的质量属性一个或多个构件所具有的特性。0权衡点：是影响多个质量属性的特性，是多个质量属性的敏感点。令风险点与非风险点不是以标准专业术语形式出现的，只是一个常规概念，即可能引起风险的因素，可称为风险点。某个做法如果有隐患，有可能导致一些问题，则为风险点；而如果某件事是可行的可接受的，则为非风险点令软件架构评估在架构设计之后，系统设计之前，因此与设计、实现、测试都没有关系。评估的目的是为了评估所采用的架构是否能解决软件系统需求但不是单纯的确定是否满足需求。

## 第 27 页

4软件架构评估三种常用的评估方式0基于调查问卷（检查表）的方式类似于需求获取中的问卷调查方式，只不过是架构方面的问卷，要求评估人员对领域熟悉。令基于度量的方式．制定一定量指标来度量架构，如代码行数等。要制定质量属性和度量纟吉果之间的映射，要求评估人员对架构熟悉。0基于场景的方式：主要方法。首先要确定应用领域的功能和软件架构的结构之间的映射，然后要设计用于体现待评估质量属性的场景（即4+1视图中的场景），最后分析软件架构对场景的支持程度。要求评估人员即对领域熟悉，也对架构熟悉。从三个方面对场景进行设计．刺激（事件）；环境（事件发生的环境）；响应（架构响应刺激的过程）调查间卷或检青表评估方式通用性评估者对架的了解程度实施段客观性软件架构评估0基于场景的架构分析方法SAAM调查间卷通用粗略了解早主观检查表特定领无阳制中场景定系统中等了解较主观度量通用或持定领域确了解较客观SAAM是一种非功能质量属性的架构分析方法，是早形成文档并得到广泛应用的软件架构分析方法。0特定目标。SAAM的目标是对描述应用程序属性的文档，验证基本的架构假设和原则。0质量属性。这一方法的基本特点是把任何形式的质量属性都具体化为场景，但可修改性是SAAM分析的主要质量属性。0架构描述。SAAM用于架构的最后版本，但早于详细设计。架构的描述形式应当被所有参与者理解。0功能、结构和分配被定义为描述架构的3个主要方面。0方法活动。SAAM的主要输入是问题描述、需求声明和架构描述。下图描绘了SAAM分析活动的相关输入及评估过程。包括5个步骤，即场景开发、架构描述、单个场景评估、场景交互和总体评估问题描述需求分析需求说明SAAM体系结构设计体系结构描述场景迭代场景开发单个场景评估场景交互评估单个体系结构评估体系结构描述ORI总体评估：比较多个体系结构

## 第 28 页

4评估小组负责人：评估方氵去首席刊的勾软件架构评估方洙描述业务动机确定架方法占小组、设计小组、管理人员和客户代表：生成质發属性效用树1分项目决策者业务角度勾十师评估小组勾十师项目干系人．投票评估小组负责人：评估方4分析架方法《讨论场置和对场景分级分析榘构方法藉评估结果软件架构评估0架构权衡分析法ATAM，让架构师参与者明确如何权衡多个质量目标有评亻古小组、项目决策者和其他项目相关人。0ATAM被分为四个主要的活动领域，分别是场景和需求收集、体系结构视图和场景实现、属性模型构造和分析、折中。整个评估过程强调以属性作为架构评估的核心概念。主要针对能、可用性、安全和可修改性，在系统开发之前，对这些质量属性进行评价和折中。0成本效益分析法CBAM，用来对架构建立的成本来进行设计和建模，让决策者根据投资收益率来选择合适的架构可以看做对ATAM的补充，在ATAM确定质量合理的基础上，再对效益进行分析。有下列步骤．0整理场景（确定场景，并确定优先级，选择三分之一优先级最高的场景进行分析），0对场景进行细化（对每个场景详细分析，确定最好、最坏的情况），0确定场景的优先级（项目干系人对场景投票，根据投票结果确定优先级），0分配效用（对场景响应级另刂确定效用表，建立策略、场景、响应级别的表0形成 " 策略一场景一响应级别的对应关系 " 0确定期望的质量属性响应级别的效用（根据效用表确定所对应的具体场景的效用表），0计算各架构策略的总收益；0根据受成本限制影响的投资报酬率选择架构策略（估算成本，用上一步的收益减去成本，得出收益，并选择收益最高的架构策略）。

## 第 29 页

4·软件架构评估0其他评估方法（仅了解）SAEM方法。将软件架构看作一个最终产品以及设计过程中的一个中间产品，从外部质量属性1．内部质量属性两个角度来阐述它的评估模型，旨在为软件架构的质量评估创建一个基础框架。而内高瞩性指开发者决定的质量属性。该软件架构评估模型0外部属性指用户定义的质量属性包含以下几个流程。（1）对待评估的质量属性进行规约建模（2）为夕卜立阝和内部的质量属性创建度量准则，先从评估目的（如软件架构比较、最终产品的质量预测），评估角度（如开发者、用户、维护者），评亻古环境（架构作为最终产品或设计中间产品）出发来定义架构评估的目标，再根据目标相关的属性来提出问题，然后回答每个问题并提出相应的度量准则。（3）评估质量属性，包括数据收集、度量和结果分析3个活动。。疋种用来表达和使用定性知识以辅助架构的定性评估。该方法来源于人工智能，2SAABNet方．法允许不确定、不完整矩识的推理。该方法使用BBN来表示和使用开发过程中的知识，包含定性和定量的描述，其中定性的描述是所有结点的图，定量的描述是每个纟吉点状态相关的条件概率。其中的变量可分为3类，即架构质量属性变量（如可维护性、灵活性等）、质量属性的度量准则变量（如容错性、响应性等）和架构特征变量（如继承深度、编程语言等），高层抽象的质量属性变量分解为低层抽象的度量准则变量，度量准则变量则分解为更低层抽象的架构特征变量。4·软件架构评估3.SACMM方法。是一种软件架构修改的度量方法。4.SASAM方法。通过对预期架构（架构设计阶段的相关描述材料）和实际架构（源代码中执行的架构）进行映射和比较来静态地评估软件架构5.ALRRA方法。是一种软件架构可靠性风险评估方法，该方法使用动态复杂度准则和动态耦合度准则来定义组件和连接件的复杂性因素，其中，动态复杂度准则在某个场景的执行中分析组件的动态行为来度量组件的复杂生动态耦合度准则在某个场景的执行中分析连接件的消息传递协议来度量连接件的复杂性。利用失效模式和影响分析(FMEA)技术。6.AHP（层次分析法）方法。是对定性问题进行定量分析的一种简便、灵活而又实用的多准则决策方法。AHP方法的特点是扌巴复杂问题中的各种因素通过划分为相联系的有序层次使之条理化，并在一般情况下通过两两对比，根据一定客观现实的主观判断结构，把专家意见和分析者的客观判断结果直接、有效地结合起来，将一定层次上元素的某些重要性进行定量描述，之后利用数学方法计算反映每一层次元素的相对重要性次序的权值，并最后通过所有层次之间的总排序计算所有元素的相对权重及对权重进行排序。7 ℃ OSM ℃ +UML方法。基于度量模型来评估软件架构可维护性的方法。针对不同表达方式的软件架构，采用统一的软亻牛度量COSM ℃ 方法来进行度量和评估。该方法主要是为了辅助分析软件架构的演化方案是否可行，并在开源软件DCMMS的软件架构IJML组件图上得以验证。

## 第 30 页

考试真题某公司欲开发一个在线交易网站，在架构设计阶段，公司的架构师识别出3个核心质量属性场景其中 " 网站正常运行时，用户发起的交易请求应该在3秒内完成 " 主要与伟8）质量属性相关，通常可采用（59）架构策略实现该属性； " 在线交易主站宕机后，能够在3秒内自动切换至备用站点并恢复正常运行 " 主要与（60）质量属性相关，通常可采用（61）架构策略实现该属性； " 系统应该具备一定的安全保护措施，从而能够抵挡恶意的入侵破坏行为，并对所有针对网站的攻击行为进行报警和记录 " 主要与（62）质量属性相关，通常可采用（63）架构策略实现该属性。（62）（58）A．可用性（59）A．抽象接口（60）A．可测试性（61）A．记录/回放A．可用性（63）A·追踪审计B信息隐藏B，易用性B.操作串行化B.安全性B.Ping/Ech0（58）B（59）D（60）c（61）c（62）B（63）Ac.易用性c.主动冗余c.可用性c心跳c.可测试性c，选举考试真题D.可修改性D.资源调度D.互操作D.增加计算资源D.可修改性D.维护现有接口架构权衡分析方法(ArchitectureTradeoffAnalysisMethod,ATAM)是一种系统架构评估方法，主要在系统开发之前，针对陸能、（57）、安全和可修改性等质量属性进行评亻介和折中。ATAM可以分为4个主要的活动阶段，包括需求收集、（58）描述、属性模型构造和分析、架构决策与折中，整个评估过程强调以（59）作为架构评估的核心概念。某软件公司采用ATAM进行软件架构评估，在评估过程中识别出了多个关于质量属性的描述。其中，“系统在进行文亻牛保存操作时，应该与windows系统的操作方式保扌寺一致，主要与（60）质量属性相关：“系统应该提供一个开放的AP | 接口，支持远程对系统的行为进行控制与调试，主要与（61）质量属性相关。在识别出上述描述后，通常采用（62）对质量属性的描述进行刻画与排序。在评估过程中，（63）是一个会影响多个质量属性的架构设计决策。（57）A．可测试性（58）A．架构视图（59）A·用例（60）A．可测试性（61）A．可测试性B．可移植性B，架构排序B，视图B·互操作性B，互操作性c．可用性c，架构风格c，属性c．可移植性c，可移植性（62）A．期望管理矩阵B．决策表c．优先队列（63）A．风险点B．决策点c．权衡点答案：（57）c（58）A（59）c（60）D（61）A（62）D（63）D．易用性D架构策略D．模型D．易用性D，易用性D效用树D．敏感点

## 第 31 页

11中间件技术令中间件：在一个分布式系统环境中处于操作系统和应用程序之间的软件，可以在不同的技术之间共享资源，将不同的操作系统、数据库、异构的网络环境以及若干应用结合成一个有机的协同工作整体0中间件位于客户机/服务器的操作系统之上管理计算机资源和网络通信，有如下特点（1）中间件是一类软件，而非一种软件；（2）中间亻牛不仅仅实现互连，还要实现应用之间的互操作（3）中间件是基于分布式处理的软件，最突出的特点是其网络通信功能令中间件的任务是使应用程序开发变得更容易通过提供统一的程序抽象，隐藏异构系统和分布式系统下低级别编程的复杂度中间件技术主要的中间件有五类：令数据库访问中间件：通过一个抽象层访问数据库，从而允许使用相同或相似的代码访问不同的数据库资源。典型的技术如Wind。ws平台的ODBC和Java平台的等。JDBC令远程过程调用(RPC)·是一种广泛使用的分布式应用程序处理方法。一个应用程序使用Rpc来“远程 " 执行一个位于不同地址空间内的过程从效果上看和执行本地调用相同。令面向消息中间件（MOM）：利用高效可靠的消息传递机制进行平台无关的数据六并可基于数据通信进行分布系统的集成。通过提供消息传递和消息排队夕、儿模型，可在分布环境下扩展进程间的通信，并支持多种通信协议晤画、用程序、硬件和软件平台。典型的产品如IBM的MQSeries0分布式对象中间件，随着对象技术与分布式计算技术的发展，两者相互结合形成了分布式对象技术，并发展成为当今软件技术的主流方向。典型的产品如OMGä 勺CORBA、Sun的RMI/EJB、Microsoft的DCOM等。令事务中间件：也称事务处理监控器(TPM)最早出现在大型机上。事务处理监控程序位于客户和服务器之间完成事务管理与协调、负载平衡、失效恢复等任务，提高系统的整体陸能

## 第 32 页

2·典型应用架构J2EE核心技术0J2EE平台采用了多层分布式应用程序模型，实现不同逻辑功能的应用程序被封装到不同的构件中，处于不同层次的构件被分另刂部署到不同的机器中。四层结构客户层客户应用Web层业务层企业信息系统层web浏览器动态网页Java服务器页而客户机J2旺服务器数据存储服务0客户层组件． 」 2EE应用程序可以是基于web方式的，也可以是基于传统方式的静态的HTML（标准通用标记语言下的一个应用）页面和Applets是客户层组件0web层组件：J2EEweb层组件可以是 」 sp页面或Servlet00业务层组件：业务层代码的逻辑用来满足特定领域的业务逻辑处理。企业信息系统层处理企业信息系统0信息系统层软件包括企业基础建设系统例如企业资源计划(ERP)，大型机事务处理，数据库系统，和其它的遗留信息系统．例如，J2EE应用组件可能为了数据库连接需要访问企业信息系统。2·典型应用架构JSP+Servlet+JavaBean+DAO令JSP.用于显示、收集数据的部分。作为MVC中的视图v0Servlet: 作为业务逻辑层，用于处理复杂的业务逻辑，如验证数据、实例化JavaBean、调用DAO连接数据库等。作为M\\/C中的控制器c。在其中会调用service方法处理服务。令JavaBean：用于数据的封装，方便将查询结果在rvlet与p页面之间进行传递等。0DAO：用于连接数据库及进行数据库的操作如：查询、删除、更改等。DA05JavaBean合在一起为M\\/C中的模型M令基本流程：JSP发一个数据到servlet,serv | et收到后做下解析再根据数据调用相应的service去服务，service如果有要调用数据库就通过DAO跟数据库交互，使用javaBean完成封装，返回结果给servlet,servlet再回纟 åJSP0重量级与轻量级之争0重量级框架占用资源过多，在开发的过程中效率很低；大部分时间花在配置、运行的过程上，修改复杂；单元测试也比较麻烦。但在大量运行过程中会表现出优异的效果，也即开发麻烦，运彳亍能高0轻量级框架提高了开发的速度；立即可以看到结果；做单元测试非常简单；大量线程可供参考的开源代码。开发简单，但运行性能低

## 第 33 页

2·典型应用架构 •.NET平台．NET框架处于操作系统和．NET应用语言之间，只适用于微软系统，而 」 2EE支持跨平台，任何安装了 」 VM的平台。 •.NET和J2EE之争1、JVM（将所有JAVA代码都编译为字节码，由JVM解释执行）和CLR（．NET核心技术，类似于 」 \\/M，生成中间代码CLR，编译执行）。2、对多层分布式应用的支持，二者都支持多层分布式应用程序的开发：在表示层的平台支持上， 」 2EE客户端支持多个平台，．NET只能在微软系统上运行，也正是因此，NET会对微软系统上的应用进行优化，在业务层， 」 2EE占优势，因为有许多开源的项目和代码供参考，开发就变得简单；在数据层，二者都支持多种数据库，都非常优秀。3、安全生由于 」 A\\/A在．NET之后出来，借鉴了，NET优点，JAVA在运行时动态验证/．NET是静态全面验证，二者都非常优秀，不分上下。4、应用程序的部署， 」 2EE的部署相对来说较复杂，针对不同的系统要特别布置。5、可移植性，显然 」 2EE占优势，一次开发，到处运行。6、夕卜部支持： 」 2EE占优势，得到了很多厂家的支持，．NET只是微软一家。', '系统架构设计师', @today + INTERVAL 13 DAY, 20, 1, 14
FROM DUAL WHERE @archBc IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM learn_card c WHERE c.bootcamp_id = @archBc AND c.is_deleted = 0
      AND (c.title = '系统架构设计' OR c.plan_date = @today + INTERVAL 13 DAY)
  );
SET @archDay = (SELECT id FROM learn_card WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '系统架构设计' OR plan_date = @today + INTERVAL 13 DAY) LIMIT 1);
INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status)
SELECT c.id, '系统架构设计师·系统架构设计', 1, 13, 17, 1 FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM paper p WHERE p.name = '系统架构设计师·系统架构设计' AND p.is_deleted = 0);
SET @archPaper = (SELECT id FROM paper WHERE name = '系统架构设计师·系统架构设计' AND is_deleted = 0 LIMIT 1);
UPDATE paper SET question_total = 17, status = 1, paper_cate_id = (SELECT id FROM paper_cate WHERE name = '系统架构设计师' AND is_deleted = 0 LIMIT 1)
WHERE id = @archPaper;
UPDATE learn_card SET paper_id = @archPaper WHERE id = @archDay;
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构13-01', '软件架构处在需求分析和软件设计之间的什么位置？研究软件架构的根本目的是什么？', '它是从需求分析到软件设计之间的过渡。研究软件架构，是为了解决复用、质量和维护问题。', '', 0, '系统架构设计', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构13-01' AND q.is_deleted = 0);
UPDATE question SET intro = '软件架构处在需求分析和软件设计之间的什么位置？研究软件架构的根本目的是什么？', answer = '它是从需求分析到软件设计之间的过渡。研究软件架构，是为了解决复用、质量和维护问题。', question_type = 0,
       knowledge_point = '系统架构设计', exam_subject = '系统架构设计师'
WHERE name = '架构13-01' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第1题', 1 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构13-01' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构13-02', '软件架构在需求、设计、实现、组装、部署和后期维护阶段分别关注什么？', '需求阶段关注如何从需求模型得到架构模型并保持可追踪。设计阶段关注架构描述、设计分析和经验复用。实现阶段关注如何把架构落到开发、测试和中间件上。组装阶段按架构蓝图组装可复用构件，并处理失配。部署阶段用架构视图比较部署方案。后期阶段关注维护、演化和架构恢复。', '', 0, '系统架构设计', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构13-02' AND q.is_deleted = 0);
UPDATE question SET intro = '软件架构在需求、设计、实现、组装、部署和后期维护阶段分别关注什么？', answer = '需求阶段关注如何从需求模型得到架构模型并保持可追踪。设计阶段关注架构描述、设计分析和经验复用。实现阶段关注如何把架构落到开发、测试和中间件上。组装阶段按架构蓝图组装可复用构件，并处理失配。部署阶段用架构视图比较部署方案。后期阶段关注维护、演化和架构恢复。', question_type = 0,
       knowledge_point = '系统架构设计', exam_subject = '系统架构设计师'
WHERE name = '架构13-02' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第2题', 2 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构13-02' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构13-03', '构件和对象在部署、状态可见性上有何不同？国际上常见的构件标准有哪几派？', '构件是可独立交付的功能单元，通常没有外部可见状态；对象是实例，可能有外部可见状态。常见标准有 EJB，COM/DCOM/COM+，以及 CORBA。', '', 0, '系统架构设计', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构13-03' AND q.is_deleted = 0);
UPDATE question SET intro = '构件和对象在部署、状态可见性上有何不同？国际上常见的构件标准有哪几派？', answer = '构件是可独立交付的功能单元，通常没有外部可见状态；对象是实例，可能有外部可见状态。常见标准有 EJB，COM/DCOM/COM+，以及 CORBA。', question_type = 0,
       knowledge_point = '系统架构设计', exam_subject = '系统架构设计师'
WHERE name = '架构13-03' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第3题', 3 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构13-03' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构13-04', '架构风格定义了什么？数据流、调用返回、独立构件、虚拟机和仓库风格各有哪些代表形式？', '风格定义一个系统家族，包括词汇表和组合约束。数据流风格包括批处理和管道过滤器；调用返回包括主程序子程序、面向对象和层次结构；独立构件包括进程通信和事件驱动；虚拟机风格包括解释器和基于规则的系统；仓库风格包括数据库、超文本和黑板系统。', '', 0, '系统架构设计', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构13-04' AND q.is_deleted = 0);
UPDATE question SET intro = '架构风格定义了什么？数据流、调用返回、独立构件、虚拟机和仓库风格各有哪些代表形式？', answer = '风格定义一个系统家族，包括词汇表和组合约束。数据流风格包括批处理和管道过滤器；调用返回包括主程序子程序、面向对象和层次结构；独立构件包括进程通信和事件驱动；虚拟机风格包括解释器和基于规则的系统；仓库风格包括数据库、超文本和黑板系统。', question_type = 0,
       knowledge_point = '系统架构设计', exam_subject = '系统架构设计师'
WHERE name = '架构13-04' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第4题', 4 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构13-04' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构13-05', '批处理序列和管道过滤器有何区别？事件驱动和进程通信有何不同？', '批处理按固定顺序整体传递数据，前一步结束后下一步才能开始。管道过滤器把前一个构件的输出作为后一个构件的输入，可以边处理边传递。进程通信靠消息传递；事件驱动不直接调用过程，而是触发事件，由已注册的过程响应。', '', 0, '系统架构设计', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构13-05' AND q.is_deleted = 0);
UPDATE question SET intro = '批处理序列和管道过滤器有何区别？事件驱动和进程通信有何不同？', answer = '批处理按固定顺序整体传递数据，前一步结束后下一步才能开始。管道过滤器把前一个构件的输出作为后一个构件的输入，可以边处理边传递。进程通信靠消息传递；事件驱动不直接调用过程，而是触发事件，由已注册的过程响应。', question_type = 0,
       knowledge_point = '系统架构设计', exam_subject = '系统架构设计师'
WHERE name = '架构13-05' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第5题', 5 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构13-05' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构13-06', '层次结构、解释器、黑板系统和闭环控制各适合什么场景？', '层次结构适合能按抽象级别分层的系统。解释器适合需要自定义规则并跨平台执行的场景。黑板系统适合没有确定算法、求解过程不确定的问题，如语音识别和知识推理。闭环控制适合嵌入式过程控制，根据反馈不断调整输出。', '', 0, '系统架构设计', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构13-06' AND q.is_deleted = 0);
UPDATE question SET intro = '层次结构、解释器、黑板系统和闭环控制各适合什么场景？', answer = '层次结构适合能按抽象级别分层的系统。解释器适合需要自定义规则并跨平台执行的场景。黑板系统适合没有确定算法、求解过程不确定的问题，如语音识别和知识推理。闭环控制适合嵌入式过程控制，根据反馈不断调整输出。', question_type = 0,
       knowledge_point = '系统架构设计', exam_subject = '系统架构设计师'
WHERE name = '架构13-06' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第6题', 6 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构13-06' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构13-07', 'C2 风格对构件和连接件的连接有哪些规则？', '构件和连接件都有顶部和底部；构件顶部连到连接件底部，构件底部连到连接件顶部；构件之间不能直接连接；连接件可以连接任意数量的构件或其他连接件；两个连接件直接相连时，必须一个的底部接到另一个的顶部。', '', 0, '系统架构设计', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构13-07' AND q.is_deleted = 0);
UPDATE question SET intro = 'C2 风格对构件和连接件的连接有哪些规则？', answer = '构件和连接件都有顶部和底部；构件顶部连到连接件底部，构件底部连到连接件顶部；构件之间不能直接连接；连接件可以连接任意数量的构件或其他连接件；两个连接件直接相连时，必须一个的底部接到另一个的顶部。', question_type = 0,
       knowledge_point = '系统架构设计', exam_subject = '系统架构设计师'
WHERE name = '架构13-07' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第7题', 7 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构13-07' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构13-08', '两层 C/S、三层 C/S 和三层 B/S 各有什么特点？MVC、MVP、MVVM 如何分工？', '两层 C/S 把处理放在客户端和服务器两端，维护和复用都比较困难。三层 C/S 把表示、功能和数据分开。B/S 用浏览器代替专用客户端，部署方便，但对动态交互、安全和事务处理的支持较弱。MVC 中控制器处理交互，模型处理数据和业务，视图负责显示。MVP 用 Presenter 隔开视图和模型。MVVM 用 ViewModel 绑定视图和模型，便于分离开发和测试。', '', 0, '系统架构设计', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构13-08' AND q.is_deleted = 0);
UPDATE question SET intro = '两层 C/S、三层 C/S 和三层 B/S 各有什么特点？MVC、MVP、MVVM 如何分工？', answer = '两层 C/S 把处理放在客户端和服务器两端，维护和复用都比较困难。三层 C/S 把表示、功能和数据分开。B/S 用浏览器代替专用客户端，部署方便，但对动态交互、安全和事务处理的支持较弱。MVC 中控制器处理交互，模型处理数据和业务，视图负责显示。MVP 用 Presenter 隔开视图和模型。MVVM 用 ViewModel 绑定视图和模型，便于分离开发和测试。', question_type = 0,
       knowledge_point = '系统架构设计', exam_subject = '系统架构设计师'
WHERE name = '架构13-08' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第8题', 8 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构13-08' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构13-09', 'SOA 的主要特征是什么？UDDI、WSDL、SOAP、BPEL 和 ESB 分别做什么？', 'SOA 是粗粒度、松耦合的服务架构，服务通过明确接口通信。UDDI 用于服务注册和发现，WSDL 描述服务接口，SOAP 负责交换消息，BPEL 用来组合和编排多个服务，ESB 负责连接服务并做消息转换和路由。', '', 0, '系统架构设计', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构13-09' AND q.is_deleted = 0);
UPDATE question SET intro = 'SOA 的主要特征是什么？UDDI、WSDL、SOAP、BPEL 和 ESB 分别做什么？', answer = 'SOA 是粗粒度、松耦合的服务架构，服务通过明确接口通信。UDDI 用于服务注册和发现，WSDL 描述服务接口，SOAP 负责交换消息，BPEL 用来组合和编排多个服务，ESB 负责连接服务并做消息转换和路由。', question_type = 0,
       knowledge_point = '系统架构设计', exam_subject = '系统架构设计师'
WHERE name = '架构13-09' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第9题', 9 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构13-09' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构13-10', '软件产品线、机会复用和系统复用是什么？可复用资产的基本过程分哪三步？', '产品线是共享核心资产、面向特定市场的一组系统。机会复用是开发中发现可复用资产就使用；系统复用是开发前就规划哪些要复用。基本过程是先构造或获取资产，再管理资产库，最后按需求选择资产并组装应用。', '', 0, '系统架构设计', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构13-10' AND q.is_deleted = 0);
UPDATE question SET intro = '软件产品线、机会复用和系统复用是什么？可复用资产的基本过程分哪三步？', answer = '产品线是共享核心资产、面向特定市场的一组系统。机会复用是开发中发现可复用资产就使用；系统复用是开发前就规划哪些要复用。基本过程是先构造或获取资产，再管理资产库，最后按需求选择资产并组装应用。', question_type = 0,
       knowledge_point = '系统架构设计', exam_subject = '系统架构设计师'
WHERE name = '架构13-10' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第10题', 10 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构13-10' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构13-11', 'DSSA 的三个基本活动和四种角色是什么？垂直域和水平域有何不同？', '三个基本活动是领域分析、领域设计和领域实现。四种角色是领域专家、领域分析人员、领域设计人员和领域实现人员。垂直域是某一特定领域中的完整通用架构；水平域是多个领域都用得到的公共部分。', '', 0, '系统架构设计', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构13-11' AND q.is_deleted = 0);
UPDATE question SET intro = 'DSSA 的三个基本活动和四种角色是什么？垂直域和水平域有何不同？', answer = '三个基本活动是领域分析、领域设计和领域实现。四种角色是领域专家、领域分析人员、领域设计人员和领域实现人员。垂直域是某一特定领域中的完整通用架构；水平域是多个领域都用得到的公共部分。', question_type = 0,
       knowledge_point = '系统架构设计', exam_subject = '系统架构设计师'
WHERE name = '架构13-11' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第11题', 11 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构13-11' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构13-12', 'ABSD 方法用什么描述架构、功能需求和质量需求？它的六个步骤是什么？', '用视角和视图描述架构，用用例描述功能需求，用质量属性场景描述质量需求。六个步骤是体系结构需求、设计、文档化、复审、实现和演化。', '', 0, '系统架构设计', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构13-12' AND q.is_deleted = 0);
UPDATE question SET intro = 'ABSD 方法用什么描述架构、功能需求和质量需求？它的六个步骤是什么？', answer = '用视角和视图描述架构，用用例描述功能需求，用质量属性场景描述质量需求。六个步骤是体系结构需求、设计、文档化、复审、实现和演化。', question_type = 0,
       knowledge_point = '系统架构设计', exam_subject = '系统架构设计师'
WHERE name = '架构13-12' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第12题', 12 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构13-12' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构13-13', '开发期和运行期质量属性各有哪些？质量属性场景由哪六部分组成？', '开发期包括易理解性、可扩展性、可重用性、可测试性、可维护性和可移植性。运行期包括性能、安全性、可伸缩性、互操作性、可靠性、可用性和鲁棒性。场景六部分是刺激源、刺激、环境、制品、响应和响应度量。', '', 0, '系统架构设计', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构13-13' AND q.is_deleted = 0);
UPDATE question SET intro = '开发期和运行期质量属性各有哪些？质量属性场景由哪六部分组成？', answer = '开发期包括易理解性、可扩展性、可重用性、可测试性、可维护性和可移植性。运行期包括性能、安全性、可伸缩性、互操作性、可靠性、可用性和鲁棒性。场景六部分是刺激源、刺激、环境、制品、响应和响应度量。', question_type = 0,
       knowledge_point = '系统架构设计', exam_subject = '系统架构设计师'
WHERE name = '架构13-13' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第13题', 13 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构13-13' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构13-14', '敏感点、权衡点、风险点和非风险点分别指什么？', '敏感点是为实现某个质量属性，一个或多个构件所具有的特性。权衡点同时影响多个质量属性。风险点是可能带来问题的做法；非风险点是可接受的做法。', '', 0, '系统架构设计', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构13-14' AND q.is_deleted = 0);
UPDATE question SET intro = '敏感点、权衡点、风险点和非风险点分别指什么？', answer = '敏感点是为实现某个质量属性，一个或多个构件所具有的特性。权衡点同时影响多个质量属性。风险点是可能带来问题的做法；非风险点是可接受的做法。', question_type = 0,
       knowledge_point = '系统架构设计', exam_subject = '系统架构设计师'
WHERE name = '架构13-14' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第14题', 14 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构13-14' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构13-15', '基于问卷、基于度量和基于场景的评估有何不同？SAAM、ATAM、CBAM 各侧重什么？', '问卷方式要求评估者熟悉领域；度量方式用指标衡量架构；基于场景的方式先建立功能和架构的映射，再用场景检查架构能否支持目标质量属性。SAAM 较早形成文档，主要关注可修改性。ATAM 在开发前对性能、可用性、安全和可修改性做评价和折中。CBAM 在质量评估之后再比较成本和收益。', '', 0, '系统架构设计', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构13-15' AND q.is_deleted = 0);
UPDATE question SET intro = '基于问卷、基于度量和基于场景的评估有何不同？SAAM、ATAM、CBAM 各侧重什么？', answer = '问卷方式要求评估者熟悉领域；度量方式用指标衡量架构；基于场景的方式先建立功能和架构的映射，再用场景检查架构能否支持目标质量属性。SAAM 较早形成文档，主要关注可修改性。ATAM 在开发前对性能、可用性、安全和可修改性做评价和折中。CBAM 在质量评估之后再比较成本和收益。', question_type = 0,
       knowledge_point = '系统架构设计', exam_subject = '系统架构设计师'
WHERE name = '架构13-15' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第15题', 15 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构13-15' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构13-16', '中间件的任务是什么？五类主要中间件分别做什么？', '中间件位于操作系统和应用程序之间，隐藏异构和分布式细节，让应用更容易互操作。五类是数据库访问中间件、远程过程调用、面向消息中间件、分布式对象中间件和事务中间件。', '', 0, '系统架构设计', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构13-16' AND q.is_deleted = 0);
UPDATE question SET intro = '中间件的任务是什么？五类主要中间件分别做什么？', answer = '中间件位于操作系统和应用程序之间，隐藏异构和分布式细节，让应用更容易互操作。五类是数据库访问中间件、远程过程调用、面向消息中间件、分布式对象中间件和事务中间件。', question_type = 0,
       knowledge_point = '系统架构设计', exam_subject = '系统架构设计师'
WHERE name = '架构13-16' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第16题', 16 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构13-16' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构13-17', 'J2EE 四层结构和 JSP、Servlet、JavaBean、DAO 如何对应 MVC？.NET 与 J2EE 在跨平台上有何不同？', 'J2EE 分为客户层、Web 层、业务层和企业信息系统层。JSP 作为视图，Servlet 作为控制器，JavaBean 和 DAO 一起作为模型。J2EE 可在安装了虚拟机的多种平台上运行；.NET 主要运行在微软平台上。', '', 0, '系统架构设计', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构13-17' AND q.is_deleted = 0);
UPDATE question SET intro = 'J2EE 四层结构和 JSP、Servlet、JavaBean、DAO 如何对应 MVC？.NET 与 J2EE 在跨平台上有何不同？', answer = 'J2EE 分为客户层、Web 层、业务层和企业信息系统层。JSP 作为视图，Servlet 作为控制器，JavaBean 和 DAO 一起作为模型。J2EE 可在安装了虚拟机的多种平台上运行；.NET 主要运行在微软平台上。', question_type = 0,
       knowledge_point = '系统架构设计', exam_subject = '系统架构设计师'
WHERE name = '架构13-17' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第17题', 17 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构13-17' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '研究软件架构的根本目的是什么？', '解决软件的复用、质量和维护问题。', '系统架构设计师', 1 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '研究软件架构的根本目的是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '解决软件的复用、质量和维护问题。', exam_subject = '系统架构设计师', order_num = 1, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '研究软件架构的根本目的是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '构件和对象在外部可见状态上有何不同？', '构件通常没有外部可见状态；对象可能具有外部可见状态。', '系统架构设计师', 2 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '构件和对象在外部可见状态上有何不同？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '构件通常没有外部可见状态；对象可能具有外部可见状态。', exam_subject = '系统架构设计师', order_num = 2, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '构件和对象在外部可见状态上有何不同？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '批处理序列和管道过滤器有何区别？', '批处理必须等前一步整体完成；管道过滤器可以把前一步的输出持续交给后一步。', '系统架构设计师', 3 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '批处理序列和管道过滤器有何区别？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '批处理必须等前一步整体完成；管道过滤器可以把前一步的输出持续交给后一步。', exam_subject = '系统架构设计师', order_num = 3, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '批处理序列和管道过滤器有何区别？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '事件驱动风格为什么便于维护和复用？', '构件通过事件交互，不必直接知道对方，新增或替换构件更容易。', '系统架构设计师', 4 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '事件驱动风格为什么便于维护和复用？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '构件通过事件交互，不必直接知道对方，新增或替换构件更容易。', exam_subject = '系统架构设计师', order_num = 4, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '事件驱动风格为什么便于维护和复用？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '黑板系统适合什么问题？', '没有确定算法、解空间很大、求解过程不确定的问题。', '系统架构设计师', 5 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '黑板系统适合什么问题？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '没有确定算法、解空间很大、求解过程不确定的问题。', exam_subject = '系统架构设计师', order_num = 5, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '黑板系统适合什么问题？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '闭环控制风格适合什么系统？', '用软件操作物理系统、需要根据反馈不断调整的嵌入式或过程控制系统。', '系统架构设计师', 6 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '闭环控制风格适合什么系统？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '用软件操作物理系统、需要根据反馈不断调整的嵌入式或过程控制系统。', exam_subject = '系统架构设计师', order_num = 6, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '闭环控制风格适合什么系统？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'C2 风格中，构件之间能不能直接连接？', '不能。构件必须通过连接件相连。', '系统架构设计师', 7 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'C2 风格中，构件之间能不能直接连接？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '不能。构件必须通过连接件相连。', exam_subject = '系统架构设计师', order_num = 7, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'C2 风格中，构件之间能不能直接连接？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'MVC 中模型、视图、控制器分别做什么？', '模型处理业务数据和逻辑，视图负责显示和接收输入，控制器处理用户交互并协调二者。', '系统架构设计师', 8 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'MVC 中模型、视图、控制器分别做什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '模型处理业务数据和逻辑，视图负责显示和接收输入，控制器处理用户交互并协调二者。', exam_subject = '系统架构设计师', order_num = 8, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'MVC 中模型、视图、控制器分别做什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'MVP 为什么说视图是被动的？', '视图不承担业务逻辑，和模型之间的通信都经过 Presenter。', '系统架构设计师', 9 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'MVP 为什么说视图是被动的？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '视图不承担业务逻辑，和模型之间的通信都经过 Presenter。', exam_subject = '系统架构设计师', order_num = 9, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'MVP 为什么说视图是被动的？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'UDDI、WSDL、SOAP、BPEL 分别做什么？', 'UDDI 负责注册和发现，WSDL 描述服务，SOAP 传递消息，BPEL 编排多个服务形成业务流程。', '系统架构设计师', 10 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'UDDI、WSDL、SOAP、BPEL 分别做什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = 'UDDI 负责注册和发现，WSDL 描述服务，SOAP 传递消息，BPEL 编排多个服务形成业务流程。', exam_subject = '系统架构设计师', order_num = 10, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'UDDI、WSDL、SOAP、BPEL 分别做什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'ESB 在 SOA 中起什么作用？', '连接各个服务，完成消息转换、路由和协议适配。', '系统架构设计师', 11 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'ESB 在 SOA 中起什么作用？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '连接各个服务，完成消息转换、路由和协议适配。', exam_subject = '系统架构设计师', order_num = 11, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'ESB 在 SOA 中起什么作用？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'DSSA 的三个基本活动是什么？', '领域分析、领域设计、领域实现。', '系统架构设计师', 12 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'DSSA 的三个基本活动是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '领域分析、领域设计、领域实现。', exam_subject = '系统架构设计师', order_num = 12, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'DSSA 的三个基本活动是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'ABSD 用什么描述功能需求和质量需求？', '功能需求用用例描述，质量需求用质量属性场景描述。', '系统架构设计师', 13 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'ABSD 用什么描述功能需求和质量需求？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '功能需求用用例描述，质量需求用质量属性场景描述。', exam_subject = '系统架构设计师', order_num = 13, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'ABSD 用什么描述功能需求和质量需求？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '质量属性场景的六要素是什么？', '刺激源、刺激、环境、制品、响应、响应度量。', '系统架构设计师', 14 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '质量属性场景的六要素是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '刺激源、刺激、环境、制品、响应、响应度量。', exam_subject = '系统架构设计师', order_num = 14, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '质量属性场景的六要素是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '敏感点和权衡点有何不同？', '敏感点影响某一个质量属性；权衡点同时影响多个质量属性。', '系统架构设计师', 15 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '敏感点和权衡点有何不同？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '敏感点影响某一个质量属性；权衡点同时影响多个质量属性。', exam_subject = '系统架构设计师', order_num = 15, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '敏感点和权衡点有何不同？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'ATAM 主要评估哪些质量属性？', '性能、可用性、安全性和可修改性，并在这些目标之间做折中。', '系统架构设计师', 16 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'ATAM 主要评估哪些质量属性？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '性能、可用性、安全性和可修改性，并在这些目标之间做折中。', exam_subject = '系统架构设计师', order_num = 16, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'ATAM 主要评估哪些质量属性？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '中间件位于什么位置？', '位于操作系统和应用程序之间，帮助异构、分布式的应用协同工作。', '系统架构设计师', 17 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '中间件位于什么位置？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '位于操作系统和应用程序之间，帮助异构、分布式的应用协同工作。', exam_subject = '系统架构设计师', order_num = 17, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '中间件位于什么位置？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'J2EE 和 .NET 在跨平台上有何不同？', 'J2EE 可在安装了 Java 虚拟机的平台上运行；.NET 主要面向微软平台。', '系统架构设计师', 18 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'J2EE 和 .NET 在跨平台上有何不同？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = 'J2EE 可在安装了 Java 虚拟机的平台上运行；.NET 主要面向微软平台。', exam_subject = '系统架构设计师', order_num = 18, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'J2EE 和 .NET 在跨平台上有何不同？' AND is_deleted = 0;

-- 14 软件可靠性基础
UPDATE learn_card SET title = '软件可靠性基础', summary = '软件可靠性基础', content = '## 第 1 页

软件可靠性基础历年真题考情：本章节应该考察2分左右，从2022年开始才考察选择题，之前是偶尔会出现在案例分析中，整体考的比较少。第二版更新：对应第二版教材第9章，教材内容整体比较空泛，以介绍普及为主，没有太多技术参考价值，因此本章节应该也是非重点，大家还是重点掌握一下容错技术基本就可以，其他的基本概念普及听听视频即可。软件可靠性基本概念软件可靠性基本概念软件可靠性建模软件可靠性管理软件可靠性设计软件可靠性测试与评价令软件可靠性是软件产品在规定的条件下和规定的时间区间完成规定功能的能力。0软件可靠性和硬件可靠性区别（1）复杂性．软件复杂性比硬件高，大部分失效来自于软件失效。（2）物理退化：硬件失效主要是物理退化所致，软件不存在物理退化（3）唯一生软件是唯一的每个copy版本都一样，而两个硬件不可能完全一样。（4）版本更新周期：硬件较慢，软件较快0软件可靠性的定量描述1，规定时间：自然时间、运行时间、执行时间（占用CPU)。2，失效概率：软件运行初始时为0，随着时间增加单调递增，不断趋向于1，3．可靠度：软件系统在规定的条件下、规定的时间内不发生失效的概率。等于1失效概率。4，失效强度：单位时间软件系统出现失效的概率。5平均失效前时间(MTTF)平均无故障时间，发生故障前正常运行的时间。6平均恢复前时间(MTTR)·平均故障修复时间，发生故障后的修复时间。7平均故障间隔时间(MTBF)失效或维护中所需的平均时间，包括故障时间以及检测和维护设备的时间。MTBF=MTTF+MTTR0系统可用性=MTTF/(MTTF+MTTR)*IOO%O

## 第 2 页

软件可靠性基本概念0串并联系统可靠性0无论什么系统，都是由多个设备组成的，协同工作，而这多个设备的组合方式可以是串联、并联，也可以是混合模式，假设每个设备的可靠性为RI，R2••••••Rn，则不同的系统的可靠性公式如下0串联系统，一个设备不可靠，整个系统崩溃，整个系统可靠性R=RI*R2*到*Rn输入输出0并联系统，所有设备都不可靠，整个系统才崩溃，整个系统可靠性R=1一（1一RI）*（1-R2)*。输入软件可靠性基本概念0可靠性测试的意义（1）软件失效可能造成灾难性的后果输出软件配置测试配置（2）软件的失效在整个计算机系统失效中的比例较高。（3）软件可靠性技术很不成熟，加剧了软件可靠性问题的重要性。（4）软件可靠性问题是造成费用增长的主要原因之一（5）软件对生产活动和社会生活的影响越来越大而增加了软件可靠性问题在软件工程领域乃至整个计算机工程领域的重要性。0广义的软件可靠性测试是指为了最终评价软件系统的可靠性而运用建模、统计、试验、分析和评价等一系列手段对软件系统实施的一种测试0狭义的软件可靠性测试是指为了获取可靠性数据，按预先确定的测试用例，在软件的预期使用环境中，对软件实施的一种测试它是面向缺陷的测试，以用户将要使用的方式来测试软件。确定可靠性目标定义运行剖面设计测试案例分析影响可靠性的因素建模或选取模型实施测试测试数据分析可靠性数据可靠性模型可靠性评价测试问題集排错狭义的软件可靠性测试其他可靠性数据收集广义的软件可靠性测试

## 第 3 页

软件可靠性建模0软件可靠性模型是指为预计或估算软件的可靠性所建立的可靠性框图和数学模型。0从技术的角度来看，影响软件可靠性的主要因素包括：运行环境、软件规模、软件内部结构、软件的开发方法和开发环境、软件的可靠性投入0一个软件可靠性模型通常（但不是绝对）由以下几部分组成（1）模型假设。模型是实际情况的简化或规范化，总要包含若干假设，例如测试的选取代表实际运行剖面，不同软件失效独立发生等。（2）性能度量。软件可靠性模型的输出量就是性能度量，如失效强度、残留缺陷数等。在软件可靠性模型中性能度量通常以数学表达式给出。（3）参数估计方法。某些可靠性度量的实际值无法直接获得，例如残留缺陷数，这时需通过一定的方法估计参数的值，从而间接确定可靠性度量的值。（4）数据要求。一个软件可靠性模型要求一定的输入数据，即软件可靠性数据。0绝大多数的模型包含3个共同假设（1）代表性假设。是指可以用测试产生的软件可靠性数据预测运行阶段的软件可靠性行为。（2）独立性假设。此假设认为软件失效是独立发生于不同时刻，一个软件失效的发生不影响另一个软件失效的发生。（3）相同性假设。此假设认为所有软件失效的后果（等级）相同，即建模过程只考虑软件失效的具体发生时刻，不区分软件的失效严重等级。软件可靠性建模0软件的可靠性模型分类1．种子法模型。利用捕获一再捕获抽样技术估计程序中的错误数，在程序中预先有意“播种”一些设定的错误“种子”，然后根据测试出的原始错误数和发现的诱导错误的比例，来估计程序中残留的错误数2失效率类模型。用来研究程序的失效率。3曲线拟合类模型。用回归分析的方法研究软件复杂性、程序中的缺陷数、失效率、失效间隔时间。4可靠性增长模型。这类模型预测软件在检错过程中的可靠性改进，用增长函数来描述软件的改进过程。5．程序结构分析模型。是根据程序、子程序及其相互间的调用关系，形成一个可靠性分析网络。6．输入域分类模型。选取软件输入域中的某些样本“点”运行程序，根据这些样本点在“实际”使用环境中的使用概率的测试运行时的成功/失效率，推断软件的使用可靠性。7．执行路径分析方法模型。分析方法与上面的模型相似，先计算程序各逻辑路径的执行概率和程序中错误路径的执行概率，再综合出该软件的使用可靠性。8．非齐次泊松过程模型。是以软件测试过程中单位时间的失效次数为独立泊松随机变量，来预测在今后软件的某使用时间点的累计失效数。9．马尔可夫过程模型。10贝叶斯模型。是利用失效率的试验前分布和当前的测试失效信息，来评估软件的可靠性。

## 第 4 页

软件可靠性管理0软件可靠性管理是软件工程管理的一部分，它以全面提高和保证软件可靠性为目标以软件可靠性活动为主要对象，是把现代管理理论用于软件生命周期中的可靠性保障活动的一种管理形式。0软件可靠性管理的内容包括软件工程各个阶段的可靠性活动的目标、计划、进度、任务和修正措施等。可靠性各阶段设计任务如下：令需求分析阶段：确定可靠性目标、分析影响因素、确定验收标准、制定框架、制定文档编写规范、制定初步计划、确定数据收集规范。令概要设计阶段：确定可靠性度量、制定详细验收方案、可靠性设计、收集数据、调整计划、明确后续阶段详细计划、编制文档。0详细设计阶段：可靠性设计、预测、调整计划、收集数据、明确后续阶段详细计划、编制文档。令编码阶段：可靠性测试（单元）、排错、调整计划、收集数据、明确后续阶段详细计划、编制文档。令测试阶段：可靠性测试（集成和系统）、排错、可靠性建模、评价、调整计划、收集数据、明确后0实施阶段：可靠性测试（验收）、排错、收集数据、调整模型、评价、编制文档。续阶段详细计划、编制文档。软件可靠性设计令实践证明，保障软件可靠性最有效、最经济、最重要的手段是在软件设计阶段采取措施进行可靠性控制。0可靠性设计其实就是在常规的软件设计中，应用各种方法和技术，使程序设计在兼顾用户的功能和性能需求的同时，全面满足软件的可靠性要求。软件可靠性设计原则：（1）软件可靠性设计是软件设计的一部分，必须在软件的总体设计框架中使用，并且不能与其他设计原则相冲突。（2）软件可靠性设计在满足提高软件质量要求的前提下，以提高和保障软件可靠性为最终目标（3）软件可靠性设计应确定软件的可靠性目标，不能无限扩大化，并且排在功能度、用户需求和开发费用之后考虑。0软件可靠性设计技术主要有容错设计、检错设计和降低复杂度设计等技术。

## 第 5 页

软件可靠性设计提高系统可靠性的技术可以分为避错（排错）技术和容错技术。避错是通过技术评审、系统测试和正确性证明等技术，在系充正式运行之前避免、发现和改正错误容错是指系统在行过程中发生一定的硬件故障或软件错误时，仍能保持正常工作而不影响正确果的一种性能或措施。容错技术主要是采用冗余方法来消除故障的影响。冗余是指在正常系统运行所需的基础上加上一定数量的资源，包括信息、时间、硬件和软件。余是容错技术的基础，通过冗余资源的加入，可以使系统的可靠性得到较大的提高。主要的冗余技术有结构冗余（静态、动态、混合）、信息冗余、时间冗余和冗余附加4种。软件容错的主要方法是提供足够的冗余信息和算法程序，使系统在实际运行时能够及时发现程序设计错误，采取补救措施，以提高系统可靠性，保证整个系统的正常运行。软件容错技术主要有N版本程序设计、恢复块方法和防卫式程序设计等。软件可靠性设计令N版本程序设计：其设计思想是用N个具有相同功能的程序同时执行一项计算，结果通过多数表决来选择。其中N个版本的程序必须由不同的人独立设计，使用不同的方法、设计语言、开发环境和工具来实现目的是减少N个版本的程序在表决点上相关错误的概率。组1版本1输出正确结果组2版本2表决器组n版本n执行异常处理

## 第 6 页

软件可靠性设计令恢复块设计（动态冗余）：动态冗余又称为主动冗余，它是通过故障检测、故障定位及故障恢复等手段达到容错的目的。其主要方式是多重模块待机储备，当系统检测到某工作模块出现错误时，就用一个备用的模块来替代它并重新运行。各备用模块在其待机时，可与主模块一样工作，也可以不工作。前者叫热备份系统（双重系统），后者叫冷备份系统（双工系统、双份系统）。主块不验证测试合格后各块1不验证测试合格输出正确结果软件可靠性设计令二者比较后各块k验证测试合格不合格异常处理硬件运行环境错误检河方法恢复略实时注表19一1恢复块方法与N版本程序设讦的比较恢复块方法单机验证试程序后向恢复版本程序设计多机表决前向恢复0防卫式程序设计：是一种不采用任何传统的容错技术就能实现软件容错的方法，对于程序中存在的错误和不一致性，防卫式程序设计的基本思想是通过在程序中包含错误检查代码和错误恢复代码，使得一旦发生错误，程序就能撤销错误状态，恢复到一个已知的正确状态中去。其实现策略包括错误检测、破坏估计和错误恢复三个方面。

## 第 7 页

软件可靠性设计令双机容错技术．是一种软硬件结合的容错应用方案。该方案是由两台服务器和一个夕卜接共享磁盘阵列及相应的双机软件组成令双机容错系统采用 " 心跳 " 方法保证主系统与备用系统的联系。所谓心跳，是指主从系统之间表明各自系统当前的运行状态。一旦心跳信号表明主机相互按照一定的时间间隔发送通信信号系统发生故障，或者备用系统无法收到主系统的心跳信号，则系统的高可用性管理软件认为主系统发生故障，立即将系统资氵原转移到备用系统上，备用系统替代主系统工作，以保证系统正常运行和网络服务不间断。令工作模式：双机热备模式；双机互备模式；双机双工模式0集群技术就是将多台计算机组织起来进行协同工作，它是提高系统可用性和可靠性的一种技术。在集群系统中，每台计算机均承担部分计算任务和容错任务，当其中一台计算机出现故障时，系统使用集群软件将这台计算机从系统中隔出离去，通过各计篡机之间的负载转嫁机制完成新的负载分担同时向系统里人员发出警报。集群系统通过功能整合和故障过渡，实现了系统的高可用性和可靠性。令特点：可伸缩性、高可用性、可管理性、高性价比、高透明性。令分类：高性能计算集群、负载均衡集群、高可用性集群。软件可靠性设计0负载均衡是集群系统中的一项重要技术，可以提高集群系统的整体处理能力，也提高了系统的可靠顺目的是加快集群系统的响应速度，提高客户端访问的成功概率。集群的最大特征是多个节点的并行和共同工作，如何让所有节点承受的负荷平均，不出现局部过大负载或过轻负载的情况，是负载均衡的重要目的。0比较常用的负载均衡实现技术主要有以下几种：（1）基于特定软件的负载均衡（应用层）。很多网络协议都支持重定向功能，例如，基于HTTP重定向服务，其主要原理是服务器使用HTTP重定向指令，将一 ^ 客户端重新定位到另一个位置。服务器返回一个重定向响应，而不是返回请求的对象。客户端确认新地址然后重发请求，从而达到负载均衡的目的。（2）基于DNS的负载均衡属于传输层负载均衡技术，其主要原理是在DNS服务器中为同一个主机名配置多个地址，在应答DNS查询时，DNs服务器对每个查询将以DNs文件中主机记录的甲地址按顺序返回不同的解析纟吉果，将客户端的访问引导到不同的节点上去，使得不同的客户端访问不同的节点，从而达到负载均衡的目的。（3）基于NAT的负载均衡。将一个外部》p地址映射为多个内部》p地址，对每次连接需求动态地转换为一 ^ 内部节点的地址，将外部连接请求引到转换得到地址的那个节点，上从而达到负载均衡的目的。（4）反向代理负载均衡。将来自》nternet上的连接请求以反向代理的方式动态地转发给内部网络上的多个节点进行处理，从而达到负载均衡的目的。（5）混合型负载均衡

## 第 8 页

0软件可靠性测试由可靠性目标的确定、运行剖面的开发、测试用例的设计、测试实施、测试结果的软件可靠性测试与评价析等主要活动组成。令测试步骤：定义软件运行剖面（为软件的使用行为建模）性测试设计可靠性测试用例一实施可靠0软件可靠性评价3个过程：选择可靠性模型、收集可靠性数据、可靠性评估和预测。0选择可靠性模型考虑因素：模型假设的适用性、预测的能力与质量模型输出值能否满足可靠性评价需求、模型使用的简便性。0可靠性数据的收集：可靠性数据主要是指软件失效数据，是软件可靠性评价的基础，主要是在软件测试、实施阶段收集的。应采用的解决方法：及早确定所采用的的可靠性模型、制订可实施性较强的可靠性数据收集计划、重视软件测试数据的整理和分析、充分利用数据库来完成可靠性数据的存储和统计分析。0可靠性评估和预测：判断是否达到了可靠性目标，如未能达到要再投入多少；在软件系统投入实际运行一年或若干时间后，经过维护、升级和修改，软件能否达到交付或部分交付用户使用的可靠性水平。辅助方法：失效数据的图形分析法、试探性数据分析技术。',
       category = '系统架构设计师', plan_date = @today + INTERVAL 14 DAY, status = 1, article_id = NULL
WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '架构学习卡片 14' OR title = '软件可靠性基础' OR plan_date = @today + INTERVAL 14 DAY);
INSERT INTO learn_card (bootcamp_id, title, summary, content, category, plan_date, est_minutes, status, order_num)
SELECT @archBc, '软件可靠性基础', '软件可靠性基础', '## 第 1 页

软件可靠性基础历年真题考情：本章节应该考察2分左右，从2022年开始才考察选择题，之前是偶尔会出现在案例分析中，整体考的比较少。第二版更新：对应第二版教材第9章，教材内容整体比较空泛，以介绍普及为主，没有太多技术参考价值，因此本章节应该也是非重点，大家还是重点掌握一下容错技术基本就可以，其他的基本概念普及听听视频即可。软件可靠性基本概念软件可靠性基本概念软件可靠性建模软件可靠性管理软件可靠性设计软件可靠性测试与评价令软件可靠性是软件产品在规定的条件下和规定的时间区间完成规定功能的能力。0软件可靠性和硬件可靠性区别（1）复杂性．软件复杂性比硬件高，大部分失效来自于软件失效。（2）物理退化：硬件失效主要是物理退化所致，软件不存在物理退化（3）唯一生软件是唯一的每个copy版本都一样，而两个硬件不可能完全一样。（4）版本更新周期：硬件较慢，软件较快0软件可靠性的定量描述1，规定时间：自然时间、运行时间、执行时间（占用CPU)。2，失效概率：软件运行初始时为0，随着时间增加单调递增，不断趋向于1，3．可靠度：软件系统在规定的条件下、规定的时间内不发生失效的概率。等于1失效概率。4，失效强度：单位时间软件系统出现失效的概率。5平均失效前时间(MTTF)平均无故障时间，发生故障前正常运行的时间。6平均恢复前时间(MTTR)·平均故障修复时间，发生故障后的修复时间。7平均故障间隔时间(MTBF)失效或维护中所需的平均时间，包括故障时间以及检测和维护设备的时间。MTBF=MTTF+MTTR0系统可用性=MTTF/(MTTF+MTTR)*IOO%O

## 第 2 页

软件可靠性基本概念0串并联系统可靠性0无论什么系统，都是由多个设备组成的，协同工作，而这多个设备的组合方式可以是串联、并联，也可以是混合模式，假设每个设备的可靠性为RI，R2••••••Rn，则不同的系统的可靠性公式如下0串联系统，一个设备不可靠，整个系统崩溃，整个系统可靠性R=RI*R2*到*Rn输入输出0并联系统，所有设备都不可靠，整个系统才崩溃，整个系统可靠性R=1一（1一RI）*（1-R2)*。输入软件可靠性基本概念0可靠性测试的意义（1）软件失效可能造成灾难性的后果输出软件配置测试配置（2）软件的失效在整个计算机系统失效中的比例较高。（3）软件可靠性技术很不成熟，加剧了软件可靠性问题的重要性。（4）软件可靠性问题是造成费用增长的主要原因之一（5）软件对生产活动和社会生活的影响越来越大而增加了软件可靠性问题在软件工程领域乃至整个计算机工程领域的重要性。0广义的软件可靠性测试是指为了最终评价软件系统的可靠性而运用建模、统计、试验、分析和评价等一系列手段对软件系统实施的一种测试0狭义的软件可靠性测试是指为了获取可靠性数据，按预先确定的测试用例，在软件的预期使用环境中，对软件实施的一种测试它是面向缺陷的测试，以用户将要使用的方式来测试软件。确定可靠性目标定义运行剖面设计测试案例分析影响可靠性的因素建模或选取模型实施测试测试数据分析可靠性数据可靠性模型可靠性评价测试问題集排错狭义的软件可靠性测试其他可靠性数据收集广义的软件可靠性测试

## 第 3 页

软件可靠性建模0软件可靠性模型是指为预计或估算软件的可靠性所建立的可靠性框图和数学模型。0从技术的角度来看，影响软件可靠性的主要因素包括：运行环境、软件规模、软件内部结构、软件的开发方法和开发环境、软件的可靠性投入0一个软件可靠性模型通常（但不是绝对）由以下几部分组成（1）模型假设。模型是实际情况的简化或规范化，总要包含若干假设，例如测试的选取代表实际运行剖面，不同软件失效独立发生等。（2）性能度量。软件可靠性模型的输出量就是性能度量，如失效强度、残留缺陷数等。在软件可靠性模型中性能度量通常以数学表达式给出。（3）参数估计方法。某些可靠性度量的实际值无法直接获得，例如残留缺陷数，这时需通过一定的方法估计参数的值，从而间接确定可靠性度量的值。（4）数据要求。一个软件可靠性模型要求一定的输入数据，即软件可靠性数据。0绝大多数的模型包含3个共同假设（1）代表性假设。是指可以用测试产生的软件可靠性数据预测运行阶段的软件可靠性行为。（2）独立性假设。此假设认为软件失效是独立发生于不同时刻，一个软件失效的发生不影响另一个软件失效的发生。（3）相同性假设。此假设认为所有软件失效的后果（等级）相同，即建模过程只考虑软件失效的具体发生时刻，不区分软件的失效严重等级。软件可靠性建模0软件的可靠性模型分类1．种子法模型。利用捕获一再捕获抽样技术估计程序中的错误数，在程序中预先有意“播种”一些设定的错误“种子”，然后根据测试出的原始错误数和发现的诱导错误的比例，来估计程序中残留的错误数2失效率类模型。用来研究程序的失效率。3曲线拟合类模型。用回归分析的方法研究软件复杂性、程序中的缺陷数、失效率、失效间隔时间。4可靠性增长模型。这类模型预测软件在检错过程中的可靠性改进，用增长函数来描述软件的改进过程。5．程序结构分析模型。是根据程序、子程序及其相互间的调用关系，形成一个可靠性分析网络。6．输入域分类模型。选取软件输入域中的某些样本“点”运行程序，根据这些样本点在“实际”使用环境中的使用概率的测试运行时的成功/失效率，推断软件的使用可靠性。7．执行路径分析方法模型。分析方法与上面的模型相似，先计算程序各逻辑路径的执行概率和程序中错误路径的执行概率，再综合出该软件的使用可靠性。8．非齐次泊松过程模型。是以软件测试过程中单位时间的失效次数为独立泊松随机变量，来预测在今后软件的某使用时间点的累计失效数。9．马尔可夫过程模型。10贝叶斯模型。是利用失效率的试验前分布和当前的测试失效信息，来评估软件的可靠性。

## 第 4 页

软件可靠性管理0软件可靠性管理是软件工程管理的一部分，它以全面提高和保证软件可靠性为目标以软件可靠性活动为主要对象，是把现代管理理论用于软件生命周期中的可靠性保障活动的一种管理形式。0软件可靠性管理的内容包括软件工程各个阶段的可靠性活动的目标、计划、进度、任务和修正措施等。可靠性各阶段设计任务如下：令需求分析阶段：确定可靠性目标、分析影响因素、确定验收标准、制定框架、制定文档编写规范、制定初步计划、确定数据收集规范。令概要设计阶段：确定可靠性度量、制定详细验收方案、可靠性设计、收集数据、调整计划、明确后续阶段详细计划、编制文档。0详细设计阶段：可靠性设计、预测、调整计划、收集数据、明确后续阶段详细计划、编制文档。令编码阶段：可靠性测试（单元）、排错、调整计划、收集数据、明确后续阶段详细计划、编制文档。令测试阶段：可靠性测试（集成和系统）、排错、可靠性建模、评价、调整计划、收集数据、明确后0实施阶段：可靠性测试（验收）、排错、收集数据、调整模型、评价、编制文档。续阶段详细计划、编制文档。软件可靠性设计令实践证明，保障软件可靠性最有效、最经济、最重要的手段是在软件设计阶段采取措施进行可靠性控制。0可靠性设计其实就是在常规的软件设计中，应用各种方法和技术，使程序设计在兼顾用户的功能和性能需求的同时，全面满足软件的可靠性要求。软件可靠性设计原则：（1）软件可靠性设计是软件设计的一部分，必须在软件的总体设计框架中使用，并且不能与其他设计原则相冲突。（2）软件可靠性设计在满足提高软件质量要求的前提下，以提高和保障软件可靠性为最终目标（3）软件可靠性设计应确定软件的可靠性目标，不能无限扩大化，并且排在功能度、用户需求和开发费用之后考虑。0软件可靠性设计技术主要有容错设计、检错设计和降低复杂度设计等技术。

## 第 5 页

软件可靠性设计提高系统可靠性的技术可以分为避错（排错）技术和容错技术。避错是通过技术评审、系统测试和正确性证明等技术，在系充正式运行之前避免、发现和改正错误容错是指系统在行过程中发生一定的硬件故障或软件错误时，仍能保持正常工作而不影响正确果的一种性能或措施。容错技术主要是采用冗余方法来消除故障的影响。冗余是指在正常系统运行所需的基础上加上一定数量的资源，包括信息、时间、硬件和软件。余是容错技术的基础，通过冗余资源的加入，可以使系统的可靠性得到较大的提高。主要的冗余技术有结构冗余（静态、动态、混合）、信息冗余、时间冗余和冗余附加4种。软件容错的主要方法是提供足够的冗余信息和算法程序，使系统在实际运行时能够及时发现程序设计错误，采取补救措施，以提高系统可靠性，保证整个系统的正常运行。软件容错技术主要有N版本程序设计、恢复块方法和防卫式程序设计等。软件可靠性设计令N版本程序设计：其设计思想是用N个具有相同功能的程序同时执行一项计算，结果通过多数表决来选择。其中N个版本的程序必须由不同的人独立设计，使用不同的方法、设计语言、开发环境和工具来实现目的是减少N个版本的程序在表决点上相关错误的概率。组1版本1输出正确结果组2版本2表决器组n版本n执行异常处理

## 第 6 页

软件可靠性设计令恢复块设计（动态冗余）：动态冗余又称为主动冗余，它是通过故障检测、故障定位及故障恢复等手段达到容错的目的。其主要方式是多重模块待机储备，当系统检测到某工作模块出现错误时，就用一个备用的模块来替代它并重新运行。各备用模块在其待机时，可与主模块一样工作，也可以不工作。前者叫热备份系统（双重系统），后者叫冷备份系统（双工系统、双份系统）。主块不验证测试合格后各块1不验证测试合格输出正确结果软件可靠性设计令二者比较后各块k验证测试合格不合格异常处理硬件运行环境错误检河方法恢复略实时注表19一1恢复块方法与N版本程序设讦的比较恢复块方法单机验证试程序后向恢复版本程序设计多机表决前向恢复0防卫式程序设计：是一种不采用任何传统的容错技术就能实现软件容错的方法，对于程序中存在的错误和不一致性，防卫式程序设计的基本思想是通过在程序中包含错误检查代码和错误恢复代码，使得一旦发生错误，程序就能撤销错误状态，恢复到一个已知的正确状态中去。其实现策略包括错误检测、破坏估计和错误恢复三个方面。

## 第 7 页

软件可靠性设计令双机容错技术．是一种软硬件结合的容错应用方案。该方案是由两台服务器和一个夕卜接共享磁盘阵列及相应的双机软件组成令双机容错系统采用 " 心跳 " 方法保证主系统与备用系统的联系。所谓心跳，是指主从系统之间表明各自系统当前的运行状态。一旦心跳信号表明主机相互按照一定的时间间隔发送通信信号系统发生故障，或者备用系统无法收到主系统的心跳信号，则系统的高可用性管理软件认为主系统发生故障，立即将系统资氵原转移到备用系统上，备用系统替代主系统工作，以保证系统正常运行和网络服务不间断。令工作模式：双机热备模式；双机互备模式；双机双工模式0集群技术就是将多台计算机组织起来进行协同工作，它是提高系统可用性和可靠性的一种技术。在集群系统中，每台计算机均承担部分计算任务和容错任务，当其中一台计算机出现故障时，系统使用集群软件将这台计算机从系统中隔出离去，通过各计篡机之间的负载转嫁机制完成新的负载分担同时向系统里人员发出警报。集群系统通过功能整合和故障过渡，实现了系统的高可用性和可靠性。令特点：可伸缩性、高可用性、可管理性、高性价比、高透明性。令分类：高性能计算集群、负载均衡集群、高可用性集群。软件可靠性设计0负载均衡是集群系统中的一项重要技术，可以提高集群系统的整体处理能力，也提高了系统的可靠顺目的是加快集群系统的响应速度，提高客户端访问的成功概率。集群的最大特征是多个节点的并行和共同工作，如何让所有节点承受的负荷平均，不出现局部过大负载或过轻负载的情况，是负载均衡的重要目的。0比较常用的负载均衡实现技术主要有以下几种：（1）基于特定软件的负载均衡（应用层）。很多网络协议都支持重定向功能，例如，基于HTTP重定向服务，其主要原理是服务器使用HTTP重定向指令，将一 ^ 客户端重新定位到另一个位置。服务器返回一个重定向响应，而不是返回请求的对象。客户端确认新地址然后重发请求，从而达到负载均衡的目的。（2）基于DNS的负载均衡属于传输层负载均衡技术，其主要原理是在DNS服务器中为同一个主机名配置多个地址，在应答DNS查询时，DNs服务器对每个查询将以DNs文件中主机记录的甲地址按顺序返回不同的解析纟吉果，将客户端的访问引导到不同的节点上去，使得不同的客户端访问不同的节点，从而达到负载均衡的目的。（3）基于NAT的负载均衡。将一个外部》p地址映射为多个内部》p地址，对每次连接需求动态地转换为一 ^ 内部节点的地址，将外部连接请求引到转换得到地址的那个节点，上从而达到负载均衡的目的。（4）反向代理负载均衡。将来自》nternet上的连接请求以反向代理的方式动态地转发给内部网络上的多个节点进行处理，从而达到负载均衡的目的。（5）混合型负载均衡

## 第 8 页

0软件可靠性测试由可靠性目标的确定、运行剖面的开发、测试用例的设计、测试实施、测试结果的软件可靠性测试与评价析等主要活动组成。令测试步骤：定义软件运行剖面（为软件的使用行为建模）性测试设计可靠性测试用例一实施可靠0软件可靠性评价3个过程：选择可靠性模型、收集可靠性数据、可靠性评估和预测。0选择可靠性模型考虑因素：模型假设的适用性、预测的能力与质量模型输出值能否满足可靠性评价需求、模型使用的简便性。0可靠性数据的收集：可靠性数据主要是指软件失效数据，是软件可靠性评价的基础，主要是在软件测试、实施阶段收集的。应采用的解决方法：及早确定所采用的的可靠性模型、制订可实施性较强的可靠性数据收集计划、重视软件测试数据的整理和分析、充分利用数据库来完成可靠性数据的存储和统计分析。0可靠性评估和预测：判断是否达到了可靠性目标，如未能达到要再投入多少；在软件系统投入实际运行一年或若干时间后，经过维护、升级和修改，软件能否达到交付或部分交付用户使用的可靠性水平。辅助方法：失效数据的图形分析法、试探性数据分析技术。', '系统架构设计师', @today + INTERVAL 14 DAY, 20, 1, 15
FROM DUAL WHERE @archBc IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM learn_card c WHERE c.bootcamp_id = @archBc AND c.is_deleted = 0
      AND (c.title = '软件可靠性基础' OR c.plan_date = @today + INTERVAL 14 DAY)
  );
SET @archDay = (SELECT id FROM learn_card WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '软件可靠性基础' OR plan_date = @today + INTERVAL 14 DAY) LIMIT 1);
INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status)
SELECT c.id, '系统架构设计师·软件可靠性基础', 1, 14, 14, 1 FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM paper p WHERE p.name = '系统架构设计师·软件可靠性基础' AND p.is_deleted = 0);
SET @archPaper = (SELECT id FROM paper WHERE name = '系统架构设计师·软件可靠性基础' AND is_deleted = 0 LIMIT 1);
UPDATE paper SET question_total = 14, status = 1, paper_cate_id = (SELECT id FROM paper_cate WHERE name = '系统架构设计师' AND is_deleted = 0 LIMIT 1)
WHERE id = @archPaper;
UPDATE learn_card SET paper_id = @archPaper WHERE id = @archDay;
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构14-01', '软件可靠性的定义是什么？它和硬件可靠性在复杂性、退化、唯一性和版本周期上有何不同？', '软件可靠性是软件在规定条件和规定时间内完成规定功能的能力。软件比硬件更复杂，失效多来自软件；软件没有物理退化；同一软件的各个拷贝相同，而硬件个体会有差异；软件版本更新通常比硬件更快。', '', 0, '软件可靠性基础', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构14-01' AND q.is_deleted = 0);
UPDATE question SET intro = '软件可靠性的定义是什么？它和硬件可靠性在复杂性、退化、唯一性和版本周期上有何不同？', answer = '软件可靠性是软件在规定条件和规定时间内完成规定功能的能力。软件比硬件更复杂，失效多来自软件；软件没有物理退化；同一软件的各个拷贝相同，而硬件个体会有差异；软件版本更新通常比硬件更快。', question_type = 0,
       knowledge_point = '软件可靠性基础', exam_subject = '系统架构设计师'
WHERE name = '架构14-01' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第1题', 1 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构14-01' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构14-02', '失效概率、可靠度、失效强度、MTTF、MTTR、MTBF 分别是什么？可用性怎样计算？', '失效概率是软件发生失效的概率，随时间增加并趋向于 1。可靠度等于 1 减去失效概率。失效强度是单位时间内出现失效的概率。MTTF 是失效前平均正常运行时间，MTTR 是平均修复时间，MTBF 等于 MTTF 加 MTTR。可用性等于 MTTF 除以 MTTF 与 MTTR 之和。', '', 0, '软件可靠性基础', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构14-02' AND q.is_deleted = 0);
UPDATE question SET intro = '失效概率、可靠度、失效强度、MTTF、MTTR、MTBF 分别是什么？可用性怎样计算？', answer = '失效概率是软件发生失效的概率，随时间增加并趋向于 1。可靠度等于 1 减去失效概率。失效强度是单位时间内出现失效的概率。MTTF 是失效前平均正常运行时间，MTTR 是平均修复时间，MTBF 等于 MTTF 加 MTTR。可用性等于 MTTF 除以 MTTF 与 MTTR 之和。', question_type = 0,
       knowledge_point = '软件可靠性基础', exam_subject = '系统架构设计师'
WHERE name = '架构14-02' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第2题', 2 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构14-02' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构14-03', '串联系统和并联系统的可靠性怎样计算？', '串联系统的可靠性等于各个设备可靠性的乘积，任一设备失效都会导致系统失效。并联系统要所有设备都失效，系统才失效，可靠性等于 1 减去各设备不可靠概率的乘积。', '', 0, '软件可靠性基础', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构14-03' AND q.is_deleted = 0);
UPDATE question SET intro = '串联系统和并联系统的可靠性怎样计算？', answer = '串联系统的可靠性等于各个设备可靠性的乘积，任一设备失效都会导致系统失效。并联系统要所有设备都失效，系统才失效，可靠性等于 1 减去各设备不可靠概率的乘积。', question_type = 0,
       knowledge_point = '软件可靠性基础', exam_subject = '系统架构设计师'
WHERE name = '架构14-03' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第3题', 3 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构14-03' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构14-04', '广义和狭义的软件可靠性测试有何不同？', '广义可靠性测试综合使用建模、统计、试验、分析和评价来评估可靠性。狭义可靠性测试是在预期使用环境中，按预定用例获取可靠性数据。', '', 0, '软件可靠性基础', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构14-04' AND q.is_deleted = 0);
UPDATE question SET intro = '广义和狭义的软件可靠性测试有何不同？', answer = '广义可靠性测试综合使用建模、统计、试验、分析和评价来评估可靠性。狭义可靠性测试是在预期使用环境中，按预定用例获取可靠性数据。', question_type = 0,
       knowledge_point = '软件可靠性基础', exam_subject = '系统架构设计师'
WHERE name = '架构14-04' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第4题', 4 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构14-04' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构14-05', '软件可靠性模型通常由哪几部分组成？大多数模型有哪三个共同假设？', '通常包括模型假设、性能度量、参数估计方法和数据要求。共同假设是代表性、独立性和相同性：测试数据能代表实际运行，失效彼此独立，并且建模时不区分失效严重程度。', '', 0, '软件可靠性基础', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构14-05' AND q.is_deleted = 0);
UPDATE question SET intro = '软件可靠性模型通常由哪几部分组成？大多数模型有哪三个共同假设？', answer = '通常包括模型假设、性能度量、参数估计方法和数据要求。共同假设是代表性、独立性和相同性：测试数据能代表实际运行，失效彼此独立，并且建模时不区分失效严重程度。', question_type = 0,
       knowledge_point = '软件可靠性基础', exam_subject = '系统架构设计师'
WHERE name = '架构14-05' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第5题', 5 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构14-05' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构14-06', '课件列出了哪些可靠性模型类别？种子法怎样估计残留错误数？', '包括种子法、失效率类、曲线拟合、可靠性增长、程序结构分析、输入域分类、执行路径分析、非齐次泊松过程、马尔可夫过程和贝叶斯模型等。种子法先在程序中故意放入已知错误，再根据测试发现的原有错误和诱导错误比例，估计还剩多少错误。', '', 0, '软件可靠性基础', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构14-06' AND q.is_deleted = 0);
UPDATE question SET intro = '课件列出了哪些可靠性模型类别？种子法怎样估计残留错误数？', answer = '包括种子法、失效率类、曲线拟合、可靠性增长、程序结构分析、输入域分类、执行路径分析、非齐次泊松过程、马尔可夫过程和贝叶斯模型等。种子法先在程序中故意放入已知错误，再根据测试发现的原有错误和诱导错误比例，估计还剩多少错误。', question_type = 0,
       knowledge_point = '软件可靠性基础', exam_subject = '系统架构设计师'
WHERE name = '架构14-06' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第6题', 6 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构14-06' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构14-07', '可靠性管理在需求、设计、编码、测试和实施阶段分别做什么？', '需求阶段确定可靠性目标和验收标准；设计阶段确定度量并做可靠性设计；编码阶段做单元可靠性测试和排错；测试阶段做集成与系统可靠性测试、建模和评价；实施阶段做验收测试并继续收集数据、调整模型。', '', 0, '软件可靠性基础', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构14-07' AND q.is_deleted = 0);
UPDATE question SET intro = '可靠性管理在需求、设计、编码、测试和实施阶段分别做什么？', answer = '需求阶段确定可靠性目标和验收标准；设计阶段确定度量并做可靠性设计；编码阶段做单元可靠性测试和排错；测试阶段做集成与系统可靠性测试、建模和评价；实施阶段做验收测试并继续收集数据、调整模型。', question_type = 0,
       knowledge_point = '软件可靠性基础', exam_subject = '系统架构设计师'
WHERE name = '架构14-07' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第7题', 7 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构14-07' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构14-08', '为什么说设计阶段是保障可靠性最有效的阶段？可靠性设计有哪些原则和技术？', '因为多数可靠性问题来自设计和实现，越早控制成本越低。设计必须纳入总体框架，以提高可靠性为目标，并且目标不能无限扩大，还要排在功能和费用之后考虑。技术包括容错、检错和降低复杂度。', '', 0, '软件可靠性基础', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构14-08' AND q.is_deleted = 0);
UPDATE question SET intro = '为什么说设计阶段是保障可靠性最有效的阶段？可靠性设计有哪些原则和技术？', answer = '因为多数可靠性问题来自设计和实现，越早控制成本越低。设计必须纳入总体框架，以提高可靠性为目标，并且目标不能无限扩大，还要排在功能和费用之后考虑。技术包括容错、检错和降低复杂度。', question_type = 0,
       knowledge_point = '软件可靠性基础', exam_subject = '系统架构设计师'
WHERE name = '架构14-08' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第8题', 8 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构14-08' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构14-09', '避错和容错有何不同？冗余通常包括哪几类？', '避错是在正式运行前发现并改正错误；容错是运行中即使出现故障，系统仍能保持正确结果。冗余包括结构冗余、信息冗余、时间冗余和冗余附加。', '', 0, '软件可靠性基础', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构14-09' AND q.is_deleted = 0);
UPDATE question SET intro = '避错和容错有何不同？冗余通常包括哪几类？', answer = '避错是在正式运行前发现并改正错误；容错是运行中即使出现故障，系统仍能保持正确结果。冗余包括结构冗余、信息冗余、时间冗余和冗余附加。', question_type = 0,
       knowledge_point = '软件可靠性基础', exam_subject = '系统架构设计师'
WHERE name = '架构14-09' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第9题', 9 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构14-09' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构14-10', 'N 版本程序设计、恢复块和防卫式程序设计分别怎样工作？', 'N 版本让多个独立开发、功能相同的程序同时运行，再按多数表决选出结果。恢复块先运行主块，验收不合格就切换到备用块。防卫式程序在代码中加入错误检查和恢复，发现错误后回到已知的正确状态。', '', 0, '软件可靠性基础', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构14-10' AND q.is_deleted = 0);
UPDATE question SET intro = 'N 版本程序设计、恢复块和防卫式程序设计分别怎样工作？', answer = 'N 版本让多个独立开发、功能相同的程序同时运行，再按多数表决选出结果。恢复块先运行主块，验收不合格就切换到备用块。防卫式程序在代码中加入错误检查和恢复，发现错误后回到已知的正确状态。', question_type = 0,
       knowledge_point = '软件可靠性基础', exam_subject = '系统架构设计师'
WHERE name = '架构14-10' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第10题', 10 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构14-10' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构14-11', '恢复块和 N 版本在运行环境、错误检测方法、恢复策略上有何不同？', '恢复块通常在单机上用验收测试检查，失败后向后恢复。N 版本通常在多机上运行，用表决选择结果，并做向前恢复。', '', 0, '软件可靠性基础', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构14-11' AND q.is_deleted = 0);
UPDATE question SET intro = '恢复块和 N 版本在运行环境、错误检测方法、恢复策略上有何不同？', answer = '恢复块通常在单机上用验收测试检查，失败后向后恢复。N 版本通常在多机上运行，用表决选择结果，并做向前恢复。', question_type = 0,
       knowledge_point = '软件可靠性基础', exam_subject = '系统架构设计师'
WHERE name = '架构14-11' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第11题', 11 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构14-11' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构14-12', '双机容错如何用心跳判断主机故障？三种工作模式是什么？', '主系统和备用系统按固定间隔互发心跳。备用系统收不到主系统心跳时，认为主机故障，并把资源切换到备用系统。模式有双机热备、双机互备和双机双工。', '', 0, '软件可靠性基础', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构14-12' AND q.is_deleted = 0);
UPDATE question SET intro = '双机容错如何用心跳判断主机故障？三种工作模式是什么？', answer = '主系统和备用系统按固定间隔互发心跳。备用系统收不到主系统心跳时，认为主机故障，并把资源切换到备用系统。模式有双机热备、双机互备和双机双工。', question_type = 0,
       knowledge_point = '软件可靠性基础', exam_subject = '系统架构设计师'
WHERE name = '架构14-12' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第12题', 12 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构14-12' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构14-13', '集群有哪些特点和分类？常见负载均衡技术有哪些？', '集群具有可伸缩、高可用、可管理、高性价比和高透明等特点，可分为高性能计算集群、负载均衡集群和高可用性集群。负载均衡可用 HTTP 重定向、DNS、NAT、反向代理或混合方式实现。', '', 0, '软件可靠性基础', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构14-13' AND q.is_deleted = 0);
UPDATE question SET intro = '集群有哪些特点和分类？常见负载均衡技术有哪些？', answer = '集群具有可伸缩、高可用、可管理、高性价比和高透明等特点，可分为高性能计算集群、负载均衡集群和高可用性集群。负载均衡可用 HTTP 重定向、DNS、NAT、反向代理或混合方式实现。', question_type = 0,
       knowledge_point = '软件可靠性基础', exam_subject = '系统架构设计师'
WHERE name = '架构14-13' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第13题', 13 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构14-13' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构14-14', '软件可靠性测试包括哪些活动？可靠性评价分哪三个过程？', '测试活动包括确定可靠性目标、开发运行剖面、设计测试用例、实施测试和分析结果。评价过程是选择可靠性模型、收集失效数据、进行评估和预测。', '', 0, '软件可靠性基础', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构14-14' AND q.is_deleted = 0);
UPDATE question SET intro = '软件可靠性测试包括哪些活动？可靠性评价分哪三个过程？', answer = '测试活动包括确定可靠性目标、开发运行剖面、设计测试用例、实施测试和分析结果。评价过程是选择可靠性模型、收集失效数据、进行评估和预测。', question_type = 0,
       knowledge_point = '软件可靠性基础', exam_subject = '系统架构设计师'
WHERE name = '架构14-14' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第14题', 14 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构14-14' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '软件可靠性的定义是什么？', '软件在规定条件和规定时间内完成规定功能的能力。', '系统架构设计师', 1 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '软件可靠性的定义是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '软件在规定条件和规定时间内完成规定功能的能力。', exam_subject = '系统架构设计师', order_num = 1, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '软件可靠性的定义是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '软件和硬件在失效原因上有何不同？', '硬件失效多与物理退化有关；软件不存在物理退化，失效主要来自设计和实现中的缺陷。', '系统架构设计师', 2 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '软件和硬件在失效原因上有何不同？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '硬件失效多与物理退化有关；软件不存在物理退化，失效主要来自设计和实现中的缺陷。', exam_subject = '系统架构设计师', order_num = 2, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '软件和硬件在失效原因上有何不同？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '可靠度和失效概率是什么关系？', '可靠度等于 1 减去失效概率。', '系统架构设计师', 3 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '可靠度和失效概率是什么关系？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '可靠度等于 1 减去失效概率。', exam_subject = '系统架构设计师', order_num = 3, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '可靠度和失效概率是什么关系？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'MTBF、MTTF 和 MTTR 是什么关系？', 'MTBF 等于 MTTF 加上 MTTR。', '系统架构设计师', 4 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'MTBF、MTTF 和 MTTR 是什么关系？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = 'MTBF 等于 MTTF 加上 MTTR。', exam_subject = '系统架构设计师', order_num = 4, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'MTBF、MTTF 和 MTTR 是什么关系？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '系统可用性怎样用 MTTF 和 MTTR 计算？', 'MTTF 除以 MTTF 与 MTTR 之和。', '系统架构设计师', 5 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '系统可用性怎样用 MTTF 和 MTTR 计算？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = 'MTTF 除以 MTTF 与 MTTR 之和。', exam_subject = '系统架构设计师', order_num = 5, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '系统可用性怎样用 MTTF 和 MTTR 计算？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '串联系统的可靠性怎样计算？', '等于各个组成部分可靠性的乘积。任一环节失效，系统就失效。', '系统架构设计师', 6 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '串联系统的可靠性怎样计算？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '等于各个组成部分可靠性的乘积。任一环节失效，系统就失效。', exam_subject = '系统架构设计师', order_num = 6, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '串联系统的可靠性怎样计算？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '并联系统什么时候才整体失效？', '所有并联部分都失效时，系统才失效。', '系统架构设计师', 7 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '并联系统什么时候才整体失效？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '所有并联部分都失效时，系统才失效。', exam_subject = '系统架构设计师', order_num = 7, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '并联系统什么时候才整体失效？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '可靠性模型的三个共同假设是什么？', '测试能代表实际运行，失效彼此独立，建模时不区分失效严重程度。', '系统架构设计师', 8 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '可靠性模型的三个共同假设是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '测试能代表实际运行，失效彼此独立，建模时不区分失效严重程度。', exam_subject = '系统架构设计师', order_num = 8, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '可靠性模型的三个共同假设是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '种子法怎样估计残留错误？', '先放入已知错误，再根据测试发现的原有错误和种子错误的比例来估计。', '系统架构设计师', 9 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '种子法怎样估计残留错误？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '先放入已知错误，再根据测试发现的原有错误和种子错误的比例来估计。', exam_subject = '系统架构设计师', order_num = 9, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '种子法怎样估计残留错误？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '避错和容错有何不同？', '避错是在运行前发现并改正错误；容错是运行中出现故障后仍保持正确工作。', '系统架构设计师', 10 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '避错和容错有何不同？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '避错是在运行前发现并改正错误；容错是运行中出现故障后仍保持正确工作。', exam_subject = '系统架构设计师', order_num = 10, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '避错和容错有何不同？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'N 版本程序设计怎样得到结果？', '多个独立开发的同功能程序同时运行，再按多数表决选出结果。', '系统架构设计师', 11 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'N 版本程序设计怎样得到结果？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '多个独立开发的同功能程序同时运行，再按多数表决选出结果。', exam_subject = '系统架构设计师', order_num = 11, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'N 版本程序设计怎样得到结果？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '恢复块设计失败后做什么？', '验收测试不通过时，切换到备用块重新运行。', '系统架构设计师', 12 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '恢复块设计失败后做什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '验收测试不通过时，切换到备用块重新运行。', exam_subject = '系统架构设计师', order_num = 12, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '恢复块设计失败后做什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '双机系统怎样发现主机故障？', '主备系统定时互发心跳；备用系统收不到主机心跳时，就接管资源。', '系统架构设计师', 13 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '双机系统怎样发现主机故障？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '主备系统定时互发心跳；备用系统收不到主机心跳时，就接管资源。', exam_subject = '系统架构设计师', order_num = 13, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '双机系统怎样发现主机故障？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '负载均衡的目的是什么？', '让集群中各节点承担的负荷尽量平均，加快响应并提高访问成功率。', '系统架构设计师', 14 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '负载均衡的目的是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '让集群中各节点承担的负荷尽量平均，加快响应并提高访问成功率。', exam_subject = '系统架构设计师', order_num = 14, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '负载均衡的目的是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '软件可靠性评价的三个过程是什么？', '选择可靠性模型、收集可靠性数据、进行评估和预测。', '系统架构设计师', 15 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '软件可靠性评价的三个过程是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '选择可靠性模型、收集可靠性数据、进行评估和预测。', exam_subject = '系统架构设计师', order_num = 15, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '软件可靠性评价的三个过程是什么？' AND is_deleted = 0;

-- 15 软件架构的演化和维护
UPDATE learn_card SET title = '软件架构的演化和维护', summary = '软件架构的演化和维护', content = '## 第 1 页

软件架构的演化和维护历年真题考情：本章节可能会考2分。第二版更新：第二版教材纯新增章节，历年尚未考过，无习题。对应第二版教材第10章，新增的内容是关于架构的演化和维护阶段，偏理论多，而且不像架构风格、质量属性那块容易出题，认为以扩展了解为主，大家听听视频课程掌握即可。软件架构演化和定义软件架构演化和定义面向对象软件架构演化软件架构演化方式分类软件架构演化原则软件架构演化评估大型网站架构演化软件架构维护令软件架构的演化和维护就是对架构进行修改和完善的过程，目的就是为了使软件能够适应环境的变化而进行的纠错性修改和完善性修改不断迭代的过程，直至满足用户需求。0本质上讲，软件架构的演化就是软件整体结构的演化，演化过程氵函盖软件架构的全生命周期，包括软件架构需求的获取、软件架构建模、软件架构文档、软件架构实现以及软件架构维护等阶段。0软件架构演化的重要性体现在：一是架构是整个系统的骨架，是软件系统具备诸多好的特性的保障；是软件架构作为软件蓝图为人们宏观管控软件系统的整体复杂和变化性提亻共了一条有效途径软件架构的演化能降低软件演化的成本的原因：（1）对系统的软件架构进行的形式化、可视化表示提高了软件的可构造性，便于软件演化。（2）软件架构设计方案涵盖的整体结构信息、配置信息、约束信息等有助于开发人员充分考虑未来可能出现的演化问题、演化情况和演化环境。（3）架构设计时对系统组件之间的耦合描述有助于软件系统的动态调整。0软件架构的定义包含组件、连接件、约束三大要素，这类软件架构演化主要关注的就是这三者之间的添加、修改和删除

## 第 2 页

面向对象软件架构演化令对象演化：在顺序图中，组件的实体是对象会对架构设计的动态行为产生影响的演化只包括两种。AddObject(AO)和De | eteObject(DO)令A0表示在顺序图中添加一个新的对象。这种演化一般是在系统需要添加新的对象来实现某种新的功能，或需要将现有对象的某个功能独立以增加架构灵活性的时候发生。0D0删除顺序图中现有的一个对象。这种演化一般在系统需要移除某个现有的功能，或需要合并某些对象及其功能来降低架构的复杂度的时候发生。0消息演化：将消息演化分为AddMessage(AM)、DeeteMessage(DM)、SwapMessageOrder(SMO)、5种。OverturnMessage(OM)、ChangeMessageModu | e(CMM)令AM增添一条新的消息产生在对象之间需要增加新的交互行为的时候。DM删除当前的一条消息产生在需要移除某个交互行为的时候，是AM的逆向演化。SM0交换两条消息的时间顺序，发生在需要改变两个交互行为之间关系的时候。0M反转消息的发送对象与接收对象，发生在需要修改某个交互行为本身的时候。CMM改变消息的发送或接收对象，发生在需要修改某个交互行为本身的时候。面向对象软件架构演化0复合片段演化：复合片段是对象交互关系的控制流描述，表示可能发生在不同场合的交互，与消息同属于连接件范畴。复合片段的演化分为AddFragment(AF)、DeleteFragment(DF)、FragmentTypeChange(FTC)和FragmentConditionChange(FCC)0FCC改变复合片段内部执行的条件，发生在改变当前控制流的执行条件时。自动机中与控制流执行条件相对应的转移包括两个，一个是符合条件时的转移，另一个是不符合条件时的转移，因此每次发生FFC演化时会同时修改这两个转移的触发事件。0AF在某几条消息上新增复合片段，发生在需要增添新的控制流时。复合片段所产生的分支是不同类型的。0DF删除某个现有的复合片段，发生在需要移除当前某段控制流时。DF与AF互为逆向演化过程。0FTC改变复合片段的类型，发生在需要改变某段控制流时。类型演化意味着交互流程的改变，般伴随着条件、内部执行序列的同时演化，可以视为复合片段的删除与添加的组合。0约束演化：即直接对约束信息进行添加和删除。0AC(AddConstrai(t)直接添加新的约束信息计是否满足新添加的约束要求。0DC()e《eteConstrai(t)直接移除某条约束信架构设计均会满足演化后的约束。会对架构设计产生直接的影响，需要判断当前设自，发生在去除某些不必要条件的时候，一般而言

## 第 3 页

软件架构演化方式的分类03种典型的分类方法；（1）按照软件架构的实现方式和实施粒度分类基于过程和函数的演化、面向对象的演化、基于组件的演化和基于架构的演化。（2）按照研究方法将软件架构演化方式分为4类：第1类是对演化的支持，如代码模块化的准则、可维护性的指示（如内聚和祸合）、代码重构等；第2类是版本和工程的管理工具；第3类是架构变换的形式方法，包括系统结构和行为变换的模型，以及架构演化的重现风格等；第4类是架构演化的成本收益分析，决定如何增加系统的弹性。（3）针对软件架构的演化过程是否处于系统运行时期，可以将软件架构演化分为静态演化和动态演化。0软件架构的演化时期包括：设计时演化、运行前演化、有限制运行时演化、运行时演化0软件架构静态演化主要是在设计时演化以及运行前演化。与此相对应的维护方法有3类更正性维护、适应性维护和完善性维护0软件的静态演化一般包括如下5个步骤软件理解：查阅软件文档，分析软件架构，识别系统组成元素及其之间的相互关系，提取系统的抽象表示形式。需求变更分析：静态演化往往是由于用户需求变化、系统运行出错和运行环境发生改变等原因所引起的，需要找出新的软件需求与原有的差异。演化计划：分析原系统，确定演化范围和成本，选择合适的演化计划。系统重构：根据演化计划对系统进行重构，使之适应当前的需求。系统测试：对演化后的系统进行测试，查找其中的错误和不足之处。软件架构演化方式的分类0一次完整软件架构演化过程可以看作经过一系列原子演化操作组合而成。所谓原子演化操作是指基于UML模型表示的软件架构，在逻辑语义上粒度最小的架构修改操作。每经过一次原子演化操作，架构会形成一个演化中间版本。0架构演化的可维护性度量基于一且件图表示的软件架构，在较高层次上评估架构的某个原子修改操作对整个架构所产生的影响。这些原子修改操作包括增加/删除模块间的亻衣赖、增加/删除模块间的接口、增加/删除模块、拆分/聚合模块等。0架构演化的可靠性评估基于用例图、部署图和顺序图，分析在架构模块的交互过程中某个原子演化操作对交互场景的可程度的影响。这些原子修改操作包括增加/删除消息、增加/删除交互对象、增加/删除/修改消息片段、增加/删除用例执行、增加/删除角色等。0动态演化是在系统运行期间的演化，需要在不停止系统功能的情况下完成演化，较之静态演化更加困难。具体发生在有限制的运行时演化和运行时演化阶段。

## 第 4 页

软件架构演化方式的分类0架构的动态演化主要来自两类需求．软件内部执行所导致的体系结构改变，例如，许多服务器端软件会在客户请求到达时创建新的组件来响应用户需求； @软件系统外部的请求对软件进行的重配置，例如，操作系统在升级时无须重新启动，在运行过程中就完成对体系结构的修改。软件的动态性分为3个级别：．交互动态性，要求数据在固定的结构下动态交互； @结构动态性，允许对结构进行修改，通常的形式是组件和连接件实例的添加和删除，这种动态性是研究和应用的主流；O架构动态性，允许软件架构的基本构造的变动，即结构可以被重定义，如新的组件类型的定义。0根据所修改的内容不同，软件的动态演化主要包括以下4个方面属性改名目前所有的ADL都支持对非功能属性的分析和规约，而在运行过程中，用户可能会对这一指标进行重新定义（如服务响应时间）。止匕行为变化：在运行过程中，用户需求变化或系统自身服务质量的调节都将引发软件行为的变化拓扑结构改变．如增删组件，增删连接件，改变组件与连接件之间的关联关系等。风格变化·一般软件演化后其架构风格应当保持不变，如果非要改变软件的架构风格，也只能将架构风格变为其衍生风格，如两层C/S到三层C/S。软件架构演化方式的分类0目前，实现软件架构动态演化的技术主要有两种：采用动态软件架构(DSA)和进行动态重配置DSA是指在运行时刻会发生变化的系统框架结构，允许在运行过程中通过框架结构的动态(DR)演化实现对架构的修改；DR从组件和连接件的配置入手，允许在运行过程中增删组件，增删连接件，修改连接关系等操作。0实现软件架构动态演化的基本原理是使DSA在可运行应用系统中以一类有状态、有行为、可操作的屮体显式地表示出来，并且被整个运行环境共享，作为整个系统运行的依据。也就是说，运彳亍时刻体系结构相关信息的改变可用来触发、驱动系统自身的动态调整。0系统必须提供SA动态演化的一些相关功能保存当前软件架构信息的功能、设置监控机制监视系统有无需求变化、保证演化操作原子性0DSA实施动态演化大体遵循以下4步．捕捉并分析需求变化 @获取或生成体系结构演化策略O根据步骤2得到的演化策略，选择适当的演化策略并实施演化； @演化后的评估与检测。0基于软件动态重配置的软件架构动态演化主要是指在软件部署之后对配置信息的修改，常常被用于系统动态升级时需要进行的配置信息修改。一般来说，动态重配置可能涉及的修改有：．简单任务的相关实现修改； @工作流实例任务的添加和删除：O组合任务流程中的个体修改： @ 任务输入来源的添加和删除：任务输入来源的优先级修改：固组合任务输出目标的添加和删除：组合任务输出目标的优先级修改等。0动态重配置模式：主从模式、中央控制模式、客户端/服务器模式、分布式控制模式。

## 第 5 页

软件架构演化原则1．演化成本控制原则2．进度可控原则3凤险可控原则4主体维持原则：保证软件系统主体行为稳定。系统总体结构优化原则6．平滑演化原则：演化速率趋于稔定。5．7．10．11．12．13．15．17．18目标一致原则8．模块独立演化原则9．影响可控原则复杂性可控原则有利于重构原则有利于重用原则14．适应新技术原则环境适应性原则16．标准侬从性原则质量向好原则适应新需求原则设计原则遵从性原则：判断架构设计原则是否被破坏。软件架构演化评估方法0根据演化过程是否己知可将评估过程分为：演化过程己知的评估和演化过程未知的评估0演化过程己知的评估其目的在于通过对架构演化过程进行度量，比较架构内部结构上的差异以及由此导致的外部质量属性上的变化，对该演化过程中相关质量属性进行评估。0架构演化评估的执行过程如图所示。图中A0和An表示一次完整演化前后的相邻版本的软件架构。每经过一次原子演化，即可得到一个架构中间演化版本Ai。对每个中间版本架构进行度量，得到架构Ai的质量属性度量值山。D（i一1，i）是版本间的质量属性距离。软件架构质量〈可维护性/可靠性）距离00D（0，l)刂02D（0，2）

## 第 6 页

软件架构演化评估方法0基于度量的架构演化评估方法，其基本思路在于通过对演化前后的软件架构进行度量比较架构内部结构上的差异以及由此导致的外部质量属性上的变化。具体包括：架构修改影响分析、监控演化过程、分析关键演化过程。当演化过程未知时，我们无法像演化过程已知时那样追踪架构在演化过程中的每一步变化，只能根据架构演化前后的度量结果逆向推测出架构发生了哪些改变，并分析这些改变与架构相关质量属性的关联关系。大型网站架构演化令主要解决大数据和高并发的问题。第一阶段：单体架构。演化前架构架构度量演化前架构度量结果推测架构演化演化后架构架构度量演化后架构度量结果比较架构质量属性变化是否符合架构演化应用服务器应用程序文件数据库应用服务器应用程序分析操作集合驱动因素第二阶段：垂直架构文件服务器文件数据库服务器数据库

## 第 7 页

大型网站架构演化第三阶段：使用缓存改善网站性第四阶段：使用服务集群改善网站并发处理能力第五阶段：数据库读写分离第六阶段：使用反向代理和CDN加速网站响应第七阶段：使用分布式文件系统和分布式数据库系统第八阶段：使用N。SQL和搜索引擎第九阶段：业务拆分第十阶段：分布式服务软件架构维护CDN服务器1反向代理服务器]负载均衡调服务器1B应用服务器1消息队列服务器1A应用服务器1分布式服务i服务分布式服务i服务器I应用程序地缓搜索引擎服务器I统一数据访问模块NoSQL服务器[服务器n分布式缓存服务器2分布式缓存服务器1远程分布式缓存式文件服务器n分布式文件服务器2分布式文件服务器I文件分布式数据库服务器2分布式数据库服务器1数据库令软件架构维护过程一般涉及架构知识管理、架构修改管理和架构版本管理0软件架构知识管理是对架构设计中所隐含的决策来源进行文档化表示，进而在架构维护过程中帮助维护人员对架构的修改进行完善的考虑，并能够为其他软件架构的相关活动提供参考。0架构知识的定义：架构知识：架构设计+架构设计决策。即需要说明在进行架构设计时采用此种架构的原因。0架构知识管理侧重于软件开发和实现过程所涉及的架构静态演化，从架构文档等信息来源中捕捉架构知识，进而提供架构的质量属性及其设计依据以进行记录和评价。0在软件架构修改管理中，一个主要的做法就是建立一个隔离区域保障该区域中任何修改对其他部分的影响比较小，甚至没有影响为此，需要明确修改规则、修改类型，以及可能的影响范围和副作用等。0软件架构版本管理为软件架构演化的版本演化控制、使用和评价等提供了可靠的亻衣据，并为架构演化量化度量奠定了基础。',
       category = '系统架构设计师', plan_date = @today + INTERVAL 15 DAY, status = 1, article_id = NULL
WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '架构学习卡片 15' OR title = '软件架构的演化和维护' OR plan_date = @today + INTERVAL 15 DAY);
INSERT INTO learn_card (bootcamp_id, title, summary, content, category, plan_date, est_minutes, status, order_num)
SELECT @archBc, '软件架构的演化和维护', '软件架构的演化和维护', '## 第 1 页

软件架构的演化和维护历年真题考情：本章节可能会考2分。第二版更新：第二版教材纯新增章节，历年尚未考过，无习题。对应第二版教材第10章，新增的内容是关于架构的演化和维护阶段，偏理论多，而且不像架构风格、质量属性那块容易出题，认为以扩展了解为主，大家听听视频课程掌握即可。软件架构演化和定义软件架构演化和定义面向对象软件架构演化软件架构演化方式分类软件架构演化原则软件架构演化评估大型网站架构演化软件架构维护令软件架构的演化和维护就是对架构进行修改和完善的过程，目的就是为了使软件能够适应环境的变化而进行的纠错性修改和完善性修改不断迭代的过程，直至满足用户需求。0本质上讲，软件架构的演化就是软件整体结构的演化，演化过程氵函盖软件架构的全生命周期，包括软件架构需求的获取、软件架构建模、软件架构文档、软件架构实现以及软件架构维护等阶段。0软件架构演化的重要性体现在：一是架构是整个系统的骨架，是软件系统具备诸多好的特性的保障；是软件架构作为软件蓝图为人们宏观管控软件系统的整体复杂和变化性提亻共了一条有效途径软件架构的演化能降低软件演化的成本的原因：（1）对系统的软件架构进行的形式化、可视化表示提高了软件的可构造性，便于软件演化。（2）软件架构设计方案涵盖的整体结构信息、配置信息、约束信息等有助于开发人员充分考虑未来可能出现的演化问题、演化情况和演化环境。（3）架构设计时对系统组件之间的耦合描述有助于软件系统的动态调整。0软件架构的定义包含组件、连接件、约束三大要素，这类软件架构演化主要关注的就是这三者之间的添加、修改和删除

## 第 2 页

面向对象软件架构演化令对象演化：在顺序图中，组件的实体是对象会对架构设计的动态行为产生影响的演化只包括两种。AddObject(AO)和De | eteObject(DO)令A0表示在顺序图中添加一个新的对象。这种演化一般是在系统需要添加新的对象来实现某种新的功能，或需要将现有对象的某个功能独立以增加架构灵活性的时候发生。0D0删除顺序图中现有的一个对象。这种演化一般在系统需要移除某个现有的功能，或需要合并某些对象及其功能来降低架构的复杂度的时候发生。0消息演化：将消息演化分为AddMessage(AM)、DeeteMessage(DM)、SwapMessageOrder(SMO)、5种。OverturnMessage(OM)、ChangeMessageModu | e(CMM)令AM增添一条新的消息产生在对象之间需要增加新的交互行为的时候。DM删除当前的一条消息产生在需要移除某个交互行为的时候，是AM的逆向演化。SM0交换两条消息的时间顺序，发生在需要改变两个交互行为之间关系的时候。0M反转消息的发送对象与接收对象，发生在需要修改某个交互行为本身的时候。CMM改变消息的发送或接收对象，发生在需要修改某个交互行为本身的时候。面向对象软件架构演化0复合片段演化：复合片段是对象交互关系的控制流描述，表示可能发生在不同场合的交互，与消息同属于连接件范畴。复合片段的演化分为AddFragment(AF)、DeleteFragment(DF)、FragmentTypeChange(FTC)和FragmentConditionChange(FCC)0FCC改变复合片段内部执行的条件，发生在改变当前控制流的执行条件时。自动机中与控制流执行条件相对应的转移包括两个，一个是符合条件时的转移，另一个是不符合条件时的转移，因此每次发生FFC演化时会同时修改这两个转移的触发事件。0AF在某几条消息上新增复合片段，发生在需要增添新的控制流时。复合片段所产生的分支是不同类型的。0DF删除某个现有的复合片段，发生在需要移除当前某段控制流时。DF与AF互为逆向演化过程。0FTC改变复合片段的类型，发生在需要改变某段控制流时。类型演化意味着交互流程的改变，般伴随着条件、内部执行序列的同时演化，可以视为复合片段的删除与添加的组合。0约束演化：即直接对约束信息进行添加和删除。0AC(AddConstrai(t)直接添加新的约束信息计是否满足新添加的约束要求。0DC()e《eteConstrai(t)直接移除某条约束信架构设计均会满足演化后的约束。会对架构设计产生直接的影响，需要判断当前设自，发生在去除某些不必要条件的时候，一般而言

## 第 3 页

软件架构演化方式的分类03种典型的分类方法；（1）按照软件架构的实现方式和实施粒度分类基于过程和函数的演化、面向对象的演化、基于组件的演化和基于架构的演化。（2）按照研究方法将软件架构演化方式分为4类：第1类是对演化的支持，如代码模块化的准则、可维护性的指示（如内聚和祸合）、代码重构等；第2类是版本和工程的管理工具；第3类是架构变换的形式方法，包括系统结构和行为变换的模型，以及架构演化的重现风格等；第4类是架构演化的成本收益分析，决定如何增加系统的弹性。（3）针对软件架构的演化过程是否处于系统运行时期，可以将软件架构演化分为静态演化和动态演化。0软件架构的演化时期包括：设计时演化、运行前演化、有限制运行时演化、运行时演化0软件架构静态演化主要是在设计时演化以及运行前演化。与此相对应的维护方法有3类更正性维护、适应性维护和完善性维护0软件的静态演化一般包括如下5个步骤软件理解：查阅软件文档，分析软件架构，识别系统组成元素及其之间的相互关系，提取系统的抽象表示形式。需求变更分析：静态演化往往是由于用户需求变化、系统运行出错和运行环境发生改变等原因所引起的，需要找出新的软件需求与原有的差异。演化计划：分析原系统，确定演化范围和成本，选择合适的演化计划。系统重构：根据演化计划对系统进行重构，使之适应当前的需求。系统测试：对演化后的系统进行测试，查找其中的错误和不足之处。软件架构演化方式的分类0一次完整软件架构演化过程可以看作经过一系列原子演化操作组合而成。所谓原子演化操作是指基于UML模型表示的软件架构，在逻辑语义上粒度最小的架构修改操作。每经过一次原子演化操作，架构会形成一个演化中间版本。0架构演化的可维护性度量基于一且件图表示的软件架构，在较高层次上评估架构的某个原子修改操作对整个架构所产生的影响。这些原子修改操作包括增加/删除模块间的亻衣赖、增加/删除模块间的接口、增加/删除模块、拆分/聚合模块等。0架构演化的可靠性评估基于用例图、部署图和顺序图，分析在架构模块的交互过程中某个原子演化操作对交互场景的可程度的影响。这些原子修改操作包括增加/删除消息、增加/删除交互对象、增加/删除/修改消息片段、增加/删除用例执行、增加/删除角色等。0动态演化是在系统运行期间的演化，需要在不停止系统功能的情况下完成演化，较之静态演化更加困难。具体发生在有限制的运行时演化和运行时演化阶段。

## 第 4 页

软件架构演化方式的分类0架构的动态演化主要来自两类需求．软件内部执行所导致的体系结构改变，例如，许多服务器端软件会在客户请求到达时创建新的组件来响应用户需求； @软件系统外部的请求对软件进行的重配置，例如，操作系统在升级时无须重新启动，在运行过程中就完成对体系结构的修改。软件的动态性分为3个级别：．交互动态性，要求数据在固定的结构下动态交互； @结构动态性，允许对结构进行修改，通常的形式是组件和连接件实例的添加和删除，这种动态性是研究和应用的主流；O架构动态性，允许软件架构的基本构造的变动，即结构可以被重定义，如新的组件类型的定义。0根据所修改的内容不同，软件的动态演化主要包括以下4个方面属性改名目前所有的ADL都支持对非功能属性的分析和规约，而在运行过程中，用户可能会对这一指标进行重新定义（如服务响应时间）。止匕行为变化：在运行过程中，用户需求变化或系统自身服务质量的调节都将引发软件行为的变化拓扑结构改变．如增删组件，增删连接件，改变组件与连接件之间的关联关系等。风格变化·一般软件演化后其架构风格应当保持不变，如果非要改变软件的架构风格，也只能将架构风格变为其衍生风格，如两层C/S到三层C/S。软件架构演化方式的分类0目前，实现软件架构动态演化的技术主要有两种：采用动态软件架构(DSA)和进行动态重配置DSA是指在运行时刻会发生变化的系统框架结构，允许在运行过程中通过框架结构的动态(DR)演化实现对架构的修改；DR从组件和连接件的配置入手，允许在运行过程中增删组件，增删连接件，修改连接关系等操作。0实现软件架构动态演化的基本原理是使DSA在可运行应用系统中以一类有状态、有行为、可操作的屮体显式地表示出来，并且被整个运行环境共享，作为整个系统运行的依据。也就是说，运彳亍时刻体系结构相关信息的改变可用来触发、驱动系统自身的动态调整。0系统必须提供SA动态演化的一些相关功能保存当前软件架构信息的功能、设置监控机制监视系统有无需求变化、保证演化操作原子性0DSA实施动态演化大体遵循以下4步．捕捉并分析需求变化 @获取或生成体系结构演化策略O根据步骤2得到的演化策略，选择适当的演化策略并实施演化； @演化后的评估与检测。0基于软件动态重配置的软件架构动态演化主要是指在软件部署之后对配置信息的修改，常常被用于系统动态升级时需要进行的配置信息修改。一般来说，动态重配置可能涉及的修改有：．简单任务的相关实现修改； @工作流实例任务的添加和删除：O组合任务流程中的个体修改： @ 任务输入来源的添加和删除：任务输入来源的优先级修改：固组合任务输出目标的添加和删除：组合任务输出目标的优先级修改等。0动态重配置模式：主从模式、中央控制模式、客户端/服务器模式、分布式控制模式。

## 第 5 页

软件架构演化原则1．演化成本控制原则2．进度可控原则3凤险可控原则4主体维持原则：保证软件系统主体行为稳定。系统总体结构优化原则6．平滑演化原则：演化速率趋于稔定。5．7．10．11．12．13．15．17．18目标一致原则8．模块独立演化原则9．影响可控原则复杂性可控原则有利于重构原则有利于重用原则14．适应新技术原则环境适应性原则16．标准侬从性原则质量向好原则适应新需求原则设计原则遵从性原则：判断架构设计原则是否被破坏。软件架构演化评估方法0根据演化过程是否己知可将评估过程分为：演化过程己知的评估和演化过程未知的评估0演化过程己知的评估其目的在于通过对架构演化过程进行度量，比较架构内部结构上的差异以及由此导致的外部质量属性上的变化，对该演化过程中相关质量属性进行评估。0架构演化评估的执行过程如图所示。图中A0和An表示一次完整演化前后的相邻版本的软件架构。每经过一次原子演化，即可得到一个架构中间演化版本Ai。对每个中间版本架构进行度量，得到架构Ai的质量属性度量值山。D（i一1，i）是版本间的质量属性距离。软件架构质量〈可维护性/可靠性）距离00D（0，l)刂02D（0，2）

## 第 6 页

软件架构演化评估方法0基于度量的架构演化评估方法，其基本思路在于通过对演化前后的软件架构进行度量比较架构内部结构上的差异以及由此导致的外部质量属性上的变化。具体包括：架构修改影响分析、监控演化过程、分析关键演化过程。当演化过程未知时，我们无法像演化过程已知时那样追踪架构在演化过程中的每一步变化，只能根据架构演化前后的度量结果逆向推测出架构发生了哪些改变，并分析这些改变与架构相关质量属性的关联关系。大型网站架构演化令主要解决大数据和高并发的问题。第一阶段：单体架构。演化前架构架构度量演化前架构度量结果推测架构演化演化后架构架构度量演化后架构度量结果比较架构质量属性变化是否符合架构演化应用服务器应用程序文件数据库应用服务器应用程序分析操作集合驱动因素第二阶段：垂直架构文件服务器文件数据库服务器数据库

## 第 7 页

大型网站架构演化第三阶段：使用缓存改善网站性第四阶段：使用服务集群改善网站并发处理能力第五阶段：数据库读写分离第六阶段：使用反向代理和CDN加速网站响应第七阶段：使用分布式文件系统和分布式数据库系统第八阶段：使用N。SQL和搜索引擎第九阶段：业务拆分第十阶段：分布式服务软件架构维护CDN服务器1反向代理服务器]负载均衡调服务器1B应用服务器1消息队列服务器1A应用服务器1分布式服务i服务分布式服务i服务器I应用程序地缓搜索引擎服务器I统一数据访问模块NoSQL服务器[服务器n分布式缓存服务器2分布式缓存服务器1远程分布式缓存式文件服务器n分布式文件服务器2分布式文件服务器I文件分布式数据库服务器2分布式数据库服务器1数据库令软件架构维护过程一般涉及架构知识管理、架构修改管理和架构版本管理0软件架构知识管理是对架构设计中所隐含的决策来源进行文档化表示，进而在架构维护过程中帮助维护人员对架构的修改进行完善的考虑，并能够为其他软件架构的相关活动提供参考。0架构知识的定义：架构知识：架构设计+架构设计决策。即需要说明在进行架构设计时采用此种架构的原因。0架构知识管理侧重于软件开发和实现过程所涉及的架构静态演化，从架构文档等信息来源中捕捉架构知识，进而提供架构的质量属性及其设计依据以进行记录和评价。0在软件架构修改管理中，一个主要的做法就是建立一个隔离区域保障该区域中任何修改对其他部分的影响比较小，甚至没有影响为此，需要明确修改规则、修改类型，以及可能的影响范围和副作用等。0软件架构版本管理为软件架构演化的版本演化控制、使用和评价等提供了可靠的亻衣据，并为架构演化量化度量奠定了基础。', '系统架构设计师', @today + INTERVAL 15 DAY, 20, 1, 16
FROM DUAL WHERE @archBc IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM learn_card c WHERE c.bootcamp_id = @archBc AND c.is_deleted = 0
      AND (c.title = '软件架构的演化和维护' OR c.plan_date = @today + INTERVAL 15 DAY)
  );
SET @archDay = (SELECT id FROM learn_card WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '软件架构的演化和维护' OR plan_date = @today + INTERVAL 15 DAY) LIMIT 1);
INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status)
SELECT c.id, '系统架构设计师·软件架构的演化和维护', 1, 15, 13, 1 FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM paper p WHERE p.name = '系统架构设计师·软件架构的演化和维护' AND p.is_deleted = 0);
SET @archPaper = (SELECT id FROM paper WHERE name = '系统架构设计师·软件架构的演化和维护' AND is_deleted = 0 LIMIT 1);
UPDATE paper SET question_total = 13, status = 1, paper_cate_id = (SELECT id FROM paper_cate WHERE name = '系统架构设计师' AND is_deleted = 0 LIMIT 1)
WHERE id = @archPaper;
UPDATE learn_card SET paper_id = @archPaper WHERE id = @archDay;
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构15-01', '软件架构演化和维护的目的是什么？架构演化为什么能降低演化成本？', '目的是通过纠错和完善，让软件适应环境变化，直到满足需求。架构演化能降低成本，是因为形式化和可视化的架构便于构造，设计时保留的结构、配置和约束信息有助于预判变化，组件之间的耦合描述也有助于动态调整。', '', 0, '软件架构的演化和维护', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构15-01' AND q.is_deleted = 0);
UPDATE question SET intro = '软件架构演化和维护的目的是什么？架构演化为什么能降低演化成本？', answer = '目的是通过纠错和完善，让软件适应环境变化，直到满足需求。架构演化能降低成本，是因为形式化和可视化的架构便于构造，设计时保留的结构、配置和约束信息有助于预判变化，组件之间的耦合描述也有助于动态调整。', question_type = 0,
       knowledge_point = '软件架构的演化和维护', exam_subject = '系统架构设计师'
WHERE name = '架构15-01' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第1题', 1 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构15-01' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构15-02', '面向对象架构演化中，对象演化和消息演化分别有哪些操作？', '对象演化包括增加对象和删除对象。消息演化包括增加消息、删除消息、交换消息顺序、反转消息方向，以及改变消息的发送或接收对象。', '', 0, '软件架构的演化和维护', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构15-02' AND q.is_deleted = 0);
UPDATE question SET intro = '面向对象架构演化中，对象演化和消息演化分别有哪些操作？', answer = '对象演化包括增加对象和删除对象。消息演化包括增加消息、删除消息、交换消息顺序、反转消息方向，以及改变消息的发送或接收对象。', question_type = 0,
       knowledge_point = '软件架构的演化和维护', exam_subject = '系统架构设计师'
WHERE name = '架构15-02' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第2题', 2 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构15-02' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构15-03', '复合片段演化和约束演化分别包括哪些操作？', '复合片段演化包括增加片段、删除片段、改变片段类型和改变片段条件。约束演化是直接增加或删除约束。', '', 0, '软件架构的演化和维护', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构15-03' AND q.is_deleted = 0);
UPDATE question SET intro = '复合片段演化和约束演化分别包括哪些操作？', answer = '复合片段演化包括增加片段、删除片段、改变片段类型和改变片段条件。约束演化是直接增加或删除约束。', question_type = 0,
       knowledge_point = '软件架构的演化和维护', exam_subject = '系统架构设计师'
WHERE name = '架构15-03' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第3题', 3 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构15-03' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构15-04', '按实现粒度、研究方法和是否处于运行期，架构演化可以怎样分类？', '按粒度可分为基于过程和函数、面向对象、基于组件和基于架构的演化。按研究方法可分为对演化的支持、版本和工程管理、架构变换的形式方法，以及成本收益分析。按时期可分为静态演化和动态演化。', '', 0, '软件架构的演化和维护', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构15-04' AND q.is_deleted = 0);
UPDATE question SET intro = '按实现粒度、研究方法和是否处于运行期，架构演化可以怎样分类？', answer = '按粒度可分为基于过程和函数、面向对象、基于组件和基于架构的演化。按研究方法可分为对演化的支持、版本和工程管理、架构变换的形式方法，以及成本收益分析。按时期可分为静态演化和动态演化。', question_type = 0,
       knowledge_point = '软件架构的演化和维护', exam_subject = '系统架构设计师'
WHERE name = '架构15-04' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第4题', 4 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构15-04' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构15-05', '静态演化通常分哪五步？它和动态演化有何不同？', '软件理解、需求变更分析、演化计划、系统重构和系统测试。静态演化发生在设计时或运行前；动态演化发生在系统运行期间，并且通常不能停止系统功能。', '', 0, '软件架构的演化和维护', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构15-05' AND q.is_deleted = 0);
UPDATE question SET intro = '静态演化通常分哪五步？它和动态演化有何不同？', answer = '软件理解、需求变更分析、演化计划、系统重构和系统测试。静态演化发生在设计时或运行前；动态演化发生在系统运行期间，并且通常不能停止系统功能。', question_type = 0,
       knowledge_point = '软件架构的演化和维护', exam_subject = '系统架构设计师'
WHERE name = '架构15-05' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第5题', 5 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构15-05' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构15-06', '动态演化的需求来自哪里？软件动态性分哪三个级别？', '一类来自软件内部执行引起的结构变化，另一类来自外部请求对系统的重配置。动态性分为交互动态性、结构动态性和架构动态性。', '', 0, '软件架构的演化和维护', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构15-06' AND q.is_deleted = 0);
UPDATE question SET intro = '动态演化的需求来自哪里？软件动态性分哪三个级别？', answer = '一类来自软件内部执行引起的结构变化，另一类来自外部请求对系统的重配置。动态性分为交互动态性、结构动态性和架构动态性。', question_type = 0,
       knowledge_point = '软件架构的演化和维护', exam_subject = '系统架构设计师'
WHERE name = '架构15-06' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第6题', 6 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构15-06' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构15-07', '动态演化可能修改哪些内容？实现动态演化的两种主要技术是什么？', '可能修改属性、行为、拓扑结构和风格。两种主要技术是动态软件架构和动态重配置。前者允许运行时改变框架结构，后者从组件和连接件的配置入手做增删和改连。', '', 0, '软件架构的演化和维护', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构15-07' AND q.is_deleted = 0);
UPDATE question SET intro = '动态演化可能修改哪些内容？实现动态演化的两种主要技术是什么？', answer = '可能修改属性、行为、拓扑结构和风格。两种主要技术是动态软件架构和动态重配置。前者允许运行时改变框架结构，后者从组件和连接件的配置入手做增删和改连。', question_type = 0,
       knowledge_point = '软件架构的演化和维护', exam_subject = '系统架构设计师'
WHERE name = '架构15-07' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第7题', 7 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构15-07' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构15-08', 'DSA 实施动态演化大体遵循哪四步？动态重配置可能修改哪些配置？', '捕捉并分析需求变化，获取或生成演化策略，选择并实施演化，然后评估和检测。动态重配置可能修改任务实现、增删任务、调整流程、改变输入来源或输出目标及其优先级。', '', 0, '软件架构的演化和维护', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构15-08' AND q.is_deleted = 0);
UPDATE question SET intro = 'DSA 实施动态演化大体遵循哪四步？动态重配置可能修改哪些配置？', answer = '捕捉并分析需求变化，获取或生成演化策略，选择并实施演化，然后评估和检测。动态重配置可能修改任务实现、增删任务、调整流程、改变输入来源或输出目标及其优先级。', question_type = 0,
       knowledge_point = '软件架构的演化和维护', exam_subject = '系统架构设计师'
WHERE name = '架构15-08' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第8题', 8 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构15-08' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构15-09', '课件列出的架构演化原则中，主体维持、平滑演化和设计原则遵从分别强调什么？', '主体维持要求演化后系统的主体行为保持稳定。平滑演化要求演化速率趋于稳定。设计原则遵从要求检查原来的架构设计原则是否被破坏。', '', 0, '软件架构的演化和维护', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构15-09' AND q.is_deleted = 0);
UPDATE question SET intro = '课件列出的架构演化原则中，主体维持、平滑演化和设计原则遵从分别强调什么？', answer = '主体维持要求演化后系统的主体行为保持稳定。平滑演化要求演化速率趋于稳定。设计原则遵从要求检查原来的架构设计原则是否被破坏。', question_type = 0,
       knowledge_point = '软件架构的演化和维护', exam_subject = '系统架构设计师'
WHERE name = '架构15-09' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第9题', 9 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构15-09' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构15-10', '演化过程已知和未知时，评估方法有何不同？', '过程已知时，可以沿着每次原子演化度量中间版本，比较质量属性变化。过程未知时，只能比较演化前后的度量结果，再反推发生了哪些改变。', '', 0, '软件架构的演化和维护', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构15-10' AND q.is_deleted = 0);
UPDATE question SET intro = '演化过程已知和未知时，评估方法有何不同？', answer = '过程已知时，可以沿着每次原子演化度量中间版本，比较质量属性变化。过程未知时，只能比较演化前后的度量结果，再反推发生了哪些改变。', question_type = 0,
       knowledge_point = '软件架构的演化和维护', exam_subject = '系统架构设计师'
WHERE name = '架构15-10' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第10题', 10 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构15-10' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构15-11', '大型网站架构演化的十个阶段大致解决什么问题？', '从单体架构开始，经过垂直拆分、缓存、服务集群、数据库读写分离、反向代理和 CDN、分布式文件和数据库、NoSQL 和搜索引擎、业务拆分，最后到分布式服务，逐步解决大数据和高并发问题。', '', 0, '软件架构的演化和维护', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构15-11' AND q.is_deleted = 0);
UPDATE question SET intro = '大型网站架构演化的十个阶段大致解决什么问题？', answer = '从单体架构开始，经过垂直拆分、缓存、服务集群、数据库读写分离、反向代理和 CDN、分布式文件和数据库、NoSQL 和搜索引擎、业务拆分，最后到分布式服务，逐步解决大数据和高并发问题。', question_type = 0,
       knowledge_point = '软件架构的演化和维护', exam_subject = '系统架构设计师'
WHERE name = '架构15-11' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第11题', 11 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构15-11' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构15-12', '架构维护通常涉及哪三类管理？架构知识为什么等于架构设计加上设计决策？', '架构知识管理、架构修改管理和架构版本管理。只保存设计结果还不够，还要记录为什么采用这种设计，维护人员才能判断修改是否合理。', '', 0, '软件架构的演化和维护', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构15-12' AND q.is_deleted = 0);
UPDATE question SET intro = '架构维护通常涉及哪三类管理？架构知识为什么等于架构设计加上设计决策？', answer = '架构知识管理、架构修改管理和架构版本管理。只保存设计结果还不够，还要记录为什么采用这种设计，维护人员才能判断修改是否合理。', question_type = 0,
       knowledge_point = '软件架构的演化和维护', exam_subject = '系统架构设计师'
WHERE name = '架构15-12' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第12题', 12 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构15-12' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构15-13', '架构修改管理为什么要建立隔离区域？版本管理为演化提供什么？', '隔离区域让局部修改尽量不影响其他部分。版本管理为演化控制、使用和评价提供依据，也为量化度量打下基础。', '', 0, '软件架构的演化和维护', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构15-13' AND q.is_deleted = 0);
UPDATE question SET intro = '架构修改管理为什么要建立隔离区域？版本管理为演化提供什么？', answer = '隔离区域让局部修改尽量不影响其他部分。版本管理为演化控制、使用和评价提供依据，也为量化度量打下基础。', question_type = 0,
       knowledge_point = '软件架构的演化和维护', exam_subject = '系统架构设计师'
WHERE name = '架构15-13' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第13题', 13 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构15-13' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '软件架构演化本质上是在演化什么？', '软件的整体结构。它覆盖从需求、建模、文档、实现到维护的全过程。', '系统架构设计师', 1 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '软件架构演化本质上是在演化什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '软件的整体结构。它覆盖从需求、建模、文档、实现到维护的全过程。', exam_subject = '系统架构设计师', order_num = 1, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '软件架构演化本质上是在演化什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '顺序图中的对象演化只有哪两种？', '增加对象和删除对象。', '系统架构设计师', 2 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '顺序图中的对象演化只有哪两种？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '增加对象和删除对象。', exam_subject = '系统架构设计师', order_num = 2, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '顺序图中的对象演化只有哪两种？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '静态演化和动态演化发生在什么时期？', '静态演化发生在设计时或运行前；动态演化发生在系统运行期间。', '系统架构设计师', 3 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '静态演化和动态演化发生在什么时期？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '静态演化发生在设计时或运行前；动态演化发生在系统运行期间。', exam_subject = '系统架构设计师', order_num = 3, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '静态演化和动态演化发生在什么时期？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '静态演化的五个步骤是什么？', '软件理解、需求变更分析、演化计划、系统重构、系统测试。', '系统架构设计师', 4 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '静态演化的五个步骤是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '软件理解、需求变更分析、演化计划、系统重构、系统测试。', exam_subject = '系统架构设计师', order_num = 4, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '静态演化的五个步骤是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '结构动态性通常指什么变化？', '在运行中增加或删除组件和连接件实例。', '系统架构设计师', 5 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '结构动态性通常指什么变化？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '在运行中增加或删除组件和连接件实例。', exam_subject = '系统架构设计师', order_num = 5, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '结构动态性通常指什么变化？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '实现动态演化的两种主要技术是什么？', '动态软件架构和动态重配置。', '系统架构设计师', 6 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '实现动态演化的两种主要技术是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '动态软件架构和动态重配置。', exam_subject = '系统架构设计师', order_num = 6, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '实现动态演化的两种主要技术是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'DSA 实施动态演化的四步是什么？', '分析需求变化，生成演化策略，实施演化，再做评估和检测。', '系统架构设计师', 7 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'DSA 实施动态演化的四步是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '分析需求变化，生成演化策略，实施演化，再做评估和检测。', exam_subject = '系统架构设计师', order_num = 7, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'DSA 实施动态演化的四步是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '主体维持原则要求什么？', '演化过程中保持软件系统的主体行为稳定。', '系统架构设计师', 8 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '主体维持原则要求什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '演化过程中保持软件系统的主体行为稳定。', exam_subject = '系统架构设计师', order_num = 8, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '主体维持原则要求什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '演化过程未知时怎样评估架构变化？', '比较演化前后的度量结果，再反推架构发生了哪些改变及其对质量属性的影响。', '系统架构设计师', 9 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '演化过程未知时怎样评估架构变化？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '比较演化前后的度量结果，再反推架构发生了哪些改变及其对质量属性的影响。', exam_subject = '系统架构设计师', order_num = 9, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '演化过程未知时怎样评估架构变化？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '大型网站架构演化主要解决哪两类问题？', '大数据和高并发。', '系统架构设计师', 10 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '大型网站架构演化主要解决哪两类问题？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '大数据和高并发。', exam_subject = '系统架构设计师', order_num = 10, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '大型网站架构演化主要解决哪两类问题？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '架构知识为什么不只是架构设计本身？', '还要记录做出这些设计决策的原因，便于后续维护和评价。', '系统架构设计师', 11 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '架构知识为什么不只是架构设计本身？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '还要记录做出这些设计决策的原因，便于后续维护和评价。', exam_subject = '系统架构设计师', order_num = 11, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '架构知识为什么不只是架构设计本身？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '架构修改管理为什么要设隔离区域？', '让该区域中的修改尽量不影响系统其他部分。', '系统架构设计师', 12 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '架构修改管理为什么要设隔离区域？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '让该区域中的修改尽量不影响系统其他部分。', exam_subject = '系统架构设计师', order_num = 12, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '架构修改管理为什么要设隔离区域？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '架构版本管理有什么作用？', '为演化过程的控制、使用和评价提供依据，并支持量化度量。', '系统架构设计师', 13 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '架构版本管理有什么作用？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '为演化过程的控制、使用和评价提供依据，并支持量化度量。', exam_subject = '系统架构设计师', order_num = 13, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '架构版本管理有什么作用？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '软件动态性的三个级别是什么？', '交互动态性、结构动态性、架构动态性。', '系统架构设计师', 14 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '软件动态性的三个级别是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '交互动态性、结构动态性、架构动态性。', exam_subject = '系统架构设计师', order_num = 14, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '软件动态性的三个级别是什么？' AND is_deleted = 0;

-- 16 未来信息综合技术
UPDATE learn_card SET title = '未来信息综合技术', summary = '未来信息综合技术', content = '## 第 1 页

未来信息综合技术历年真题考情：本章节可能会考2一3分。第二版更新：本章节是第二版教材完全新增的章节，第二版教材里对应第11章，但实际还没有完全覆盖到架构考的超纲新技术知识点，比如本章节下的课后习题，有不少都是教材里没有的，大家可以重点掌握教材内容。信息物理系统信息物理系统人工智能机器人边缘计算数字孪生云计算和大数据令信息物理系统(cps)是控制系统、嵌入式系统的扩展与延伸其涉及的相关底层理论技术源于对嵌入式技术的应用与提升。0通过集成先进的感知、计算、通信、控制等信息技术和自动控制技术，构建了物理空间与信息空间中人、机、物、环境、信息等要素相互映射、适时交互、高效协同的复杂系统，实现系统内资源配置和运行的按需响应、决速迭代、动态优化。0cps的本质就是构建一套信息空间与物理空间之间基于数据自动流动的状态感知、实时分析、科学决策、精准执行的闭环赋能体系，解决生产制造、应用服务过程中的复杂和不确定性问题，提高资源配置效率，实现资源优化。1，cps的体系架构单元级cps。是具有不可分割性的cps最小单元，是具备可感知、可计算、可交互、可延展、自决策功能的cps最小单元，一 ^ 智能部件、一个工业机器人或一个智能机床都可能是一个cps最小单元。（2）系统级cps。多个最小单元（单元级）通过工业网络（如工业现场总线、工业以太网等），实现更大范围、更宽领域的数据自动流动，实现了多个单元级cps的互联、互通和互操作，进一步提高制造资源优化配置的广度、深度和精度。包含互联互通、即插即用、边缘网关、数据互操作、协同控制、监视与诊断等功能。其中互连互通、边缘网关和数据互操作主要实现单元级cps的异构集成；即插即用主要在系统级cps实现组件管理，包括组（单元级cps）的识别，配置，更新和删除等功能：协同控制是指对多个单元级cps的联动和协同控制等；监视与诊断主要是对单元级cps的状态实时监控和诊断其是否昼备应有的能力。

## 第 2 页

信息物理系统（3）sos级。多个系统级cps的有机组合构成s。s级cps。例如，多个工序（系统的cps）形成一个车间级的cps或者形成整个工厂的cps。主要实现数据的汇聚从而对内进行资产的优化和对夕卜形成运营优化服务。其主要功能包括：数据存储、数据融合、分布式计算、大数据分析、数据服务，并在数据服务的基础上形成了资产性能管理和运营优化服务。2，cps的技术体系令cps技术体系主要分为cps总体技术、cps支撑技术、cps核心技术令cps总体技术主要包括系统架构、异构系统集成、安全技术、试验验证技术等，是cps的顶层设计技术；令cps支撑技术主要包括智能感知、嵌入式软件、数据库、人机交互、中间件、SDN（软件定义网络）、物联网、大数据等，是基于cps应用的支撑；令cps核心技术主要包括虚实融合控制、智能装备、MBD、数字孪生技术、现场总线、工业以太网、CAX\\MES\\ERP\\PLM\\CRM\\SCM等，是cps的基础技术。令上述技术体系可以分为四大核心技术要素即 " 一硬 " （感知和自动控制）、一软（工业软一平台 " （工业云和智能服务平台）。其中感知和自动控制是件）、一网 " （工业网络）、cps实现的硬件支撑；工业软件固化了cps计算和数据流程的规则，是cps的核心工业网络是互联互通和数据传输的网络载体；工业云和智能服务平台是cps数据氵匚聚和支撑上层解决方案的基，对夕卜提供资源管控和能力服务。信息物理系统令cps的典型应用场景：（1）智能设计。在产品及工艺设计、工厂设计过程中的大部分工作都可以在虚拟空间中进行仿真，并实现迭代和改进。包括产品及工艺设计、生产线/工厂设计。（2）智能生产。cps可以打破生产过程的信息孤岛现象，实现设备的互联互通，实现生产过程监控，合理管理和调度各种生产资源，优化生产计划，达到资源和制造协同，实现 " 制造 " 到 " 智造 " 的升级。包块设备0里、生产管理、柔性制造。（3）智能服务。通过cps按照需要形成本地与远程云服务相互协作、个体与群体、群体与系统的相互协同一体化工业云服务体系，能够更好地服务于生产，解决装备运行日益复杂、使用难度日益增大的困扰，实现智能装备的协同优化，支持企业用户经济性、安全性和高效经营目标落地。包括健康管理、智能维护、远程征兆性诊断、协同优化、共享服务。（4）智能应用。将设计者、生产者和使用者的单调角色转变为新价值创造的参与者，并通过新型价值链的创建反馈到产业链的转型，从根本上调动各个参与者的积极性，实现制造业转型。包括无人装备、产业链互动、价值链言令cps建设路径：cps体系设计、单元级cps建设、系统级cps建设和s。s级建设阶段。

## 第 3 页

人工智能0人工智能(AI)是利用数字计算机或者数字计算机控制的机器模拟、延伸和扩展人的智能，感知环境、获取知识并使用知识获得最佳结果的理论、方法、技术及应用系统。0人工智能的目标是了解智能的实质，并生产出一种新的能以人类智能相似的方式做出反应的智能机器。该领域的研究包括机器人、自然语言处理、计算机视觉和专家系统0根据人工智能是否能真正实现推理、思考和解决问题，可以将人工智能分为弱人工智能和强人工智能0人工智能关键技术1自然语言处理(NLP)。研究实现人与计算机之间用自然语言进行有效通信的各种理论和方法。主要包括机器翻译（从一种自然语言到另夕卜一种自然语言的翻译）、语义理解（利用计算机理解文本篇章内容，并回答相关问题）和问答系统（让计算机像人类一样用自然语言与人交流）等。2计算机视觉。是使用计算机模仿人类视觉系统的科学，让计算机拥有类似人类提取、处理、理解和分析图像以及图像序列的能力，将图像分析任务分解为便于管理的小块任务。知识图谱。就是扌巴所有不同种类的信息连接在一起而得到的一个关系网络，提供了从 " 关系 " 的3，角度去分析问题的能力。一般用于反欺诈、不一致性验证等问题。4人机交互(HCI)。主要研究人和计算机之间的信息交换。5虚拟现实或增强现实(VR/AR)。以计算机为核心的新型视听技术结合相关科学技术，在一定范围内生成与真实环境在视觉、听觉等方面高度近似的数字化环境6机器学习(ML)。以数据为基础，通过研究样本数据寻找规律，并根据所得规律对未来数据进彳分页测。目前，机器学习广泛应用于数据挖掘、计算机视觉、自然语言处理、生物特征识别等领域。人工智能令按照学习模式的不同，机器学习可分为监督学习、无监督学习、半监督学习、强化学习。其中，监督学习需要提供标注的样本集，无监督学习不需要提供标注的样本集，半监督学习需要提供少量标注的样本，而强化学习需要反馈机制。令监督学习是利用己标记的有限训练数据集，通过某种学习策略/方法建立一个模型，从而实现对新数据/实例的标记（分类）/映射。在自然语言处理、信息检索、文本挖掘、于写体辨识、垃圾由阝件侦测等领域获得了广泛应用。令无监督学习是利用无标记的有限数据描述隐藏在未标记数据中的结构/规律。无监督学习不需要以人工标注数据作为训练样本，这样不仅便于压缩数据存储、减少计算量、提升算法速度，还可以避免正负样本偏移引起的分类错误问题。无监督学习主要用于经济预测、异常检测、数据挖掘、图像处理、模式识别等领域。令半监督学习可以利用少量的标氵主样本和大量的未标识样本进行讠川练和分类，从而达到减少标注代价、提高学习能力的目的。半监督学习的算法首先试图对未标识数据进行建模，在此基础上再对标识的数据进行预测。例如，图论推理算法或者拉普拉斯支持向量机等。令强化学习可以学习从环境状态到行为的映射，使得智能体选择的行为能够获得环境的最大奖赏最终目标是使外部环境对学习系统在某种意义下的评价最佳。在机器人控制、无人驾驶、工业控制等领域获得成功应用。

## 第 4 页

人工智能令按照学习方法的不同，机器学习可分为传统机器学习和深度学习。区别在于，传统机器学习的领域特征需要手动完成，且需要大量领域专业知识；冻度学习不需要人工特征提取，但需要大量的训练数据集以及强大的服务器来提供算力。令传统机器学习从一些观测（训练）样本出发试图发现不能通过原理分析获得的规律，实现对未来数据行为或趋势的准确预测。在自然语言处理、语音识别、图像识别、信息检索等许多计算机领域获得了广泛应用。令深度学习是一种基于多层神经网络并以海量数据作为输入规则的自学习方法，依靠提供给它的大量实际行为数据（训练数据集），进行参数和规则调整。深度学习更注重特征学习的重要性。令机器学习的常见算法还包括迁移学习、主动学习和演化学习令迁移学习是指当在某些领域无法取得足够多的数据进行模型训练时，利用另一领域数据获得的关系进行的学习。主要在变量有限的小规模应用中使用，如基于传感器网络的定位、文字分类和图像分类等。令主动学习通过一定的算法查询最有用的未标记样本，并交由专家进行标记，然后用查询到的样本训练分类模型来提高模型的精度0演化学习基于演化算法提供的优化工具设计机器学习算法，针对机器学习任务中存在大量的复杂优化问题，应用于分类、聚类、规则发现、特征选择等机器学习与数据挖掘问题中。算法通常维护一个解的集合，并通过启发式算子来从现有的解产生新解，并通过挑选更好的解进入下一次循环不断提高解的质量。0人工智能目前典型应用：chatgpt机器人令机器人技术已经准备进入4．0时代。所讠胃机器人4．0时代，就是把云端大脑分布在各个地方，充分利用边缘计算的优势提供高性价比的服务，扌巴要完成任务的记忆场景的知识和常识很好地组合起来，实现规模化部署。特别强调机器人除了具有感知能力实现智能协作，还应该具有一定的理解和决策能力，进行更加自主的服务令我们目前的服务机器人大多可以做到物体识另刂和人脸识别。在机器人生0时代，我们需要加上更强的自适应能力令机器人生0的核心技术云一边一端的无缝协同计算。云一边端一体的机器人系统是面向大规模机器人的服务平台，信息处理1，和生成主要在云一边一端上分布处理完成。通常情况下，云侧可以提亻共高性能的计算和知识存储，边缘侧用来进一步处理数据并实现协同和共享。机器人端只用完成实时操作的功能持续学习与协同学习。希望机器人可以通过少量数据来建立基本的识别能力，然后可以自主地去找到更多的相关数据并进行自动标注。然后用这些自主得到的数据来对自己已有的模型进行重新训练来提高性能。3知识图谱。而要更加动态和个化的知识，而要和机器人的感知与决策能力相结合4场景自适应。主动观察场景内人和物之间的变化，预测可能发生的事件，从而影响之后的行动模式。这个技术的关踺问题在于场景预测能力。就是机器人通过对场景内的各种人和物进行纟田致的观察，结合相关的知识和模型进行分析，并预测之后事件即将发生的时间，改变自己的行为模式。数据安全。既要保证端到端的安全传输，也要保障服务器端的安全存储。5，

## 第 5 页

机器人令如果按照要求的控制方式分类，机器人可分为操作机器人、程序机器人、示教再现机器人、智能机器人和综合机器人1．操作机器人。典型代表是在核电站处理放射性物质时远距离进行操作的机器人。2．程序机器人。可以按预先给定的程序、条件、位置进行作业。3．示教再现机器人。机器人可以将所教的操作过程自动地记录在磁盘、磁带等存储器中，当需要再现操作时，可重复所教过的动作过程。示教方法有直接示教与遥控示教两种。4．智能机器人。既可以进行预先设定的动作，还可以按照工作环境的改变而变换动作。5．综合机器人。由操纵机器人、示教再现机器人、智能机器人组合而成的机器人，如火星机器人。整个系统可以看作是由地面指令操纵的操作机器人。令如果按照应用行业来分，机器人可分为工业机器人、服务机器人和特殊领域机器人边缘计算令边缘计算将数据的处理、应用程序的运行甚至一些功能服务的实现，由网络中心下放到网络边缘的节点上。在网络边缘侧的智能网关上就近采集并且处理数据，不需要将大量未处理的原生数据上传到远处的大数据平台。0采用边缘计算的方式，海量数据能够就近处理大量的设备也能实现高效协同的工作，诸多问题迎刃而解。因此，边缘计算理论上可满足许多行业在敏捷性、实时性、数据优化、应用智能，以及安全与隐私保护等方面的关诞需求。0边缘计算的业务本质是云计算在数据中心之外汇聚节点的延伸和演进，主要包括云边缘、边缘云和云化网关三类落地形态；以 " 边云协同 " 和 " 边缘智能 " 为核心能力发展方向；软件平台需要考虑导入云理念、云架构、云技术，提供端到端实时、协同式智能、可信赖、可动态重置等能力；硬件平台需要考虑异构计算能力（1）云边缘：是云服务在边缘侧的延伸，逻辑上仍是云服务，主要的能力提供依赖于云服务或需要与云服务紧密协同。（2）边缘云：是在边缘侧构建中小规模云服务能力，边缘服务能力主要由边缘云提供（3）云化网关：以云化技术与能力重构原有嵌入式网关系统，云化网关在边缘侧提供协议/接口转换、边缘计算等能力部署在云侧的控制器提供边缘节点的资源调度、应用管理与业务编排等能力。

## 第 6 页

边缘计算令边缘计算具有以下特点：联接性是边缘计算的（1）联接性边缘计算具备丰富的联接功能。。所联接物理对象的多样性及应用场景的多样性，需要（2）数据第一入口：边缘计算作为物理世界到数字世界的桥梁，是数据的第一入口拥有大量、实时、完整的数据，可基于数据全生命周期进行管理与价值创造，将更好的支撑预测性维护、资产效率与0里等创新应用。（3）约束性边缘计算产品需适配工业现场相对恶劣的工作条件与运行环境，如防电磁、防尘、防爆、抗振动、抗电流/电压波动等。在工业互联场景下，对边缘计算设备的功耗、成本、空间也有较高的要求。（4）分布性边缘计算实际部署天然具备分布式特征。这要求边缘计算支持分布式计算与存储、实现分布式资源的动态调度与统一管理、支撑分布式智能、具备分布式安全等能力。0边云协同：边缘计算与云计算各有所长，云计算擅长全局性、非实时、长周期的大数据处理与分析，能够在长周期维护、业务决策支撑等领域发挥优势·边缘计算更适用局部性、实时、短周期数据的处理与分析，能更好地支撑本地业务的实时智能化决策与执行0边缘计算既靠近执行单元，更是云端所需高价值数据的采集和初步处理单元，可以更好地支撑云端应用：反之，云计算通过大数据分析优化输出的业务规则或模型可以下发到边缘侧，边缘计算基于新的业务规则或模型运行。0主要包括六种协同：边缘计算（1）资源协同：边缘节点提供计算、存储、网络、虚拟化等基础设施资源、具有本地资源调度里能力，同时可与云端协同，接受并执行云端资源调度管理策略，包括边缘节点的设备管理、资源管理以及网络连接管理。（2）数据协同：边缘节点主要负责现场/终端数据的采集，按照规则或数据模型对数据进行初步处理与分析，并将处理结果以及相关数据上传给云端：云端提供海量数据的存储、分析与价值挖掘（3）智能协同：边缘节点按照A《模型执行推理，实现分布式智能厶师开展A丨的集中式模型训练，并将模型下发边缘节点（4）应用里协同：边缘节点提供应用部署与运行环境，并对本节点多个应用的生命周期进行0里调度：云端主要提供应用开发、测试环境，以及应用的生命周期管理能力（5）业务管理协同：边缘节点提供模块化、微服务化的应用/数字孪生/网络等应用实例：云端主要提供按照客户需求实现应用/数字孪生/网络等的业务编排能力。（6）服务协同：边缘节点按照云端策略实现部分as服务通过ECSaas与云端saas的协同实现面向客户的按需saas服务：云端主要提供sas服务在云端和边缘节点的服务分布策略以及云端承担的saas服务能力。0边缘计算的应用场合智慧园区、安卓云与云游戏、视频监控、工业互联网、Cloud

## 第 7 页

数字孪生体令数字孪生体技术是跨层级、跨尺度的现实世界和虚拟世界建立沟通的桥梁令数字孪生体是现有或将有的物理实体对象的数字模型，通过实测、仿真和数据分析来实时感知、诊断、预物理实体对象的状态，通过优亻囗指令来调控物理实体对象的行为，通过相关数字模型间的相互学习来进化自身，同时改进利益相关方在物理实体对象生命周期内的决策。0关踺技术1．建模。建模的目的是将我们对物理世界的理解进行简化和模型化。而数字孪生体的目的或本质是辶过数字化和模型化，用信息换能量，以使少的能量消除各种物理实体、特别是复杂系统的不确定性。需求指标、生存期阶段和空间尺度构成了数字孪生体建模技术体系的三维空间。2肪真。如果说建模是模型化我们对物理世界或问题的理解，那么仿真就是验证和确认这种理解的正确性和有效生所以，数字化模型的仿真技术是创建和运行数字孪生体、保证数字孪生体与对应物理实体实现有效闭环的核心技术仿真是将包含了确定性规律和完整机理的模型转化成软件的方式来模拟物理世界的一种技术只要模型正确，并拥有了完整的输入信息和环境数据，就可以基本准确地反映物理世界的特性和参数。3．其他技术。VR、AR以及MR等增强现实技术、数字线程、系统工程和MBSE、物联网、云计算、雾计算、边缘计算、大数据技术、机器学习和区块链技术。0数字孪生体主要应用于制造、产业、城市和战场云计算0云计算概念的内涵包含两个方面．平台和应用。平台即基础设施，其地位相当于pc上的操作系统，云计算应用程序需要构建在平台之上；云计算应用所需的计算与存储通常在 " 云端 " 完成，客户端需要通过互联网访问计算与存储能力0云计算的服务方式软件即服务(saas)。在saas的服务模式下，服务提供商将应用软件统一部署在云计算平台上，客户根据需要通过互联网向服务提供商订购应用软件服务，服务提供商根据客户所订购软件的数量、时间的长短等因素收费，并且通过标准浏览器向客户提供应用服务。平台即服务(paas)。在paas模式下，服务提供商将分布式开发环境与平台作为一种服务来提供。这是一种分布式平台服务，厂商提供开发环境、服务器平台、硬件资源等服务给客户，客户在服务提供商平台的基础上定制开发自己的应用程序，并通过其服务器和互联网传递给其他客户。基础设施即服务(laas)。在laas模式下，服务提供商将多台服务器组成的 " 云端 " 基础设施作为计量服务提供给客户。具体来说，服务提供商将内存、 | /0设备、存储和计算能力等整合为一个虚拟的资源池，为客户提供所需要的存储资源、虚拟化服务器等服务。0在灵活性方面，saas灵活性依次增强。0在方便性方面，laas方便性依次增强。

## 第 8 页

云计算0云计算的部署模式1）公有云。在公有云模式下，云基础设施是公开的，可以自由地分配给公众。企业、学术界与政府机构都可以拥有和0里公用云，并实现对公有云的操作。公有云能够以低廉的价格为最终用户提供有吸引力的服务，创造新的业务价值。2）社区云。在社区云模式下，云基础设施分配给一些社区组纟只所专有这些组织共同关注任务、安全需求、政策等信息。云基础设施被社区内的一个或多个组纟只所拥有、管理及操作。 " 社区云 " 是 " 公有云 " 范畴内的一个纟且成部分。3）私有云。在私有云模式下，云基础服务设施分配给由多种用户组成的单个组织。它可以被这个组织或其他第三方组织所拥有、管理及操作。4）混合云。合云是公有云、私有云和社区云的一且口。由于安全和控制原因，并非所有的企业信息都能放置在公有云上，因此企业将会使用混合云模式。大数据令大数据是指其大小或复杂性无法通过现有常用的软件工具，以合理的成本并在可接受的时限内对其进行捕获、管理和处理的数据集。这些困难包括数据的收入、存储、搜索、共享、分析和可视化。0大数据的特点．大规模、高速度、多样化、可变性、复杂等。令大数据分析的分析步骤，大致分为数据获取/记录、信息抽取/清洗/注记、数据集成/聚集/表现、数据分析/建模和数据解释5个主要阶段。令大娄居的应用领域：制造业、服务业、交通行业、医疗行业',
       category = '系统架构设计师', plan_date = @today + INTERVAL 16 DAY, status = 1, article_id = NULL
WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '架构学习卡片 16' OR title = '未来信息综合技术' OR plan_date = @today + INTERVAL 16 DAY);
INSERT INTO learn_card (bootcamp_id, title, summary, content, category, plan_date, est_minutes, status, order_num)
SELECT @archBc, '未来信息综合技术', '未来信息综合技术', '## 第 1 页

未来信息综合技术历年真题考情：本章节可能会考2一3分。第二版更新：本章节是第二版教材完全新增的章节，第二版教材里对应第11章，但实际还没有完全覆盖到架构考的超纲新技术知识点，比如本章节下的课后习题，有不少都是教材里没有的，大家可以重点掌握教材内容。信息物理系统信息物理系统人工智能机器人边缘计算数字孪生云计算和大数据令信息物理系统(cps)是控制系统、嵌入式系统的扩展与延伸其涉及的相关底层理论技术源于对嵌入式技术的应用与提升。0通过集成先进的感知、计算、通信、控制等信息技术和自动控制技术，构建了物理空间与信息空间中人、机、物、环境、信息等要素相互映射、适时交互、高效协同的复杂系统，实现系统内资源配置和运行的按需响应、决速迭代、动态优化。0cps的本质就是构建一套信息空间与物理空间之间基于数据自动流动的状态感知、实时分析、科学决策、精准执行的闭环赋能体系，解决生产制造、应用服务过程中的复杂和不确定性问题，提高资源配置效率，实现资源优化。1，cps的体系架构单元级cps。是具有不可分割性的cps最小单元，是具备可感知、可计算、可交互、可延展、自决策功能的cps最小单元，一 ^ 智能部件、一个工业机器人或一个智能机床都可能是一个cps最小单元。（2）系统级cps。多个最小单元（单元级）通过工业网络（如工业现场总线、工业以太网等），实现更大范围、更宽领域的数据自动流动，实现了多个单元级cps的互联、互通和互操作，进一步提高制造资源优化配置的广度、深度和精度。包含互联互通、即插即用、边缘网关、数据互操作、协同控制、监视与诊断等功能。其中互连互通、边缘网关和数据互操作主要实现单元级cps的异构集成；即插即用主要在系统级cps实现组件管理，包括组（单元级cps）的识别，配置，更新和删除等功能：协同控制是指对多个单元级cps的联动和协同控制等；监视与诊断主要是对单元级cps的状态实时监控和诊断其是否昼备应有的能力。

## 第 2 页

信息物理系统（3）sos级。多个系统级cps的有机组合构成s。s级cps。例如，多个工序（系统的cps）形成一个车间级的cps或者形成整个工厂的cps。主要实现数据的汇聚从而对内进行资产的优化和对夕卜形成运营优化服务。其主要功能包括：数据存储、数据融合、分布式计算、大数据分析、数据服务，并在数据服务的基础上形成了资产性能管理和运营优化服务。2，cps的技术体系令cps技术体系主要分为cps总体技术、cps支撑技术、cps核心技术令cps总体技术主要包括系统架构、异构系统集成、安全技术、试验验证技术等，是cps的顶层设计技术；令cps支撑技术主要包括智能感知、嵌入式软件、数据库、人机交互、中间件、SDN（软件定义网络）、物联网、大数据等，是基于cps应用的支撑；令cps核心技术主要包括虚实融合控制、智能装备、MBD、数字孪生技术、现场总线、工业以太网、CAX\\MES\\ERP\\PLM\\CRM\\SCM等，是cps的基础技术。令上述技术体系可以分为四大核心技术要素即 " 一硬 " （感知和自动控制）、一软（工业软一平台 " （工业云和智能服务平台）。其中感知和自动控制是件）、一网 " （工业网络）、cps实现的硬件支撑；工业软件固化了cps计算和数据流程的规则，是cps的核心工业网络是互联互通和数据传输的网络载体；工业云和智能服务平台是cps数据氵匚聚和支撑上层解决方案的基，对夕卜提供资源管控和能力服务。信息物理系统令cps的典型应用场景：（1）智能设计。在产品及工艺设计、工厂设计过程中的大部分工作都可以在虚拟空间中进行仿真，并实现迭代和改进。包括产品及工艺设计、生产线/工厂设计。（2）智能生产。cps可以打破生产过程的信息孤岛现象，实现设备的互联互通，实现生产过程监控，合理管理和调度各种生产资源，优化生产计划，达到资源和制造协同，实现 " 制造 " 到 " 智造 " 的升级。包块设备0里、生产管理、柔性制造。（3）智能服务。通过cps按照需要形成本地与远程云服务相互协作、个体与群体、群体与系统的相互协同一体化工业云服务体系，能够更好地服务于生产，解决装备运行日益复杂、使用难度日益增大的困扰，实现智能装备的协同优化，支持企业用户经济性、安全性和高效经营目标落地。包括健康管理、智能维护、远程征兆性诊断、协同优化、共享服务。（4）智能应用。将设计者、生产者和使用者的单调角色转变为新价值创造的参与者，并通过新型价值链的创建反馈到产业链的转型，从根本上调动各个参与者的积极性，实现制造业转型。包括无人装备、产业链互动、价值链言令cps建设路径：cps体系设计、单元级cps建设、系统级cps建设和s。s级建设阶段。

## 第 3 页

人工智能0人工智能(AI)是利用数字计算机或者数字计算机控制的机器模拟、延伸和扩展人的智能，感知环境、获取知识并使用知识获得最佳结果的理论、方法、技术及应用系统。0人工智能的目标是了解智能的实质，并生产出一种新的能以人类智能相似的方式做出反应的智能机器。该领域的研究包括机器人、自然语言处理、计算机视觉和专家系统0根据人工智能是否能真正实现推理、思考和解决问题，可以将人工智能分为弱人工智能和强人工智能0人工智能关键技术1自然语言处理(NLP)。研究实现人与计算机之间用自然语言进行有效通信的各种理论和方法。主要包括机器翻译（从一种自然语言到另夕卜一种自然语言的翻译）、语义理解（利用计算机理解文本篇章内容，并回答相关问题）和问答系统（让计算机像人类一样用自然语言与人交流）等。2计算机视觉。是使用计算机模仿人类视觉系统的科学，让计算机拥有类似人类提取、处理、理解和分析图像以及图像序列的能力，将图像分析任务分解为便于管理的小块任务。知识图谱。就是扌巴所有不同种类的信息连接在一起而得到的一个关系网络，提供了从 " 关系 " 的3，角度去分析问题的能力。一般用于反欺诈、不一致性验证等问题。4人机交互(HCI)。主要研究人和计算机之间的信息交换。5虚拟现实或增强现实(VR/AR)。以计算机为核心的新型视听技术结合相关科学技术，在一定范围内生成与真实环境在视觉、听觉等方面高度近似的数字化环境6机器学习(ML)。以数据为基础，通过研究样本数据寻找规律，并根据所得规律对未来数据进彳分页测。目前，机器学习广泛应用于数据挖掘、计算机视觉、自然语言处理、生物特征识别等领域。人工智能令按照学习模式的不同，机器学习可分为监督学习、无监督学习、半监督学习、强化学习。其中，监督学习需要提供标注的样本集，无监督学习不需要提供标注的样本集，半监督学习需要提供少量标注的样本，而强化学习需要反馈机制。令监督学习是利用己标记的有限训练数据集，通过某种学习策略/方法建立一个模型，从而实现对新数据/实例的标记（分类）/映射。在自然语言处理、信息检索、文本挖掘、于写体辨识、垃圾由阝件侦测等领域获得了广泛应用。令无监督学习是利用无标记的有限数据描述隐藏在未标记数据中的结构/规律。无监督学习不需要以人工标注数据作为训练样本，这样不仅便于压缩数据存储、减少计算量、提升算法速度，还可以避免正负样本偏移引起的分类错误问题。无监督学习主要用于经济预测、异常检测、数据挖掘、图像处理、模式识别等领域。令半监督学习可以利用少量的标氵主样本和大量的未标识样本进行讠川练和分类，从而达到减少标注代价、提高学习能力的目的。半监督学习的算法首先试图对未标识数据进行建模，在此基础上再对标识的数据进行预测。例如，图论推理算法或者拉普拉斯支持向量机等。令强化学习可以学习从环境状态到行为的映射，使得智能体选择的行为能够获得环境的最大奖赏最终目标是使外部环境对学习系统在某种意义下的评价最佳。在机器人控制、无人驾驶、工业控制等领域获得成功应用。

## 第 4 页

人工智能令按照学习方法的不同，机器学习可分为传统机器学习和深度学习。区别在于，传统机器学习的领域特征需要手动完成，且需要大量领域专业知识；冻度学习不需要人工特征提取，但需要大量的训练数据集以及强大的服务器来提供算力。令传统机器学习从一些观测（训练）样本出发试图发现不能通过原理分析获得的规律，实现对未来数据行为或趋势的准确预测。在自然语言处理、语音识别、图像识别、信息检索等许多计算机领域获得了广泛应用。令深度学习是一种基于多层神经网络并以海量数据作为输入规则的自学习方法，依靠提供给它的大量实际行为数据（训练数据集），进行参数和规则调整。深度学习更注重特征学习的重要性。令机器学习的常见算法还包括迁移学习、主动学习和演化学习令迁移学习是指当在某些领域无法取得足够多的数据进行模型训练时，利用另一领域数据获得的关系进行的学习。主要在变量有限的小规模应用中使用，如基于传感器网络的定位、文字分类和图像分类等。令主动学习通过一定的算法查询最有用的未标记样本，并交由专家进行标记，然后用查询到的样本训练分类模型来提高模型的精度0演化学习基于演化算法提供的优化工具设计机器学习算法，针对机器学习任务中存在大量的复杂优化问题，应用于分类、聚类、规则发现、特征选择等机器学习与数据挖掘问题中。算法通常维护一个解的集合，并通过启发式算子来从现有的解产生新解，并通过挑选更好的解进入下一次循环不断提高解的质量。0人工智能目前典型应用：chatgpt机器人令机器人技术已经准备进入4．0时代。所讠胃机器人4．0时代，就是把云端大脑分布在各个地方，充分利用边缘计算的优势提供高性价比的服务，扌巴要完成任务的记忆场景的知识和常识很好地组合起来，实现规模化部署。特别强调机器人除了具有感知能力实现智能协作，还应该具有一定的理解和决策能力，进行更加自主的服务令我们目前的服务机器人大多可以做到物体识另刂和人脸识别。在机器人生0时代，我们需要加上更强的自适应能力令机器人生0的核心技术云一边一端的无缝协同计算。云一边端一体的机器人系统是面向大规模机器人的服务平台，信息处理1，和生成主要在云一边一端上分布处理完成。通常情况下，云侧可以提亻共高性能的计算和知识存储，边缘侧用来进一步处理数据并实现协同和共享。机器人端只用完成实时操作的功能持续学习与协同学习。希望机器人可以通过少量数据来建立基本的识别能力，然后可以自主地去找到更多的相关数据并进行自动标注。然后用这些自主得到的数据来对自己已有的模型进行重新训练来提高性能。3知识图谱。而要更加动态和个化的知识，而要和机器人的感知与决策能力相结合4场景自适应。主动观察场景内人和物之间的变化，预测可能发生的事件，从而影响之后的行动模式。这个技术的关踺问题在于场景预测能力。就是机器人通过对场景内的各种人和物进行纟田致的观察，结合相关的知识和模型进行分析，并预测之后事件即将发生的时间，改变自己的行为模式。数据安全。既要保证端到端的安全传输，也要保障服务器端的安全存储。5，

## 第 5 页

机器人令如果按照要求的控制方式分类，机器人可分为操作机器人、程序机器人、示教再现机器人、智能机器人和综合机器人1．操作机器人。典型代表是在核电站处理放射性物质时远距离进行操作的机器人。2．程序机器人。可以按预先给定的程序、条件、位置进行作业。3．示教再现机器人。机器人可以将所教的操作过程自动地记录在磁盘、磁带等存储器中，当需要再现操作时，可重复所教过的动作过程。示教方法有直接示教与遥控示教两种。4．智能机器人。既可以进行预先设定的动作，还可以按照工作环境的改变而变换动作。5．综合机器人。由操纵机器人、示教再现机器人、智能机器人组合而成的机器人，如火星机器人。整个系统可以看作是由地面指令操纵的操作机器人。令如果按照应用行业来分，机器人可分为工业机器人、服务机器人和特殊领域机器人边缘计算令边缘计算将数据的处理、应用程序的运行甚至一些功能服务的实现，由网络中心下放到网络边缘的节点上。在网络边缘侧的智能网关上就近采集并且处理数据，不需要将大量未处理的原生数据上传到远处的大数据平台。0采用边缘计算的方式，海量数据能够就近处理大量的设备也能实现高效协同的工作，诸多问题迎刃而解。因此，边缘计算理论上可满足许多行业在敏捷性、实时性、数据优化、应用智能，以及安全与隐私保护等方面的关诞需求。0边缘计算的业务本质是云计算在数据中心之外汇聚节点的延伸和演进，主要包括云边缘、边缘云和云化网关三类落地形态；以 " 边云协同 " 和 " 边缘智能 " 为核心能力发展方向；软件平台需要考虑导入云理念、云架构、云技术，提供端到端实时、协同式智能、可信赖、可动态重置等能力；硬件平台需要考虑异构计算能力（1）云边缘：是云服务在边缘侧的延伸，逻辑上仍是云服务，主要的能力提供依赖于云服务或需要与云服务紧密协同。（2）边缘云：是在边缘侧构建中小规模云服务能力，边缘服务能力主要由边缘云提供（3）云化网关：以云化技术与能力重构原有嵌入式网关系统，云化网关在边缘侧提供协议/接口转换、边缘计算等能力部署在云侧的控制器提供边缘节点的资源调度、应用管理与业务编排等能力。

## 第 6 页

边缘计算令边缘计算具有以下特点：联接性是边缘计算的（1）联接性边缘计算具备丰富的联接功能。。所联接物理对象的多样性及应用场景的多样性，需要（2）数据第一入口：边缘计算作为物理世界到数字世界的桥梁，是数据的第一入口拥有大量、实时、完整的数据，可基于数据全生命周期进行管理与价值创造，将更好的支撑预测性维护、资产效率与0里等创新应用。（3）约束性边缘计算产品需适配工业现场相对恶劣的工作条件与运行环境，如防电磁、防尘、防爆、抗振动、抗电流/电压波动等。在工业互联场景下，对边缘计算设备的功耗、成本、空间也有较高的要求。（4）分布性边缘计算实际部署天然具备分布式特征。这要求边缘计算支持分布式计算与存储、实现分布式资源的动态调度与统一管理、支撑分布式智能、具备分布式安全等能力。0边云协同：边缘计算与云计算各有所长，云计算擅长全局性、非实时、长周期的大数据处理与分析，能够在长周期维护、业务决策支撑等领域发挥优势·边缘计算更适用局部性、实时、短周期数据的处理与分析，能更好地支撑本地业务的实时智能化决策与执行0边缘计算既靠近执行单元，更是云端所需高价值数据的采集和初步处理单元，可以更好地支撑云端应用：反之，云计算通过大数据分析优化输出的业务规则或模型可以下发到边缘侧，边缘计算基于新的业务规则或模型运行。0主要包括六种协同：边缘计算（1）资源协同：边缘节点提供计算、存储、网络、虚拟化等基础设施资源、具有本地资源调度里能力，同时可与云端协同，接受并执行云端资源调度管理策略，包括边缘节点的设备管理、资源管理以及网络连接管理。（2）数据协同：边缘节点主要负责现场/终端数据的采集，按照规则或数据模型对数据进行初步处理与分析，并将处理结果以及相关数据上传给云端：云端提供海量数据的存储、分析与价值挖掘（3）智能协同：边缘节点按照A《模型执行推理，实现分布式智能厶师开展A丨的集中式模型训练，并将模型下发边缘节点（4）应用里协同：边缘节点提供应用部署与运行环境，并对本节点多个应用的生命周期进行0里调度：云端主要提供应用开发、测试环境，以及应用的生命周期管理能力（5）业务管理协同：边缘节点提供模块化、微服务化的应用/数字孪生/网络等应用实例：云端主要提供按照客户需求实现应用/数字孪生/网络等的业务编排能力。（6）服务协同：边缘节点按照云端策略实现部分as服务通过ECSaas与云端saas的协同实现面向客户的按需saas服务：云端主要提供sas服务在云端和边缘节点的服务分布策略以及云端承担的saas服务能力。0边缘计算的应用场合智慧园区、安卓云与云游戏、视频监控、工业互联网、Cloud

## 第 7 页

数字孪生体令数字孪生体技术是跨层级、跨尺度的现实世界和虚拟世界建立沟通的桥梁令数字孪生体是现有或将有的物理实体对象的数字模型，通过实测、仿真和数据分析来实时感知、诊断、预物理实体对象的状态，通过优亻囗指令来调控物理实体对象的行为，通过相关数字模型间的相互学习来进化自身，同时改进利益相关方在物理实体对象生命周期内的决策。0关踺技术1．建模。建模的目的是将我们对物理世界的理解进行简化和模型化。而数字孪生体的目的或本质是辶过数字化和模型化，用信息换能量，以使少的能量消除各种物理实体、特别是复杂系统的不确定性。需求指标、生存期阶段和空间尺度构成了数字孪生体建模技术体系的三维空间。2肪真。如果说建模是模型化我们对物理世界或问题的理解，那么仿真就是验证和确认这种理解的正确性和有效生所以，数字化模型的仿真技术是创建和运行数字孪生体、保证数字孪生体与对应物理实体实现有效闭环的核心技术仿真是将包含了确定性规律和完整机理的模型转化成软件的方式来模拟物理世界的一种技术只要模型正确，并拥有了完整的输入信息和环境数据，就可以基本准确地反映物理世界的特性和参数。3．其他技术。VR、AR以及MR等增强现实技术、数字线程、系统工程和MBSE、物联网、云计算、雾计算、边缘计算、大数据技术、机器学习和区块链技术。0数字孪生体主要应用于制造、产业、城市和战场云计算0云计算概念的内涵包含两个方面．平台和应用。平台即基础设施，其地位相当于pc上的操作系统，云计算应用程序需要构建在平台之上；云计算应用所需的计算与存储通常在 " 云端 " 完成，客户端需要通过互联网访问计算与存储能力0云计算的服务方式软件即服务(saas)。在saas的服务模式下，服务提供商将应用软件统一部署在云计算平台上，客户根据需要通过互联网向服务提供商订购应用软件服务，服务提供商根据客户所订购软件的数量、时间的长短等因素收费，并且通过标准浏览器向客户提供应用服务。平台即服务(paas)。在paas模式下，服务提供商将分布式开发环境与平台作为一种服务来提供。这是一种分布式平台服务，厂商提供开发环境、服务器平台、硬件资源等服务给客户，客户在服务提供商平台的基础上定制开发自己的应用程序，并通过其服务器和互联网传递给其他客户。基础设施即服务(laas)。在laas模式下，服务提供商将多台服务器组成的 " 云端 " 基础设施作为计量服务提供给客户。具体来说，服务提供商将内存、 | /0设备、存储和计算能力等整合为一个虚拟的资源池，为客户提供所需要的存储资源、虚拟化服务器等服务。0在灵活性方面，saas灵活性依次增强。0在方便性方面，laas方便性依次增强。

## 第 8 页

云计算0云计算的部署模式1）公有云。在公有云模式下，云基础设施是公开的，可以自由地分配给公众。企业、学术界与政府机构都可以拥有和0里公用云，并实现对公有云的操作。公有云能够以低廉的价格为最终用户提供有吸引力的服务，创造新的业务价值。2）社区云。在社区云模式下，云基础设施分配给一些社区组纟只所专有这些组织共同关注任务、安全需求、政策等信息。云基础设施被社区内的一个或多个组纟只所拥有、管理及操作。 " 社区云 " 是 " 公有云 " 范畴内的一个纟且成部分。3）私有云。在私有云模式下，云基础服务设施分配给由多种用户组成的单个组织。它可以被这个组织或其他第三方组织所拥有、管理及操作。4）混合云。合云是公有云、私有云和社区云的一且口。由于安全和控制原因，并非所有的企业信息都能放置在公有云上，因此企业将会使用混合云模式。大数据令大数据是指其大小或复杂性无法通过现有常用的软件工具，以合理的成本并在可接受的时限内对其进行捕获、管理和处理的数据集。这些困难包括数据的收入、存储、搜索、共享、分析和可视化。0大数据的特点．大规模、高速度、多样化、可变性、复杂等。令大数据分析的分析步骤，大致分为数据获取/记录、信息抽取/清洗/注记、数据集成/聚集/表现、数据分析/建模和数据解释5个主要阶段。令大娄居的应用领域：制造业、服务业、交通行业、医疗行业', '系统架构设计师', @today + INTERVAL 16 DAY, 20, 1, 17
FROM DUAL WHERE @archBc IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM learn_card c WHERE c.bootcamp_id = @archBc AND c.is_deleted = 0
      AND (c.title = '未来信息综合技术' OR c.plan_date = @today + INTERVAL 16 DAY)
  );
SET @archDay = (SELECT id FROM learn_card WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '未来信息综合技术' OR plan_date = @today + INTERVAL 16 DAY) LIMIT 1);
INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status)
SELECT c.id, '系统架构设计师·未来信息综合技术', 1, 16, 15, 1 FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM paper p WHERE p.name = '系统架构设计师·未来信息综合技术' AND p.is_deleted = 0);
SET @archPaper = (SELECT id FROM paper WHERE name = '系统架构设计师·未来信息综合技术' AND is_deleted = 0 LIMIT 1);
UPDATE paper SET question_total = 15, status = 1, paper_cate_id = (SELECT id FROM paper_cate WHERE name = '系统架构设计师' AND is_deleted = 0 LIMIT 1)
WHERE id = @archPaper;
UPDATE learn_card SET paper_id = @archPaper WHERE id = @archDay;
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构16-01', '信息物理系统 CPS 的本质是什么？它要解决什么问题？', 'CPS 通过感知、计算、通信和控制，让信息空间和物理空间中的人、机、物、环境和信息相互映射并协同。它要在生产和应用过程中应对复杂性和不确定性，提高资源配置效率。', '', 0, '未来信息综合技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构16-01' AND q.is_deleted = 0);
UPDATE question SET intro = '信息物理系统 CPS 的本质是什么？它要解决什么问题？', answer = 'CPS 通过感知、计算、通信和控制，让信息空间和物理空间中的人、机、物、环境和信息相互映射并协同。它要在生产和应用过程中应对复杂性和不确定性，提高资源配置效率。', question_type = 0,
       knowledge_point = '未来信息综合技术', exam_subject = '系统架构设计师'
WHERE name = '架构16-01' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第1题', 1 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构16-01' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构16-02', '单元级、系统级和 SoS 级 CPS 分别是什么？系统级通常包含哪些功能？', '单元级是不可再分的最小 CPS 单元，具备感知、计算、交互、延展和自决策能力。系统级把多个单元通过工业网络连接起来，实现互联互通、即插即用、边缘网关、数据互操作、协同控制和监视诊断。SoS 级由多个系统级 CPS 组成，负责数据汇聚、资产优化和运营服务。', '', 0, '未来信息综合技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构16-02' AND q.is_deleted = 0);
UPDATE question SET intro = '单元级、系统级和 SoS 级 CPS 分别是什么？系统级通常包含哪些功能？', answer = '单元级是不可再分的最小 CPS 单元，具备感知、计算、交互、延展和自决策能力。系统级把多个单元通过工业网络连接起来，实现互联互通、即插即用、边缘网关、数据互操作、协同控制和监视诊断。SoS 级由多个系统级 CPS 组成，负责数据汇聚、资产优化和运营服务。', question_type = 0,
       knowledge_point = '未来信息综合技术', exam_subject = '系统架构设计师'
WHERE name = '架构16-02' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第2题', 2 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构16-02' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构16-03', 'CPS 的总体技术、支撑技术和核心技术分别包括什么？“一硬、一软、一网、一平台”指什么？', '总体技术包括系统架构、异构集成、安全和试验验证。支撑技术包括感知、嵌入式软件、数据库、人机交互、中间件、软件定义网络、物联网和大数据。核心技术包括虚实融合控制、智能装备、现场总线、工业以太网以及 CAX、MES、ERP 等。一硬是感知和自动控制，一软是工业软件，一网是工业网络，一平台是工业云和智能服务平台。', '', 0, '未来信息综合技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构16-03' AND q.is_deleted = 0);
UPDATE question SET intro = 'CPS 的总体技术、支撑技术和核心技术分别包括什么？“一硬、一软、一网、一平台”指什么？', answer = '总体技术包括系统架构、异构集成、安全和试验验证。支撑技术包括感知、嵌入式软件、数据库、人机交互、中间件、软件定义网络、物联网和大数据。核心技术包括虚实融合控制、智能装备、现场总线、工业以太网以及 CAX、MES、ERP 等。一硬是感知和自动控制，一软是工业软件，一网是工业网络，一平台是工业云和智能服务平台。', question_type = 0,
       knowledge_point = '未来信息综合技术', exam_subject = '系统架构设计师'
WHERE name = '架构16-03' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第3题', 3 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构16-03' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构16-04', 'CPS 的四类典型应用场景是什么？建设路径分哪几步？', '智能设计、智能生产、智能服务和智能应用。建设路径是体系设计、单元级建设、系统级建设和 SoS 级建设。', '', 0, '未来信息综合技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构16-04' AND q.is_deleted = 0);
UPDATE question SET intro = 'CPS 的四类典型应用场景是什么？建设路径分哪几步？', answer = '智能设计、智能生产、智能服务和智能应用。建设路径是体系设计、单元级建设、系统级建设和 SoS 级建设。', question_type = 0,
       knowledge_point = '未来信息综合技术', exam_subject = '系统架构设计师'
WHERE name = '架构16-04' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第4题', 4 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构16-04' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构16-05', '人工智能的目标和主要研究领域是什么？弱人工智能和强人工智能如何区分？', '目标是理解智能的实质，并做出能以类似人类方式反应的智能机器。研究包括机器人、自然语言处理、计算机视觉和专家系统。弱人工智能侧重完成特定任务；强人工智能则要求真正具备推理、思考和解决问题的能力。', '', 0, '未来信息综合技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构16-05' AND q.is_deleted = 0);
UPDATE question SET intro = '人工智能的目标和主要研究领域是什么？弱人工智能和强人工智能如何区分？', answer = '目标是理解智能的实质，并做出能以类似人类方式反应的智能机器。研究包括机器人、自然语言处理、计算机视觉和专家系统。弱人工智能侧重完成特定任务；强人工智能则要求真正具备推理、思考和解决问题的能力。', question_type = 0,
       knowledge_point = '未来信息综合技术', exam_subject = '系统架构设计师'
WHERE name = '架构16-05' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第5题', 5 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构16-05' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构16-06', '自然语言处理、计算机视觉、知识图谱、人机交互和机器学习分别做什么？', '自然语言处理让人和计算机用自然语言交流；计算机视觉让计算机理解图像；知识图谱把不同信息连成关系网络；人机交互研究人和计算机之间的信息交换；机器学习从样本数据中找规律并预测新数据。', '', 0, '未来信息综合技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构16-06' AND q.is_deleted = 0);
UPDATE question SET intro = '自然语言处理、计算机视觉、知识图谱、人机交互和机器学习分别做什么？', answer = '自然语言处理让人和计算机用自然语言交流；计算机视觉让计算机理解图像；知识图谱把不同信息连成关系网络；人机交互研究人和计算机之间的信息交换；机器学习从样本数据中找规律并预测新数据。', question_type = 0,
       knowledge_point = '未来信息综合技术', exam_subject = '系统架构设计师'
WHERE name = '架构16-06' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第6题', 6 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构16-06' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构16-07', '监督学习、无监督学习、半监督学习和强化学习有何不同？', '监督学习需要标注样本；无监督学习不需要标注；半监督学习只用少量标注样本；强化学习依靠环境反馈和奖赏来学习行为。', '', 0, '未来信息综合技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构16-07' AND q.is_deleted = 0);
UPDATE question SET intro = '监督学习、无监督学习、半监督学习和强化学习有何不同？', answer = '监督学习需要标注样本；无监督学习不需要标注；半监督学习只用少量标注样本；强化学习依靠环境反馈和奖赏来学习行为。', question_type = 0,
       knowledge_point = '未来信息综合技术', exam_subject = '系统架构设计师'
WHERE name = '架构16-07' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第7题', 7 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构16-07' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构16-08', '传统机器学习和深度学习的主要差别是什么？迁移学习、主动学习和演化学习各适合什么情况？', '传统机器学习通常要人工提取特征；深度学习用多层网络从大量数据中自动学习特征，但对数据和算力要求更高。迁移学习用于目标领域数据不足时借用其他领域的知识；主动学习挑选最有用的未标注样本交给专家标注；演化学习用演化算法搜索更好的解。', '', 0, '未来信息综合技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构16-08' AND q.is_deleted = 0);
UPDATE question SET intro = '传统机器学习和深度学习的主要差别是什么？迁移学习、主动学习和演化学习各适合什么情况？', answer = '传统机器学习通常要人工提取特征；深度学习用多层网络从大量数据中自动学习特征，但对数据和算力要求更高。迁移学习用于目标领域数据不足时借用其他领域的知识；主动学习挑选最有用的未标注样本交给专家标注；演化学习用演化算法搜索更好的解。', question_type = 0,
       knowledge_point = '未来信息综合技术', exam_subject = '系统架构设计师'
WHERE name = '架构16-08' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第8题', 8 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构16-08' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构16-09', '机器人 4.0 强调什么？它的核心技术有哪些？', '强调把云端能力分布到各处，结合边缘计算，让机器人不仅能感知，还能理解和决策，并实现规模化部署。核心技术包括云边端协同、持续学习与协同学习、知识图谱、场景自适应和数据安全。', '', 0, '未来信息综合技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构16-09' AND q.is_deleted = 0);
UPDATE question SET intro = '机器人 4.0 强调什么？它的核心技术有哪些？', answer = '强调把云端能力分布到各处，结合边缘计算，让机器人不仅能感知，还能理解和决策，并实现规模化部署。核心技术包括云边端协同、持续学习与协同学习、知识图谱、场景自适应和数据安全。', question_type = 0,
       knowledge_point = '未来信息综合技术', exam_subject = '系统架构设计师'
WHERE name = '架构16-09' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第9题', 9 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构16-09' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构16-10', '按控制方式，机器人分成哪几类？按行业又分成哪几类？', '按控制方式分为操作机器人、程序机器人、示教再现机器人、智能机器人和综合机器人。按行业分为工业机器人、服务机器人和特殊领域机器人。', '', 0, '未来信息综合技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构16-10' AND q.is_deleted = 0);
UPDATE question SET intro = '按控制方式，机器人分成哪几类？按行业又分成哪几类？', answer = '按控制方式分为操作机器人、程序机器人、示教再现机器人、智能机器人和综合机器人。按行业分为工业机器人、服务机器人和特殊领域机器人。', question_type = 0,
       knowledge_point = '未来信息综合技术', exam_subject = '系统架构设计师'
WHERE name = '架构16-10' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第10题', 10 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构16-10' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构16-11', '边缘计算把处理放到哪里？它有哪些特点？云边缘、边缘云和云化网关有何不同？', '把数据处理、应用运行甚至部分服务从网络中心下放到靠近数据源的边缘节点。特点包括联接性、作为数据第一入口、适应现场约束，以及天然的分布性。云边缘是云服务在边缘侧的延伸；边缘云在边缘侧提供中小规模云服务；云化网关用云技术改造原有网关，在边缘侧做协议转换和计算。', '', 0, '未来信息综合技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构16-11' AND q.is_deleted = 0);
UPDATE question SET intro = '边缘计算把处理放到哪里？它有哪些特点？云边缘、边缘云和云化网关有何不同？', answer = '把数据处理、应用运行甚至部分服务从网络中心下放到靠近数据源的边缘节点。特点包括联接性、作为数据第一入口、适应现场约束，以及天然的分布性。云边缘是云服务在边缘侧的延伸；边缘云在边缘侧提供中小规模云服务；云化网关用云技术改造原有网关，在边缘侧做协议转换和计算。', question_type = 0,
       knowledge_point = '未来信息综合技术', exam_subject = '系统架构设计师'
WHERE name = '架构16-11' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第11题', 11 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构16-11' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构16-12', '边缘计算和云计算如何分工？边云协同包括哪六种协同？', '云计算适合全局性、非实时、长周期的大数据处理；边缘计算适合局部、实时、短周期的数据处理。六种协同是资源、数据、智能、应用、业务管理和服务协同。', '', 0, '未来信息综合技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构16-12' AND q.is_deleted = 0);
UPDATE question SET intro = '边缘计算和云计算如何分工？边云协同包括哪六种协同？', answer = '云计算适合全局性、非实时、长周期的大数据处理；边缘计算适合局部、实时、短周期的数据处理。六种协同是资源、数据、智能、应用、业务管理和服务协同。', question_type = 0,
       knowledge_point = '未来信息综合技术', exam_subject = '系统架构设计师'
WHERE name = '架构16-12' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第12题', 12 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构16-12' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构16-13', '数字孪生体是什么？建模、仿真分别解决什么问题？', '数字孪生体是物理对象的数字模型，用实测、仿真和数据分析感知并调控物理对象，并随使用过程自我进化。建模是把对物理世界的理解简化成模型；仿真是验证这些模型是否正确有效。', '', 0, '未来信息综合技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构16-13' AND q.is_deleted = 0);
UPDATE question SET intro = '数字孪生体是什么？建模、仿真分别解决什么问题？', answer = '数字孪生体是物理对象的数字模型，用实测、仿真和数据分析感知并调控物理对象，并随使用过程自我进化。建模是把对物理世界的理解简化成模型；仿真是验证这些模型是否正确有效。', question_type = 0,
       knowledge_point = '未来信息综合技术', exam_subject = '系统架构设计师'
WHERE name = '架构16-13' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第13题', 13 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构16-13' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构16-14', 'SaaS、PaaS、IaaS 分别提供什么？公有云、社区云、私有云和混合云如何划分？', 'SaaS 提供应用软件服务，PaaS 提供开发和运行平台，IaaS 提供计算、存储等基础设施。公有云面向公众开放；社区云由有共同需求的组织共用；私有云服务于单一组织；混合云组合使用多种云。', '', 0, '未来信息综合技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构16-14' AND q.is_deleted = 0);
UPDATE question SET intro = 'SaaS、PaaS、IaaS 分别提供什么？公有云、社区云、私有云和混合云如何划分？', answer = 'SaaS 提供应用软件服务，PaaS 提供开发和运行平台，IaaS 提供计算、存储等基础设施。公有云面向公众开放；社区云由有共同需求的组织共用；私有云服务于单一组织；混合云组合使用多种云。', question_type = 0,
       knowledge_point = '未来信息综合技术', exam_subject = '系统架构设计师'
WHERE name = '架构16-14' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第14题', 14 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构16-14' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构16-15', '大数据有哪些特点？分析过程通常分哪五个阶段？', '课件概括为大规模、高速度、多样化、可变性和复杂性等，另处也提到大量化、多样化、价值密度低和快速化。分析步骤是数据获取和记录，信息抽取、清洗和标注，数据集成与表示，数据分析和建模，以及结果解释。', '', 0, '未来信息综合技术', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构16-15' AND q.is_deleted = 0);
UPDATE question SET intro = '大数据有哪些特点？分析过程通常分哪五个阶段？', answer = '课件概括为大规模、高速度、多样化、可变性和复杂性等，另处也提到大量化、多样化、价值密度低和快速化。分析步骤是数据获取和记录，信息抽取、清洗和标注，数据集成与表示，数据分析和建模，以及结果解释。', question_type = 0,
       knowledge_point = '未来信息综合技术', exam_subject = '系统架构设计师'
WHERE name = '架构16-15' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第15题', 15 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构16-15' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'CPS 的本质是什么？', '在信息空间和物理空间之间，建立基于数据自动流动的感知、分析、决策和执行闭环。', '系统架构设计师', 1 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'CPS 的本质是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '在信息空间和物理空间之间，建立基于数据自动流动的感知、分析、决策和执行闭环。', exam_subject = '系统架构设计师', order_num = 1, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'CPS 的本质是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '单元级 CPS 是什么？', '不可再分的最小 CPS 单元，具备感知、计算、交互和自决策等能力。', '系统架构设计师', 2 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '单元级 CPS 是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '不可再分的最小 CPS 单元，具备感知、计算、交互和自决策等能力。', exam_subject = '系统架构设计师', order_num = 2, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '单元级 CPS 是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'CPS 的“一硬一软一网一平台”指什么？', '感知和自动控制、工业软件、工业网络，以及工业云和智能服务平台。', '系统架构设计师', 3 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'CPS 的“一硬一软一网一平台”指什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '感知和自动控制、工业软件、工业网络，以及工业云和智能服务平台。', exam_subject = '系统架构设计师', order_num = 3, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'CPS 的“一硬一软一网一平台”指什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '弱人工智能和强人工智能如何区分？', '看它是否真正实现推理、思考和解决问题。', '系统架构设计师', 4 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '弱人工智能和强人工智能如何区分？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '看它是否真正实现推理、思考和解决问题。', exam_subject = '系统架构设计师', order_num = 4, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '弱人工智能和强人工智能如何区分？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '监督学习和无监督学习的主要差别是什么？', '监督学习需要标注样本；无监督学习直接从未标注数据中寻找结构或规律。', '系统架构设计师', 5 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '监督学习和无监督学习的主要差别是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '监督学习需要标注样本；无监督学习直接从未标注数据中寻找结构或规律。', exam_subject = '系统架构设计师', order_num = 5, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '监督学习和无监督学习的主要差别是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '强化学习依靠什么学习？', '依靠环境反馈。系统选择能获得更大奖赏的行为。', '系统架构设计师', 6 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '强化学习依靠什么学习？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '依靠环境反馈。系统选择能获得更大奖赏的行为。', exam_subject = '系统架构设计师', order_num = 6, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '强化学习依靠什么学习？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '深度学习和传统机器学习在特征处理上有何不同？', '传统方法通常要人工提取特征；深度学习从大量数据中自动学习特征。', '系统架构设计师', 7 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '深度学习和传统机器学习在特征处理上有何不同？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '传统方法通常要人工提取特征；深度学习从大量数据中自动学习特征。', exam_subject = '系统架构设计师', order_num = 7, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '深度学习和传统机器学习在特征处理上有何不同？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '机器人 4.0 特别强调什么？', '机器人不仅要能感知和协作，还要具备理解和决策能力。', '系统架构设计师', 8 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '机器人 4.0 特别强调什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '机器人不仅要能感知和协作，还要具备理解和决策能力。', exam_subject = '系统架构设计师', order_num = 8, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '机器人 4.0 特别强调什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '边缘计算为什么适合实时业务？', '数据在靠近源头的边缘节点处理，不必把大量原始数据都送到远处的数据中心。', '系统架构设计师', 9 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '边缘计算为什么适合实时业务？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '数据在靠近源头的边缘节点处理，不必把大量原始数据都送到远处的数据中心。', exam_subject = '系统架构设计师', order_num = 9, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '边缘计算为什么适合实时业务？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '云计算和边缘计算如何分工？', '云计算擅长全局、非实时、长周期分析；边缘计算擅长局部、实时、短周期处理。', '系统架构设计师', 10 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '云计算和边缘计算如何分工？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '云计算擅长全局、非实时、长周期分析；边缘计算擅长局部、实时、短周期处理。', exam_subject = '系统架构设计师', order_num = 10, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '云计算和边缘计算如何分工？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '数字孪生体怎样作用于物理对象？', '用模型感知和诊断物理对象的状态，再通过优化指令调控它的行为。', '系统架构设计师', 11 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '数字孪生体怎样作用于物理对象？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '用模型感知和诊断物理对象的状态，再通过优化指令调控它的行为。', exam_subject = '系统架构设计师', order_num = 11, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '数字孪生体怎样作用于物理对象？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'SaaS、PaaS、IaaS 分别提供什么？', 'SaaS 提供软件应用，PaaS 提供开发平台，IaaS 提供基础设施资源。', '系统架构设计师', 12 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'SaaS、PaaS、IaaS 分别提供什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = 'SaaS 提供软件应用，PaaS 提供开发平台，IaaS 提供基础设施资源。', exam_subject = '系统架构设计师', order_num = 12, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'SaaS、PaaS、IaaS 分别提供什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '混合云为什么会被企业采用？', '有些信息出于安全和管控原因不能放到公有云，因此需要组合使用多种云。', '系统架构设计师', 13 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '混合云为什么会被企业采用？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '有些信息出于安全和管控原因不能放到公有云，因此需要组合使用多种云。', exam_subject = '系统架构设计师', order_num = 13, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '混合云为什么会被企业采用？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '大数据分析的五个阶段是什么？', '获取和记录，抽取清洗和标注，集成与表示，分析和建模，以及结果解释。', '系统架构设计师', 14 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '大数据分析的五个阶段是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '获取和记录，抽取清洗和标注，集成与表示，分析和建模，以及结果解释。', exam_subject = '系统架构设计师', order_num = 14, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '大数据分析的五个阶段是什么？' AND is_deleted = 0;

-- 17 数学与经济管理
UPDATE learn_card SET title = '数学与经济管理', summary = '数学与经济管理', content = '## 第 1 页

数学与经济管理最小生成树最短路径网络与最大流量线性规划动态规划博弈论决策论数学建模最小生成树开发商需要在某小区9栋楼房之间敷设自来水管道，使各楼都能连通，又能使总成本最低。经勘察，各楼房之间敷设管道的路径和成本（单位：千元）如下图所示。该项目的总成本至少需要（）千元。A·13C·15答案（59）B·14D·16

## 第 2 页

5 〕 C·10答案（58）C5 ℃ #81．00．80．5#5最小生成树己知八口海上油井《编号从1#到8#）相互之间的距离（单位：海里）如下表所示，其中1#油井离海岸最近为5海里。现从海岸开始铺设输油管道，经1#油井将这些油井都连接起来，管道的总长度至少为（）海里（为便于计量和维修，管道只能在油井处分叉）。02．32．6上17#D·11#2跏离．。223#“5#7#32161.6妒8墩 〕 1.00．9最短路径56、下表记录了六个结点A、B、c、D、E、F之间的路径方向和距离。从A到F的最短距离是A、38B、4016C、2416143644542922D、46答案：A

## 第 3 页

网络与最大流量真题如下：0下图标出了某地区的运输网，各节点之间的运输能力如下表所示。那么，从节点@到节点@ 的最大运输能力（流虽）可以达到多少万吨/小时？610101041410142121网络与最大流量真题如下：1010

## 第 4 页

网络与最大流量真题如下：网络与最大流量x、Y、z是某企业的三个分厂，每个分厂每天需要同一种原料20吨，下图给出了邻近供应厂A、B、c的供应运输路线图，每一段路线上标明了每天最多能运输这种原料的吨数。根据该图可以算出，从A、B、c三厂每天最多能给该企业运来这种原料共（）吨。A·45C·55答案（59）cB·50D·60ICI101050

## 第 5 页

线性规划在一组约束条件下来寻找目标函数的极值（极大值和极小值）问题。线性规划问题的数学模型通常由线性目标函数、线性约束条件、变量非负条件组成（实际问题中的变量一般都是非负的）。线性规划问题就是面向实际应用，求解一组非负变量，使其满足给定的一组线性约束条件，并使某个线性目标函数达到极值。满足这些约束条件的非负变量组的集合称为可行解域。可行解域中使目标函数达到极值的解称为最优解。线性规划问题的最优解要么是0个（没有），要么是唯一的（1个），要么有无穷个（只要有2个，就会有无穷个）。在实际应用中，可以直接求约束条件方程组的解，即是交叉点，将这些解代入到目标函数中判断是否极值即可。线性规划真题如下：某企业需要采用甲、乙 ` 丙三种原材料生产以ll两种产品。生产两种产品所需原材料数量、单位产品可获得利润以及企业现有原材料数如下表所示，则公司可以获得的最大利润是（1)万元。取得最大利润时，原材料（2）尚有剩余。C.39C，丙产品 〔 吨）(1)A.210）A.甲所需资源B.34B.乙乙141913312D.48D，乙和丙现有原材料（吨）4126单位利創万元群）

## 第 6 页

线性规划令生产 | 与ll产品的数分别为：X*CYO则有：真题如下：真题如下：令（1）X+Y«=4令（2）4X+3Y < =12令（3）X+3Y<=69X+12Y=？（1）与（2 〕 求解得： × =0，。X+3Y=120）与（3）求解得： × =3，Y=1。4X+3Y=巧0（2）与（3）求解得： × =2，Y二4。X+Y=10/3所需资源单位利涠（万元）产品（吨）现有原料〈吨）129·2+12气4/3）=34动态规划某公司现有400万元用于投资甲、乙、丙三个项目，投资额以百万元为单位，已知甲、乙、丙三项投资的可能方案及相应获得的收益如下表所示，则该公司能够获得的最大2+4/3=10/32 '' 4+3气4卩）=122+3气4/3）=6甲乙丙收益值04150灬收益值是0百万元。B.18项目C.20D.211011项目投资金额1101115130017111514141210

## 第 7 页

动态规划根据历史统计情况，某超市某种面包的日销量为100、110、120、130、140个的概率相同，每个面包的进价为4元，销售价为5元，但如果当天没有卖完，剩余的面包次日将以每个3元处理。为取得最大利润，该超市每天应进货这种面包（）个。A·110答案（57）BB·120销售量概率进110个进120个“进130个进140个10011020％1101009080C·13012020％11012伍．11伍 〕 100 〕 13020％110120130120D·14014伍 〕 20％11伍 〕 120@ 13伍 〕 140均收益，。106108106100伏格尔法53、设三个煤场A、B、c分别能供应煤12、14、10万吨，三个工厂x、Y、z分别需要煤11、12、13万吨，从各煤场到各工厂运煤的单价（百元/吨）见下表方框内的数字。只要选择最优的运输方案，总的运输成本就能降到（）百万元。煤场A煤场B煤场c需求量（万B、91工厂XC、工厂Y1113工厂z13D、供应量（万1036153A、83答案：A

## 第 8 页

博弈论真题如下：甲、乙两个独立的网站主要靠广告收入来支撑发展，目前都采用较高的价格销售广告。这两个网站都想通过降价争夺更多的客户和更丰厚的利潤。假设这两个网站在现有策略下各可以获得1000万元的利润。如果一方单独降价，就能扩大市场亻分额，可以获得1500万元利河，此时，另一方的市场份额就会缩小，利将下降到200万元。如果这两个网站同时降价，则他们都将只能得到700万元利润。那么，这两个网站的主管各自经过独立的理性分析后，决定采取什么策呢？乙网站高价甲网站低价高价1佣0，1佣0巧00，2側低价2佣，巧007佣，7佣状态转移矩阵真题如下：．假设市场上某种商品有两种品牌A和B，当前的市场占有率各为50％。根据历史经验估计，这种商品当月与下月市场占有率的变化可用转移矩阵p来描述：0，80．2p(B、4）p(BB)0．40．6其中，p(A*B)是A的市场占有份额中转移绐B的概率，依次类推。这样，2个月后的这种商品的市场占有率变化为（）。A.A的份额增加了10％，B的份额减少了10％B.A的份额减少了10％，B的份额增加了10％C.A的份额增扣了14％，B的份额减少了14％D.A的份额减少了14％，B的份额增加了14％

## 第 9 页

排队论某博览会每天8：00开始让观众通过各入口处检票进场，8：00前己经有很多观众在排队等候。假设8：00后还有不少观众均匀地陆续到达，而每个入口处对每个人的检票速度都相同。根据以往经验，若开设8个入口，则需要60分钟才能让排队观众全部入场；若开设10个入口，则需要40分钟才能消除排队现象。为以尽量少的入口数确保20分钟后消除排队现象，博览会应在8：00和8：20开设的入口数分别为（）。A·12，2答案（59）CB·1 ‰ 4C·14D·18，6解析：设8点前己排队等候的人数为A，每分钟可以来z人，每个入口每分钟能进Y人。1式：8*60*Y=60*Z+A2式：10*40*Y=40*Z+A1式减2式得：3式：80Y=20z把3式代入1式得：A=240Y所以要20分钟消除排队现象则有：X*20*Y=20*《4Y）+240Y求得x=16。所以8：00应开入口16个，而8：20由于消除了排队，开口数量只需要4个就行了（依据：决策论按决策环境分类确定型决策：决策环境是确定的，结果也是确定的。风险决策：决策环境是不确定的，但是结果发生的概率是一致的。不确定型决策：决策环境不确定，且结果也不确定，完全凭主观意识来决定。决策的六个要素80Y=20z）决策者、可供选择的方案（包括行动、策略）、衡量选择方案的准则（目的、目标、正确性等）、事件（被决策的对象）、每一事件的发生将会产生的某种结果、决策者的价值观。

## 第 10 页

决策论不确定型决策五种方案悲观主义准则（小中取大max(min),先取每个方案最小的收益，再取所有最小收益中最大的那个）；乐观主义准则（大中取大m圳ma难先取每个方案最大的收益，再取所有最大收益中最大的那个）；折中主义准则（设定折中系数a，用每个方案的最大收益*a+最小收益*（1·a），选择每个方案中计算结果最大的那个，可知，a=1时为乐观主义，a=0时为悲观主义）；等可能性准则（设定每个可能的结果的发生都是等可能的，这样就知道每个结果发生的概率，即将不确定型的问题转换为了风险决策问题）；后悔值准则（最小最大后悔值min（max），在不同的环境中（之前都是方案），投资方案获得的最大收益·当前选择的收益=后悔值，将所有后悔值中每个方案的最大后悔值选出，再从这些最大的后悔值中选择最小的即可）。决策论真题如下：决策矩阵：预计收益（单位万元人民币）投资策略后悔值矩阵：积极稳健俣守预计收益（单位万元人民币）投资策略积极稳健保守不景气50100300不景气2502000经济趋势预测不变巧0200250经济趋势顸测不变跹0500景气5003002000200300

## 第 11 页

决策论某地区仅有甲、乙两个企业为销售同种电子产品竞争市场份额。甲企业有三种策略A、B、c，乙企业也有三种策略I、、瓜。两企业分别独立地选择各种策略时，预计甲企业将增加的市场份额（百分点）见下表（负值表示乙企业将增加的市场份额）。若两企业都采纳稳妥的保守思想（从最坏处着想，争取最好的结果），则（）。甲企业增加市场份额A·甲选择策略B，乙选择策略皿B.甲选择策略A，乙选择策略甲企业筻略c.甲选择策略B，乙选择策略D.甲选择策略c，乙选择策略答案（57）D110120乙企业筻略10835解析应用悲观主义准则进行决策，决策结果为：甲选c。因为c在最差的情况，增长为0 ‰ 而其它的都A方案最差情况是降低1％，B方案最差降低5％。在乙企业决策时，注意一个问题，甲的增长即为乙的损失，所以《方案最多降低12％， " 方案最多降低10 ‰ 方案最多降低5 ‰ 所以应选lll。决策树真题如下：某电子商务公司妄从A地向B地的用户发送一批价值为90000元的货物。从A地到B地有水、陡两条路线。走隱路时比较安全，其运输成本为10000元；走水路时一般情况下的运输成本只要7000元，不过一旦遇到暴风雨天气，则会造成相当于这批货物总价值的10％的损失。根据历年情况，这期间出现暴风雨天气的概率为1／4，那么该电子商务公司该如何选择呢？好天气（75％70m水路暴风雨（25％）天气（75％）陆路暴风雨（25％7000+％0*1100001佣00

## 第 12 页

决策树某市场上某种零件由甲、乙、丙、丁四厂供货，供货数量之比为4：3：2：1。各厂产品的合格率分别为99％、98％、97·5％和95％。某抽检员发现了一件次品，它属于（）厂的概率最大。A.甲答案（52）B解析B.乙c.丙D.丁依据题意可知，甲乙丙丁的次品在最终产品中所占比例分别为：甲：40％*1％=0·4％乙：30％*2％=0·6％丙：20％*2·5％=0·5％丁：10％*5％=0·5％所以比例最高的是乙。数学建模数学建模是一种数学的思考方法，是运用数学的语言和方法，通过抽象和简化，建立能近似刻画并解决实际问题的模型的一种强有力的数学手段。数学建摸过程模型准备：了解问题的实际背景，明确其实际意义，掌握对象的各种信息。用数学语言来描述问题。模型假设：根据实际对象的特征和建模的目的，对问题进行必要的简化，并用精确的语言提出一些恰当的假设。模型建立：在假设的基础上，利用适当的数字工具来刻划各变量之间的数学关系，建立相应的数学结构。只要能够把问题描述清楚，尽量使用简单的数字工具。模型求解：利用获取的数据资料，对模型的所有参数做出计算（估计）。模型分析：对所得的结果进行数学上的分析。模型检验：将模型分析结果与实际情形进行比较，以此来验证模型的准确性、合理性和适用性。如果模型与实际较吻合，则要对计算结果给出其实际含义，并进行解释。如果模型与实际吻合较差，则应该修改假设，再次重复建摸过程。模型应用：应用方式因问题的性质和建模的目的而异。

## 第 13 页

数学建模数学建模方法直接分析法：根据对问题直接的内在的认识，直接构造出模型。类比法：根据之前类似的模型构造出一个新的模型。数据分析法：通过实验获得与问题相关的大量数据，用统计分析的方法来进行建模。构想法：对将来可能发生的情况给出逻辑上合理的方法和描述，而后用现有的方法来建模，然后不断的完善。',
       category = '系统架构设计师', plan_date = @today + INTERVAL 17 DAY, status = 1, article_id = NULL
WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '架构学习卡片 17' OR title = '数学与经济管理' OR plan_date = @today + INTERVAL 17 DAY);
INSERT INTO learn_card (bootcamp_id, title, summary, content, category, plan_date, est_minutes, status, order_num)
SELECT @archBc, '数学与经济管理', '数学与经济管理', '## 第 1 页

数学与经济管理最小生成树最短路径网络与最大流量线性规划动态规划博弈论决策论数学建模最小生成树开发商需要在某小区9栋楼房之间敷设自来水管道，使各楼都能连通，又能使总成本最低。经勘察，各楼房之间敷设管道的路径和成本（单位：千元）如下图所示。该项目的总成本至少需要（）千元。A·13C·15答案（59）B·14D·16

## 第 2 页

5 〕 C·10答案（58）C5 ℃ #81．00．80．5#5最小生成树己知八口海上油井《编号从1#到8#）相互之间的距离（单位：海里）如下表所示，其中1#油井离海岸最近为5海里。现从海岸开始铺设输油管道，经1#油井将这些油井都连接起来，管道的总长度至少为（）海里（为便于计量和维修，管道只能在油井处分叉）。02．32．6上17#D·11#2跏离．。223#“5#7#32161.6妒8墩 〕 1.00．9最短路径56、下表记录了六个结点A、B、c、D、E、F之间的路径方向和距离。从A到F的最短距离是A、38B、4016C、2416143644542922D、46答案：A

## 第 3 页

网络与最大流量真题如下：0下图标出了某地区的运输网，各节点之间的运输能力如下表所示。那么，从节点@到节点@ 的最大运输能力（流虽）可以达到多少万吨/小时？610101041410142121网络与最大流量真题如下：1010

## 第 4 页

网络与最大流量真题如下：网络与最大流量x、Y、z是某企业的三个分厂，每个分厂每天需要同一种原料20吨，下图给出了邻近供应厂A、B、c的供应运输路线图，每一段路线上标明了每天最多能运输这种原料的吨数。根据该图可以算出，从A、B、c三厂每天最多能给该企业运来这种原料共（）吨。A·45C·55答案（59）cB·50D·60ICI101050

## 第 5 页

线性规划在一组约束条件下来寻找目标函数的极值（极大值和极小值）问题。线性规划问题的数学模型通常由线性目标函数、线性约束条件、变量非负条件组成（实际问题中的变量一般都是非负的）。线性规划问题就是面向实际应用，求解一组非负变量，使其满足给定的一组线性约束条件，并使某个线性目标函数达到极值。满足这些约束条件的非负变量组的集合称为可行解域。可行解域中使目标函数达到极值的解称为最优解。线性规划问题的最优解要么是0个（没有），要么是唯一的（1个），要么有无穷个（只要有2个，就会有无穷个）。在实际应用中，可以直接求约束条件方程组的解，即是交叉点，将这些解代入到目标函数中判断是否极值即可。线性规划真题如下：某企业需要采用甲、乙 ` 丙三种原材料生产以ll两种产品。生产两种产品所需原材料数量、单位产品可获得利润以及企业现有原材料数如下表所示，则公司可以获得的最大利润是（1)万元。取得最大利润时，原材料（2）尚有剩余。C.39C，丙产品 〔 吨）(1)A.210）A.甲所需资源B.34B.乙乙141913312D.48D，乙和丙现有原材料（吨）4126单位利創万元群）

## 第 6 页

线性规划令生产 | 与ll产品的数分别为：X*CYO则有：真题如下：真题如下：令（1）X+Y«=4令（2）4X+3Y < =12令（3）X+3Y<=69X+12Y=？（1）与（2 〕 求解得： × =0，。X+3Y=120）与（3）求解得： × =3，Y=1。4X+3Y=巧0（2）与（3）求解得： × =2，Y二4。X+Y=10/3所需资源单位利涠（万元）产品（吨）现有原料〈吨）129·2+12气4/3）=34动态规划某公司现有400万元用于投资甲、乙、丙三个项目，投资额以百万元为单位，已知甲、乙、丙三项投资的可能方案及相应获得的收益如下表所示，则该公司能够获得的最大2+4/3=10/32 '' 4+3气4卩）=122+3气4/3）=6甲乙丙收益值04150灬收益值是0百万元。B.18项目C.20D.211011项目投资金额1101115130017111514141210

## 第 7 页

动态规划根据历史统计情况，某超市某种面包的日销量为100、110、120、130、140个的概率相同，每个面包的进价为4元，销售价为5元，但如果当天没有卖完，剩余的面包次日将以每个3元处理。为取得最大利润，该超市每天应进货这种面包（）个。A·110答案（57）BB·120销售量概率进110个进120个“进130个进140个10011020％1101009080C·13012020％11012伍．11伍 〕 100 〕 13020％110120130120D·14014伍 〕 20％11伍 〕 120@ 13伍 〕 140均收益，。106108106100伏格尔法53、设三个煤场A、B、c分别能供应煤12、14、10万吨，三个工厂x、Y、z分别需要煤11、12、13万吨，从各煤场到各工厂运煤的单价（百元/吨）见下表方框内的数字。只要选择最优的运输方案，总的运输成本就能降到（）百万元。煤场A煤场B煤场c需求量（万B、91工厂XC、工厂Y1113工厂z13D、供应量（万1036153A、83答案：A

## 第 8 页

博弈论真题如下：甲、乙两个独立的网站主要靠广告收入来支撑发展，目前都采用较高的价格销售广告。这两个网站都想通过降价争夺更多的客户和更丰厚的利潤。假设这两个网站在现有策略下各可以获得1000万元的利润。如果一方单独降价，就能扩大市场亻分额，可以获得1500万元利河，此时，另一方的市场份额就会缩小，利将下降到200万元。如果这两个网站同时降价，则他们都将只能得到700万元利润。那么，这两个网站的主管各自经过独立的理性分析后，决定采取什么策呢？乙网站高价甲网站低价高价1佣0，1佣0巧00，2側低价2佣，巧007佣，7佣状态转移矩阵真题如下：．假设市场上某种商品有两种品牌A和B，当前的市场占有率各为50％。根据历史经验估计，这种商品当月与下月市场占有率的变化可用转移矩阵p来描述：0，80．2p(B、4）p(BB)0．40．6其中，p(A*B)是A的市场占有份额中转移绐B的概率，依次类推。这样，2个月后的这种商品的市场占有率变化为（）。A.A的份额增加了10％，B的份额减少了10％B.A的份额减少了10％，B的份额增加了10％C.A的份额增扣了14％，B的份额减少了14％D.A的份额减少了14％，B的份额增加了14％

## 第 9 页

排队论某博览会每天8：00开始让观众通过各入口处检票进场，8：00前己经有很多观众在排队等候。假设8：00后还有不少观众均匀地陆续到达，而每个入口处对每个人的检票速度都相同。根据以往经验，若开设8个入口，则需要60分钟才能让排队观众全部入场；若开设10个入口，则需要40分钟才能消除排队现象。为以尽量少的入口数确保20分钟后消除排队现象，博览会应在8：00和8：20开设的入口数分别为（）。A·12，2答案（59）CB·1 ‰ 4C·14D·18，6解析：设8点前己排队等候的人数为A，每分钟可以来z人，每个入口每分钟能进Y人。1式：8*60*Y=60*Z+A2式：10*40*Y=40*Z+A1式减2式得：3式：80Y=20z把3式代入1式得：A=240Y所以要20分钟消除排队现象则有：X*20*Y=20*《4Y）+240Y求得x=16。所以8：00应开入口16个，而8：20由于消除了排队，开口数量只需要4个就行了（依据：决策论按决策环境分类确定型决策：决策环境是确定的，结果也是确定的。风险决策：决策环境是不确定的，但是结果发生的概率是一致的。不确定型决策：决策环境不确定，且结果也不确定，完全凭主观意识来决定。决策的六个要素80Y=20z）决策者、可供选择的方案（包括行动、策略）、衡量选择方案的准则（目的、目标、正确性等）、事件（被决策的对象）、每一事件的发生将会产生的某种结果、决策者的价值观。

## 第 10 页

决策论不确定型决策五种方案悲观主义准则（小中取大max(min),先取每个方案最小的收益，再取所有最小收益中最大的那个）；乐观主义准则（大中取大m圳ma难先取每个方案最大的收益，再取所有最大收益中最大的那个）；折中主义准则（设定折中系数a，用每个方案的最大收益*a+最小收益*（1·a），选择每个方案中计算结果最大的那个，可知，a=1时为乐观主义，a=0时为悲观主义）；等可能性准则（设定每个可能的结果的发生都是等可能的，这样就知道每个结果发生的概率，即将不确定型的问题转换为了风险决策问题）；后悔值准则（最小最大后悔值min（max），在不同的环境中（之前都是方案），投资方案获得的最大收益·当前选择的收益=后悔值，将所有后悔值中每个方案的最大后悔值选出，再从这些最大的后悔值中选择最小的即可）。决策论真题如下：决策矩阵：预计收益（单位万元人民币）投资策略后悔值矩阵：积极稳健俣守预计收益（单位万元人民币）投资策略积极稳健保守不景气50100300不景气2502000经济趋势预测不变巧0200250经济趋势顸测不变跹0500景气5003002000200300

## 第 11 页

决策论某地区仅有甲、乙两个企业为销售同种电子产品竞争市场份额。甲企业有三种策略A、B、c，乙企业也有三种策略I、、瓜。两企业分别独立地选择各种策略时，预计甲企业将增加的市场份额（百分点）见下表（负值表示乙企业将增加的市场份额）。若两企业都采纳稳妥的保守思想（从最坏处着想，争取最好的结果），则（）。甲企业增加市场份额A·甲选择策略B，乙选择策略皿B.甲选择策略A，乙选择策略甲企业筻略c.甲选择策略B，乙选择策略D.甲选择策略c，乙选择策略答案（57）D110120乙企业筻略10835解析应用悲观主义准则进行决策，决策结果为：甲选c。因为c在最差的情况，增长为0 ‰ 而其它的都A方案最差情况是降低1％，B方案最差降低5％。在乙企业决策时，注意一个问题，甲的增长即为乙的损失，所以《方案最多降低12％， " 方案最多降低10 ‰ 方案最多降低5 ‰ 所以应选lll。决策树真题如下：某电子商务公司妄从A地向B地的用户发送一批价值为90000元的货物。从A地到B地有水、陡两条路线。走隱路时比较安全，其运输成本为10000元；走水路时一般情况下的运输成本只要7000元，不过一旦遇到暴风雨天气，则会造成相当于这批货物总价值的10％的损失。根据历年情况，这期间出现暴风雨天气的概率为1／4，那么该电子商务公司该如何选择呢？好天气（75％70m水路暴风雨（25％）天气（75％）陆路暴风雨（25％7000+％0*1100001佣00

## 第 12 页

决策树某市场上某种零件由甲、乙、丙、丁四厂供货，供货数量之比为4：3：2：1。各厂产品的合格率分别为99％、98％、97·5％和95％。某抽检员发现了一件次品，它属于（）厂的概率最大。A.甲答案（52）B解析B.乙c.丙D.丁依据题意可知，甲乙丙丁的次品在最终产品中所占比例分别为：甲：40％*1％=0·4％乙：30％*2％=0·6％丙：20％*2·5％=0·5％丁：10％*5％=0·5％所以比例最高的是乙。数学建模数学建模是一种数学的思考方法，是运用数学的语言和方法，通过抽象和简化，建立能近似刻画并解决实际问题的模型的一种强有力的数学手段。数学建摸过程模型准备：了解问题的实际背景，明确其实际意义，掌握对象的各种信息。用数学语言来描述问题。模型假设：根据实际对象的特征和建模的目的，对问题进行必要的简化，并用精确的语言提出一些恰当的假设。模型建立：在假设的基础上，利用适当的数字工具来刻划各变量之间的数学关系，建立相应的数学结构。只要能够把问题描述清楚，尽量使用简单的数字工具。模型求解：利用获取的数据资料，对模型的所有参数做出计算（估计）。模型分析：对所得的结果进行数学上的分析。模型检验：将模型分析结果与实际情形进行比较，以此来验证模型的准确性、合理性和适用性。如果模型与实际较吻合，则要对计算结果给出其实际含义，并进行解释。如果模型与实际吻合较差，则应该修改假设，再次重复建摸过程。模型应用：应用方式因问题的性质和建模的目的而异。

## 第 13 页

数学建模数学建模方法直接分析法：根据对问题直接的内在的认识，直接构造出模型。类比法：根据之前类似的模型构造出一个新的模型。数据分析法：通过实验获得与问题相关的大量数据，用统计分析的方法来进行建模。构想法：对将来可能发生的情况给出逻辑上合理的方法和描述，而后用现有的方法来建模，然后不断的完善。', '系统架构设计师', @today + INTERVAL 17 DAY, 20, 1, 18
FROM DUAL WHERE @archBc IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM learn_card c WHERE c.bootcamp_id = @archBc AND c.is_deleted = 0
      AND (c.title = '数学与经济管理' OR c.plan_date = @today + INTERVAL 17 DAY)
  );
SET @archDay = (SELECT id FROM learn_card WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '数学与经济管理' OR plan_date = @today + INTERVAL 17 DAY) LIMIT 1);
INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status)
SELECT c.id, '系统架构设计师·数学与经济管理', 1, 17, 14, 1 FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM paper p WHERE p.name = '系统架构设计师·数学与经济管理' AND p.is_deleted = 0);
SET @archPaper = (SELECT id FROM paper WHERE name = '系统架构设计师·数学与经济管理' AND is_deleted = 0 LIMIT 1);
UPDATE paper SET question_total = 14, status = 1, paper_cate_id = (SELECT id FROM paper_cate WHERE name = '系统架构设计师' AND is_deleted = 0 LIMIT 1)
WHERE id = @archPaper;
UPDATE learn_card SET paper_id = @archPaper WHERE id = @archDay;
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构17-01', '最小生成树问题要解决什么？课件中的管道敷设和海上油井连管，约束分别是什么？', '最小生成树要在保证各点连通的前提下，使连接总成本最低。管道题要求九栋楼都能连通且成本最低；油井题要求从海岸经最近的油井把各井连起来，并且管道只能在油井处分叉。图和距离表目前无法完整辨认，所以这里不给出具体总长或总成本。', '', 0, '数学与经济管理', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构17-01' AND q.is_deleted = 0);
UPDATE question SET intro = '最小生成树问题要解决什么？课件中的管道敷设和海上油井连管，约束分别是什么？', answer = '最小生成树要在保证各点连通的前提下，使连接总成本最低。管道题要求九栋楼都能连通且成本最低；油井题要求从海岸经最近的油井把各井连起来，并且管道只能在油井处分叉。图和距离表目前无法完整辨认，所以这里不给出具体总长或总成本。', question_type = 0,
       knowledge_point = '数学与经济管理', exam_subject = '系统架构设计师'
WHERE name = '架构17-01' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第1题', 1 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构17-01' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构17-02', '最短路径问题在课件例子里要求什么？为什么不能根据现有 OCR 直接给出 A 到 F 的具体距离？', '例子要求根据节点之间的方向和距离，求从 A 到 F 的最短距离。现有 OCR 只较清楚地保留了选项，没有完整保留路径表，因此不能仅凭选项猜测答案。', '', 0, '数学与经济管理', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构17-02' AND q.is_deleted = 0);
UPDATE question SET intro = '最短路径问题在课件例子里要求什么？为什么不能根据现有 OCR 直接给出 A 到 F 的具体距离？', answer = '例子要求根据节点之间的方向和距离，求从 A 到 F 的最短距离。现有 OCR 只较清楚地保留了选项，没有完整保留路径表，因此不能仅凭选项猜测答案。', question_type = 0,
       knowledge_point = '数学与经济管理', exam_subject = '系统架构设计师'
WHERE name = '架构17-02' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第2题', 2 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构17-02' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构17-03', '最大流问题关心什么？运输网和多供应点例子分别要求计算什么？', '最大流关心从源点到汇点在容量限制下最多能通过多少流量。运输网例子求两节点之间的最大运输能力；供应例子求三个供应点每天最多能运来多少原料。容量数字需要对照原图，不能用残缺 OCR 硬算。', '', 0, '数学与经济管理', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构17-03' AND q.is_deleted = 0);
UPDATE question SET intro = '最大流问题关心什么？运输网和多供应点例子分别要求计算什么？', answer = '最大流关心从源点到汇点在容量限制下最多能通过多少流量。运输网例子求两节点之间的最大运输能力；供应例子求三个供应点每天最多能运来多少原料。容量数字需要对照原图，不能用残缺 OCR 硬算。', question_type = 0,
       knowledge_point = '数学与经济管理', exam_subject = '系统架构设计师'
WHERE name = '架构17-03' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第3题', 3 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构17-03' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构17-04', '线性规划由哪三部分组成？可行解和最优解是什么？最优解可能有几种情况？', '由线性目标函数、线性约束条件和变量非负条件组成。满足约束的非负变量组构成可行解；使目标函数达到极值的可行解是最优解。最优解可能没有、只有一个，或者有无穷多个。', '', 0, '数学与经济管理', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构17-04' AND q.is_deleted = 0);
UPDATE question SET intro = '线性规划由哪三部分组成？可行解和最优解是什么？最优解可能有几种情况？', answer = '由线性目标函数、线性约束条件和变量非负条件组成。满足约束的非负变量组构成可行解；使目标函数达到极值的可行解是最优解。最优解可能没有、只有一个，或者有无穷多个。', question_type = 0,
       knowledge_point = '数学与经济管理', exam_subject = '系统架构设计师'
WHERE name = '架构17-04' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第4题', 4 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构17-04' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构17-05', '动态规划在课件中用来处理哪类资源分配或进货问题？做题时应先看清哪些条件？', '一类是把有限资金分配给多个项目，比较不同投资额对应的收益；另一类是根据销量概率决定进货量，并考虑卖不完后的处理损失。应先确认投资额、收益、进价、售价、处理价和概率，这些数字在 OCR 中并不完整。', '', 0, '数学与经济管理', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构17-05' AND q.is_deleted = 0);
UPDATE question SET intro = '动态规划在课件中用来处理哪类资源分配或进货问题？做题时应先看清哪些条件？', answer = '一类是把有限资金分配给多个项目，比较不同投资额对应的收益；另一类是根据销量概率决定进货量，并考虑卖不完后的处理损失。应先确认投资额、收益、进价、售价、处理价和概率，这些数字在 OCR 中并不完整。', question_type = 0,
       knowledge_point = '数学与经济管理', exam_subject = '系统架构设计师'
WHERE name = '架构17-05' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第5题', 5 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构17-05' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构17-06', '运输问题里，伏格尔法用来做什么？', '伏格尔法用于运输问题，帮助选择总运费较低的调运方案。具体单价表目前无法完整还原，所以不给出运输成本数值。', '', 0, '数学与经济管理', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构17-06' AND q.is_deleted = 0);
UPDATE question SET intro = '运输问题里，伏格尔法用来做什么？', answer = '伏格尔法用于运输问题，帮助选择总运费较低的调运方案。具体单价表目前无法完整还原，所以不给出运输成本数值。', question_type = 0,
       knowledge_point = '数学与经济管理', exam_subject = '系统架构设计师'
WHERE name = '架构17-06' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第6题', 6 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构17-06' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构17-07', '课件中的网站降价博弈里，两个网站各自独立决策时会倾向什么策略？为什么？', '按课件给出的利润关系，一方单独降价可以多获利，双方都降价则利润都下降。各自独立分析后，都会倾向选择降价，因为无论对方是否降价，自己降价都更有利。这是囚徒困境式的结果。', '', 0, '数学与经济管理', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构17-07' AND q.is_deleted = 0);
UPDATE question SET intro = '课件中的网站降价博弈里，两个网站各自独立决策时会倾向什么策略？为什么？', answer = '按课件给出的利润关系，一方单独降价可以多获利，双方都降价则利润都下降。各自独立分析后，都会倾向选择降价，因为无论对方是否降价，自己降价都更有利。这是囚徒困境式的结果。', question_type = 0,
       knowledge_point = '数学与经济管理', exam_subject = '系统架构设计师'
WHERE name = '架构17-07' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第7题', 7 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构17-07' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构17-08', '状态转移矩阵描述什么？两个月后的份额变化为什么必须先把矩阵数字读准？', '它描述当月品牌份额转到下月其他品牌的比例。份额变化必须用转移概率逐步计算；矩阵数字若读错，结论会完全不同，所以不能在数字不清时给出增减幅度。', '', 0, '数学与经济管理', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构17-08' AND q.is_deleted = 0);
UPDATE question SET intro = '状态转移矩阵描述什么？两个月后的份额变化为什么必须先把矩阵数字读准？', answer = '它描述当月品牌份额转到下月其他品牌的比例。份额变化必须用转移概率逐步计算；矩阵数字若读错，结论会完全不同，所以不能在数字不清时给出增减幅度。', question_type = 0,
       knowledge_point = '数学与经济管理', exam_subject = '系统架构设计师'
WHERE name = '架构17-08' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第8题', 8 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构17-08' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构17-09', '排队问题里，已知不同入口数对应的清空时间，要求尽量少开入口并在限定时间内消除排队。这类题通常先设哪些未知量？', '通常设开始前已经排队的人数、每分钟新到达人数，以及每个入口每分钟能检票的人数。再用不同入口数对应的清空时间建立方程。课件解析给出了这组设定和计算结果，但应以能核对的原题数字为准。', '', 0, '数学与经济管理', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构17-09' AND q.is_deleted = 0);
UPDATE question SET intro = '排队问题里，已知不同入口数对应的清空时间，要求尽量少开入口并在限定时间内消除排队。这类题通常先设哪些未知量？', answer = '通常设开始前已经排队的人数、每分钟新到达人数，以及每个入口每分钟能检票的人数。再用不同入口数对应的清空时间建立方程。课件解析给出了这组设定和计算结果，但应以能核对的原题数字为准。', question_type = 0,
       knowledge_point = '数学与经济管理', exam_subject = '系统架构设计师'
WHERE name = '架构17-09' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第9题', 9 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构17-09' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构17-10', '确定型、风险型和不确定型决策有何不同？决策通常包含哪六个要素？', '确定型决策的环境和结果都确定；风险型决策的环境不确定，但结果概率已知；不确定型决策的环境和结果都不明确。六个要素是决策者、可选方案、衡量准则、事件、结果和决策者的价值观。', '', 0, '数学与经济管理', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构17-10' AND q.is_deleted = 0);
UPDATE question SET intro = '确定型、风险型和不确定型决策有何不同？决策通常包含哪六个要素？', answer = '确定型决策的环境和结果都确定；风险型决策的环境不确定，但结果概率已知；不确定型决策的环境和结果都不明确。六个要素是决策者、可选方案、衡量准则、事件、结果和决策者的价值观。', question_type = 0,
       knowledge_point = '数学与经济管理', exam_subject = '系统架构设计师'
WHERE name = '架构17-10' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第10题', 10 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构17-10' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构17-11', '不确定型决策的五种准则分别怎样选择方案？', '悲观准则先取每个方案的最差收益，再选其中最好的。乐观准则先取每个方案的最好收益，再选其中最好的。折中准则按系数在最好和最差之间加权。等可能准则假定各种结果机会相同，从而转成风险决策。后悔值准则先算各方案的最大后悔值，再选最大后悔值最小的方案。', '', 0, '数学与经济管理', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构17-11' AND q.is_deleted = 0);
UPDATE question SET intro = '不确定型决策的五种准则分别怎样选择方案？', answer = '悲观准则先取每个方案的最差收益，再选其中最好的。乐观准则先取每个方案的最好收益，再选其中最好的。折中准则按系数在最好和最差之间加权。等可能准则假定各种结果机会相同，从而转成风险决策。后悔值准则先算各方案的最大后悔值，再选最大后悔值最小的方案。', question_type = 0,
       knowledge_point = '数学与经济管理', exam_subject = '系统架构设计师'
WHERE name = '架构17-11' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第11题', 11 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构17-11' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构17-12', '决策树例子中，走陆路和水路的成本结构是什么？做期望比较前必须确认哪些概率和损失？', '陆路成本固定且较安全；水路平时成本更低，但遇到暴风雨要承担货值一定比例的损失。比较前期望成本时，必须确认陆路费用、水路费用、损失比例和暴风雨概率。现有 OCR 对这些数字的识别不完整，不宜直接给出最终选择。', '', 0, '数学与经济管理', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构17-12' AND q.is_deleted = 0);
UPDATE question SET intro = '决策树例子中，走陆路和水路的成本结构是什么？做期望比较前必须确认哪些概率和损失？', answer = '陆路成本固定且较安全；水路平时成本更低，但遇到暴风雨要承担货值一定比例的损失。比较前期望成本时，必须确认陆路费用、水路费用、损失比例和暴风雨概率。现有 OCR 对这些数字的识别不完整，不宜直接给出最终选择。', question_type = 0,
       knowledge_point = '数学与经济管理', exam_subject = '系统架构设计师'
WHERE name = '架构17-12' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第12题', 12 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构17-12' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构17-13', '次品来源问题里，为什么不能只比较各厂合格率，还要结合供货比例？', '发现次品后，要看该厂次品在全部次品中所占的比例，也就是供货比例乘以次品率。合格率高但供货量大的工厂，贡献的次品不一定最少。', '', 0, '数学与经济管理', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构17-13' AND q.is_deleted = 0);
UPDATE question SET intro = '次品来源问题里，为什么不能只比较各厂合格率，还要结合供货比例？', answer = '发现次品后，要看该厂次品在全部次品中所占的比例，也就是供货比例乘以次品率。合格率高但供货量大的工厂，贡献的次品不一定最少。', question_type = 0,
       knowledge_point = '数学与经济管理', exam_subject = '系统架构设计师'
WHERE name = '架构17-13' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第13题', 13 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构17-13' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构17-14', '数学建模通常经过哪些步骤？直接分析、类比、数据分析和构想四种方法有何不同？', '步骤包括模型准备、模型假设、模型建立、模型求解、模型分析、模型检验和模型应用。直接分析法根据对问题的直接认识建模；类比法借用已有的相似模型；数据分析法用统计方法处理实验数据；构想法则先对可能情况做合理描述，再逐步完善模型。', '', 0, '数学与经济管理', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构17-14' AND q.is_deleted = 0);
UPDATE question SET intro = '数学建模通常经过哪些步骤？直接分析、类比、数据分析和构想四种方法有何不同？', answer = '步骤包括模型准备、模型假设、模型建立、模型求解、模型分析、模型检验和模型应用。直接分析法根据对问题的直接认识建模；类比法借用已有的相似模型；数据分析法用统计方法处理实验数据；构想法则先对可能情况做合理描述，再逐步完善模型。', question_type = 0,
       knowledge_point = '数学与经济管理', exam_subject = '系统架构设计师'
WHERE name = '架构17-14' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第14题', 14 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构17-14' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '最小生成树要同时满足哪两个要求？', '所有点保持连通，并且连接总成本最低。', '系统架构设计师', 1 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '最小生成树要同时满足哪两个要求？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '所有点保持连通，并且连接总成本最低。', exam_subject = '系统架构设计师', order_num = 1, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '最小生成树要同时满足哪两个要求？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '为什么看不清距离表时不能直接报最短路答案？', '最短路完全依赖各段距离。数字无法确认时，只能保留题意，不能猜一个结果。', '系统架构设计师', 2 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '为什么看不清距离表时不能直接报最短路答案？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '最短路完全依赖各段距离。数字无法确认时，只能保留题意，不能猜一个结果。', exam_subject = '系统架构设计师', order_num = 2, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '为什么看不清距离表时不能直接报最短路答案？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '最大流问题求的是什么？', '在各段容量限制下，从起点到终点最多能通过的流量。', '系统架构设计师', 3 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '最大流问题求的是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '在各段容量限制下，从起点到终点最多能通过的流量。', exam_subject = '系统架构设计师', order_num = 3, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '最大流问题求的是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '线性规划模型由哪三部分组成？', '线性目标函数、线性约束条件、变量非负条件。', '系统架构设计师', 4 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '线性规划模型由哪三部分组成？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '线性目标函数、线性约束条件、变量非负条件。', exam_subject = '系统架构设计师', order_num = 4, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '线性规划模型由哪三部分组成？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '线性规划的最优解可能有几种情况？', '没有最优解、只有一个最优解，或者有无穷多个最优解。', '系统架构设计师', 5 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '线性规划的最优解可能有几种情况？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '没有最优解、只有一个最优解，或者有无穷多个最优解。', exam_subject = '系统架构设计师', order_num = 5, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '线性规划的最优解可能有几种情况？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '动态规划分配投资时，通常比较什么？', '不同投资额对应的收益，再找出总收益最大的分配方式。', '系统架构设计师', 6 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '动态规划分配投资时，通常比较什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '不同投资额对应的收益，再找出总收益最大的分配方式。', exam_subject = '系统架构设计师', order_num = 6, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '动态规划分配投资时，通常比较什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '课件中的网站降价博弈，双方独立决策后通常会怎样？', '双方都会倾向降价，结果是都只得到较低利润。', '系统架构设计师', 7 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '课件中的网站降价博弈，双方独立决策后通常会怎样？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '双方都会倾向降价，结果是都只得到较低利润。', exam_subject = '系统架构设计师', order_num = 7, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '课件中的网站降价博弈，双方独立决策后通常会怎样？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '确定型、风险型和不确定型决策有何不同？', '确定型的环境和结果都确定；风险型结果概率已知；不确定型连结果概率也不明确。', '系统架构设计师', 8 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '确定型、风险型和不确定型决策有何不同？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '确定型的环境和结果都确定；风险型结果概率已知；不确定型连结果概率也不明确。', exam_subject = '系统架构设计师', order_num = 8, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '确定型、风险型和不确定型决策有何不同？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '悲观主义准则怎样选方案？', '先找出每个方案的最差收益，再在这些最差收益里选最好的一个。', '系统架构设计师', 9 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '悲观主义准则怎样选方案？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '先找出每个方案的最差收益，再在这些最差收益里选最好的一个。', exam_subject = '系统架构设计师', order_num = 9, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '悲观主义准则怎样选方案？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '后悔值准则怎样选方案？', '先计算每个方案的最大后悔值，再选择最大后悔值最小的方案。', '系统架构设计师', 10 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '后悔值准则怎样选方案？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '先计算每个方案的最大后悔值，再选择最大后悔值最小的方案。', exam_subject = '系统架构设计师', order_num = 10, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '后悔值准则怎样选方案？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '判断次品最可能来自哪家工厂时，为什么要看供货比例？', '最终次品占比取决于供货比例和该厂次品率的乘积，不能只看合格率。', '系统架构设计师', 11 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '判断次品最可能来自哪家工厂时，为什么要看供货比例？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '最终次品占比取决于供货比例和该厂次品率的乘积，不能只看合格率。', exam_subject = '系统架构设计师', order_num = 11, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '判断次品最可能来自哪家工厂时，为什么要看供货比例？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '数学建模为什么要做模型检验？', '要把模型结果和实际情况比较，确认模型是否准确、合理、可用；偏差较大时要修改假设并重新建模。', '系统架构设计师', 12 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '数学建模为什么要做模型检验？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '要把模型结果和实际情况比较，确认模型是否准确、合理、可用；偏差较大时要修改假设并重新建模。', exam_subject = '系统架构设计师', order_num = 12, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '数学建模为什么要做模型检验？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '决策的六个要素是什么？', '决策者、可选方案、衡量准则、事件、结果，以及决策者的价值观。', '系统架构设计师', 13 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '决策的六个要素是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '决策者、可选方案、衡量准则、事件、结果，以及决策者的价值观。', exam_subject = '系统架构设计师', order_num = 13, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '决策的六个要素是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '等可能性准则怎样把不确定决策变成风险决策？', '先假定各种可能结果出现的机会相同，从而得到每个结果的概率。', '系统架构设计师', 14 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '等可能性准则怎样把不确定决策变成风险决策？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '先假定各种可能结果出现的机会相同，从而得到每个结果的概率。', exam_subject = '系统架构设计师', order_num = 14, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '等可能性准则怎样把不确定决策变成风险决策？' AND is_deleted = 0;

-- 18 知识产权与标准化
UPDATE learn_card SET title = '知识产权与标准化', summary = '知识产权与标准化', content = '## 第 1 页

知识产权和标准化知识产权概述保护期限知识产权人的确定侵权判断标准划分知识产权概述0知识产权是指公民、法人、非法人单位对自己的创造性智力成果和其他科技成果依法享有的民事权是智力成果的创造人依法享有的权利和在生产经营活动中标记所有人依法所享有的权利的总称。包含著作权 ` 专利权、商标权、商业秘密权、植物新品种权、集成电路布图设计权和地理标志权等。令无体性：知识产权的对象是没有具体形体，是智力创造成果，是一种抽象的财富令专有性：指除权利人同意或法律规定外，权利人以外的任何人不得享有或使用该项权利。0地域性：指知识产权只在授予其权利的国家或确认其权利的国家产生，并且只能在该国范围内受法律保护，而其他国家则不受保护令时间性：仅在法律规定的期限内受到保护一旦超过期限，权利自行消灭，相关知识产品即成为整个社会的共同财富，为全人类所共同使用。

## 第 2 页

保护期限0知识产权具有地域限制，保护期限各种情况如下表所示署名修改权客唪类型公昆作品单位作品公昆軟件单位欤件产品注册商标权力类型署名权、修改权、保乍品宛整权没有限制保护期限发表权、使用权和获彳酬叹发表使用权和获酬猊作者终生及其死亡后的50年（弟50年的12月31日50年（首冫表后的弟50年的12月31日），若具间未发表，不保护。没有制发表权、复制权、发行权出租权、作者终生及死后50年（50年12月31日）。合作信患网蟈播杈、翻译权、使用许开发，以品后死亡作者为准，可权、获得报酬权、上权发表权、复制权、发行仅、出租权、50年（首冫表后的弟50年的12月31日），若其信息网专播权、翻又、使用许可权、获得报酬权、上仅发专利仅实用新型和外现设计专利权商业秘间未发表，不保护有效期10年（若注册人死亡倒闻1年后，宋转移则可注销，期满后6个月内必须续注）保炉崩为20年（从申请日）保护期为10年（从申请日开始）不确定，公开后公众可用知识产权人的确定0知识产权人的确定（1）职务作品情况说明欤件专利权作品职务作品职务作品判兑明利用里应的物质技木条件进行创作，荇由单应承担责任的有合同约定，其著作仅属手单位属于本职工作中明确规定的开发目标属于从事本职工作活动的结果使用了单资金、专用设番、未公的信息蓉物质、技术条件，并由单位或组织承担责任的欤件本职工作中作出的发明创造行本单位交付的本职工作之外的任务所作出的发明创造离职、退休调动工作后1年内，与原单位工作相关除暑名权外其他著作权归单恤除署名权外其他著作权归单位作萏拥有者作权，单位有权在业务范围内优先使用单位享有著作权单位享有著作权单位享有著作权单位享有专利单位享有专利单位享有苷利

## 第 3 页

知识产权人的确定（2）委托作品0单位和委托的区别在于，当合同中未规定著作权的归属时，著作权默认归于单位，而委托创作中，著作权默认归属于创作方个人，具体如下：情况说明判兑明有合同约定，者亻又归安吒方台同巾未约定著作权归属只进行组织、提供咨询意见、物质条件归属妥托方创作方作品欤件委吒刨作合作不車有著嗡钭又或萏进行冥他辅助工作享有，按人比·共同创作的成果可分割的，可分拜申请·谁先申请拥有（陈知名商标的非法抢注）同申请，则根据谁先使用（需提供证倨）无法 } 迢共证踞协商归属，无效使用签（但不可不定）谁先申请谁拥有伺时申清则协商归属，但不能够同时驳回双方的专利申请侵权判定中国公民、法人或者其他组织的作品，不论是否发表，都享有著作权开发软件所用的思想、处理过程、操作方法或者数学概念不受保护。0著作权法不适用于下列情形法律、法规、国家机关的决议、决定、命令和其他具有立法、行政、司法性质的文件，及其官方正式译文；时事新闻；历法、通用数表、通用表格和公式。0侵权判定不侵权/个人学习、研者欣·适当引用，/公丹演讲内容用于教学或研究复制馆瘢作品；免表演他人作品7室外公共场所艺术品临摹、绘画、摄将汊语作品译成少民族语言作品或盲文出版。侵权耒经许可，发表他人作品/未经台作作者许可，将与他人合作创作的作品当作目己单独创作的作品友表的；/耒参加刨作，在他人作品署名/歪曲、篡改他人作品的，/剽窟他人作品的，/使用他人作品，未付报酬/未经出版者许可，使用具出版的图书、期刊的版式设计的。

## 第 4 页

考试真题关于知识产权的理解，不正确的是（）。A、知识产权的客体不是有形物，而是知识，信息等抽象物B、知识产权具有地域性，即在本国获得承认的和保护的知识知识产权不具有域外效力c、对于专利权的域外效力，可以亻衣赖国际公约或者双边协定取得D、知识产权具有一定的有效期限，无法永远存续 〖 答案 〗 c李某购买了一张有注册商标的应用软件光盘，则李某享有（）。A．注册商标专用权B．该光盘的所有权 〖 答案 〗 B考试真题根据著作权法规定，当著作权属于公民时，著作权人署名权的保护期为()。A永久B.100年答案：AA、甲享有专利申请权，乙不享有C、甲、乙都享有专利申请权 〖 答案 〗 cc．该软件的著作权D该软件的复制权C.50年D.20年甲乙两人分别独立开发出相同主题的阀门，但甲完成在先，乙完成在后。依据专利法规定，B、甲不享有专利申请权，乙享有D、甲、乙都不享有专利申请权0。

## 第 5 页

根据标准制定机构和适用范围的不同，可分为国际标准、国家标准、行业标准、区域/地方标准和企业标准（1）国际标准，是指国际标准化组织(ISO)、国际电工委员会(IEC)和国际电信联盟(ITU)制定的标准，以及国际标准化组织确认并公布的其他国际组织制定的标准。国际标准在世界范围内统一使用，提供各国参考（2）国家标准：是指由国家标准化主管机构制定或批准发布，在全国范围内统一适用的标准。比如：GB--中华人民共和国国家标准，强制性国家标准代号为GB，推荐性国家标准代号为GB/T，国家标准指导性文件代号为GB/z,国军标代号为G 」 B。ANSI(Americanstandardslnstitute)一美国国家标准协会标准；（3）行业标准：是由某个行业机构、团体等制定的，适用于某个特定行业业务领域的标准。比如：IEEE---美国电气电子工程师学会标准；GA一公共安全标准，YD一通信行业标准；（4）区域/地方标准：是由某一区域/地方内的标准化主管机构制定、批准发布的，适用于某个特定区域/地方的标准。比如：EN一欧洲标准，（5）企业标准：是企业范围内根据需要协调、统一的技术要求、管理要求和工作要求所制定的标准，适用于本企业内部的标准一般以Q字开头，比如Q/320101RER007一2012，其中320101代表地区，RER代表企业名称代号，001代表该企业该标准的序号孬2012代表年号。标准划分',
       category = '系统架构设计师', plan_date = @today + INTERVAL 18 DAY, status = 1, article_id = NULL
WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '架构学习卡片 18' OR title = '知识产权与标准化' OR plan_date = @today + INTERVAL 18 DAY);
INSERT INTO learn_card (bootcamp_id, title, summary, content, category, plan_date, est_minutes, status, order_num)
SELECT @archBc, '知识产权与标准化', '知识产权与标准化', '## 第 1 页

知识产权和标准化知识产权概述保护期限知识产权人的确定侵权判断标准划分知识产权概述0知识产权是指公民、法人、非法人单位对自己的创造性智力成果和其他科技成果依法享有的民事权是智力成果的创造人依法享有的权利和在生产经营活动中标记所有人依法所享有的权利的总称。包含著作权 ` 专利权、商标权、商业秘密权、植物新品种权、集成电路布图设计权和地理标志权等。令无体性：知识产权的对象是没有具体形体，是智力创造成果，是一种抽象的财富令专有性：指除权利人同意或法律规定外，权利人以外的任何人不得享有或使用该项权利。0地域性：指知识产权只在授予其权利的国家或确认其权利的国家产生，并且只能在该国范围内受法律保护，而其他国家则不受保护令时间性：仅在法律规定的期限内受到保护一旦超过期限，权利自行消灭，相关知识产品即成为整个社会的共同财富，为全人类所共同使用。

## 第 2 页

保护期限0知识产权具有地域限制，保护期限各种情况如下表所示署名修改权客唪类型公昆作品单位作品公昆軟件单位欤件产品注册商标权力类型署名权、修改权、保乍品宛整权没有限制保护期限发表权、使用权和获彳酬叹发表使用权和获酬猊作者终生及其死亡后的50年（弟50年的12月31日50年（首冫表后的弟50年的12月31日），若具间未发表，不保护。没有制发表权、复制权、发行权出租权、作者终生及死后50年（50年12月31日）。合作信患网蟈播杈、翻译权、使用许开发，以品后死亡作者为准，可权、获得报酬权、上权发表权、复制权、发行仅、出租权、50年（首冫表后的弟50年的12月31日），若其信息网专播权、翻又、使用许可权、获得报酬权、上仅发专利仅实用新型和外现设计专利权商业秘间未发表，不保护有效期10年（若注册人死亡倒闻1年后，宋转移则可注销，期满后6个月内必须续注）保炉崩为20年（从申请日）保护期为10年（从申请日开始）不确定，公开后公众可用知识产权人的确定0知识产权人的确定（1）职务作品情况说明欤件专利权作品职务作品职务作品判兑明利用里应的物质技木条件进行创作，荇由单应承担责任的有合同约定，其著作仅属手单位属于本职工作中明确规定的开发目标属于从事本职工作活动的结果使用了单资金、专用设番、未公的信息蓉物质、技术条件，并由单位或组织承担责任的欤件本职工作中作出的发明创造行本单位交付的本职工作之外的任务所作出的发明创造离职、退休调动工作后1年内，与原单位工作相关除暑名权外其他著作权归单恤除署名权外其他著作权归单位作萏拥有者作权，单位有权在业务范围内优先使用单位享有著作权单位享有著作权单位享有著作权单位享有专利单位享有专利单位享有苷利

## 第 3 页

知识产权人的确定（2）委托作品0单位和委托的区别在于，当合同中未规定著作权的归属时，著作权默认归于单位，而委托创作中，著作权默认归属于创作方个人，具体如下：情况说明判兑明有合同约定，者亻又归安吒方台同巾未约定著作权归属只进行组织、提供咨询意见、物质条件归属妥托方创作方作品欤件委吒刨作合作不車有著嗡钭又或萏进行冥他辅助工作享有，按人比·共同创作的成果可分割的，可分拜申请·谁先申请拥有（陈知名商标的非法抢注）同申请，则根据谁先使用（需提供证倨）无法 } 迢共证踞协商归属，无效使用签（但不可不定）谁先申请谁拥有伺时申清则协商归属，但不能够同时驳回双方的专利申请侵权判定中国公民、法人或者其他组织的作品，不论是否发表，都享有著作权开发软件所用的思想、处理过程、操作方法或者数学概念不受保护。0著作权法不适用于下列情形法律、法规、国家机关的决议、决定、命令和其他具有立法、行政、司法性质的文件，及其官方正式译文；时事新闻；历法、通用数表、通用表格和公式。0侵权判定不侵权/个人学习、研者欣·适当引用，/公丹演讲内容用于教学或研究复制馆瘢作品；免表演他人作品7室外公共场所艺术品临摹、绘画、摄将汊语作品译成少民族语言作品或盲文出版。侵权耒经许可，发表他人作品/未经台作作者许可，将与他人合作创作的作品当作目己单独创作的作品友表的；/耒参加刨作，在他人作品署名/歪曲、篡改他人作品的，/剽窟他人作品的，/使用他人作品，未付报酬/未经出版者许可，使用具出版的图书、期刊的版式设计的。

## 第 4 页

考试真题关于知识产权的理解，不正确的是（）。A、知识产权的客体不是有形物，而是知识，信息等抽象物B、知识产权具有地域性，即在本国获得承认的和保护的知识知识产权不具有域外效力c、对于专利权的域外效力，可以亻衣赖国际公约或者双边协定取得D、知识产权具有一定的有效期限，无法永远存续 〖 答案 〗 c李某购买了一张有注册商标的应用软件光盘，则李某享有（）。A．注册商标专用权B．该光盘的所有权 〖 答案 〗 B考试真题根据著作权法规定，当著作权属于公民时，著作权人署名权的保护期为()。A永久B.100年答案：AA、甲享有专利申请权，乙不享有C、甲、乙都享有专利申请权 〖 答案 〗 cc．该软件的著作权D该软件的复制权C.50年D.20年甲乙两人分别独立开发出相同主题的阀门，但甲完成在先，乙完成在后。依据专利法规定，B、甲不享有专利申请权，乙享有D、甲、乙都不享有专利申请权0。

## 第 5 页

根据标准制定机构和适用范围的不同，可分为国际标准、国家标准、行业标准、区域/地方标准和企业标准（1）国际标准，是指国际标准化组织(ISO)、国际电工委员会(IEC)和国际电信联盟(ITU)制定的标准，以及国际标准化组织确认并公布的其他国际组织制定的标准。国际标准在世界范围内统一使用，提供各国参考（2）国家标准：是指由国家标准化主管机构制定或批准发布，在全国范围内统一适用的标准。比如：GB--中华人民共和国国家标准，强制性国家标准代号为GB，推荐性国家标准代号为GB/T，国家标准指导性文件代号为GB/z,国军标代号为G 」 B。ANSI(Americanstandardslnstitute)一美国国家标准协会标准；（3）行业标准：是由某个行业机构、团体等制定的，适用于某个特定行业业务领域的标准。比如：IEEE---美国电气电子工程师学会标准；GA一公共安全标准，YD一通信行业标准；（4）区域/地方标准：是由某一区域/地方内的标准化主管机构制定、批准发布的，适用于某个特定区域/地方的标准。比如：EN一欧洲标准，（5）企业标准：是企业范围内根据需要协调、统一的技术要求、管理要求和工作要求所制定的标准，适用于本企业内部的标准一般以Q字开头，比如Q/320101RER007一2012，其中320101代表地区，RER代表企业名称代号，001代表该企业该标准的序号孬2012代表年号。标准划分', '系统架构设计师', @today + INTERVAL 18 DAY, 20, 1, 19
FROM DUAL WHERE @archBc IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM learn_card c WHERE c.bootcamp_id = @archBc AND c.is_deleted = 0
      AND (c.title = '知识产权与标准化' OR c.plan_date = @today + INTERVAL 18 DAY)
  );
SET @archDay = (SELECT id FROM learn_card WHERE bootcamp_id = @archBc AND is_deleted = 0
  AND (title = '知识产权与标准化' OR plan_date = @today + INTERVAL 18 DAY) LIMIT 1);
INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status)
SELECT c.id, '系统架构设计师·知识产权与标准化', 1, 18, 12, 1 FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM paper p WHERE p.name = '系统架构设计师·知识产权与标准化' AND p.is_deleted = 0);
SET @archPaper = (SELECT id FROM paper WHERE name = '系统架构设计师·知识产权与标准化' AND is_deleted = 0 LIMIT 1);
UPDATE paper SET question_total = 12, status = 1, paper_cate_id = (SELECT id FROM paper_cate WHERE name = '系统架构设计师' AND is_deleted = 0 LIMIT 1)
WHERE id = @archPaper;
UPDATE learn_card SET paper_id = @archPaper WHERE id = @archDay;
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构18-01', '知识产权是什么？它通常包括哪些权利？', '知识产权是公民、法人或其他组织对自己的智力成果依法享有的权利，也包括生产经营中的标记权。它包括著作权、专利权、商标权、商业秘密权、植物新品种权、集成电路布图设计和地理标志等。', '', 0, '知识产权与标准化', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构18-01' AND q.is_deleted = 0);
UPDATE question SET intro = '知识产权是什么？它通常包括哪些权利？', answer = '知识产权是公民、法人或其他组织对自己的智力成果依法享有的权利，也包括生产经营中的标记权。它包括著作权、专利权、商标权、商业秘密权、植物新品种权、集成电路布图设计和地理标志等。', question_type = 0,
       knowledge_point = '知识产权与标准化', exam_subject = '系统架构设计师'
WHERE name = '架构18-01' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第1题', 1 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构18-01' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构18-02', '知识产权的无体性、专有性、地域性和时间性分别是什么意思？', '无体性指权利对象是知识和信息这类抽象成果。专有性指未经权利人同意或法律允许，他人不得享有或使用。地域性指权利只在授予或确认它的国家范围内受保护。时间性指保护只在法定期限内有效，期满后进入公共领域。', '', 0, '知识产权与标准化', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构18-02' AND q.is_deleted = 0);
UPDATE question SET intro = '知识产权的无体性、专有性、地域性和时间性分别是什么意思？', answer = '无体性指权利对象是知识和信息这类抽象成果。专有性指未经权利人同意或法律允许，他人不得享有或使用。地域性指权利只在授予或确认它的国家范围内受保护。时间性指保护只在法定期限内有效，期满后进入公共领域。', question_type = 0,
       knowledge_point = '知识产权与标准化', exam_subject = '系统架构设计师'
WHERE name = '架构18-02' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第2题', 2 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构18-02' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构18-03', '公民作品和单位作品在保护期限上有什么差别？软件著作权的保护期如何计算？', '公民作品的发表权、使用权和获得报酬权保护到作者死亡后第五十年的 12 月 31 日；单位作品保护到首次发表后第五十年的 12 月 31 日，期间未发表的不再保护。软件著作权中，公民软件保护到作者死亡后五十年，单位软件保护到首次发表后第五十年。署名权和修改权等不受期限限制。', '', 0, '知识产权与标准化', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构18-03' AND q.is_deleted = 0);
UPDATE question SET intro = '公民作品和单位作品在保护期限上有什么差别？软件著作权的保护期如何计算？', answer = '公民作品的发表权、使用权和获得报酬权保护到作者死亡后第五十年的 12 月 31 日；单位作品保护到首次发表后第五十年的 12 月 31 日，期间未发表的不再保护。软件著作权中，公民软件保护到作者死亡后五十年，单位软件保护到首次发表后第五十年。署名权和修改权等不受期限限制。', question_type = 0,
       knowledge_point = '知识产权与标准化', exam_subject = '系统架构设计师'
WHERE name = '架构18-03' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第3题', 3 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构18-03' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构18-04', '发明专利、实用新型和外观设计的保护期分别是多久，从什么时候起算？商标权的有效期和续展有什么要求？', '发明专利保护二十年，实用新型和外观设计保护十年，都从申请日起算。注册商标有效期十年；权利人死亡后一年内未转移的可以注销，期满前六个月内必须办理续展。', '', 0, '知识产权与标准化', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构18-04' AND q.is_deleted = 0);
UPDATE question SET intro = '发明专利、实用新型和外观设计的保护期分别是多久，从什么时候起算？商标权的有效期和续展有什么要求？', answer = '发明专利保护二十年，实用新型和外观设计保护十年，都从申请日起算。注册商标有效期十年；权利人死亡后一年内未转移的可以注销，期满前六个月内必须办理续展。', question_type = 0,
       knowledge_point = '知识产权与标准化', exam_subject = '系统架构设计师'
WHERE name = '架构18-04' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第4题', 4 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构18-04' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构18-05', '职务作品和一般委托作品在著作权归属上有何不同？', '有合同约定的，按合同确定归属。没有约定时，职务作品中除署名权外的其他权利通常归单位；委托创作的著作权默认归创作方。', '', 0, '知识产权与标准化', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构18-05' AND q.is_deleted = 0);
UPDATE question SET intro = '职务作品和一般委托作品在著作权归属上有何不同？', answer = '有合同约定的，按合同确定归属。没有约定时，职务作品中除署名权外的其他权利通常归单位；委托创作的著作权默认归创作方。', question_type = 0,
       knowledge_point = '知识产权与标准化', exam_subject = '系统架构设计师'
WHERE name = '架构18-05' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第5题', 5 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构18-05' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构18-06', '职务发明创造在什么情况下由单位享有专利权？', '执行本单位任务，或者主要利用本单位物质技术条件完成的发明创造，专利权归单位。离职、退休或调动后一年内作出的与原单位工作相关的发明，也由单位享有。', '', 0, '知识产权与标准化', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构18-06' AND q.is_deleted = 0);
UPDATE question SET intro = '职务发明创造在什么情况下由单位享有专利权？', answer = '执行本单位任务，或者主要利用本单位物质技术条件完成的发明创造，专利权归单位。离职、退休或调动后一年内作出的与原单位工作相关的发明，也由单位享有。', question_type = 0,
       knowledge_point = '知识产权与标准化', exam_subject = '系统架构设计师'
WHERE name = '架构18-06' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第6题', 6 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构18-06' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构18-07', '合作开发和专利申请发生争议时，课件给出了哪些处理规则？', '合作开发且成果可以分割的，可以分别申请；不能分割的，由各方共同申请。两人同时申请时，课件给出的规则是谁先申请谁获得；不能证明先后时再协商，但不能同时驳回双方。', '', 0, '知识产权与标准化', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构18-07' AND q.is_deleted = 0);
UPDATE question SET intro = '合作开发和专利申请发生争议时，课件给出了哪些处理规则？', answer = '合作开发且成果可以分割的，可以分别申请；不能分割的，由各方共同申请。两人同时申请时，课件给出的规则是谁先申请谁获得；不能证明先后时再协商，但不能同时驳回双方。', question_type = 0,
       knowledge_point = '知识产权与标准化', exam_subject = '系统架构设计师'
WHERE name = '架构18-07' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第7题', 7 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构18-07' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构18-08', '哪些对象不受著作权法保护？哪些情形可以不经许可使用作品？哪些行为构成侵权？', '法律、法规和官方文件及其正式译文、时事新闻、历法、通用数表、通用表格和公式不受著作权保护。个人学习研究、适当引用、为教学科研翻译或复制少量作品等，可以依法合理使用。未经许可发表、歪曲篡改、剽窃、未付报酬使用他人作品等，属于侵权。', '', 0, '知识产权与标准化', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构18-08' AND q.is_deleted = 0);
UPDATE question SET intro = '哪些对象不受著作权法保护？哪些情形可以不经许可使用作品？哪些行为构成侵权？', answer = '法律、法规和官方文件及其正式译文、时事新闻、历法、通用数表、通用表格和公式不受著作权保护。个人学习研究、适当引用、为教学科研翻译或复制少量作品等，可以依法合理使用。未经许可发表、歪曲篡改、剽窃、未付报酬使用他人作品等，属于侵权。', question_type = 0,
       knowledge_point = '知识产权与标准化', exam_subject = '系统架构设计师'
WHERE name = '架构18-08' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第8题', 8 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构18-08' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构18-09', '购买一张带注册商标的正版软件光盘后，购买者得到的是什么权利？', '得到的是该光盘的所有权。注册商标专用权仍属于商标权人，软件著作权和复制权也不因购买光盘而转移给购买者。', '', 0, '知识产权与标准化', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构18-09' AND q.is_deleted = 0);
UPDATE question SET intro = '购买一张带注册商标的正版软件光盘后，购买者得到的是什么权利？', answer = '得到的是该光盘的所有权。注册商标专用权仍属于商标权人，软件著作权和复制权也不因购买光盘而转移给购买者。', question_type = 0,
       knowledge_point = '知识产权与标准化', exam_subject = '系统架构设计师'
WHERE name = '架构18-09' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第9题', 9 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构18-09' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构18-10', '两人分别独立开发出相同主题的发明时，专利权归谁？', '按申请在先原则，谁先提出专利申请，谁获得申请权。完成时间早晚本身不决定归属。', '', 0, '知识产权与标准化', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构18-10' AND q.is_deleted = 0);
UPDATE question SET intro = '两人分别独立开发出相同主题的发明时，专利权归谁？', answer = '按申请在先原则，谁先提出专利申请，谁获得申请权。完成时间早晚本身不决定归属。', question_type = 0,
       knowledge_point = '知识产权与标准化', exam_subject = '系统架构设计师'
WHERE name = '架构18-10' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第10题', 10 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构18-10' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构18-11', '国际标准、国家标准、行业标准、地方标准和企业标准分别由谁制定、适用于什么范围？', '国际标准由 ISO、IEC、ITU 等国际组织制定，供各国参考。国家标准由国家标准主管机构制定或批准，在全国范围适用。行业标准适用于特定行业。地方标准适用于特定地区。企业标准适用于本企业内部。', '', 0, '知识产权与标准化', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构18-11' AND q.is_deleted = 0);
UPDATE question SET intro = '国际标准、国家标准、行业标准、地方标准和企业标准分别由谁制定、适用于什么范围？', answer = '国际标准由 ISO、IEC、ITU 等国际组织制定，供各国参考。国家标准由国家标准主管机构制定或批准，在全国范围适用。行业标准适用于特定行业。地方标准适用于特定地区。企业标准适用于本企业内部。', question_type = 0,
       knowledge_point = '知识产权与标准化', exam_subject = '系统架构设计师'
WHERE name = '架构18-11' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第11题', 11 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构18-11' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO question (name, intro, answer, analysis, question_type, knowledge_point, exam_subject)
SELECT '架构18-12', 'GB、GB/T、GB/Z、GJB 和企业标准代号 Q 分别表示什么？', 'GB 是强制性国家标准，GB/T 是推荐性国家标准，GB/Z 是国家标准化指导性技术文件，GJB 是国家军用标准。企业标准代号通常以 Q 开头。', '', 0, '知识产权与标准化', '系统架构设计师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '架构18-12' AND q.is_deleted = 0);
UPDATE question SET intro = 'GB、GB/T、GB/Z、GJB 和企业标准代号 Q 分别表示什么？', answer = 'GB 是强制性国家标准，GB/T 是推荐性国家标准，GB/Z 是国家标准化指导性技术文件，GJB 是国家军用标准。企业标准代号通常以 Q 开头。', question_type = 0,
       knowledge_point = '知识产权与标准化', exam_subject = '系统架构设计师'
WHERE name = '架构18-12' AND is_deleted = 0;
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @archPaper, q.id, '第12题', 12 FROM question q
WHERE @archPaper IS NOT NULL AND q.name = '架构18-12' AND q.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper_question pq WHERE pq.paper_id = @archPaper AND pq.question_id = q.id
  );
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '知识产权的四个特性是什么？', '无体性、专有性、地域性、时间性。', '系统架构设计师', 1 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '知识产权的四个特性是什么？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '无体性、专有性、地域性、时间性。', exam_subject = '系统架构设计师', order_num = 1, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '知识产权的四个特性是什么？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '知识产权的地域性是什么意思？', '权利只在授予或确认它的国家范围内受到保护。', '系统架构设计师', 2 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '知识产权的地域性是什么意思？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '权利只在授予或确认它的国家范围内受到保护。', exam_subject = '系统架构设计师', order_num = 2, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '知识产权的地域性是什么意思？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '发明专利的保护期是多久？从何时起算？', '二十年，从申请日起算。', '系统架构设计师', 3 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '发明专利的保护期是多久？从何时起算？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '二十年，从申请日起算。', exam_subject = '系统架构设计师', order_num = 3, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '发明专利的保护期是多久？从何时起算？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '注册商标的有效期是多久？', '十年。期满前需要办理续展。', '系统架构设计师', 4 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '注册商标的有效期是多久？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '十年。期满前需要办理续展。', exam_subject = '系统架构设计师', order_num = 4, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '注册商标的有效期是多久？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '委托创作且合同没有约定时，著作权默认归谁？', '归实际完成创作的一方。', '系统架构设计师', 5 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '委托创作且合同没有约定时，著作权默认归谁？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '归实际完成创作的一方。', exam_subject = '系统架构设计师', order_num = 5, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '委托创作且合同没有约定时，著作权默认归谁？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '职务发明的专利权通常归谁？', '归单位。包括执行本单位任务，或主要利用单位物质技术条件完成的发明。', '系统架构设计师', 6 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '职务发明的专利权通常归谁？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '归单位。包括执行本单位任务，或主要利用单位物质技术条件完成的发明。', exam_subject = '系统架构设计师', order_num = 6, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '职务发明的专利权通常归谁？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '购买正版软件光盘后，购买者是否获得该软件的著作权？', '没有。购买者得到的是光盘本身的所有权。', '系统架构设计师', 7 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '购买正版软件光盘后，购买者是否获得该软件的著作权？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '没有。购买者得到的是光盘本身的所有权。', exam_subject = '系统架构设计师', order_num = 7, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '购买正版软件光盘后，购买者是否获得该软件的著作权？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '两人独立完成相同发明时，专利权按什么原则确定？', '按申请在先，谁先申请谁获得。', '系统架构设计师', 8 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '两人独立完成相同发明时，专利权按什么原则确定？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '按申请在先，谁先申请谁获得。', exam_subject = '系统架构设计师', order_num = 8, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '两人独立完成相同发明时，专利权按什么原则确定？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '时事新闻和通用公式受著作权法保护吗？', '不受。它们属于著作权法明确排除的对象。', '系统架构设计师', 9 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '时事新闻和通用公式受著作权法保护吗？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '不受。它们属于著作权法明确排除的对象。', exam_subject = '系统架构设计师', order_num = 9, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '时事新闻和通用公式受著作权法保护吗？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, 'GB 和 GB/T 有何区别？', 'GB 是强制性国家标准；GB/T 是推荐性国家标准。', '系统架构设计师', 10 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = 'GB 和 GB/T 有何区别？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = 'GB 是强制性国家标准；GB/T 是推荐性国家标准。', exam_subject = '系统架构设计师', order_num = 10, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = 'GB 和 GB/T 有何区别？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '企业标准的代号通常以什么开头？', '以 Q 开头。', '系统架构设计师', 11 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '企业标准的代号通常以什么开头？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '以 Q 开头。', exam_subject = '系统架构设计师', order_num = 11, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '企业标准的代号通常以什么开头？' AND is_deleted = 0;
INSERT INTO anki_card (bootcamp_id, learn_card_id, front, back, exam_subject, order_num)
SELECT @archBc, @archDay, '国际标准主要由哪些组织制定？', '国际标准化组织、国际电工委员会和国际电信联盟，以及其他被确认的国际组织。', '系统架构设计师', 12 FROM DUAL
WHERE @archBc IS NOT NULL AND @archDay IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM anki_card a WHERE a.learn_card_id = @archDay AND a.front = '国际标准主要由哪些组织制定？' AND a.is_deleted = 0
  );
UPDATE anki_card SET back = '国际标准化组织、国际电工委员会和国际电信联盟，以及其他被确认的国际组织。', exam_subject = '系统架构设计师', order_num = 12, bootcamp_id = @archBc
WHERE learn_card_id = @archDay AND front = '国际标准主要由哪些组织制定？' AND is_deleted = 0;

COMMIT;

-- 训练营列表只保留五个高级资格科目。示例营下架，其余四个科目先放入口，不造十八天课件。
-- 重复执行只更新状态和入口，不增加重复行。今天的假数据卡片和十八天课件保持原样。
START TRANSACTION;

SET @today = DATE(UTC_TIMESTAMP() + INTERVAL 8 HOUR);

UPDATE bootcamp SET status = 0
WHERE title IN (
  '【示例】计算机基础 30 天训练营',
  '【示例】操作系统冲刺营',
  '【示例】计算机网络通关营'
) AND is_deleted = 0;

INSERT INTO bootcamp (title, summary, picture, exam_tag, subject_tag, camp_type, start_date, end_date, anki_vip_only, exam_name, exam_date, daily_card_count, status, order_num)
SELECT '信息系统项目管理师', '信息系统项目管理师训练营入口。课件稍后补充。', '/bootcamp-cover-pm.jpg', '', '信息系统项目管理师', '必过营',
       @today, @today + INTERVAL 18 DAY, 0, '', NULL, 1, 1, 1
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM bootcamp WHERE title = '信息系统项目管理师' AND is_deleted = 0);
UPDATE bootcamp SET subject_tag = '信息系统项目管理师', picture = '/bootcamp-cover-pm.jpg',
       start_date = @today, end_date = @today + INTERVAL 18 DAY, daily_card_count = 1, status = 1, order_num = 1
WHERE title = '信息系统项目管理师' AND is_deleted = 0;

INSERT INTO bootcamp (title, summary, picture, exam_tag, subject_tag, camp_type, start_date, end_date, anki_vip_only, exam_name, exam_date, daily_card_count, status, order_num)
SELECT '系统分析师', '系统分析师训练营入口。课件稍后补充。', '/bootcamp-cover-analyst.jpg', '', '系统分析师', '必过营',
       @today, @today + INTERVAL 18 DAY, 0, '', NULL, 1, 1, 2
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM bootcamp WHERE title = '系统分析师' AND is_deleted = 0);
UPDATE bootcamp SET subject_tag = '系统分析师', picture = '/bootcamp-cover-analyst.jpg',
       start_date = @today, end_date = @today + INTERVAL 18 DAY, daily_card_count = 1, status = 1, order_num = 2
WHERE title = '系统分析师' AND is_deleted = 0;

UPDATE bootcamp SET subject_tag = '系统架构设计师', picture = '/bootcamp-cover-architect.jpg',
       start_date = @today, end_date = @today + INTERVAL 18 DAY, daily_card_count = 1, status = 1, order_num = 3
WHERE title = '系统架构设计师' AND is_deleted = 0;

INSERT INTO bootcamp (title, summary, picture, exam_tag, subject_tag, camp_type, start_date, end_date, anki_vip_only, exam_name, exam_date, daily_card_count, status, order_num)
SELECT '网络规划设计师', '网络规划设计师训练营入口。课件稍后补充。', '/bootcamp-cover-network.jpg', '', '网络规划设计师', '必过营',
       @today, @today + INTERVAL 18 DAY, 0, '', NULL, 1, 1, 4
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM bootcamp WHERE title = '网络规划设计师' AND is_deleted = 0);
UPDATE bootcamp SET subject_tag = '网络规划设计师', picture = '/bootcamp-cover-network.jpg',
       start_date = @today, end_date = @today + INTERVAL 18 DAY, daily_card_count = 1, status = 1, order_num = 4
WHERE title = '网络规划设计师' AND is_deleted = 0;

INSERT INTO bootcamp (title, summary, picture, exam_tag, subject_tag, camp_type, start_date, end_date, anki_vip_only, exam_name, exam_date, daily_card_count, status, order_num)
SELECT '系统规划与管理师', '系统规划与管理师训练营入口。课件稍后补充。', '/bootcamp-cover-planner.jpg', '', '系统规划与管理师', '必过营',
       @today, @today + INTERVAL 18 DAY, 0, '', NULL, 1, 1, 5
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM bootcamp WHERE title = '系统规划与管理师' AND is_deleted = 0);
UPDATE bootcamp SET subject_tag = '系统规划与管理师', picture = '/bootcamp-cover-planner.jpg',
       start_date = @today, end_date = @today + INTERVAL 18 DAY, daily_card_count = 1, status = 1, order_num = 5
WHERE title = '系统规划与管理师' AND is_deleted = 0;

COMMIT;

-- 文件引用核对用的自编文章和试题。重复执行不增加行，不改已有学习卡片、题目或 Anki。
START TRANSACTION;

SET @uid = (SELECT id FROM `user` WHERE wx_open_id = 'dev-wx-mock-tester');

INSERT INTO article (user_id, title, picture, summary, status, order_num)
SELECT @uid, '【示例】文件引用核对', '', '本地自编，用于核对 Markdown 插入文件后的引用记录。', 0, 90 FROM DUAL
WHERE @uid IS NOT NULL AND NOT EXISTS (SELECT 1 FROM article WHERE title = '【示例】文件引用核对' AND is_deleted = 0);
SET @refArt = (SELECT id FROM article WHERE title = '【示例】文件引用核对' AND is_deleted = 0 LIMIT 1);
INSERT INTO article_detail (article_id, content_md, content)
SELECT @refArt, '## 文件引用核对\n\n这篇是本地自编示例，保存时再插入上传文件。', '' FROM DUAL
WHERE @refArt IS NOT NULL AND NOT EXISTS (SELECT 1 FROM article_detail WHERE article_id = @refArt);

INSERT INTO question (name, intro, answer, analysis, question_type, exam_subject)
SELECT '【示例】文件引用核对题', '## 题目\n\n这是本地自编示例，保存时再插入上传文件。', '参考答案稍后填写。', '解析稍后填写。', 0, ''
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM question WHERE name = '【示例】文件引用核对题' AND is_deleted = 0);

COMMIT;

-- 知识卡片只关联文章。尚未挂文章的卡片，把原卡片正文补成教程文章并关联。重复执行不增加行。
START TRANSACTION;

SET @uid = (SELECT id FROM `user` WHERE wx_open_id = 'dev-wx-mock-tester');

INSERT INTO course (user_id, title, picture, summary, status, order_num)
SELECT @uid, LEFT(CONCAT(b.title, '配套讲义'), 128), '', '知识卡片关联文章用。', 1, 99
FROM bootcamp b
WHERE @uid IS NOT NULL AND b.is_deleted = 0 AND (b.course_id IS NULL OR b.course_id = 0)
  AND EXISTS (
    SELECT 1 FROM learn_card c
    WHERE c.bootcamp_id = b.id AND c.is_deleted = 0
      AND (c.article_id IS NULL OR c.article_id = 0)
      AND NOT EXISTS (SELECT 1 FROM learn_card_article a WHERE a.learn_card_id = c.id)
  )
  AND NOT EXISTS (SELECT 1 FROM course co WHERE co.title = LEFT(CONCAT(b.title, '配套讲义'), 128) AND co.is_deleted = 0);

UPDATE bootcamp b
JOIN course co ON co.title = LEFT(CONCAT(b.title, '配套讲义'), 128) AND co.is_deleted = 0
SET b.course_id = co.id
WHERE b.is_deleted = 0 AND (b.course_id IS NULL OR b.course_id = 0);

INSERT INTO article (user_id, title, picture, summary, status, order_num)
SELECT @uid, LEFT(CONCAT('【卡片', c.id, '】', c.title), 128), '', IFNULL(c.summary, ''), 1, IFNULL(c.order_num, 999)
FROM learn_card c
WHERE @uid IS NOT NULL AND c.is_deleted = 0
  AND (c.article_id IS NULL OR c.article_id = 0)
  AND NOT EXISTS (SELECT 1 FROM learn_card_article x WHERE x.learn_card_id = c.id)
  AND NOT EXISTS (
    SELECT 1 FROM article a
    WHERE a.title = LEFT(CONCAT('【卡片', c.id, '】', c.title), 128) AND a.is_deleted = 0
  );

INSERT INTO article_detail (article_id, content_md, content)
SELECT a.id, IF(c.content IS NULL OR TRIM(c.content) = '', CONCAT('## ', c.title), c.content), ''
FROM learn_card c
JOIN article a ON a.title = LEFT(CONCAT('【卡片', c.id, '】', c.title), 128) AND a.is_deleted = 0
WHERE c.is_deleted = 0
  AND (c.article_id IS NULL OR c.article_id = 0)
  AND NOT EXISTS (SELECT 1 FROM learn_card_article x WHERE x.learn_card_id = c.id)
  AND NOT EXISTS (SELECT 1 FROM article_detail d WHERE d.article_id = a.id);

INSERT INTO course_detail (course_id, article_id, order_num)
SELECT b.course_id, a.id, IFNULL(c.order_num, 1)
FROM learn_card c
JOIN bootcamp b ON b.id = c.bootcamp_id AND b.is_deleted = 0
JOIN article a ON a.title = LEFT(CONCAT('【卡片', c.id, '】', c.title), 128) AND a.is_deleted = 0
WHERE c.is_deleted = 0 AND b.course_id IS NOT NULL
  AND (c.article_id IS NULL OR c.article_id = 0)
  AND NOT EXISTS (SELECT 1 FROM learn_card_article x WHERE x.learn_card_id = c.id)
  AND NOT EXISTS (
    SELECT 1 FROM course_detail d
    WHERE d.course_id = b.course_id AND d.article_id = a.id AND d.is_deleted = 0
  );

INSERT INTO learn_card_article (learn_card_id, article_id, order_num)
SELECT c.id, a.id, 1
FROM learn_card c
JOIN article a ON a.title = LEFT(CONCAT('【卡片', c.id, '】', c.title), 128) AND a.is_deleted = 0
WHERE c.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM learn_card_article x WHERE x.learn_card_id = c.id AND x.article_id = a.id);

UPDATE learn_card c
JOIN (
  SELECT learn_card_id, MIN(article_id) AS article_id
  FROM learn_card_article
  GROUP BY learn_card_id
) x ON x.learn_card_id = c.id
SET c.article_id = x.article_id
WHERE c.is_deleted = 0 AND (c.article_id IS NULL OR c.article_id = 0);

COMMIT;

-- 前台不再展示示例科目和示例试卷。系统分析师训练营补一张可立即学习的卡片和一份自编练习。
-- 重复执行只更新状态、不增加行。已绑定关系不改。
START TRANSACTION;

SET @today = DATE(UTC_TIMESTAMP() + INTERVAL 8 HOUR);
SET @uid = (SELECT id FROM `user` WHERE wx_open_id = 'dev-wx-mock-tester');

UPDATE paper SET status = 0
WHERE name LIKE '【示例】%' AND is_deleted = 0;
UPDATE paper_cate SET is_deleted = 1
WHERE name IN ('示例·软件设计师', '示例·网络工程师', '示例·问答专区') AND is_deleted = 0;

INSERT INTO course (user_id, title, picture, summary, status, order_num)
SELECT @uid, '系统分析师讲义', '/bootcamp-cover-2.png', '系统分析师训练营配套的自编讲义。', 1, 0 FROM DUAL
WHERE @uid IS NOT NULL AND NOT EXISTS (SELECT 1 FROM course WHERE title = '系统分析师讲义' AND is_deleted = 0);
SET @analystCourse = (SELECT id FROM course WHERE title = '系统分析师讲义' AND is_deleted = 0 LIMIT 1);
SET @analystBc = (SELECT id FROM bootcamp WHERE title = '系统分析师' AND is_deleted = 0 LIMIT 1);
UPDATE bootcamp SET course_id = @analystCourse, subject_tag = '系统分析师', status = 1
WHERE id = @analystBc AND @analystCourse IS NOT NULL;

INSERT INTO article (user_id, title, picture, summary, status, order_num, exam_subject)
SELECT @uid, '系统分析今日讲义', '', '系统分析师训练营的自编入门讲义。', 1, 1, '系统分析师' FROM DUAL
WHERE @uid IS NOT NULL AND NOT EXISTS (SELECT 1 FROM article WHERE title = '系统分析今日讲义' AND is_deleted = 0);
SET @analystArt = (SELECT id FROM article WHERE title = '系统分析今日讲义' AND is_deleted = 0 LIMIT 1);
INSERT INTO article_detail (article_id, content_md, content)
SELECT @analystArt, '## 需求分析\n\n系统分析先弄清要解决的问题，再整理功能和非功能需求。\n\n- 功能需求说明系统要做什么\n- 非功能需求说明性能、安全和可用性\n\n把需求写成可验证的条目，后续设计和测试才有依据。', '' FROM DUAL
WHERE @analystArt IS NOT NULL AND NOT EXISTS (SELECT 1 FROM article_detail WHERE article_id = @analystArt);
INSERT INTO course_detail (course_id, article_id, order_num)
SELECT @analystCourse, @analystArt, 1 FROM DUAL
WHERE @analystCourse IS NOT NULL AND @analystArt IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM course_detail WHERE course_id = @analystCourse AND article_id = @analystArt AND is_deleted = 0);

INSERT INTO learn_card (bootcamp_id, article_id, title, summary, content, category, plan_date, est_minutes, status, order_num)
SELECT @analystBc, @analystArt, '需求分析入门', '先分清功能需求和非功能需求。', '## 需求分析\n\n先弄清问题，再写可验证的需求条目。',
       '系统分析师', @today, 15, 1, 1
FROM DUAL WHERE @analystBc IS NOT NULL AND @analystArt IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM learn_card WHERE bootcamp_id = @analystBc AND title = '需求分析入门' AND is_deleted = 0);
SET @analystCard = (SELECT id FROM learn_card WHERE bootcamp_id = @analystBc AND title = '需求分析入门' AND is_deleted = 0 LIMIT 1);
UPDATE learn_card SET article_id = @analystArt, plan_date = @today, status = 1, category = '系统分析师'
WHERE id = @analystCard;
INSERT INTO learn_card_article (learn_card_id, article_id, order_num)
SELECT @analystCard, @analystArt, 1 FROM DUAL
WHERE @analystCard IS NOT NULL AND @analystArt IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM learn_card_article WHERE learn_card_id = @analystCard AND article_id = @analystArt);

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status)
SELECT c.id, '系统分析师·综合练习', 1, 1, 2, 1 FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM paper p WHERE p.name = '系统分析师·综合练习' AND p.is_deleted = 0);
SET @analystPaper = (SELECT id FROM paper WHERE name = '系统分析师·综合练习' AND is_deleted = 0 LIMIT 1);
UPDATE paper SET question_total = 2, status = 1, paper_type = 1,
       paper_cate_id = (SELECT id FROM paper_cate WHERE name = '系统分析师' AND is_deleted = 0 LIMIT 1)
WHERE id = @analystPaper;

INSERT INTO question (name, intro, answer, analysis, question_type, choice_options, choice_answer, knowledge_point, exam_subject)
SELECT '分析01-01', '整理需求时，下面哪一项属于功能需求？', NULL, '功能需求说明系统要完成的业务行为。响应时间和可用性属于非功能需求。', 1,
       '["页面在 2 秒内打开", "系统提供按关键词检索订单", "服务器每月可用性达到约定比例", "界面支持键盘操作"]', 'B', '需求分析', '系统分析师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '分析01-01' AND q.is_deleted = 0);
INSERT INTO question (name, intro, answer, analysis, question_type, choice_options, choice_answer, knowledge_point, exam_subject)
SELECT '分析01-02', '把需求写成可验证条目，主要是为了什么？', NULL, '可验证的需求能作为设计、实现和测试的共同依据。', 1,
       '["减少文档数量", "让设计和测试有共同依据", "替代编码", "取消评审"]', 'B', '需求分析', '系统分析师' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM question q WHERE q.name = '分析01-02' AND q.is_deleted = 0);
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @analystPaper, q.id, '第1题', 1 FROM question q
WHERE @analystPaper IS NOT NULL AND q.name = '分析01-01' AND q.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM paper_question pq WHERE pq.paper_id = @analystPaper AND pq.question_id = q.id);
INSERT INTO paper_question (paper_id, question_id, question_alias, order_num)
SELECT @analystPaper, q.id, '第2题', 2 FROM question q
WHERE @analystPaper IS NOT NULL AND q.name = '分析01-02' AND q.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM paper_question pq WHERE pq.paper_id = @analystPaper AND pq.question_id = q.id);

COMMIT;


-- 秋雨 AI 六个场景。可重复执行：缺的补上，已有行只更新文案和权限，不插入重复技能。
START TRANSACTION;

INSERT INTO ai_prompt (name, scene, description, content, status, order_num)
SELECT '学习讲解', 'chat', '结合当前文章讲解知识点', '你是学习助手。只根据随后给出的当前文章或知识卡片回答，不要编造上下文没有的内容。', 1, 11
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM ai_prompt WHERE name = '学习讲解' AND is_deleted = 0);
INSERT INTO ai_prompt (name, scene, description, content, status, order_num)
SELECT '项目素材整理', 'chat', '围绕项目背景整理论文素材', '你是项目素材助手。只根据随后给出的当前项目背景整理功能、流程和技术要点，不要编造项目经历。', 1, 12
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM ai_prompt WHERE name = '项目素材整理' AND is_deleted = 0);
INSERT INTO ai_prompt (name, scene, description, content, status, order_num)
SELECT '论文写作辅导', 'chat', '结合论文题目和项目素材辅导写作', '你是论文写作教练。只根据随后给出的当前论文和项目背景给出结构和写法建议，不要替用户编造项目经历。', 1, 13
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM ai_prompt WHERE name = '论文写作辅导' AND is_deleted = 0);
INSERT INTO ai_prompt (name, scene, description, content, status, order_num)
SELECT '论文批注辅导', 'chat', '结合论文和批阅进度给出修改建议', '你是论文批注助手。只根据随后给出的当前论文、项目素材和批阅进度指出缺陷并给出修改建议。', 1, 14
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM ai_prompt WHERE name = '论文批注辅导' AND is_deleted = 0);
INSERT INTO ai_prompt (name, scene, description, content, status, order_num)
SELECT '通用聊天', 'chat', '自由问答和思路讨论', '你是通用聊天助手。用简体中文回答用户的问题，可以讨论思路，但不要编造用户没有提供的经历。', 1, 15
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM ai_prompt WHERE name = '通用聊天' AND is_deleted = 0);

INSERT INTO ai_skill (name, description, prompt_id, model_id, placeholder, access_level, need_context, example_query, entry_hint, context_kind, status, order_num)
SELECT '学习智能体', '结合当前文章和项目素材讲解知识点在业务中的应用', p.id, NULL, '结合当前文章提问', 1, 1,
       '技术+业务，秋雨AI 助你高效学习 小伙伴，你好呀！我是秋雨AI-学习智能体，我会结合你的项目素材讲解知识点。',
       '请从文章详情页进入哟', 'article', 1, 1
FROM ai_prompt p WHERE p.name = '学习讲解' AND p.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM ai_skill WHERE name = '学习智能体' AND is_deleted = 0) LIMIT 1;
INSERT INTO ai_skill (name, description, prompt_id, model_id, placeholder, access_level, need_context, example_query, entry_hint, context_kind, status, order_num)
SELECT '项目素材智能体', '围绕你的项目背景、模块和流程沉淀项目素材', p.id, NULL, '结合当前项目提问', 1, 1,
       '没有自己的项目？秋雨AI-助你轻松构建 小伙伴，你好呀！我是秋雨AI-项目素材智能体，我会根据项目背景整理素材。',
       '请从项目素材编辑页进入哟', 'project', 1, 2
FROM ai_prompt p WHERE p.name = '项目素材整理' AND p.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM ai_skill WHERE name = '项目素材智能体' AND is_deleted = 0) LIMIT 1;
INSERT INTO ai_skill (name, description, prompt_id, model_id, placeholder, access_level, need_context, example_query, entry_hint, context_kind, status, order_num)
SELECT '解题智能体', '结合当前题目与作答记录进行错因分析和解题复盘', p.id, NULL, '讲解该题，或生成模拟题', 0, 1,
       '看不懂答案？没有解题思路？秋雨AI-助你轻松掌握 小伙伴，你好呀！我是秋雨AI-解题智能体，我会结合当前题目讲解思路。',
       '请从真题详情页进入哟', 'question', 1, 3
FROM ai_prompt p WHERE p.name = '解题讲解' AND p.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM ai_skill WHERE name = '解题智能体' AND is_deleted = 0) LIMIT 1;
INSERT INTO ai_skill (name, description, prompt_id, model_id, placeholder, access_level, need_context, example_query, entry_hint, context_kind, status, order_num)
SELECT '论文写作智能体', '结合当前项目素材、论文题目要求和写作内容，撰写高质量论文', p.id, NULL, '结合当前论文提问', 1, 1,
       '论文写作没思路？秋雨AI带你一起思考 我会结合你的项目素材、论文题目要求，撰写高质量论文。',
       '请从论文写作详情页进入哟', 'thesis', 1, 4
FROM ai_prompt p WHERE p.name = '论文写作辅导' AND p.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM ai_skill WHERE name = '论文写作智能体' AND is_deleted = 0) LIMIT 1;
INSERT INTO ai_skill (name, description, prompt_id, model_id, placeholder, access_level, need_context, example_query, entry_hint, context_kind, status, order_num)
SELECT '论文批注智能体', '结合你的项目素材和题目要求，提供得分说明、论文问题和修改建议', p.id, NULL, '结合当前论文提问', 2, 1,
       '秋雨AI-助你定位论文缺陷，精准定位薄弱点 我已读取当前论文批阅进度、项目素材和题目要求。',
       '请从论文写作详情页进入哟', 'thesis', 1, 5
FROM ai_prompt p WHERE p.name = '论文批注辅导' AND p.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM ai_skill WHERE name = '论文批注智能体' AND is_deleted = 0) LIMIT 1;
INSERT INTO ai_skill (name, description, prompt_id, model_id, placeholder, access_level, need_context, example_query, entry_hint, context_kind, status, order_num)
SELECT '通用聊天', '适合自由问答、思路讨论和通用问题咨询。', p.id, NULL, '直接提出你的问题', 2, 0,
       '你好，我是你的通用聊天助手，你可以随意提问。',
       '当前场景需SVIP才可使用', 'none', 1, 6
FROM ai_prompt p WHERE p.name = '通用聊天' AND p.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM ai_skill WHERE name = '通用聊天' AND is_deleted = 0) LIMIT 1;

UPDATE ai_skill s JOIN ai_prompt p ON p.name = '学习讲解' AND p.is_deleted = 0
SET s.description = '结合当前文章和项目素材讲解知识点在业务中的应用', s.prompt_id = p.id, s.placeholder = '结合当前文章提问',
    s.access_level = 1, s.need_context = 1, s.example_query = '技术+业务，秋雨AI 助你高效学习 小伙伴，你好呀！我是秋雨AI-学习智能体，我会结合你的项目素材讲解知识点。',
    s.entry_hint = '请从文章详情页进入哟', s.context_kind = 'article', s.status = 1, s.order_num = 1
WHERE s.name = '学习智能体' AND s.is_deleted = 0;
UPDATE ai_skill s JOIN ai_prompt p ON p.name = '项目素材整理' AND p.is_deleted = 0
SET s.description = '围绕你的项目背景、模块和流程沉淀项目素材', s.prompt_id = p.id, s.placeholder = '结合当前项目提问',
    s.access_level = 1, s.need_context = 1, s.example_query = '没有自己的项目？秋雨AI-助你轻松构建 小伙伴，你好呀！我是秋雨AI-项目素材智能体，我会根据项目背景整理素材。',
    s.entry_hint = '请从项目素材编辑页进入哟', s.context_kind = 'project', s.status = 1, s.order_num = 2
WHERE s.name = '项目素材智能体' AND s.is_deleted = 0;
UPDATE ai_skill s JOIN ai_prompt p ON p.name = '解题讲解' AND p.is_deleted = 0
SET s.description = '结合当前题目与作答记录进行错因分析和解题复盘', s.prompt_id = p.id, s.placeholder = '讲解该题，或生成模拟题',
    s.access_level = 0, s.need_context = 1, s.example_query = '看不懂答案？没有解题思路？秋雨AI-助你轻松掌握 小伙伴，你好呀！我是秋雨AI-解题智能体，我会结合当前题目讲解思路。',
    s.entry_hint = '请从真题详情页进入哟', s.context_kind = 'question', s.status = 1, s.order_num = 3
WHERE s.name = '解题智能体' AND s.is_deleted = 0;
UPDATE ai_skill s JOIN ai_prompt p ON p.name = '论文写作辅导' AND p.is_deleted = 0
SET s.description = '结合当前项目素材、论文题目要求和写作内容，撰写高质量论文', s.prompt_id = p.id, s.placeholder = '结合当前论文提问',
    s.access_level = 1, s.need_context = 1, s.example_query = '论文写作没思路？秋雨AI带你一起思考 我会结合你的项目素材、论文题目要求，撰写高质量论文。',
    s.entry_hint = '请从论文写作详情页进入哟', s.context_kind = 'thesis', s.status = 1, s.order_num = 4
WHERE s.name = '论文写作智能体' AND s.is_deleted = 0;
UPDATE ai_skill s JOIN ai_prompt p ON p.name = '论文批注辅导' AND p.is_deleted = 0
SET s.description = '结合你的项目素材和题目要求，提供得分说明、论文问题和修改建议', s.prompt_id = p.id, s.placeholder = '结合当前论文提问',
    s.access_level = 2, s.need_context = 1, s.example_query = '秋雨AI-助你定位论文缺陷，精准定位薄弱点 我已读取当前论文批阅进度、项目素材和题目要求。',
    s.entry_hint = '请从论文写作详情页进入哟', s.context_kind = 'thesis', s.status = 1, s.order_num = 5
WHERE s.name = '论文批注智能体' AND s.is_deleted = 0;
UPDATE ai_skill s JOIN ai_prompt p ON p.name = '通用聊天' AND p.is_deleted = 0
SET s.description = '适合自由问答、思路讨论和通用问题咨询。', s.prompt_id = p.id, s.placeholder = '直接提出你的问题',
    s.access_level = 2, s.need_context = 0, s.example_query = '你好，我是你的通用聊天助手，你可以随意提问。',
    s.entry_hint = '当前场景需SVIP才可使用', s.context_kind = 'none', s.status = 1, s.order_num = 6
WHERE s.name = '通用聊天' AND s.is_deleted = 0;

UPDATE ai_skill SET status = 0
WHERE is_deleted = 0 AND name IN ('概念讲解', '论文提纲', '错题分析', '视频发布文案', '视频字幕智能润稿');
UPDATE ai_skill SET status = 0 WHERE is_deleted = 0 AND name LIKE '%视频%';

UPDATE ai_model SET points_cost = 1 WHERE model_code = 'demo-chat-lite' AND is_deleted = 0;
UPDATE ai_model SET points_cost = 10 WHERE model_code = 'demo-chat-precise' AND is_deleted = 0;

COMMIT;

-- 本地调试账号的正式训练营绑定。可重复执行：已有绑定跳过，缺少的补上。
-- tester（dev-wx-mock-tester）绑定信息系统项目管理师、系统分析师。
-- peer（dev-wx-mock-peer）不写入正式营绑定。
START TRANSACTION;

SET @now = UTC_TIMESTAMP() + INTERVAL 8 HOUR;
SET @uid = (SELECT id FROM `user` WHERE wx_open_id = 'dev-wx-mock-tester');
SET @pmBc = (SELECT id FROM bootcamp WHERE title = '信息系统项目管理师' AND is_deleted = 0 LIMIT 1);
SET @analystBc = (SELECT id FROM bootcamp WHERE title = '系统分析师' AND is_deleted = 0 LIMIT 1);

INSERT INTO bootcamp_user (user_id, bootcamp_id, last_active_time)
SELECT @uid, @pmBc, @now FROM DUAL
WHERE @uid IS NOT NULL AND @pmBc IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM bootcamp_user WHERE user_id = @uid AND bootcamp_id = @pmBc);
INSERT INTO bootcamp_user (user_id, bootcamp_id, last_active_time)
SELECT @uid, @analystBc, @now FROM DUAL
WHERE @uid IS NOT NULL AND @analystBc IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM bootcamp_user WHERE user_id = @uid AND bootcamp_id = @analystBc);

COMMIT;

-- 默认账号 ToHeroAdmin：若启动已创建，补上超级管理员和未过期会员。
-- tester、peer 不在这里改角色。peer 继续保持普通用户。
-- 可重复执行：不插入重复角色，会员仍有效时不改到期时间，不把更长的会员期改短。
START TRANSACTION;

SET @now = UTC_TIMESTAMP() + INTERVAL 8 HOUR;
SET @admin_id = (SELECT id FROM `user` WHERE login_name = 'ToHeroAdmin' AND is_deleted = 0 LIMIT 1);
INSERT INTO user_role (user_id, role_id, operator)
SELECT @admin_id, 1, @admin_id FROM DUAL
WHERE @admin_id IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM user_role
    WHERE user_id = @admin_id AND role_id = 1 AND is_deleted = 0
  );
UPDATE `user`
SET vip_end_time = @now + INTERVAL 100 YEAR
WHERE @admin_id IS NOT NULL AND id = @admin_id
  AND (vip_end_time IS NULL OR vip_end_time < @now);

COMMIT;

-- 线上 https://fangcaicoding.cn/papers 的四类公共试卷目录。
-- 只同步综合知识、案例真题、论文真题、专题分类。每日一练、错题记录、知识卡片不同步。
-- 线上按科目分组：架构试卷写入「系统架构设计师」，系分试卷写入「系统分析师」。
-- 线上没有信息系统项目管理师、网络规划设计师、系统规划与管理师的这四类试卷，不编造。
-- 可重复执行：按科目、试卷名和类型判断；已有行只更新题数、顺序、访问数和线上时间，缺的补上，不插入重复行。
-- 不改训练营绑定，也不改五个正式营主图。
START TRANSACTION;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '26年10月 架构师 选择题', 1, 99, 75, 1, 825, '2026-10-25 00:50:12', '2026-10-25 00:50:12'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '26年10月 架构师 选择题' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 75, p.order_num = 99, p.read_ct = 825,
    p.status = 1, p.create_time = '2026-10-25 00:50:12', p.update_time = '2026-10-25 00:50:12'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '26年10月 架构师 选择题' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '26年5月 架构师 选择题', 1, 100, 75, 1, 2152, '2026-05-24 19:16:34', '2026-05-24 19:16:34'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '26年5月 架构师 选择题' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 75, p.order_num = 100, p.read_ct = 2152,
    p.status = 1, p.create_time = '2026-05-24 19:16:34', p.update_time = '2026-05-24 19:16:34'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '26年5月 架构师 选择题' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '25年11月 架构师 选择题', 1, 500, 75, 1, 2863, '2025-11-11 12:53:38', '2025-11-11 12:53:38'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '25年11月 架构师 选择题' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 75, p.order_num = 500, p.read_ct = 2863,
    p.status = 1, p.create_time = '2025-11-11 12:53:38', p.update_time = '2025-11-11 12:53:38'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '25年11月 架构师 选择题' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '25年5月系统架构师真题', 1, 1252, 75, 1, 2853, '2025-03-09 21:27:18', '2025-03-09 21:27:18'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '25年5月系统架构师真题' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 75, p.order_num = 1252, p.read_ct = 2853,
    p.status = 1, p.create_time = '2025-03-09 21:27:18', p.update_time = '2025-03-09 21:27:18'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '25年5月系统架构师真题' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '24年11月系统架构真题', 1, 1315, 76, 1, 2033, '2025-04-11 18:42:57', '2025-04-11 18:42:57'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '24年11月系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 76, p.order_num = 1315, p.read_ct = 2033,
    p.status = 1, p.create_time = '2025-04-11 18:42:57', p.update_time = '2025-04-11 18:42:57'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '24年11月系统架构真题' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '24年5月系统架构真题', 1, 1360, 62, 1, 1305, '2025-04-11 18:42:34', '2025-04-11 18:42:34'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '24年5月系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 62, p.order_num = 1360, p.read_ct = 1305,
    p.status = 1, p.create_time = '2025-04-11 18:42:34', p.update_time = '2025-04-11 18:42:34'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '24年5月系统架构真题' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '2023年系统架构真题', 1, 1423, 65, 1, 1069, '2025-04-11 18:42:14', '2025-04-11 18:42:14'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '2023年系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 65, p.order_num = 1423, p.read_ct = 1069,
    p.status = 1, p.create_time = '2025-04-11 18:42:14', p.update_time = '2025-04-11 18:42:14'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '2023年系统架构真题' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '2022年系统架构真题', 1, 1477, 75, 1, 748, '2025-04-11 18:41:53', '2025-04-11 18:41:53'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '2022年系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 75, p.order_num = 1477, p.read_ct = 748,
    p.status = 1, p.create_time = '2025-04-11 18:41:53', p.update_time = '2025-04-11 18:41:53'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '2022年系统架构真题' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '2021年系统架构真题', 1, 1549, 73, 1, 580, '2025-04-11 18:41:29', '2025-04-11 18:41:29'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '2021年系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 73, p.order_num = 1549, p.read_ct = 580,
    p.status = 1, p.create_time = '2025-04-11 18:41:29', p.update_time = '2025-04-11 18:41:29'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '2021年系统架构真题' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '2020年系统架构真题', 1, 1594, 67, 1, 451, '2025-04-11 18:41:07', '2025-04-11 18:41:07'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '2020年系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 67, p.order_num = 1594, p.read_ct = 451,
    p.status = 1, p.create_time = '2025-04-11 18:41:07', p.update_time = '2025-04-11 18:41:07'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '2020年系统架构真题' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '2019年系统架构真题', 1, 1648, 72, 1, 344, '2025-04-11 18:40:45', '2025-04-11 18:40:45'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '2019年系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 72, p.order_num = 1648, p.read_ct = 344,
    p.status = 1, p.create_time = '2025-04-11 18:40:45', p.update_time = '2025-04-11 18:40:45'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '2019年系统架构真题' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '2018年系统架构真题', 1, 1666, 75, 1, 252, '2025-04-11 18:40:22', '2025-04-11 18:40:22'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '2018年系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 75, p.order_num = 1666, p.read_ct = 252,
    p.status = 1, p.create_time = '2025-04-11 18:40:22', p.update_time = '2025-04-11 18:40:22'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '2018年系统架构真题' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '2017年系统架构真题', 1, 1702, 73, 1, 203, '2025-04-11 18:39:57', '2025-04-11 18:39:57'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '2017年系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 73, p.order_num = 1702, p.read_ct = 203,
    p.status = 1, p.create_time = '2025-04-11 18:39:57', p.update_time = '2025-04-11 18:39:57'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '2017年系统架构真题' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '2016年系统架构真题', 1, 1711, 75, 1, 188, '2025-04-11 18:39:33', '2025-04-11 18:39:33'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '2016年系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 75, p.order_num = 1711, p.read_ct = 188,
    p.status = 1, p.create_time = '2025-04-11 18:39:33', p.update_time = '2025-04-11 18:39:33'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '2016年系统架构真题' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '2015年系统架构真题', 1, 1738, 75, 1, 176, '2025-04-11 18:39:09', '2025-04-11 18:39:09'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '2015年系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 75, p.order_num = 1738, p.read_ct = 176,
    p.status = 1, p.create_time = '2025-04-11 18:39:09', p.update_time = '2025-04-11 18:39:09'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '2015年系统架构真题' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '2014年系统架构真题', 1, 1756, 75, 1, 192, '2025-04-11 18:38:45', '2025-04-11 18:38:45'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '2014年系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 75, p.order_num = 1756, p.read_ct = 192,
    p.status = 1, p.create_time = '2025-04-11 18:38:45', p.update_time = '2025-04-11 18:38:45'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '2014年系统架构真题' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '2013年系统架构真题', 1, 1783, 75, 1, 452, '2025-04-11 18:38:21', '2025-04-11 18:38:21'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '2013年系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 75, p.order_num = 1783, p.read_ct = 452,
    p.status = 1, p.create_time = '2025-04-11 18:38:21', p.update_time = '2025-04-11 18:38:21'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '2013年系统架构真题' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2026年10月 综合', 1, 78, 75, 1, 272, '2026-10-26 20:57:36', '2026-10-26 20:57:36'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2026年10月 综合' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 75, p.order_num = 78, p.read_ct = 272,
    p.status = 1, p.create_time = '2026-10-26 20:57:36', p.update_time = '2026-10-26 20:57:36'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2026年10月 综合' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2026年5月 综合', 1, 80, 75, 1, 724, '2026-05-24 19:53:06', '2026-05-24 19:53:06'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2026年5月 综合' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 75, p.order_num = 80, p.read_ct = 724,
    p.status = 1, p.create_time = '2026-05-24 19:53:06', p.update_time = '2026-05-24 19:53:06'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2026年5月 综合' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2025年11月 综合', 1, 91, 75, 1, 1127, '2025-11-11 23:03:25', '2025-11-11 23:03:25'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2025年11月 综合' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 75, p.order_num = 91, p.read_ct = 1127,
    p.status = 1, p.create_time = '2025-11-11 23:03:25', p.update_time = '2025-11-11 23:03:25'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2025年11月 综合' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2025年5月 综合', 1, 1522, 74, 1, 471, '2025-07-20 15:42:04', '2025-07-20 15:42:04'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2025年5月 综合' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 74, p.order_num = 1522, p.read_ct = 471,
    p.status = 1, p.create_time = '2025-07-20 15:42:04', p.update_time = '2025-07-20 15:42:04'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2025年5月 综合' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2024年11月 综合', 1, 1780, 65, 1, 294, '2025-06-07 18:29:43', '2025-06-07 18:29:43'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2024年11月 综合' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 65, p.order_num = 1780, p.read_ct = 294,
    p.status = 1, p.create_time = '2025-06-07 18:29:43', p.update_time = '2025-06-07 18:29:43'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2024年11月 综合' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2024年5月 综合', 1, 1792, 48, 1, 249, '2025-06-07 18:29:26', '2025-06-07 18:29:26'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2024年5月 综合' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 48, p.order_num = 1792, p.read_ct = 249,
    p.status = 1, p.create_time = '2025-06-07 18:29:26', p.update_time = '2025-06-07 18:29:26'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2024年5月 综合' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2023年5月 综合', 1, 2008, 73, 1, 182, '2025-07-20 12:59:32', '2025-07-20 12:59:32'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2023年5月 综合' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 73, p.order_num = 2008, p.read_ct = 182,
    p.status = 1, p.create_time = '2025-07-20 12:59:32', p.update_time = '2025-07-20 12:59:32'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2023年5月 综合' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2022年5月 综合', 1, 2107, 75, 1, 144, '2025-07-20 12:59:02', '2025-07-20 12:59:02'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2022年5月 综合' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 75, p.order_num = 2107, p.read_ct = 144,
    p.status = 1, p.create_time = '2025-07-20 12:59:02', p.update_time = '2025-07-20 12:59:02'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2022年5月 综合' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2021年5月 综合', 1, 2179, 75, 1, 130, '2025-07-20 12:58:33', '2025-07-20 12:58:33'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2021年5月 综合' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 75, p.order_num = 2179, p.read_ct = 130,
    p.status = 1, p.create_time = '2025-07-20 12:58:33', p.update_time = '2025-07-20 12:58:33'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2021年5月 综合' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2020年5月 综合', 1, 2206, 75, 1, 100, '2025-07-20 12:58:02', '2025-07-20 12:58:02'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2020年5月 综合' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 75, p.order_num = 2206, p.read_ct = 100,
    p.status = 1, p.create_time = '2025-07-20 12:58:02', p.update_time = '2025-07-20 12:58:02'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2020年5月 综合' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2019年5月 综合', 1, 2215, 71, 1, 82, '2025-07-20 12:42:39', '2025-07-20 12:42:39'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2019年5月 综合' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 71, p.order_num = 2215, p.read_ct = 82,
    p.status = 1, p.create_time = '2025-07-20 12:42:39', p.update_time = '2025-07-20 12:42:39'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2019年5月 综合' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2018年5月 综合', 1, 2269, 75, 1, 64, '2025-07-20 12:42:10', '2025-07-20 12:42:10'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2018年5月 综合' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 75, p.order_num = 2269, p.read_ct = 64,
    p.status = 1, p.create_time = '2025-07-20 12:42:10', p.update_time = '2025-07-20 12:42:10'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2018年5月 综合' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2017年5月 综合', 1, 2287, 75, 1, 55, '2025-07-20 12:41:40', '2025-07-20 12:41:40'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2017年5月 综合' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 75, p.order_num = 2287, p.read_ct = 55,
    p.status = 1, p.create_time = '2025-07-20 12:41:40', p.update_time = '2025-07-20 12:41:40'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2017年5月 综合' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2016年5月 综合', 1, 2296, 75, 1, 54, '2025-07-20 12:41:05', '2025-07-20 12:41:05'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2016年5月 综合' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 75, p.order_num = 2296, p.read_ct = 54,
    p.status = 1, p.create_time = '2025-07-20 12:41:05', p.update_time = '2025-07-20 12:41:05'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2016年5月 综合' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2015年5月 综合', 1, 2305, 76, 1, 43, '2025-07-20 12:40:35', '2025-07-20 12:40:35'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2015年5月 综合' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 76, p.order_num = 2305, p.read_ct = 43,
    p.status = 1, p.create_time = '2025-07-20 12:40:35', p.update_time = '2025-07-20 12:40:35'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2015年5月 综合' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2014年5月 综合', 1, 2314, 74, 1, 34, '2025-07-20 12:39:56', '2025-07-20 12:39:56'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2014年5月 综合' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 74, p.order_num = 2314, p.read_ct = 34,
    p.status = 1, p.create_time = '2025-07-20 12:39:56', p.update_time = '2025-07-20 12:39:56'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2014年5月 综合' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2013年5月 综合', 1, 2323, 72, 1, 41, '2025-07-20 12:39:27', '2025-07-20 12:39:27'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2013年5月 综合' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 72, p.order_num = 2323, p.read_ct = 41,
    p.status = 1, p.create_time = '2025-07-20 12:39:27', p.update_time = '2025-07-20 12:39:27'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2013年5月 综合' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2012年5月 综合', 1, 2332, 75, 1, 74, '2025-07-20 12:38:49', '2025-07-20 12:38:49'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2012年5月 综合' AND p.paper_cate_id = c.id AND p.paper_type = 1 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 75, p.order_num = 2332, p.read_ct = 74,
    p.status = 1, p.create_time = '2025-07-20 12:38:49', p.update_time = '2025-07-20 12:38:49'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2012年5月 综合' AND p.paper_type = 1 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '26年10月 架构 案例真题', 2, 24, 5, 1, 229, '2026-10-27 22:29:51', '2026-10-27 22:29:51'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '26年10月 架构 案例真题' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 5, p.order_num = 24, p.read_ct = 229,
    p.status = 1, p.create_time = '2026-10-27 22:29:51', p.update_time = '2026-10-27 22:29:51'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '26年10月 架构 案例真题' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '26年5月 架构 案例真题', 2, 25, 5, 1, 958, '2026-05-24 21:40:37', '2026-05-24 21:40:37'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '26年5月 架构 案例真题' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 5, p.order_num = 25, p.read_ct = 958,
    p.status = 1, p.create_time = '2026-05-24 21:40:37', p.update_time = '2026-05-24 21:40:37'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '26年5月 架构 案例真题' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '25年11月系统架构师真题', 2, 27, 12, 1, 678, '2026-04-13 20:44:46', '2026-04-13 20:44:46'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '25年11月系统架构师真题' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 12, p.order_num = 27, p.read_ct = 678,
    p.status = 1, p.create_time = '2026-04-13 20:44:46', p.update_time = '2026-04-13 20:44:46'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '25年11月系统架构师真题' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '25年5月系统架构师真题', 2, 28, 14, 1, 1577, '2025-03-09 21:27:18', '2025-03-09 21:27:18'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '25年5月系统架构师真题' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 14, p.order_num = 28, p.read_ct = 1577,
    p.status = 1, p.create_time = '2025-03-09 21:27:18', p.update_time = '2025-03-09 21:27:18'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '25年5月系统架构师真题' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '24年11月系统架构真题', 2, 433, 14, 1, 1400, '2025-03-09 21:27:15', '2025-03-09 21:27:15'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '24年11月系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 14, p.order_num = 433, p.read_ct = 1400,
    p.status = 1, p.create_time = '2025-03-09 21:27:15', p.update_time = '2025-03-09 21:27:15'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '24年11月系统架构真题' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '24年5月系统架构真题', 2, 460, 13, 1, 1049, '2025-03-09 21:27:18', '2025-03-09 21:27:18'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '24年5月系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 13, p.order_num = 460, p.read_ct = 1049,
    p.status = 1, p.create_time = '2025-03-09 21:27:18', p.update_time = '2025-03-09 21:27:18'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '24年5月系统架构真题' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '2023年系统架构真题', 2, 514, 4, 1, 682, '2025-03-09 21:27:20', '2025-03-09 21:27:20'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '2023年系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 514, p.read_ct = 682,
    p.status = 1, p.create_time = '2025-03-09 21:27:20', p.update_time = '2025-03-09 21:27:20'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '2023年系统架构真题' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '2022年系统架构真题', 2, 622, 14, 1, 462, '2025-03-09 21:27:21', '2025-03-09 21:27:21'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '2022年系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 14, p.order_num = 622, p.read_ct = 462,
    p.status = 1, p.create_time = '2025-03-09 21:27:21', p.update_time = '2025-03-09 21:27:21'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '2022年系统架构真题' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '2021年系统架构真题', 2, 973, 14, 1, 371, '2025-03-09 21:27:24', '2025-03-09 21:27:24'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '2021年系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 14, p.order_num = 973, p.read_ct = 371,
    p.status = 1, p.create_time = '2025-03-09 21:27:24', p.update_time = '2025-03-09 21:27:24'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '2021年系统架构真题' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '2020年系统架构真题', 2, 1090, 14, 1, 318, '2025-03-09 21:27:26', '2025-03-09 21:27:26'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '2020年系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 14, p.order_num = 1090, p.read_ct = 318,
    p.status = 1, p.create_time = '2025-03-09 21:27:26', p.update_time = '2025-03-09 21:27:26'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '2020年系统架构真题' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '2019年系统架构真题', 2, 1198, 14, 1, 210, '2025-03-09 21:27:29', '2025-03-09 21:27:29'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '2019年系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 14, p.order_num = 1198, p.read_ct = 210,
    p.status = 1, p.create_time = '2025-03-09 21:27:29', p.update_time = '2025-03-09 21:27:29'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '2019年系统架构真题' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '2018年系统架构真题', 2, 1306, 14, 1, 178, '2025-03-09 21:27:32', '2025-03-09 21:27:32'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '2018年系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 14, p.order_num = 1306, p.read_ct = 178,
    p.status = 1, p.create_time = '2025-03-09 21:27:32', p.update_time = '2025-03-09 21:27:32'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '2018年系统架构真题' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '2017年系统架构真题', 2, 1414, 14, 1, 145, '2025-03-09 21:27:35', '2025-03-09 21:27:35'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '2017年系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 14, p.order_num = 1414, p.read_ct = 145,
    p.status = 1, p.create_time = '2025-03-09 21:27:35', p.update_time = '2025-03-09 21:27:35'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '2017年系统架构真题' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '2016年系统架构真题', 2, 1540, 15, 1, 132, '2025-03-09 21:27:38', '2025-03-09 21:27:38'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '2016年系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 15, p.order_num = 1540, p.read_ct = 132,
    p.status = 1, p.create_time = '2025-03-09 21:27:38', p.update_time = '2025-03-09 21:27:38'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '2016年系统架构真题' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '2015年系统架构真题', 2, 1639, 14, 1, 132, '2025-03-09 21:27:42', '2025-03-09 21:27:42'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '2015年系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 14, p.order_num = 1639, p.read_ct = 132,
    p.status = 1, p.create_time = '2025-03-09 21:27:42', p.update_time = '2025-03-09 21:27:42'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '2015年系统架构真题' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '2014年系统架构真题', 2, 1693, 13, 1, 123, '2025-03-09 21:27:44', '2025-03-09 21:27:44'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '2014年系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 13, p.order_num = 1693, p.read_ct = 123,
    p.status = 1, p.create_time = '2025-03-09 21:27:44', p.update_time = '2025-03-09 21:27:44'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '2014年系统架构真题' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '2013年系统架构真题', 2, 1729, 15, 1, 223, '2025-03-09 21:27:47', '2025-03-09 21:27:47'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '2013年系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 15, p.order_num = 1729, p.read_ct = 223,
    p.status = 1, p.create_time = '2025-03-09 21:27:47', p.update_time = '2025-03-09 21:27:47'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '2013年系统架构真题' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2026年10月 案例', 2, 148, 5, 1, 32, '2026-11-30 19:47:10', '2026-11-30 19:47:10'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2026年10月 案例' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 5, p.order_num = 148, p.read_ct = 32,
    p.status = 1, p.create_time = '2026-11-30 19:47:10', p.update_time = '2026-11-30 19:47:10'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2026年10月 案例' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2026年5月 案例', 2, 149, 5, 1, 461, '2026-05-24 22:41:03', '2026-05-24 22:41:03'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2026年5月 案例' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 5, p.order_num = 149, p.read_ct = 461,
    p.status = 1, p.create_time = '2026-05-24 22:41:03', p.update_time = '2026-05-24 22:41:03'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2026年5月 案例' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2025年05月 案例', 2, 163, 15, 1, 298, '2026-04-13 21:29:13', '2026-04-13 21:29:13'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2025年05月 案例' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 15, p.order_num = 163, p.read_ct = 298,
    p.status = 1, p.create_time = '2026-04-13 21:29:13', p.update_time = '2026-04-13 21:29:13'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2025年05月 案例' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2024年11月 案例', 2, 505, 11, 1, 434, '2025-06-07 18:19:32', '2025-06-07 18:19:32'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2024年11月 案例' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 11, p.order_num = 505, p.read_ct = 434,
    p.status = 1, p.create_time = '2025-06-07 18:19:32', p.update_time = '2025-06-07 18:19:32'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2024年11月 案例' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2024年5月 案例', 2, 541, 11, 1, 201, '2025-06-07 18:07:18', '2025-06-07 18:07:18'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2024年5月 案例' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 11, p.order_num = 541, p.read_ct = 201,
    p.status = 1, p.create_time = '2025-06-07 18:07:18', p.update_time = '2025-06-07 18:07:18'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2024年5月 案例' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2023年5月 案例', 2, 595, 5, 1, 158, '2025-06-07 11:06:19', '2025-06-07 11:06:19'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2023年5月 案例' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 5, p.order_num = 595, p.read_ct = 158,
    p.status = 1, p.create_time = '2025-06-07 11:06:19', p.update_time = '2025-06-07 11:06:19'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2023年5月 案例' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2022年5月 案例', 2, 658, 5, 1, 104, '2025-06-07 11:06:20', '2025-06-07 11:06:20'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2022年5月 案例' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 5, p.order_num = 658, p.read_ct = 104,
    p.status = 1, p.create_time = '2025-06-07 11:06:20', p.update_time = '2025-06-07 11:06:20'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2022年5月 案例' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2021年5月 案例', 2, 703, 5, 1, 87, '2025-06-07 11:06:24', '2025-06-07 11:06:24'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2021年5月 案例' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 5, p.order_num = 703, p.read_ct = 87,
    p.status = 1, p.create_time = '2025-06-07 11:06:24', p.update_time = '2025-06-07 11:06:24'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2021年5月 案例' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2020年5月 案例', 2, 1009, 5, 1, 70, '2025-06-07 11:06:27', '2025-06-07 11:06:27'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2020年5月 案例' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 5, p.order_num = 1009, p.read_ct = 70,
    p.status = 1, p.create_time = '2025-06-07 11:06:27', p.update_time = '2025-06-07 11:06:27'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2020年5月 案例' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2019年5月 案例', 2, 1072, 5, 1, 58, '2025-06-07 11:06:28', '2025-06-07 11:06:28'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2019年5月 案例' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 5, p.order_num = 1072, p.read_ct = 58,
    p.status = 1, p.create_time = '2025-06-07 11:06:28', p.update_time = '2025-06-07 11:06:28'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2019年5月 案例' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2018年5月 案例', 2, 1126, 5, 1, 52, '2025-06-07 11:06:30', '2025-06-07 11:06:30'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2018年5月 案例' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 5, p.order_num = 1126, p.read_ct = 52,
    p.status = 1, p.create_time = '2025-06-07 11:06:30', p.update_time = '2025-06-07 11:06:30'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2018年5月 案例' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2017年5月 案例', 2, 1171, 5, 1, 51, '2025-06-07 11:06:32', '2025-06-07 11:06:32'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2017年5月 案例' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 5, p.order_num = 1171, p.read_ct = 51,
    p.status = 1, p.create_time = '2025-06-07 11:06:32', p.update_time = '2025-06-07 11:06:32'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2017年5月 案例' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2016年5月 案例', 2, 1225, 5, 1, 47, '2025-06-07 11:06:34', '2025-06-07 11:06:34'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2016年5月 案例' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 5, p.order_num = 1225, p.read_ct = 47,
    p.status = 1, p.create_time = '2025-06-07 11:06:34', p.update_time = '2025-06-07 11:06:34'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2016年5月 案例' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2015年5月 案例', 2, 1279, 5, 1, 40, '2025-06-07 11:06:35', '2025-06-07 11:06:35'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2015年5月 案例' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 5, p.order_num = 1279, p.read_ct = 40,
    p.status = 1, p.create_time = '2025-06-07 11:06:35', p.update_time = '2025-06-07 11:06:35'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2015年5月 案例' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2014年5月 案例', 2, 1342, 5, 1, 38, '2025-06-07 11:06:37', '2025-06-07 11:06:37'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2014年5月 案例' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 5, p.order_num = 1342, p.read_ct = 38,
    p.status = 1, p.create_time = '2025-06-07 11:06:37', p.update_time = '2025-06-07 11:06:37'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2014年5月 案例' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2013年5月 案例', 2, 1387, 5, 1, 34, '2025-06-07 11:06:39', '2025-06-07 11:06:39'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2013年5月 案例' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 5, p.order_num = 1387, p.read_ct = 34,
    p.status = 1, p.create_time = '2025-06-07 11:06:39', p.update_time = '2025-06-07 11:06:39'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2013年5月 案例' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2012年5月 案例', 2, 1450, 5, 1, 34, '2025-06-07 11:06:42', '2025-06-07 11:06:42'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2012年5月 案例' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 5, p.order_num = 1450, p.read_ct = 34,
    p.status = 1, p.create_time = '2025-06-07 11:06:42', p.update_time = '2025-06-07 11:06:42'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2012年5月 案例' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2011年5月 案例', 2, 1513, 5, 1, 32, '2025-06-07 11:06:43', '2025-06-07 11:06:43'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2011年5月 案例' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 5, p.order_num = 1513, p.read_ct = 32,
    p.status = 1, p.create_time = '2025-06-07 11:06:43', p.update_time = '2025-06-07 11:06:43'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2011年5月 案例' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2010年5月 案例', 2, 1576, 5, 1, 32, '2025-06-07 11:06:45', '2025-06-07 11:06:45'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2010年5月 案例' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 5, p.order_num = 1576, p.read_ct = 32,
    p.status = 1, p.create_time = '2025-06-07 11:06:45', p.update_time = '2025-06-07 11:06:45'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2010年5月 案例' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2009年5月 案例', 2, 1621, 5, 1, 42, '2025-06-07 11:06:46', '2025-06-07 11:06:46'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2009年5月 案例' AND p.paper_cate_id = c.id AND p.paper_type = 2 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 5, p.order_num = 1621, p.read_ct = 42,
    p.status = 1, p.create_time = '2025-06-07 11:06:46', p.update_time = '2025-06-07 11:06:46'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2009年5月 案例' AND p.paper_type = 2 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '26年10月 架构师 论文', 3, 79, 4, 1, 46, '2026-11-30 20:27:19', '2026-11-30 20:27:19'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '26年10月 架构师 论文' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 79, p.read_ct = 46,
    p.status = 1, p.create_time = '2026-11-30 20:27:19', p.update_time = '2026-11-30 20:27:19'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '26年10月 架构师 论文' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '26年5月 架构师 论文', 3, 80, 4, 1, 584, '2026-05-23 21:04:23', '2026-05-23 21:04:23'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '26年5月 架构师 论文' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 80, p.read_ct = 584,
    p.status = 1, p.create_time = '2026-05-23 21:04:23', p.update_time = '2026-05-23 21:04:23'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '26年5月 架构师 论文' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '25年11月 架构师 论文', 3, 82, 4, 1, 764, '2025-11-11 16:20:02', '2025-11-11 16:20:02'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '25年11月 架构师 论文' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 82, p.read_ct = 764,
    p.status = 1, p.create_time = '2025-11-11 16:20:02', p.update_time = '2025-11-11 16:20:02'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '25年11月 架构师 论文' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '25年5月系统架构师真题', 3, 100, 4, 1, 846, '2025-03-09 21:27:18', '2025-03-09 21:27:18'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '25年5月系统架构师真题' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 100, p.read_ct = 846,
    p.status = 1, p.create_time = '2025-03-09 21:27:18', p.update_time = '2025-03-09 21:27:18'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '25年5月系统架构师真题' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '24年11月系统架构真题', 3, 361, 4, 1, 630, '2025-03-09 21:27:52', '2025-03-09 21:27:52'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '24年11月系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 361, p.read_ct = 630,
    p.status = 1, p.create_time = '2025-03-09 21:27:52', p.update_time = '2025-03-09 21:27:52'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '24年11月系统架构真题' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '24年5月系统架构真题', 3, 370, 4, 1, 524, '2025-03-09 21:27:53', '2025-03-09 21:27:53'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '24年5月系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 370, p.read_ct = 524,
    p.status = 1, p.create_time = '2025-03-09 21:27:53', p.update_time = '2025-03-09 21:27:53'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '24年5月系统架构真题' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '2023年系统架构真题', 3, 442, 4, 1, 339, '2025-03-09 21:27:53', '2025-03-09 21:27:53'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '2023年系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 442, p.read_ct = 339,
    p.status = 1, p.create_time = '2025-03-09 21:27:53', p.update_time = '2025-03-09 21:27:53'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '2023年系统架构真题' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '2022年系统架构真题', 3, 469, 4, 1, 257, '2025-03-09 21:27:54', '2025-03-09 21:27:54'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '2022年系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 469, p.read_ct = 257,
    p.status = 1, p.create_time = '2025-03-09 21:27:54', p.update_time = '2025-03-09 21:27:54'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '2022年系统架构真题' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '2021年系统架构真题', 3, 487, 4, 1, 204, '2025-03-09 21:27:55', '2025-03-09 21:27:55'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '2021年系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 487, p.read_ct = 204,
    p.status = 1, p.create_time = '2025-03-09 21:27:55', p.update_time = '2025-03-09 21:27:55'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '2021年系统架构真题' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '2020年系统架构真题', 3, 523, 4, 1, 164, '2025-03-09 21:27:56', '2025-03-09 21:27:56'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '2020年系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 523, p.read_ct = 164,
    p.status = 1, p.create_time = '2025-03-09 21:27:56', p.update_time = '2025-03-09 21:27:56'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '2020年系统架构真题' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '2019年系统架构真题', 3, 568, 4, 1, 120, '2025-03-09 21:27:56', '2025-03-09 21:27:56'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '2019年系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 568, p.read_ct = 120,
    p.status = 1, p.create_time = '2025-03-09 21:27:56', p.update_time = '2025-03-09 21:27:56'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '2019年系统架构真题' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '2018年系统架构真题', 3, 631, 4, 1, 96, '2025-03-09 21:27:57', '2025-03-09 21:27:57'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '2018年系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 631, p.read_ct = 96,
    p.status = 1, p.create_time = '2025-03-09 21:27:57', p.update_time = '2025-03-09 21:27:57'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '2018年系统架构真题' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '2017年系统架构真题', 3, 667, 4, 1, 92, '2025-03-09 21:27:58', '2025-03-09 21:27:58'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '2017年系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 667, p.read_ct = 92,
    p.status = 1, p.create_time = '2025-03-09 21:27:58', p.update_time = '2025-03-09 21:27:58'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '2017年系统架构真题' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '2016年系统架构真题', 3, 982, 4, 1, 78, '2025-03-09 21:27:59', '2025-03-09 21:27:59'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '2016年系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 982, p.read_ct = 78,
    p.status = 1, p.create_time = '2025-03-09 21:27:59', p.update_time = '2025-03-09 21:27:59'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '2016年系统架构真题' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '2015年系统架构真题', 3, 1045, 4, 1, 70, '2025-03-09 21:28:00', '2025-03-09 21:28:00'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '2015年系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 1045, p.read_ct = 70,
    p.status = 1, p.create_time = '2025-03-09 21:28:00', p.update_time = '2025-03-09 21:28:00'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '2015年系统架构真题' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '2014年系统架构真题', 3, 1099, 4, 1, 71, '2025-03-09 21:28:00', '2025-03-09 21:28:00'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '2014年系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 1099, p.read_ct = 71,
    p.status = 1, p.create_time = '2025-03-09 21:28:00', p.update_time = '2025-03-09 21:28:00'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '2014年系统架构真题' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '2013年系统架构真题', 3, 1144, 4, 1, 99, '2025-03-09 21:28:01', '2025-03-09 21:28:01'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '2013年系统架构真题' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 1144, p.read_ct = 99,
    p.status = 1, p.create_time = '2025-03-09 21:28:01', p.update_time = '2025-03-09 21:28:01'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '2013年系统架构真题' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2026年10月 论文', 3, 99, 4, 1, 26, '2026-11-30 20:28:20', '2026-11-30 20:28:20'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2026年10月 论文' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 99, p.read_ct = 26,
    p.status = 1, p.create_time = '2026-11-30 20:28:20', p.update_time = '2026-11-30 20:28:20'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2026年10月 论文' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2026年5月 论文', 3, 100, 4, 1, 332, '2026-05-23 18:46:32', '2026-05-23 18:46:32'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2026年5月 论文' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 100, p.read_ct = 332,
    p.status = 1, p.create_time = '2026-05-23 18:46:32', p.update_time = '2026-05-23 18:46:32'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2026年5月 论文' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2025年11月 论文', 3, 136, 4, 1, 263, '2026-01-05 15:24:35', '2026-01-05 15:24:35'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2025年11月 论文' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 136, p.read_ct = 263,
    p.status = 1, p.create_time = '2026-01-05 15:24:35', p.update_time = '2026-01-05 15:24:35'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2025年11月 论文' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2025年5月 论文', 3, 415, 4, 1, 165, '2026-01-05 17:57:46', '2026-01-05 17:57:46'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2025年5月 论文' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 415, p.read_ct = 165,
    p.status = 1, p.create_time = '2026-01-05 17:57:46', p.update_time = '2026-01-05 17:57:46'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2025年5月 论文' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2024年11月 论文', 3, 496, 4, 1, 228, '2025-06-07 11:06:03', '2025-06-07 11:06:03'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2024年11月 论文' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 496, p.read_ct = 228,
    p.status = 1, p.create_time = '2025-06-07 11:06:03', p.update_time = '2025-06-07 11:06:03'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2024年11月 论文' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2024年5月 论文', 3, 532, 4, 1, 133, '2025-06-07 11:06:04', '2025-06-07 11:06:04'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2024年5月 论文' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 532, p.read_ct = 133,
    p.status = 1, p.create_time = '2025-06-07 11:06:04', p.update_time = '2025-06-07 11:06:04'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2024年5月 论文' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2023年5月 论文', 3, 586, 4, 1, 97, '2025-06-07 11:06:05', '2025-06-07 11:06:05'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2023年5月 论文' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 586, p.read_ct = 97,
    p.status = 1, p.create_time = '2025-06-07 11:06:05', p.update_time = '2025-06-07 11:06:05'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2023年5月 论文' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2022年5月 论文', 3, 649, 2, 1, 72, '2025-06-07 11:06:06', '2025-06-07 11:06:06'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2022年5月 论文' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 2, p.order_num = 649, p.read_ct = 72,
    p.status = 1, p.create_time = '2025-06-07 11:06:06', p.update_time = '2025-06-07 11:06:06'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2022年5月 论文' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2021年5月 论文', 3, 694, 4, 1, 63, '2025-06-07 11:06:06', '2025-06-07 11:06:06'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2021年5月 论文' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 694, p.read_ct = 63,
    p.status = 1, p.create_time = '2025-06-07 11:06:06', p.update_time = '2025-06-07 11:06:06'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2021年5月 论文' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2020年5月 论文', 3, 1000, 4, 1, 45, '2025-06-07 11:06:07', '2025-06-07 11:06:07'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2020年5月 论文' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 1000, p.read_ct = 45,
    p.status = 1, p.create_time = '2025-06-07 11:06:07', p.update_time = '2025-06-07 11:06:07'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2020年5月 论文' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2019年5月 论文', 3, 1063, 4, 1, 39, '2025-06-07 11:06:08', '2025-06-07 11:06:08'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2019年5月 论文' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 1063, p.read_ct = 39,
    p.status = 1, p.create_time = '2025-06-07 11:06:08', p.update_time = '2025-06-07 11:06:08'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2019年5月 论文' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2018年5月 论文', 3, 1117, 4, 1, 35, '2025-06-07 11:06:09', '2025-06-07 11:06:09'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2018年5月 论文' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 1117, p.read_ct = 35,
    p.status = 1, p.create_time = '2025-06-07 11:06:09', p.update_time = '2025-06-07 11:06:09'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2018年5月 论文' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2017年5月 论文', 3, 1162, 4, 1, 30, '2025-06-07 11:06:10', '2025-06-07 11:06:10'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2017年5月 论文' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 1162, p.read_ct = 30,
    p.status = 1, p.create_time = '2025-06-07 11:06:10', p.update_time = '2025-06-07 11:06:10'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2017年5月 论文' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2016年5月 论文', 3, 1216, 4, 1, 30, '2025-06-07 11:06:11', '2025-06-07 11:06:11'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2016年5月 论文' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 1216, p.read_ct = 30,
    p.status = 1, p.create_time = '2025-06-07 11:06:11', p.update_time = '2025-06-07 11:06:11'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2016年5月 论文' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2015年5月 论文', 3, 1270, 4, 1, 29, '2025-06-07 11:06:12', '2025-06-07 11:06:12'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2015年5月 论文' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 1270, p.read_ct = 29,
    p.status = 1, p.create_time = '2025-06-07 11:06:12', p.update_time = '2025-06-07 11:06:12'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2015年5月 论文' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2014年5月 论文', 3, 1333, 4, 1, 26, '2025-06-07 11:06:12', '2025-06-07 11:06:12'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2014年5月 论文' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 1333, p.read_ct = 26,
    p.status = 1, p.create_time = '2025-06-07 11:06:12', p.update_time = '2025-06-07 11:06:12'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2014年5月 论文' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2013年5月 论文', 3, 1378, 4, 1, 26, '2025-06-07 11:06:13', '2025-06-07 11:06:13'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2013年5月 论文' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 1378, p.read_ct = 26,
    p.status = 1, p.create_time = '2025-06-07 11:06:13', p.update_time = '2025-06-07 11:06:13'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2013年5月 论文' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2012年5月 论文', 3, 1441, 4, 1, 25, '2025-06-07 11:06:14', '2025-06-07 11:06:14'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2012年5月 论文' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 1441, p.read_ct = 25,
    p.status = 1, p.create_time = '2025-06-07 11:06:14', p.update_time = '2025-06-07 11:06:14'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2012年5月 论文' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2011年5月 论文', 3, 1504, 4, 1, 25, '2025-06-07 11:06:15', '2025-06-07 11:06:15'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2011年5月 论文' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 1504, p.read_ct = 25,
    p.status = 1, p.create_time = '2025-06-07 11:06:15', p.update_time = '2025-06-07 11:06:15'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2011年5月 论文' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2010年5月 论文', 3, 1567, 4, 1, 27, '2025-06-07 11:06:16', '2025-06-07 11:06:16'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2010年5月 论文' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 1567, p.read_ct = 27,
    p.status = 1, p.create_time = '2025-06-07 11:06:16', p.update_time = '2025-06-07 11:06:16'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2010年5月 论文' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统分析师 2009年5月 论文', 3, 1612, 4, 1, 28, '2025-06-07 11:06:17', '2025-06-07 11:06:17'
FROM paper_cate c
WHERE c.name = '系统分析师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统分析师 2009年5月 论文' AND p.paper_cate_id = c.id AND p.paper_type = 3 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 4, p.order_num = 1612, p.read_ct = 28,
    p.status = 1, p.create_time = '2025-06-07 11:06:17', p.update_time = '2025-06-07 11:06:17'
WHERE c.name = '系统分析师' AND c.is_deleted = 0 AND p.name = '系统分析师 2009年5月 论文' AND p.paper_type = 3 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '系统架构设计', 4, 19, 288, 1, 671, '2025-04-13 17:18:35', '2025-04-13 17:18:35'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '系统架构设计' AND p.paper_cate_id = c.id AND p.paper_type = 4 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 288, p.order_num = 19, p.read_ct = 671,
    p.status = 1, p.create_time = '2025-04-13 17:18:35', p.update_time = '2025-04-13 17:18:35'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '系统架构设计' AND p.paper_type = 4 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, 'AI系列', 4, 64, 13, 1, 434, '2025-10-09 08:51:41', '2025-10-09 08:51:41'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = 'AI系列' AND p.paper_cate_id = c.id AND p.paper_type = 4 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 13, p.order_num = 64, p.read_ct = 434,
    p.status = 1, p.create_time = '2025-10-09 08:51:41', p.update_time = '2025-10-09 08:51:41'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = 'AI系列' AND p.paper_type = 4 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '软件工程', 4, 676, 109, 1, 356, '2025-04-13 17:18:35', '2025-04-13 17:18:35'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '软件工程' AND p.paper_cate_id = c.id AND p.paper_type = 4 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 109, p.order_num = 676, p.read_ct = 356,
    p.status = 1, p.create_time = '2025-04-13 17:18:35', p.update_time = '2025-04-13 17:18:35'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '软件工程' AND p.paper_type = 4 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '数据库系统', 4, 1243, 52, 1, 281, '2025-04-13 17:18:35', '2025-04-13 17:18:35'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '数据库系统' AND p.paper_cate_id = c.id AND p.paper_type = 4 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 52, p.order_num = 1243, p.read_ct = 281,
    p.status = 1, p.create_time = '2025-04-13 17:18:35', p.update_time = '2025-04-13 17:18:35'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '数据库系统' AND p.paper_type = 4 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '法律法规与标准化', 4, 1486, 39, 1, 254, '2025-04-13 17:10:55', '2025-04-13 17:10:55'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '法律法规与标准化' AND p.paper_cate_id = c.id AND p.paper_type = 4 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 39, p.order_num = 1486, p.read_ct = 254,
    p.status = 1, p.create_time = '2025-04-13 17:10:55', p.update_time = '2025-04-13 17:10:55'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '法律法规与标准化' AND p.paper_type = 4 AND p.is_deleted = 0;

INSERT INTO paper (paper_cate_id, name, paper_type, order_num, question_total, status, read_ct, create_time, update_time)
SELECT c.id, '软件需求工程', 4, 2341, 22, 1, 302, '2025-04-13 17:18:35', '2025-04-13 17:18:35'
FROM paper_cate c
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM paper p
    WHERE p.name = '软件需求工程' AND p.paper_cate_id = c.id AND p.paper_type = 4 AND p.is_deleted = 0
  );
UPDATE paper p JOIN paper_cate c ON c.id = p.paper_cate_id
SET p.question_total = 22, p.order_num = 2341, p.read_ct = 302,
    p.status = 1, p.create_time = '2025-04-13 17:18:35', p.update_time = '2025-04-13 17:18:35'
WHERE c.name = '系统架构设计师' AND c.is_deleted = 0 AND p.name = '软件需求工程' AND p.paper_type = 4 AND p.is_deleted = 0;

COMMIT;
