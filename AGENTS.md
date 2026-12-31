# 协作规则

- 改功能、修缺陷或改表结构时，同步更新 [docs/features.md](docs/features.md) 和 [docs/changelog.md](docs/changelog.md)。
- 同一事实只写在一处。启动步骤留在 README，表结构和基础数据留在 `upgrade/init.sql`，功能归属留在功能清单。
- SQL 只维护 `upgrade/init.sql` 和 `upgrade/seed.sql`。不要再新增升级脚本或第三份种子脚本。
- 新增模块按 [docs/module-conventions.md](docs/module-conventions.md) 做。
- 文档入口：[docs/index.md](docs/index.md)。

## 数据来源

- 远程的 `upgrade/seed.sql` 只放自己造的假数据。
- 从线上同步来的数据只留在本地维护，不提交、不推送。
- 来源分为站点同步、手动新增、假数据、AI 生成。站点同步用来源站编码，手动新增标 `manual`，假数据标 `fake`，AI 生成标 `ai`。
- 后台按来源导出。导出内容必须与当前库里该来源的数据一致，按当时的库现查，条数和题目都要对得上。
- 新代码写在 `dev`。
- 不要推送真实数据。
