-- =============================================================
-- 论文与 AI 本地测试数据（全部为自编示例，仅限本地开发，不要在生产库执行）
-- 依赖：已创建论文与 AI 相关表
-- 内容：项目背景、草稿/待批阅/已批阅论文、示例模型、Prompt、技能、一段历史对话和 AI 阅卷建议
--       个人数据属于测试用户 dev-wx-mock-tester 和 dev-wx-mock-peer
--       示例模型标识 demo-* 只用于展示；接入真实服务后请在后台改成服务商提供的模型标识
-- 用法：mysql -uroot -p fangcai_blog < upgrade/seed-ai-thesis-dev.sql
-- 重复执行时不会重复写入
-- =============================================================
SET NAMES utf8mb4;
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
