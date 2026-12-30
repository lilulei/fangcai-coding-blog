-- =============================================================
-- fangcai-blog 数据库初始化脚本（全量 DDL，30 张表）
-- 适用：MySQL 5.7 / 8.0，库名需与 fangcai.db.name 一致
-- 用法：mysql -uroot -p fangcai_blog < upgrade/init-latest.sql
--      再执行 upgrade/init-data.sql 初始化菜单/权限/角色数据
-- 说明：本脚本与当前代码实体（entity 包）保持一致，无需再执行额外补丁 DDL
-- =============================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;


-- dev_tohero_blog.article definition

CREATE TABLE `article` (
                           `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
                           `user_id` int(11) unsigned NOT NULL COMMENT '用户ID',
                           `title` varchar(128) NOT NULL DEFAULT '' COMMENT '文章标题',
                           `picture` varchar(255) NOT NULL DEFAULT '' COMMENT '文章头图',
                           `summary` varchar(300) NOT NULL DEFAULT '' COMMENT '文章摘要',
                           `template_id` int(10) unsigned DEFAULT NULL COMMENT '开头 模板id',
                           `read_limit_ratio` tinyint(1) unsigned DEFAULT NULL COMMENT '可直接阅读的限制比例 百分制，按行数计算',
                           `limit_type` tinyint(1) unsigned NOT NULL DEFAULT '0' COMMENT '阅读限制类型 0-不限制 1-需登录 2-需vip',
                           `status` tinyint(4) NOT NULL DEFAULT '0' COMMENT '状态：0-未发布，1-已发布',
                           `order_num` int(11) unsigned NOT NULL DEFAULT '999' COMMENT '顺序号,升序排序',
                           `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                           `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                           `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
                           `read_ct` int(11) unsigned NOT NULL DEFAULT '0' COMMENT '阅读数',
                           PRIMARY KEY (`id`),
                           KEY `idx_title` (`title`)
) ENGINE=InnoDB AUTO_INCREMENT=73 DEFAULT CHARSET=utf8mb4 COMMENT='文章表';


-- dev_tohero_blog.article_detail definition

CREATE TABLE `article_detail` (
                                  `article_id` int(10) unsigned NOT NULL COMMENT '文章ID',
                                  `content_md` longtext COMMENT '文章内容 markdown 格式',
                                  `content` longtext COMMENT '文章内容',
                                  `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                                  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                                  `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
                                  PRIMARY KEY (`article_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='文章详情表';


-- dev_tohero_blog.article_template definition

CREATE TABLE `article_template` (
                                    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
                                    `user_id` int(11) unsigned NOT NULL COMMENT '用户ID',
                                    `title` varchar(128) NOT NULL DEFAULT '' COMMENT '标题',
                                    `header_content_md` longtext COMMENT '头 内容 markdown 格式',
                                    `footer_content_md` longtext COMMENT '尾 内容 markdown 格式',
                                    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                                    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                                    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
                                    PRIMARY KEY (`id`),
                                    KEY `idx_title` (`title`)
) ENGINE=InnoDB AUTO_INCREMENT=48 DEFAULT CHARSET=utf8mb4 COMMENT='文章通用内容模板表';


-- dev_tohero_blog.config_wechat definition

CREATE TABLE `config_wechat` (
                                 `id` int(11) NOT NULL AUTO_INCREMENT,
                                 `name` varchar(64) COLLATE utf8mb4_bin NOT NULL COMMENT '名称',
                                 `msg_type` tinyint(1) unsigned NOT NULL DEFAULT '1' COMMENT '消息类型 1-文本 2-图片',
                                 `key_str` varchar(64) COLLATE utf8mb4_bin NOT NULL COMMENT '关键字',
                                 `msg_value` varchar(1255) COLLATE utf8mb4_bin DEFAULT NULL COMMENT '信息（微信后台限制就是600）',
                                 `is_enabled` tinyint(1) NOT NULL DEFAULT '1' COMMENT '是否启用 1-启用 0-停用',
                                 `order_num` int(11) unsigned NOT NULL DEFAULT '999' COMMENT '顺序号,升序排序',
                                 `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                                 `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                                 `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
                                 PRIMARY KEY (`id`),
                                 UNIQUE KEY `uk_key` (`key_str`)
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin COMMENT='微信配置类';


-- dev_tohero_blog.course definition

CREATE TABLE `course` (
                          `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
                          `user_id` int(11) unsigned NOT NULL COMMENT '用户ID',
                          `title` varchar(128) NOT NULL DEFAULT '' COMMENT '教程名',
                          `video_url` varchar(255) DEFAULT NULL COMMENT '教程视频链接',
                          `picture` varchar(255) NOT NULL DEFAULT '' COMMENT '教程头图',
                          `summary` varchar(300) NOT NULL DEFAULT '' COMMENT '教程摘要',
                          `status` tinyint(4) NOT NULL DEFAULT '0' COMMENT '状态：0-未发布，1-已发布',
                          `order_num` int(11) unsigned NOT NULL DEFAULT '999' COMMENT '顺序号,升序排序',
                          `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                          `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                          `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
                          `read_ct` int(11) unsigned NOT NULL DEFAULT '0' COMMENT '阅读数',
                          PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COMMENT='文章教程';


-- dev_tohero_blog.course_detail definition

CREATE TABLE `course_detail` (
                                 `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
                                 `course_id` int(11) unsigned NOT NULL COMMENT '文章教程ID',
                                 `article_id` int(10) unsigned NOT NULL COMMENT '文章ID',
                                 `article_alias` varchar(128) NOT NULL DEFAULT '' COMMENT '文章别名',
                                 `order_num` int(11) unsigned NOT NULL DEFAULT '999' COMMENT '顺序号,升序排序',
                                 `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                                 `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                                 `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
                                 PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=325 DEFAULT CHARSET=utf8mb4 COMMENT='文章教程-详情';


-- dev_tohero_blog.log_record definition

CREATE TABLE `log_record` (
                              `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT '主键ID',
                              `user_id` varchar(64) DEFAULT NULL COMMENT '用户ID',
                              `client_id` varchar(64) DEFAULT NULL COMMENT '客户端ID',
                              `client_ip` varchar(255) DEFAULT NULL COMMENT '客户端IP',
                              `ip_address` varchar(255) DEFAULT NULL COMMENT '客户端IP归属地',
                              `log_desc` varchar(255) DEFAULT NULL COMMENT '描述，示例：阅读文章',
                              `action_type` varchar(255) DEFAULT NULL COMMENT '行为类型',
                              `business_flag` varchar(255) DEFAULT NULL COMMENT '业务标识，由业务自己记录',
                              `req_uri` varchar(255) DEFAULT NULL COMMENT '请求的 uri，比如 /admin/article',
                              `referer` varchar(255) DEFAULT NULL COMMENT '请求来源',
                              `req_method` varchar(50) DEFAULT NULL COMMENT '请求的方法：Post、Get等',
                              `req_data` varchar(1024) DEFAULT NULL COMMENT '请求参数',
                              `res_data` varchar(1024) DEFAULT NULL COMMENT '响应参数',
                              `is_success` tinyint(1) DEFAULT NULL COMMENT '请求是否成功',
                              `error_msg` varchar(1024) DEFAULT NULL COMMENT '错误消息',
                              `cost_time` bigint(20) DEFAULT NULL COMMENT '耗时时间，单位 ms',
                              `operate_time` datetime DEFAULT NULL COMMENT '操作时间',
                              `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                              PRIMARY KEY (`id`),
                              KEY `idx_userId` (`user_id`),
                              KEY `idx_clientId` (`client_id`),
                              KEY `idx_operateTime` (`operate_time`)
) ENGINE=InnoDB AUTO_INCREMENT=3122 DEFAULT CHARSET=utf8mb4 COMMENT='日志记录表';


-- dev_tohero_blog.menu definition

CREATE TABLE `menu` (
                        `id` int(11) NOT NULL AUTO_INCREMENT,
                        `name` varchar(64) COLLATE utf8mb4_bin NOT NULL COMMENT '菜单名',
                        `menu_type` tinyint(1) NOT NULL COMMENT '菜单类型 1-目录  2-页面  3-按钮',
                        `order_num` int(11) unsigned NOT NULL DEFAULT '999' COMMENT '顺序号,升序排序',
                        `route_key` varchar(64) COLLATE utf8mb4_bin DEFAULT NULL COMMENT '路由地址',
                        `menu_key` varchar(64) COLLATE utf8mb4_bin DEFAULT NULL COMMENT '菜单 key',
                        `auth_code_list` json DEFAULT NULL COMMENT '权限码集合',
                        `is_enabled` tinyint(1) NOT NULL DEFAULT '1' COMMENT '是否启用 1-启用 0-停用',
                        `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                        `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                        `operator` int(11) unsigned NOT NULL COMMENT '操作者-用户ID',
                        `is_uk_deleted` bigint(20) unsigned NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，其他-删除',
                        PRIMARY KEY (`id`),
                        UNIQUE KEY `uk_menuKeyAndDeleted` (`menu_key`,`is_uk_deleted`)
) ENGINE=InnoDB AUTO_INCREMENT=24 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin COMMENT='菜单（权限）列表';


-- dev_tohero_blog.`role` definition

CREATE TABLE `role` (
                        `id` int(11) NOT NULL AUTO_INCREMENT,
                        `name` varchar(32) COLLATE utf8mb4_bin NOT NULL COMMENT '角色名',
                        `order_num` int(11) unsigned NOT NULL DEFAULT '999' COMMENT '顺序号,升序排序',
                        `is_enabled` tinyint(1) NOT NULL DEFAULT '1' COMMENT '是否启用 1-启用 0-停用',
                        `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                        `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                        `operator` int(11) unsigned NOT NULL COMMENT '操作者-用户ID',
                        `is_uk_deleted` bigint(20) unsigned NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，其他-删除',
                        PRIMARY KEY (`id`),
                        UNIQUE KEY `uk_nameAndDeleted` (`name`,`is_uk_deleted`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin COMMENT='角色信息表';


-- dev_tohero_blog.role_menu definition

CREATE TABLE `role_menu` (
                             `id` int(11) NOT NULL AUTO_INCREMENT,
                             `role_id` int(11) unsigned NOT NULL COMMENT '角色 id',
                             `menu_id` int(11) unsigned NOT NULL COMMENT '菜单 id',
                             `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                             `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                             `operator` int(11) unsigned NOT NULL COMMENT '操作者-用户ID',
                             `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
                             PRIMARY KEY (`id`),
                             KEY `idx_roleId` (`role_id`),
                             KEY `idx_menuId` (`menu_id`)
) ENGINE=InnoDB AUTO_INCREMENT=65 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin COMMENT='角色-菜单关系表';


-- dev_tohero_blog.`user` definition

CREATE TABLE `user` (
                        `id` int(11) NOT NULL AUTO_INCREMENT,
                        `login_name` varchar(64) COLLATE utf8mb4_bin NOT NULL COMMENT '登录名',
                        `wx_open_id` varchar(64) COLLATE utf8mb4_bin NOT NULL COMMENT '微信-用户唯一标识',
                        `email` varchar(64) COLLATE utf8mb4_bin DEFAULT NULL COMMENT '邮箱',
                        `nick_name` varchar(64) COLLATE utf8mb4_bin NOT NULL COMMENT '昵称',
                        `avatar` varchar(255) COLLATE utf8mb4_bin DEFAULT NULL COMMENT '头像 附件ID',
                        `avatar_str` varchar(32) COLLATE utf8mb4_bin DEFAULT '' COMMENT '头像文字，优先级低于头像图片',
                        `password` varchar(128) COLLATE utf8mb4_bin NOT NULL COMMENT '密码',
                        `is_enabled` tinyint(1) NOT NULL DEFAULT '1' COMMENT '是否启用 1-启用 0-停用',
                        `vip_end_time` datetime DEFAULT NULL COMMENT 'vip 到期时间',
                        `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                        `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                        `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
                        PRIMARY KEY (`id`),
                        UNIQUE KEY `uk_login_name` (`login_name`),
                        UNIQUE KEY `uk_wxOpenId` (`wx_open_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin COMMENT='用户表';


-- dev_tohero_blog.user_role definition

CREATE TABLE `user_role` (
                             `id` int(11) NOT NULL AUTO_INCREMENT,
                             `user_id` int(11) unsigned NOT NULL COMMENT '用户 id',
                             `role_id` int(11) unsigned NOT NULL COMMENT '角色 id',
                             `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                             `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                             `operator` int(11) unsigned NOT NULL COMMENT '操作者-用户ID',
                             `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
                             PRIMARY KEY (`id`),
                             KEY `idx_userId` (`user_id`),
                             KEY `idx_roleId` (`role_id`)
) ENGINE=InnoDB AUTO_INCREMENT=97 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin COMMENT='用户-角色关系表';


-- dev_tohero_blog.website definition

CREATE TABLE `website` (
                           `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
                           `user_id` int(11) unsigned NOT NULL COMMENT '用户ID',
                           `cate_id` int(11) unsigned NOT NULL COMMENT '分类id',
                           `title` varchar(128) NOT NULL DEFAULT '' COMMENT '标题',
                           `web_url` varchar(128) NOT NULL DEFAULT '' COMMENT '站点地址',
                           `picture` varchar(255) NOT NULL DEFAULT '' COMMENT '头图',
                           `author` varchar(64) NOT NULL DEFAULT '' COMMENT '作者',
                           `author_intro` varchar(500) DEFAULT '' COMMENT '作者简介',
                           `intro` varchar(300) NOT NULL DEFAULT '' COMMENT '简介',
                           `bright_spot` varchar(300) NOT NULL DEFAULT '' COMMENT '亮点',
                           `read_ct` int(11) unsigned NOT NULL DEFAULT '0' COMMENT '阅读数',
                           `status` tinyint(4) NOT NULL DEFAULT '0' COMMENT '状态：0-未发布，1-已发布',
                           `order_num` int(11) unsigned NOT NULL DEFAULT '999' COMMENT '顺序号,升序排序',
                           `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                           `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                           `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
                           PRIMARY KEY (`id`),
                           KEY `idx_cateId` (`cate_id`)
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COMMENT='资源站点信息';


-- dev_tohero_blog.website_cate definition

CREATE TABLE `website_cate` (
                                `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
                                `user_id` int(11) unsigned NOT NULL COMMENT '用户ID',
                                `name` varchar(128) NOT NULL DEFAULT '' COMMENT '分类名',
                                `order_num` int(11) unsigned NOT NULL DEFAULT '999' COMMENT '顺序号,升序排序',
                                `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                                `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                                `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
                                PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COMMENT='资源站点分类';


-- dev_tohero_blog.paper definition

CREATE TABLE `paper` (
                         `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
                         `paper_cate_id` int(11) unsigned NOT NULL COMMENT '试卷分类ID',
                         `paper_type` tinyint(4) NOT NULL DEFAULT '1' COMMENT '试卷类型：1-综合知识 2-案例真题 3-论文真题 4-专题分类',
                         `name` varchar(128) NOT NULL COMMENT '试卷名称',
                         `order_num` int(11) unsigned NOT NULL DEFAULT '999' COMMENT '顺序号,升序排序',
                         `question_total` int(11) DEFAULT '0' COMMENT '题目总数',
                         `status` tinyint(4) NOT NULL DEFAULT '0' COMMENT '状态：0-未发布，1-已发布',
                         `read_ct` int(11) unsigned NOT NULL DEFAULT '0' COMMENT '阅读数',
                         `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                         `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                         `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
                         PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='试卷表';


-- dev_tohero_blog.paper_cate definition

CREATE TABLE `paper_cate` (
                              `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
                              `name` varchar(32) NOT NULL COMMENT '分类名称',
                              `order_num` int(11) unsigned NOT NULL DEFAULT '999' COMMENT '顺序号,升序排序',
                              `exam_date` date DEFAULT NULL COMMENT '考试日期，用于倒计时',
                              `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                              `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                              `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
                              PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='试卷分类表';


-- dev_tohero_blog.paper_question definition

CREATE TABLE `paper_question` (
                                  `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
                                  `paper_id` int(11) unsigned NOT NULL COMMENT '试卷ID',
                                  `question_id` int(11) unsigned NOT NULL COMMENT '题目ID',
                                  `question_alias` varchar(128) DEFAULT NULL COMMENT '题目别名',
                                  `order_num` int(11) unsigned NOT NULL DEFAULT '999' COMMENT '顺序号,升序排序',
                                  `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                                  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                                  PRIMARY KEY (`id`),
                                  UNIQUE KEY `uk_paperId_questionId` (`paper_id`,`question_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='试卷题目关系表';


-- dev_tohero_blog.question definition

CREATE TABLE `question` (
                            `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
                            `name` varchar(128) NOT NULL COMMENT '题目名称',
                            `intro` longtext COMMENT '题目介绍',
                            `answer` longtext COMMENT '答案',
                            `analysis` longtext COMMENT '解析',
                            `question_type` tinyint(4) NOT NULL DEFAULT '0' COMMENT '题型：0-问答 1-单选 2-多选',
                            `choice_options` text COMMENT '选择题选项，JSON 字符串数组，依次对应 A、B、C…',
                            `choice_answer` varchar(32) DEFAULT NULL COMMENT '选择题正确答案，如 A 或 A,C',
                            `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                            `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                            `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
                            `read_ct` int(11) unsigned NOT NULL DEFAULT '0' COMMENT '阅读数',
                            PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='题目表';


-- VIP兑换Token表
CREATE TABLE `vip_token` (
                             `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
                             `token_value` varchar(64) NOT NULL COMMENT 'Token值',
                             `expire_time` datetime DEFAULT NULL COMMENT '有效期',
                             `exchange_limit` int(11) unsigned NOT NULL DEFAULT '1' COMMENT '可兑换次数',
                             `exchange_count` int(11) unsigned NOT NULL DEFAULT '0' COMMENT '已兑换次数',
                             `vip_days` int(11) unsigned NOT NULL DEFAULT '30' COMMENT 'VIP有效期(天)',
                             `is_valid` tinyint(1) NOT NULL DEFAULT '1' COMMENT '是否有效 1-有效 0-无效',
                             `remark` varchar(255) DEFAULT NULL COMMENT '备注',
                             `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                             `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                             `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
                             PRIMARY KEY (`id`),
                             UNIQUE KEY `uk_token_value` (`token_value`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='VIP兑换Token表';


-- VIP变更记录表
CREATE TABLE `vip_exchange_record` (
                                       `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
                                       `user_id` int(11) unsigned NOT NULL COMMENT '用户ID',
                                       `token_id` int(11) unsigned DEFAULT NULL COMMENT 'Token ID',
                                       `old_vip_end_time` datetime DEFAULT NULL COMMENT '原VIP结束时间',
                                       `vip_end_time` datetime NOT NULL COMMENT '新VIP结束时间',
                                       `remark` varchar(255) DEFAULT NULL COMMENT '备注',
                                       `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                                       `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                                       PRIMARY KEY (`id`),
                                       KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='VIP变更记录表';


-- -------------------------------------------------------------
-- 训练营模块
-- -------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `bootcamp` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `title` varchar(128) NOT NULL COMMENT '训练营名称',
    `summary` varchar(500) NOT NULL DEFAULT '' COMMENT '简介',
    `picture` varchar(255) NOT NULL DEFAULT '' COMMENT '封面图地址，为空时前台用本地色块',
    `exam_tag` varchar(32) NOT NULL DEFAULT '' COMMENT '考期标签',
    `subject_tag` varchar(32) NOT NULL DEFAULT '' COMMENT '科目标签',
    `camp_type` varchar(32) NOT NULL DEFAULT '' COMMENT '营类型，如必过营、通关营、冲刺营',
    `start_date` date DEFAULT NULL COMMENT '训练营开始日期',
    `end_date` date DEFAULT NULL COMMENT '训练营结束日期',
    `anki_vip_only` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'Anki 是否仅 VIP 可用：0-否 1-是',
    `anki_new_limit` int(11) unsigned NOT NULL DEFAULT '10' COMMENT '每天最多引入的新 Anki 卡片数',
    `anki_review_limit` int(11) unsigned NOT NULL DEFAULT '50' COMMENT '每天最多复习的到期 Anki 卡片数',
    `course_id` int(11) unsigned DEFAULT NULL COMMENT '关联的教程ID',
    `exam_name` varchar(64) NOT NULL DEFAULT '' COMMENT '考试名称',
    `exam_date` date DEFAULT NULL COMMENT '考试日期',
    `daily_card_count` int(11) unsigned NOT NULL DEFAULT '5' COMMENT '每日卡片数',
    `status` tinyint(4) NOT NULL DEFAULT '0' COMMENT '状态：0-未发布，1-已发布',
    `order_num` int(11) unsigned NOT NULL DEFAULT '999' COMMENT '顺序号,升序排序',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='训练营';

CREATE TABLE IF NOT EXISTS `bootcamp_user` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '用户ID',
    `bootcamp_id` int(11) unsigned NOT NULL COMMENT '训练营ID',
    `last_active_time` datetime NOT NULL COMMENT '最近学习时间',
    `study_seconds` int(11) NOT NULL DEFAULT '0' COMMENT '累计学习时长（秒）',
    `study_tick_time` datetime DEFAULT NULL COMMENT '最近一次上报学习时长的时间',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_bootcamp` (`user_id`, `bootcamp_id`),
    KEY `idx_bootcamp` (`bootcamp_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='训练营学员';

CREATE TABLE IF NOT EXISTS `learn_card` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `bootcamp_id` int(11) unsigned NOT NULL COMMENT '训练营ID',
    `article_id` int(11) unsigned DEFAULT NULL COMMENT '关联的教程文章ID',
    `title` varchar(128) NOT NULL COMMENT '卡片标题',
    `summary` varchar(300) NOT NULL DEFAULT '' COMMENT '摘要',
    `content` mediumtext COMMENT '正文 markdown',
    `category` varchar(32) NOT NULL DEFAULT '' COMMENT '卡片分类，为空表示未归类',
    `plan_date` date DEFAULT NULL COMMENT '计划学习日期',
    `est_minutes` int(11) DEFAULT NULL COMMENT '预计学习时长（分钟）',
    `status` tinyint(4) NOT NULL DEFAULT '0' COMMENT '状态：0-未发布，1-已发布',
    `order_num` int(11) unsigned NOT NULL DEFAULT '999' COMMENT '顺序号,升序排序',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`),
    KEY `idx_bootcamp` (`bootcamp_id`, `order_num`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='知识卡片';

CREATE TABLE IF NOT EXISTS `learn_record` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '用户ID',
    `bootcamp_id` int(11) unsigned NOT NULL COMMENT '训练营ID',
    `learn_card_id` int(11) unsigned NOT NULL COMMENT '知识卡片ID',
    `learned` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否学完：0-否，1-是',
    `learned_time` datetime DEFAULT NULL COMMENT '学完时间',
    `read_percent` int(11) NOT NULL DEFAULT '0' COMMENT '阅读进度百分数',
    `first_accuracy` int(11) DEFAULT NULL COMMENT '首次正确率百分数',
    `first_score` varchar(16) DEFAULT NULL COMMENT '首次得分，如 7/8',
    `study_seconds` int(11) NOT NULL DEFAULT '0' COMMENT '本卡片学习时长（秒）',
    `practice_count` int(11) NOT NULL DEFAULT '0' COMMENT '练习次数',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_card` (`user_id`, `learn_card_id`),
    KEY `idx_user_bootcamp` (`user_id`, `bootcamp_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学习记录';

CREATE TABLE IF NOT EXISTS `anki_card` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `bootcamp_id` int(11) unsigned NOT NULL COMMENT '训练营ID',
    `learn_card_id` int(11) unsigned DEFAULT NULL COMMENT '关联的知识卡片ID',
    `front` varchar(500) NOT NULL COMMENT '正面：问题',
    `back` text NOT NULL COMMENT '背面：答案',
    `order_num` int(11) unsigned NOT NULL DEFAULT '999' COMMENT '顺序号,升序排序',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`),
    KEY `idx_bootcamp` (`bootcamp_id`),
    KEY `idx_learn_card` (`learn_card_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Anki 卡片';

CREATE TABLE IF NOT EXISTS `anki_progress` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '用户ID',
    `bootcamp_id` int(11) unsigned NOT NULL COMMENT '训练营ID',
    `anki_card_id` int(11) unsigned NOT NULL COMMENT 'Anki 卡片ID',
    `repetitions` int(11) NOT NULL DEFAULT '0' COMMENT '连续记住次数',
    `interval_days` int(11) NOT NULL DEFAULT '0' COMMENT '当前间隔天数',
    `ease_factor` int(11) NOT NULL DEFAULT '250' COMMENT '难度系数 x100',
    `review_count` int(11) NOT NULL DEFAULT '0' COMMENT '累计复习次数',
    `last_rating` tinyint(4) NOT NULL DEFAULT '0' COMMENT '最近评分：1-忘记 2-困难 3-记得 4-简单',
    `due_date` date NOT NULL COMMENT '下次复习日期',
    `last_review_time` datetime NOT NULL COMMENT '最近复习时间',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_anki` (`user_id`, `anki_card_id`),
    KEY `idx_user_bootcamp_due` (`user_id`, `bootcamp_id`, `due_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Anki 复习进度';

CREATE TABLE IF NOT EXISTS `punch_record` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '用户ID',
    `bootcamp_id` int(11) unsigned NOT NULL COMMENT '训练营ID',
    `punch_date` date NOT NULL COMMENT '打卡日期',
    `note` varchar(200) NOT NULL DEFAULT '' COMMENT '打卡心得',
    `learn_card_id` int(11) unsigned DEFAULT NULL COMMENT '关联的知识卡片ID',
    `difficulty` varchar(16) NOT NULL DEFAULT '' COMMENT '难度，如一般、较难',
    `summary` varchar(300) NOT NULL DEFAULT '' COMMENT '打卡动态摘要',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_bootcamp_date` (`user_id`, `bootcamp_id`, `punch_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='打卡记录';


SET FOREIGN_KEY_CHECKS = 1;

-- -------------------------------------------------------------
-- 刷题模块
-- -------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `practice_record` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '用户ID',
    `mode` tinyint(4) NOT NULL COMMENT '练习方式：1-试卷练习 2-每日一练 3-错题重练',
    `exam_mode` tinyint(4) NOT NULL DEFAULT '0' COMMENT '作答模式：0-练习 1-考试',
    `paper_id` int(11) unsigned DEFAULT NULL COMMENT '试卷ID（试卷练习）',
    `paper_cate_id` int(11) unsigned DEFAULT NULL COMMENT '科目ID，为空表示不限科目',
    `title` varchar(160) NOT NULL COMMENT '练习标题快照',
    `question_ids` text NOT NULL COMMENT '本轮题目ID，逗号分隔',
    `active_key` varchar(64) DEFAULT NULL COMMENT '防重复键：进行中的试卷练习、每日一练',
    `total_count` int(11) NOT NULL DEFAULT '0' COMMENT '题目总数',
    `answered_count` int(11) NOT NULL DEFAULT '0' COMMENT '已作答数',
    `correct_count` int(11) NOT NULL DEFAULT '0' COMMENT '答对数',
    `wrong_count` int(11) NOT NULL DEFAULT '0' COMMENT '答错数',
    `status` tinyint(4) NOT NULL DEFAULT '0' COMMENT '状态：0-进行中，1-已完成',
    `start_time` datetime NOT NULL COMMENT '开始时间',
    `last_active_time` datetime NOT NULL COMMENT '最近作答时间',
    `finish_time` datetime DEFAULT NULL COMMENT '完成时间',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_active` (`user_id`, `active_key`),
    KEY `idx_user_active_time` (`user_id`, `last_active_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='刷题记录';

CREATE TABLE IF NOT EXISTS `practice_answer` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `record_id` int(11) unsigned NOT NULL COMMENT '刷题记录ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '用户ID',
    `question_id` int(11) unsigned NOT NULL COMMENT '题目ID',
    `question_type` tinyint(4) NOT NULL COMMENT '作答时的题型',
    `question_name` varchar(128) NOT NULL COMMENT '作答时的题目名称',
    `options_snapshot` text COMMENT '作答时的选项',
    `user_answer` text NOT NULL COMMENT '用户答案',
    `correct_answer` varchar(32) DEFAULT NULL COMMENT '判分时的选择题正确答案快照',
    `result` tinyint(4) NOT NULL COMMENT '判分结果：0-错误 1-正确 2-不判分（问答题）',
    `answer_time` datetime NOT NULL COMMENT '作答时间',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_record_question` (`record_id`, `question_id`),
    KEY `idx_user_question` (`user_id`, `question_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='作答记录';

CREATE TABLE IF NOT EXISTS `error_question` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '用户ID',
    `question_id` int(11) unsigned NOT NULL COMMENT '题目ID',
    `paper_id` int(11) unsigned DEFAULT NULL COMMENT '来源试卷ID',
    `paper_cate_id` int(11) unsigned DEFAULT NULL COMMENT '科目ID',
    `wrong_count` int(11) NOT NULL DEFAULT '1' COMMENT '累计答错次数',
    `correct_count` int(11) NOT NULL DEFAULT '0' COMMENT '答对次数',
    `importance` tinyint(4) NOT NULL DEFAULT '1' COMMENT '重要级别：1-一般 2-重要 3-很重要',
    `last_answer` varchar(32) NOT NULL DEFAULT '' COMMENT '最近一次错误答案',
    `last_wrong_time` datetime NOT NULL COMMENT '最近答错时间',
    `mastered` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否已掌握：0-否，1-是',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_question` (`user_id`, `question_id`),
    KEY `idx_user_mastered` (`user_id`, `mastered`, `last_wrong_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='错题记录';

-- -------------------------------------------------------------
-- 站点公共能力模块
-- -------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `site_comment` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '评论人ID',
    `target_type` tinyint(4) NOT NULL DEFAULT '1' COMMENT '对象类型：1-文章 2-知识卡片 3-题目',
    `target_id` int(11) unsigned NOT NULL COMMENT '对象ID',
    `root_id` int(11) unsigned DEFAULT NULL COMMENT '所属顶层评论ID，顶层评论为空',
    `reply_to_id` int(11) unsigned DEFAULT NULL COMMENT '被回复的评论ID',
    `reply_user_id` int(11) unsigned DEFAULT NULL COMMENT '被回复的用户ID',
    `content` varchar(1000) NOT NULL COMMENT '评论内容，纯文本',
    `status` tinyint(4) NOT NULL DEFAULT '1' COMMENT '状态：0-待审核 1-已公开 2-已隐藏',
    `post_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '发表时间',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`),
    KEY `idx_target` (`target_type`, `target_id`, `root_id`),
    KEY `idx_root` (`root_id`),
    KEY `idx_user` (`user_id`, `post_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='评论';

CREATE TABLE IF NOT EXISTS `user_favorite` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '用户ID',
    `target_type` tinyint(4) NOT NULL DEFAULT '1' COMMENT '对象类型：1-文章 2-知识卡片 3-题目 4-AI会话',
    `target_id` int(11) unsigned NOT NULL COMMENT '对象ID',
    `favorite_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '收藏时间',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_target` (`user_id`, `target_type`, `target_id`),
    KEY `idx_target` (`target_type`, `target_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='收藏';

CREATE TABLE IF NOT EXISTS `user_message` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '收件人ID',
    `msg_type` tinyint(4) NOT NULL DEFAULT '1' COMMENT '类型：1-系统通知 2-评论回复',
    `title` varchar(128) NOT NULL COMMENT '标题',
    `content` varchar(500) NOT NULL DEFAULT '' COMMENT '内容，纯文本',
    `link` varchar(255) NOT NULL DEFAULT '' COMMENT '站内跳转地址',
    `read_flag` tinyint(4) NOT NULL DEFAULT '0' COMMENT '是否已读：0-未读 1-已读',
    `send_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '发送时间',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`),
    KEY `idx_user` (`user_id`, `read_flag`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='站内信';

CREATE TABLE IF NOT EXISTS `points_record` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '用户ID',
    `rule_code` varchar(32) NOT NULL COMMENT '积分规则编码',
    `biz_key` varchar(64) NOT NULL COMMENT '业务去重键',
    `points` int(11) NOT NULL DEFAULT '0' COMMENT '获得的积分',
    `points_kind` tinyint(4) NOT NULL DEFAULT '1' COMMENT '积分种类：1-普通积分 2-AI 积分',
    `remark` varchar(200) NOT NULL DEFAULT '' COMMENT '说明',
    `award_date` date NOT NULL COMMENT '发放日期',
    `award_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '发放时间',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_rule_biz` (`user_id`, `rule_code`, `biz_key`),
    KEY `idx_user_date` (`user_id`, `award_date`, `rule_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='积分流水';

CREATE TABLE IF NOT EXISTS `user_profile` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '用户ID',
    `bio` varchar(200) NOT NULL DEFAULT '' COMMENT '个人简介',
    `ai_points` int(11) NOT NULL DEFAULT '0' COMMENT 'AI 积分余额',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户扩展资料';

CREATE TABLE IF NOT EXISTS `knowledge_category` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `name` varchar(64) NOT NULL COMMENT '分类名称',
    `description` varchar(200) NOT NULL DEFAULT '' COMMENT '分类说明',
    `status` tinyint(4) NOT NULL DEFAULT '0' COMMENT '状态：0-未发布，1-已发布',
    `order_num` int(11) NOT NULL DEFAULT '999' COMMENT '顺序号,升序排序',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='知识分类';

CREATE TABLE IF NOT EXISTS `mind_map` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '所属用户ID',
    `category_id` int(11) unsigned DEFAULT NULL COMMENT '知识分类ID',
    `title` varchar(100) NOT NULL COMMENT '标题',
    `content` mediumtext NOT NULL COMMENT '节点树 JSON',
    `node_count` int(11) NOT NULL DEFAULT '1' COMMENT '节点数',
    `edit_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '最近编辑时间',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`),
    KEY `idx_user` (`user_id`, `edit_time`),
    KEY `idx_category` (`category_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='思维导图';

CREATE TABLE IF NOT EXISTS `site_config` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `config_key` varchar(64) NOT NULL COMMENT '配置键',
    `config_value` varchar(500) NOT NULL DEFAULT '' COMMENT '配置值',
    `operator` int(11) unsigned DEFAULT NULL COMMENT '最后修改人ID',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_key` (`config_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='通用配置';

CREATE TABLE IF NOT EXISTS `media_file` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `stored_name` varchar(64) NOT NULL COMMENT '服务端生成的存储文件名',
    `original_name` varchar(128) NOT NULL COMMENT '原始文件名，仅用于展示',
    `content_type` varchar(64) NOT NULL COMMENT '文件类型',
    `file_size` bigint NOT NULL COMMENT '文件大小（字节）',
    `uploader_id` int(11) unsigned NOT NULL COMMENT '上传人ID',
    `upload_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '上传时间',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_stored_name` (`stored_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='媒体文件';

-- -------------------------------------------------------------
-- 论文与 AI 模块
-- -------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `thesis_project` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '所属用户ID',
    `name` varchar(100) NOT NULL COMMENT '项目名称',
    `role_name` varchar(64) NOT NULL DEFAULT '' COMMENT '担任角色',
    `period` varchar(64) NOT NULL DEFAULT '' COMMENT '项目周期',
    `summary` varchar(3000) NOT NULL DEFAULT '' COMMENT '项目背景与职责',
    `edit_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '最近编辑时间',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`),
    KEY `idx_user` (`user_id`, `edit_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='论文项目背景';

CREATE TABLE IF NOT EXISTS `thesis` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '所属用户ID',
    `project_id` int(11) unsigned DEFAULT NULL COMMENT '关联项目ID',
    `title` varchar(128) NOT NULL COMMENT '论文题目',
    `summary` varchar(1000) NOT NULL DEFAULT '' COMMENT '摘要',
    `content` mediumtext NOT NULL COMMENT '正文，纯文本',
    `word_count` int(11) NOT NULL DEFAULT '0' COMMENT '正文字数',
    `status` tinyint(4) NOT NULL DEFAULT '0' COMMENT '状态：0-草稿 1-待批阅 2-已批阅',
    `revision` int(11) NOT NULL DEFAULT '0' COMMENT '提交次数，用于识别过期的阅卷建议',
    `edit_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '最近编辑时间',
    `submit_time` datetime DEFAULT NULL COMMENT '提交时间',
    `score` int(11) DEFAULT NULL COMMENT '批阅得分（0-100）',
    `review_comment` varchar(3000) NOT NULL DEFAULT '' COMMENT '批阅意见',
    `reviewer_id` int(11) unsigned DEFAULT NULL COMMENT '批阅人ID',
    `review_time` datetime DEFAULT NULL COMMENT '批阅时间',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`),
    KEY `idx_user` (`user_id`, `edit_time`),
    KEY `idx_status` (`status`, `submit_time`),
    KEY `idx_project` (`project_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='论文';

CREATE TABLE IF NOT EXISTS `ai_model` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `name` varchar(64) NOT NULL COMMENT '展示名称',
    `model_code` varchar(128) NOT NULL COMMENT '服务商的模型标识',
    `description` varchar(200) NOT NULL DEFAULT '' COMMENT '说明',
    `temperature` decimal(3,2) NOT NULL DEFAULT '0.70' COMMENT '采样温度 0-2',
    `max_tokens` int(11) NOT NULL DEFAULT '1024' COMMENT '单次回复最大 token 数',
    `points_cost` int(11) NOT NULL DEFAULT '1' COMMENT '每轮对话扣减的积分，0 表示免费',
    `status` tinyint(4) NOT NULL DEFAULT '0' COMMENT '状态：0-未发布，1-已发布',
    `order_num` int(11) NOT NULL DEFAULT '999' COMMENT '顺序号,升序排序',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='AI 模型配置（不含密钥）';

CREATE TABLE IF NOT EXISTS `ai_prompt` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `name` varchar(64) NOT NULL COMMENT '模板名称',
    `scene` varchar(16) NOT NULL COMMENT '使用场景：chat-对话 grading-阅卷',
    `description` varchar(200) NOT NULL DEFAULT '' COMMENT '说明',
    `content` varchar(4000) NOT NULL COMMENT '系统提示词',
    `status` tinyint(4) NOT NULL DEFAULT '0' COMMENT '状态：0-未发布，1-已发布',
    `order_num` int(11) NOT NULL DEFAULT '999' COMMENT '顺序号,升序排序',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='AI Prompt 模板';

CREATE TABLE IF NOT EXISTS `ai_skill` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `name` varchar(64) NOT NULL COMMENT '技能名称',
    `description` varchar(200) NOT NULL DEFAULT '' COMMENT '说明',
    `prompt_id` int(11) unsigned NOT NULL COMMENT 'Prompt 模板ID',
    `model_id` int(11) unsigned DEFAULT NULL COMMENT '指定模型ID，为空时由用户选择',
    `placeholder` varchar(200) NOT NULL DEFAULT '' COMMENT '输入提示',
    `access_level` tinyint(4) NOT NULL DEFAULT '0' COMMENT '权限：0-登录 1-VIP 2-SVIP',
    `need_context` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否需要先选上下文：0-可直接新建 1-需上下文',
    `example_query` varchar(200) NOT NULL DEFAULT '' COMMENT '示例问句',
    `status` tinyint(4) NOT NULL DEFAULT '0' COMMENT '状态：0-未发布，1-已发布',
    `order_num` int(11) NOT NULL DEFAULT '999' COMMENT '顺序号,升序排序',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`),
    KEY `idx_prompt` (`prompt_id`),
    KEY `idx_model` (`model_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='AI 技能';

CREATE TABLE IF NOT EXISTS `ai_chat` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '所属用户ID',
    `title` varchar(64) NOT NULL COMMENT '对话标题',
    `skill_id` int(11) unsigned DEFAULT NULL COMMENT '技能ID',
    `model_id` int(11) unsigned DEFAULT NULL COMMENT '模型ID',
    `last_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '最近对话时间',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`),
    KEY `idx_user` (`user_id`, `last_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='AI 对话';

CREATE TABLE IF NOT EXISTS `ai_chat_message` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `chat_id` int(11) unsigned NOT NULL COMMENT '对话ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '所属用户ID',
    `role` varchar(16) NOT NULL COMMENT '角色：user / assistant',
    `content` mediumtext NOT NULL COMMENT '消息内容，纯文本',
    `send_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '发送时间',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`),
    KEY `idx_chat` (`chat_id`),
    KEY `idx_user_time` (`user_id`, `send_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='AI 对话消息';

CREATE TABLE IF NOT EXISTS `ai_grading` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `thesis_id` int(11) unsigned NOT NULL COMMENT '论文ID',
    `revision` int(11) NOT NULL DEFAULT '0' COMMENT '对应的论文提交次数',
    `model_name` varchar(64) NOT NULL DEFAULT '' COMMENT '使用的模型',
    `prompt_name` varchar(64) NOT NULL DEFAULT '' COMMENT '使用的 Prompt',
    `suggested_score` int(11) NOT NULL DEFAULT '0' COMMENT 'AI 建议得分',
    `suggested_comment` varchar(3000) NOT NULL DEFAULT '' COMMENT 'AI 建议评语',
    `status` tinyint(4) NOT NULL DEFAULT '0' COMMENT '状态：0-待审核 1-已通过 2-已驳回 3-已失效',
    `final_score` int(11) DEFAULT NULL COMMENT '审核后得分',
    `final_comment` varchar(3000) NOT NULL DEFAULT '' COMMENT '审核后评语',
    `audit_note` varchar(500) NOT NULL DEFAULT '' COMMENT '审核备注',
    `creator_id` int(11) unsigned DEFAULT NULL COMMENT '发起人ID',
    `auditor_id` int(11) unsigned DEFAULT NULL COMMENT '审核人ID',
    `generate_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '生成时间',
    `audit_time` datetime DEFAULT NULL COMMENT '审核时间',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_thesis` (`thesis_id`, `status`),
    KEY `idx_status` (`status`, `generate_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='AI 阅卷建议与审核';
