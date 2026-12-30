-- =============================================================
-- 训练营本地测试数据（全部为自编示例，仅限本地开发，不要在生产库执行）
-- 依赖：已创建训练营相关表
-- 内容：1 个训练营、1 套配套教程、10 张知识卡片、9 张 Anki 卡片，
--       以及测试用户 dev-wx-mock-tester 的学习、复习和打卡样例
-- 用法：mysql -uroot -p fangcai_blog < upgrade/seed-bootcamp-dev.sql
-- 重复执行时不会重复写入
-- =============================================================
SET NAMES utf8mb4;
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
