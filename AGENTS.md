# 协作规则

- 改功能、修缺陷或改表结构时，同步更新 [docs/features.md](docs/features.md) 和 [docs/changelog.md](docs/changelog.md)。
- 同一事实只写在一处。启动步骤留在 README，表结构和基础数据留在 `upgrade/init.sql`，功能归属留在功能清单。
- SQL 只维护 `upgrade/init.sql` 和 `upgrade/seed.sql`。不要再新增升级脚本或第三份种子脚本。
- 新增模块按 [docs/module-conventions.md](docs/module-conventions.md) 做。
- 文档入口：[docs/index.md](docs/index.md)。
