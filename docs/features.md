# 功能清单

状态：已上线（仓库可用）、部分（可用但未覆盖全部交互）。表结构见 [init.sql](../upgrade/init.sql)。

## 站点基础

| 功能 | 路由 | 页面 | 接口 | 表 | 后台 | 状态 |
| --- | --- | --- | --- | --- | --- | --- |
| 首页 | `/` | `Home.vue` | `/article/public/page` | `article` | `/admin/article` | 已上线 |
| 文章阅读、搜索 | `/article/:id` | `Article.vue`、`BasePage.vue` | `/article/public/{id}`、`/article/public/page` | `article`、`article_detail` | `/admin/article` | 部分。搜索弹窗有关键词和语义两种；关键词只匹配标题，语义匹配标题和摘要。正文里的视频铺满内容区播放。有 PDF 时阅读页只按原页展示，识别文字稿不出现在前台 |
| 教程 | `/courses`、`/course/:id/:articleId?` | `CourseList.vue`、`Course.vue` | `/article/public/course/*` | `course`、`course_detail` | `/admin/course` | 已上线。列表每条只有「编辑」和「删除」。点「编辑」后可改教程名称、封面、阅读数、顺序和发布状态，并管理该教程关联的文章。封面上传图片，大小上限走 `blog-app-config.media-max-file-size`，上传成功后把地址写入封面。课程阅读页布局见训练营教程阅读页 |
| 资源友链 | `/website` | `FcWebsite.vue` | `/website/public/*` | `website`、`website_cate` | `/admin/website` | 已上线。站点图片上传文件，大小上限走 `blog-app-config.media-max-file-size`，上传成功后把地址写入站点图片 |
| 登录、VIP | 登录弹窗 | `BasePage.vue` | `/login/*`、`/user/exchangeVip/{token}`、`/user/{id}/bootcamps` | `user`、`vip_token`、`bootcamp_user` | `/admin/user` | 已上线。默认账号 `ToHeroAdmin` 在启动或再次执行 `upgrade/init.sql`、`upgrade/seed.sql` 后拥有超级管理员，并且会员未过期，可进后台，也可使用前台需 VIP 和标了 SVIP 的功能。用户列表可查看角色，分配角色，绑定或取消绑定正式训练营，并由管理员重置密码。绑定训练营只能由管理员操作 |
| 角色、菜单权限 | — | `admin/AdminRole.vue` | `/role/*`、`/menu/list`、`/user/{id}/roles` | `role`、`menu`、`role_menu`、`user_role` | `/admin/role` | 已上线。点「编辑」可同时改角色名、顺序和菜单权限。超级管理员固定拥有全部菜单，默认角色不能删除 |
| 权限、日志、微信 | — | 后台菜单 | `/menu`、`/role`、`/log/page`、`/wechat` | `menu`、`role`、`log_record`、`config_wechat` | `/admin/logs` | 已上线 |

## 题库刷题

| 功能 | 路由 | 页面 | 接口 | 表 | 后台 | 状态 |
| --- | --- | --- | --- | --- | --- | --- |
| 题库管理 | — | `admin/AdminPaperQuestion.vue` | `/paper/question/*`、`/paper/question/full` | `question`、`paper_question`、`media_file_ref` | `/admin/paperQue` | 已上线。每条题目只有「编辑」和「删除」。点「编辑」或「新增题目」后，在同一处改题目名、问题、题型、选项、参考答案和解析，一次保存。Markdown 可插入文件和视频，保存后写入引用记录 |
| 真题列表、作答 | `/papers`、`/paperDetail/:id/:questionId?` | `PaperList.vue`、`PaperDetail.vue`、`practice/DailyAgentPanel.vue` | `/paper/public/*`、`/practice/answer`、`/ai/chats/send-stream` | `paper`、`paper_cate`、`question`、`question.exam_subject`、`bootcamp_user`、`ai_chat`、`ai_chat_message` | `/admin/paperQue` | 已上线。科目切换的名称和顺序直接取自 `paper_cate.name` 和 `order_num`，样式为连体分段按钮，选中项蓝色实心、未选中项白底，右侧紧跟考试倒计时徽标。前台科目只显示当前用户已被管理员绑定的正式训练营，不含示例分类和未绑定科目。未登录或未绑定时不展示全部科目。考试倒计时读取 `paper_cate.exam_date`，后台「题库管理 → 考试日期」可改。本地测试数据在日期为空或仍是旧日期 `2027-05-23` 时给五个正式科目写入 `2027-05-22`。科目含信息系统项目管理师、系统分析师、系统架构设计师、网络规划设计师、系统规划与管理师。作答页左侧是题目卡，含标题、试卷信息和本题信息两行、题干、选项，底部左侧帮助和设置，右侧上一题和下一题。题目下方整行是「解题助手智能体」，右侧按钮「去分析」。右侧上方是本地微信扫码占位，下方是题号答题卡、分页和交卷，当前题高亮。点「去分析」后留在当前题，右侧打开面板并让出答题卡，向右收起后答题卡重新露出。「解题思路」填入「讲解该题」，「模拟题」填入「生成模拟题」，发送后才请求模型。发送内容去掉首尾空白后，若以「讲解该题」或「生成模拟题」作为明确意图，服务端分别注入讲解或模拟题模板。用户在请求讲解当前这道题时，即使说法和「这道题给我讲解下」不完全一样，也注入真题深度解析模板。其它提问不套这三份模板。面板显示本次技能。回复按段输出，并显示思考用时，可展开收起。生成中可以停止。同一题再次打开或刷新后，会接上该题上次会话。面板有对话轮次目录。消息可复制和复制MD，回复还可收藏。未配置模型时面板提示原因。练习模式选中选项或提交答案后立即显示该题参考答案和深度解析；考试模式交卷前不公布 |
| 每日一练 | `/daily-practice` | `practice/DailyPractice.vue`、`DailyExam.vue`、`DailyAgentPanel.vue`、`PracticeReport.vue` | `/practice/daily`、`/practice/records/{id}/finish`、`/practice/records/{id}/analysis`、`/ai/chats/send-stream` | `practice_record`、`question.knowledge_point`、`ai_chat`、`ai_chat_message` | — | 已上线。作答页含试卷信息、收藏、模式切换、题型与知识点、答题卡和交卷。交卷后显示得分、用时、对错答题卡、知识点分析和解析。可切换练习或考试模式。作答页点「去分析」在右侧打开解题助手智能体，可向右收起。面板显示解题智能体、关联信息和当前试卷、题号、题型、单选或多选、状态。「解题思路」填入「讲解该题」，「模拟题」填入「生成模拟题」，发送后才请求模型。关键字触发规则与试卷作答页相同，面板显示本次技能。回复按段输出，显示思考用时，可展开收起。生成中可以停止。同一题再次打开或刷新后，会接上该题上次会话。面板有对话轮次目录。消息可复制和复制MD，回复还可收藏。未配置 AI 时，面板、生成分析和学习智能体会提示原因 |
| 错题、刷题记录 | `/error-questions`、`/paper/records`、`/paper/records/:id` | `practice/ErrorQuestions.vue`、`PracticeRecords.vue` | `/practice/errors`、`/practice/records` | `error_question`、`practice_answer` | — | 已上线。记录卡片的作答时间写成开始至结束，用时右侧显示知识卡片 |
| 文章编辑 | `/editArticle` | `EditArticle.vue` | `/article/*`、`/admin/media`、`/admin/media/markdown` | `article`、`article_detail`、`media_file`、`media_file_ref` | `/admin/article` | 已上线。列表每条只有「编辑」和「删除」，新增和编辑都进入同一编辑页。同一页可改标题、摘要、头图、模板、考试科目、限制类型、免限比例、发布状态和顺序号。头图改为上传图片，已有头图可预览和更换，大小上限走 `blog-app-config.media-max-file-size`。已有文章的创建时间和阅读数单独作为只读信息显示。正文按 Markdown 保存和预览，可放大编辑，可导入 PDF、Word、TXT 或 Markdown 并转成正文。图片型 PDF 会识别页面文字后再写入标题、段落和列表。导入 PDF 后，编辑页预览原页并保留可改的文字稿；前台阅读页只展示原 PDF 页。编辑器左右对照，显示字数，可插入文件和视频。视频在预览和阅读页铺满正文播放。保存时从 Markdown 和头图解析上传文件引用并写入 `media_file_ref`。头图引用记在 `picture` |

## 训练营

| 功能 | 路由 | 页面 | 接口 | 表 | 后台 | 状态 |
| --- | --- | --- | --- | --- | --- | --- |
| 训练营列表、首页 | `/bootcamps?forceList=1`、`/bootcamp/:id` | `bootcamp/BootcampList.vue`、`BootcampHome.vue` | `/bootcamp/public/*`、`/user/{id}/bootcamps` | `bootcamp`、`bootcamp_user`、`learn_card`、`learn_record`、`media_file_ref` | `/admin/user`、`/admin/bootcamp`、`/admin/learn-card` | 已上线。需登录。未登录访问列表、首页、教程、知识卡片、Anki 或打卡动态时，前端路由回到首页并弹出登录，登录后跳回。列表是封面卡片，含标题、标签、日期和右侧状态。后台「训练营管理」编辑页可上传、预览和更换主图，大小上限走 `blog-app-config.media-max-file-size`。主图写入 `bootcamp.picture`；若地址指向本站上传文件，保存时写入 `media_file_ref`。列表用 `pictureSrc` 显示主图，未设置时列表使用本地封面。详情页不展示主图。详情页标题旁的考试倒计时优先用训练营自己的考试日期，未设置时用同名科目在 `paper_cate.exam_date` 里的日期。五个正式训练营的默认主图是横版海报：`/bootcamp-cover-pm.jpg`、`/bootcamp-cover-analyst.jpg`、`/bootcamp-cover-architect.jpg`、`/bootcamp-cover-network.jpg`、`/bootcamp-cover-planner.jpg`。已绑定显示「立即学习」，未绑定显示「未开通」，客户不能自己绑定或解绑。管理员在「用户管理 → 用户列表」一次勾选并保存，给某个用户绑定一个或多个正式训练营，或取消绑定。同一用户可由管理员绑定多个正式训练营。客户调用加入接口会被拒绝。列表上没有 Anki 复习。列表只保留五个高级资格科目：信息系统项目管理师、系统分析师、系统架构设计师、网络规划设计师、系统规划与管理师。这五个正式训练营写在 `upgrade/init.sql`，重复执行时已有的跳过，缺的补上。列表上没有科目筛选条。首页可在卡片视图和教程视图之间切换。点「教程视图」整页进入阅读布局，点「卡片视图」回到卡片 |
| 教程、知识卡片 | `/bootcamp/:id/tutorial/:articleId?`、`/learn-card/:id` | `BootcampTutorial.vue`、`LearnCardDetail.vue` | `/bootcamp/public/{id}/tutorial`、`/bootcamp/public/card/{id}` | `learn_card`、`learn_card_article`、`learn_record`、`article.limit_type`、`media_file_ref` | `/admin/learn-card` | 已上线。需登录。一张卡片可关联多篇文章，左侧知识详解列出这些文章，点一篇后中间显示该篇。每天发布一张计划卡片。系统架构设计师训练营从 2026-12-31 起按课件一天一张，卡片关联对应课件文章。后台知识卡片只维护标题、摘要、关联文章和 Anki，不维护正文。阅读页只显示关联文章。文章开头可用图片语法挂 mp4/webm，用 mindmap 代码块挂脑图。阅读页把脑图显示成中心节点向两侧分支、节点之间有连线的图。教程视图左侧是训练营信息和可展开目录，中间是标题、音频条、学习说明和正文。音频条标签是「音频：」，右侧是本文目录和去留言，右下角是学习智能体。阅读页左右两侧各有垂直居中的圆按钮：左边收起或恢复左侧内容，右边收起或恢复本文目录，收起后正文变宽。点「主题」加当前配色名会弹出菜单，左侧是配色、字号、行距、段宽、字体，配色可选报刊体、纯净白、护眼绿、暗夜色、科技蓝、海盐青、清新绿、橄榄白、蓝雪白，选择后正文立刻变化并记住。「收藏」前有星星，未收藏是空心，已收藏是实心，点击后立刻切换。卡片左栏含进度、我已学完、开始做题和返回训练营。左栏保留 Anki 区域，已有卡片时显示卡片正面，没有时显示「暂无」。本文目录可展开多级标题，并可跳到留言 |
| 打卡动态 | `/learn-community` | `PunchFeed.vue` | `/bootcamp/study/{id}/punch`、`punch-feed` | `punch_record` | — | 已上线。需登录 |
| Anki 间隔复习 | `/anki-review` | `AnkiReview.vue`、`LearnCardDetail.vue` | `/bootcamp/study/{id}/anki-queue`、`anki-stats`、卡片 `/anki-review` | `anki_card`、`anki_card.exam_subject`、`anki_progress`、`bootcamp.anki_new_limit`、`anki_review_limit` | `/admin/learn-card` 编辑 Anki 正面/背面和考试科目 | 已上线。需登录。复习页可按五个高级资格科目筛选 |

## 站点公共能力

| 功能 | 路由 | 页面 | 接口 | 表 | 后台 | 状态 |
| --- | --- | --- | --- | --- | --- | --- |
| 评论、收藏 | 内容页、`/user-profile?tab=favorites` | `community/*` | `/community/comments`、`/favorites` | `site_comment`、`user_favorite` | `/admin/comment` | 已上线 |
| 站内信 | `/messages` | `Messages.vue` | `/community/messages` | `user_message` | — | 已上线。没有消息时显示居中的空状态卡片 |
| 积分 | `/normal-points`、`/points-records` | `NormalPoints.vue`、`PointsRecords.vue` | `/community/points` | `points_record`、`user_profile` | — | 已上线 |
| 个人中心 | `/user-profile` | `UserProfile.vue` | `/community/profile` | `user`、`user_profile` | — | 已上线。页签为个人信息、我的收藏。左侧资料卡显示用户编号，VIP 与有效期在同一行，退出登录居中。右侧是基础资料，下方是普通积分、AI 积分和权益兑换。评论、名片、简介、积分等级和思维导图放在更多区域 |
| 思维导图 | `/mind-map`、`/mind-map/:id` | `MindMapList.vue`、`MindMapEditor.vue` | `/community/mind-maps` | `mind_map`、`knowledge_category` | `/admin/knowledge-category` | 已上线 |
| 数据来源 | — | `admin/AdminDataSource.vue` | `/admin/data-source` | `data_source`，以及文章、教程、友链、科目、试卷、题目、训练营、知识卡片、Anki、知识分类、AI 阅卷上的 `data_source` | `/admin/data-source` | 已上线。可按来源筛选并查看标题。站点来源可新增，编码如 `a`、`b`。界面手动新增标 `manual`（新增），种子假数据标 `fake`（假数据），模型写入标 `ai`（AI生成）。按来源一键导出 JSON，每次按当前库现查，条数和题目与该来源当前数据一致，并带上对应试卷题目关系。浏览器下载到本机，不推远程 |
| 媒体、站点配置 | — | — | `/admin/media`、`/admin/site-config` | `media_file`、`media_file_ref`、`site_config` | `/admin/media`、`/admin/site-config` | 已上线。新上传默认存本地。支持 PNG、JPG、GIF、WebP、PDF、Word（`.doc`、`.docx`）、TXT、Markdown、MP4 和 WebM。图片、PDF、Word 和文本上限、视频上限分别由 `blog-app-config.media-max-file-size` 和 `blog-app-config.media-max-video-size` 决定，默认 5MB 和 20MB。前端上传和媒体管理页从 `/admin/media/limits` 读取这两个上限。后台通用配置页不能改它们。文件和视频管理页列出名称、类型、存储方式和引用数量。操作列有「引用清单」，点开后列出引用方是文章、试题还是训练营、标题和引用位置（正文或头图等），并显示引用数量；没有引用时清单显示 0。文章头图和训练营主图若指向本站上传文件，也会记入引用。引用数量大于 0 不能删除。引用为 0 时需确认后逻辑删除记录，并物理删除本地磁盘、MinIO 或 OSS 上的对象。物理删除失败时不把记录标成已删除。通用配置可改本地目录，以及 MinIO、OSS 的地址、密钥、Bucket 和可选对外访问地址。后台保存的值优先于环境变量。密钥不回显，留空保存表示不修改。已保存文件仍从原位置读取 |

## 论文、AI、海报

| 功能 | 路由 | 页面 | 接口 | 表 | 后台 | 状态 |
| --- | --- | --- | --- | --- | --- | --- |
| 论文写作、批阅 | `/thesis`、`/thesis/:id`、`/thesis/reviews` | `studio/ThesisList.vue`、`ThesisDetail.vue`、`ThesisReviews.vue` | `/thesis/*` | `thesis` | `/admin/thesis` | 已上线。需登录。未登录访问时前端路由回到首页并弹出登录，登录后跳回 |
| 项目素材 | `/thesis/projects`，阅读页右侧「我的项目」 | `ThesisProjects.vue`、`StudyDock.vue` | `/thesis/projects` | `thesis_project`、`thesis_project.summary` | — | 已上线。需登录。侧栏展示项目名、项目内容和「保存项目」。项目内容可保存生成后的素材，上限 65000 字。项目名最多 25 字。「去生成」进入项目素材智能体 |
| 秋雨 AI | `/ai-chat/:id?`，阅读页右侧学习智能体 | `AiChat.vue`、`StudyDock.vue`、`AiFloat.vue` | `/ai/chats/send-stream`、`/ai/chats/stop`、`/ai/chats`、`/ai/status` | `ai_model`、`ai_prompt`、`ai_skill`、`ai_chat`、`ai_chat_message`、`ai_reply_template`、`ai_reply_trigger`、`user_favorite.remark` | `/admin/ai-model`、`/admin/ai-prompt`、`/admin/ai-skill`、`/admin/ai-grading`、`/admin/ai-reply` | 已上线。需登录。未登录访问时前端路由回到首页并弹出登录，登录后跳回。场景卡片用圆形图标、AI 角标和下方名称区分学习、项目素材、解题、论文写作、论文批注和通用聊天，并展示说明和示例提问。主对话用 SSE 逐步显示回复，并按 Markdown 渲染。学习智能体和项目素材智能体按单轮处理，不带历史。使用学习智能体前，若还没有非空项目素材，先提示去维护「我的项目」。学习智能体三个按钮只填充：「技术在项目中的应用」「讲解指定的知识点」「案例模拟题」。第二个在用户没补具体知识点时直接拒绝，不调用模型。关联信息显示当前文章。项目素材智能体两个按钮只填充：「我没有项目」「优化我的项目」。生成后显示项目素材智能体、关联信息和当前项目名，可复制、复制 MD、收藏。收藏弹出备注框，确定后显示已收藏。生成内容可填入「我的项目」后保存。调用顺序见 [AI 调用链路](ai-call-flow.md)。卡片填充和回答结构见 [学习智能体 skill](skills/study-agent-skill.md) 和 [项目素材 skill](skills/project-material-skill.md) |
| 海报 | `/poster` | `PosterMaker.vue` | 复用文章/教程公开接口 | — | — | 已上线 |
