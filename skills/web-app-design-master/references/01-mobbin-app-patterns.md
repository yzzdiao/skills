# App 设计参考手册（Mobbin 内容内化版）

> 更新：2026-12-25　｜　来源：Mobbin 公开研究（1,460 条 onboarding、2,108 个 dashboard、859 个 streak、约 3,000 个 paywall 分析、317,427 次 MCP 查询）、Mobbin 全站屏型/流程分类（sitemap）与 Mobbin 自家改版复盘。
> 用法：做 App / 网页 / 后台之前，先按「屏型」读对应条目 → 横向找 2–3 个已上线产品对照 → 出结构再写代码。**惯例不是最佳实践，案例只证明"有人这么做"，不证明"这么做会涨"。**

---

## 0. 默认工作流（以后做 App 都按这个顺序）

1. **定屏型**：onboarding / 登录 / 首页 / 看板 / 设置 / 付费墙 / 空状态 / 聊天 / 结账 / 落地页……
2. **读对应条目**：结构、数据、标杆、坑（见 §2）。
3. **找 2–3 个同类已上线产品**（最好是对手成对比较：Calm↔Headspace、Oura↔WHOOP、Linear↔Notion、ChatGPT↔Claude、Monzo↔Revolut），看它们是「都这么做」还是「各有解法」。
4. **先定文案与信息层级，再画布局**：每个布局决定同时是文案决定。
5. **交付前过 §4 自检清单**；用 AI 写 UI 之前，先把 §2 对应条目的参考喂给它。

---

## 1. 八条总纲（写在所有屏之前）

1. **首屏回答三问**：这是什么 / 下一步做什么 / 用户此刻该是什么情绪。
2. **先给结论再给证据**：把 "so what" 放在图表或数据前面（一句话判定、有名字的指标）。
3. **对话 > 表单**：一屏一个决定；能用滑杆/选择就不让人打字；第 2–3 屏就给进度。
4. **先体验后收费**：付费前先给一口产品体验；被问过的人更愿意付钱；用答案生成方案。
5. **留白是设计**：敢于删除。5 个指标能说清就不上 20 个卡片；空白是主动选择。
6. **给数字起名字**：Streak / Readiness Score / "32% faster"——词汇让用户把数据说出口，成就感才留得住。
7. **文案写「会发生什么」**，不是「这是什么」（"Shows up in emails and shared links" > "Visible to all members"）。
8. **简单是体贴**（simple is considerate）：*"The work we put into simplifying it is work the user no longer has to do."*

---

## 2. 屏型与流程参考

### A. Onboarding（首次启动）

**目标**：尽快把用户送到 aha moment；长不是问题，"像表单"才是问题。

**数据**（1,460 条流程 / 986 个 App）
- 平均 25 屏，区间 3–187；Noom 113、Hinge 95、Duolingo 76；Midjourney 3、Copilot 4。
- 长度由「产品开始工作前必须知道什么」决定。分类均值：金融 40.1、健康 35.8、教育 29、生活 28.8、社交 26.3、商业 24.5、效率 24.3、音乐 24.2、体育 21.6、娱乐 19.9、美食 18.8、新闻 18.6、购物 18.2、AI 17.7、旅行 16.6、开发工具 16.5、设计 13.8、地图 13.4。平台：Web 21 / Android 24.9 / iOS 26.5。
- 71% 在 onboarding 弹付费墙的 App 从没问过用户任何问题；只有 6% 先个性化再收费（平均 42 屏）。用户真会走完长流程并付费（BitePal 61 屏，第一年 $400k）。

**五个抓手（让长流程不觉长）**
1. **进度条**：第 2–3 屏就出现，此后常驻。
2. **个人问题**：一次一题；滑杆 / 二选一 / 卡片选择，代替输入框（Noom 用 10 个"我同意哪边"的滑杆）。
3. **镜像**：答完告诉用户"你是谁"（Structure Seeker；"Judy 的 2 个月个性化课程"）。
4. **先尝一口产品**：付费前给一次真实体验（Duolingo 第 12 屏直接上第一课；Headspace 先呼吸 20 秒；Hinge 第 15 屏写个人资料问答）。
5. **用答案生成方案**：把回答变成可见的计划/结果。

**推荐结构**
欢迎/目标 → 个性化问题（3–8 屏，一屏一题）→ "分析中"过渡 → 镜像结果 → 产品小体验 → 个性化方案 → 账号 → 付费墙。

**账号与权限的时机（Duolingo 的公开流程）**
19 屏到第一课；第一课前**不注册**；注册在拿到 XP 后才出现；系统权限弹窗在第 13 屏、用户已承诺每日目标之后。

**不要**
一进来就要注册/通知/定位；连续表单字段；问了一堆却不用；"空白前先弹优惠码"。

---

### B. 登录 / 注册 / 账号（Auth）

**为什么重要**：Mobbin MCP 头号搜索是 "login screen"（319 人）；Web 屏型筛选中 Login 占 10.2%、Signup 6.5%。

**结构**
Logo/标题 → 第三方登录（Continue with Apple / Google，放在表单上方）→ 分隔线 "or" → 邮箱或手机 → 密码或 6 位验证码 → 唯一主 CTA → 登录/注册切换 → 忘记密码 → 小字条款。

**惯例**
- 主操作唯一；按钮写动作（"Continue" / "Create account"），不写 "Submit"。
- 验证码支持粘贴、自动分格；错误就近显示并保留输入。
- 邮箱/密码旁给显隐切换、caps lock 提示。
- **账号能晚则晚**：先让用户获得价值，再要账号（Duolingo 注册在首课后）。
- 密码重置走"发链接/验证码 → 设新密码 → 回登录"最短路径。
- 支持 passkey / magic link 更佳；至少让第三方登录可见。

**Mobbin 对应流程**：creating-account / registering / logging-in / verifying / resetting-password / switching-account / logging-out。

---

### C. Home / Dashboard（首页 / 看板）

**原文**：*"Most dashboards show you the data. The best ones almost protect you from it."*

**数据**（2,108 个看板屏 / 536 个 App）
- "dashboard" 是站内第一搜索词（占自由文本 8.9%），筛选量是第二名的 3.27 倍。
- 19% 的 App 把 dashboard 当登录后首页；Web 有 54.8% 的 App 带看板（iOS 40.8%、Android 36.8%）。

**五个模式**
1. **首屏就是产品**：Shopify Live View 用地球+实时访客点；Navattic 直接点名"Dropbox 8 visitors, 8m 16s"。
2. **替用户读数据**：Fey 在图表旁标注"为什么跌/财报日"；Runna 跑完自动生成复盘、状态、下一步。
3. **给数字一个名字与判定**：Duolingo streak；Oura Readiness Score 63；Apple 三环（"我今天合上环了"成了日常口语）。
4. **把 so what 放在数据前**：Linktree / Binance 在图表上方先给一句 AI 结论（"近期情绪从恐惧转向中性"）；Amplitude 写 "308 anomalies flagged since June 1"。
5. **敢于删**：Plausible 只有 5 个指标 + 1 张图 + 2 栏；Revolut 首页 = 余额 + 3 个按钮。细节放在点击之后。

**结构模板**
顶部一句判定/问候 → 1 个主指标或主对象 → 1 张图/核心区 → 2 个列表（来源、Top 项）→ "查看更多"收走次级内容。

**不要**
一堆等大卡片；图在前结论在后；把 20 个指标全放首页；空数据只写 "No data"。

---

### D. Navigation（导航）

**移动端**
- 底部 Tab bar：3–5 个同级入口（Apple HIG / Material 均建议 3–5；Apple 说"尽量少，避免 More 溢出"）；图标+文字；当前项高亮。
- 超过 5 个的入口收进 Profile / Home 行内，不要塞 7 个 tab。
- 滚动时可以出现/收起 tab bar；内容流适合隐藏，主要分区保持可见。

**桌面端**
- 持久侧边栏，按 Workspace / Account 分组；选中项用 **2px 左激活边 + 轻底色**（Linear 做法）。
- 设置项多时：侧栏 + 内容区，或 tabs；不要 mega menu（Mobbin 改版时对比 Cursor / Framer / Attio 的导航后砍掉了 mega menu 方案）。
- 隐藏式汉堡菜单可发现性差，桌面端优先明示导航。

**返回与状态**
每屏明确返回；返回保留滚动位置与筛选条件；从通知进入要有正确 back stack。

**Mobbin 对应流程**：switching-view / filtering-sorting / searching-finding / showing-hiding 等。

---

### E. 搜索 / 列表 / 筛选

**数据**：Web 屏型筛选中，Filter & Sort 占 11%（仅次于 Dashboard 36%、Login 10.2%，高于 Home 9.2%）。

**惯例**
- 搜索框置顶；占位符写"搜什么"（"Search shoes"）；
- 输入即搜 + 最近搜索 + 建议词；显示结果计数；清空按钮明显。
- 筛选放 chip / bottom sheet / 侧栏 panel；选中态清楚；底部有"Show N results"。
- 无结果：保留搜索词，给"清除筛选"或推荐词；不要只写 "No results"。
- 列表：骨架屏而非转圈；下拉刷新；分页/无限滚动有终止线；每一行有主信息 + 次要信息 + 动作。

**Mobbin 对应屏**：suggestions-similar-items / search / filtering / listing flow / search-ux。

---

### F. 表单 / Wizard

- 一屏一个决定；顶部进度 "Step 2 of 3"；每步 1–3 个字段。
- 标签在输入框上方（不用占位符代替标签）；帮助文案说清后果（"改完会立刻对所有成员生效"）。
- 行内校验，错误用文字+颜色双编码；提交失败保留全部输入。
- 主按钮写结果（"Create workspace" / "Send invite"）；危险动作要二次确认并说明不可撤销。
- 能预填就预填，能默认就默认；支持草稿自动保存。
- 长表单拆成多步，比一页堆满好；Mobbin 流程：onboarding-forms、wizard-ui、example-sign-up-form。

---

### G. 空状态 / 加载 / 错误 / 成功

**空状态三件套**：说清这里会出现什么 + 为什么现在没有 + 一个直接产生数据的 CTA。
- 首次使用：给模板/例子/一键创建（Todoist 不给空状态，直接给一个已填好的 getting-started 列表）。
- 搜索无结果：给"调整关键词/清除筛选"。
- 权限/错误：解释 + 重试 / 申请权限，别和"本来就是空的"混在一起。
- 用产品语气和插画可以，但插画不能替代说明和按钮。
- 同一类空状态全产品复用同一模式。

**加载**：结构已知用 skeleton；长任务显示进度/阶段（"Analyzing your profile…"）；可取消。
**成功**：明确确认 + 下一步（"View activity" / "Share run" / "Track order"）。
**Mobbin 屏型**：empty-state / loading / error / acknowledgement-success / confirmation / permission / help-support。

---

### H. 设置 / 个人中心

**结构**
侧栏分 Workspace / Account → 主区大标题 + 一句说明 → 分组（每组一个主题）→ 每个设置项 = 名称 + 一句"会发生什么"的说明 + 右侧控件 → 底部 **Danger zone**（红色分隔线，破坏性操作放这里）。

**关键做法（来自 Mobbin 的 AI 生成对比）**
- 有参考（Notion / Linear / Stripe）：持久侧栏 + 2px 左激活边 + 红色分隔的 Danger zone + 解释性说明。
- 文案对比：
  - ❌ "Visible to all members"（是什么）
  - ✅ "Shows up in emails and shared links"（会发生什么）
- 自动保存 vs 保存按钮要明确（有"Save changes / Cancel"就别静默保存）。
- 账号删除/注销路径必须找得到，不藏。

**AI 味反例（无参考生成的通病）**：灰底上堆白卡片、通用蓝强调色、全篇 700 字重、卡片之外没有层级、每块一样大。
**解药**：先喂 3–5 张真实参考（指定结构/字重/灰度），再让 AI 写。

**Mobbin 屏型**：settings-preferences / my-account-profile / edit-button / delete-deactivate-account。

---

### I. 付费墙 / 定价 / 订阅

**移动端付费墙结构**
关闭按钮 → 结合用户的上下文（名字/目标：Judy 的 2 个月方案）→ 2 个 plan（一个 "MOST POPULAR" 推荐徽标）→ 年付月付切换（默认年付并展示折扣）→ 价格与试用（"Try for $0.00"）→ 唯一主 CTA → "Cancel anytime" → 法务小字。
（参考：Duolingo 的 Max 家庭方案页：2 个 plan、推荐徽标、试用价、随时取消。）

**时机（比配色重要）**
- 先给结果再谈钱（Opal 在展示结果后再弹付费墙：试用注册 7% → 17%）。
- 先个性化再付费；多页付费墙通常好过单页；用户往往在看到付费墙之前已经决定。
- 有数据说"有时不好看的付费墙转化更高"——说明差异在流程与心理时机，不在按钮颜色。

**行业基准（第三方 RevenueCat 2026，未逐条核验）**
2 个 plan 占 41–60%；可滚动布局 59–76%；高亮价格 74.5%；免费试用文案 54%；倒计时 ≤1.4%、进度条 ≤0.2%（少用胁迫式套路）。

**Web 定价页**
3 个 tier + 月/年切换 + 推荐档高亮 + 功能对比表 + FAQ + 真实证言。定价页要能被 10 秒扫完。

**Mobbin 屏型**：subscription-paywall / pricing / billing / canceling-subscription / subscribing-upgrading。

---

### J. 通知 / 权限

- **权限**：先自己画一屏解释"为什么需要 + 你能得到什么"，再弹系统框；在用户刚获得价值后请求（Duolingo 第 13 屏）；永远给 "Not now"。
- **通知中心**：按类别分组；未读点；一键已读；每类可开关；有"通知设置"入口。
- **Push / toast**：一句话、具体、可执行；慎用恐吓式倒计时。
- **Coach marks / tooltip**：只在首次且可跳过；一次只讲一件事。
- Mobbin 屏型/元素：permission / notifications / notification-panel / pop-up-notification / toast / coach-marks / tooltip。

---

### K. 聊天 / AI 界面

**数据**：AI 占 Mobbin MCP 查询 7.2%；大家最想看：thinking indicators、response streaming、tool-use displays、conversation branching。

**结构**
左侧会话列表 + 新建对话 → 中间消息流 → 底部多行输入（附件、发送/停止）→ 空会话 = 建议 prompt + 一句能力说明。
**消息动作**：流式输出 + 停止生成 + 重新生成 + 复制 + 点赞/点踩。
**过程可见**：思考中/正在用工具/步骤展示；引用来源可点。
**其他**：模型选择器、历史搜索、长对话分支/重命名、上下文长度提示。

**参考**：ChatGPT、Claude、Perplexity、Cal AI、Sana AI。
**不要**：空屏只有一个输入框；长回答没有停止键；出错只在控制台可见。

---

### L. 结账 / 支付 / 订单

- 流程：购物车 → 地址/配送 → 支付 → 确认页 → 订单详情/历史。
- 常驻订单摘要（order summary）；顶部步骤条；支持 Apple Pay / Google Pay / 卡；保存支付方式。
- 3DS/验证码有清晰引导；失败保留输入可重试。
- 成功页明确下一步（Track order / View receipt / Continue shopping）；历史里能申请退款/取消。
- Mobbin 流程：adding-to-cart-bag / checkout-flow / purchasing-ordering / canceling-order-refunding。

---

### M. 个人资料 / 帮助 / 合规

- Profile：头像、名称、简介、隐私开关；编辑后保存反馈明显。
- 账号安全：修改密码、登录设备、两步验证。
- 帮助：搜索 + 热门 FAQ + 联系入口 +（可选）AI 助手。
- 隐私政策 / 服务条款：可读、从设置可达、不挡流程；账号注销入口明确。

---

### N. 官网 / Landing Page（给 App 或网站做首页时）

**5 秒测试（硬指标）**：陌生人 5 秒内能否说出「这是什么 + 能干什么」。
**Hero 公式**
- 大标题：短、动词开头、含对象与结果（Mobbin："Where teams and agents find designs that work"）。
- 副标：一句品类定义 + 一个事实数字（"The design reference library for apps and sites. 621,500 shipped screens, new every week."）。
- 主 CTA（Join for free）+ 次 CTA（See plans →）。
- **直接放真实产品 UI**：Vercel 的做法——整块产品 UI 变灰、只留一个功能全对比度，"眼睛只有一个地方可去"。
- 信任条：客户/用户 logo。

**页面顺序参考**
Hero → 痛点（问题）→ 解决方式 → 功能/内容展示 → How it works → 客户证言 → 数据/对比 → FAQ / 定价 → 结尾 CTA + 品牌故事（可放页脚）。

**Bento 展示区规则（Mobbin 改版踩过的坑）**
- 3×2 等宽卡片，可预测的网格比花样布局更易读；
- 标签放进卡片里，少一层文字；
- 截图要明暗均衡、别选细节过碎的；
- 动画各自独立、变化轻微（6 张卡 500ms 内同时切换 = 抢注意力）。

**文案与协作**
- 删副标题是被迫排序信息：到底要说什么。
- 用词选"new every week"而不是"updated weekly"（"updated"听起来像例行维护）。
- 口味争论的终止方式：拉出别人已上线的页面（Linear 首页、Cursor/Framer/Attio 导航），而不是"我觉得"。
- 证言必须真实；AI 生成的引用/事实必须回原站核对（Mobbin 自己差点用了 Claude 编的 quote）。

---

### O. 视觉系统与组件底线

- **字体**：1 个无衬线主字体（中文配 1 个思源/苹方级别黑体）；标题 600–700，正文 400–500；行高 1.4–1.6。
- **颜色**：1 主色 + 1 强调色 + 中性灰阶（50–900）；危险红只给破坏性操作；成功绿只给结果。
- **间距**：4/8 网格；移动端触控区 ≥44px；底部 tab 留 safe area。
- **动效**：150–250ms、缓出；只给状态变化；不抢注意力。
- **组件**：按钮（primary/secondary/text/danger）、输入（label+helper+error）、toast、dialog、bottom sheet、chip、tabs、segmented control、switch、stepper、avatar。
- **反 AI 味**：不要灰底白卡片 + 通用蓝 + 全篇 700 字重；层级用字号/灰度/间距；主操作唯一。

---

## 3. 标杆速查（找参考时先看这些）

| 屏型 | 可参考产品（Mobbin 案例） |
|---|---|
| Onboarding | Duolingo（进度条/先课后注册）、Headspace（先呼吸）、Noom（滑杆问卷+镜像+个性化方案）、Hinge（资料问答）、BitePal（拟人化小角色） |
| Dashboard | Shopify Live View、Front（热力图）、Navattic、Fey（标注"为什么"）、Runna（跑后复盘）、Oura（Readiness）、Apple Fitness（三环）、Plausible（极简）、Revolut（余额+3 按钮）、Linear、Stripe |
| Paywall | Duolingo Max、Opal、Grammarly（按问卷推荐档位）、FocusFlight（登机牌式） |
| Settings | Notion、Linear、Stripe |
| AI 聊天 | ChatGPT、Claude、Perplexity、Cal AI、Sana AI |
| 金融 Onboarding | Monzo、Revolut、Wise、Cleo、Copilot Money、Monarch、YNAB |
| Landing Page | Mobbin、Linear、Vercel、Cursor、Framer、Attio、Lightcone |
| Streak / 习惯 | Duolingo、Finch、Apple Fitness、GitHub 贡献图、Atoms、Runna、Alma、Paired |
| 空状态 / 引导 | Todoist（预填列表）、Duolingo（插画+引导）、Apple Fitness |

---

## 4. 交付前自检清单（14 条）

1. 陌生人 5 秒内能说出"这是什么、能干什么"吗？
2. 首屏是否只有一个主操作？它写的是动作结果吗？
3. 用户下一步该做什么，屏幕上看得出来吗？
4. 多步流程有进度、一次一个决定、能不用打字就不用吗？
5. 账号/权限/付费之前，是否先给了价值或尝到了产品？
6. 空状态、加载、错误、成功各自都有内容与下一步吗？
7. 设置页的说明写的是"会发生什么"而不是"这是什么"吗？
8. 破坏性操作有红色分隔 + 二次确认吗？
9. 关键数字有名字、有判定、有对比吗？
10. 结论（so what）在数据前面吗？
11. 有没有能删掉一半、且不损失决策信息的卡片？
12. 下"行业惯例"结论前，横向比过 2–3 个已上线产品吗？
13. 有没有照抄受保护的设计/素材/文案？
14. 有没有把"别人这么做"误当成"这么做有效"？

---

## 5. 来源与边界

- 首页与上下文：https://mobbin.com/ ｜ https://mobbin.com/llms-full.txt
- 研究：/blog/the-long-onboarding-a-study-of-1-460-flows ｜ /blog/what-good-dashboard-design-looks-like ｜ /blog/streaks-are-about-losing-a-study-of-859-streak-designs ｜ /blog/how-to-use-mobbin-mcp ｜ /blog/how-to-ship-a-homepage-in-2026 ｜ /blog/designer-spotlight-one-library-for-all-your-needs
- 分类：https://mobbin.com/sitemap.xml（屏型/流程/网站区块/UI 元素的完整命名体系）
- 二手（未验证）：paywall 分析（约 3,000 个）来自 Korean blog 对 Mobbin 视频的转述；RevenueCat 行业基准来自第三方博客。
- 边界：Mobbin 案例只证明"已上线产品这么做了"，不证明带来转化/留存；惯例 ≠ 最佳实践；界面会过期；付费实图库与 MCP 需 Pro 账号，当前环境未接入。需要实图时，让用户在 Claude/Cursor/ChatGPT 里连 Mobbin MCP，或直接给截图。

---

## 6. 默认审美基线（你做 App 时的"审美应该是什么样"）

**一句话**：**克制、清楚、有证据**。判断标准是"这一屏有没有帮用户更快做对决定"，而不是"看起来像不像大厂"。

**审美公式**：**Linear / Stripe 的克制与秩序 + Duolingo 的友好引导 + Mobbin 的清晰排版**。

**视觉落点**
- 底色：暖白或中性灰（#FAFAF8 / #F7F7F5），卡片白；不用大面积渐变、玻璃拟态、炫光。
- 主色：只 1 个强调色（对比度 ≥ 4.5:1），其余全是灰阶；危险红只给删除/不可逆操作。
- 字体：1 个无衬线家族；大标题 28–44px / 600–700，正文 14–16px / 400–500；用字号、灰度、间距分层，不靠全篇加粗。
- 布局：8pt 网格；桌面内容最大宽 1100–1280px；一屏一个主对象；移动端单列，桌面端"侧栏 + 内容区"。
- 元素：圆角 8–12px；阴影只给浮层；线性图标同粗细；插画只给情绪，不替代按钮。
- 动效：150–250ms 缓出，只给状态变化；加载用骨架屏。
- 空状态：一句话 + 小插画/图标 + 一个 CTA。
- 文案口吻：短句、动词开头、说结果（"Get 3 months free" 而非 "Learn about pricing"）。

**五条不做**
1. 不堆等大白卡片 / 灰底白卡一层层嵌套（AI 味第一名）。
2. 不用通用蓝 + 全篇 700 字重 + 每块一样大。
3. 不在给出价值之前要注册、权限或付费。
4. 不用恐吓式倒计时、假紧迫感做留存。
5. 不照抄竞品；借结构，不借皮肤。

**审美判断句式（评审 / 面试直接用）**
- ❌ "我觉得这样更好看。"
- ✅ "这里按 Linear / Stripe 的惯例是 X；用户此刻该有的情绪是 Y，所以先给结论再给数据。"