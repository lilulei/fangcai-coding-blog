-- 初始化脚本，可重复执行。空库和已有库都可以导入。
-- 已存在的表、索引和基础数据跳过；缺少的表、列和索引补上。
-- 不删除、不改写已有业务数据。重复执行不报错，也不插入重复行。
-- 内容：当前全部表结构，以及菜单、角色、角色菜单、友链分类和五个正式训练营。
-- 用法：先建库，再执行
--   mysql -uroot -p --default-character-set=utf8mb4 fangcai_blog < upgrade/init.sql
-- 超级管理员账号由后端首次启动时创建，不写在本脚本里。
-- 若该账号已存在，本脚本给它补上超级管理员和未过期会员。可重复执行：不插入重复角色，不把已有更长的会员期改短。

SET NAMES utf8mb4;

SET FOREIGN_KEY_CHECKS = 0;


-- dev_tohero_blog.article definition

CREATE TABLE IF NOT EXISTS `article` (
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
                           `exam_subject` varchar(32) NOT NULL DEFAULT '' COMMENT '考试科目，空表示未归属',
    `data_source` varchar(32) NOT NULL DEFAULT '' COMMENT '数据来源编码，空表示未标记',
                           PRIMARY KEY (`id`),
                           KEY `idx_title` (`title`)
) ENGINE=InnoDB AUTO_INCREMENT=73 DEFAULT CHARSET=utf8mb4 COMMENT='文章表';


-- dev_tohero_blog.article_detail definition

CREATE TABLE IF NOT EXISTS `article_detail` (
                                  `article_id` int(10) unsigned NOT NULL COMMENT '文章ID',
                                  `content_md` longtext COMMENT '文章内容 markdown 格式',
                                  `content` longtext COMMENT '文章内容',
                                  `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                                  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                                  `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
                                  PRIMARY KEY (`article_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='文章详情表';


-- dev_tohero_blog.article_template definition

CREATE TABLE IF NOT EXISTS `article_template` (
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

CREATE TABLE IF NOT EXISTS `config_wechat` (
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

CREATE TABLE IF NOT EXISTS `course` (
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
    `data_source` varchar(32) NOT NULL DEFAULT '' COMMENT '数据来源编码，空表示未标记',
                          PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COMMENT='文章教程';


-- dev_tohero_blog.course_detail definition

CREATE TABLE IF NOT EXISTS `course_detail` (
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

CREATE TABLE IF NOT EXISTS `log_record` (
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

CREATE TABLE IF NOT EXISTS `menu` (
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

CREATE TABLE IF NOT EXISTS `role` (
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

CREATE TABLE IF NOT EXISTS `role_menu` (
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

CREATE TABLE IF NOT EXISTS `user` (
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

CREATE TABLE IF NOT EXISTS `user_role` (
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

CREATE TABLE IF NOT EXISTS `website` (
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
    `data_source` varchar(32) NOT NULL DEFAULT '' COMMENT '数据来源编码，空表示未标记',
                           PRIMARY KEY (`id`),
                           KEY `idx_cateId` (`cate_id`)
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COMMENT='资源站点信息';


-- dev_tohero_blog.website_cate definition

CREATE TABLE IF NOT EXISTS `website_cate` (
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

CREATE TABLE IF NOT EXISTS `paper` (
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
    `data_source` varchar(32) NOT NULL DEFAULT '' COMMENT '数据来源编码，空表示未标记',
                         PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='试卷表';


-- dev_tohero_blog.paper_cate definition

CREATE TABLE IF NOT EXISTS `paper_cate` (
                              `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
                              `name` varchar(32) NOT NULL COMMENT '分类名称',
                              `order_num` int(11) unsigned NOT NULL DEFAULT '999' COMMENT '顺序号,升序排序',
                              `exam_date` date DEFAULT NULL COMMENT '考试日期，用于倒计时',
                              `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                              `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                              `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    `data_source` varchar(32) NOT NULL DEFAULT '' COMMENT '数据来源编码，空表示未标记',
                              PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='试卷分类表';


-- dev_tohero_blog.paper_question definition

CREATE TABLE IF NOT EXISTS `paper_question` (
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

CREATE TABLE IF NOT EXISTS `question` (
                            `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
                            `name` varchar(128) NOT NULL COMMENT '题目名称',
                            `intro` longtext COMMENT '题目介绍',
                            `answer` longtext COMMENT '答案',
                            `analysis` longtext COMMENT '解析',
                            `question_type` tinyint(4) NOT NULL DEFAULT '0' COMMENT '题型：0-问答 1-单选 2-多选',
                            `choice_options` text COMMENT '选择题选项，JSON 字符串数组，依次对应 A、B、C…',
                            `choice_answer` varchar(32) DEFAULT NULL COMMENT '选择题正确答案，如 A 或 A,C',
                            `knowledge_point` varchar(64) NOT NULL DEFAULT '' COMMENT '知识点，用于成绩报告分析',
                            `exam_subject` varchar(32) NOT NULL DEFAULT '' COMMENT '考试科目，空表示未归属',
                            `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                            `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
                            `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
                            `read_ct` int(11) unsigned NOT NULL DEFAULT '0' COMMENT '阅读数',
    `data_source` varchar(32) NOT NULL DEFAULT '' COMMENT '数据来源编码，空表示未标记',
                            PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='题目表';


-- VIP兑换Token表
CREATE TABLE IF NOT EXISTS `vip_token` (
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
CREATE TABLE IF NOT EXISTS `vip_exchange_record` (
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
    `data_source` varchar(32) NOT NULL DEFAULT '' COMMENT '数据来源编码，空表示未标记',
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
    `audio_url` varchar(255) NOT NULL DEFAULT '' COMMENT '讲解音频地址，空表示没有音频',
    `paper_id` int(11) unsigned DEFAULT NULL COMMENT '配套练习试卷，空表示暂无题目',
    `status` tinyint(4) NOT NULL DEFAULT '0' COMMENT '状态：0-未发布，1-已发布',
    `order_num` int(11) unsigned NOT NULL DEFAULT '999' COMMENT '顺序号,升序排序',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    `data_source` varchar(32) NOT NULL DEFAULT '' COMMENT '数据来源编码，空表示未标记',
    PRIMARY KEY (`id`),
    KEY `idx_bootcamp` (`bootcamp_id`, `order_num`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='知识卡片';

CREATE TABLE IF NOT EXISTS `learn_card_article` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `learn_card_id` int(11) unsigned NOT NULL COMMENT '知识卡片ID',
    `article_id` int(11) unsigned NOT NULL COMMENT '教程文章ID',
    `order_num` int(11) unsigned NOT NULL DEFAULT '1' COMMENT '卡片内顺序，升序',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_card_article` (`learn_card_id`, `article_id`),
    KEY `idx_card` (`learn_card_id`, `order_num`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='知识卡片关联的教程文章';

CREATE TABLE IF NOT EXISTS `learn_article_record` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '用户ID',
    `bootcamp_id` int(11) unsigned NOT NULL COMMENT '训练营ID',
    `learn_card_id` int(11) unsigned NOT NULL COMMENT '知识卡片ID',
    `article_id` int(11) unsigned NOT NULL COMMENT '教程文章ID',
    `learned` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否学完：0-否，1-是',
    `learned_time` datetime DEFAULT NULL COMMENT '学完时间',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_card_article` (`user_id`, `learn_card_id`, `article_id`),
    KEY `idx_user_card` (`user_id`, `learn_card_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学习卡片下属文章的学习进度';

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
    `exam_subject` varchar(32) NOT NULL DEFAULT '' COMMENT '考试科目，空表示未归属',
    `order_num` int(11) unsigned NOT NULL DEFAULT '999' COMMENT '顺序号,升序排序',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    `data_source` varchar(32) NOT NULL DEFAULT '' COMMENT '数据来源编码，空表示未标记',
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
    `target_type` tinyint(4) NOT NULL DEFAULT '1' COMMENT '对象类型：1-文章 2-知识卡片 3-题目 4-AI会话 5-AI回复',
    `target_id` int(11) unsigned NOT NULL COMMENT '对象ID',
    `favorite_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '收藏时间',
    `remark` varchar(200) NOT NULL DEFAULT '' COMMENT '收藏备注，选填，最多 200 字',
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
    `data_source` varchar(32) NOT NULL DEFAULT '' COMMENT '数据来源编码，空表示未标记',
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
    `storage_type` varchar(16) NOT NULL DEFAULT 'local' COMMENT '存储位置：local、minio 或 oss',
    `original_name` varchar(128) NOT NULL COMMENT '原始文件名，仅用于展示',
    `content_type` varchar(128) NOT NULL COMMENT '文件类型',
    `file_size` bigint NOT NULL COMMENT '文件大小（字节）',
    `uploader_id` int(11) unsigned NOT NULL COMMENT '上传人ID',
    `upload_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '上传时间',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_stored_name` (`stored_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='媒体文件';

CREATE TABLE IF NOT EXISTS `media_file_ref` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `media_file_id` int(11) unsigned NOT NULL COMMENT '媒体文件ID',
    `owner_type` varchar(16) NOT NULL COMMENT '引用方类型：article、question 或 bootcamp',
    `owner_id` int(11) unsigned NOT NULL COMMENT '引用方ID',
    `field` varchar(32) NOT NULL DEFAULT '' COMMENT '引用位置：contentMd、picture、intro、answer 或 analysis',
    `owner_title` varchar(128) NOT NULL DEFAULT '' COMMENT '引用方标题',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_media_owner_field` (`media_file_id`, `owner_type`, `owner_id`, `field`),
    KEY `idx_owner` (`owner_type`, `owner_id`),
    KEY `idx_media` (`media_file_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='媒体文件引用';

-- -------------------------------------------------------------
-- 论文与 AI 模块
-- -------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `thesis_project` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id` int(11) unsigned NOT NULL COMMENT '所属用户ID',
    `name` varchar(100) NOT NULL COMMENT '项目名称',
    `role_name` varchar(64) NOT NULL DEFAULT '' COMMENT '担任角色',
    `period` varchar(64) NOT NULL DEFAULT '' COMMENT '项目周期',
    `summary` mediumtext NOT NULL COMMENT '项目背景与职责',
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
    `entry_hint` varchar(200) NOT NULL DEFAULT '' COMMENT '场景页入口提示',
    `context_kind` varchar(16) NOT NULL DEFAULT 'none' COMMENT '上下文类型：none / article / project / question / thesis',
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
    `context_payload` varchar(500) NOT NULL DEFAULT '' COMMENT '场景上下文，JSON',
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
    `think_seconds` int(11) DEFAULT NULL COMMENT '助手回复的思考用时，秒',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`),
    KEY `idx_chat` (`chat_id`),
    KEY `idx_user_time` (`user_id`, `send_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='AI 对话消息';

CREATE TABLE IF NOT EXISTS `ai_reply_template` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `name` varchar(64) NOT NULL COMMENT '模板名称',
    `code` varchar(32) NOT NULL COMMENT '模板编码，发送结果里的 template',
    `description` varchar(200) NOT NULL DEFAULT '' COMMENT '说明',
    `content` varchar(4000) NOT NULL COMMENT '回复结构模板，不含具体题目',
    `status` tinyint(4) NOT NULL DEFAULT '0' COMMENT '状态：0-未发布，1-已发布',
    `order_num` int(11) NOT NULL DEFAULT '999' COMMENT '顺序号,升序排序',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`),
    KEY `idx_code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='解题助手回复模板';

CREATE TABLE IF NOT EXISTS `ai_reply_trigger` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `name` varchar(64) NOT NULL COMMENT '规则名称',
    `template_id` int(11) unsigned NOT NULL COMMENT '命中后使用的回复模板',
    `match_mode` varchar(32) NOT NULL COMMENT 'keyword-关键字 explain_current-请求讲解当前题',
    `rule_text` varchar(2000) NOT NULL COMMENT '关键字，或讲解当前题的说法清单',
    `description` varchar(200) NOT NULL DEFAULT '' COMMENT '说明',
    `status` tinyint(4) NOT NULL DEFAULT '0' COMMENT '状态：0-未发布，1-已发布',
    `order_num` int(11) NOT NULL DEFAULT '999' COMMENT '顺序号,升序排序，数字越小越先判断',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`),
    KEY `idx_template` (`template_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='解题助手模板触发规则';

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
    `data_source` varchar(32) NOT NULL DEFAULT '' COMMENT '数据来源编码，空表示未标记',
    PRIMARY KEY (`id`),
    KEY `idx_thesis` (`thesis_id`, `status`),
    KEY `idx_status` (`status`, `generate_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='AI 阅卷建议与审核';


-- -------------------------------------------------------------
-- 已有表补齐缺少的列和索引。列或索引已存在时跳过，不改已有数据。
-- -------------------------------------------------------------
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'article' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `article` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'article' AND COLUMN_NAME = 'user_id') = 0, 'ALTER TABLE `article` ADD COLUMN `user_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''用户ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'article' AND COLUMN_NAME = 'title') = 0, 'ALTER TABLE `article` ADD COLUMN `title` varchar(128) NOT NULL DEFAULT '''' COMMENT ''文章标题''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'article' AND COLUMN_NAME = 'picture') = 0, 'ALTER TABLE `article` ADD COLUMN `picture` varchar(255) NOT NULL DEFAULT '''' COMMENT ''文章头图''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'article' AND COLUMN_NAME = 'summary') = 0, 'ALTER TABLE `article` ADD COLUMN `summary` varchar(300) NOT NULL DEFAULT '''' COMMENT ''文章摘要''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'article' AND COLUMN_NAME = 'template_id') = 0, 'ALTER TABLE `article` ADD COLUMN `template_id` int(10) unsigned DEFAULT NULL COMMENT ''开头 模板id''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'article' AND COLUMN_NAME = 'read_limit_ratio') = 0, 'ALTER TABLE `article` ADD COLUMN `read_limit_ratio` tinyint(1) unsigned DEFAULT NULL COMMENT ''可直接阅读的限制比例 百分制，按行数计算''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'article' AND COLUMN_NAME = 'limit_type') = 0, 'ALTER TABLE `article` ADD COLUMN `limit_type` tinyint(1) unsigned NOT NULL DEFAULT ''0'' COMMENT ''阅读限制类型 0-不限制 1-需登录 2-需vip''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'article' AND COLUMN_NAME = 'status') = 0, 'ALTER TABLE `article` ADD COLUMN `status` tinyint(4) NOT NULL DEFAULT ''0'' COMMENT ''状态：0-未发布，1-已发布''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'article' AND COLUMN_NAME = 'order_num') = 0, 'ALTER TABLE `article` ADD COLUMN `order_num` int(11) unsigned NOT NULL DEFAULT ''999'' COMMENT ''顺序号,升序排序''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'article' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `article` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'article' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `article` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'article' AND COLUMN_NAME = 'is_deleted') = 0, 'ALTER TABLE `article` ADD COLUMN `is_deleted` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''删除状态，0未删除，1删除''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'article' AND COLUMN_NAME = 'read_ct') = 0, 'ALTER TABLE `article` ADD COLUMN `read_ct` int(11) unsigned NOT NULL DEFAULT ''0'' COMMENT ''阅读数''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'article_detail' AND COLUMN_NAME = 'article_id') = 0, 'ALTER TABLE `article_detail` ADD COLUMN `article_id` int(10) unsigned NOT NULL DEFAULT 0 COMMENT ''文章ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'article_detail' AND COLUMN_NAME = 'content_md') = 0, 'ALTER TABLE `article_detail` ADD COLUMN `content_md` longtext COMMENT ''文章内容 markdown 格式''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'article_detail' AND COLUMN_NAME = 'content') = 0, 'ALTER TABLE `article_detail` ADD COLUMN `content` longtext COMMENT ''文章内容''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'article_detail' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `article_detail` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'article_detail' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `article_detail` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'article_detail' AND COLUMN_NAME = 'is_deleted') = 0, 'ALTER TABLE `article_detail` ADD COLUMN `is_deleted` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''删除状态，0未删除，1删除''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'article_template' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `article_template` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'article_template' AND COLUMN_NAME = 'user_id') = 0, 'ALTER TABLE `article_template` ADD COLUMN `user_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''用户ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'article_template' AND COLUMN_NAME = 'title') = 0, 'ALTER TABLE `article_template` ADD COLUMN `title` varchar(128) NOT NULL DEFAULT '''' COMMENT ''标题''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'article_template' AND COLUMN_NAME = 'header_content_md') = 0, 'ALTER TABLE `article_template` ADD COLUMN `header_content_md` longtext COMMENT ''头 内容 markdown 格式''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'article_template' AND COLUMN_NAME = 'footer_content_md') = 0, 'ALTER TABLE `article_template` ADD COLUMN `footer_content_md` longtext COMMENT ''尾 内容 markdown 格式''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'article_template' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `article_template` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'article_template' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `article_template` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'article_template' AND COLUMN_NAME = 'is_deleted') = 0, 'ALTER TABLE `article_template` ADD COLUMN `is_deleted` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''删除状态，0未删除，1删除''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'config_wechat' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `config_wechat` ADD COLUMN `id` int(11) NOT NULL AUTO_INCREMENT', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'config_wechat' AND COLUMN_NAME = 'name') = 0, 'ALTER TABLE `config_wechat` ADD COLUMN `name` varchar(64) COLLATE utf8mb4_bin NOT NULL DEFAULT '''' COMMENT ''名称''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'config_wechat' AND COLUMN_NAME = 'msg_type') = 0, 'ALTER TABLE `config_wechat` ADD COLUMN `msg_type` tinyint(1) unsigned NOT NULL DEFAULT ''1'' COMMENT ''消息类型 1-文本 2-图片''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'config_wechat' AND COLUMN_NAME = 'key_str') = 0, 'ALTER TABLE `config_wechat` ADD COLUMN `key_str` varchar(64) COLLATE utf8mb4_bin NOT NULL DEFAULT '''' COMMENT ''关键字''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'config_wechat' AND COLUMN_NAME = 'msg_value') = 0, 'ALTER TABLE `config_wechat` ADD COLUMN `msg_value` varchar(1255) COLLATE utf8mb4_bin DEFAULT NULL COMMENT ''信息（微信后台限制就是600）''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'config_wechat' AND COLUMN_NAME = 'is_enabled') = 0, 'ALTER TABLE `config_wechat` ADD COLUMN `is_enabled` tinyint(1) NOT NULL DEFAULT ''1'' COMMENT ''是否启用 1-启用 0-停用''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'config_wechat' AND COLUMN_NAME = 'order_num') = 0, 'ALTER TABLE `config_wechat` ADD COLUMN `order_num` int(11) unsigned NOT NULL DEFAULT ''999'' COMMENT ''顺序号,升序排序''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'config_wechat' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `config_wechat` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'config_wechat' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `config_wechat` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'config_wechat' AND COLUMN_NAME = 'is_deleted') = 0, 'ALTER TABLE `config_wechat` ADD COLUMN `is_deleted` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''删除状态，0未删除，1删除''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'course' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `course` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'course' AND COLUMN_NAME = 'user_id') = 0, 'ALTER TABLE `course` ADD COLUMN `user_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''用户ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'course' AND COLUMN_NAME = 'title') = 0, 'ALTER TABLE `course` ADD COLUMN `title` varchar(128) NOT NULL DEFAULT '''' COMMENT ''教程名''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'course' AND COLUMN_NAME = 'video_url') = 0, 'ALTER TABLE `course` ADD COLUMN `video_url` varchar(255) DEFAULT NULL COMMENT ''教程视频链接''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'course' AND COLUMN_NAME = 'picture') = 0, 'ALTER TABLE `course` ADD COLUMN `picture` varchar(255) NOT NULL DEFAULT '''' COMMENT ''教程头图''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'course' AND COLUMN_NAME = 'summary') = 0, 'ALTER TABLE `course` ADD COLUMN `summary` varchar(300) NOT NULL DEFAULT '''' COMMENT ''教程摘要''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'course' AND COLUMN_NAME = 'status') = 0, 'ALTER TABLE `course` ADD COLUMN `status` tinyint(4) NOT NULL DEFAULT ''0'' COMMENT ''状态：0-未发布，1-已发布''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'course' AND COLUMN_NAME = 'order_num') = 0, 'ALTER TABLE `course` ADD COLUMN `order_num` int(11) unsigned NOT NULL DEFAULT ''999'' COMMENT ''顺序号,升序排序''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'course' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `course` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'course' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `course` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'course' AND COLUMN_NAME = 'is_deleted') = 0, 'ALTER TABLE `course` ADD COLUMN `is_deleted` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''删除状态，0未删除，1删除''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'course' AND COLUMN_NAME = 'read_ct') = 0, 'ALTER TABLE `course` ADD COLUMN `read_ct` int(11) unsigned NOT NULL DEFAULT ''0'' COMMENT ''阅读数''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'course_detail' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `course_detail` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'course_detail' AND COLUMN_NAME = 'course_id') = 0, 'ALTER TABLE `course_detail` ADD COLUMN `course_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''文章教程ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'course_detail' AND COLUMN_NAME = 'article_id') = 0, 'ALTER TABLE `course_detail` ADD COLUMN `article_id` int(10) unsigned NOT NULL DEFAULT 0 COMMENT ''文章ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'course_detail' AND COLUMN_NAME = 'article_alias') = 0, 'ALTER TABLE `course_detail` ADD COLUMN `article_alias` varchar(128) NOT NULL DEFAULT '''' COMMENT ''文章别名''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'course_detail' AND COLUMN_NAME = 'order_num') = 0, 'ALTER TABLE `course_detail` ADD COLUMN `order_num` int(11) unsigned NOT NULL DEFAULT ''999'' COMMENT ''顺序号,升序排序''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'course_detail' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `course_detail` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'course_detail' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `course_detail` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'course_detail' AND COLUMN_NAME = 'is_deleted') = 0, 'ALTER TABLE `course_detail` ADD COLUMN `is_deleted` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''删除状态，0未删除，1删除''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'log_record' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `log_record` ADD COLUMN `id` bigint(20) NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'log_record' AND COLUMN_NAME = 'user_id') = 0, 'ALTER TABLE `log_record` ADD COLUMN `user_id` varchar(64) DEFAULT NULL COMMENT ''用户ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'log_record' AND COLUMN_NAME = 'client_id') = 0, 'ALTER TABLE `log_record` ADD COLUMN `client_id` varchar(64) DEFAULT NULL COMMENT ''客户端ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'log_record' AND COLUMN_NAME = 'client_ip') = 0, 'ALTER TABLE `log_record` ADD COLUMN `client_ip` varchar(255) DEFAULT NULL COMMENT ''客户端IP''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'log_record' AND COLUMN_NAME = 'ip_address') = 0, 'ALTER TABLE `log_record` ADD COLUMN `ip_address` varchar(255) DEFAULT NULL COMMENT ''客户端IP归属地''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'log_record' AND COLUMN_NAME = 'log_desc') = 0, 'ALTER TABLE `log_record` ADD COLUMN `log_desc` varchar(255) DEFAULT NULL COMMENT ''描述，示例：阅读文章''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'log_record' AND COLUMN_NAME = 'action_type') = 0, 'ALTER TABLE `log_record` ADD COLUMN `action_type` varchar(255) DEFAULT NULL COMMENT ''行为类型''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'log_record' AND COLUMN_NAME = 'business_flag') = 0, 'ALTER TABLE `log_record` ADD COLUMN `business_flag` varchar(255) DEFAULT NULL COMMENT ''业务标识，由业务自己记录''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'log_record' AND COLUMN_NAME = 'req_uri') = 0, 'ALTER TABLE `log_record` ADD COLUMN `req_uri` varchar(255) DEFAULT NULL COMMENT ''请求的 uri，比如 /admin/article''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'log_record' AND COLUMN_NAME = 'referer') = 0, 'ALTER TABLE `log_record` ADD COLUMN `referer` varchar(255) DEFAULT NULL COMMENT ''请求来源''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'log_record' AND COLUMN_NAME = 'req_method') = 0, 'ALTER TABLE `log_record` ADD COLUMN `req_method` varchar(50) DEFAULT NULL COMMENT ''请求的方法：Post、Get等''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'log_record' AND COLUMN_NAME = 'req_data') = 0, 'ALTER TABLE `log_record` ADD COLUMN `req_data` varchar(1024) DEFAULT NULL COMMENT ''请求参数''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'log_record' AND COLUMN_NAME = 'res_data') = 0, 'ALTER TABLE `log_record` ADD COLUMN `res_data` varchar(1024) DEFAULT NULL COMMENT ''响应参数''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'log_record' AND COLUMN_NAME = 'is_success') = 0, 'ALTER TABLE `log_record` ADD COLUMN `is_success` tinyint(1) DEFAULT NULL COMMENT ''请求是否成功''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'log_record' AND COLUMN_NAME = 'error_msg') = 0, 'ALTER TABLE `log_record` ADD COLUMN `error_msg` varchar(1024) DEFAULT NULL COMMENT ''错误消息''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'log_record' AND COLUMN_NAME = 'cost_time') = 0, 'ALTER TABLE `log_record` ADD COLUMN `cost_time` bigint(20) DEFAULT NULL COMMENT ''耗时时间，单位 ms''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'log_record' AND COLUMN_NAME = 'operate_time') = 0, 'ALTER TABLE `log_record` ADD COLUMN `operate_time` datetime DEFAULT NULL COMMENT ''操作时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'log_record' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `log_record` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'menu' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `menu` ADD COLUMN `id` int(11) NOT NULL AUTO_INCREMENT', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'menu' AND COLUMN_NAME = 'name') = 0, 'ALTER TABLE `menu` ADD COLUMN `name` varchar(64) COLLATE utf8mb4_bin NOT NULL DEFAULT '''' COMMENT ''菜单名''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'menu' AND COLUMN_NAME = 'menu_type') = 0, 'ALTER TABLE `menu` ADD COLUMN `menu_type` tinyint(1) NOT NULL DEFAULT 0 COMMENT ''菜单类型 1-目录 2-页面 3-按钮''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'menu' AND COLUMN_NAME = 'order_num') = 0, 'ALTER TABLE `menu` ADD COLUMN `order_num` int(11) unsigned NOT NULL DEFAULT ''999'' COMMENT ''顺序号,升序排序''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'menu' AND COLUMN_NAME = 'route_key') = 0, 'ALTER TABLE `menu` ADD COLUMN `route_key` varchar(64) COLLATE utf8mb4_bin DEFAULT NULL COMMENT ''路由地址''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'menu' AND COLUMN_NAME = 'menu_key') = 0, 'ALTER TABLE `menu` ADD COLUMN `menu_key` varchar(64) COLLATE utf8mb4_bin DEFAULT NULL COMMENT ''菜单 key''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'menu' AND COLUMN_NAME = 'auth_code_list') = 0, 'ALTER TABLE `menu` ADD COLUMN `auth_code_list` json DEFAULT NULL COMMENT ''权限码集合''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'menu' AND COLUMN_NAME = 'is_enabled') = 0, 'ALTER TABLE `menu` ADD COLUMN `is_enabled` tinyint(1) NOT NULL DEFAULT ''1'' COMMENT ''是否启用 1-启用 0-停用''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'menu' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `menu` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'menu' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `menu` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'menu' AND COLUMN_NAME = 'operator') = 0, 'ALTER TABLE `menu` ADD COLUMN `operator` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''操作者-用户ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'menu' AND COLUMN_NAME = 'is_uk_deleted') = 0, 'ALTER TABLE `menu` ADD COLUMN `is_uk_deleted` bigint(20) unsigned NOT NULL DEFAULT ''0'' COMMENT ''删除状态，0未删除，其他-删除''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'role' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `role` ADD COLUMN `id` int(11) NOT NULL AUTO_INCREMENT', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'role' AND COLUMN_NAME = 'name') = 0, 'ALTER TABLE `role` ADD COLUMN `name` varchar(32) COLLATE utf8mb4_bin NOT NULL DEFAULT '''' COMMENT ''角色名''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'role' AND COLUMN_NAME = 'order_num') = 0, 'ALTER TABLE `role` ADD COLUMN `order_num` int(11) unsigned NOT NULL DEFAULT ''999'' COMMENT ''顺序号,升序排序''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'role' AND COLUMN_NAME = 'is_enabled') = 0, 'ALTER TABLE `role` ADD COLUMN `is_enabled` tinyint(1) NOT NULL DEFAULT ''1'' COMMENT ''是否启用 1-启用 0-停用''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'role' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `role` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'role' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `role` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'role' AND COLUMN_NAME = 'operator') = 0, 'ALTER TABLE `role` ADD COLUMN `operator` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''操作者-用户ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'role' AND COLUMN_NAME = 'is_uk_deleted') = 0, 'ALTER TABLE `role` ADD COLUMN `is_uk_deleted` bigint(20) unsigned NOT NULL DEFAULT ''0'' COMMENT ''删除状态，0未删除，其他-删除''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'role_menu' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `role_menu` ADD COLUMN `id` int(11) NOT NULL AUTO_INCREMENT', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'role_menu' AND COLUMN_NAME = 'role_id') = 0, 'ALTER TABLE `role_menu` ADD COLUMN `role_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''角色 id''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'role_menu' AND COLUMN_NAME = 'menu_id') = 0, 'ALTER TABLE `role_menu` ADD COLUMN `menu_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''菜单 id''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'role_menu' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `role_menu` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'role_menu' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `role_menu` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'role_menu' AND COLUMN_NAME = 'operator') = 0, 'ALTER TABLE `role_menu` ADD COLUMN `operator` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''操作者-用户ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'role_menu' AND COLUMN_NAME = 'is_deleted') = 0, 'ALTER TABLE `role_menu` ADD COLUMN `is_deleted` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''删除状态，0未删除，1删除''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `user` ADD COLUMN `id` int(11) NOT NULL AUTO_INCREMENT', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user' AND COLUMN_NAME = 'login_name') = 0, 'ALTER TABLE `user` ADD COLUMN `login_name` varchar(64) COLLATE utf8mb4_bin NOT NULL DEFAULT '''' COMMENT ''登录名''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user' AND COLUMN_NAME = 'wx_open_id') = 0, 'ALTER TABLE `user` ADD COLUMN `wx_open_id` varchar(64) COLLATE utf8mb4_bin NOT NULL DEFAULT '''' COMMENT ''微信-用户唯一标识''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user' AND COLUMN_NAME = 'email') = 0, 'ALTER TABLE `user` ADD COLUMN `email` varchar(64) COLLATE utf8mb4_bin DEFAULT NULL COMMENT ''邮箱''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user' AND COLUMN_NAME = 'nick_name') = 0, 'ALTER TABLE `user` ADD COLUMN `nick_name` varchar(64) COLLATE utf8mb4_bin NOT NULL DEFAULT '''' COMMENT ''昵称''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user' AND COLUMN_NAME = 'avatar') = 0, 'ALTER TABLE `user` ADD COLUMN `avatar` varchar(255) COLLATE utf8mb4_bin DEFAULT NULL COMMENT ''头像 附件ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user' AND COLUMN_NAME = 'avatar_str') = 0, 'ALTER TABLE `user` ADD COLUMN `avatar_str` varchar(32) COLLATE utf8mb4_bin DEFAULT '''' COMMENT ''头像文字，优先级低于头像图片''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user' AND COLUMN_NAME = 'password') = 0, 'ALTER TABLE `user` ADD COLUMN `password` varchar(128) COLLATE utf8mb4_bin NOT NULL DEFAULT '''' COMMENT ''密码''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user' AND COLUMN_NAME = 'is_enabled') = 0, 'ALTER TABLE `user` ADD COLUMN `is_enabled` tinyint(1) NOT NULL DEFAULT ''1'' COMMENT ''是否启用 1-启用 0-停用''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user' AND COLUMN_NAME = 'vip_end_time') = 0, 'ALTER TABLE `user` ADD COLUMN `vip_end_time` datetime DEFAULT NULL COMMENT ''vip 到期时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `user` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `user` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user' AND COLUMN_NAME = 'is_deleted') = 0, 'ALTER TABLE `user` ADD COLUMN `is_deleted` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''删除状态，0未删除，1删除''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_role' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `user_role` ADD COLUMN `id` int(11) NOT NULL AUTO_INCREMENT', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_role' AND COLUMN_NAME = 'user_id') = 0, 'ALTER TABLE `user_role` ADD COLUMN `user_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''用户 id''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_role' AND COLUMN_NAME = 'role_id') = 0, 'ALTER TABLE `user_role` ADD COLUMN `role_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''角色 id''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_role' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `user_role` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_role' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `user_role` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_role' AND COLUMN_NAME = 'operator') = 0, 'ALTER TABLE `user_role` ADD COLUMN `operator` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''操作者-用户ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_role' AND COLUMN_NAME = 'is_deleted') = 0, 'ALTER TABLE `user_role` ADD COLUMN `is_deleted` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''删除状态，0未删除，1删除''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'website' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `website` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'website' AND COLUMN_NAME = 'user_id') = 0, 'ALTER TABLE `website` ADD COLUMN `user_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''用户ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'website' AND COLUMN_NAME = 'cate_id') = 0, 'ALTER TABLE `website` ADD COLUMN `cate_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''分类id''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'website' AND COLUMN_NAME = 'title') = 0, 'ALTER TABLE `website` ADD COLUMN `title` varchar(128) NOT NULL DEFAULT '''' COMMENT ''标题''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'website' AND COLUMN_NAME = 'web_url') = 0, 'ALTER TABLE `website` ADD COLUMN `web_url` varchar(128) NOT NULL DEFAULT '''' COMMENT ''站点地址''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'website' AND COLUMN_NAME = 'picture') = 0, 'ALTER TABLE `website` ADD COLUMN `picture` varchar(255) NOT NULL DEFAULT '''' COMMENT ''头图''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'website' AND COLUMN_NAME = 'author') = 0, 'ALTER TABLE `website` ADD COLUMN `author` varchar(64) NOT NULL DEFAULT '''' COMMENT ''作者''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'website' AND COLUMN_NAME = 'author_intro') = 0, 'ALTER TABLE `website` ADD COLUMN `author_intro` varchar(500) DEFAULT '''' COMMENT ''作者简介''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'website' AND COLUMN_NAME = 'intro') = 0, 'ALTER TABLE `website` ADD COLUMN `intro` varchar(300) NOT NULL DEFAULT '''' COMMENT ''简介''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'website' AND COLUMN_NAME = 'bright_spot') = 0, 'ALTER TABLE `website` ADD COLUMN `bright_spot` varchar(300) NOT NULL DEFAULT '''' COMMENT ''亮点''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'website' AND COLUMN_NAME = 'read_ct') = 0, 'ALTER TABLE `website` ADD COLUMN `read_ct` int(11) unsigned NOT NULL DEFAULT ''0'' COMMENT ''阅读数''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'website' AND COLUMN_NAME = 'status') = 0, 'ALTER TABLE `website` ADD COLUMN `status` tinyint(4) NOT NULL DEFAULT ''0'' COMMENT ''状态：0-未发布，1-已发布''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'website' AND COLUMN_NAME = 'order_num') = 0, 'ALTER TABLE `website` ADD COLUMN `order_num` int(11) unsigned NOT NULL DEFAULT ''999'' COMMENT ''顺序号,升序排序''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'website' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `website` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'website' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `website` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'website' AND COLUMN_NAME = 'is_deleted') = 0, 'ALTER TABLE `website` ADD COLUMN `is_deleted` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''删除状态，0未删除，1删除''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'website_cate' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `website_cate` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'website_cate' AND COLUMN_NAME = 'user_id') = 0, 'ALTER TABLE `website_cate` ADD COLUMN `user_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''用户ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'website_cate' AND COLUMN_NAME = 'name') = 0, 'ALTER TABLE `website_cate` ADD COLUMN `name` varchar(128) NOT NULL DEFAULT '''' COMMENT ''分类名''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'website_cate' AND COLUMN_NAME = 'order_num') = 0, 'ALTER TABLE `website_cate` ADD COLUMN `order_num` int(11) unsigned NOT NULL DEFAULT ''999'' COMMENT ''顺序号,升序排序''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'website_cate' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `website_cate` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'website_cate' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `website_cate` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'website_cate' AND COLUMN_NAME = 'is_deleted') = 0, 'ALTER TABLE `website_cate` ADD COLUMN `is_deleted` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''删除状态，0未删除，1删除''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'paper' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `paper` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'paper' AND COLUMN_NAME = 'paper_cate_id') = 0, 'ALTER TABLE `paper` ADD COLUMN `paper_cate_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''试卷分类ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'paper' AND COLUMN_NAME = 'paper_type') = 0, 'ALTER TABLE `paper` ADD COLUMN `paper_type` tinyint(4) NOT NULL DEFAULT ''1'' COMMENT ''试卷类型：1-综合知识 2-案例真题 3-论文真题 4-专题分类''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'paper' AND COLUMN_NAME = 'name') = 0, 'ALTER TABLE `paper` ADD COLUMN `name` varchar(128) NOT NULL DEFAULT '''' COMMENT ''试卷名称''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'paper' AND COLUMN_NAME = 'order_num') = 0, 'ALTER TABLE `paper` ADD COLUMN `order_num` int(11) unsigned NOT NULL DEFAULT ''999'' COMMENT ''顺序号,升序排序''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'paper' AND COLUMN_NAME = 'question_total') = 0, 'ALTER TABLE `paper` ADD COLUMN `question_total` int(11) DEFAULT ''0'' COMMENT ''题目总数''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'paper' AND COLUMN_NAME = 'status') = 0, 'ALTER TABLE `paper` ADD COLUMN `status` tinyint(4) NOT NULL DEFAULT ''0'' COMMENT ''状态：0-未发布，1-已发布''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'paper' AND COLUMN_NAME = 'read_ct') = 0, 'ALTER TABLE `paper` ADD COLUMN `read_ct` int(11) unsigned NOT NULL DEFAULT ''0'' COMMENT ''阅读数''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'paper' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `paper` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'paper' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `paper` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'paper' AND COLUMN_NAME = 'is_deleted') = 0, 'ALTER TABLE `paper` ADD COLUMN `is_deleted` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''删除状态，0未删除，1删除''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'paper_cate' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `paper_cate` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'paper_cate' AND COLUMN_NAME = 'name') = 0, 'ALTER TABLE `paper_cate` ADD COLUMN `name` varchar(32) NOT NULL DEFAULT '''' COMMENT ''分类名称''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'paper_cate' AND COLUMN_NAME = 'order_num') = 0, 'ALTER TABLE `paper_cate` ADD COLUMN `order_num` int(11) unsigned NOT NULL DEFAULT ''999'' COMMENT ''顺序号,升序排序''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'paper_cate' AND COLUMN_NAME = 'exam_date') = 0, 'ALTER TABLE `paper_cate` ADD COLUMN `exam_date` date DEFAULT NULL COMMENT ''考试日期，用于倒计时''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'paper_cate' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `paper_cate` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'paper_cate' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `paper_cate` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'paper_cate' AND COLUMN_NAME = 'is_deleted') = 0, 'ALTER TABLE `paper_cate` ADD COLUMN `is_deleted` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''删除状态，0未删除，1删除''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'paper_question' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `paper_question` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'paper_question' AND COLUMN_NAME = 'paper_id') = 0, 'ALTER TABLE `paper_question` ADD COLUMN `paper_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''试卷ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'paper_question' AND COLUMN_NAME = 'question_id') = 0, 'ALTER TABLE `paper_question` ADD COLUMN `question_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''题目ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'paper_question' AND COLUMN_NAME = 'question_alias') = 0, 'ALTER TABLE `paper_question` ADD COLUMN `question_alias` varchar(128) DEFAULT NULL COMMENT ''题目别名''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'paper_question' AND COLUMN_NAME = 'order_num') = 0, 'ALTER TABLE `paper_question` ADD COLUMN `order_num` int(11) unsigned NOT NULL DEFAULT ''999'' COMMENT ''顺序号,升序排序''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'paper_question' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `paper_question` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'paper_question' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `paper_question` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'question' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `question` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'question' AND COLUMN_NAME = 'name') = 0, 'ALTER TABLE `question` ADD COLUMN `name` varchar(128) NOT NULL DEFAULT '''' COMMENT ''题目名称''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'question' AND COLUMN_NAME = 'intro') = 0, 'ALTER TABLE `question` ADD COLUMN `intro` longtext COMMENT ''题目介绍''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'question' AND COLUMN_NAME = 'answer') = 0, 'ALTER TABLE `question` ADD COLUMN `answer` longtext COMMENT ''答案''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'question' AND COLUMN_NAME = 'analysis') = 0, 'ALTER TABLE `question` ADD COLUMN `analysis` longtext COMMENT ''解析''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'question' AND COLUMN_NAME = 'question_type') = 0, 'ALTER TABLE `question` ADD COLUMN `question_type` tinyint(4) NOT NULL DEFAULT ''0'' COMMENT ''题型：0-问答 1-单选 2-多选''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'question' AND COLUMN_NAME = 'choice_options') = 0, 'ALTER TABLE `question` ADD COLUMN `choice_options` text COMMENT ''选择题选项，JSON 字符串数组，依次对应 A、B、C…''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'question' AND COLUMN_NAME = 'choice_answer') = 0, 'ALTER TABLE `question` ADD COLUMN `choice_answer` varchar(32) DEFAULT NULL COMMENT ''选择题正确答案，如 A 或 A,C''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'question' AND COLUMN_NAME = 'knowledge_point') = 0, 'ALTER TABLE `question` ADD COLUMN `knowledge_point` varchar(64) NOT NULL DEFAULT '''' COMMENT ''知识点，用于成绩报告分析''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'question' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `question` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'question' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `question` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'question' AND COLUMN_NAME = 'is_deleted') = 0, 'ALTER TABLE `question` ADD COLUMN `is_deleted` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''删除状态，0未删除，1删除''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'question' AND COLUMN_NAME = 'read_ct') = 0, 'ALTER TABLE `question` ADD COLUMN `read_ct` int(11) unsigned NOT NULL DEFAULT ''0'' COMMENT ''阅读数''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'vip_token' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `vip_token` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'vip_token' AND COLUMN_NAME = 'token_value') = 0, 'ALTER TABLE `vip_token` ADD COLUMN `token_value` varchar(64) NOT NULL DEFAULT '''' COMMENT ''Token值''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'vip_token' AND COLUMN_NAME = 'expire_time') = 0, 'ALTER TABLE `vip_token` ADD COLUMN `expire_time` datetime DEFAULT NULL COMMENT ''有效期''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'vip_token' AND COLUMN_NAME = 'exchange_limit') = 0, 'ALTER TABLE `vip_token` ADD COLUMN `exchange_limit` int(11) unsigned NOT NULL DEFAULT ''1'' COMMENT ''可兑换次数''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'vip_token' AND COLUMN_NAME = 'exchange_count') = 0, 'ALTER TABLE `vip_token` ADD COLUMN `exchange_count` int(11) unsigned NOT NULL DEFAULT ''0'' COMMENT ''已兑换次数''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'vip_token' AND COLUMN_NAME = 'vip_days') = 0, 'ALTER TABLE `vip_token` ADD COLUMN `vip_days` int(11) unsigned NOT NULL DEFAULT ''30'' COMMENT ''VIP有效期(天)''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'vip_token' AND COLUMN_NAME = 'is_valid') = 0, 'ALTER TABLE `vip_token` ADD COLUMN `is_valid` tinyint(1) NOT NULL DEFAULT ''1'' COMMENT ''是否有效 1-有效 0-无效''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'vip_token' AND COLUMN_NAME = 'remark') = 0, 'ALTER TABLE `vip_token` ADD COLUMN `remark` varchar(255) DEFAULT NULL COMMENT ''备注''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'vip_token' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `vip_token` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'vip_token' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `vip_token` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'vip_token' AND COLUMN_NAME = 'is_deleted') = 0, 'ALTER TABLE `vip_token` ADD COLUMN `is_deleted` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''删除状态，0未删除，1删除''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'vip_exchange_record' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `vip_exchange_record` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'vip_exchange_record' AND COLUMN_NAME = 'user_id') = 0, 'ALTER TABLE `vip_exchange_record` ADD COLUMN `user_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''用户ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'vip_exchange_record' AND COLUMN_NAME = 'token_id') = 0, 'ALTER TABLE `vip_exchange_record` ADD COLUMN `token_id` int(11) unsigned DEFAULT NULL COMMENT ''Token ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'vip_exchange_record' AND COLUMN_NAME = 'old_vip_end_time') = 0, 'ALTER TABLE `vip_exchange_record` ADD COLUMN `old_vip_end_time` datetime DEFAULT NULL COMMENT ''原VIP结束时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'vip_exchange_record' AND COLUMN_NAME = 'vip_end_time') = 0, 'ALTER TABLE `vip_exchange_record` ADD COLUMN `vip_end_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT ''新VIP结束时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'vip_exchange_record' AND COLUMN_NAME = 'remark') = 0, 'ALTER TABLE `vip_exchange_record` ADD COLUMN `remark` varchar(255) DEFAULT NULL COMMENT ''备注''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'vip_exchange_record' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `vip_exchange_record` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'vip_exchange_record' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `vip_exchange_record` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `bootcamp` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp' AND COLUMN_NAME = 'title') = 0, 'ALTER TABLE `bootcamp` ADD COLUMN `title` varchar(128) NOT NULL DEFAULT '''' COMMENT ''训练营名称''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp' AND COLUMN_NAME = 'summary') = 0, 'ALTER TABLE `bootcamp` ADD COLUMN `summary` varchar(500) NOT NULL DEFAULT '''' COMMENT ''简介''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp' AND COLUMN_NAME = 'picture') = 0, 'ALTER TABLE `bootcamp` ADD COLUMN `picture` varchar(255) NOT NULL DEFAULT '''' COMMENT ''封面图地址，为空时前台用本地色块''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp' AND COLUMN_NAME = 'exam_tag') = 0, 'ALTER TABLE `bootcamp` ADD COLUMN `exam_tag` varchar(32) NOT NULL DEFAULT '''' COMMENT ''考期标签''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp' AND COLUMN_NAME = 'subject_tag') = 0, 'ALTER TABLE `bootcamp` ADD COLUMN `subject_tag` varchar(32) NOT NULL DEFAULT '''' COMMENT ''科目标签''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp' AND COLUMN_NAME = 'camp_type') = 0, 'ALTER TABLE `bootcamp` ADD COLUMN `camp_type` varchar(32) NOT NULL DEFAULT '''' COMMENT ''营类型，如必过营、通关营、冲刺营''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp' AND COLUMN_NAME = 'start_date') = 0, 'ALTER TABLE `bootcamp` ADD COLUMN `start_date` date DEFAULT NULL COMMENT ''训练营开始日期''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp' AND COLUMN_NAME = 'end_date') = 0, 'ALTER TABLE `bootcamp` ADD COLUMN `end_date` date DEFAULT NULL COMMENT ''训练营结束日期''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp' AND COLUMN_NAME = 'anki_vip_only') = 0, 'ALTER TABLE `bootcamp` ADD COLUMN `anki_vip_only` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''Anki 是否仅 VIP 可用：0-否 1-是''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp' AND COLUMN_NAME = 'anki_new_limit') = 0, 'ALTER TABLE `bootcamp` ADD COLUMN `anki_new_limit` int(11) unsigned NOT NULL DEFAULT ''10'' COMMENT ''每天最多引入的新 Anki 卡片数''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp' AND COLUMN_NAME = 'anki_review_limit') = 0, 'ALTER TABLE `bootcamp` ADD COLUMN `anki_review_limit` int(11) unsigned NOT NULL DEFAULT ''50'' COMMENT ''每天最多复习的到期 Anki 卡片数''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp' AND COLUMN_NAME = 'course_id') = 0, 'ALTER TABLE `bootcamp` ADD COLUMN `course_id` int(11) unsigned DEFAULT NULL COMMENT ''关联的教程ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp' AND COLUMN_NAME = 'exam_name') = 0, 'ALTER TABLE `bootcamp` ADD COLUMN `exam_name` varchar(64) NOT NULL DEFAULT '''' COMMENT ''考试名称''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp' AND COLUMN_NAME = 'exam_date') = 0, 'ALTER TABLE `bootcamp` ADD COLUMN `exam_date` date DEFAULT NULL COMMENT ''考试日期''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp' AND COLUMN_NAME = 'daily_card_count') = 0, 'ALTER TABLE `bootcamp` ADD COLUMN `daily_card_count` int(11) unsigned NOT NULL DEFAULT ''5'' COMMENT ''每日卡片数''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp' AND COLUMN_NAME = 'status') = 0, 'ALTER TABLE `bootcamp` ADD COLUMN `status` tinyint(4) NOT NULL DEFAULT ''0'' COMMENT ''状态：0-未发布，1-已发布''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp' AND COLUMN_NAME = 'order_num') = 0, 'ALTER TABLE `bootcamp` ADD COLUMN `order_num` int(11) unsigned NOT NULL DEFAULT ''999'' COMMENT ''顺序号,升序排序''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `bootcamp` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `bootcamp` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp' AND COLUMN_NAME = 'is_deleted') = 0, 'ALTER TABLE `bootcamp` ADD COLUMN `is_deleted` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''删除状态，0未删除，1删除''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp_user' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `bootcamp_user` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp_user' AND COLUMN_NAME = 'user_id') = 0, 'ALTER TABLE `bootcamp_user` ADD COLUMN `user_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''用户ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp_user' AND COLUMN_NAME = 'bootcamp_id') = 0, 'ALTER TABLE `bootcamp_user` ADD COLUMN `bootcamp_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''训练营ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp_user' AND COLUMN_NAME = 'last_active_time') = 0, 'ALTER TABLE `bootcamp_user` ADD COLUMN `last_active_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT ''最近学习时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp_user' AND COLUMN_NAME = 'study_seconds') = 0, 'ALTER TABLE `bootcamp_user` ADD COLUMN `study_seconds` int(11) NOT NULL DEFAULT ''0'' COMMENT ''累计学习时长（秒）''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp_user' AND COLUMN_NAME = 'study_tick_time') = 0, 'ALTER TABLE `bootcamp_user` ADD COLUMN `study_tick_time` datetime DEFAULT NULL COMMENT ''最近一次上报学习时长的时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp_user' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `bootcamp_user` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp_user' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `bootcamp_user` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_card' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `learn_card` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_card' AND COLUMN_NAME = 'bootcamp_id') = 0, 'ALTER TABLE `learn_card` ADD COLUMN `bootcamp_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''训练营ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_card' AND COLUMN_NAME = 'article_id') = 0, 'ALTER TABLE `learn_card` ADD COLUMN `article_id` int(11) unsigned DEFAULT NULL COMMENT ''关联的教程文章ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_card' AND COLUMN_NAME = 'title') = 0, 'ALTER TABLE `learn_card` ADD COLUMN `title` varchar(128) NOT NULL DEFAULT '''' COMMENT ''卡片标题''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_card' AND COLUMN_NAME = 'summary') = 0, 'ALTER TABLE `learn_card` ADD COLUMN `summary` varchar(300) NOT NULL DEFAULT '''' COMMENT ''摘要''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_card' AND COLUMN_NAME = 'content') = 0, 'ALTER TABLE `learn_card` ADD COLUMN `content` mediumtext COMMENT ''正文 markdown''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_card' AND COLUMN_NAME = 'category') = 0, 'ALTER TABLE `learn_card` ADD COLUMN `category` varchar(32) NOT NULL DEFAULT '''' COMMENT ''卡片分类，为空表示未归类''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_card' AND COLUMN_NAME = 'plan_date') = 0, 'ALTER TABLE `learn_card` ADD COLUMN `plan_date` date DEFAULT NULL COMMENT ''计划学习日期''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_card' AND COLUMN_NAME = 'est_minutes') = 0, 'ALTER TABLE `learn_card` ADD COLUMN `est_minutes` int(11) DEFAULT NULL COMMENT ''预计学习时长（分钟）''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_card' AND COLUMN_NAME = 'audio_url') = 0, 'ALTER TABLE `learn_card` ADD COLUMN `audio_url` varchar(255) NOT NULL DEFAULT '''' COMMENT ''讲解音频地址，空表示没有音频''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_card' AND COLUMN_NAME = 'paper_id') = 0, 'ALTER TABLE `learn_card` ADD COLUMN `paper_id` int(11) unsigned DEFAULT NULL COMMENT ''配套练习试卷，空表示暂无题目''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_card' AND COLUMN_NAME = 'status') = 0, 'ALTER TABLE `learn_card` ADD COLUMN `status` tinyint(4) NOT NULL DEFAULT ''0'' COMMENT ''状态：0-未发布，1-已发布''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_card' AND COLUMN_NAME = 'order_num') = 0, 'ALTER TABLE `learn_card` ADD COLUMN `order_num` int(11) unsigned NOT NULL DEFAULT ''999'' COMMENT ''顺序号,升序排序''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_card' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `learn_card` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_card' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `learn_card` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_card' AND COLUMN_NAME = 'is_deleted') = 0, 'ALTER TABLE `learn_card` ADD COLUMN `is_deleted` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''删除状态，0未删除，1删除''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_record' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `learn_record` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_record' AND COLUMN_NAME = 'user_id') = 0, 'ALTER TABLE `learn_record` ADD COLUMN `user_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''用户ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_record' AND COLUMN_NAME = 'bootcamp_id') = 0, 'ALTER TABLE `learn_record` ADD COLUMN `bootcamp_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''训练营ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_record' AND COLUMN_NAME = 'learn_card_id') = 0, 'ALTER TABLE `learn_record` ADD COLUMN `learn_card_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''知识卡片ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_record' AND COLUMN_NAME = 'learned') = 0, 'ALTER TABLE `learn_record` ADD COLUMN `learned` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''是否学完：0-否，1-是''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_record' AND COLUMN_NAME = 'learned_time') = 0, 'ALTER TABLE `learn_record` ADD COLUMN `learned_time` datetime DEFAULT NULL COMMENT ''学完时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_record' AND COLUMN_NAME = 'read_percent') = 0, 'ALTER TABLE `learn_record` ADD COLUMN `read_percent` int(11) NOT NULL DEFAULT ''0'' COMMENT ''阅读进度百分数''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_record' AND COLUMN_NAME = 'first_accuracy') = 0, 'ALTER TABLE `learn_record` ADD COLUMN `first_accuracy` int(11) DEFAULT NULL COMMENT ''首次正确率百分数''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_record' AND COLUMN_NAME = 'first_score') = 0, 'ALTER TABLE `learn_record` ADD COLUMN `first_score` varchar(16) DEFAULT NULL COMMENT ''首次得分，如 7/8''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_record' AND COLUMN_NAME = 'study_seconds') = 0, 'ALTER TABLE `learn_record` ADD COLUMN `study_seconds` int(11) NOT NULL DEFAULT ''0'' COMMENT ''本卡片学习时长（秒）''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_record' AND COLUMN_NAME = 'practice_count') = 0, 'ALTER TABLE `learn_record` ADD COLUMN `practice_count` int(11) NOT NULL DEFAULT ''0'' COMMENT ''练习次数''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_record' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `learn_record` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_record' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `learn_record` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'anki_card' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `anki_card` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'anki_card' AND COLUMN_NAME = 'bootcamp_id') = 0, 'ALTER TABLE `anki_card` ADD COLUMN `bootcamp_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''训练营ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'anki_card' AND COLUMN_NAME = 'learn_card_id') = 0, 'ALTER TABLE `anki_card` ADD COLUMN `learn_card_id` int(11) unsigned DEFAULT NULL COMMENT ''关联的知识卡片ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'anki_card' AND COLUMN_NAME = 'front') = 0, 'ALTER TABLE `anki_card` ADD COLUMN `front` varchar(500) NOT NULL DEFAULT '''' COMMENT ''正面：问题''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'anki_card' AND COLUMN_NAME = 'back') = 0, 'ALTER TABLE `anki_card` ADD COLUMN `back` text COMMENT ''背面：答案''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'anki_card' AND COLUMN_NAME = 'order_num') = 0, 'ALTER TABLE `anki_card` ADD COLUMN `order_num` int(11) unsigned NOT NULL DEFAULT ''999'' COMMENT ''顺序号,升序排序''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'anki_card' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `anki_card` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'anki_card' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `anki_card` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'anki_card' AND COLUMN_NAME = 'is_deleted') = 0, 'ALTER TABLE `anki_card` ADD COLUMN `is_deleted` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''删除状态，0未删除，1删除''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'anki_progress' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `anki_progress` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'anki_progress' AND COLUMN_NAME = 'user_id') = 0, 'ALTER TABLE `anki_progress` ADD COLUMN `user_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''用户ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'anki_progress' AND COLUMN_NAME = 'bootcamp_id') = 0, 'ALTER TABLE `anki_progress` ADD COLUMN `bootcamp_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''训练营ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'anki_progress' AND COLUMN_NAME = 'anki_card_id') = 0, 'ALTER TABLE `anki_progress` ADD COLUMN `anki_card_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''Anki 卡片ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'anki_progress' AND COLUMN_NAME = 'repetitions') = 0, 'ALTER TABLE `anki_progress` ADD COLUMN `repetitions` int(11) NOT NULL DEFAULT ''0'' COMMENT ''连续记住次数''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'anki_progress' AND COLUMN_NAME = 'interval_days') = 0, 'ALTER TABLE `anki_progress` ADD COLUMN `interval_days` int(11) NOT NULL DEFAULT ''0'' COMMENT ''当前间隔天数''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'anki_progress' AND COLUMN_NAME = 'ease_factor') = 0, 'ALTER TABLE `anki_progress` ADD COLUMN `ease_factor` int(11) NOT NULL DEFAULT ''250'' COMMENT ''难度系数 x100''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'anki_progress' AND COLUMN_NAME = 'review_count') = 0, 'ALTER TABLE `anki_progress` ADD COLUMN `review_count` int(11) NOT NULL DEFAULT ''0'' COMMENT ''累计复习次数''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'anki_progress' AND COLUMN_NAME = 'last_rating') = 0, 'ALTER TABLE `anki_progress` ADD COLUMN `last_rating` tinyint(4) NOT NULL DEFAULT ''0'' COMMENT ''最近评分：1-忘记 2-困难 3-记得 4-简单''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'anki_progress' AND COLUMN_NAME = 'due_date') = 0, 'ALTER TABLE `anki_progress` ADD COLUMN `due_date` date NOT NULL DEFAULT ''1970-01-01'' COMMENT ''下次复习日期''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'anki_progress' AND COLUMN_NAME = 'last_review_time') = 0, 'ALTER TABLE `anki_progress` ADD COLUMN `last_review_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT ''最近复习时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'anki_progress' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `anki_progress` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'anki_progress' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `anki_progress` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'punch_record' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `punch_record` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'punch_record' AND COLUMN_NAME = 'user_id') = 0, 'ALTER TABLE `punch_record` ADD COLUMN `user_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''用户ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'punch_record' AND COLUMN_NAME = 'bootcamp_id') = 0, 'ALTER TABLE `punch_record` ADD COLUMN `bootcamp_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''训练营ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'punch_record' AND COLUMN_NAME = 'punch_date') = 0, 'ALTER TABLE `punch_record` ADD COLUMN `punch_date` date NOT NULL DEFAULT ''1970-01-01'' COMMENT ''打卡日期''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'punch_record' AND COLUMN_NAME = 'note') = 0, 'ALTER TABLE `punch_record` ADD COLUMN `note` varchar(200) NOT NULL DEFAULT '''' COMMENT ''打卡心得''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'punch_record' AND COLUMN_NAME = 'learn_card_id') = 0, 'ALTER TABLE `punch_record` ADD COLUMN `learn_card_id` int(11) unsigned DEFAULT NULL COMMENT ''关联的知识卡片ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'punch_record' AND COLUMN_NAME = 'difficulty') = 0, 'ALTER TABLE `punch_record` ADD COLUMN `difficulty` varchar(16) NOT NULL DEFAULT '''' COMMENT ''难度，如一般、较难''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'punch_record' AND COLUMN_NAME = 'summary') = 0, 'ALTER TABLE `punch_record` ADD COLUMN `summary` varchar(300) NOT NULL DEFAULT '''' COMMENT ''打卡动态摘要''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'punch_record' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `punch_record` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'punch_record' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `punch_record` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_record' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `practice_record` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_record' AND COLUMN_NAME = 'user_id') = 0, 'ALTER TABLE `practice_record` ADD COLUMN `user_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''用户ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_record' AND COLUMN_NAME = 'mode') = 0, 'ALTER TABLE `practice_record` ADD COLUMN `mode` tinyint(4) NOT NULL DEFAULT 0 COMMENT ''练习方式：1-试卷练习 2-每日一练 3-错题重练''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_record' AND COLUMN_NAME = 'exam_mode') = 0, 'ALTER TABLE `practice_record` ADD COLUMN `exam_mode` tinyint(4) NOT NULL DEFAULT ''0'' COMMENT ''作答模式：0-练习 1-考试''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_record' AND COLUMN_NAME = 'paper_id') = 0, 'ALTER TABLE `practice_record` ADD COLUMN `paper_id` int(11) unsigned DEFAULT NULL COMMENT ''试卷ID（试卷练习）''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_record' AND COLUMN_NAME = 'paper_cate_id') = 0, 'ALTER TABLE `practice_record` ADD COLUMN `paper_cate_id` int(11) unsigned DEFAULT NULL COMMENT ''科目ID，为空表示不限科目''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_record' AND COLUMN_NAME = 'title') = 0, 'ALTER TABLE `practice_record` ADD COLUMN `title` varchar(160) NOT NULL DEFAULT '''' COMMENT ''练习标题快照''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_record' AND COLUMN_NAME = 'question_ids') = 0, 'ALTER TABLE `practice_record` ADD COLUMN `question_ids` text COMMENT ''本轮题目ID，逗号分隔''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_record' AND COLUMN_NAME = 'active_key') = 0, 'ALTER TABLE `practice_record` ADD COLUMN `active_key` varchar(64) DEFAULT NULL COMMENT ''防重复键：进行中的试卷练习、每日一练''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_record' AND COLUMN_NAME = 'total_count') = 0, 'ALTER TABLE `practice_record` ADD COLUMN `total_count` int(11) NOT NULL DEFAULT ''0'' COMMENT ''题目总数''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_record' AND COLUMN_NAME = 'answered_count') = 0, 'ALTER TABLE `practice_record` ADD COLUMN `answered_count` int(11) NOT NULL DEFAULT ''0'' COMMENT ''已作答数''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_record' AND COLUMN_NAME = 'correct_count') = 0, 'ALTER TABLE `practice_record` ADD COLUMN `correct_count` int(11) NOT NULL DEFAULT ''0'' COMMENT ''答对数''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_record' AND COLUMN_NAME = 'wrong_count') = 0, 'ALTER TABLE `practice_record` ADD COLUMN `wrong_count` int(11) NOT NULL DEFAULT ''0'' COMMENT ''答错数''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_record' AND COLUMN_NAME = 'status') = 0, 'ALTER TABLE `practice_record` ADD COLUMN `status` tinyint(4) NOT NULL DEFAULT ''0'' COMMENT ''状态：0-进行中，1-已完成''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_record' AND COLUMN_NAME = 'start_time') = 0, 'ALTER TABLE `practice_record` ADD COLUMN `start_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT ''开始时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_record' AND COLUMN_NAME = 'last_active_time') = 0, 'ALTER TABLE `practice_record` ADD COLUMN `last_active_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT ''最近作答时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_record' AND COLUMN_NAME = 'finish_time') = 0, 'ALTER TABLE `practice_record` ADD COLUMN `finish_time` datetime DEFAULT NULL COMMENT ''完成时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_record' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `practice_record` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_record' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `practice_record` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_answer' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `practice_answer` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_answer' AND COLUMN_NAME = 'record_id') = 0, 'ALTER TABLE `practice_answer` ADD COLUMN `record_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''刷题记录ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_answer' AND COLUMN_NAME = 'user_id') = 0, 'ALTER TABLE `practice_answer` ADD COLUMN `user_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''用户ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_answer' AND COLUMN_NAME = 'question_id') = 0, 'ALTER TABLE `practice_answer` ADD COLUMN `question_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''题目ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_answer' AND COLUMN_NAME = 'question_type') = 0, 'ALTER TABLE `practice_answer` ADD COLUMN `question_type` tinyint(4) NOT NULL DEFAULT 0 COMMENT ''作答时的题型''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_answer' AND COLUMN_NAME = 'question_name') = 0, 'ALTER TABLE `practice_answer` ADD COLUMN `question_name` varchar(128) NOT NULL DEFAULT '''' COMMENT ''作答时的题目名称''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_answer' AND COLUMN_NAME = 'options_snapshot') = 0, 'ALTER TABLE `practice_answer` ADD COLUMN `options_snapshot` text COMMENT ''作答时的选项''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_answer' AND COLUMN_NAME = 'user_answer') = 0, 'ALTER TABLE `practice_answer` ADD COLUMN `user_answer` text COMMENT ''用户答案''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_answer' AND COLUMN_NAME = 'correct_answer') = 0, 'ALTER TABLE `practice_answer` ADD COLUMN `correct_answer` varchar(32) DEFAULT NULL COMMENT ''判分时的选择题正确答案快照''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_answer' AND COLUMN_NAME = 'result') = 0, 'ALTER TABLE `practice_answer` ADD COLUMN `result` tinyint(4) NOT NULL DEFAULT 0 COMMENT ''判分结果：0-错误 1-正确 2-不判分（问答题）''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_answer' AND COLUMN_NAME = 'answer_time') = 0, 'ALTER TABLE `practice_answer` ADD COLUMN `answer_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT ''作答时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_answer' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `practice_answer` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_answer' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `practice_answer` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'error_question' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `error_question` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'error_question' AND COLUMN_NAME = 'user_id') = 0, 'ALTER TABLE `error_question` ADD COLUMN `user_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''用户ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'error_question' AND COLUMN_NAME = 'question_id') = 0, 'ALTER TABLE `error_question` ADD COLUMN `question_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''题目ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'error_question' AND COLUMN_NAME = 'paper_id') = 0, 'ALTER TABLE `error_question` ADD COLUMN `paper_id` int(11) unsigned DEFAULT NULL COMMENT ''来源试卷ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'error_question' AND COLUMN_NAME = 'paper_cate_id') = 0, 'ALTER TABLE `error_question` ADD COLUMN `paper_cate_id` int(11) unsigned DEFAULT NULL COMMENT ''科目ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'error_question' AND COLUMN_NAME = 'wrong_count') = 0, 'ALTER TABLE `error_question` ADD COLUMN `wrong_count` int(11) NOT NULL DEFAULT ''1'' COMMENT ''累计答错次数''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'error_question' AND COLUMN_NAME = 'correct_count') = 0, 'ALTER TABLE `error_question` ADD COLUMN `correct_count` int(11) NOT NULL DEFAULT ''0'' COMMENT ''答对次数''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'error_question' AND COLUMN_NAME = 'importance') = 0, 'ALTER TABLE `error_question` ADD COLUMN `importance` tinyint(4) NOT NULL DEFAULT ''1'' COMMENT ''重要级别：1-一般 2-重要 3-很重要''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'error_question' AND COLUMN_NAME = 'last_answer') = 0, 'ALTER TABLE `error_question` ADD COLUMN `last_answer` varchar(32) NOT NULL DEFAULT '''' COMMENT ''最近一次错误答案''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'error_question' AND COLUMN_NAME = 'last_wrong_time') = 0, 'ALTER TABLE `error_question` ADD COLUMN `last_wrong_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT ''最近答错时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'error_question' AND COLUMN_NAME = 'mastered') = 0, 'ALTER TABLE `error_question` ADD COLUMN `mastered` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''是否已掌握：0-否，1-是''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'error_question' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `error_question` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'error_question' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `error_question` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'site_comment' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `site_comment` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'site_comment' AND COLUMN_NAME = 'user_id') = 0, 'ALTER TABLE `site_comment` ADD COLUMN `user_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''评论人ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'site_comment' AND COLUMN_NAME = 'target_type') = 0, 'ALTER TABLE `site_comment` ADD COLUMN `target_type` tinyint(4) NOT NULL DEFAULT ''1'' COMMENT ''对象类型：1-文章 2-知识卡片 3-题目''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'site_comment' AND COLUMN_NAME = 'target_id') = 0, 'ALTER TABLE `site_comment` ADD COLUMN `target_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''对象ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'site_comment' AND COLUMN_NAME = 'root_id') = 0, 'ALTER TABLE `site_comment` ADD COLUMN `root_id` int(11) unsigned DEFAULT NULL COMMENT ''所属顶层评论ID，顶层评论为空''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'site_comment' AND COLUMN_NAME = 'reply_to_id') = 0, 'ALTER TABLE `site_comment` ADD COLUMN `reply_to_id` int(11) unsigned DEFAULT NULL COMMENT ''被回复的评论ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'site_comment' AND COLUMN_NAME = 'reply_user_id') = 0, 'ALTER TABLE `site_comment` ADD COLUMN `reply_user_id` int(11) unsigned DEFAULT NULL COMMENT ''被回复的用户ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'site_comment' AND COLUMN_NAME = 'content') = 0, 'ALTER TABLE `site_comment` ADD COLUMN `content` varchar(1000) NOT NULL DEFAULT '''' COMMENT ''评论内容，纯文本''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'site_comment' AND COLUMN_NAME = 'status') = 0, 'ALTER TABLE `site_comment` ADD COLUMN `status` tinyint(4) NOT NULL DEFAULT ''1'' COMMENT ''状态：0-待审核 1-已公开 2-已隐藏''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'site_comment' AND COLUMN_NAME = 'post_time') = 0, 'ALTER TABLE `site_comment` ADD COLUMN `post_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT ''发表时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'site_comment' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `site_comment` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'site_comment' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `site_comment` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'site_comment' AND COLUMN_NAME = 'is_deleted') = 0, 'ALTER TABLE `site_comment` ADD COLUMN `is_deleted` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''删除状态，0未删除，1删除''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_favorite' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `user_favorite` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_favorite' AND COLUMN_NAME = 'user_id') = 0, 'ALTER TABLE `user_favorite` ADD COLUMN `user_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''用户ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_favorite' AND COLUMN_NAME = 'target_type') = 0, 'ALTER TABLE `user_favorite` ADD COLUMN `target_type` tinyint(4) NOT NULL DEFAULT ''1'' COMMENT ''对象类型：1-文章 2-知识卡片 3-题目 4-AI会话 5-AI回复''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_favorite' AND COLUMN_NAME = 'target_id') = 0, 'ALTER TABLE `user_favorite` ADD COLUMN `target_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''对象ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_favorite' AND COLUMN_NAME = 'favorite_time') = 0, 'ALTER TABLE `user_favorite` ADD COLUMN `favorite_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT ''收藏时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_favorite' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `user_favorite` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_favorite' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `user_favorite` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_favorite' AND COLUMN_NAME = 'remark') = 0, 'ALTER TABLE `user_favorite` ADD COLUMN `remark` varchar(200) NOT NULL DEFAULT '''' COMMENT ''收藏备注，选填，最多 200 字''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_message' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `user_message` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_message' AND COLUMN_NAME = 'user_id') = 0, 'ALTER TABLE `user_message` ADD COLUMN `user_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''收件人ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_message' AND COLUMN_NAME = 'msg_type') = 0, 'ALTER TABLE `user_message` ADD COLUMN `msg_type` tinyint(4) NOT NULL DEFAULT ''1'' COMMENT ''类型：1-系统通知 2-评论回复''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_message' AND COLUMN_NAME = 'title') = 0, 'ALTER TABLE `user_message` ADD COLUMN `title` varchar(128) NOT NULL DEFAULT '''' COMMENT ''标题''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_message' AND COLUMN_NAME = 'content') = 0, 'ALTER TABLE `user_message` ADD COLUMN `content` varchar(500) NOT NULL DEFAULT '''' COMMENT ''内容，纯文本''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_message' AND COLUMN_NAME = 'link') = 0, 'ALTER TABLE `user_message` ADD COLUMN `link` varchar(255) NOT NULL DEFAULT '''' COMMENT ''站内跳转地址''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_message' AND COLUMN_NAME = 'read_flag') = 0, 'ALTER TABLE `user_message` ADD COLUMN `read_flag` tinyint(4) NOT NULL DEFAULT ''0'' COMMENT ''是否已读：0-未读 1-已读''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_message' AND COLUMN_NAME = 'send_time') = 0, 'ALTER TABLE `user_message` ADD COLUMN `send_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT ''发送时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_message' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `user_message` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_message' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `user_message` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_message' AND COLUMN_NAME = 'is_deleted') = 0, 'ALTER TABLE `user_message` ADD COLUMN `is_deleted` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''删除状态，0未删除，1删除''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'points_record' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `points_record` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'points_record' AND COLUMN_NAME = 'user_id') = 0, 'ALTER TABLE `points_record` ADD COLUMN `user_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''用户ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'points_record' AND COLUMN_NAME = 'rule_code') = 0, 'ALTER TABLE `points_record` ADD COLUMN `rule_code` varchar(32) NOT NULL DEFAULT '''' COMMENT ''积分规则编码''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'points_record' AND COLUMN_NAME = 'biz_key') = 0, 'ALTER TABLE `points_record` ADD COLUMN `biz_key` varchar(64) NOT NULL DEFAULT '''' COMMENT ''业务去重键''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'points_record' AND COLUMN_NAME = 'points') = 0, 'ALTER TABLE `points_record` ADD COLUMN `points` int(11) NOT NULL DEFAULT ''0'' COMMENT ''获得的积分''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'points_record' AND COLUMN_NAME = 'points_kind') = 0, 'ALTER TABLE `points_record` ADD COLUMN `points_kind` tinyint(4) NOT NULL DEFAULT ''1'' COMMENT ''积分种类：1-普通积分 2-AI 积分''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'points_record' AND COLUMN_NAME = 'remark') = 0, 'ALTER TABLE `points_record` ADD COLUMN `remark` varchar(200) NOT NULL DEFAULT '''' COMMENT ''说明''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'points_record' AND COLUMN_NAME = 'award_date') = 0, 'ALTER TABLE `points_record` ADD COLUMN `award_date` date NOT NULL DEFAULT ''1970-01-01'' COMMENT ''发放日期''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'points_record' AND COLUMN_NAME = 'award_time') = 0, 'ALTER TABLE `points_record` ADD COLUMN `award_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT ''发放时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'points_record' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `points_record` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'points_record' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `points_record` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_profile' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `user_profile` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_profile' AND COLUMN_NAME = 'user_id') = 0, 'ALTER TABLE `user_profile` ADD COLUMN `user_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''用户ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_profile' AND COLUMN_NAME = 'bio') = 0, 'ALTER TABLE `user_profile` ADD COLUMN `bio` varchar(200) NOT NULL DEFAULT '''' COMMENT ''个人简介''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_profile' AND COLUMN_NAME = 'ai_points') = 0, 'ALTER TABLE `user_profile` ADD COLUMN `ai_points` int(11) NOT NULL DEFAULT ''0'' COMMENT ''AI 积分余额''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_profile' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `user_profile` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_profile' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `user_profile` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'knowledge_category' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `knowledge_category` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'knowledge_category' AND COLUMN_NAME = 'name') = 0, 'ALTER TABLE `knowledge_category` ADD COLUMN `name` varchar(64) NOT NULL DEFAULT '''' COMMENT ''分类名称''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'knowledge_category' AND COLUMN_NAME = 'description') = 0, 'ALTER TABLE `knowledge_category` ADD COLUMN `description` varchar(200) NOT NULL DEFAULT '''' COMMENT ''分类说明''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'knowledge_category' AND COLUMN_NAME = 'status') = 0, 'ALTER TABLE `knowledge_category` ADD COLUMN `status` tinyint(4) NOT NULL DEFAULT ''0'' COMMENT ''状态：0-未发布，1-已发布''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'knowledge_category' AND COLUMN_NAME = 'order_num') = 0, 'ALTER TABLE `knowledge_category` ADD COLUMN `order_num` int(11) NOT NULL DEFAULT ''999'' COMMENT ''顺序号,升序排序''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'knowledge_category' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `knowledge_category` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'knowledge_category' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `knowledge_category` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'knowledge_category' AND COLUMN_NAME = 'is_deleted') = 0, 'ALTER TABLE `knowledge_category` ADD COLUMN `is_deleted` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''删除状态，0未删除，1删除''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'mind_map' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `mind_map` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'mind_map' AND COLUMN_NAME = 'user_id') = 0, 'ALTER TABLE `mind_map` ADD COLUMN `user_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''所属用户ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'mind_map' AND COLUMN_NAME = 'category_id') = 0, 'ALTER TABLE `mind_map` ADD COLUMN `category_id` int(11) unsigned DEFAULT NULL COMMENT ''知识分类ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'mind_map' AND COLUMN_NAME = 'title') = 0, 'ALTER TABLE `mind_map` ADD COLUMN `title` varchar(100) NOT NULL DEFAULT '''' COMMENT ''标题''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'mind_map' AND COLUMN_NAME = 'content') = 0, 'ALTER TABLE `mind_map` ADD COLUMN `content` mediumtext COMMENT ''节点树 JSON''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'mind_map' AND COLUMN_NAME = 'node_count') = 0, 'ALTER TABLE `mind_map` ADD COLUMN `node_count` int(11) NOT NULL DEFAULT ''1'' COMMENT ''节点数''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'mind_map' AND COLUMN_NAME = 'edit_time') = 0, 'ALTER TABLE `mind_map` ADD COLUMN `edit_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT ''最近编辑时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'mind_map' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `mind_map` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'mind_map' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `mind_map` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'mind_map' AND COLUMN_NAME = 'is_deleted') = 0, 'ALTER TABLE `mind_map` ADD COLUMN `is_deleted` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''删除状态，0未删除，1删除''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'site_config' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `site_config` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'site_config' AND COLUMN_NAME = 'config_key') = 0, 'ALTER TABLE `site_config` ADD COLUMN `config_key` varchar(64) NOT NULL DEFAULT '''' COMMENT ''配置键''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'site_config' AND COLUMN_NAME = 'config_value') = 0, 'ALTER TABLE `site_config` ADD COLUMN `config_value` varchar(500) NOT NULL DEFAULT '''' COMMENT ''配置值''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'site_config' AND COLUMN_NAME = 'operator') = 0, 'ALTER TABLE `site_config` ADD COLUMN `operator` int(11) unsigned DEFAULT NULL COMMENT ''最后修改人ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'site_config' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `site_config` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'site_config' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `site_config` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'media_file' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `media_file` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'media_file' AND COLUMN_NAME = 'stored_name') = 0, 'ALTER TABLE `media_file` ADD COLUMN `stored_name` varchar(64) NOT NULL DEFAULT '''' COMMENT ''服务端生成的存储文件名''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'media_file' AND COLUMN_NAME = 'storage_type') = 0, 'ALTER TABLE `media_file` ADD COLUMN `storage_type` varchar(16) NOT NULL DEFAULT ''local'' COMMENT ''存储位置：local、minio 或 oss''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'media_file' AND COLUMN_NAME = 'original_name') = 0, 'ALTER TABLE `media_file` ADD COLUMN `original_name` varchar(128) NOT NULL DEFAULT '''' COMMENT ''原始文件名，仅用于展示''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'media_file' AND COLUMN_NAME = 'content_type') = 0, 'ALTER TABLE `media_file` ADD COLUMN `content_type` varchar(128) NOT NULL DEFAULT '''' COMMENT ''文件类型''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT CHARACTER_MAXIMUM_LENGTH FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'media_file' AND COLUMN_NAME = 'content_type') < 128, 'ALTER TABLE `media_file` MODIFY COLUMN `content_type` varchar(128) NOT NULL COMMENT ''文件类型''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'media_file' AND COLUMN_NAME = 'file_size') = 0, 'ALTER TABLE `media_file` ADD COLUMN `file_size` bigint NOT NULL DEFAULT 0 COMMENT ''文件大小（字节）''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'media_file' AND COLUMN_NAME = 'uploader_id') = 0, 'ALTER TABLE `media_file` ADD COLUMN `uploader_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''上传人ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'media_file' AND COLUMN_NAME = 'upload_time') = 0, 'ALTER TABLE `media_file` ADD COLUMN `upload_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT ''上传时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'media_file' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `media_file` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'media_file' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `media_file` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'media_file' AND COLUMN_NAME = 'is_deleted') = 0, 'ALTER TABLE `media_file` ADD COLUMN `is_deleted` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''删除状态，0未删除，1删除''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'media_file_ref' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `media_file_ref` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'media_file_ref' AND COLUMN_NAME = 'media_file_id') = 0, 'ALTER TABLE `media_file_ref` ADD COLUMN `media_file_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''媒体文件ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'media_file_ref' AND COLUMN_NAME = 'owner_type') = 0, 'ALTER TABLE `media_file_ref` ADD COLUMN `owner_type` varchar(16) NOT NULL DEFAULT '''' COMMENT ''引用方类型：article、question 或 bootcamp''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'media_file_ref' AND COLUMN_NAME = 'owner_id') = 0, 'ALTER TABLE `media_file_ref` ADD COLUMN `owner_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''引用方ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'media_file_ref' AND COLUMN_NAME = 'field') = 0, 'ALTER TABLE `media_file_ref` ADD COLUMN `field` varchar(32) NOT NULL DEFAULT '''' COMMENT ''引用位置：contentMd、picture、intro、answer 或 analysis''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'media_file_ref' AND COLUMN_NAME = 'owner_title') = 0, 'ALTER TABLE `media_file_ref` ADD COLUMN `owner_title` varchar(128) NOT NULL DEFAULT '''' COMMENT ''引用方标题''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'media_file_ref' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `media_file_ref` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'media_file_ref' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `media_file_ref` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'thesis_project' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `thesis_project` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'thesis_project' AND COLUMN_NAME = 'user_id') = 0, 'ALTER TABLE `thesis_project` ADD COLUMN `user_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''所属用户ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'thesis_project' AND COLUMN_NAME = 'name') = 0, 'ALTER TABLE `thesis_project` ADD COLUMN `name` varchar(100) NOT NULL DEFAULT '''' COMMENT ''项目名称''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'thesis_project' AND COLUMN_NAME = 'role_name') = 0, 'ALTER TABLE `thesis_project` ADD COLUMN `role_name` varchar(64) NOT NULL DEFAULT '''' COMMENT ''担任角色''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'thesis_project' AND COLUMN_NAME = 'period') = 0, 'ALTER TABLE `thesis_project` ADD COLUMN `period` varchar(64) NOT NULL DEFAULT '''' COMMENT ''项目周期''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'thesis_project' AND COLUMN_NAME = 'summary') = 0, 'ALTER TABLE `thesis_project` ADD COLUMN `summary` mediumtext NOT NULL COMMENT ''项目背景与职责''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT DATA_TYPE FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'thesis_project' AND COLUMN_NAME = 'summary') IN ('varchar', 'char', 'tinytext', 'text'), 'ALTER TABLE `thesis_project` MODIFY COLUMN `summary` mediumtext NOT NULL COMMENT ''项目背景与职责''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'thesis_project' AND COLUMN_NAME = 'edit_time') = 0, 'ALTER TABLE `thesis_project` ADD COLUMN `edit_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT ''最近编辑时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'thesis_project' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `thesis_project` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'thesis_project' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `thesis_project` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'thesis_project' AND COLUMN_NAME = 'is_deleted') = 0, 'ALTER TABLE `thesis_project` ADD COLUMN `is_deleted` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''删除状态，0未删除，1删除''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'thesis' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `thesis` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'thesis' AND COLUMN_NAME = 'user_id') = 0, 'ALTER TABLE `thesis` ADD COLUMN `user_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''所属用户ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'thesis' AND COLUMN_NAME = 'project_id') = 0, 'ALTER TABLE `thesis` ADD COLUMN `project_id` int(11) unsigned DEFAULT NULL COMMENT ''关联项目ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'thesis' AND COLUMN_NAME = 'title') = 0, 'ALTER TABLE `thesis` ADD COLUMN `title` varchar(128) NOT NULL DEFAULT '''' COMMENT ''论文题目''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'thesis' AND COLUMN_NAME = 'summary') = 0, 'ALTER TABLE `thesis` ADD COLUMN `summary` varchar(1000) NOT NULL DEFAULT '''' COMMENT ''摘要''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'thesis' AND COLUMN_NAME = 'content') = 0, 'ALTER TABLE `thesis` ADD COLUMN `content` mediumtext COMMENT ''正文，纯文本''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'thesis' AND COLUMN_NAME = 'word_count') = 0, 'ALTER TABLE `thesis` ADD COLUMN `word_count` int(11) NOT NULL DEFAULT ''0'' COMMENT ''正文字数''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'thesis' AND COLUMN_NAME = 'status') = 0, 'ALTER TABLE `thesis` ADD COLUMN `status` tinyint(4) NOT NULL DEFAULT ''0'' COMMENT ''状态：0-草稿 1-待批阅 2-已批阅''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'thesis' AND COLUMN_NAME = 'revision') = 0, 'ALTER TABLE `thesis` ADD COLUMN `revision` int(11) NOT NULL DEFAULT ''0'' COMMENT ''提交次数，用于识别过期的阅卷建议''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'thesis' AND COLUMN_NAME = 'edit_time') = 0, 'ALTER TABLE `thesis` ADD COLUMN `edit_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT ''最近编辑时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'thesis' AND COLUMN_NAME = 'submit_time') = 0, 'ALTER TABLE `thesis` ADD COLUMN `submit_time` datetime DEFAULT NULL COMMENT ''提交时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'thesis' AND COLUMN_NAME = 'score') = 0, 'ALTER TABLE `thesis` ADD COLUMN `score` int(11) DEFAULT NULL COMMENT ''批阅得分（0-100）''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'thesis' AND COLUMN_NAME = 'review_comment') = 0, 'ALTER TABLE `thesis` ADD COLUMN `review_comment` varchar(3000) NOT NULL DEFAULT '''' COMMENT ''批阅意见''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'thesis' AND COLUMN_NAME = 'reviewer_id') = 0, 'ALTER TABLE `thesis` ADD COLUMN `reviewer_id` int(11) unsigned DEFAULT NULL COMMENT ''批阅人ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'thesis' AND COLUMN_NAME = 'review_time') = 0, 'ALTER TABLE `thesis` ADD COLUMN `review_time` datetime DEFAULT NULL COMMENT ''批阅时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'thesis' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `thesis` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'thesis' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `thesis` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'thesis' AND COLUMN_NAME = 'is_deleted') = 0, 'ALTER TABLE `thesis` ADD COLUMN `is_deleted` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''删除状态，0未删除，1删除''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_model' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `ai_model` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_model' AND COLUMN_NAME = 'name') = 0, 'ALTER TABLE `ai_model` ADD COLUMN `name` varchar(64) NOT NULL DEFAULT '''' COMMENT ''展示名称''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_model' AND COLUMN_NAME = 'model_code') = 0, 'ALTER TABLE `ai_model` ADD COLUMN `model_code` varchar(128) NOT NULL DEFAULT '''' COMMENT ''服务商的模型标识''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_model' AND COLUMN_NAME = 'description') = 0, 'ALTER TABLE `ai_model` ADD COLUMN `description` varchar(200) NOT NULL DEFAULT '''' COMMENT ''说明''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_model' AND COLUMN_NAME = 'temperature') = 0, 'ALTER TABLE `ai_model` ADD COLUMN `temperature` decimal(3,2) NOT NULL DEFAULT ''0.70'' COMMENT ''采样温度 0-2''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_model' AND COLUMN_NAME = 'max_tokens') = 0, 'ALTER TABLE `ai_model` ADD COLUMN `max_tokens` int(11) NOT NULL DEFAULT ''1024'' COMMENT ''单次回复最大 token 数''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_model' AND COLUMN_NAME = 'points_cost') = 0, 'ALTER TABLE `ai_model` ADD COLUMN `points_cost` int(11) NOT NULL DEFAULT ''1'' COMMENT ''每轮对话扣减的积分，0 表示免费''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_model' AND COLUMN_NAME = 'status') = 0, 'ALTER TABLE `ai_model` ADD COLUMN `status` tinyint(4) NOT NULL DEFAULT ''0'' COMMENT ''状态：0-未发布，1-已发布''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_model' AND COLUMN_NAME = 'order_num') = 0, 'ALTER TABLE `ai_model` ADD COLUMN `order_num` int(11) NOT NULL DEFAULT ''999'' COMMENT ''顺序号,升序排序''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_model' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `ai_model` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_model' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `ai_model` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_model' AND COLUMN_NAME = 'is_deleted') = 0, 'ALTER TABLE `ai_model` ADD COLUMN `is_deleted` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''删除状态，0未删除，1删除''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_prompt' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `ai_prompt` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_prompt' AND COLUMN_NAME = 'name') = 0, 'ALTER TABLE `ai_prompt` ADD COLUMN `name` varchar(64) NOT NULL DEFAULT '''' COMMENT ''模板名称''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_prompt' AND COLUMN_NAME = 'scene') = 0, 'ALTER TABLE `ai_prompt` ADD COLUMN `scene` varchar(16) NOT NULL DEFAULT '''' COMMENT ''使用场景：chat-对话 grading-阅卷''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_prompt' AND COLUMN_NAME = 'description') = 0, 'ALTER TABLE `ai_prompt` ADD COLUMN `description` varchar(200) NOT NULL DEFAULT '''' COMMENT ''说明''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_prompt' AND COLUMN_NAME = 'content') = 0, 'ALTER TABLE `ai_prompt` ADD COLUMN `content` varchar(4000) NOT NULL DEFAULT '''' COMMENT ''系统提示词''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_prompt' AND COLUMN_NAME = 'status') = 0, 'ALTER TABLE `ai_prompt` ADD COLUMN `status` tinyint(4) NOT NULL DEFAULT ''0'' COMMENT ''状态：0-未发布，1-已发布''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_prompt' AND COLUMN_NAME = 'order_num') = 0, 'ALTER TABLE `ai_prompt` ADD COLUMN `order_num` int(11) NOT NULL DEFAULT ''999'' COMMENT ''顺序号,升序排序''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_prompt' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `ai_prompt` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_prompt' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `ai_prompt` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_prompt' AND COLUMN_NAME = 'is_deleted') = 0, 'ALTER TABLE `ai_prompt` ADD COLUMN `is_deleted` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''删除状态，0未删除，1删除''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_skill' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `ai_skill` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_skill' AND COLUMN_NAME = 'name') = 0, 'ALTER TABLE `ai_skill` ADD COLUMN `name` varchar(64) NOT NULL DEFAULT '''' COMMENT ''技能名称''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_skill' AND COLUMN_NAME = 'description') = 0, 'ALTER TABLE `ai_skill` ADD COLUMN `description` varchar(200) NOT NULL DEFAULT '''' COMMENT ''说明''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_skill' AND COLUMN_NAME = 'prompt_id') = 0, 'ALTER TABLE `ai_skill` ADD COLUMN `prompt_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''Prompt 模板ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_skill' AND COLUMN_NAME = 'model_id') = 0, 'ALTER TABLE `ai_skill` ADD COLUMN `model_id` int(11) unsigned DEFAULT NULL COMMENT ''指定模型ID，为空时由用户选择''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_skill' AND COLUMN_NAME = 'placeholder') = 0, 'ALTER TABLE `ai_skill` ADD COLUMN `placeholder` varchar(200) NOT NULL DEFAULT '''' COMMENT ''输入提示''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_skill' AND COLUMN_NAME = 'access_level') = 0, 'ALTER TABLE `ai_skill` ADD COLUMN `access_level` tinyint(4) NOT NULL DEFAULT ''0'' COMMENT ''权限：0-登录 1-VIP 2-SVIP''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_skill' AND COLUMN_NAME = 'need_context') = 0, 'ALTER TABLE `ai_skill` ADD COLUMN `need_context` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''是否需要先选上下文：0-可直接新建 1-需上下文''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_skill' AND COLUMN_NAME = 'example_query') = 0, 'ALTER TABLE `ai_skill` ADD COLUMN `example_query` varchar(200) NOT NULL DEFAULT '''' COMMENT ''示例问句''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_skill' AND COLUMN_NAME = 'entry_hint') = 0, 'ALTER TABLE `ai_skill` ADD COLUMN `entry_hint` varchar(200) NOT NULL DEFAULT '''' COMMENT ''场景页入口提示''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_skill' AND COLUMN_NAME = 'context_kind') = 0, 'ALTER TABLE `ai_skill` ADD COLUMN `context_kind` varchar(16) NOT NULL DEFAULT ''none'' COMMENT ''上下文类型：none / article / project / question / thesis''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_skill' AND COLUMN_NAME = 'status') = 0, 'ALTER TABLE `ai_skill` ADD COLUMN `status` tinyint(4) NOT NULL DEFAULT ''0'' COMMENT ''状态：0-未发布，1-已发布''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_skill' AND COLUMN_NAME = 'order_num') = 0, 'ALTER TABLE `ai_skill` ADD COLUMN `order_num` int(11) NOT NULL DEFAULT ''999'' COMMENT ''顺序号,升序排序''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_skill' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `ai_skill` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_skill' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `ai_skill` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_skill' AND COLUMN_NAME = 'is_deleted') = 0, 'ALTER TABLE `ai_skill` ADD COLUMN `is_deleted` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''删除状态，0未删除，1删除''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_chat' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `ai_chat` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_chat' AND COLUMN_NAME = 'user_id') = 0, 'ALTER TABLE `ai_chat` ADD COLUMN `user_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''所属用户ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_chat' AND COLUMN_NAME = 'title') = 0, 'ALTER TABLE `ai_chat` ADD COLUMN `title` varchar(64) NOT NULL DEFAULT '''' COMMENT ''对话标题''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_chat' AND COLUMN_NAME = 'skill_id') = 0, 'ALTER TABLE `ai_chat` ADD COLUMN `skill_id` int(11) unsigned DEFAULT NULL COMMENT ''技能ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_chat' AND COLUMN_NAME = 'model_id') = 0, 'ALTER TABLE `ai_chat` ADD COLUMN `model_id` int(11) unsigned DEFAULT NULL COMMENT ''模型ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_chat' AND COLUMN_NAME = 'context_payload') = 0, 'ALTER TABLE `ai_chat` ADD COLUMN `context_payload` varchar(500) NOT NULL DEFAULT '''' COMMENT ''场景上下文，JSON''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_chat' AND COLUMN_NAME = 'last_time') = 0, 'ALTER TABLE `ai_chat` ADD COLUMN `last_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT ''最近对话时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_chat' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `ai_chat` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_chat' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `ai_chat` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_chat' AND COLUMN_NAME = 'is_deleted') = 0, 'ALTER TABLE `ai_chat` ADD COLUMN `is_deleted` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''删除状态，0未删除，1删除''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_chat_message' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `ai_chat_message` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_chat_message' AND COLUMN_NAME = 'chat_id') = 0, 'ALTER TABLE `ai_chat_message` ADD COLUMN `chat_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''对话ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_chat_message' AND COLUMN_NAME = 'user_id') = 0, 'ALTER TABLE `ai_chat_message` ADD COLUMN `user_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''所属用户ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_chat_message' AND COLUMN_NAME = 'role') = 0, 'ALTER TABLE `ai_chat_message` ADD COLUMN `role` varchar(16) NOT NULL DEFAULT '''' COMMENT ''角色：user / assistant''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_chat_message' AND COLUMN_NAME = 'content') = 0, 'ALTER TABLE `ai_chat_message` ADD COLUMN `content` mediumtext COMMENT ''消息内容，纯文本''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_chat_message' AND COLUMN_NAME = 'send_time') = 0, 'ALTER TABLE `ai_chat_message` ADD COLUMN `send_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT ''发送时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_chat_message' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `ai_chat_message` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_chat_message' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `ai_chat_message` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_chat_message' AND COLUMN_NAME = 'is_deleted') = 0, 'ALTER TABLE `ai_chat_message` ADD COLUMN `is_deleted` tinyint(1) NOT NULL DEFAULT ''0'' COMMENT ''删除状态，0未删除，1删除''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_chat_message' AND COLUMN_NAME = 'think_seconds') = 0, 'ALTER TABLE `ai_chat_message` ADD COLUMN `think_seconds` int(11) DEFAULT NULL COMMENT ''助手回复的思考用时，秒''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_grading' AND COLUMN_NAME = 'id') = 0, 'ALTER TABLE `ai_grading` ADD COLUMN `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT ''主键ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_grading' AND COLUMN_NAME = 'thesis_id') = 0, 'ALTER TABLE `ai_grading` ADD COLUMN `thesis_id` int(11) unsigned NOT NULL DEFAULT 0 COMMENT ''论文ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_grading' AND COLUMN_NAME = 'revision') = 0, 'ALTER TABLE `ai_grading` ADD COLUMN `revision` int(11) NOT NULL DEFAULT ''0'' COMMENT ''对应的论文提交次数''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_grading' AND COLUMN_NAME = 'model_name') = 0, 'ALTER TABLE `ai_grading` ADD COLUMN `model_name` varchar(64) NOT NULL DEFAULT '''' COMMENT ''使用的模型''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_grading' AND COLUMN_NAME = 'prompt_name') = 0, 'ALTER TABLE `ai_grading` ADD COLUMN `prompt_name` varchar(64) NOT NULL DEFAULT '''' COMMENT ''使用的 Prompt''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_grading' AND COLUMN_NAME = 'suggested_score') = 0, 'ALTER TABLE `ai_grading` ADD COLUMN `suggested_score` int(11) NOT NULL DEFAULT ''0'' COMMENT ''AI 建议得分''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_grading' AND COLUMN_NAME = 'suggested_comment') = 0, 'ALTER TABLE `ai_grading` ADD COLUMN `suggested_comment` varchar(3000) NOT NULL DEFAULT '''' COMMENT ''AI 建议评语''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_grading' AND COLUMN_NAME = 'status') = 0, 'ALTER TABLE `ai_grading` ADD COLUMN `status` tinyint(4) NOT NULL DEFAULT ''0'' COMMENT ''状态：0-待审核 1-已通过 2-已驳回 3-已失效''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_grading' AND COLUMN_NAME = 'final_score') = 0, 'ALTER TABLE `ai_grading` ADD COLUMN `final_score` int(11) DEFAULT NULL COMMENT ''审核后得分''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_grading' AND COLUMN_NAME = 'final_comment') = 0, 'ALTER TABLE `ai_grading` ADD COLUMN `final_comment` varchar(3000) NOT NULL DEFAULT '''' COMMENT ''审核后评语''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_grading' AND COLUMN_NAME = 'audit_note') = 0, 'ALTER TABLE `ai_grading` ADD COLUMN `audit_note` varchar(500) NOT NULL DEFAULT '''' COMMENT ''审核备注''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_grading' AND COLUMN_NAME = 'creator_id') = 0, 'ALTER TABLE `ai_grading` ADD COLUMN `creator_id` int(11) unsigned DEFAULT NULL COMMENT ''发起人ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_grading' AND COLUMN_NAME = 'auditor_id') = 0, 'ALTER TABLE `ai_grading` ADD COLUMN `auditor_id` int(11) unsigned DEFAULT NULL COMMENT ''审核人ID''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_grading' AND COLUMN_NAME = 'generate_time') = 0, 'ALTER TABLE `ai_grading` ADD COLUMN `generate_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT ''生成时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_grading' AND COLUMN_NAME = 'audit_time') = 0, 'ALTER TABLE `ai_grading` ADD COLUMN `audit_time` datetime DEFAULT NULL COMMENT ''审核时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_grading' AND COLUMN_NAME = 'create_time') = 0, 'ALTER TABLE `ai_grading` ADD COLUMN `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT ''创建时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_grading' AND COLUMN_NAME = 'update_time') = 0, 'ALTER TABLE `ai_grading` ADD COLUMN `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT ''更新时间''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'article' AND INDEX_NAME = 'idx_title') = 0, 'ALTER TABLE `article` ADD KEY `idx_title` (`title`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'article_template' AND INDEX_NAME = 'idx_title') = 0, 'ALTER TABLE `article_template` ADD KEY `idx_title` (`title`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'config_wechat' AND INDEX_NAME = 'uk_key') = 0, 'ALTER TABLE `config_wechat` ADD UNIQUE KEY `uk_key` (`key_str`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'log_record' AND INDEX_NAME = 'idx_userId') = 0, 'ALTER TABLE `log_record` ADD KEY `idx_userId` (`user_id`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'log_record' AND INDEX_NAME = 'idx_clientId') = 0, 'ALTER TABLE `log_record` ADD KEY `idx_clientId` (`client_id`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'log_record' AND INDEX_NAME = 'idx_operateTime') = 0, 'ALTER TABLE `log_record` ADD KEY `idx_operateTime` (`operate_time`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'menu' AND INDEX_NAME = 'uk_menuKeyAndDeleted') = 0, 'ALTER TABLE `menu` ADD UNIQUE KEY `uk_menuKeyAndDeleted` (`menu_key`,`is_uk_deleted`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'role' AND INDEX_NAME = 'uk_nameAndDeleted') = 0, 'ALTER TABLE `role` ADD UNIQUE KEY `uk_nameAndDeleted` (`name`,`is_uk_deleted`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'role_menu' AND INDEX_NAME = 'idx_roleId') = 0, 'ALTER TABLE `role_menu` ADD KEY `idx_roleId` (`role_id`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'role_menu' AND INDEX_NAME = 'idx_menuId') = 0, 'ALTER TABLE `role_menu` ADD KEY `idx_menuId` (`menu_id`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user' AND INDEX_NAME = 'uk_login_name') = 0, 'ALTER TABLE `user` ADD UNIQUE KEY `uk_login_name` (`login_name`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user' AND INDEX_NAME = 'uk_wxOpenId') = 0, 'ALTER TABLE `user` ADD UNIQUE KEY `uk_wxOpenId` (`wx_open_id`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_role' AND INDEX_NAME = 'idx_userId') = 0, 'ALTER TABLE `user_role` ADD KEY `idx_userId` (`user_id`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_role' AND INDEX_NAME = 'idx_roleId') = 0, 'ALTER TABLE `user_role` ADD KEY `idx_roleId` (`role_id`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'website' AND INDEX_NAME = 'idx_cateId') = 0, 'ALTER TABLE `website` ADD KEY `idx_cateId` (`cate_id`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'paper_question' AND INDEX_NAME = 'uk_paperId_questionId') = 0, 'ALTER TABLE `paper_question` ADD UNIQUE KEY `uk_paperId_questionId` (`paper_id`,`question_id`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'vip_token' AND INDEX_NAME = 'uk_token_value') = 0, 'ALTER TABLE `vip_token` ADD UNIQUE KEY `uk_token_value` (`token_value`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'vip_exchange_record' AND INDEX_NAME = 'idx_user_id') = 0, 'ALTER TABLE `vip_exchange_record` ADD KEY `idx_user_id` (`user_id`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp_user' AND INDEX_NAME = 'uk_user_bootcamp') = 0, 'ALTER TABLE `bootcamp_user` ADD UNIQUE KEY `uk_user_bootcamp` (`user_id`, `bootcamp_id`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp_user' AND INDEX_NAME = 'idx_bootcamp') = 0, 'ALTER TABLE `bootcamp_user` ADD KEY `idx_bootcamp` (`bootcamp_id`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_card' AND INDEX_NAME = 'idx_bootcamp') = 0, 'ALTER TABLE `learn_card` ADD KEY `idx_bootcamp` (`bootcamp_id`, `order_num`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_record' AND INDEX_NAME = 'uk_user_card') = 0, 'ALTER TABLE `learn_record` ADD UNIQUE KEY `uk_user_card` (`user_id`, `learn_card_id`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_record' AND INDEX_NAME = 'idx_user_bootcamp') = 0, 'ALTER TABLE `learn_record` ADD KEY `idx_user_bootcamp` (`user_id`, `bootcamp_id`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'anki_card' AND INDEX_NAME = 'idx_bootcamp') = 0, 'ALTER TABLE `anki_card` ADD KEY `idx_bootcamp` (`bootcamp_id`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'anki_card' AND INDEX_NAME = 'idx_learn_card') = 0, 'ALTER TABLE `anki_card` ADD KEY `idx_learn_card` (`learn_card_id`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'anki_progress' AND INDEX_NAME = 'uk_user_anki') = 0, 'ALTER TABLE `anki_progress` ADD UNIQUE KEY `uk_user_anki` (`user_id`, `anki_card_id`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'anki_progress' AND INDEX_NAME = 'idx_user_bootcamp_due') = 0, 'ALTER TABLE `anki_progress` ADD KEY `idx_user_bootcamp_due` (`user_id`, `bootcamp_id`, `due_date`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'punch_record' AND INDEX_NAME = 'uk_user_bootcamp_date') = 0, 'ALTER TABLE `punch_record` ADD UNIQUE KEY `uk_user_bootcamp_date` (`user_id`, `bootcamp_id`, `punch_date`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_record' AND INDEX_NAME = 'uk_user_active') = 0, 'ALTER TABLE `practice_record` ADD UNIQUE KEY `uk_user_active` (`user_id`, `active_key`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_record' AND INDEX_NAME = 'idx_user_active_time') = 0, 'ALTER TABLE `practice_record` ADD KEY `idx_user_active_time` (`user_id`, `last_active_time`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_answer' AND INDEX_NAME = 'uk_record_question') = 0, 'ALTER TABLE `practice_answer` ADD UNIQUE KEY `uk_record_question` (`record_id`, `question_id`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'practice_answer' AND INDEX_NAME = 'idx_user_question') = 0, 'ALTER TABLE `practice_answer` ADD KEY `idx_user_question` (`user_id`, `question_id`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'error_question' AND INDEX_NAME = 'uk_user_question') = 0, 'ALTER TABLE `error_question` ADD UNIQUE KEY `uk_user_question` (`user_id`, `question_id`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'error_question' AND INDEX_NAME = 'idx_user_mastered') = 0, 'ALTER TABLE `error_question` ADD KEY `idx_user_mastered` (`user_id`, `mastered`, `last_wrong_time`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'site_comment' AND INDEX_NAME = 'idx_target') = 0, 'ALTER TABLE `site_comment` ADD KEY `idx_target` (`target_type`, `target_id`, `root_id`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'site_comment' AND INDEX_NAME = 'idx_root') = 0, 'ALTER TABLE `site_comment` ADD KEY `idx_root` (`root_id`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'site_comment' AND INDEX_NAME = 'idx_user') = 0, 'ALTER TABLE `site_comment` ADD KEY `idx_user` (`user_id`, `post_time`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_favorite' AND INDEX_NAME = 'uk_user_target') = 0, 'ALTER TABLE `user_favorite` ADD UNIQUE KEY `uk_user_target` (`user_id`, `target_type`, `target_id`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_favorite' AND INDEX_NAME = 'idx_target') = 0, 'ALTER TABLE `user_favorite` ADD KEY `idx_target` (`target_type`, `target_id`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_message' AND INDEX_NAME = 'idx_user') = 0, 'ALTER TABLE `user_message` ADD KEY `idx_user` (`user_id`, `read_flag`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'points_record' AND INDEX_NAME = 'uk_user_rule_biz') = 0, 'ALTER TABLE `points_record` ADD UNIQUE KEY `uk_user_rule_biz` (`user_id`, `rule_code`, `biz_key`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'points_record' AND INDEX_NAME = 'idx_user_date') = 0, 'ALTER TABLE `points_record` ADD KEY `idx_user_date` (`user_id`, `award_date`, `rule_code`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'user_profile' AND INDEX_NAME = 'uk_user') = 0, 'ALTER TABLE `user_profile` ADD UNIQUE KEY `uk_user` (`user_id`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'mind_map' AND INDEX_NAME = 'idx_user') = 0, 'ALTER TABLE `mind_map` ADD KEY `idx_user` (`user_id`, `edit_time`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'mind_map' AND INDEX_NAME = 'idx_category') = 0, 'ALTER TABLE `mind_map` ADD KEY `idx_category` (`category_id`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'site_config' AND INDEX_NAME = 'uk_key') = 0, 'ALTER TABLE `site_config` ADD UNIQUE KEY `uk_key` (`config_key`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'media_file' AND INDEX_NAME = 'uk_stored_name') = 0, 'ALTER TABLE `media_file` ADD UNIQUE KEY `uk_stored_name` (`stored_name`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'media_file_ref' AND INDEX_NAME = 'uk_media_owner_field') = 0, 'ALTER TABLE `media_file_ref` ADD UNIQUE KEY `uk_media_owner_field` (`media_file_id`, `owner_type`, `owner_id`, `field`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'media_file_ref' AND INDEX_NAME = 'idx_owner') = 0, 'ALTER TABLE `media_file_ref` ADD KEY `idx_owner` (`owner_type`, `owner_id`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'media_file_ref' AND INDEX_NAME = 'idx_media') = 0, 'ALTER TABLE `media_file_ref` ADD KEY `idx_media` (`media_file_id`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'thesis_project' AND INDEX_NAME = 'idx_user') = 0, 'ALTER TABLE `thesis_project` ADD KEY `idx_user` (`user_id`, `edit_time`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'thesis' AND INDEX_NAME = 'idx_user') = 0, 'ALTER TABLE `thesis` ADD KEY `idx_user` (`user_id`, `edit_time`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'thesis' AND INDEX_NAME = 'idx_status') = 0, 'ALTER TABLE `thesis` ADD KEY `idx_status` (`status`, `submit_time`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'thesis' AND INDEX_NAME = 'idx_project') = 0, 'ALTER TABLE `thesis` ADD KEY `idx_project` (`project_id`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_skill' AND INDEX_NAME = 'idx_prompt') = 0, 'ALTER TABLE `ai_skill` ADD KEY `idx_prompt` (`prompt_id`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_skill' AND INDEX_NAME = 'idx_model') = 0, 'ALTER TABLE `ai_skill` ADD KEY `idx_model` (`model_id`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_chat' AND INDEX_NAME = 'idx_user') = 0, 'ALTER TABLE `ai_chat` ADD KEY `idx_user` (`user_id`, `last_time`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_chat_message' AND INDEX_NAME = 'idx_chat') = 0, 'ALTER TABLE `ai_chat_message` ADD KEY `idx_chat` (`chat_id`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_chat_message' AND INDEX_NAME = 'idx_user_time') = 0, 'ALTER TABLE `ai_chat_message` ADD KEY `idx_user_time` (`user_id`, `send_time`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_grading' AND INDEX_NAME = 'idx_thesis') = 0, 'ALTER TABLE `ai_grading` ADD KEY `idx_thesis` (`thesis_id`, `status`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_grading' AND INDEX_NAME = 'idx_status') = 0, 'ALTER TABLE `ai_grading` ADD KEY `idx_status` (`status`, `generate_time`)', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;

-- -------------------------------------------------------------
-- 菜单（权限码）列表
-- menu_type：1-目录 2-页面 3-按钮
-- auth_code_list 与后端 @FcCheckAuth(values=...) 一一对应
-- -------------------------------------------------------------
INSERT IGNORE INTO menu (id, name, menu_type, order_num, route_key, menu_key, auth_code_list, is_enabled, create_time,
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
INSERT IGNORE INTO `role` (id, name, order_num, is_enabled, create_time, update_time, operator, is_uk_deleted)
VALUES (1, '超级管理员', 1, 1, '2024-10-26 10:42:49', '2024-10-26 22:35:22', 2, 0),
       (2, '默认角色', 999, 1, '2024-10-26 10:42:49', '2024-10-26 18:20:11', 2, 0);



-- -------------------------------------------------------------
-- 角色-菜单：超级管理员拥有全部权限
-- -------------------------------------------------------------
INSERT IGNORE INTO role_menu (id, role_id, menu_id, create_time, update_time, operator, is_deleted)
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
INSERT IGNORE INTO website_cate (id, user_id, name, order_num, create_time, update_time, is_deleted)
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
    SELECT '文件和视频管理' AS name, 2 AS menu_type, 56 AS order_num, '/admin/media' AS route_key, 'media:page' AS menu_key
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

UPDATE menu SET name = '文件和视频管理'
WHERE menu_key = 'media:page' AND is_uk_deleted = 0 AND name <> '文件和视频管理';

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
    UNION ALL
    SELECT '回复模板管理' AS name, 2 AS menu_type, 90 AS order_num, '/admin/ai-reply' AS route_key, 'aiReply:page' AS menu_key
    UNION ALL
    SELECT '新增回复模板' AS name, 3 AS menu_type, 91 AS order_num, '/admin/ai-reply' AS route_key, 'aiReply:add' AS menu_key
    UNION ALL
    SELECT '编辑回复模板' AS name, 3 AS menu_type, 92 AS order_num, '/admin/ai-reply' AS route_key, 'aiReply:edit' AS menu_key
    UNION ALL
    SELECT '删除回复模板' AS name, 3 AS menu_type, 93 AS order_num, '/admin/ai-reply/{id}' AS route_key, 'aiReply:del' AS menu_key
    UNION ALL
    SELECT '发布回复模板' AS name, 3 AS menu_type, 94 AS order_num, '/admin/ai-reply/status/{id}/{status}' AS route_key, 'aiReply:status' AS menu_key
    UNION ALL
    SELECT '新增触发规则' AS name, 3 AS menu_type, 95 AS order_num, '/admin/ai-reply-trigger' AS route_key, 'aiReplyTrigger:add' AS menu_key
    UNION ALL
    SELECT '编辑触发规则' AS name, 3 AS menu_type, 96 AS order_num, '/admin/ai-reply-trigger' AS route_key, 'aiReplyTrigger:edit' AS menu_key
    UNION ALL
    SELECT '删除触发规则' AS name, 3 AS menu_type, 97 AS order_num, '/admin/ai-reply-trigger/{id}' AS route_key, 'aiReplyTrigger:del' AS menu_key
    UNION ALL
    SELECT '发布触发规则' AS name, 3 AS menu_type, 98 AS order_num, '/admin/ai-reply-trigger/status/{id}/{status}' AS route_key, 'aiReplyTrigger:status' AS menu_key
) t
WHERE NOT EXISTS (SELECT 1 FROM menu m WHERE m.menu_key = t.menu_key COLLATE utf8mb4_bin AND m.is_uk_deleted = 0);

INSERT INTO role_menu (role_id, menu_id, operator)
SELECT 1, m.id, 1 FROM menu m
WHERE m.is_uk_deleted = 0
  AND (m.menu_key LIKE 'thesis:%' OR m.menu_key LIKE 'aiModel:%' OR m.menu_key LIKE 'aiPrompt:%' OR m.menu_key LIKE 'aiSkill:%' OR m.menu_key LIKE 'aiGrading:%' OR m.menu_key LIKE 'aiReply:%' OR m.menu_key LIKE 'aiReplyTrigger:%')
  AND NOT EXISTS (SELECT 1 FROM role_menu rm WHERE rm.role_id = 1 AND rm.menu_id = m.id AND rm.is_deleted = 0);

-- -------------------------------------------------------------
-- 角色与用户管理权限（可重复执行），授予超级管理员
-- -------------------------------------------------------------
INSERT INTO menu (name, menu_type, order_num, route_key, menu_key, auth_code_list, is_enabled, operator, is_uk_deleted)
SELECT t.name, t.menu_type, t.order_num, t.route_key, t.menu_key, JSON_ARRAY(t.menu_key), 1, 1, 0
FROM (
    SELECT '角色管理' AS name, 2 AS menu_type, 32 AS order_num, '/admin/role' AS route_key, 'role:page' AS menu_key
    UNION ALL
    SELECT '新增角色' AS name, 3 AS menu_type, 33 AS order_num, '/admin/role' AS route_key, 'role:add' AS menu_key
    UNION ALL
    SELECT '编辑角色' AS name, 3 AS menu_type, 34 AS order_num, '/admin/role' AS route_key, 'role:edit' AS menu_key
    UNION ALL
    SELECT '分配用户角色' AS name, 3 AS menu_type, 35 AS order_num, '/admin/user' AS route_key, 'user:assignRole' AS menu_key
    UNION ALL
    SELECT '重置用户密码' AS name, 3 AS menu_type, 36 AS order_num, '/admin/user' AS route_key, 'user:resetPassword' AS menu_key
    UNION ALL
    SELECT '绑定用户训练营' AS name, 3 AS menu_type, 37 AS order_num, '/admin/user' AS route_key, 'user:bindBootcamp' AS menu_key
) t
WHERE NOT EXISTS (SELECT 1 FROM menu m WHERE m.menu_key = t.menu_key COLLATE utf8mb4_bin AND m.is_uk_deleted = 0);

INSERT INTO role_menu (role_id, menu_id, operator)
SELECT 1, m.id, 1 FROM menu m
WHERE m.is_uk_deleted = 0
  AND m.menu_key IN ('role:page', 'role:add', 'role:edit', 'role:del', 'user:assignRole', 'user:resetPassword', 'user:bindBootcamp')
  AND NOT EXISTS (SELECT 1 FROM role_menu rm WHERE rm.role_id = 1 AND rm.menu_id = m.id AND rm.is_deleted = 0);

-- 解题助手初始模板和触发规则。已有同编码或同名记录时跳过，不覆盖后台已改内容。
INSERT INTO ai_reply_template (name, code, description, content, status, order_num)
SELECT '讲解该题', 'explain', '按得分点讲解当前题', '本次按「讲解该题」模板回复。只使用随后给出的当前题目上下文，不要编造上下文没有的条件。
按下面顺序输出，每一节都要有标题：
1. 科目标题：写科目和题型，不复述无关内容。
2. 答案/核心观点：先给出结论。上下文尚未公布答案时，只根据题干和选项推理，并说明这是推理。
3. 得分要点：列出阅卷时要写到的要点。
4. 详细解析：按题干条件逐步说明。
5. 选项排雷：选择题逐项说明为何保留或排除；问答题说明常见偏题写法。
6. 考点与备考建议：归纳考点和复习建议。', 1, 1
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM ai_reply_template WHERE code = 'explain' AND is_deleted = 0);

INSERT INTO ai_reply_template (name, code, description, content, status, order_num)
SELECT '生成模拟题', 'similar', '另写一道同类型练习', '本次按「生成模拟题」模板回复。另写一道与当前题同类型的新题，题干和选项必须新写，不要照抄当前题。
按下面顺序输出，每一节都要有标题：
1. 模拟题：标明这是新写的练习。
2. 题型：写单选、多选或问答。
3. 题干：写出新的题目。
4. 选项：选择题列出选项；问答题写“无选项”。
5. 参考答案：给出这道新题的答案。
6. 解析与得分点：说明答案依据和得分点。
7. 考点与备考建议：归纳考点和复习建议。', 1, 2
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM ai_reply_template WHERE code = 'similar' AND is_deleted = 0);

INSERT INTO ai_reply_template (name, code, description, content, status, order_num)
SELECT '真题深度解析', 'deep', '请求讲解当前题时使用', '本次按「真题深度解析」模板回复。只使用随后给出的当前题目上下文，不要编造上下文没有的条件。
按下面顺序输出，每一节都要有标题：
1. 标题：写成「模板1：真题深度解析」。
2. 科目/题型：写科目和题型。
3. 答案/核心观点：先给出结论。上下文尚未公布答案时，只根据题干和选项推理，并说明这是推理。
4. 详细解析：可含背景、模式说明、选项辨析，以及易混淆点总结表。
5. 考点与备考建议：归纳考点。
6. 复习建议：写出可执行的复习安排。', 1, 3
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM ai_reply_template WHERE code = 'deep' AND is_deleted = 0);

INSERT INTO ai_reply_trigger (name, template_id, match_mode, rule_text, description, status, order_num)
SELECT '生成模拟题', t.id, 'keyword', '生成模拟题', '关键字触发模拟题模板', 1, 1
FROM ai_reply_template t
WHERE t.code = 'similar' AND t.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM ai_reply_trigger r WHERE r.name = '生成模拟题' AND r.is_deleted = 0)
LIMIT 1;

INSERT INTO ai_reply_trigger (name, template_id, match_mode, rule_text, description, status, order_num)
SELECT '讲解该题', t.id, 'keyword', '讲解该题', '关键字触发讲解模板', 1, 2
FROM ai_reply_template t
WHERE t.code = 'explain' AND t.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM ai_reply_trigger r WHERE r.name = '讲解该题' AND r.is_deleted = 0)
LIMIT 1;

INSERT INTO ai_reply_trigger (name, template_id, match_mode, rule_text, description, status, order_num)
SELECT '讲解当前题', t.id, 'explain_current', '当前题: 这道题目,这道题,当前题目,当前这题,当前题,这一题,本题,这题
讲解请求: 讲解,讲一下,讲下,讲讲,讲一遍,解析,解释,分析一下,分析下,怎么解,怎么做,如何解,如何做,解题思路,解题过程
排除: 模拟题,出一道,类似题,题库,下一题,上一题,别的题,其他题,其它题
单点: 考点是什么,答案是什么,选什么,对不对,是哪一个,知识点是什么
短请求上限: 16', '说法相近、都是在请求讲解当前题时触发', 1, 3
FROM ai_reply_template t
WHERE t.code = 'deep' AND t.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM ai_reply_trigger r WHERE r.name = '讲解当前题' AND r.is_deleted = 0)
LIMIT 1;

SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'article' AND COLUMN_NAME = 'exam_subject') = 0, 'ALTER TABLE `article` ADD COLUMN `exam_subject` varchar(32) NOT NULL DEFAULT '''' COMMENT ''考试科目，空表示未归属''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'question' AND COLUMN_NAME = 'exam_subject') = 0, 'ALTER TABLE `question` ADD COLUMN `exam_subject` varchar(32) NOT NULL DEFAULT '''' COMMENT ''考试科目，空表示未归属''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;
SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'anki_card' AND COLUMN_NAME = 'exam_subject') = 0, 'ALTER TABLE `anki_card` ADD COLUMN `exam_subject` varchar(32) NOT NULL DEFAULT '''' COMMENT ''考试科目，空表示未归属''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;

-- 已有单篇关联补进关联表。已有记录跳过，不改原卡片上的 article_id。
INSERT INTO learn_card_article (learn_card_id, article_id, order_num)
SELECT c.id, c.article_id, 1
FROM learn_card c
WHERE c.article_id IS NOT NULL AND c.is_deleted = 0
  AND NOT EXISTS (
    SELECT 1 FROM learn_card_article a
    WHERE a.learn_card_id = c.id AND a.article_id = c.article_id
  );

-- 已有文章头图若指向本站上传文件，补上引用。已有记录跳过。
INSERT INTO media_file_ref (media_file_id, owner_type, owner_id, field, owner_title)
SELECT m.id, 'article', a.id, 'picture', LEFT(a.title, 128)
FROM article a
INNER JOIN media_file m ON a.picture LIKE CONCAT('%', m.stored_name)
WHERE a.is_deleted = 0 AND m.is_deleted = 0 AND a.picture <> ''
  AND NOT EXISTS (
    SELECT 1 FROM media_file_ref r
    WHERE r.media_file_id = m.id AND r.owner_type = 'article' AND r.owner_id = a.id AND r.field = 'picture'
  );

-- 已有训练营主图若指向本站上传文件，补上引用。已有记录跳过。
INSERT INTO media_file_ref (media_file_id, owner_type, owner_id, field, owner_title)
SELECT m.id, 'bootcamp', b.id, 'picture', LEFT(b.title, 128)
FROM bootcamp b
INNER JOIN media_file m ON b.picture LIKE CONCAT('%', m.stored_name)
WHERE b.is_deleted = 0 AND m.is_deleted = 0 AND b.picture <> ''
  AND NOT EXISTS (
    SELECT 1 FROM media_file_ref r
    WHERE r.media_file_id = m.id AND r.owner_type = 'bootcamp' AND r.owner_id = b.id AND r.field = 'picture'
  );

-- 默认账号 ToHeroAdmin：账号仍由后端启动创建。账号已存在时补上最高权限。
-- 超级管理员 role_id = 1；会员到期为空或已过期时写成当前北京时间加 100 年。
-- 仍有效的会员期保持原值。重复执行不插入重复角色。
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

-- -------------------------------------------------------------
-- 数据来源（可重复执行）
-- 站点同步、界面新增、假数据、AI 生成分开标记。内置来源缺的补上，不改已有名称以外的业务数据。
-- -------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `data_source` (
    `id` int(11) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `code` varchar(32) NOT NULL COMMENT '来源编码，站点用来源站标识，如 a、b',
    `name` varchar(64) NOT NULL COMMENT '来源名称',
    `kind` varchar(16) NOT NULL COMMENT '类型：site-站点同步 manual-界面新增 fake-假数据 ai-AI生成',
    `site_url` varchar(255) NOT NULL DEFAULT '' COMMENT '站点地址，非站点来源为空',
    `remark` varchar(200) NOT NULL DEFAULT '' COMMENT '说明',
    `builtin` tinyint(1) NOT NULL DEFAULT '0' COMMENT '内置来源：1-不可删除',
    `order_num` int(11) unsigned NOT NULL DEFAULT '999' COMMENT '顺序号,升序排序',
    `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `is_deleted` tinyint(1) NOT NULL DEFAULT '0' COMMENT '删除状态，0未删除，1删除',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='数据来源';

SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'article' AND COLUMN_NAME = 'data_source') = 0, 'ALTER TABLE `article` ADD COLUMN `data_source` varchar(32) NOT NULL DEFAULT '''' COMMENT ''数据来源编码，空表示未标记''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;

SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'course' AND COLUMN_NAME = 'data_source') = 0, 'ALTER TABLE `course` ADD COLUMN `data_source` varchar(32) NOT NULL DEFAULT '''' COMMENT ''数据来源编码，空表示未标记''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;

SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'website' AND COLUMN_NAME = 'data_source') = 0, 'ALTER TABLE `website` ADD COLUMN `data_source` varchar(32) NOT NULL DEFAULT '''' COMMENT ''数据来源编码，空表示未标记''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;

SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'paper' AND COLUMN_NAME = 'data_source') = 0, 'ALTER TABLE `paper` ADD COLUMN `data_source` varchar(32) NOT NULL DEFAULT '''' COMMENT ''数据来源编码，空表示未标记''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;

SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'paper_cate' AND COLUMN_NAME = 'data_source') = 0, 'ALTER TABLE `paper_cate` ADD COLUMN `data_source` varchar(32) NOT NULL DEFAULT '''' COMMENT ''数据来源编码，空表示未标记''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;

SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'question' AND COLUMN_NAME = 'data_source') = 0, 'ALTER TABLE `question` ADD COLUMN `data_source` varchar(32) NOT NULL DEFAULT '''' COMMENT ''数据来源编码，空表示未标记''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;

SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'bootcamp' AND COLUMN_NAME = 'data_source') = 0, 'ALTER TABLE `bootcamp` ADD COLUMN `data_source` varchar(32) NOT NULL DEFAULT '''' COMMENT ''数据来源编码，空表示未标记''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;

SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'learn_card' AND COLUMN_NAME = 'data_source') = 0, 'ALTER TABLE `learn_card` ADD COLUMN `data_source` varchar(32) NOT NULL DEFAULT '''' COMMENT ''数据来源编码，空表示未标记''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;

SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'anki_card' AND COLUMN_NAME = 'data_source') = 0, 'ALTER TABLE `anki_card` ADD COLUMN `data_source` varchar(32) NOT NULL DEFAULT '''' COMMENT ''数据来源编码，空表示未标记''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;

SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'knowledge_category' AND COLUMN_NAME = 'data_source') = 0, 'ALTER TABLE `knowledge_category` ADD COLUMN `data_source` varchar(32) NOT NULL DEFAULT '''' COMMENT ''数据来源编码，空表示未标记''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;

SET @fc_ddl := IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ai_grading' AND COLUMN_NAME = 'data_source') = 0, 'ALTER TABLE `ai_grading` ADD COLUMN `data_source` varchar(32) NOT NULL DEFAULT '''' COMMENT ''数据来源编码，空表示未标记''', 'SELECT 1');
PREPARE fc_stmt FROM @fc_ddl;
EXECUTE fc_stmt;
DEALLOCATE PREPARE fc_stmt;

INSERT INTO data_source (code, name, kind, site_url, remark, builtin, order_num)
SELECT t.code, t.name, t.kind, t.site_url, t.remark, t.builtin, t.order_num
FROM (
    SELECT 'fake' AS code, '假数据' AS name, 'fake' AS kind, '' AS site_url, '自己造的测试数据' AS remark, 1 AS builtin, 1 AS order_num
    UNION ALL
    SELECT 'manual', '新增', 'manual', '', '后台或界面手动新增', 1, 2
    UNION ALL
    SELECT 'ai', 'AI生成', 'ai', '', '由模型生成并写入的数据', 1, 3
    UNION ALL
    SELECT 'fangcaicoding', 'fangcaicoding.cn', 'site', 'https://fangcaicoding.cn', '从该线上站同步', 0, 10
) t
WHERE NOT EXISTS (SELECT 1 FROM data_source s WHERE s.code = t.code);

-- 数据来源管理权限（可重复执行），授予超级管理员
INSERT INTO menu (name, menu_type, order_num, route_key, menu_key, auth_code_list, is_enabled, operator, is_uk_deleted)
SELECT t.name, t.menu_type, t.order_num, t.route_key, t.menu_key, JSON_ARRAY(t.menu_key), 1, 1, 0
FROM (
    SELECT '数据来源' AS name, 2 AS menu_type, 90 AS order_num, '/admin/data-source' AS route_key, 'dataSource:page' AS menu_key
    UNION ALL
    SELECT '维护数据来源' AS name, 3 AS menu_type, 91 AS order_num, '/admin/data-source' AS route_key, 'dataSource:edit' AS menu_key
    UNION ALL
    SELECT '按来源导出' AS name, 3 AS menu_type, 92 AS order_num, '/admin/data-source/export' AS route_key, 'dataSource:export' AS menu_key
) t
WHERE NOT EXISTS (SELECT 1 FROM menu m WHERE m.menu_key = t.menu_key COLLATE utf8mb4_bin AND m.is_uk_deleted = 0);

INSERT INTO role_menu (role_id, menu_id, operator)
SELECT 1, m.id, 1 FROM menu m
WHERE m.is_uk_deleted = 0
  AND m.menu_key LIKE 'dataSource:%'
  AND NOT EXISTS (SELECT 1 FROM role_menu rm WHERE rm.role_id = 1 AND rm.menu_id = m.id AND rm.is_deleted = 0);

-- -------------------------------------------------------------
-- 五个正式训练营（可重复执行）
-- 按营名判断：已有的跳过，缺的补上。不改已有行，不插入重复行，不清空库。
-- -------------------------------------------------------------
INSERT INTO bootcamp (title, summary, picture, exam_tag, subject_tag, camp_type, start_date, end_date, anki_vip_only, exam_name, exam_date, daily_card_count, status, order_num, data_source)
SELECT '信息系统项目管理师', '信息系统项目管理师训练营入口。课件稍后补充。', '/bootcamp-cover-pm.jpg', '', '信息系统项目管理师', '必过营',
       '2026-12-31', '2027-01-18', 0, '', NULL, 1, 1, 1, ''
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM bootcamp WHERE title = '信息系统项目管理师' AND is_deleted = 0);

INSERT INTO bootcamp (title, summary, picture, exam_tag, subject_tag, camp_type, start_date, end_date, anki_vip_only, exam_name, exam_date, daily_card_count, status, order_num, data_source)
SELECT '系统分析师', '系统分析师训练营入口。课件稍后补充。', '/bootcamp-cover-analyst.jpg', '', '系统分析师', '必过营',
       '2026-12-31', '2027-01-18', 0, '', NULL, 1, 1, 2, ''
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM bootcamp WHERE title = '系统分析师' AND is_deleted = 0);

INSERT INTO bootcamp (title, summary, picture, exam_tag, subject_tag, camp_type, start_date, end_date, anki_vip_only, exam_name, exam_date, daily_card_count, status, order_num, data_source)
SELECT '系统架构设计师', '系统架构设计师训练营入口。今天是结构示例卡片，其后十八天各对应一份课件正文。', '/bootcamp-cover-architect.jpg', '', '系统架构设计师', '必过营',
       '2026-12-31', '2027-01-18', 0, '', NULL, 1, 1, 3, ''
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM bootcamp WHERE title = '系统架构设计师' AND is_deleted = 0);

INSERT INTO bootcamp (title, summary, picture, exam_tag, subject_tag, camp_type, start_date, end_date, anki_vip_only, exam_name, exam_date, daily_card_count, status, order_num, data_source)
SELECT '网络规划设计师', '网络规划设计师训练营入口。课件稍后补充。', '/bootcamp-cover-network.jpg', '', '网络规划设计师', '必过营',
       '2026-12-31', '2027-01-18', 0, '', NULL, 1, 1, 4, ''
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM bootcamp WHERE title = '网络规划设计师' AND is_deleted = 0);

INSERT INTO bootcamp (title, summary, picture, exam_tag, subject_tag, camp_type, start_date, end_date, anki_vip_only, exam_name, exam_date, daily_card_count, status, order_num, data_source)
SELECT '系统规划与管理师', '系统规划与管理师训练营入口。课件稍后补充。', '/bootcamp-cover-planner.jpg', '', '系统规划与管理师', '必过营',
       '2026-12-31', '2027-01-18', 0, '', NULL, 1, 1, 5, ''
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM bootcamp WHERE title = '系统规划与管理师' AND is_deleted = 0);


SET FOREIGN_KEY_CHECKS = 1;
