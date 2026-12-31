# 新增模块约定

按这个顺序加功能，避免和已有模块打架。功能归属先查 [功能清单](features.md)。

## 文件

- 后端：`controller`、`core/service/impl`、`core/model/{entity,req,res}`、`core/mapper`。
- 前端：`views/<模块>/`、`api/<模块>Api.js`、`router/modules/<模块>.js`。
- 公共组件放 `components/vue`，公共样式放 `components/css`。

## 路由和菜单

- 在 `router/modules/` 新建文件，导出 `order`、`routes`、`adminRoutes`。字段见 `router/modules/core.js`。
- 前台需登录写 `meta.requiresAuth`。后台 `path` 以 `/admin/` 开头，`meta.authCode` 与后端权限码一致。
- 顶部导航改 `router/navigation.js`。未实现入口可先放 `router/placeholders.js`。

## 权限码

- 后台接口加 `@FcCheckAuth`。新权限码写入 `upgrade/init.sql`，并给角色 1。
- 前台按钮用 `userContextStore().hasAuthCode`。用户数据只按登录用户读写。

## SQL

- 仓库只保留 `upgrade/init.sql` 和 `upgrade/seed.sql`。
- 改表结构时同时改实体和 `upgrade/init.sql`。`init.sql` 可重复执行：已有结构跳过，缺少的表和列补上。
- 测试数据只改 `upgrade/seed.sql`，自编内容，可重复执行，重复执行不能增加行。远程种子只放假数据。
- 不再新增升级脚本或第三份种子脚本。线上同步数据只留本地，不提交、不推送。

## 检查

- 后端：`mvn -q install`。
- 前端：相关页在 `http://127.0.0.1:8173` 走通主路径、空状态和手机宽度。
- 更新 [功能清单](features.md) 和 [修改记录](changelog.md)。不要把同一事实再抄进 README。
