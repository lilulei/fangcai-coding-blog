-- =============================================================
-- fangcai-blog 初始化数据脚本（菜单/权限、角色、角色-菜单、友链分类）
-- 依赖：先执行 upgrade/init-latest.sql 建表
-- 用法：mysql -uroot -p fangcai_blog < upgrade/init-data.sql
-- 约定：role.id = 1 超级管理员，role.id = 2 默认角色（blog-app-config.default-role-id）
-- =============================================================

SET NAMES utf8mb4;


-- -------------------------------------------------------------
-- 菜单（权限码）列表
-- menu_type：1-目录 2-页面 3-按钮
-- auth_code_list 与后端 @FcCheckAuth(values=...) 一一对应
-- -------------------------------------------------------------
INSERT INTO menu (id, name, menu_type, order_num, route_key, menu_key, auth_code_list, is_enabled, create_time,
                  update_time, operator, is_uk_deleted)
VALUES (1, '新增文章', 3, 1, '/article', 'article:add', '["article:add"]', 1, '2024-10-26 10:42:21',
        '2024-10-26 10:42:21', 1, 0),
       (2, '编辑文章', 3, 2, '/article', 'article:edit', '["article:edit"]', 1, '2024-10-26 10:42:21',
        '2024-10-26 10:42:21', 1, 0),
       (3, '获取文章详情', 3, 3, '/article/{id}', 'article:detail', '["article:detail"]', 1, '2024-10-26 10:42:21',
        '2024-10-26 10:42:21', 1, 0),
       (4, '分页查询文章', 3, 4, '/article/page', 'article:page', '["article:page"]', 1, '2024-10-26 10:42:21',
        '2024-10-26 10:42:21', 1, 0),
       (5, '删除文章', 3, 5, '/article/{id}', 'article:del', '["article:del"]', 1, '2024-10-26 10:42:21',
        '2024-10-26 10:42:21', 1, 0),
       (6, '修改文章状态', 3, 6, '/article/status/{id}/{status}', 'article:status', '["article:status"]', 1,
        '2024-10-26 10:42:21', '2024-10-26 10:42:21', 1, 0),
       (7, '重置顺序号', 3, 7, '/article/initOrderNum', 'article:initOrderNum', '["article:initOrderNum"]', 1,
        '2024-10-26 10:42:21', '2024-10-26 10:42:21', 1, 0),
       (8, '分页查询文章模板', 3, 8, '/article/template/page', 'article:template:page', '["article:template:page"]', 1,
        '2024-10-26 10:42:21', '2024-10-26 10:42:21', 1, 0),
       (9, '新增文章教程', 3, 9, '/course', 'course:add', '["course:add"]', 1, '2024-10-26 10:42:21',
        '2024-10-26 10:42:21', 1, 0),
       (10, '编辑文章教程', 3, 10, '/course', 'course:edit', '["course:edit"]', 1, '2024-10-26 10:42:21',
        '2024-10-26 10:42:21', 1, 0),
       (11, '获取文章教程', 3, 11, '/course/{id}', 'course:get', '["course:get"]', 1, '2024-10-26 10:42:21',
        '2024-10-26 10:42:21', 1, 0),
       (12, '分页查询文章教程', 3, 12, '/course/page', 'course:page', '["course:page"]', 1, '2024-10-26 10:42:21',
        '2024-10-26 10:42:21', 1, 0),
       (13, '删除文章教程', 3, 13, '/course/{id}', 'course:del', '["course:del"]', 1, '2024-10-26 10:42:21',
        '2024-10-26 10:42:21', 1, 0),
       (14, '修改文章教程顺序', 3, 14, '/course/orderNum/{id}', 'course:orderNum', '["course:orderNum"]', 1,
        '2024-10-26 10:42:21', '2024-10-26 10:42:21', 1, 0),
       (15, '新增文章教程详情', 3, 15, '/course/detail', 'course:addDetail', '["course:addDetail"]', 1,
        '2024-10-26 10:42:21', '2024-10-26 10:42:21', 1, 0),
       (16, '编辑文章教程详情', 3, 16, '/course/detail', 'course:editDetail', '["course:editDetail"]', 1,
        '2024-10-26 10:42:21', '2024-10-26 10:42:21', 1, 0),
       (17, '删除文章教程详情', 3, 17, '/course/detail', 'course:delDetail', '["course:delDetail"]', 1,
        '2024-10-26 10:42:21', '2024-10-26 10:42:21', 1, 0),
       (18, '新增网站信息', 3, 18, '/website', 'website:save', '["website:save"]', 1, '2024-10-26 10:42:21',
        '2024-10-26 10:42:21', 1, 0),
       (19, '更新网站状态', 3, 19, '/website/uptStatus/{id}/{status}', 'website:uptStatus', '["website:uptStatus"]', 1,
        '2024-10-26 10:42:21', '2024-10-26 10:42:21', 1, 0),
       (20, '删除网站信息', 3, 20, '/website/{id}', 'website:delete', '["website:delete"]', 1, '2024-10-26 10:42:21',
        '2024-10-26 10:42:21', 1, 0),
       (21, '分页查询网站信息', 3, 21, '/website/page', 'website:page', '["website:page"]', 1, '2024-10-26 10:42:21',
        '2024-10-26 10:42:21', 1, 0),
       (22, '删除角色', 3, 22, '/role', 'role:del', '["role:del"]', 1, '2024-10-26 10:42:21', '2024-10-26 10:42:21', 1,
        0),
       (23, '用户日志查询', 2, 23, '/admin/logs', 'logRecord:page', '["logRecord:page"]', 1, '2024-12-01 22:02:27',
        '2024-12-01 22:02:27', 1, 0),
       -- 微信配置
       (24, '保存微信配置', 3, 24, '/config/wechat', 'config:wechat:save', '["config:wechat:save"]', 1,
        '2024-12-01 22:02:27', '2024-12-01 22:02:27', 1, 0),
       (25, '查询微信配置列表', 2, 25, '/config/wechat', 'config:wechat:list', '["config:wechat:list"]', 1,
        '2024-12-01 22:02:27', '2024-12-01 22:02:27', 1, 0),
       -- 题库（试卷/题目）
       (26, '题库查询', 2, 26, '/admin/paperQue', 'paper:query', '["paper:query"]', 1, '2025-03-08 12:08:00',
        '2025-03-08 12:08:00', 1, 0),
       (27, '题目分页查询', 3, 27, '/paper/question/page', 'question:query', '["question:query"]', 1,
        '2025-03-08 12:08:00', '2025-03-08 12:08:00', 1, 0),
       (28, '新增题目', 3, 28, '/paper/question', 'question:add', '["question:add"]', 1, '2025-03-08 12:08:00',
        '2025-03-08 12:08:00', 1, 0),
       (29, '编辑题目', 3, 29, '/paper/question', 'question:edit', '["question:edit"]', 1, '2025-03-08 12:08:00',
        '2025-03-08 12:08:00', 1, 0),
       -- 用户管理
       (30, '用户分页查询', 2, 30, '/admin/user', 'user:page', '["user:page"]', 1, '2025-04-05 18:00:00',
        '2025-04-05 18:00:00', 1, 0),
       (31, '编辑用户', 3, 31, '/user/editUser', 'user:edit', '["user:edit"]', 1, '2025-04-05 18:00:00',
        '2025-04-05 18:00:00', 1, 0);



-- -------------------------------------------------------------
-- 角色：1-超级管理员（固定），2-默认角色（注册用户自动绑定）
-- -------------------------------------------------------------
INSERT INTO `role` (id, name, order_num, is_enabled, create_time, update_time, operator, is_uk_deleted)
VALUES (1, '超级管理员', 1, 1, '2024-10-26 10:42:49', '2024-10-26 22:35:22', 2, 0),
       (2, '默认角色', 999, 1, '2024-10-26 10:42:49', '2024-10-26 18:20:11', 2, 0);



-- -------------------------------------------------------------
-- 角色-菜单：超级管理员拥有全部权限
-- -------------------------------------------------------------
INSERT INTO role_menu (id, role_id, menu_id, create_time, update_time, operator, is_deleted)
VALUES (33, 1, 1, '2024-10-26 18:19:48', '2024-10-26 18:19:48', 2, 0),
       (34, 1, 2, '2024-10-26 18:19:48', '2024-10-26 18:19:48', 2, 0),
       (35, 1, 3, '2024-10-26 18:19:48', '2024-10-26 18:19:48', 2, 0),
       (36, 1, 4, '2024-10-26 18:19:48', '2024-10-26 18:19:48', 2, 0),
       (37, 1, 5, '2024-10-26 18:19:48', '2024-10-26 18:19:48', 2, 0),
       (38, 1, 6, '2024-10-26 18:19:48', '2024-10-26 18:19:48', 2, 0),
       (39, 1, 7, '2024-10-26 18:19:48', '2024-10-26 18:19:48', 2, 0),
       (40, 1, 8, '2024-10-26 18:19:48', '2024-10-26 18:19:48', 2, 0),
       (41, 1, 9, '2024-10-26 18:19:48', '2024-10-26 18:19:48', 2, 0),
       (42, 1, 10, '2024-10-26 18:19:48', '2024-10-26 18:19:48', 2, 0),
       (43, 1, 11, '2024-10-26 18:19:48', '2024-10-26 18:19:48', 2, 0),
       (44, 1, 12, '2024-10-26 18:19:48', '2024-10-26 18:19:48', 2, 0),
       (45, 1, 13, '2024-10-26 18:19:48', '2024-10-26 18:19:48', 2, 0),
       (46, 1, 14, '2024-10-26 18:19:48', '2024-10-26 18:19:48', 2, 0),
       (47, 1, 15, '2024-10-26 18:19:48', '2024-10-26 18:19:48', 2, 0),
       (48, 1, 16, '2024-10-26 18:19:48', '2024-10-26 18:19:48', 2, 0),
       (49, 1, 17, '2024-10-26 18:19:48', '2024-10-26 18:19:48', 2, 0),
       (50, 1, 18, '2024-10-26 18:19:48', '2024-10-26 18:19:48', 2, 0),
       (51, 1, 19, '2024-10-26 18:19:48', '2024-10-26 18:19:48', 2, 0),
       (52, 1, 20, '2024-10-26 18:19:48', '2024-10-26 18:19:48', 2, 0),
       (53, 1, 21, '2024-10-26 18:19:48', '2024-10-26 18:19:48', 2, 0),
       (54, 1, 22, '2024-10-26 18:19:48', '2024-10-26 18:19:48', 2, 0),
       (64, 1, 23, '2024-10-26 18:19:48', '2024-10-26 18:19:48', 2, 0),
       (65, 1, 24, '2024-12-01 22:02:27', '2024-12-01 22:02:27', 2, 0),
       (66, 1, 25, '2024-12-01 22:02:27', '2024-12-01 22:02:27', 2, 0),
       (67, 1, 26, '2025-03-08 12:08:00', '2025-03-08 12:08:00', 2, 0),
       (68, 1, 27, '2025-03-08 12:08:00', '2025-03-08 12:08:00', 2, 0),
       (69, 1, 28, '2025-03-08 12:08:00', '2025-03-08 12:08:00', 2, 0),
       (70, 1, 29, '2025-03-08 12:08:00', '2025-03-08 12:08:00', 2, 0),
       (71, 1, 30, '2025-04-05 18:00:00', '2025-04-05 18:00:00', 2, 0),
       (72, 1, 31, '2025-04-05 18:00:00', '2025-04-05 18:00:00', 2, 0);



-- -------------------------------------------------------------
-- 友链分类（user_id 为创建者，首次启动自动创建的超管 id=1）
-- -------------------------------------------------------------
INSERT INTO website_cate (id, user_id, name, order_num, create_time, update_time, is_deleted)
VALUES (1, 1, '推荐', 1, '2024-10-18 16:46:56', '2024-10-20 23:41:49', 0),
       (2, 1, '后端', 2, '2024-10-18 16:47:10', '2024-10-18 16:47:18', 0),
       (3, 1, '工具网站', 4, '2024-10-18 16:47:18', '2024-10-20 23:43:41', 0),
       (4, 1, '前端', 3, '2024-10-20 23:20:05', '2024-10-20 23:20:05', 0),
       (5, 1, '友链交换', 999, '2024-10-20 23:42:31', '2024-10-20 23:42:31', 0);

-- -------------------------------------------------------------
-- 训练营模块权限（可重复执行），授予超级管理员
-- -------------------------------------------------------------
INSERT INTO menu (name, menu_type, order_num, route_key, menu_key, auth_code_list, is_enabled, operator, is_uk_deleted)
SELECT t.name, t.menu_type, t.order_num, t.route_key, t.menu_key, JSON_ARRAY(t.menu_key), 1, 1, 0
FROM (
    SELECT '训练营管理' AS name, 2 AS menu_type, 41 AS order_num, '/admin/bootcamp' AS route_key, 'bootcamp:page' AS menu_key
    UNION ALL
    SELECT '新增训练营' AS name, 3 AS menu_type, 42 AS order_num, '/admin/bootcamp' AS route_key, 'bootcamp:add' AS menu_key
    UNION ALL
    SELECT '编辑训练营' AS name, 3 AS menu_type, 43 AS order_num, '/admin/bootcamp' AS route_key, 'bootcamp:edit' AS menu_key
    UNION ALL
    SELECT '删除训练营' AS name, 3 AS menu_type, 44 AS order_num, '/admin/bootcamp/{id}' AS route_key, 'bootcamp:del' AS menu_key
    UNION ALL
    SELECT '发布训练营' AS name, 3 AS menu_type, 45 AS order_num, '/admin/bootcamp/status/{id}/{status}' AS route_key, 'bootcamp:status' AS menu_key
    UNION ALL
    SELECT '知识卡片管理' AS name, 2 AS menu_type, 46 AS order_num, '/admin/learn-card' AS route_key, 'learnCard:page' AS menu_key
    UNION ALL
    SELECT '新增知识卡片' AS name, 3 AS menu_type, 47 AS order_num, '/admin/learn-card' AS route_key, 'learnCard:add' AS menu_key
    UNION ALL
    SELECT '编辑知识卡片' AS name, 3 AS menu_type, 48 AS order_num, '/admin/learn-card' AS route_key, 'learnCard:edit' AS menu_key
    UNION ALL
    SELECT '删除知识卡片' AS name, 3 AS menu_type, 49 AS order_num, '/admin/learn-card/{id}' AS route_key, 'learnCard:del' AS menu_key
    UNION ALL
    SELECT '发布知识卡片' AS name, 3 AS menu_type, 50 AS order_num, '/admin/learn-card/status/{id}/{status}' AS route_key, 'learnCard:status' AS menu_key
) t
WHERE NOT EXISTS (SELECT 1 FROM menu m WHERE m.menu_key = t.menu_key COLLATE utf8mb4_bin AND m.is_uk_deleted = 0);

INSERT INTO role_menu (role_id, menu_id, operator)
SELECT 1, m.id, 1 FROM menu m
WHERE m.is_uk_deleted = 0
  AND (m.menu_key LIKE 'bootcamp:%' OR m.menu_key LIKE 'learnCard:%')
  AND NOT EXISTS (SELECT 1 FROM role_menu rm WHERE rm.role_id = 1 AND rm.menu_id = m.id AND rm.is_deleted = 0);

-- -------------------------------------------------------------
-- 站点公共能力模块权限（可重复执行），授予超级管理员
-- -------------------------------------------------------------
INSERT INTO menu (name, menu_type, order_num, route_key, menu_key, auth_code_list, is_enabled, operator, is_uk_deleted)
SELECT t.name, t.menu_type, t.order_num, t.route_key, t.menu_key, JSON_ARRAY(t.menu_key), 1, 1, 0
FROM (
    SELECT '评论管理' AS name, 2 AS menu_type, 51 AS order_num, '/admin/comment' AS route_key, 'comment:page' AS menu_key
    UNION ALL
    SELECT '审核评论' AS name, 3 AS menu_type, 52 AS order_num, '/admin/comment/status/{id}/{status}' AS route_key, 'comment:status' AS menu_key
    UNION ALL
    SELECT '删除评论' AS name, 3 AS menu_type, 53 AS order_num, '/admin/comment/{id}' AS route_key, 'comment:del' AS menu_key
    UNION ALL
    SELECT '通用配置管理' AS name, 2 AS menu_type, 54 AS order_num, '/admin/site-config' AS route_key, 'siteConfig:page' AS menu_key
    UNION ALL
    SELECT '修改通用配置' AS name, 3 AS menu_type, 55 AS order_num, '/admin/site-config' AS route_key, 'siteConfig:edit' AS menu_key
    UNION ALL
    SELECT '媒体文件管理' AS name, 2 AS menu_type, 56 AS order_num, '/admin/media' AS route_key, 'media:page' AS menu_key
    UNION ALL
    SELECT '上传媒体文件' AS name, 3 AS menu_type, 57 AS order_num, '/admin/media' AS route_key, 'media:add' AS menu_key
    UNION ALL
    SELECT '删除媒体文件' AS name, 3 AS menu_type, 58 AS order_num, '/admin/media/{id}' AS route_key, 'media:del' AS menu_key
    UNION ALL
    SELECT '知识分类管理' AS name, 2 AS menu_type, 59 AS order_num, '/admin/knowledge-category' AS route_key, 'knowledgeCate:page' AS menu_key
    UNION ALL
    SELECT '新增知识分类' AS name, 3 AS menu_type, 60 AS order_num, '/admin/knowledge-category' AS route_key, 'knowledgeCate:add' AS menu_key
    UNION ALL
    SELECT '编辑知识分类' AS name, 3 AS menu_type, 61 AS order_num, '/admin/knowledge-category' AS route_key, 'knowledgeCate:edit' AS menu_key
    UNION ALL
    SELECT '删除知识分类' AS name, 3 AS menu_type, 62 AS order_num, '/admin/knowledge-category/{id}' AS route_key, 'knowledgeCate:del' AS menu_key
    UNION ALL
    SELECT '发布知识分类' AS name, 3 AS menu_type, 63 AS order_num, '/admin/knowledge-category/status/{id}/{status}' AS route_key, 'knowledgeCate:status' AS menu_key
) t
WHERE NOT EXISTS (SELECT 1 FROM menu m WHERE m.menu_key = t.menu_key COLLATE utf8mb4_bin AND m.is_uk_deleted = 0);

INSERT INTO role_menu (role_id, menu_id, operator)
SELECT 1, m.id, 1 FROM menu m
WHERE m.is_uk_deleted = 0
  AND (m.menu_key LIKE 'comment:%' OR m.menu_key LIKE 'siteConfig:%' OR m.menu_key LIKE 'media:%' OR m.menu_key LIKE 'knowledgeCate:%')
  AND NOT EXISTS (SELECT 1 FROM role_menu rm WHERE rm.role_id = 1 AND rm.menu_id = m.id AND rm.is_deleted = 0);

-- -------------------------------------------------------------
-- 论文与 AI 模块权限（可重复执行），授予超级管理员
-- -------------------------------------------------------------
INSERT INTO menu (name, menu_type, order_num, route_key, menu_key, auth_code_list, is_enabled, operator, is_uk_deleted)
SELECT t.name, t.menu_type, t.order_num, t.route_key, t.menu_key, JSON_ARRAY(t.menu_key), 1, 1, 0
FROM (
    SELECT '论文批阅' AS name, 2 AS menu_type, 70 AS order_num, '/admin/thesis' AS route_key, 'thesis:page' AS menu_key
    UNION ALL
    SELECT '提交批阅结果' AS name, 3 AS menu_type, 71 AS order_num, '/admin/thesis/review' AS route_key, 'thesis:review' AS menu_key
    UNION ALL
    SELECT 'AI 模型管理' AS name, 2 AS menu_type, 72 AS order_num, '/admin/ai-model' AS route_key, 'aiModel:page' AS menu_key
    UNION ALL
    SELECT '新增AI 模型' AS name, 3 AS menu_type, 73 AS order_num, '/admin/ai-model' AS route_key, 'aiModel:add' AS menu_key
    UNION ALL
    SELECT '编辑AI 模型' AS name, 3 AS menu_type, 74 AS order_num, '/admin/ai-model' AS route_key, 'aiModel:edit' AS menu_key
    UNION ALL
    SELECT '删除AI 模型' AS name, 3 AS menu_type, 75 AS order_num, '/admin/ai-model/{id}' AS route_key, 'aiModel:del' AS menu_key
    UNION ALL
    SELECT '发布AI 模型' AS name, 3 AS menu_type, 76 AS order_num, '/admin/ai-model/status/{id}/{status}' AS route_key, 'aiModel:status' AS menu_key
    UNION ALL
    SELECT 'AI Prompt管理' AS name, 2 AS menu_type, 77 AS order_num, '/admin/ai-prompt' AS route_key, 'aiPrompt:page' AS menu_key
    UNION ALL
    SELECT '新增AI Prompt' AS name, 3 AS menu_type, 78 AS order_num, '/admin/ai-prompt' AS route_key, 'aiPrompt:add' AS menu_key
    UNION ALL
    SELECT '编辑AI Prompt' AS name, 3 AS menu_type, 79 AS order_num, '/admin/ai-prompt' AS route_key, 'aiPrompt:edit' AS menu_key
    UNION ALL
    SELECT '删除AI Prompt' AS name, 3 AS menu_type, 80 AS order_num, '/admin/ai-prompt/{id}' AS route_key, 'aiPrompt:del' AS menu_key
    UNION ALL
    SELECT '发布AI Prompt' AS name, 3 AS menu_type, 81 AS order_num, '/admin/ai-prompt/status/{id}/{status}' AS route_key, 'aiPrompt:status' AS menu_key
    UNION ALL
    SELECT 'AI 技能管理' AS name, 2 AS menu_type, 82 AS order_num, '/admin/ai-skill' AS route_key, 'aiSkill:page' AS menu_key
    UNION ALL
    SELECT '新增AI 技能' AS name, 3 AS menu_type, 83 AS order_num, '/admin/ai-skill' AS route_key, 'aiSkill:add' AS menu_key
    UNION ALL
    SELECT '编辑AI 技能' AS name, 3 AS menu_type, 84 AS order_num, '/admin/ai-skill' AS route_key, 'aiSkill:edit' AS menu_key
    UNION ALL
    SELECT '删除AI 技能' AS name, 3 AS menu_type, 85 AS order_num, '/admin/ai-skill/{id}' AS route_key, 'aiSkill:del' AS menu_key
    UNION ALL
    SELECT '发布AI 技能' AS name, 3 AS menu_type, 86 AS order_num, '/admin/ai-skill/status/{id}/{status}' AS route_key, 'aiSkill:status' AS menu_key
    UNION ALL
    SELECT 'AI 阅卷审核' AS name, 2 AS menu_type, 87 AS order_num, '/admin/ai-grading' AS route_key, 'aiGrading:page' AS menu_key
    UNION ALL
    SELECT '生成阅卷建议' AS name, 3 AS menu_type, 88 AS order_num, '/admin/ai-grading/generate' AS route_key, 'aiGrading:generate' AS menu_key
    UNION ALL
    SELECT '审核阅卷建议' AS name, 3 AS menu_type, 89 AS order_num, '/admin/ai-grading/approve' AS route_key, 'aiGrading:audit' AS menu_key
) t
WHERE NOT EXISTS (SELECT 1 FROM menu m WHERE m.menu_key = t.menu_key COLLATE utf8mb4_bin AND m.is_uk_deleted = 0);

INSERT INTO role_menu (role_id, menu_id, operator)
SELECT 1, m.id, 1 FROM menu m
WHERE m.is_uk_deleted = 0
  AND (m.menu_key LIKE 'thesis:%' OR m.menu_key LIKE 'aiModel:%' OR m.menu_key LIKE 'aiPrompt:%' OR m.menu_key LIKE 'aiSkill:%' OR m.menu_key LIKE 'aiGrading:%')
  AND NOT EXISTS (SELECT 1 FROM role_menu rm WHERE rm.role_id = 1 AND rm.menu_id = m.id AND rm.is_deleted = 0);
