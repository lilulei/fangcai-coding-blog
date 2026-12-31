# 文档目录

仓库文档按用途分开，同一事实只写在一处。

| 文档 | 内容 |
| --- | --- |
| [功能清单](features.md) | 各功能的路由、页面、接口、表、后台和状态 |
| [修改记录](changelog.md) | 按日期记录每次改动 |
| [新增模块约定](module-conventions.md) | 加功能时的目录、路由、权限、SQL 和检查 |
| [解题助手回复模板](skills/solver-reply-templates.md) | 「讲解该题」「生成模拟题」和请求讲解当前题时的触发规则与输出结构 |
| [项目素材 skill](skills/project-material-skill.md) | 「我没有项目」「优化我的项目」的填充原文和生成结构 |
| [学习智能体 skill](skills/study-agent-skill.md) | 学习智能体三个卡片的触发、填充原文和回答结构 |
| [AI 调用链路](ai-call-flow.md) | 主对话 SSE、解题页、上下文记忆、积分，以及场景技能和回复模板的触发顺序 |
| [本地启动](../README.md) | 环境、建库、启动和登录 |
| [初始化](../upgrade/init.sql) | 表结构、菜单权限和五个正式训练营等启动所需基础数据，可重复执行 |
| [测试数据](../upgrade/seed.sql) | 本地验证用的示例数据，可重复执行 |

改功能时同步更新功能清单和修改记录，规则见 [AGENTS.md](../AGENTS.md)。
