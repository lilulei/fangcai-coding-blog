# AI 调用链路

本文按当前代码说明站内 AI 的实际调用过程。功能归属见 [功能清单](features.md)。解题助手三份模板的输出结构见 [解题助手回复模板](skills/solver-reply-templates.md)。

主对话页 `/ai-chat` 和解题页右侧面板都走 SSE：浏览器 `POST /api/ai/chats/send-stream`，后端边收上游增量边推给页面。旧接口 `POST /api/ai/chats/send` 仍保留，当前这两个入口不再调用它。

会话、消息、积分和模板都沿用现有表：`ai_chat`、`ai_chat_message`、`user_profile.ai_points`、`points_record`、`ai_skill`、`ai_prompt`、`ai_reply_template`、`ai_reply_trigger`。没有另建会话表。

## 入口

| 入口 | 页面 | 发送 | 会话怎么接上 |
| --- | --- | --- | --- |
| 秋雨 AI | `AiChat.vue`，路由 `/ai-chat/:id?` | `aiApi.sendStream` | 地址里的会话编号。刷新或从左侧历史再打开，先 `GET /api/ai/chats/{id}` 拉回消息，再带着 `chatId` 发送 |
| 解题助手 | `DailyAgentPanel.vue`，出现在试卷作答、每日一练、错题重练 | 同一条 `sendStream`，并带上 `recordId` / `paperId` / `questionId` | 面板记住 `chatId`。刷新后用 `sessionStorage` 里的编号再 `GET /api/ai/chats/{id}` |
| 阅读页浮标 | `AiFloat.vue` | 素材齐全时在右侧打开学习智能体面板 | 面板内 `sendStream`，并带上当前文章 |
| 我的项目侧栏 | `StudyDock.vue` | 去生成后进入项目素材智能体 | 生成结果可填回侧栏并保存 |

同一用户同时只能有一条进行中的请求。上一条还没结束时，再发会返回「上一条请求还在处理中」。

## 总图

```mermaid
flowchart TD
  subgraph pages [页面]
    Main["/ai-chat 主对话"]
    Agent["解题页 DailyAgentPanel"]
    Float["阅读页 AiFloat"]
  end

  Float -->|"素材齐全时打开学习面板"| LearnDock["阅读页学习智能体"]
  LearnDock -->|"fetch 读 SSE"| StreamApi
  Main -->|"fetch 读 SSE"| StreamApi["POST /api/ai/chats/send-stream"]
  Agent -->|"fetch 读 SSE"| StreamApi
  Main -->|"停止生成"| StopApi["POST /api/ai/chats/stop"]
  Agent -->|"停止生成"| StopApi

  StreamApi --> Svc["AiChatService.sendStream"]
  StopApi --> Cancel["取消当前用户的 StreamHandle"]
  Cancel --> UpstreamStop["关闭上游 /chat/completions 流"]

  Svc --> Prep["prepare：校验、技能、模型、积分预检、拼上下文"]
  Prep --> Trigger["AiReplyService.resolve 匹配已发布触发规则"]
  Prep --> Hist["若有 chatId：取该会话最近 12 条消息"]
  Prep --> Qctx["若有题目：附上当前题上下文"]
  Prep --> Model["AiClient.completeStream 上游 stream=true"]
  Model --> Delta["SSE event: delta"]
  Delta --> PagesShow["页面逐步显示 Markdown"]
  Model --> Persist["成功后 persist：扣积分、写入 ai_chat / ai_chat_message"]
  Persist --> Done["SSE event: done，带回完整会话和本次模板"]
```

## 主对话 SSE

1. 用户登录后打开 `/ai-chat`。页面请求 `GET /api/ai/status`、`GET /api/ai/chats`；若地址带会话编号，再请求 `GET /api/ai/chats/{id}`。
2. 未选场景时先选场景卡片。通用问答的 `skillId` 为空。需上下文或会员不够的场景不能直接新建。
3. 发送时 `AiChat.vue` 调用 `aiApi.sendStream`，正文是 `{ chatId, skillId, modelId, content }`。已有会话时 `skillId` 传空，服务端沿用该会话保存的技能。
4. `AiController.chatsSendStream` 返回 `text/event-stream`。增量事件是 `delta`，成功结束是 `done`，失败是 `error`，用户停止或连接断开是 `stopped`。
5. 页面把 `delta` 拼进当前气泡，用 `MarkdownView` 渲染。收到 `done` 后用返回的完整消息列表替换临时气泡，并把地址改成 `/ai-chat/{id}`。
6. 刷新这个地址会重新拉取该会话的全部消息。下一轮发送带上同一个 `chatId`。

## 解题页

1. 作答页点「去分析」打开 `DailyAgentPanel`。面板启动时请求 `/api/ai/status`，并按名称找到已发布技能「解题智能体」。
2. 「解题思路」「模拟题」只把「讲解该题」「生成模拟题」填进输入框，不请求模型。
3. 发送仍走 `/api/ai/chats/send-stream`，额外带当前题：`questionId`，以及 `recordId` 或 `paperId`。
4. 回复同样按 `delta` 逐步显示。`done` 里的 `templateName` 显示在面板「本次技能」。
5. 同一题再次打开面板或刷新后，用保存的 `chatId` 拉回该题会话，再继续提问。

## 上下文记忆

服务端每次发送都重新拼请求，不依赖浏览器把历史再传一遍。

调用顺序：

1. 系统提示：有技能时用该技能绑定的已发布 Prompt；主对话未选技能时用默认学习助手提示。
2. 题目上下文：请求里出现 `recordId`、`paperId` 或 `questionId` 时，必须同时有题目，以及练习记录或试卷。`PracticeService.agentContext` 写入试卷、题号、题型、作答状态、题干和选项。未交卷且未公布答案时不附带答案。
3. 回复模板：见下一节。命中后把模板正文再作为一条 system 消息。
4. 会话前文：`chatId` 不为空时，从 `ai_chat_message` 取该会话最近 12 条，按原顺序加入。
5. 本轮用户原文。

因此第二轮能接上第一轮：第一轮成功后消息已写入该 `chatId`，第二轮按编号把前文送进模型。只打开页面、尚未发送时，页面用 `GET /api/ai/chats/{id}` 显示历史，这一步不调用模型。

每个会话最多 200 条消息，每人最多 100 个会话。超出后需新建或删除旧会话。

## 技能和模板如何触发

项目里有两套容易混在一起的名字。

**场景技能**来自 `ai_skill`，决定系统 Prompt，也可以绑定模型。

- 主对话：用户点场景卡片，首轮把 `skillId` 交给服务端。之后该会话固定这个技能。
- 解题面板：不选手动场景，固定使用名为「解题智能体」的已发布技能。
- 技能已下线、需要先选上下文、或会员等级不够时，发送会被拒绝。
- 场景技能在选场景或打开解题面板时确定，不看用户这句话的措辞。

**回复模板**来自已发布的 `ai_reply_trigger` 和 `ai_reply_template`，按本轮用户原文匹配。主对话和解题页共用 `AiReplyService.resolve`。

匹配顺序按已发布规则的 `order_num`、`id` 升序，先命中先用。初始数据顺序是：

1. 关键字「生成模拟题」→ 模板 `similar`，页面显示「生成模拟题」
2. 关键字「讲解该题」→ 模板 `explain`，页面显示「讲解该题」
3. `explain_current`「讲解当前题」→ 模板 `deep`，页面显示「真题深度解析」

关键字规则：去掉首尾空白后，整句就是该关键字；或前面可加「请」「请你」「帮我」「麻烦」，关键字后面没有紧跟其它汉字。

讲解当前题：去掉空白和标点后，要有讲解类请求，并且提到当前题，或整句只是短请求；排除要模拟题、只问考点或答案等情况。细则以库里保存的规则文本为准。

都未命中时不套模板，`template` 为 `null`。解题面板显示「未套用模板」。

`sendStream` 在准备上下文时匹配一次，把模板写入请求；返回 `done` 前再匹配一次，把编码和名称放进会话详情。两次读的都是当时已发布的规则。

## 积分和落库

1. 发送前检查今日次数、会话长度、技能权限。
2. 按模型 `points_cost` 预检 AI 积分，不够则不调用模型。
3. 调用模型期间不写库、不扣积分。
4. 上游完整返回且清洗后的回复非空，才进入 `persist`：锁用户行，扣减 `user_profile.ai_points`，写 `points_record`（`points_kind = 2`），新建或更新 `ai_chat`，插入本轮 user 与 assistant 两条 `ai_chat_message`。
5. 停止生成、上游失败或页面断开时，本轮不落库、不扣积分。页面上已出现的增量会清掉，用户可以在同一会话重发。

主对话页展示余额和「今日已用 / 上限」。消费记录走现有积分页。

## 停止和断开

生成过程中，主对话和解题面板都可以停止。页面中止 `fetch`，并请求 `POST /api/ai/chats/stop`。服务端取消该用户的上游读取。SSE 连接提前断开时，写事件失败也会取消同一条上游请求。

## 相关接口

| 接口 | 作用 |
| --- | --- |
| `GET /api/ai/status` | 是否已配置、可用模型、场景、余额、今日次数 |
| `GET /api/ai/chats` | 当前用户的会话列表 |
| `GET /api/ai/chats/{id}` | 会话消息，用于刷新后续聊 |
| `POST /api/ai/chats/send-stream` | 主对话和解题页的流式发送 |
| `POST /api/ai/chats/stop` | 停止当前生成 |
| `DELETE /api/ai/chats/{id}` | 删除会话及其消息 |
| `POST /api/ai/chats/send` | 保留的一次性 JSON 发送，当前页面入口不用 |
