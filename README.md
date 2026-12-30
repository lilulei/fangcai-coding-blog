# 项目结构总结 & 本地启动教程

> 本文基于仓库当前代码（`revision = 1.2.20250408`）整理，用于快速理解工程结构与跑通本地环境。若与代码不一致，以代码为准。

## 一、项目速览

一个**前后端分离的个人技术博客 / 知识付费站点**，包含前台展示、后台管理、微信生态接入、VIP 阅读限制与题库刷题等能力。

| 维度 | 内容 |
| --- | --- |
| 后端 | Spring Boot 3.3.2 + JDK 21 + MyBatis-Plus 3.5.7 + MySQL + Knife4j + Caffeine + Hutool + MapStruct |
| 前端 | Vue 3.4 + Vite 5 + Element Plus + Pinia + vue-router + md-editor-v3 |
| 后端端口 | `7000`，统一上下文路径 `/api`（接口文档：`/api/doc.html`） |
| 前端端口 | `8173`（Vite dev server），通过代理把 `/api` 转发到后端 |
| 模块形态 | Maven 多模块（聚合 POM + 可复用 starter + 业务应用） |
| 数据库 | 库名示例 `dev_tohero_blog`，字符集 `utf8mb4` |
| 在线体验 | https://fangcaicoding.cn/course/11/3 |

## 二、架构总览

```
浏览器 (Vue3 SPA, :8173)
        │  /api/**（axios baseURL = VITE_API_PATH）
        ▼
Vite dev proxy / Nginx 反向代理
        │
        ▼
fangcai-blog-app (Spring Boot, :7000, context-path=/api)
        │  依赖
        ├── fangcai-common-spring   →  全局异常、Jackson、请求体缓存、TraceId、logback
        │        └── fangcai-auth-starter  →  JWT + Cookie 登录态、@FcCheckAuth 鉴权拦截
        ├── fangcai-log-starter     →  @FcLog + AOP 操作日志（落库 log_record）
        └── fangcai-common-model    →  FcResult / 分页 / 异常体系 / 校验分组 / Knife4j 依赖
        │
        ▼
MySQL（MyBatis-Plus + mapper XML，本地 Caffeine 缓存）
```

分层约定：`controller → core/service（接口 + impl）→ core/mapper → MySQL`，`core/model` 下按 `entity / req / res / dto` 区分，`mapstruct` 负责 Entity ↔ DTO 转换。

## 三、目录结构

```
fangcai-coding-blog
├─ pom.xml                          聚合父 POM（用 ${revision} 统一版本，当前 1.2.20250408）
├─ fangcai-blog-app/                后端业务主应用（可执行 jar，主类 cn.fangcai.blog.AppApplication）
│  ├─ pom.xml                      依赖 MySQL、MyBatis-Plus、Caffeine、ip2region、图片处理、微信 XML
│  └─ src/main
│     ├─ java/cn/fangcai/blog
│     │  ├─ AppApplication.java      启动类（@ComponentScan "cn.fangcai.*"）
│     │  ├─ config/                 BlogAppProperties（默认角色 ID、微信 Token）、MybatisPlusConfig
│     │  ├─ consts/                 状态、阅读限制、错误码、用户常量等枚举
│     │  ├─ controller/
│     │  │  ├─ admin/               后台管理接口：文章、教程、题库、网站、配置、日志
│     │  │  ├─ rbac/                权限管理：菜单、角色、用户
│     │  │  └─ *PublicController    前台公开接口 + LoginController + WechatController
│     │  ├─ core/
│     │  │  ├─ mapper/              19 个 Mapper 接口
│     │  │  ├─ model/               entity（含 base 基类）/ req / res / dto
│     │  │  └─ service/             业务接口与 impl（文章、教程、题库、用户、VIP、微信、缓存等）
│     │  ├─ mapstruct/              Converter：Article / Course / Paper / User / Website / Log / Config
│     │  ├─ listener/               AppStartListener：启动时自动初始化超管账号
│     │  ├─ generator/              MyBatis-Plus 代码生成器
│     │  └─ uitls/                  缓存 Key、IP 归属地、图片压缩水印、字符串工具
│     └─ resources/
│        ├─ application.yml         端口 7000、context-path /api、profile=dev、blog-app-config
│        ├─ application-dev.yml     数据源（占位符注入）、SQL/日志级别、Knife4j、wx.token
│        ├─ application-prod.yml    生产数据源（仅数据源差异）
│        ├─ mapper/*.xml            18 个 Mapper XML
│        └─ assets/ip2region.xdb    IP 归属地离线库
├─ fangcai-spring-parent/           自研基础组件（复用型 starter）
│  ├─ fangcai-auth-starter/         JWT/Cookie 登录、@FcNotCheckLogin、@FcCheckAuth、拦截器、SM4 加解密
│  ├─ fangcai-log-starter/          @FcLog 注解 + AOP 切面 + 日志服务扩展点
│  ├─ fangcai-common-model/         FcResult、FcPageRes、PageReq、异常与错误码、校验分组
│  └─ fangcai-common-spring/        全局异常处理器、Jackson 配置、RequestCachingFilter、TraceId、logback.xml
├─ fangcai-blog-ui/                 前端工程（package name: blog-web）
│  ├─ vite.config.js                dev server 127.0.0.1:8173、/api 代理、@ 别名
│  ├─ .env                          VITE_API_PATH="/api"
│  ├─ .env.development              VITE_API_URL（默认注释，走 Vite 代理）
│  └─ src/
│     ├─ api/                       axiosInst（拦截器/统一错误处理）+ 按业务拆分的 api 文件
│     ├─ components/                公共 Vue 组件、css、指令（图片懒加载）、js（百度统计、md 配置、移动端）
│     ├─ layout/                    BasePage（前台）、AdminBasePage（后台侧边菜单，由路由生成）
│     ├─ router/                    路由守卫、导航配置，modules/ 下按模块注册前台与后台路由
│     ├─ stores/                    UserContextStore（Pinia + localStorage 持久化，权限码集合）
│     └─ views/                     前台：Home、Article、Course、CourseList、PaperList、PaperDetail、FcWebsite、EditArticle、bootcamp/*、practice/*、community/*、studio/*
│                                  后台：admin/AdminArticle、AdminCourse、AdminWebsite、AdminLogs、AdminPaperQuestion、AdminUser、AdminBootcamp、AdminLearnCard、AdminComment、AdminKnowledgeCategory、AdminMedia、AdminSiteConfig、AdminThesis、AdminAi*
├─ upgrade/                         SQL 与升级记录
│  ├─ init-sql.sql                  初版建表 DDL（历史快照）
│  ├─ init-latest.sql               最新建表 DDL（无数据，47 张表，与实体一致）
│  ├─ init-data.sql                 基础数据：菜单/权限、角色、角色-菜单、友链分类
│  ├─ upgrade-bootcamp.sql          已有数据库的训练营增量升级（可重复执行）
│  ├─ seed-bootcamp-dev.sql         训练营本地测试数据（可选，勿用于生产）
│  ├─ upgrade-practice.sql          已有数据库的刷题增量升级（可重复执行）
│  ├─ seed-practice-dev.sql         刷题本地测试数据（可选，勿用于生产）
│  ├─ upgrade-community.sql         已有数据库的站点公共能力增量升级（可重复执行）
│  ├─ seed-community-dev.sql        站点公共能力本地测试数据（可选，勿用于生产）
│  ├─ upgrade-ai-thesis.sql         已有数据库的论文与 AI 增量升级（可重复执行）
│  ├─ seed-ai-thesis-dev.sql        论文与 AI 本地测试数据（可选，勿用于生产）
│  ├─ upgrade-ui-align.sql          已有数据库的界面对齐增量升级（可重复执行）
│  ├─ seed-ui-align-dev.sql         界面对齐本地测试数据（可选，勿用于生产）
│  └─ migration.md                  按版本记录的结构变更与补丁 SQL
└─ LICENSE
```

## 四、功能与模块对应

| 业务域 | 前台页面 | 后台页面 | 后端入口 |
| --- | --- | --- | --- |
| 文章 | `Article.vue`、`Home.vue`、`EditArticle.vue` | `AdminArticle.vue` | `ArticlePublicController`、`admin/ArticleController` |
| 教程/专栏 | `CourseList.vue`、`Course.vue` | `AdminCourse.vue` | `/article/public/course/*`、`admin/CourseController` |
| 网站导航 | `FcWebsite.vue` | `AdminWebsite.vue` | `WebsitePublicController`、`admin/WebsiteController` |
| 题库刷题 | `PaperList.vue`、`PaperDetail.vue`、`practice/*`（每日一练、错题、刷题记录） | `AdminPaperQuestion.vue` | `PaperPublicController`、`PracticeController`、`admin/PaperController` |
| 训练营 | `bootcamp/*`（列表、首页、教程、卡片详情、Anki 复习） | `AdminBootcamp.vue`、`AdminLearnCard.vue` | `BootcampPublicController`、`BootcampStudyController`、`admin/BootcampAdminController`、`admin/LearnCardAdminController` |
| 站点公共能力 | `community/*`（评论、收藏、站内信、积分、个人中心、思维导图） | `AdminComment.vue`、`AdminKnowledgeCategory.vue`、`AdminMedia.vue`、`AdminSiteConfig.vue` | `CommunityPublicController`、`CommunityController`、`admin/CommunityAdminController` |
| 论文、AI、海报 | `studio/*`（论文、项目背景、批阅记录、AI 对话、海报生成） | `AdminThesis.vue`、`AdminAiModel.vue`、`AdminAiPrompt.vue`、`AdminAiSkill.vue`、`AdminAiGrading.vue` | `ThesisController`、`AiController`、`admin/StudioAdminController` |
| 登录/用户 | 登录弹窗、微信扫码 | `AdminUser.vue` | `LoginController`、`rbac/UserController` |
| 权限（RBAC） | 按 `authCodeSet` 动态显示按钮 | 菜单/角色管理接口 | `rbac/MenuController`、`rbac/RoleController` |
| 日志 | — | `AdminLogs.vue` | `admin/LogRecordController` |
| 微信 | 扫码登录、公众号关键词回复 | 微信配置接口 | `WechatController`、`admin/ConfigController` |
| VIP | VIP 挂件、兑换、阅读限制 | 用户 VIP 管理 | `user/exchangeVip/{token}`、`VipToken*` |

## 五、启动前必须知道的关键约定

1. **数据库连接不写死在 yml 里**，`application-dev.yml` / `application-prod.yml` 用的是占位符，必须在启动参数或环境变量中提供：

   | 占位符 | 含义 | 示例 |
   | --- | --- | --- |
   | `fangcai.db.url` | MySQL 地址（dev 含端口） | `localhost:3306` |
   | `fangcai.db.name` | 数据库名 | `fangcai_blog` |
   | `fangcai.db.user` | 用户名 | `root` |
   | `fangcai.db.pwd` | 密码 | `123456` |
   | `wx.token` | 微信 Token，`BlogAppProperties` 有 `@NotBlank` 校验，**缺失会启动失败** | dev 默认 `test` |

2. **首次启动会自动创建超管账号**：`AppStartListener` 检测 `login_name = ToHeroAdmin`，不存在则注册并**随机生成 16 位密码打印在启动日志里**（`ERROR` 级别，注意去日志里捞），但**不会自动授权**，需要手工执行一次授权 SQL：

   ```sql
   INSERT INTO user_role (user_id, role_id, operator)
   VALUES ((SELECT id FROM user WHERE login_name = 'ToHeroAdmin'),
           (SELECT id FROM role WHERE name = '超级管理员'), 1);
   ```

3. **角色 ID 约定**：`role.id = 1` 是「超级管理员」，`role.id = 2` 是「默认角色」（`blog-app-config.default-role-id: 2`，注册用户自动绑定）。

4. **`init-latest.sql` 已与当前代码实体对齐**（2026-12 修正），包含 `article.limit_type`、`user.avatar_str`、`user.vip_end_time` 等历史增量字段，**新库直接导入即可，无需再打补丁 DDL**。

   > 只有「早期建好、之后没跟过升级」的旧库才需要按 `upgrade/migration.md` 补字段，判断方式是查询报 `Unknown column 'limit_type' / 'avatar_str' / 'vip_end_time'`。

5. **项目不含文件上传/OSS 服务**：文章头图、二维码等均为外部 URL 直链，`ImageUtil` 只是本地图片压缩加水印的工具类（带 `main` 方法，非接口）。

6. **本地统一使用 `127.0.0.1`**：Vite 监听 `127.0.0.1:8173`，`/api` 代理到 `http://127.0.0.1:7000`（可用环境变量 `FC_API_TARGET` 覆盖）。访问 `localhost` 会跳转到 `127.0.0.1`，避免登录态 Cookie 因主机名不同而丢失。

7. **本地微信登录测试（默认关闭）**：后端启动时追加 `-Dblog-app-config.dev-wx-login-enabled=true`，前端开发环境的登录弹窗会出现「获取测试验证码」。该功能只在唯一激活的 profile 为 `dev` 且请求来自本机时可用，只能登录 `dev-wx-mock-<标识>` 测试账号。生产环境（`prod`）下即使打开开关也不会注册该接口，前端生产构建也不包含该入口。

8. **扩展路由与后台菜单**：在 `fangcai-blog-ui/src/router/modules/` 新建模块文件即可自动注册，字段说明见同目录 `core.js`。`adminRoutes` 自动要求登录并生成后台菜单，`meta.authCode` 需与后端 `@FcCheckAuth` 一致。

9. **训练营模块**：列表、详情、卡片和教程公开访问；学习统计、打卡和 Anki 复习需要登录，且只读写当前用户的数据。训练营教程复用已有教程（`course`），在后台关联；每张知识卡片可在编辑时配置一张 Anki 卡片。新建内容默认未发布。日期按东八区计算。

10. **刷题模块**：题目支持问答、单选和多选，已有题目保持为问答题。选择题由服务端判分，多选题需全部选对；问答题可保存作答并对照参考答案，不判分。作答、每日一练、错题和刷题记录需要登录，且只读写当前用户的数据。每日一练每个科目每天 5 道选择题。答错的选择题进入错题记录，重练答对或手动标记后归为已掌握。题型、选项和科目考试日期在后台「题库管理」中设置。

11. **站点公共能力**：文章、知识卡片和题目可评论、收藏。评论按纯文本保存和显示，服务端拒绝脚本类标记；受限文章的评论仅对有全文阅读权限的用户开放。站内信、积分、个人中心和思维导图需要登录，且只读写当前用户的数据，入口在右上角铃铛和头像弹窗。积分只由服务端按规则发放（签到、训练营打卡、学完卡片、完成每日一练、发表评论），同一事项不重复发放，分值可在后台「通用配置」调整。AI 对话成功回复后按模型配置的每轮积分扣减（默认 1，设为 0 免费），消费不影响等级。训练营中任一卡片设置计划日期后，“今日卡片”按日期安排，否则按每日卡片数顺延。知识分类用于归类思维导图。媒体文件仅限后台上传，支持 PNG、JPG、GIF、WebP、PDF，单个不超过 5MB，默认存放在 `./media-files`，可用 `-Dblog-app-config.media-dir=/data/media` 指定，部署时请使用持久化目录。

## 六、本地启动教程

### 1. 环境准备

| 组件 | 版本要求 | 校验命令 |
| --- | --- | --- |
| JDK | 21（必须，`maven.compiler.source=21`） | `java -version` |
| Maven | 3.8+ | `mvn -v` |
| MySQL | 5.7.44 / 8.0（连接器为 8.0.30） | `mysql -uroot -p -e "select version()"` |
| Node.js | 20 LTS | `node -v` / `npm -v` |
| Git | 任意较新版本 | `git --version` |

### 2. 初始化数据库

```sql
-- 1) 建库（库名可自定，需与 fangcai.db.name 一致）
CREATE DATABASE `fangcai_blog` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
```

按顺序执行脚本（建议用 Navicat / DataGrip / `mysql` 命令行，注意文件为 UTF-8）：

```bash
mysql -uroot -p fangcai_blog < upgrade/init-latest.sql   # 建表（47 张）
mysql -uroot -p fangcai_blog < upgrade/init-data.sql     # 菜单/权限/角色/友链分类
mysql -uroot -p fangcai_blog < upgrade/seed-bootcamp-dev.sql   # 可选：训练营本地测试数据
mysql -uroot -p fangcai_blog < upgrade/seed-practice-dev.sql   # 可选：刷题本地测试数据
mysql -uroot -p fangcai_blog < upgrade/seed-community-dev.sql  # 可选：站点公共能力本地测试数据
mysql -uroot -p fangcai_blog < upgrade/seed-ai-thesis-dev.sql  # 可选：论文与 AI 本地测试数据
mysql -uroot -p fangcai_blog < upgrade/seed-ui-align-dev.sql   # 可选：界面对齐本地测试数据
```

已有数据库升级训练营模块时执行 `upgrade/upgrade-bootcamp.sql`，升级刷题模块时执行 `upgrade/upgrade-practice.sql`，升级站点公共能力时执行 `upgrade/upgrade-community.sql`，升级论文与 AI 时执行 `upgrade/upgrade-ai-thesis.sql`，之后再执行 `upgrade/upgrade-ui-align.sql`。测试数据中的学习、复习、打卡、刷题、积分和站内信样例属于本地测试用户 `tester`，需开启本地微信登录测试后查看。

> `upgrade/init-sql.sql` 是初版快照，`init-latest.sql` 已包含它，**不要重复执行**。两个脚本都自带 `SET NAMES utf8mb4`，用命令行导入不会出现中文乱码。

### 3. 启动后端

**方式 A：IDEA**
1. 用 IDEA 打开根目录 `pom.xml`，等待 Maven 导入完成（JDK 设为 21）。
2. 在 `AppApplication` 的运行配置里，`VM options` 填入：

```
-Dfangcai.db.url=localhost:3306 -Dfangcai.db.name=fangcai_blog -Dfangcai.db.user=root -Dfangcai.db.pwd=123456 -Dwx.token=test
```

3. 运行 `cn.fangcai.blog.AppApplication`。

**方式 B：命令行**

```bash
# 根目录构建（多模块，必须先装父 POM 与 starter）
mvn -DskipTests clean install

# 运行（在根目录执行，jar 路径随版本号变化）
java -Dfangcai.db.url=localhost:3306 \
     -Dfangcai.db.name=fangcai_blog \
     -Dfangcai.db.user=root \
     -Dfangcai.db.pwd=123456 \
     -Dwx.token=test \
     -jar fangcai-blog-app/target/fangcai-blog-app-1.2.20250408.jar
```

启动成功日志会打印访问地址，并给出超管账号信息：

```
Application 'fangcai-blog-app' is running! Access URLs:
Local:  http://localhost:7000
接口文档地址: http://<ip>:7000/api/doc.html
----------------------------------------------------------
初始化账号成功
账号:  ToHeroAdmin
密码:  <16 位随机串，复制保存>
```

> 忘记密码或想重置：先从 `user` 表删除 `ToHeroAdmin` 记录，再重启应用会重新生成。
> 想用固定密码：改成先在前端注册普通账号，再手动把 `user_role` 指向 `role_id = 1`。

**给超管授权（必须手工执行一次）**

```sql
INSERT INTO user_role (user_id, role_id, operator)
VALUES ((SELECT id FROM `user` WHERE login_name = 'ToHeroAdmin'),
        (SELECT id FROM `role` WHERE name = '超级管理员'),
        1);
```

**配置 AI 模型服务（可选）**

未配置时，AI 对话和阅卷审核页面会显示“AI 服务尚未配置”，其余功能不受影响。密钥和接口地址只通过后端进程的环境变量提供，不要写进仓库或配置文件。

| 环境变量 | 说明 |
| --- | --- |
| `FANGCAI_AI_API_KEY` | 模型服务的 API Key |
| `FANGCAI_AI_BASE_URL` | 兼容 OpenAI Chat Completions 的接口根地址，如 `https://api.example.com/v1`，后端会请求其下的 `/chat/completions`。必须是 https，仅本机地址允许 http |
| `FANGCAI_AI_DAILY_LIMIT` | 可选，每位用户每天的对话次数上限，默认 50 |

```bash
read -rs FANGCAI_AI_API_KEY && export FANGCAI_AI_API_KEY   # 输入不回显，也不进入命令历史
export FANGCAI_AI_BASE_URL=https://api.example.com/v1
java ... -jar fangcai-blog-app/target/fangcai-blog-app-1.2.20250408.jar
```

在 IDEA 中启动时，把这些变量填到运行配置的 `Environment variables`。重启后到后台「AI 管理 → 模型配置」确认状态，新增并发布至少一个模型，模型标识填写服务商提供的 `model` 参数。接口地址不开放给后台修改，以免密钥被发往其他服务器；浏览器只能拿到“是否已配置”。

### 4. 启动前端

```bash
cd fangcai-blog-ui

npm install
npm run dev
```

访问 `http://127.0.0.1:8173`。

- 前台：首页文章列表、`/courses` 教程、`/papers` 刷题、`/daily-practice` 每日一练、`/error-questions` 错题、`/paper/records` 刷题记录、`/bootcamps` 训练营、`/website` 资源、`/user-profile` 个人中心、`/messages` 站内信、`/normal-points` 积分、`/points-records` 积分记录、`/mind-map` 思维导图
- 后台：`/admin`（跳到第一个有权限的菜单）、`/admin/article`、`/admin/course`、`/admin/website`、`/admin/logs`、`/admin/paperQue`、`/admin/user`、`/admin/bootcamp`、`/admin/learn-card`、`/admin/comment`、`/admin/knowledge-category`、`/admin/media`、`/admin/site-config`
- 接口文档：`http://127.0.0.1:7000/api/doc.html`

### 5. 启动验证清单

| 检查项 | 预期 |
| --- | --- |
| `http://localhost:7000/api/doc.html` | Knife4j 文档可打开，接口分组齐全 |
| `GET http://localhost:7000/api/login/getUser` | 返回 `{"code":200,...}`，未登录时 data 为 null |
| 前端首页 | 文章/教程列表正常渲染，无 502/401 报错 |
| 账号密码登录 | 登录后右上角显示昵称，后台按钮按权限出现 |
| `/admin/article` | 有超管角色时可进入并增删改查 |
| 前台刷题 | `/papers` 能取到试卷与题目 |

### 6. 生产部署要点

```bash
# 后端
mvn -DskipTests clean package
# 前端
cd fangcai-blog-ui && npm run build   # 产物 dist/
```

- 后端以 `--spring.profiles.active=prod` 启动，并注入 `fangcai.db.name/user/pwd` 与 `wx.token`（prod 配置没有默认 `wx.token`）。
- Nginx 托管 `dist/`，并把 `/api` 反代到 `http://127.0.0.1:7000/api`（后端自带 `/api` 前缀，注意不要重复拼接）。
- 前端用的是 `createWebHistory`，Nginx 需要 `try_files $uri $uri/ /index.html;`，否则刷新子路由 404。
- 生产建议显式配置 `fangcai.auth.cookie.domain` 与 `fangcai.auth.cookie.secure=true`（走 HTTPS），否则跨域下登录态 Cookie 可能不生效。

## 七、常见问题

| 现象 | 原因与处理 |
| --- | --- |
| 启动报 `Could not resolve placeholder 'fangcai.db.url'` | 没传数据库 JVM 参数，按第六节补齐 4 个 `-Dfangcai.db.*` |
| 启动报 `微信Token不能为空` | 缺少 `-Dwx.token=xxx`（`BlogAppProperties` 强校验） |
| `Unknown column 'limit_type'` / `avatar_str` / `vip_end_time` | 用的是旧库或旧的 `init-latest.sql`，按 `upgrade/migration.md` 补字段，或直接重建库 |
| 前端接口全部 502 | 确认后端已在 `127.0.0.1:7000` 启动，或用 `FC_API_TARGET` 指定后端地址 |
| 登录成功但刷新后掉登录态 | Cookie 域/secure 配置与访问域名不匹配，或前端与后端不同源导致 Cookie 被丢弃 |
| 后台菜单进不去 / 403 | 当前账号没有对应 `authCode`，检查 `user_role`、`role_menu` 是否给到超管角色 |
| 生产环境刷新页面 404 | Nginx 缺 `try_files ... /index.html` 回退 |
| 启动报 `Public Key Retrieval is not allowed` | MySQL 8 默认认证方式所致，可将本地数据库用户改为 `mysql_native_password` |
| 数据库时区不对/时间差 8 小时 | 连接串已固定 `serverTimezone=GMT+8`，检查 MySQL 服务端时区与 `create_time` 默认值 |

---

以下为项目原始 README 内容（作者介绍、技术栈、更新日志、交流方式等）。

---

本文转载自-方才coding的博客，原文链接：[https://fangcaicoding.cn/course/11/3](https://fangcaicoding.cn/course/11/3)

>Hello 我是方才，8人后端研发leader、7年后端经验、4年团队管理&架构经验。
>
> <font color="red">专注于分享成体系的编程知识、职场经验、个人成长历程等！</font>
>
> <font color="red">文末，方才送你一份优质的技术资料，记得领取哟！</font>


## 关于本站

本站的研发文档，包括设计思路、业务架构说明、技术架构说明、部署手册、开发教程等等，均在 [https://fangcaicoding.cn/course/11/3](https://fangcaicoding.cn/course/11/3)  专栏持续更新。该地址也是本开源项目的在线体验地址。

本站代码已全部开源：

- gitee：https://gitee.com/fangcaicoding/fangcai-coding-blog
- github：https://github.com/FangCaiCoding/fangcai-coding-blog

本站整体采用前后端分离的架构：

后端：

| 技术栈       | 版本   | 备注                                                         |
| ------------ | ------ | ------------------------------------------------------------ |
| SpringBoot   | 3.3.2  | https://docs.spring.io/spring-boot/index.html                |
| oracle-jdk21 | 21.0.4 | https://www.oracle.com/java/technologies/downloads/#jdk21-windows |
| maven        | 3.8.8  | https://maven.apache.org/                                    |
| git          | 2.43.0 | https://git-scm.com/                                         |
| knife4j      | 4.4.0  | https://doc.xiaominfo.com/docs/quick-start                   |
| mybatis-plus | 3.5.7  | https://baomidou.com/getting-started/                        |
| Mysql        | 5.7.44 | https://dev.mysql.com/doc/refman/5.7/en/                     |
| Hutool-all   | 5.8.26 | https://doc.hutool.cn/pages/index/                           |

前端：

| 技术栈       | 版本            | 备注                                              |
| ------------ | --------------- | ------------------------------------------------- |
| Vue          | 3.4.37          | https://cn.vuejs.org/guide/quick-start.html       |
| vue-router   | 4.4.3           | https://router.vuejs.org/zh/guide/                |
| element-plus | 2.8.1           | https://element-plus.org/zh-CN/                   |
| axios        | 1.7.7           | https://axios-http.com/docs/api_intro             |
| pinia        | 2.2.2           | https://pinia.vuejs.org/introduction.html         |
| md-editor-v3 | 4.19.2          | https://imzbf.github.io/md-editor-v3/en-US/index  |
| node         | v20.18.0（LTS） | https://nodejs.org/en/download/prebuilt-installer |

## 关于“我”

From Zero To Hero！是我写博客以来，一直坚信的铭言。

只要我在走，哪怕很慢，也终将能积跬步以至千里！

加油少年！

- 欢迎添加作者好友，一起From Zero To Hero！

  <p><img src="https://fangcaicoding.cn/oss/assets/01-关于本站/image-20241027212832534.png" alt="image-20241027212832534" style="zoom:33%;" /></p>


- b站主页

  [方才coding的个人空间-方才coding个人主页-哔哩哔哩视频 (bilibili.com)](https://space.bilibili.com/407024147)

## 更新日志

### todo

- vip机制实现；
- 文章限制功能优化，增加vip阅读限制功能；
- 实现内容收藏功能，支持 文章 + 题目；
- 题库模块支持选择题类型的题目；
- 评论系统-低优先级；

### 20250309

- 实现题库功能，包括前台刷题功能+后台的基础管理功能；

- 调整广告位的实现，改为插槽机制；

- 前台文章编辑等按钮实现权限控制，动态控制按钮；

- 移动端整体适配优化，包括导航栏、专栏的目录、刷题模块的适配等；

- 日志starter组件优化，日志内容增加动态变量，增加可读性；

- 版本截图：

  - 刷题模块

  ![image-20250310210309139](https://fangcaicoding.cn/oss/assets/01-%E5%85%B3%E4%BA%8E%E6%9C%AC%E7%AB%99/image-20250310210309139.png)

  ![image-20250310210344962](https://fangcaicoding.cn/oss/assets/01-%E5%85%B3%E4%BA%8E%E6%9C%AC%E7%AB%99/image-20250310210344962-174161184949214.png)

  - 题库管理功能：

    ![image-20250310210914597](https://fangcaicoding.cn/oss/assets/01-%E5%85%B3%E4%BA%8E%E6%9C%AC%E7%AB%99/image-20250310210914597.png)

  - 前端的动态权限控制：

  ![image-20250310210743747](https://fangcaicoding.cn/oss/assets/01-%E5%85%B3%E4%BA%8E%E6%9C%AC%E7%AB%99/image-20250310210743747.png)

  - 日志组件完善：

    ![image-20250310211115226](https://fangcaicoding.cn/oss/assets/01-%E5%85%B3%E4%BA%8E%E6%9C%AC%E7%AB%99/image-20250310211115226.png)

  - 移动端适配结果：

    ![image-20250310211424003](https://fangcaicoding.cn/oss/assets/01-%E5%85%B3%E4%BA%8E%E6%9C%AC%E7%AB%99/image-20250310211424003.png)

### 20250118

- 增加用户基础信息编辑功能：头像和昵称；

- 后台管理：教程管理批量添加文章时，增加搜索功能；

- 版本截图：

  ![image-20250310205606923](https://fangcaicoding.cn/oss/assets/01-%E5%85%B3%E4%BA%8E%E6%9C%AC%E7%AB%99/image-20250310205606923.png)

  ![image-20250310205657832](https://fangcaicoding.cn/oss/assets/01-%E5%85%B3%E4%BA%8E%E6%9C%AC%E7%AB%99/image-20250310205657832.png)

### 20241129

- 增加`API`日志记录功能，按需记录用户操作；

- 前端用户上下文初始化机制更新，实现`clientId`标记；

- 调整后端项目包结构，便于后续扩展和维护；

- 持续调整前端`ApiService.js`封装，对`API`按业务类型管理，便于维护；

- 版本截图：

  ![image-20241202223651897](https://fangcaicoding.cn/oss/assets/01-%E5%85%B3%E4%BA%8E%E6%9C%AC%E7%AB%99/image-20241202223651897.png)

  ![image-20241202223724532](https://fangcaicoding.cn/oss/assets/01-%E5%85%B3%E4%BA%8E%E6%9C%AC%E7%AB%99/image-20241202223724532.png)

### 20241107

- 优化首页布局，增加固定广告栏；

- 教程详情页UI优化，增加基础信息展示；

- 优化文章详情页的目录树样式；

- 教程增加视频链接地址功能；

- 解决文章详情，从搜索列表点击文章无效bug；

- 解决pinia多实例导致登录状态无法响应式更新bug；

- 版本截图

  - 样式优化

    ![image-20241107202346621](https://fangcaicoding.cn/oss/assets/01-%E5%85%B3%E4%BA%8E%E6%9C%AC%E7%AB%99/image-20241107202346621.png)

### 20241030

- 阅读限制功能，实现登录阅读限制；
- 前端代码优化，抽象文章详情基础组件；
- 版本截图
  - ![image-20241107201949297](https://fangcaicoding.cn/oss/assets/01-%E5%85%B3%E4%BA%8E%E6%9C%AC%E7%AB%99/image-20241107201949297.png)

### 20241027

- 实现微信公众号扫码登录；
- 实现微信关键字回复功能，支持数据库配置，后台界面-todo；
- 实现RBAC权限管理-鉴权部分，后台管理页面-todo；
- 版本截图：
  - <img src="https://fangcaicoding.cn/oss/assets/01-关于本站/image-20241027212109588.png" alt="image-20241027212109588" style="zoom:67%;" />
  - ![image-20241027212123630](https://fangcaicoding.cn/oss/assets/01-关于本站/image-20241027212123630.png)
  - <img src="https://fangcaicoding.cn/oss/assets/01-关于本站/image-20241027212253994.png" alt="image-20241027212253994" style="zoom:50%;" />
  - ![image-20241027211920646](https://fangcaicoding.cn/oss/assets/01-关于本站/image-20241027211920646.png)
  - ![image-20241027212441097](https://fangcaicoding.cn/oss/assets/01-关于本站/image-20241027212441097.png)

### 20241024

- 优化教程路由，增加文章id，支持刷新后保持路由定位；
- 版本截图：

![image-20241025000222476](https://fangcaicoding.cn/oss/assets/01-关于本站/image-20241025000222476.png)

### 20241020

- 文章模板编辑功能-文章内容保存时支持维护文章模板；
- 网站导航；包括分类展示、访问量、后台管理等；
- 网页UI样式调整；
- 版本截图：

![image-20241021001157943](https://fangcaicoding.cn/oss/assets/01-关于本站/image-20241021001157943.png)

![image-20241021000748480](https://fangcaicoding.cn/oss/assets/01-关于本站/image-20241021000748480.png)

### 20241003

- 接入百度统计（0913就接入了，忘了记录日志）；

- 实现文章搜索功能；

- 教程列表增加封面展示；

- 后台管理功能实现：

  - 文章管理：curd+排序；
  - 教程管理：curd+教程文章列表维护；

- 版本截图：

  - 百度统计后台数据：

    ![image-20241004203542097](https://fangcaicoding.cn/oss/assets/01-关于本站/image-20241004203542097.png)

  - 全局搜索功能：

    ![image-20241004203057435](https://fangcaicoding.cn/oss/assets/01-关于本站/image-20241004203057435.png)

    ![image-20241004203128588](https://fangcaicoding.cn/oss/assets/01-关于本站/image-20241004203128588.png)

  - 后台文章管理：

    ![image-20241004203151010](https://fangcaicoding.cn/oss/assets/01-关于本站/image-20241004203151010.png)

    ![image-20241004203205919](https://fangcaicoding.cn/oss/assets/01-关于本站/image-20241004203205919.png)

  - 后台教程管理功能：

    ![image-20241004203233841](https://fangcaicoding.cn/oss/assets/01-关于本站/image-20241004203233841.png)![image-20241004203253486](https://fangcaicoding.cn/oss/assets/01-关于本站/image-20241004203253486.png)

    ![image-20241004203319227](https://fangcaicoding.cn/oss/assets/01-关于本站/image-20241004203319227.png)![image-20241004203339973](https://fangcaicoding.cn/oss/assets/01-关于本站/image-20241004203339973.png)

### 20240928

- 完成网站的公安备案；

- 实现文章通用模板功能，统一增加了自我介绍内容；

- 版本截图：

  ![image-20241004203754123](https://fangcaicoding.cn/oss/assets/01-关于本站/image-20241004203754123.png)



### 20240920

- 增加阅读数记录和展示；
- 统一封装前端css样式文件；
- 优化文章title展示样式；
- 更新专栏《从零到一，入门级编程指南》，增加文章1篇；

- 教程详情-版本截图：

![image-20240920224918822](https://fangcaicoding.cn/oss/assets/01-关于本站/image-20240920224918822.png)

### 20240917

- 增加导航栏；
- 实现（专栏）教程功能；
- 新增 ElasticSearch 系列文章；
- 优化前端组件的封装；

- 版本截图：

![image-20240918225145150](https://fangcaicoding.cn/oss/assets/01-关于本站/image-20240918225145150.png)

![image-20240918225159732](https://fangcaicoding.cn/oss/assets/01-关于本站/image-20240918225159732.png)

### 20240912

- 20240114 基于halo2.x 网站上线；
- 2020817 计划更新文章，halo出现bug，后台账号无法登陆，**决定自研博客系统；**
- 2020819 开始研发设计，至20240912上线第一个版本；
- 版本功能说明：
  - 首页-博客列表；
  - 博客详情页；
  - 登录功能；
  - 博客新增和编辑功能；

- 以下为版本截图：

![image-20240913125116895](https://fangcaicoding.cn/oss/assets/01-关于本站/image-20240913125116895.png)

![image-20240913125140294](https://fangcaicoding.cn/oss/assets/01-关于本站/image-20240913125140294.png)

![image-20240913125434184](https://fangcaicoding.cn/oss/assets/01-关于本站/image-20240913125434184.png)



---

## 交流群

相遇即是缘分，方才送你一份**优质的资料（包括方才自己输出的ES、前端、Mysql系列的知识图谱，软考架构师资料，方才阅读过的优质书籍等等资料）**。

也可备注加群，方才拉你进入**优质的技术交流群（<font color="red">日常分享高质量的技术文章、优质的资料、实时资讯共享等</font>）**。

![技术资料](https://fangcaicoding.cn/oss/wechat-share.png)


## 知识星球

**“学编程，一定要系统化”**——若你也是系统学习的践行者，或不知道该如何系统学习，欢迎加入方才兄的知识星球，期待与你一起 From Zero To Hero！

(ps：方才兄的知识星球开始试运营啦！后续会持续输出完整的编程技术系列（详情见知识图谱）**目前试运营阶段，只要38！！一杯奶茶钱，不仅可以学到知识，还可以围观方才兄的自媒体之路！**)

![星球优惠卷](https://fangcaicoding.cn/oss/xingqiu.png)