# 功能清单

状态：已上线（仓库可用）、部分（可用但未覆盖全部交互）。升级脚本见 [migration.md](../upgrade/migration.md)。

## 站点基础

| 功能 | 路由 | 页面 | 接口 | 表 | 后台 | 状态 |
| --- | --- | --- | --- | --- | --- | --- |
| 首页 | `/` | `Home.vue` | `/article/public/page` | `article` | `/admin/article` | 已上线 |
| 文章阅读、搜索 | `/article/:id` | `Article.vue`、`BasePage.vue` | `/article/public/{id}`、`/article/public/page` | `article`、`article_detail` | `/admin/article` | 部分。搜索弹窗有关键词和语义两种；关键词只匹配标题，语义匹配标题和摘要 |
| 教程 | `/courses`、`/course/:id/:articleId?` | `CourseList.vue`、`Course.vue` | `/article/public/course/*` | `course`、`course_detail` | `/admin/course` | 已上线 |
| 资源友链 | `/website` | `FcWebsite.vue` | `/website/public/*` | `website`、`website_cate` | `/admin/website` | 已上线 |
| 登录、VIP | 登录弹窗 | `BasePage.vue` | `/login/*`、`/user/exchangeVip/{token}` | `user`、`vip_token` | `/admin/user` | 已上线 |
| 权限、日志、微信 | — | 后台菜单 | `/menu`、`/role`、`/log/page`、`/wechat` | `menu`、`role`、`log_record`、`config_wechat` | `/admin/logs` | 已上线 |

## 题库刷题

| 功能 | 路由 | 页面 | 接口 | 表 | 后台 | 状态 |
| --- | --- | --- | --- | --- | --- | --- |
| 真题列表、作答 | `/papers`、`/paperDetail/:id/:questionId?` | `PaperList.vue`、`PaperDetail.vue` | `/paper/public/*`、`/practice/answer` | `paper`、`paper_cate`、`question` | `/admin/paperQue` | 已上线 |
| 每日一练 | `/daily-practice` | `practice/DailyPractice.vue` | `/practice/daily` | `practice_record` | — | 已上线 |
| 错题、刷题记录 | `/error-questions`、`/paper/records`、`/paper/records/:id` | `practice/ErrorQuestions.vue`、`PracticeRecords.vue` | `/practice/errors`、`/practice/records` | `error_question`、`practice_answer` | — | 已上线 |
| 文章编辑 | `/editArticle` | `EditArticle.vue` | `/article/*` | `article`、`article_detail` | `/admin/article` | 已上线 |

## 训练营

| 功能 | 路由 | 页面 | 接口 | 表 | 后台 | 状态 |
| --- | --- | --- | --- | --- | --- | --- |
| 训练营列表、首页 | `/bootcamps?forceList=1`、`/bootcamp/:id` | `bootcamp/BootcampList.vue`、`BootcampHome.vue` | `/bootcamp/public/*`、`/bootcamp/study/{id}/join` | `bootcamp`、`bootcamp_user`、`learn_card`、`learn_record` | `/admin/bootcamp`、`/admin/learn-card` | 已上线 |
| 教程、知识卡片 | `/bootcamp/:id/tutorial/:articleId?`、`/learn-card/:id` | `BootcampTutorial.vue`、`LearnCardDetail.vue` | `/bootcamp/public/{id}/tutorial`、`/bootcamp/public/card/{id}` | `learn_card`、`learn_record` | `/admin/learn-card` | 已上线 |
| 打卡动态 | `/learn-community` | `PunchFeed.vue` | `/bootcamp/study/{id}/punch`、`punch-feed` | `punch_record` | — | 已上线 |
| Anki 间隔复习 | `/anki-review` | `AnkiReview.vue`、`LearnCardDetail.vue` | `/bootcamp/study/{id}/anki-queue`、`anki-stats`、卡片 `/anki-review` | `anki_card`、`anki_progress`、`bootcamp.anki_new_limit`、`anki_review_limit` | `/admin/learn-card` 编辑 Anki 正面/背面 | 已上线 |

## 站点公共能力

| 功能 | 路由 | 页面 | 接口 | 表 | 后台 | 状态 |
| --- | --- | --- | --- | --- | --- | --- |
| 评论、收藏 | 内容页、`/user-profile?tab=favorites` | `community/*` | `/community/comments`、`/favorites` | `site_comment`、`user_favorite` | `/admin/comment` | 已上线 |
| 站内信 | `/messages` | `Messages.vue` | `/community/messages` | `user_message` | — | 已上线 |
| 积分 | `/normal-points`、`/points-records` | `NormalPoints.vue`、`PointsRecords.vue` | `/community/points` | `points_record`、`user_profile` | — | 已上线 |
| 个人中心 | `/user-profile` | `UserProfile.vue` | `/community/profile` | `user`、`user_profile` | — | 已上线 |
| 思维导图 | `/mind-map`、`/mind-map/:id` | `MindMapList.vue`、`MindMapEditor.vue` | `/community/mind-maps` | `mind_map`、`knowledge_category` | `/admin/knowledge-category` | 已上线 |
| 媒体、站点配置 | — | — | `/admin/media`、`/admin/site-config` | `media_file`、`site_config` | `/admin/media`、`/admin/site-config` | 已上线 |

## 论文、AI、海报

| 功能 | 路由 | 页面 | 接口 | 表 | 后台 | 状态 |
| --- | --- | --- | --- | --- | --- | --- |
| 论文写作、批阅 | `/thesis`、`/thesis/:id`、`/thesis/reviews` | `studio/ThesisList.vue`、`ThesisDetail.vue`、`ThesisReviews.vue` | `/thesis/*` | `thesis` | `/admin/thesis` | 已上线 |
| 项目素材 | `/thesis/projects` | `ThesisProjects.vue` | `/thesis/projects` | `thesis_project` | — | 已上线 |
| 方才 AI | `/ai-chat/:id?` | `AiChat.vue` | `/ai/*` | `ai_model`、`ai_prompt`、`ai_skill`、`ai_chat` | `/admin/ai-model`、`/admin/ai-prompt`、`/admin/ai-skill`、`/admin/ai-grading` | 已上线 |
| 海报 | `/poster` | `PosterMaker.vue` | 复用文章/教程公开接口 | — | — | 已上线 |
