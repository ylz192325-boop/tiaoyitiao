# 医院跳一跳需求拆解沉淀

> 文档版本：v1.0  
> 创建日期：2026-08-02  
> 沉淀方式：基于 `grill-with-docs` 思路进行文档化拆解  
> 参考文档：`docs/PRD.md`、`docs/schema.sql`、`admin.html`、`index.html`

---

## 1. 文档目的

本文用于把“医院跳一跳”当前已经确认的需求、原型、数据库设计和关键决策沉淀为一份可交接、可评审、可继续开发的需求拆解文档。

它不是替代 PRD，而是对 PRD 的工程化拆解：

- 明确当前产品边界
- 明确核心业务规则
- 明确前后台模块职责
- 明确数据模型和接口范围
- 明确实施优先级
- 暴露风险、取舍和待确认问题

---

## 2. 当前产物清单

| 文件 | 说明 |
|---|---|
| `index.html` | 用户端 H5 跳一跳游戏原型，包含 Canvas 游戏、失败答题、答对复活、答错重开 |
| `admin.html` | 管理后台静态原型，包含后台所有主要菜单、列表、表单抽屉和 mock 交互 |
| `docs/PRD.md` | 产品需求、管理后台需求、接口清单、数据表说明、安全与验收标准 |
| `docs/schema.sql` | MySQL 8.0+ 数据库结构，当前包含 16 张表 |
| `docs/REQUIREMENTS_BREAKDOWN.md` | 本文档，需求拆解与实施沉淀 |

---

## 3. 已确认产品基线

| 项目 | 当前结论 |
|---|---|
| 产品形态 | 微信内 H5 + Web 管理后台 |
| 用户身份 | 公众号网页授权 OAuth 获取 `openid` |
| 授权方式 | `snsapi_base` 静默授权 |
| 活动形态 | 单活动，不做多期活动 |
| 参与次数 | 不限次数 |
| 核心玩法 | 先跳一跳，失败后答题，答对继续，答错结束并可重新开始 |
| 题目数量 | 每局不限制固定题目数量，由失败次数触发 |
| 题目分数 | 题目本身不计分 |
| 分数来源 | 跳一跳游戏分数 |
| 排行榜 | 按用户最高跳一跳分数排序 |
| 答案判断 | 后端判断，正确答案不提前下发前端 |
| 后台范围 | 用户、排行榜、游戏记录、题库、素材资源、答题记录、内容、系统设置、防作弊、操作日志 |
| 防作弊目标 | 降低风险和提供审核证据，不承诺绝对防作弊 |

---

## 4. 核心业务流程

### 4.1 用户登录流程

```text
用户微信内打开 H5
→ 检查登录态
→ 无登录态时跳转公众号网页授权
→ 微信回调 code
→ 后端用 code 换取 openid
→ 创建或更新用户
→ 建立 H5 登录态
→ 进入活动首页
```

关键要求：

- `appsecret` 只允许后端使用。
- H5 前端不得出现公众号密钥。
- 非微信环境需要明确提示。
- 用户再次登录时更新 `last_login_at`。

---

### 4.2 游戏主流程

```text
用户点击开始游戏
→ 后端校验活动状态和用户状态
→ 创建 game_sessions
→ H5 进入跳一跳
→ 跳跃成功：累计分数并上报 game_events
→ 跳跃失败：暂停游戏并请求题目
→ 用户答题
→ 答对：记录 answer_records，继续跳一跳
→ 答错：记录 answer_records，结束 game_sessions
→ 后端结算分数
→ 若有效且超过历史最高分，更新 users.highest_score
→ 用户查看结算和排行榜
```

关键要求：

- 跳跃失败后才出现题目。
- 答题正确只代表“继续游戏机会”，不产生题目分数。
- 答错后本局结束。
- 游戏局必须可追溯答题记录和事件日志。

---

### 4.3 排行榜流程

```text
活动进行中：展示实时榜单
→ 风控或人工审核排除异常记录
→ 活动结束后管理员生成冻结预览
→ 管理员确认冻结
→ 用户端优先展示冻结榜单
```

实时榜单排序：

```text
1. highest_score 倒序
2. highest_score_achieved_at 升序
3. users.created_at 升序
```

冻结榜单原则：

- 冻结榜单是快照。
- 冻结后不再随实时分数变化。
- 取消冻结或重新冻结必须记录操作日志。

---

## 5. 管理后台模块拆解

当前后台菜单顺序：

1. 概览
2. 排行榜
3. 游戏记录
4. 用户管理
5. 题库管理
6. 素材资源
7. 答题记录
8. 内容管理
9. 系统设置
10. 防作弊
11. 操作日志

---

### 5.1 概览

目标：让管理员快速判断活动运行状态和待处理事项。

核心数据：

- 总用户数
- 今日游戏局数
- 待审核风险数
- 榜单状态
- 最高分
- 启用题目数
- 待审核游戏局
- 待确认风险事件
- 未发布内容
- 题库导入失败批次

建议接口：

```text
GET /api/admin/dashboard
```

风险点：

- 不建议前端分别请求多个列表再聚合，概览页应由后端返回聚合结果。

---

### 5.2 排行榜

目标：管理实时排行榜、人工审核和冻结榜单。

核心功能：

- 查看实时榜单
- 搜索用户
- 查看最高分来源游戏局
- 查看风控命中记录
- 排除用户或游戏局
- 恢复被排除项
- 生成冻结预览
- 冻结榜单
- 导出实时榜单
- 导出冻结榜单

相关表：

- `users`
- `game_sessions`
- `leaderboard_freezes`
- `leaderboard_freeze_items`
- `admin_operation_logs`

关键验收：

- 高风险或被驳回的游戏局不进入公开榜单。
- 冻结榜单生成后，用户端展示固定快照。
- 冻结、取消冻结、导出操作必须写入操作日志。

---

### 5.3 游戏记录

目标：查看和审核每一局跳一跳游戏。

核心功能：

- 游戏局列表
- 按用户、状态、风险等级、审核状态筛选
- 查看游戏局详情
- 查看答题过程
- 查看游戏事件日志
- 人工标记有效/无效/待复核

相关表：

- `game_sessions`
- `game_events`
- `answer_records`
- `anti_cheat_events`

关键验收：

- 每次开始游戏必须生成游戏局。
- 答错、主动退出、风控终止等结束原因必须可追溯。
- 无效游戏局不进入排行榜。

---

### 5.4 用户管理

目标：管理 H5 用户状态、最高分和风险等级。

核心功能：

- 用户列表
- openid / display_code 搜索
- 查看用户详情
- 查看游戏记录
- 查看答题记录
- 查看风控记录
- 启用/禁用用户
- 标记风险等级

相关表：

- `users`
- `game_sessions`
- `answer_records`
- `anti_cheat_events`

关键验收：

- 禁用用户不能继续开始游戏。
- 用户最高分来源局可追溯。
- 用户端不展示完整 openid，只展示脱敏标识。

---

### 5.5 题库管理

目标：维护跳跃失败后弹出的单选题。

核心功能：

- 题目增删改查
- 启用/禁用题目
- Excel 导入题库
- Excel 导出题库
- 查看导入批次
- 查看导入错误明细

相关表：

- `questions`
- `question_import_batches`
- `question_import_errors`

关键验收：

- 正确答案只能是 A/B/C/D。
- 前端不能提前拿到正确答案。
- 删除题目不影响历史答题记录。
- 导入失败需要能查看失败原因。

---

### 5.6 素材资源

目标：管理 H5 跳一跳游戏素材资源位。

固定资源位：

| key | 说明 |
|---|---|
| `player` | 小人（护士），透明底 PNG，建议宽高比约 1:2，图片底部为脚 |
| `boxTop` | 方块平台顶面（药箱盖） |
| `boxSide` | 方块平台侧面（药箱身） |
| `cylTop` | 圆柱平台顶面（药罐盖） |
| `cylSide` | 圆柱平台侧面（药瓶身） |
| `bg` | 整页底图，医院主题，留空使用内置渐变 |

核心功能：

- 查看素材列表
- 预览素材
- 上传或替换素材
- 修改资源说明
- 修改显示模式：cover/contain
- 启用/禁用素材
- 应用到 H5 游戏配置

相关表：

- `asset_resources`
- `admin_operation_logs`

关键验收：

- 6 个固定资源位全部可管理。
- `bg.file_url` 为空时 H5 使用内置渐变。
- 素材上传、替换、禁用写入操作日志。

---

### 5.7 答题记录

目标：追踪跳跃失败后的答题行为。

核心功能：

- 答题记录列表
- 按用户筛选
- 按游戏局筛选
- 按题目筛选
- 按是否正确筛选
- 查看题目快照、用户选择、正确答案和解析

相关表：

- `answer_records`
- `questions`
- `game_sessions`
- `users`

关键验收：

- 每次提交答案都必须生成记录。
- 答错记录应能关联到游戏结束原因。
- 历史记录需要保留题目快照，避免题库修改后丢失上下文。

---

### 5.8 内容管理

目标：管理活动规则和隐私政策。

核心功能：

- 富文本编辑
- 保存草稿
- 发布
- 版本管理
- 回滚
- 图片上传或选择素材
- 前台只展示发布版本

相关表：

- `content_pages`
- `admin_operation_logs`

关键验收：

- 富文本内容需要安全过滤。
- 同一内容类型应避免多个发布版本同时生效。
- 发布和回滚必须写入操作日志。

---

### 5.9 系统设置

目标：管理单活动配置。

配置项：

- 活动标题
- 活动开始时间
- 活动结束时间
- 排行榜展示数量
- 是否展示实时榜单
- 是否展示冻结榜单
- 是否启用防作弊

相关表：

- `system_settings`

关键验收：

- 开始时间必须早于结束时间。
- 排行榜数量必须大于 0。
- 当前不配置每局题目数和每题分数，因为玩法不需要。

---

### 5.10 防作弊

目标：识别异常游戏行为，为排行榜审核提供证据。

检测维度：

- 分数异常
- 游戏时长异常
- 跳跃间隔异常
- 请求频率异常
- 客户端签名异常
- 用户短时间大量开局

相关表：

- `game_events`
- `anti_cheat_events`
- `anti_cheat_rules`
- `game_sessions`
- `users`

关键验收：

- 命中规则生成风险事件。
- 高风险游戏局默认不进入排行榜。
- 管理员可以确认、忽略或解决风险事件。
- 所有人工处理写入操作日志。

边界声明：

> H5 无法绝对防止本地调试、请求伪造或分数篡改。本系统目标是降低作弊风险和提供审核证据，不承诺完全阻止所有作弊行为。

---

### 5.11 操作日志

目标：保证后台关键操作可审计。

必须记录：

- 用户禁用/启用
- 用户风险等级修改
- 题目新增/编辑/删除
- 题库导入/导出
- 素材上传/替换/禁用
- 内容发布/回滚
- 系统设置修改
- 游戏局审核
- 风控事件审核
- 排行榜冻结/取消冻结/导出

相关表：

- `admin_operation_logs`

---

## 6. 数据模型总览

当前 `docs/schema.sql` 包含 16 张表。

| 表名 | 模块 | 说明 |
|---|---|---|
| `admins` | 管理员 | 后台管理员账号 |
| `admin_operation_logs` | 操作日志 | 后台关键操作审计 |
| `users` | 用户管理 | H5 用户、openid、最高分、风险等级 |
| `question_import_batches` | 题库管理 | Excel 导入批次 |
| `question_import_errors` | 题库管理 | Excel 导入错误明细 |
| `questions` | 题库管理 | 单选题题库 |
| `asset_resources` | 素材资源 | 6 个游戏素材资源位 |
| `game_sessions` | 游戏记录 | 每一局跳一跳游戏 |
| `game_events` | 防作弊 | 游戏关键事件日志 |
| `answer_records` | 答题记录 | 失败后答题记录 |
| `content_pages` | 内容管理 | 活动规则、隐私政策富文本版本 |
| `system_settings` | 系统设置 | 单活动配置 |
| `anti_cheat_events` | 防作弊 | 风险事件 |
| `anti_cheat_rules` | 防作弊 | 风控规则配置 |
| `leaderboard_freezes` | 排行榜 | 冻结榜单批次 |
| `leaderboard_freeze_items` | 排行榜 | 冻结榜单明细 |

---

## 7. 接口优先级拆解

### 7.1 P0：跑通核心闭环

```text
GET  /api/auth/wechat/redirect
GET  /api/auth/wechat/callback
GET  /api/me
GET  /api/activity
POST /api/game-sessions
POST /api/game-sessions/{sessionId}/failure-question
POST /api/game-sessions/{sessionId}/answers
POST /api/game-sessions/{sessionId}/complete
GET  /api/leaderboard

POST /api/admin/login
GET  /api/admin/dashboard
GET  /api/admin/users
GET  /api/admin/questions
POST /api/admin/questions
GET  /api/admin/game-sessions
GET  /api/admin/leaderboard
```

### 7.2 P1：后台运营能力

```text
GET   /api/admin/assets
GET   /api/admin/assets/{assetKey}
PATCH /api/admin/assets/{assetKey}
POST  /api/admin/assets/{assetKey}/upload

GET   /api/admin/content-pages
POST  /api/admin/content-pages
PATCH /api/admin/content-pages/{contentId}
POST  /api/admin/content-pages/{contentId}/publish

GET   /api/admin/settings
PATCH /api/admin/settings

GET   /api/admin/questions/import-template
POST  /api/admin/questions/import
GET   /api/admin/questions/import-batches
GET   /api/admin/questions/export
```

### 7.3 P2：审核、风控和冻结

```text
POST /api/game-sessions/{sessionId}/events
GET  /api/admin/game-sessions/{sessionId}/events
PATCH /api/admin/game-sessions/{sessionId}/review

GET   /api/admin/anti-cheat-events
PATCH /api/admin/anti-cheat-events/{eventId}/review

POST /api/admin/leaderboard/freezes/preview
POST /api/admin/leaderboard/freezes
GET  /api/admin/leaderboard/freezes
GET  /api/admin/leaderboard/freezes/{freezeId}
POST /api/admin/leaderboard/freezes/{freezeId}/cancel
GET  /api/admin/leaderboard/freezes/{freezeId}/export
```

---

## 8. 实施阶段建议

### Phase 1：基础游戏闭环

目标：用户能登录、能玩、能答题、能结算、能进实时榜。

包含：

- 微信 OAuth
- 用户创建/更新
- 系统设置读取
- 游戏局创建
- 失败取题
- 后端判题
- 游戏结算
- 实时排行榜
- 后台基础列表

---

### Phase 2：后台运营闭环

目标：运营人员能维护活动内容、题库和素材。

包含：

- 题库 CRUD
- Excel 导入导出
- 素材资源上传管理
- 富文本内容管理
- 系统设置
- 操作日志

---

### Phase 3：风控与榜单可信

目标：排行榜可信，可审核、可冻结、可导出。

包含：

- 游戏事件上报
- 防作弊规则
- 风险事件生成
- 游戏局审核
- 用户风险等级
- 排行榜冻结

---

### Phase 4：增强能力

目标：长期运营和复用。

后置能力：

- 多期活动
- 多管理员角色权限
- 素材版本回滚
- 内容高级版本治理
- 奖品核销
- 更强服务端重算防作弊

---

## 9. 关键风险与取舍

### 9.1 H5 防作弊不是绝对安全

H5 在用户设备中运行，前端代码和请求都可能被调试或伪造。

当前系统应定位为：

```text
提高作弊成本 + 记录证据 + 人工审核 + 冻结榜单
```

如果活动涉及奖品或严肃评奖，应提高实现等级：

- 后端重算或校验分数
- 更严格事件签名
- 更严格请求频率限制
- 人工审核后再冻结榜单

---

### 9.2 单活动设计后续迁移成本

当前使用 `system_settings` 支撑单活动。若未来需要多期活动，应迁移为：

```text
activities
activity_questions
```

并让 `game_sessions`、`leaderboard_freezes` 等表关联 `activity_id`。

当前不做多期，是为了快速上线和降低复杂度。

---

### 9.3 素材资源当前只保留当前版本

`asset_resources` 是资源位表，每个 key 只有一条当前配置。

如果需要历史版本和回滚，应新增：

```text
asset_resource_versions
```

当前可先不做。

---

### 9.4 题库导入错误已经补表

已补充 `question_import_errors`，可支持后台在线查看错误行。

需要实现时注意：

- 不泄露服务器路径
- 不暴露内部异常堆栈
- 原始行数据应避免存储敏感内容

---

## 10. 待确认问题

1. 同一局内是否允许重复出现同一道题？
2. 题库耗尽时，是允许重复抽题，还是直接结束游戏？
3. 跳一跳分数最终是否由前端上报，还是后端基于事件重算？
4. 素材上传最终使用本地存储、OSS/COS/S3，还是其他对象存储？
5. 后台管理员是否只有一个超级管理员，还是后续需要角色权限？
6. 排行榜是否有奖品或获奖名单？如果有，防作弊等级需要上调。
7. 是否需要导出用户数据？如果需要，需要加强隐私审计和导出日志。
8. 素材是否需要版本回滚？
9. 活动未来是否会复用为多期活动？
10. 冻结榜单后，是否允许管理员重新冻结覆盖最终结果？

---

## 11. 当前建议结论

当前需求已经可以进入开发规划。推荐优先保证：

```text
微信登录 + 游戏闭环 + 题库 + 游戏记录 + 实时排行榜
```

然后再推进：

```text
素材资源 + 内容管理 + Excel 导入导出 + 系统设置
```

最后补齐：

```text
复杂防作弊 + 人工审核 + 排行榜冻结
```

这样可以先跑通用户体验，再补齐运营和可信榜单能力，避免一开始被复杂风控和后台治理拖慢上线。
