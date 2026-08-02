# 医院跳一跳 PRD、数据表设计与接口清单

> 文档版本：v1.1  
> 创建日期：2026-08-02  
> 最新修订：2026-08-02  
> 产品形态：管理后台 + 微信内 H5  
> 范围：单活动、公众号网页授权、跳一跳玩法、失败触发答题、复杂防作弊、题库 Excel 导入导出、富文本内容管理、排行榜审核与冻结

---

## 1. 项目概述

### 1.1 项目背景

“医院跳一跳”是一个面向微信用户的 H5 活动系统。用户通过医院公众号或微信内链接进入活动页，完成公众号网页授权后参与跳一跳游戏。用户先进行跳一跳，跳跃失败后弹出答题窗口；答题正确则可以继续游戏，答题错误则游戏结束并提示用户重新开始。系统记录用户每局游戏分数和历史最高分，并生成排行榜。

管理员通过后台维护题库、活动规则、隐私政策、活动时间、用户数据、游戏记录、答题记录、反作弊风险记录和排行榜审核冻结结果。

### 1.2 产品目标

1. 支持用户在微信内 H5 参与医院跳一跳活动。
2. 通过公众号网页授权获取用户 `openid`，建立用户身份。
3. 支持“先跳一跳，失败后答题，答对继续，答错结束”的核心玩法。
4. 支持后台配置题库、活动规则、隐私政策、开始时间和结束时间。
5. 支持活动规则与隐私政策的富文本编辑。
6. 支持题库 Excel 导入导出。
7. 支持用户不限次数参与，系统记录每局游戏与用户最高分。
8. 支持复杂防作弊体系，对异常分数、异常操作、异常频率进行识别、标记和处理。
9. 支持排行榜人工审核与冻结，活动结束后可发布冻结榜单。
10. 支持后台查看用户、游戏记录、答题记录、风险记录和排行榜。

### 1.3 产品范围

#### 包含范围

- 微信内 H5 用户端
- 管理后台
- 公众号网页授权登录
- 用户管理
- 题库管理
- 题库 Excel 导入导出
- 富文本编辑器高级能力
- 跳一跳游戏流程
- 跳跃失败后答题弹窗
- 游戏局记录
- 答题记录
- 游戏事件日志
- 复杂防作弊体系
- 活动与系统设置
- 排行榜
- 排行榜人工审核与冻结
- 管理员操作日志

#### 暂不包含范围

- 多期活动管理
- 多题型，例如多选题、判断题、填空题
- 手机号登录或手机号绑定
- 奖品核销
- 多管理员角色权限体系

---

## 2. 已确认需求基线

| 项目 | 结论 |
|---|---|
| 用户端形态 | 微信内 H5 |
| 管理端形态 | Web 管理后台 |
| 用户身份 | 公众号网页授权 OAuth 获取 `openid` |
| 授权方式 | `snsapi_base` 静默授权 |
| 活动形态 | 单活动 |
| 参与次数 | 不限次数 |
| 核心玩法 | 先进行跳一跳；跳跃失败后出现答题窗；答对继续跳；答错提示并重新开始 |
| 每局题目数量 | 不限制固定题目数量，按失败次数触发答题 |
| 每题分数 | 题目本身不计分 |
| 分数来源 | 跳一跳游戏分数 |
| 排行榜规则 | 按用户最高跳一跳分数排序 |
| 题型 | 单选题，A/B/C/D |
| 答案判断 | 后端判断，正确答案不提前下发前端 |
| 游戏记录 | 每次开始游戏生成一条游戏局记录 |
| 答题记录 | 每次失败后答题生成一条答题记录 |
| 防作弊 | 需要复杂防作弊体系，支持风险标记、审核和排行榜处理 |
| 内容管理 | 活动规则、隐私政策支持富文本编辑 |
| 题库运营 | 支持 Excel 导入导出 |
| 排行榜 | 支持人工审核与冻结 |

---

## 3. 用户角色

### 3.1 H5 用户

通过微信访问活动页面，完成公众号网页授权后参与跳一跳游戏。用户可以查看活动规则、隐私政策、游戏结果和排行榜。

### 3.2 管理员

通过管理后台登录，可维护活动配置、题库，查看用户、游戏记录、答题记录、防作弊风险记录和排行榜，可执行排行榜审核、冻结与导出。

MVP 阶段可以只做一个管理员角色：超级管理员。

---

## 4. 用户端 H5 功能需求

### 4.1 微信授权登录

#### 功能说明

用户进入 H5 活动页时，系统需要识别当前用户身份。如果用户没有登录态，则跳转微信网页授权流程，通过微信回调 `code` 换取 `openid`。

#### 流程

```text
用户打开 H5
→ 前端请求当前用户信息
→ 后端判断无登录态
→ 前端跳转 /api/auth/wechat/redirect
→ 后端生成微信授权 URL
→ 微信授权后回调 /api/auth/wechat/callback?code=xxx
→ 后端使用 code 换取 openid
→ 根据 openid 创建或更新用户
→ 建立 H5 登录态
→ 跳回活动首页
```

#### 授权方式

默认使用：

```text
scope=snsapi_base
```

原因：

- 静默授权
- 不弹用户确认页
- 当前需求只需要 `openid`
- 用户转化阻力最低

#### 验收标准

- 用户在微信内首次访问时可以完成授权并进入活动。
- 首次访问自动创建用户。
- 再次访问更新最近登录时间。
- 后端不向前端暴露公众号 `appsecret`。
- 非微信环境访问时，前端显示明确提示，例如“请在微信内打开”。

---

### 4.2 活动首页

#### 功能说明

用户登录后进入活动首页。首页展示活动名称、活动状态、开始按钮、活动规则入口、隐私政策入口和排行榜入口。

#### 活动状态

| 状态 | 判断条件 | 前端表现 |
|---|---|---|
| 未配置 | 系统设置缺失关键配置 | 显示“活动暂未开放” |
| 未开始 | 当前时间 < 开始时间 | 显示开始时间，不允许开始游戏 |
| 进行中 | 开始时间 <= 当前时间 <= 结束时间 | 显示开始游戏按钮 |
| 已结束 | 当前时间 > 结束时间 | 不允许开始游戏，可查看排行榜 |
| 排行榜冻结后 | 已生成冻结榜单 | 用户端优先展示冻结榜单 |

#### 验收标准

- 首页正确展示当前活动状态。
- 未开始和已结束状态不能开始游戏。
- 进行中状态可以开始游戏。
- 用户可查看活动规则、隐私政策和排行榜。
- 活动结束且排行榜冻结后，用户端展示冻结榜单。

---

### 4.3 活动规则与隐私政策

#### 功能说明

H5 用户可以查看后台配置的活动规则和隐私政策。内容由后台富文本编辑器维护。

#### 富文本展示要求

- 支持标题、段落、列表、加粗、链接、图片、表格等基础富文本能力。
- 前台展示前必须做 HTML 安全过滤，避免 XSS。
- 外链需要可识别或可配置白名单。
- 图片资源应通过后台上传或受信任资源地址引用。

#### 验收标准

- 前端展示后台最新配置内容。
- 活动规则和隐私政策支持富文本格式。
- 富文本内容不允许执行脚本。
- 隐私政策需说明收集 `openid`、游戏行为数据和风控数据的目的、用途和展示方式。

---

### 4.4 开始游戏

#### 功能说明

用户点击开始游戏后，后端检查活动状态和用户状态，创建一条游戏局记录。前端进入跳一跳游戏界面。

#### 流程

```text
用户点击开始游戏
→ 后端校验活动是否进行中
→ 后端校验用户是否可参与
→ 后端校验用户是否被风控限制
→ 创建 game_session
→ 前端进入跳一跳游戏界面
→ 用户开始跳一跳
```

#### 验收标准

- 活动未开始或已结束时不能创建游戏局。
- 用户被禁用或被风控限制时不能创建游戏局。
- 每次开始游戏都生成新的 `game_session`。
- 用户不限次数参与。
- 开始游戏时记录客户端基础信息，用于防作弊分析。

---

### 4.5 跳一跳与答题流程

#### 功能说明

用户先进行跳一跳。跳跃成功时，游戏继续并累计跳一跳分数；跳跃失败时，系统暂停游戏并弹出答题窗口。用户答题正确则关闭答题窗口并继续跳一跳；用户答题错误则显示错误提示，并提供“重新开始”入口。

#### 主流程

```text
用户开始跳一跳
→ 跳跃成功
→ 累计跳一跳分数
→ 上报关键游戏事件
→ 继续下一次跳跃

用户跳跃失败
→ 游戏暂停
→ 前端请求一道题目
→ 弹出答题窗口
→ 用户选择 A/B/C/D
→ 后端判断答案
→ 如果正确：记录答题，游戏继续
→ 如果错误：记录答题，游戏结束，显示提示和重新开始按钮
```

#### 答题触发规则

- 每局不限制固定题目数量。
- 题目由跳跃失败事件触发。
- 每失败一次，弹出一道题。
- 每题本身没有分数。
- 答题正确只代表获得继续游戏机会。
- 答题错误代表本局结束。

#### 题目返回限制

前端只能拿到：

- 题目 ID
- 题干
- 选项 A/B/C/D

前端不能拿到：

- 正确答案
- 内部解析判断逻辑

#### 验收标准

- 用户跳跃失败后出现答题窗口。
- 用户答对后可以继续进行跳一跳。
- 用户答错后本局结束，并出现错误提示和重新开始入口。
- 每次提交答案都会生成答题记录。
- 后端返回是否正确和解析说明。
- 正确答案不提前暴露给前端。
- 跳跃、失败、答题、结算等关键行为需要记录事件，用于防作弊分析。

---

### 4.6 游戏结束与结算

#### 功能说明

当用户答题错误、主动退出、活动状态变为不可继续，或系统判定高风险需要终止时，本局游戏结束。系统保存本局跳一跳分数。如果本局分数超过用户历史最高分，且未被风控判定为无效分数，则更新用户最高分。

#### 分数规则

```text
本局分数 = 跳一跳游戏产生的分数
```

题目不产生分数，答题只决定是否继续游戏。

#### 结束触发条件

| 触发条件 | 结果 |
|---|---|
| 答题错误 | 本局结束，提示错误，可重新开始 |
| 用户主动退出 | 本局可标记为 abandoned 或按当前分数结算，需实现时二选一 |
| 活动已结束 | 不允许继续产生有效分数 |
| 风控高风险 | 本局可标记为 suspicious 或 invalid，不进入公开榜单 |

#### 结算页展示

- 本局跳一跳分数
- 是否刷新个人最高分
- 当前最高分
- 本局答题次数
- 本局答对次数
- 本局结束原因
- 排行榜入口
- 重新开始按钮

#### 验收标准

- 答题错误后 `game_session` 状态更新为 `completed`。
- 系统保存本局跳一跳分数。
- 本局分数超过用户最高分且风控有效时，更新用户最高分、最高分达成时间和最高分来源局。
- 本局分数未超过历史最高分时，不覆盖最高分。
- 风控无效分数不进入排行榜。
- 用户点击重新开始后，创建新的游戏局。

---

### 4.7 排行榜

#### 功能说明

用户可查看排行榜。排行榜按用户最高跳一跳分数排序。活动进行中展示实时榜单；管理员冻结排行榜后，用户端展示冻结榜单。

#### 排名规则

```text
1. highest_score 倒序
2. 同分时 highest_score_achieved_at 升序，越早达成越靠前
3. 仍相同时 created_at 升序，越早创建越靠前
```

#### 榜单状态

| 状态 | 说明 |
|---|---|
| 实时榜单 | 活动进行中或未冻结时，基于有效最高分实时生成 |
| 审核中 | 管理员正在审核异常用户或异常分数 |
| 已冻结 | 管理员确认后生成冻结榜单，前台展示固定结果 |

#### 展示规则

如果只获取 `openid`，用户端不展示完整 `openid`，建议展示脱敏标识：

```text
用户 A8F3
用户 19C2
```

#### 前端展示字段

- 排名
- 用户脱敏标识
- 最高分
- 当前用户自己的排名
- 榜单状态：实时/已冻结

#### 验收标准

- 用户可查看 Top N 排行榜。
- 用户可查看自己的排名和最高分。
- 排行榜不展示完整 `openid`。
- 活动结束后仍可查看排行榜。
- 排行榜冻结后，用户端展示冻结榜单，不再随实时分数变化。

---

## 5. 管理后台功能需求

### 5.1 管理员登录

#### 功能说明

管理员通过用户名和密码登录后台。

#### 功能点

- 管理员登录
- 管理员退出
- 获取当前管理员信息
- 登录态校验

#### 验收标准

- 后台所有管理接口必须鉴权。
- 密码必须使用安全 hash 存储，不允许明文存储。
- 登录失败返回明确错误，但不泄露敏感细节。
- 关键管理操作写入操作日志。

---

### 5.2 用户管理

#### 功能说明

管理员可查看 H5 用户信息、参与情况和风控状态。

#### 列表字段

- 用户 ID
- `openid`，后台可展示完整值
- 脱敏用户标识
- 创建时间
- 最近登录时间
- 最高分
- 最高分达成时间
- 参与次数
- 最近参与时间
- 风险等级
- 用户状态

#### 功能点

- 用户列表分页
- 按 `openid` 搜索
- 按最高分排序
- 按风险等级筛选
- 查看用户详情
- 查看用户游戏记录
- 查看用户答题记录
- 查看用户风险记录
- 启用/禁用用户
- 标记用户为风险用户或恢复正常

#### 验收标准

- 管理员可以查看用户列表和详情。
- 管理员可以追溯用户最高分来源游戏局。
- 管理员可以查看用户风险记录。
- 禁用用户后，用户不能继续开始游戏。

---

### 5.3 题库设置

#### 功能说明

管理员维护跳跃失败后弹出的答题题库。题型为单选题，每题包含 A/B/C/D 四个选项、正确答案和解析说明。

#### 题目字段

- 题干
- 选项 A
- 选项 B
- 选项 C
- 选项 D
- 正确答案：A/B/C/D
- 解析说明
- 状态：启用/禁用
- 排序值

#### 功能点

- 新增题目
- 编辑题目
- 启用/禁用题目
- 删除题目，建议软删除
- 题目列表分页
- 按状态筛选
- Excel 批量导入题目
- Excel 导出题库
- 查看导入批次与导入错误

#### Excel 导入要求

导入模板字段：

| 列名 | 必填 | 说明 |
|---|---|---|
| question | 是 | 题干 |
| optionA | 是 | 选项 A |
| optionB | 是 | 选项 B |
| optionC | 是 | 选项 C |
| optionD | 是 | 选项 D |
| correctAnswer | 是 | A/B/C/D |
| explanation | 否 | 解析说明 |
| status | 否 | enabled/disabled，默认 enabled |
| sortOrder | 否 | 排序值，默认 0 |

导入校验：

- 必填字段不能为空。
- `correctAnswer` 必须为 A/B/C/D。
- 单行错误不应导致整个文件静默失败。
- 导入结果需要返回成功数量、失败数量和失败原因。
- 支持下载导入失败明细。

#### 验收标准

- 只有启用题目会被前台抽取。
- 正确答案只能是 A/B/C/D。
- 删除题目不影响历史答题记录。
- 修改题目后，历史答题记录仍可追溯当时的题目信息。
- 管理员可下载题库导入模板。
- 管理员可导入 Excel 并看到导入结果。
- 管理员可导出现有题库。

---

### 5.4 素材资源管理

#### 功能说明

管理员维护 H5 跳一跳游戏使用的固定资源位素材。素材资源用于驱动 `index.html` 中的游戏角色、平台贴图和背景图配置。

#### 固定资源位

| 资源位 key | 名称 | 要求 |
|---|---|---|
| `player` | 小人（护士） | 透明底 PNG，建议宽高比约 1:2，图片底部为脚 |
| `boxTop` | 方块平台顶面（药箱盖） | 建议 PNG/JPG/WebP，适合作为平台顶面贴图 |
| `boxSide` | 方块平台侧面（药箱身） | 建议 PNG/JPG/WebP，适合作为平台侧面贴图 |
| `cylTop` | 圆柱平台顶面（药罐盖） | 建议 PNG/JPG/WebP，适合作为圆柱顶面贴图 |
| `cylSide` | 圆柱平台侧面（药瓶身） | 建议 PNG/JPG/WebP，适合作为圆柱侧面贴图 |
| `bg` | 整页底图（医院主题） | 可为空；为空时 H5 使用内置渐变背景 |

#### 列表字段

- 素材 ID
- 资源位 key
- 资源名称
- 资源说明
- 当前文件地址
- 文件类型
- 文件大小
- 显示模式：cover/contain
- 状态：启用/禁用
- 上传管理员
- 上传时间

#### 功能点

- 查看素材资源列表
- 查看素材预览
- 上传或替换素材文件
- 修改素材名称、说明和显示模式
- 启用/禁用素材
- 应用素材配置到 H5 游戏

#### 上传校验

- 只允许上传图片文件：PNG/JPG/JPEG/WebP。
- 限制文件大小，具体阈值由实现配置。
- `player` 建议校验透明 PNG 和宽高比提示，但不强制阻断。
- `bg` 允许清空文件地址，表示使用内置渐变背景。

#### 验收标准

- 管理员可维护 6 个固定资源位。
- 管理员可上传或替换每个资源位对应的图片。
- 用户端 H5 可以读取后台素材配置并应用到游戏画面。
- `bg` 为空时，用户端 H5 使用内置渐变背景。
- 上传、替换、禁用素材等关键操作写入操作日志。

---

### 5.5 游戏记录管理

#### 功能说明

管理员可以查看用户每一局跳一跳游戏记录。

#### 列表字段

- 游戏局 ID
- 用户 ID
- 本局分数
- 答题次数
- 答对次数
- 答错次数
- 开始时间
- 结束时间
- 游戏状态
- 结束原因
- 风险评分
- 审核状态

#### 功能点

- 游戏记录列表分页
- 按用户筛选
- 按游戏状态筛选
- 按风险等级筛选
- 查看某一局详情
- 查看某一局完整答题记录
- 查看某一局游戏事件日志
- 人工标记该局有效/无效/待复核

#### 验收标准

- 每次开始游戏都能在后台查到游戏局。
- 管理员可以查看某局游戏的最终分数和结束原因。
- 管理员可以查看某局游戏的完整答题过程。
- 管理员可以查看某局游戏的风控命中原因。
- 被标记为无效的游戏局不进入排行榜。

---

### 5.6 答题记录管理

#### 功能说明

管理员可以查看用户跳跃失败后产生的答题记录。

#### 列表字段

- 记录 ID
- 游戏局 ID
- 用户 ID
- 题目 ID
- 题干快照
- 用户选择
- 是否正确
- 答题触发时分数
- 答题后分数
- 答题时间

#### 功能点

- 答题记录列表分页
- 按用户筛选
- 按题目筛选
- 按游戏局筛选
- 按是否正确筛选
- 查看某一局完整答题过程

#### 验收标准

- 每次提交答案都能在后台查到记录。
- 管理员可以查看某局游戏的完整答题过程。

---

### 5.7 富文本内容管理

#### 功能说明

管理员可通过富文本编辑器维护活动规则和隐私政策。

#### 功能点

- 编辑活动规则富文本
- 编辑隐私政策富文本
- 支持标题、段落、列表、图片、链接、表格
- 支持预览
- 支持保存草稿和发布
- 支持内容版本记录，可回滚到历史版本
- 上传图片或选择已有图片资源
- 对富文本内容进行 HTML 安全过滤

#### 验收标准

- 管理员可编辑并发布活动规则和隐私政策。
- 用户端展示发布版本，而不是草稿版本。
- 富文本内容中的脚本和危险属性会被过滤。
- 管理员可查看历史版本并回滚。

---

### 5.8 系统设置

#### 功能说明

管理员配置单活动的基础信息。

#### 配置项

- 活动标题
- 活动开始时间
- 活动结束时间
- 排行榜展示数量
- 是否展示实时榜单
- 是否展示冻结榜单
- 风控策略开关

#### 不再配置

根据当前规则，不需要配置：

- 每局题目数
- 每题分数

#### 验收标准

- 管理员可编辑并保存系统设置。
- H5 首页、规则页、隐私政策页和活动状态使用最新配置。
- 开始时间必须早于结束时间。
- 排行榜展示数量必须大于 0。

---

### 5.9 防作弊管理

#### 功能说明

系统需要对异常游戏行为进行检测、标记和后台审核，降低刷分、伪造分数、重复请求和脚本自动化风险。

#### 风控检测维度

| 维度 | 示例 |
|---|---|
| 分数异常 | 单局分数远超正常范围、分数增长速度异常 |
| 时间异常 | 游戏时长过短、跳跃间隔不合理、答题响应时间异常 |
| 请求异常 | 重复提交、乱序提交、接口调用频率过高 |
| 客户端异常 | 缺少必要事件、签名错误、客户端环境异常 |
| 用户异常 | 短时间大量开局、多次命中高风险规则 |
| 排行榜异常 | 高分用户集中命中风控规则 |

#### 风险处理策略

| 风险等级 | 处理方式 |
|---|---|
| low | 记录风险事件，不影响游戏 |
| medium | 标记游戏局待复核，暂不进入冻结榜单 |
| high | 游戏局标记为 suspicious 或 invalid，不进入排行榜 |
| critical | 用户可被临时限制参与，需管理员审核 |

#### 后台功能点

- 风险事件列表
- 按用户、游戏局、风险等级、规则类型筛选
- 查看风险详情和证据
- 标记游戏局为有效/无效/待复核
- 标记用户为正常/风险/禁用
- 风控规则开关配置
- 风控处理操作日志

#### 验收标准

- 系统能记录游戏关键事件。
- 系统能对异常分数、异常频率和异常请求生成风险事件。
- 高风险游戏局默认不进入公开排行榜。
- 管理员可以人工恢复或确认无效。
- 所有人工处理动作写入操作日志。

---

### 5.10 排行榜管理、人工审核与冻结

#### 功能说明

管理员可查看实时排行榜，审核异常用户和异常游戏局，并在活动结束后冻结榜单。冻结后，用户端展示固定榜单。

#### 列表字段

- 排名
- 用户 ID
- `openid`
- 最高分
- 最高分达成时间
- 最高分来源游戏局
- 参与次数
- 最近参与时间
- 风险等级
- 审核状态
- 用户状态

#### 功能点

- 查看实时排行榜
- 按用户搜索
- 查看最高分来源游戏局
- 查看风控命中记录
- 人工标记用户或游戏局有效/无效
- 从榜单中排除用户或游戏局
- 恢复被排除项
- 生成排行榜预览
- 冻结排行榜
- 查看冻结榜单
- 取消冻结或重新冻结，需记录操作日志
- 导出实时排行榜
- 导出冻结排行榜

#### 冻结规则

```text
冻结榜单 = 排除无效用户和无效游戏局后，按排名规则生成的一份榜单快照
```

冻结后：

- 用户端优先展示冻结榜单。
- 后续实时分数不影响冻结榜单。
- 重新冻结需要管理员主动操作。
- 每次冻结生成一个快照版本。

#### 验收标准

- 管理员可查看实时榜单。
- 管理员可审核并排除异常游戏局或用户。
- 管理员可生成冻结榜单。
- 冻结榜单生成后，用户端排行榜不再随实时分数变化。
- 管理员可导出冻结榜单。
- 每次冻结、取消冻结、排除和恢复操作都写入操作日志。

---

## 6. 数据表设计

> 本章节与 `docs/schema.sql` 保持一致。当前 SQL 使用 MySQL 8.0+ 语法，实际类型可按最终技术栈调整。  
> 时间字段建议统一使用带时区的时间或统一按 UTC 存储，前端按本地时区展示。

### 6.1 admins 管理员表

| 字段 | 类型 | 约束 | 说明 |
|---|---|---|---|
| id | BIGINT UNSIGNED | PK | 管理员 ID |
| username | VARCHAR(100) | unique, not null | 管理员用户名 |
| password_hash | VARCHAR(255) | not null | 密码 hash，不存明文 |
| status | VARCHAR(20) | not null, default `active` | active/disabled |
| last_login_at | DATETIME | nullable | 最近登录时间 |
| created_at | DATETIME | not null | 创建时间 |
| updated_at | DATETIME | not null | 更新时间 |

---

### 6.2 admin_operation_logs 管理员操作日志表

| 字段 | 类型 | 约束 | 说明 |
|---|---|---|---|
| id | BIGINT UNSIGNED | PK | 日志 ID |
| admin_id | BIGINT UNSIGNED | FK, not null | 管理员 ID |
| action | VARCHAR(100) | not null | 操作类型 |
| target_type | VARCHAR(100) | not null | 操作对象类型 |
| target_id | VARCHAR(100) | nullable | 操作对象 ID |
| before_value | JSON | nullable | 修改前内容 |
| after_value | JSON | nullable | 修改后内容 |
| ip | VARCHAR(64) | nullable | IP 地址 |
| user_agent | VARCHAR(500) | nullable | User-Agent |
| created_at | DATETIME | not null | 创建时间 |

记录范围包括题库导入、素材上传、内容发布、系统设置修改、风控审核、游戏局审核、排行榜冻结和导出等关键操作。

---

### 6.3 users 用户表

| 字段 | 类型 | 约束 | 说明 |
|---|---|---|---|
| id | BIGINT UNSIGNED | PK | 用户 ID |
| openid | VARCHAR(128) | unique, not null | 微信公众号 openid |
| nickname | VARCHAR(100) | nullable | 昵称，可为空 |
| avatar_url | VARCHAR(500) | nullable | 头像，可为空 |
| display_code | VARCHAR(32) | unique, not null | 用户端展示用脱敏标识 |
| highest_score | INT | not null, default 0 | 用户历史最高跳一跳分数 |
| highest_score_session_id | BIGINT UNSIGNED | nullable | 最高分来源游戏局 |
| highest_score_achieved_at | DATETIME | nullable | 最高分达成时间 |
| play_count | INT | not null, default 0 | 参与次数 |
| risk_level | VARCHAR(20) | not null, default `none` | none/low/medium/high/critical |
| last_login_at | DATETIME | nullable | 最近登录时间 |
| last_play_at | DATETIME | nullable | 最近参与时间 |
| status | VARCHAR(20) | not null, default `active` | active/disabled |
| created_at | DATETIME | not null | 创建时间 |
| updated_at | DATETIME | not null | 更新时间 |

索引建议：

- `openid` 唯一索引。
- `display_code` 唯一索引。
- `highest_score DESC, highest_score_achieved_at ASC, created_at ASC` 用于实时排行榜。
- `status`、`risk_level` 用于后台筛选。

---

### 6.4 question_import_batches 题库导入批次表

| 字段 | 类型 | 约束 | 说明 |
|---|---|---|---|
| id | BIGINT UNSIGNED | PK | 导入批次 ID |
| filename | VARCHAR(255) | not null | 原始文件名 |
| total_count | INT | not null, default 0 | 总行数 |
| success_count | INT | not null, default 0 | 成功数量 |
| failed_count | INT | not null, default 0 | 失败数量 |
| error_file_url | VARCHAR(500) | nullable | 失败明细文件地址 |
| status | VARCHAR(20) | not null, default `processing` | processing/completed/failed |
| created_by | BIGINT UNSIGNED | FK, not null | 操作管理员 |
| created_at | DATETIME | not null | 创建时间 |
| completed_at | DATETIME | nullable | 完成时间 |

---

### 6.5 question_import_errors 题库导入错误明细表

| 字段 | 类型 | 约束 | 说明 |
|---|---|---|---|
| id | BIGINT UNSIGNED | PK | 错误明细 ID |
| batch_id | BIGINT UNSIGNED | FK, not null | 导入批次 ID |
| row_no | INT | not null | Excel 行号 |
| raw_data | JSON | nullable | 原始行数据 |
| error_message | VARCHAR(1000) | not null | 失败原因 |
| created_at | DATETIME | not null | 创建时间 |

用于支持后台在线查看导入失败明细，同时保留 `question_import_batches.error_file_url` 作为失败文件下载入口。

---

### 6.6 questions 题库表

| 字段 | 类型 | 约束 | 说明 |
|---|---|---|---|
| id | BIGINT UNSIGNED | PK | 题目 ID |
| question | TEXT | not null | 题干 |
| option_a | TEXT | not null | 选项 A |
| option_b | TEXT | not null | 选项 B |
| option_c | TEXT | not null | 选项 C |
| option_d | TEXT | not null | 选项 D |
| correct_answer | CHAR(1) | not null | 正确答案：A/B/C/D |
| explanation | TEXT | nullable | 解析说明 |
| status | VARCHAR(20) | not null, default `enabled` | enabled/disabled |
| sort_order | INT | not null, default 0 | 排序值 |
| import_batch_id | BIGINT UNSIGNED | nullable, FK | 导入批次 ID |
| created_at | DATETIME | not null | 创建时间 |
| updated_at | DATETIME | not null | 更新时间 |
| deleted_at | DATETIME | nullable | 软删除时间 |

约束：`correct_answer` 只能为 A/B/C/D。

---

### 6.7 asset_resources 素材资源表

| 字段 | 类型 | 约束 | 说明 |
|---|---|---|---|
| id | BIGINT UNSIGNED | PK | 素材 ID |
| asset_key | VARCHAR(50) | unique, not null | 资源位 key：player/boxTop/boxSide/cylTop/cylSide/bg |
| name | VARCHAR(100) | not null | 资源名称 |
| description | VARCHAR(500) | nullable | 资源说明 |
| file_url | VARCHAR(500) | nullable | 素材文件地址；bg 留空时使用内置渐变 |
| file_type | VARCHAR(20) | nullable | png/jpg/jpeg/webp |
| file_size | BIGINT UNSIGNED | nullable | 文件大小，单位 byte |
| fit_mode | VARCHAR(20) | not null, default `cover` | cover/contain |
| status | VARCHAR(20) | not null, default `enabled` | enabled/disabled |
| uploaded_by | BIGINT UNSIGNED | nullable, FK | 上传管理员 |
| uploaded_at | DATETIME | nullable | 上传时间 |
| created_at | DATETIME | not null | 创建时间 |
| updated_at | DATETIME | not null | 更新时间 |

固定资源位：

- `player`：小人（护士），透明底 PNG，建议宽高比约 1:2。
- `boxTop`：方块平台顶面（药箱盖）。
- `boxSide`：方块平台侧面（药箱身）。
- `cylTop`：圆柱平台顶面（药罐盖）。
- `cylSide`：圆柱平台侧面（药瓶身）。
- `bg`：整页底图（医院主题），`file_url` 为空时使用内置渐变。

---

### 6.8 game_sessions 游戏局表

| 字段 | 类型 | 约束 | 说明 |
|---|---|---|---|
| id | BIGINT UNSIGNED | PK | 游戏局 ID |
| user_id | BIGINT UNSIGNED | FK, not null | 用户 ID |
| score | INT | not null, default 0 | 本局跳一跳分数 |
| answer_count | INT | not null, default 0 | 本局答题次数 |
| correct_answer_count | INT | not null, default 0 | 本局答对次数 |
| wrong_answer_count | INT | not null, default 0 | 本局答错次数 |
| started_at | DATETIME | not null | 开始时间 |
| ended_at | DATETIME | nullable | 结束时间 |
| duration_ms | INT | nullable | 本局耗时 |
| status | VARCHAR(20) | not null, default `started` | started/completed/abandoned/suspicious/invalid |
| end_reason | VARCHAR(50) | nullable | wrong_answer/user_exit/activity_ended/risk/system |
| risk_score | INT | not null, default 0 | 风险分 |
| risk_level | VARCHAR(20) | not null, default `none` | none/low/medium/high/critical |
| review_status | VARCHAR(20) | not null, default `pending` | pending/approved/rejected |
| client_info | JSON | nullable | 客户端信息 |
| created_at | DATETIME | not null | 创建时间 |
| updated_at | DATETIME | not null | 更新时间 |

---

### 6.9 game_events 游戏事件表

| 字段 | 类型 | 约束 | 说明 |
|---|---|---|---|
| id | BIGINT UNSIGNED | PK | 事件 ID |
| session_id | BIGINT UNSIGNED | FK, not null | 游戏局 ID |
| user_id | BIGINT UNSIGNED | FK, not null | 用户 ID |
| event_type | VARCHAR(50) | not null | start/jump_success/jump_failed/question_shown/answer_submitted/score_sync/complete |
| sequence_no | INT | not null | 客户端事件序号 |
| score | INT | nullable | 事件发生时分数 |
| client_timestamp | DATETIME | nullable | 客户端时间 |
| server_received_at | DATETIME | not null | 服务端接收时间 |
| payload | JSON | nullable | 事件详情 |
| signature_valid | BOOLEAN | nullable | 签名是否有效 |
| created_at | DATETIME | not null | 创建时间 |

---

### 6.10 answer_records 答题记录表

| 字段 | 类型 | 约束 | 说明 |
|---|---|---|---|
| id | BIGINT UNSIGNED | PK | 答题记录 ID |
| session_id | BIGINT UNSIGNED | FK, not null | 游戏局 ID |
| user_id | BIGINT UNSIGNED | FK, not null | 用户 ID |
| question_id | BIGINT UNSIGNED | FK, not null | 题目 ID |
| selected_answer | CHAR(1) | not null | 用户选择：A/B/C/D |
| correct_answer | CHAR(1) | not null | 当时正确答案快照 |
| is_correct | BOOLEAN | not null | 是否正确 |
| score_before | INT | nullable | 答题触发时的游戏分数 |
| score_after | INT | nullable | 答题完成后的游戏分数 |
| question_snapshot | JSON | nullable | 题目与选项快照 |
| answered_at | DATETIME | not null | 答题时间 |
| created_at | DATETIME | not null | 创建时间 |

说明：默认不加 `session_id + question_id` 唯一约束，因为同一局不限制固定题目数量。若产品要求同一局不重复出题，应由业务层控制。

---

### 6.11 content_pages 富文本内容表

| 字段 | 类型 | 约束 | 说明 |
|---|---|---|---|
| id | BIGINT UNSIGNED | PK | 内容 ID |
| type | VARCHAR(50) | not null | activity_rule/privacy_policy |
| title | VARCHAR(200) | not null | 标题 |
| content_html | MEDIUMTEXT | not null | 已过滤 HTML |
| content_json | JSON | nullable | 编辑器原始结构 |
| status | VARCHAR(20) | not null, default `draft` | draft/published/archived |
| version | INT | not null, default 1 | 版本号 |
| created_by | BIGINT UNSIGNED | FK, not null | 创建管理员 |
| published_by | BIGINT UNSIGNED | nullable, FK | 发布管理员 |
| created_at | DATETIME | not null | 创建时间 |
| updated_at | DATETIME | not null | 更新时间 |
| published_at | DATETIME | nullable | 发布时间 |

---

### 6.12 system_settings 系统设置表

| 字段 | 类型 | 约束 | 说明 |
|---|---|---|---|
| id | BIGINT UNSIGNED | PK | 设置 ID，单活动阶段通常只有一行 |
| activity_title | VARCHAR(200) | not null | 活动标题 |
| start_time | DATETIME | not null | 活动开始时间 |
| end_time | DATETIME | not null | 活动结束时间 |
| leaderboard_limit | INT | not null, default 100 | 用户端排行榜展示数量 |
| show_realtime_leaderboard | BOOLEAN | not null, default true | 是否展示实时榜单 |
| show_frozen_leaderboard | BOOLEAN | not null, default false | 是否展示冻结榜单 |
| anti_cheat_enabled | BOOLEAN | not null, default true | 是否启用防作弊 |
| created_at | DATETIME | not null | 创建时间 |
| updated_at | DATETIME | not null | 更新时间 |

约束：`start_time < end_time`，`leaderboard_limit > 0`。

---

### 6.13 anti_cheat_events 风险事件表

| 字段 | 类型 | 约束 | 说明 |
|---|---|---|---|
| id | BIGINT UNSIGNED | PK | 风险事件 ID |
| user_id | BIGINT UNSIGNED | FK, not null | 用户 ID |
| session_id | BIGINT UNSIGNED | nullable, FK | 游戏局 ID |
| event_id | BIGINT UNSIGNED | nullable, FK | 游戏事件 ID |
| rule_code | VARCHAR(100) | not null | 风控规则编码 |
| risk_level | VARCHAR(20) | not null | low/medium/high/critical |
| risk_score | INT | not null | 风险分 |
| evidence | JSON | nullable | 命中证据 |
| status | VARCHAR(20) | not null, default `open` | open/confirmed/ignored/resolved |
| reviewed_by | BIGINT UNSIGNED | nullable, FK | 审核管理员 |
| reviewed_at | DATETIME | nullable | 审核时间 |
| created_at | DATETIME | not null | 创建时间 |

---

### 6.14 anti_cheat_rules 防作弊规则配置表

| 字段 | 类型 | 约束 | 说明 |
|---|---|---|---|
| id | BIGINT UNSIGNED | PK | 规则 ID |
| rule_code | VARCHAR(100) | unique, not null | 规则编码 |
| name | VARCHAR(100) | not null | 规则名称 |
| description | VARCHAR(500) | nullable | 规则说明 |
| threshold_value | VARCHAR(100) | nullable | 阈值配置 |
| enabled | BOOLEAN | not null, default true | 是否启用 |
| auto_exclude | BOOLEAN | not null, default false | 命中后是否自动排除 |
| created_at | DATETIME | not null | 创建时间 |
| updated_at | DATETIME | not null | 更新时间 |

初始化规则建议包括：分数增长速度异常、跳跃间隔过于稳定、接口请求频率异常、客户端签名异常。

---

### 6.15 leaderboard_freezes 排行榜冻结批次表

| 字段 | 类型 | 约束 | 说明 |
|---|---|---|---|
| id | BIGINT UNSIGNED | PK | 冻结批次 ID |
| name | VARCHAR(200) | not null | 冻结名称 |
| status | VARCHAR(20) | not null, default `draft` | draft/frozen/cancelled |
| total_count | INT | not null, default 0 | 榜单人数 |
| generated_by | BIGINT UNSIGNED | FK, not null | 生成人 |
| frozen_by | BIGINT UNSIGNED | nullable, FK | 冻结人 |
| generated_at | DATETIME | not null | 生成时间 |
| frozen_at | DATETIME | nullable | 冻结时间 |
| remark | TEXT | nullable | 备注 |

---

### 6.16 leaderboard_freeze_items 排行榜冻结明细表

| 字段 | 类型 | 约束 | 说明 |
|---|---|---|---|
| id | BIGINT UNSIGNED | PK | 冻结明细 ID |
| freeze_id | BIGINT UNSIGNED | FK, not null | 冻结批次 ID |
| rank_no | INT | not null | 名次 |
| user_id | BIGINT UNSIGNED | FK, not null | 用户 ID |
| display_code | VARCHAR(32) | not null | 用户端展示码快照 |
| score | INT | not null | 冻结分数 |
| achieved_at | DATETIME | nullable | 达成时间 |
| session_id | BIGINT UNSIGNED | nullable, FK | 最高分来源游戏局 |
| created_at | DATETIME | not null | 创建时间 |

索引建议：`freeze_id + rank_no` 唯一，`freeze_id + user_id` 用于查询用户冻结排名。

---

## 7. 接口设计约定

### 7.1 通用响应格式

```json
{
  "success": true,
  "data": {},
  "error": null,
  "meta": null
}
```

错误响应：

```json
{
  "success": false,
  "data": null,
  "error": {
    "code": "ACTIVITY_NOT_STARTED",
    "message": "活动尚未开始"
  },
  "meta": null
}
```

分页响应：

```json
{
  "success": true,
  "data": [],
  "error": null,
  "meta": {
    "page": 1,
    "pageSize": 20,
    "total": 100
  }
}
```

### 7.2 常见错误码

| 错误码 | 说明 |
|---|---|
| UNAUTHORIZED | 未登录或登录态失效 |
| FORBIDDEN | 无权限 |
| VALIDATION_ERROR | 参数校验失败 |
| WECHAT_AUTH_FAILED | 微信授权失败 |
| ACTIVITY_NOT_CONFIGURED | 活动未配置 |
| ACTIVITY_NOT_STARTED | 活动未开始 |
| ACTIVITY_ENDED | 活动已结束 |
| QUESTION_NOT_ENOUGH | 启用题目数量不足 |
| GAME_SESSION_NOT_FOUND | 游戏局不存在 |
| GAME_SESSION_COMPLETED | 游戏局已完成 |
| QUESTION_NOT_FOUND | 题目不存在 |
| USER_DISABLED | 用户已禁用 |
| USER_RISK_BLOCKED | 用户被风控限制 |
| SCORE_REJECTED | 分数被风控拒绝 |
| LEADERBOARD_FROZEN | 排行榜已冻结 |
| IMPORT_FILE_INVALID | 导入文件不合法 |

---

## 8. H5 用户端接口清单

### 8.1 微信授权

#### GET `/api/auth/wechat/redirect`

生成微信网页授权地址并重定向。

Query：

| 参数 | 必填 | 说明 |
|---|---|---|
| redirect | 否 | 授权完成后的回跳地址 |

响应：

```text
302 Redirect to WeChat OAuth URL
```

---

#### GET `/api/auth/wechat/callback`

微信授权回调，后端通过 `code` 换取 `openid`。

Query：

| 参数 | 必填 | 说明 |
|---|---|---|
| code | 是 | 微信授权 code |
| state | 否 | 防 CSRF 状态参数 |

处理结果：

```text
302 Redirect to H5 activity home
```

---

#### GET `/api/me`

获取当前 H5 用户信息。

响应示例：

```json
{
  "success": true,
  "data": {
    "id": "u_1",
    "displayCode": "A8F3",
    "highestScore": 80,
    "playCount": 6,
    "riskLevel": "none",
    "lastLoginAt": "2026-08-02T10:00:00+08:00"
  },
  "error": null,
  "meta": null
}
```

---

### 8.2 活动信息

#### GET `/api/activity`

获取活动配置和当前状态。

响应示例：

```json
{
  "success": true,
  "data": {
    "title": "医院跳一跳",
    "status": "active",
    "startTime": "2026-08-01T00:00:00+08:00",
    "endTime": "2026-08-31T23:59:59+08:00",
    "leaderboardLimit": 100,
    "leaderboardMode": "realtime"
  },
  "error": null,
  "meta": null
}
```

---

#### GET `/api/activity/rules`

获取已发布活动规则富文本。

---

#### GET `/api/activity/privacy-policy`

获取已发布隐私政策富文本。

---

### 8.3 游戏流程

#### POST `/api/game-sessions`

创建游戏局。

请求体：

```json
{
  "clientInfo": {
    "userAgent": "Mozilla/5.0 ...",
    "screenWidth": 390,
    "screenHeight": 844,
    "devicePixelRatio": 3
  }
}
```

响应示例：

```json
{
  "success": true,
  "data": {
    "sessionId": "gs_1",
    "status": "started",
    "score": 0,
    "startedAt": "2026-08-02T10:00:00+08:00"
  },
  "error": null,
  "meta": null
}
```

---

#### POST `/api/game-sessions/{sessionId}/events`

上报游戏关键事件，用于分数同步和防作弊分析。

请求体：

```json
{
  "eventType": "jump_success",
  "sequenceNo": 12,
  "score": 36,
  "clientTimestamp": "2026-08-02T10:00:05+08:00",
  "payload": {
    "jumpDistance": 128,
    "pressDurationMs": 430
  },
  "signature": "optional-client-signature"
}
```

响应示例：

```json
{
  "success": true,
  "data": {
    "accepted": true,
    "riskLevel": "none",
    "serverScore": 36
  },
  "error": null,
  "meta": null
}
```

---

#### PATCH `/api/game-sessions/{sessionId}/score`

同步当前跳一跳分数。该接口可作为简化同步接口；正式实现中建议优先使用事件上报接口。

请求体：

```json
{
  "score": 36
}
```

---

#### POST `/api/game-sessions/{sessionId}/failure-question`

跳跃失败后获取一道题目。

响应示例：

```json
{
  "success": true,
  "data": {
    "question": {
      "id": "q_1",
      "question": "以下哪项是正确的洗手方式？",
      "options": {
        "A": "只用清水冲洗",
        "B": "使用流动水和洗手液认真揉搓",
        "C": "只擦湿纸巾",
        "D": "无需洗手"
      }
    }
  },
  "error": null,
  "meta": null
}
```

注意：响应中不能包含正确答案。

---

#### POST `/api/game-sessions/{sessionId}/answers`

提交失败后弹窗中的答案。

请求体：

```json
{
  "questionId": "q_1",
  "selectedAnswer": "B",
  "currentScore": 36
}
```

响应示例，答对：

```json
{
  "success": true,
  "data": {
    "questionId": "q_1",
    "selectedAnswer": "B",
    "isCorrect": true,
    "canContinue": true,
    "gameEnded": false,
    "currentScore": 36,
    "explanation": "正确洗手应使用流动水和洗手液认真揉搓。"
  },
  "error": null,
  "meta": null
}
```

响应示例，答错：

```json
{
  "success": true,
  "data": {
    "questionId": "q_1",
    "selectedAnswer": "A",
    "isCorrect": false,
    "canContinue": false,
    "gameEnded": true,
    "currentScore": 36,
    "isNewHighestScore": false,
    "highestScore": 80,
    "explanation": "正确洗手应使用流动水和洗手液认真揉搓。",
    "endReason": "wrong_answer"
  },
  "error": null,
  "meta": null
}
```

---

#### POST `/api/game-sessions/{sessionId}/complete`

结束游戏并结算。通常由答题错误触发，也可用于用户主动退出。

请求体：

```json
{
  "score": 36,
  "endReason": "wrong_answer"
}
```

响应示例：

```json
{
  "success": true,
  "data": {
    "sessionId": "gs_1",
    "score": 36,
    "answerCount": 3,
    "correctAnswerCount": 2,
    "wrongAnswerCount": 1,
    "isNewHighestScore": false,
    "highestScore": 80,
    "rank": 12,
    "riskLevel": "none",
    "endReason": "wrong_answer"
  },
  "error": null,
  "meta": null
}
```

---

#### GET `/api/game-sessions/{sessionId}/result`

获取游戏结算结果。

---

### 8.4 排行榜

#### GET `/api/leaderboard`

获取用户端排行榜。若存在已发布冻结榜单，优先返回冻结榜单；否则返回实时榜单。

Query：

| 参数 | 必填 | 默认 | 说明 |
|---|---|---|---|
| limit | 否 | 系统配置值 | 返回数量 |

响应示例：

```json
{
  "success": true,
  "data": {
    "mode": "frozen",
    "items": [
      {
        "rank": 1,
        "displayCode": "A8F3",
        "highestScore": 100,
        "achievedAt": "2026-08-02T10:00:00+08:00"
      }
    ],
    "me": {
      "rank": 12,
      "highestScore": 80,
      "displayCode": "19C2"
    }
  },
  "error": null,
  "meta": null
}
```

---

#### GET `/api/leaderboard/me`

获取当前用户排名。

---

## 9. 管理后台接口清单

### 9.1 管理员认证

#### POST `/api/admin/login`

请求体：

```json
{
  "username": "admin",
  "password": "password"
}
```

---

#### POST `/api/admin/logout`

退出登录。

---

#### GET `/api/admin/me`

获取当前管理员信息。

---

### 9.2 用户管理

#### GET `/api/admin/users`

Query：

| 参数 | 必填 | 说明 |
|---|---|---|
| page | 否 | 页码 |
| pageSize | 否 | 每页数量 |
| keyword | 否 | 搜索 openid/displayCode |
| status | 否 | active/disabled |
| riskLevel | 否 | none/low/medium/high/critical |
| sortBy | 否 | highestScore/createdAt/lastLoginAt/riskLevel |
| sortOrder | 否 | asc/desc |

---

#### GET `/api/admin/users/{userId}`

获取用户详情。

---

#### GET `/api/admin/users/{userId}/game-sessions`

获取用户游戏记录。

---

#### GET `/api/admin/users/{userId}/answer-records`

获取用户答题记录。

---

#### GET `/api/admin/users/{userId}/anti-cheat-events`

获取用户风险记录。

---

#### PATCH `/api/admin/users/{userId}/status`

请求体：

```json
{
  "status": "disabled"
}
```

---

#### PATCH `/api/admin/users/{userId}/risk-level`

请求体：

```json
{
  "riskLevel": "high",
  "remark": "短时间内多次异常高分"
}
```

---

### 9.3 题库管理

#### GET `/api/admin/questions`

Query：

| 参数 | 必填 | 说明 |
|---|---|---|
| page | 否 | 页码 |
| pageSize | 否 | 每页数量 |
| keyword | 否 | 搜索题干 |
| status | 否 | enabled/disabled |

---

#### POST `/api/admin/questions`

请求体：

```json
{
  "question": "以下哪项是正确的洗手方式？",
  "optionA": "只用清水冲洗",
  "optionB": "使用流动水和洗手液认真揉搓",
  "optionC": "只擦湿纸巾",
  "optionD": "无需洗手",
  "correctAnswer": "B",
  "explanation": "正确洗手应使用流动水和洗手液认真揉搓。",
  "status": "enabled",
  "sortOrder": 0
}
```

---

#### GET `/api/admin/questions/{questionId}`

获取题目详情。

---

#### PATCH `/api/admin/questions/{questionId}`

编辑题目。

---

#### DELETE `/api/admin/questions/{questionId}`

软删除题目。

---

#### PATCH `/api/admin/questions/{questionId}/status`

请求体：

```json
{
  "status": "disabled"
}
```

---

#### GET `/api/admin/questions/import-template`

下载题库导入模板。

---

#### POST `/api/admin/questions/import`

上传 Excel 并导入题库。

请求：`multipart/form-data`

| 字段 | 必填 | 说明 |
|---|---|---|
| file | 是 | Excel 文件 |

---

#### GET `/api/admin/questions/import-batches`

查看导入批次列表。

---

#### GET `/api/admin/questions/import-batches/{batchId}`

查看导入批次详情。

---

#### GET `/api/admin/questions/export`

导出当前题库。

---

### 9.4 游戏记录管理

#### GET `/api/admin/game-sessions`

Query：

| 参数 | 必填 | 说明 |
|---|---|---|
| page | 否 | 页码 |
| pageSize | 否 | 每页数量 |
| userId | 否 | 用户 ID |
| status | 否 | started/completed/abandoned/suspicious/invalid |
| endReason | 否 | wrong_answer/user_exit/activity_ended/risk/system |
| riskLevel | 否 | none/low/medium/high/critical |
| reviewStatus | 否 | pending/approved/rejected |
| startTime | 否 | 查询起始时间 |
| endTime | 否 | 查询结束时间 |

---

#### GET `/api/admin/game-sessions/{sessionId}`

获取游戏局详情和本局答题记录。

---

#### GET `/api/admin/game-sessions/{sessionId}/events`

获取游戏局事件日志。

---

#### PATCH `/api/admin/game-sessions/{sessionId}/review`

人工审核游戏局。

请求体：

```json
{
  "reviewStatus": "rejected",
  "remark": "分数增长速度异常，判定无效"
}
```

---

### 9.5 答题记录管理

#### GET `/api/admin/answer-records`

Query：

| 参数 | 必填 | 说明 |
|---|---|---|
| page | 否 | 页码 |
| pageSize | 否 | 每页数量 |
| userId | 否 | 用户 ID |
| sessionId | 否 | 游戏局 ID |
| questionId | 否 | 题目 ID |
| isCorrect | 否 | true/false |
| startTime | 否 | 查询起始时间 |
| endTime | 否 | 查询结束时间 |

---

### 9.6 富文本内容管理

#### GET `/api/admin/content-pages`

查询内容页列表。

Query：

| 参数 | 必填 | 说明 |
|---|---|---|
| type | 否 | activity_rule/privacy_policy |
| status | 否 | draft/published/archived |

---

#### POST `/api/admin/content-pages`

创建内容草稿。

---

#### PATCH `/api/admin/content-pages/{contentId}`

编辑内容。

请求体示例：

```json
{
  "title": "活动规则",
  "contentHtml": "<h1>活动规则</h1><p>用户失败后答题，答对继续。</p>",
  "contentJson": {}
}
```

---

#### POST `/api/admin/content-pages/{contentId}/publish`

发布内容。

---

#### POST `/api/admin/content-pages/{contentId}/rollback`

回滚到指定版本。

---

#### POST `/api/admin/uploads`

上传富文本图片资源。

---

### 9.7 素材资源管理

#### GET `/api/admin/assets`

查询素材资源位列表。

Query：

| 参数 | 必填 | 说明 |
|---|---|---|
| status | 否 | enabled/disabled |

---

#### GET `/api/admin/assets/{assetKey}`

获取单个资源位详情。

`assetKey` 可选值：

```text
player / boxTop / boxSide / cylTop / cylSide / bg
```

---

#### PATCH `/api/admin/assets/{assetKey}`

更新素材资源位配置。

请求体示例：

```json
{
  "name": "小人（护士）",
  "description": "透明底 PNG，建议宽高比约 1:2，图片底部为脚。",
  "fileUrl": "assets/player.png",
  "fileType": "png",
  "fitMode": "contain",
  "status": "enabled"
}
```

说明：`bg.fileUrl` 允许为空，表示用户端使用内置渐变背景。

---

#### POST `/api/admin/assets/{assetKey}/upload`

上传或替换某个资源位的素材文件。

请求：`multipart/form-data`

| 字段 | 必填 | 说明 |
|---|---|---|
| file | 是 | 图片文件，支持 PNG/JPG/JPEG/WebP |

---

### 9.8 系统设置

#### GET `/api/admin/settings`

获取系统设置。

---

#### PATCH `/api/admin/settings`

请求体：

```json
{
  "activityTitle": "医院跳一跳",
  "startTime": "2026-08-01T00:00:00+08:00",
  "endTime": "2026-08-31T23:59:59+08:00",
  "leaderboardLimit": 100,
  "showRealtimeLeaderboard": true,
  "showFrozenLeaderboard": false,
  "antiCheatEnabled": true
}
```

---

### 9.9 防作弊管理

#### GET `/api/admin/anti-cheat-events`

查询风险事件。

Query：

| 参数 | 必填 | 说明 |
|---|---|---|
| page | 否 | 页码 |
| pageSize | 否 | 每页数量 |
| userId | 否 | 用户 ID |
| sessionId | 否 | 游戏局 ID |
| riskLevel | 否 | low/medium/high/critical |
| ruleCode | 否 | 风控规则编码 |
| status | 否 | open/confirmed/ignored/resolved |

---

#### GET `/api/admin/anti-cheat-events/{eventId}`

查看风险事件详情。

---

#### PATCH `/api/admin/anti-cheat-events/{eventId}/review`

审核风险事件。

请求体：

```json
{
  "status": "confirmed",
  "remark": "确认异常"
}
```

---

### 9.10 排行榜管理

#### GET `/api/admin/leaderboard`

查看实时排行榜。

Query：

| 参数 | 必填 | 说明 |
|---|---|---|
| page | 否 | 页码 |
| pageSize | 否 | 每页数量 |
| keyword | 否 | 搜索 openid/displayCode |
| includeDisabled | 否 | 是否包含禁用用户 |
| includeRiskUsers | 否 | 是否包含风险用户 |

---

#### POST `/api/admin/leaderboard/freezes/preview`

生成冻结榜单预览。

---

#### POST `/api/admin/leaderboard/freezes`

创建并冻结排行榜。

请求体：

```json
{
  "name": "医院跳一跳活动最终榜单",
  "remark": "已排除无效分数和高风险用户"
}
```

---

#### GET `/api/admin/leaderboard/freezes`

查看冻结批次列表。

---

#### GET `/api/admin/leaderboard/freezes/{freezeId}`

查看冻结榜单详情。

---

#### POST `/api/admin/leaderboard/freezes/{freezeId}/cancel`

取消冻结榜单。

---

#### GET `/api/admin/leaderboard/export`

导出实时排行榜。

---

#### GET `/api/admin/leaderboard/freezes/{freezeId}/export`

导出冻结排行榜。

---

## 10. 安全、风控与合规要求

### 10.1 微信授权安全

- 公众号 `appsecret` 只能存放在后端环境变量或密钥管理系统中。
- 前端不得出现 `appsecret`。
- 微信授权回调需要校验 `state`，降低 CSRF 风险。
- 登录态 cookie 建议设置 `HttpOnly`、`Secure`、`SameSite=Lax`。

### 10.2 后台安全

- 后台接口必须登录后访问。
- 管理员密码必须 hash 存储。
- 登录接口需要基础限流，避免暴力破解。
- 管理后台建议限制公网访问或增加额外访问控制。
- 关键操作必须写入操作日志，包括题库导入、内容发布、风控审核、排行榜冻结。

### 10.3 答题与分数安全

- 正确答案不提前下发到前端。
- 答案由后端判定。
- 答题错误后由后端结束游戏局。
- 活动结束后不能继续产生有效分数。
- 跳一跳分数需要通过事件日志、分数同步、频率限制和风险规则进行校验。
- 高风险分数不进入公开排行榜，除非管理员人工恢复。

#### H5 防作弊边界

H5 运行在用户设备和浏览器环境中，无法绝对防止本地调试、请求伪造或分数篡改。本项目防作弊目标是通过事件日志、频率限制、签名校验、风险规则和人工审核降低作弊风险，并为排行榜审核提供证据链；不承诺完全阻止所有作弊行为。若活动涉及奖品或严肃评奖，应优先采用事件上报 + 服务端重算/校验，并配合人工冻结榜单。

### 10.4 富文本安全

- 富文本 HTML 入库前或出库前必须进行安全过滤。
- 禁止 `<script>`、事件属性、危险 URL scheme。
- 图片上传需要限制文件类型和大小。
- 外链建议加白名单或安全提示。

### 10.5 Excel 导入安全

- 限制上传文件类型和大小。
- 校验 Excel 表头和每行数据。
- 不直接执行或渲染 Excel 中的公式。
- 导入失败明细不应泄露服务器路径或内部错误堆栈。

### 10.6 隐私合规

隐私政策至少说明：

- 系统收集 `openid`。
- 系统收集游戏行为数据、答题记录和风控数据。
- 收集目的：身份识别、游戏记录、分数统计、排行榜展示、防作弊。
- 用户端排行榜不展示完整 `openid`。
- 数据保存期限和联系方式。

---

## 11. 验收标准汇总

### 11.1 用户登录

- 微信内访问可完成公众号网页授权。
- 系统能获取 `openid` 并创建/更新用户。
- 非微信环境访问有明确提示。

### 11.2 活动控制

- 后台可配置开始时间和结束时间。
- 未开始不能参与。
- 进行中可以参与。
- 已结束不能继续产生分数，但可以查看排行榜。

### 11.3 题库管理与导入导出

- 后台可增删改查题目。
- 题目支持 A/B/C/D 单选。
- 正确答案只能为 A/B/C/D。
- 跳跃失败后只抽取启用题目。
- 后台可下载导入模板。
- 后台可通过 Excel 批量导入题目。
- 导入结果展示成功数、失败数和失败原因。
- 后台可导出题库。

### 11.4 跳一跳与答题流程

- 用户开始游戏后先进行跳一跳。
- 跳跃成功继续游戏并累计分数。
- 跳跃失败后弹出答题窗口。
- 答题正确后可以继续跳一跳。
- 答题错误后本局结束，并提示用户重新开始。
- 每次失败答题都生成答题记录。
- 关键游戏行为生成事件日志。

### 11.5 最高分、防作弊与排行榜

- 用户可不限次数参与。
- 系统记录用户最高跳一跳分数。
- 系统能标记异常分数、异常频率和异常请求。
- 高风险或无效游戏局不进入排行榜。
- 管理员可人工审核异常游戏局和风险用户。
- 排行榜按最高分排序。
- 同分按最高分达成时间更早者靠前。
- 用户端排行榜不展示完整 `openid`。

### 11.6 富文本内容

- 管理员可编辑活动规则和隐私政策。
- 内容支持富文本格式。
- 用户端展示已发布版本。
- 危险 HTML 会被过滤。
- 支持历史版本和回滚。

### 11.7 排行榜审核与冻结

- 管理员可查看实时排行榜。
- 管理员可排除异常用户或异常游戏局。
- 管理员可生成冻结榜单。
- 冻结后用户端展示冻结榜单。
- 管理员可导出实时榜单和冻结榜单。
- 排行榜审核、冻结、取消冻结操作写入操作日志。

### 11.8 管理后台

- 管理员可登录后台。
- 管理员可维护题库和系统设置。
- 管理员可查看用户、游戏记录、答题记录、风险记录和排行榜。
- 管理员关键操作有日志可追溯。

---

## 12. 后续可扩展方向

1. 多期活动：增加 `activities` 表，将题库、游戏局、排行榜关联到活动。
2. 用户头像昵称：如运营需要，可改用 `snsapi_userinfo` 授权。
3. 奖品核销：增加获奖名单、兑奖状态和核销后台。
4. 多管理员角色权限：区分运营、审核员、超级管理员。
5. 更强防作弊：服务端重放校验、WebAssembly 混淆、设备指纹、验证码、人机识别等。
