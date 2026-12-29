# Web 端设计参考手册（流程 · Landing · 设计系统 · 电商可用性）

> 更新：2026-12-29｜定位：**Web 端（官网 / 落地页 / Web App / 后台 / 电商）**的第四本参考手册，与下列已有手册平行、互不替代：
> - `app-design-reference.md`（Mobbin · App 屏型与流程 A–O）
> - `ui-pattern-garage-reference.md`（UI Garage · 组件/状态模式卡 A1–E5）
> - `dribbble-visual-reference.md`（Dribbble · 视觉方向：1 色 1 字族 1 主视觉）
> - `behance-case-study-reference.md`（Behance · 项目叙事与作品集）
> - `material3.md` / `nng.md`（另一会话：M3 设计系统与 NN/g 可用性权威，不在此重复）
>
> **本手册补的缺口**：Web 端独有的四层——**流程库（Page Flows / Mobbin Web）→ 落地页库（Land-book / Lapa Ninja / Siteinspire / Awwwards / Pinterest）→ Web 设计系统（shadcn/ui / Radix UI / Polaris / Carbon / Material Web）→ 电商与表单可用性证据（Baymard）**。
>
> 标注：本文事实均来自 2026-12-29 实抓页面或第三方索引；**未能实抓的（Siteinspire 被合规拦截、Pinterest 需登录、部分站点的精确统计）已标注「未验证/第三方口径」**；第 3、4 节的设计规则是内化整理，不是任何一家官方原文。

---

## 0. 一分钟结论

- **Web 不是放大版 App**：App 是"一屏一事 + 底部导航"，Web 是"宽屏信息编排 + 顶部/侧边导航 + 滚动叙事 + 鼠标键盘 + 可深链"。把 App 单栏撑满桌面 = 最典型的 Web 烂设计。
- 四层各管一段：**流程看 Page Flows/Mobbin Web（视频流）→ 页面与区块看 Land-book/Lapa Ninja/Siteinspire（结构）→ 气质看 Awwwards（要打折看可用性）→ 系统落地看 shadcn/Radix/Polaris/Carbon → 结账表单看 Baymard（证据）**。
- Web 的审美公式：**信息层级 × 节奏（留白/栅格）× 克制（每屏一个焦点）× 系统一致性（tokens）× 转化路径（一个 CTA）**。
- 最硬的一组数字（Baymard 2026）：平均弃购率 **70.22%**；**59%** 的头部站点结账 UX 平庸或更差，**0 个"完美"**；只有 **2%** 桌面 / **1%** 移动结账被评为"good"；更好的结账设计平均可带来 **+35.26%** 转化率提升。<RichMediaReference>["https://baymard.com/research/checkout-usability"]</RichMediaReference>

---

## 1. 事实档案（2026-12-29 实抓）

| 名字 | 归类 | 是什么 | 关键事实 / 价格 |
|---|---|---|---|
| **Mobbin**（Web 侧） | 流程/截图库 | 已上线产品的真实屏 + 流程库 | 153,400+ 流程（含视频/动画/版本历史）、600k+ 屏；有免费层，$10/月（年付）；MCP + 团队版 REST API（Mobbin 官方 blog） |
| **Page Flows** | 流程视频库 | 带逐步标注的真实用户流程录屏 | 覆盖 iOS / Android / Web / Email；onboarding、结账、取消订阅、重置密码等；$8.25/月（年付 $99）或 $13/月（季付 $39）；3 天试用 $2.95；**无永久免费层**；团队 $199/年 / 3 人 |
| **Land-book** | 落地页库 | 老牌 landing page 参考库 | 按行业 / 风格 / 颜色 / 区块筛选，免费 + 可选 Pro；还有模板、字体、AI 生成器、字体搭配、集合（官网导航） |
| **Lapa Ninja** | 落地页库 | 大量 landing page 画廊 | 官网自述 6,000+ landing page 示例；免费书、按 section / 颜色 / 折扣筛；免费 + 可选 Pro（第三方口径） |
| **Siteinspire** | 精选网站库 | 策展式 Web 设计灵感 | 按风格/主题/类型筛；本环境直抓被合规拦截，**未验证** |
| **Awwwards** | 评奖/创意站 | 网页设计评奖 + 目录 + 集合 + 市场 | 作品按行业/类型（Web Design / E-commerce / Landing Page / Dashboard…）筛；评审四维：**Design 40% / Usability 30% / Creativity 20% / Content 10%**（公开评审规则） |
| **Pinterest** | 大众视觉发现 | 关键词（web design、saas dashboard）搜图 | 免费（需账号）；图量巨大但**缺少 Web 设计专用筛选项**（第三方口径） |
| **shadcn/ui** | React 组件源码库 | 复制粘贴即拥有的组件 + Blocks | 开源、免费；基于 Radix + Tailwind；50+ 组件；Blocks 含 dashboard-01（侧边栏+图表+数据表）、sidebar-03、login-01/03/04；"不是组件库，是你构建自己组件库的方式" |
| **Radix UI** | 无样式原语 + 主题 | Primitives（可访问行为）+ Themes（预置样式） | 开源；Primitives 管键盘/焦点/ARIA，不管样式；Themes 通过 `<Theme accentColor grayColor radius scaling>` 配置，带 Playground/ThemePanel |
| **Polaris（Shopify）** | 电商后台设计系统 | Shopify App 的设计规范与组件 | 官方 App Design Guidelines：用 App Bridge + Polaris 嵌进 Shopify Admin；要求移动优先、可访问性、与 Admin 一致的间距/层级；满足设计要求可获 Built for Shopify 推荐 |
| **Carbon（IBM）** | 企业级设计系统 | IBM 开源设计系统 | 以 IBM Design Language 为基础；代码 + Figma kit + 指南 + 社区；React / Web Components / Angular / Vue / Svelte；设计模式从真实产品"收割"回流系统 |
| **Material Web / M3** | 设计系统（Web 适配） | M3 的 Web 适配 | 详见 `material3.md`；本手册只写"何时选它"的边界 |
| **Baymard** | 电商 UX 研究 | 结账/购物车/搜索/商品页的实证研究 | 2026 结账基准：桌面 116 条 / 移动 114 条 UX Standards；4,000+ 研究小时、200+ 场测试、16 个站点、1,350+ 问题；44,000+ 评分、35,500+ 案例；70.22% 弃购率、59% 平庸、+35.26% 转化空间 |
| NN/g | 可用性权威 | 启发式评估/研究方法 | 详见 `nng.md`；本手册只做边界引用 |

---

## 2. 四个层，各学到什么

### 2.1 流程层：Page Flows & Mobbin Web ——「看动作，不看截图」

**学到什么**
- 一张静态截图骗人：流程里真正决定成败的是**转场、等待、失败回退、二次确认、空中间态**。所以流程库是**视频/录屏 + 逐步标注**，不是图。
- 关键流程清单（Web 侧优先看）：注册/登录、Onboarding、价格页→结账、结账全流程（含游客 vs 注册）、订阅取消/挽留、密码重置、邀请/协作、空账号首启、升级/降级、订单售后。
- Page Flows 强在**标注 + 平台覆盖（含 Android/Email）+ 便宜**；Mobbin 强在**量大 + 可搜索 + 流程树 + MCP/API**。两者互补，不互斥。
- 版权与时效：录屏都是别家产品，截屏参考绝不直接搬运；第三方录屏可能滞后于对方最新版本。

**优点 / 缺点**
| | Page Flows | Mobbin |
|---|---|---|
| 强 | 逐步 UX 标注；iOS/Android/Web/Email 全覆盖；$99/年；可按需求加录 | 153,400+ 流程、600k+ 屏；可搜索+流程树+版本历史；MCP/API 可给 AI 用；有免费层 |
| 弱 | 无永久免费层（3 天 $2.95）；动态订阅；没有 MCP（第三方评测） | 更贵/需订阅才能用全量；Android/Email 覆盖弱于 Page Flows（Mobbin 官方 blog 口径） |

**怎么用**：定新流程时，先看同类型 3 条录屏 → 写自己的「流程节点表」（每节点：屏 + 主操作 + 失败分支 + 空态）→ 用 UI Garage 手册给每个 pattern 过完成度。

### 2.2 页面层：Land-book / Lapa Ninja / Siteinspire / Awwwards / Pinterest

**先分工，别混着刷**
| 站点 | 解决的问题 | 气质 | 什么时候打开 |
|---|---|---|---|
| **Land-book** | 某个行业/区块的落地页怎么排 | 策划感、结构清晰 | 做官网首屏、定价、客户证言、区块级参考 |
| **Lapa Ninja** | 大量 landing 的版式与节奏 | 实用、偏 SaaS/工具 | 快速扫「问题→场景→证据→行动」的叙事顺序 |
| **Siteinspire** | 克制、干净、排版驱动的站点 | 安静、留白、编辑感 | 做产品官网/个人站想"高级但不吵" |
| **Awwwards** | 高概念视觉与动效 | 强冲击、炫技 | 做品牌 campaign/发布页找视觉想法（**要打折看可用性**） |
| **Pinterest** | 配色/质感/氛围发散 | 杂、无结构 | 只用来找情绪板，不作为结构参考 |

**学到什么**
- Landing 页是"**说服序列**"不是"拼图游戏"：Hero（承诺）→ 社会证明（logo/数字/评价）→ 问题/现状 → 能力（3–4 个，每个带结果）→ 怎么工作（3 步）→ 证据（案例/数据）→ 定价/方案 → 说服性 FAQ → 最终 CTA → Footer。
- **首屏 5 秒测试**：用户只看首屏就知道「是什么 / 给谁 / 为什么信 / 下一步点哪」。做不到就重写 hero。
- **一屏一个焦点**：Awwwards 作品常见"每屏都抢戏"——用作品牌站可以，用作产品官网/工具站会杀掉转化。
- **克制是更难的炫技**：Siteinspire 式审美=大留白 + 一种强字体对比 + 少色 + 真实产品图，不靠渐变和动效堆。
- **看结构不看皮**：把参考站拆成 block（hero/pricing/testimonial…），只借"信息顺序与说服逻辑"，皮肤走 Dribbble 手册。

**优点 / 缺点**
- Land-book：老牌、筛得细（行业/风格/颜色）、免费可用；弱点：高端内容/模板有 Pro 墙，风格偏"安全"、缺先锋想法。
- Lapa Ninja：量大（6,000+）、免费、section/颜色/折扣筛好用；弱点：偏营销页、深度有限，容易刷出同质化"SaaS 模板脸"。
- Siteinspire：策展质量高、耐看、适合产品站；弱点：更新慢、量小（**本次未能实抓核对**）、不适合找新奇交互。
- Awwwards：创意上限最高、有权威评审背书；弱点：**炫技≠能用**（评审里 usability 也只占 30%），重动效伤性能与转化；易让团队照搬不适合自己的"作品集味"。
- Pinterest：量大、免费、找配色快；弱点：无 Web 设计专用筛选、版权/质量不可控、没有结构信息，**只能当情绪板**。

### 2.3 设计系统层：shadcn/ui / Radix UI / Polaris / Carbon / Material Web

**学到什么**
- **设计系统 = 决策系统，不是素材库**：tokens（色/字/间距/圆角/层级）→ 原语（行为）→ 组件（外观）→ 模式（组合）→ 内容指南。碳基（IBM Carbon）把这套做到了"合规"级别：组件 + Figma kit + 代码 + 指南 + 社区。
- **shadcn/ui 的模式是"给源码不给依赖"**：组件代码复制进你的仓库、你自己改；底层用 Radix 保证可访问性（键盘/焦点/ARIA），样式用 Tailwind。所以它**不是组件库，是你建自己组件库的方式**。Blocks（dashboard-01 / sidebar-03 / login-01…）是"现代 SaaS 默认长相"的参考答案——直接上会撞脸，必须换 token 与品牌。
- **Radix 的分层**：Primitives = 无样式但行为完整（a11y 是它的卖点）；Themes = 预置样式，通过 `accentColor / grayColor / radius / scaling` 配置。要"高度定制"选 Primitives，要"开箱即用"选 Themes。
- **Polaris 的纪律**：嵌进 Shopify Admin 的 App 必须"像 Shopify 的一部分"——用 App Bridge + Polaris；设计要**先移动端**、保持 Admin 的间距/层级、过可访问性；做好可换 Built for Shopify 推荐位。==在别人的宿主里，一致性 > 个性==。
- **Carbon 的取向**：企业 B 端、数据密集、多团队多产品——稳、可预测、模块化、可访问；有 React/Web Components/Angular/Vue/Svelte 多实现，模式从真实产品回流。适合"企业后台/数据平台"，不适合做营销落地页。
- **Material Web / M3**：跨端一致性最强；已有 M3 App 时 Web 端延续 M3 最省事，但会带明显 Google 味，品牌感弱。

**选型矩阵（别混 import）**
| 场景 | 首选 | 组合 | 明确不要 |
|---|---|---|---|
| 产品官网 / 个人站 / 落地页 | 不用重系统：Tailwind 或手写 + 自己的视觉方向 | Dribbble 的「1 色 1 字族 1 主视觉」+ Siteinspire 的克制 | 别套 Carbon/Polaris，会像后台 |
| SaaS Web App / 后台 Dashboard（React） | **shadcn/ui**（Blocks 起步改 token） | Radix Primitives 补特殊交互；Table/Chart 自己定 | 别直接发布默认 Blocks（撞脸） |
| Shopify App / 电商商家后台 | **Polaris + App Bridge** | 遵循 Shopify App Design Guidelines；移动优先 | 别用 shadcn 重造后台 Chrome |
| 企业 B 端 / 数据密集 / 多团队 | **Carbon** | IBM 风格 tokens + Carbon React/Web Components | 别用在营销页 |
| 已有 M3 App 的跨端产品 | **Material Web（M3）** | 沿用 M3 tokens；详见 `material3.md` | 别和 Carbon/shadcn 混着用 |

**纪律**：一个项目只选 **1 套主系统 + 1 层自己的品牌 token**；禁止两套组件库混 import；禁止把 shadcn 默认灰/默认间距当"设计完成"。

### 2.4 证据层：Baymard（电商与表单）+ NN/g（通用可用性）

**Baymard 2026 结账基准（实抓事实）**
- 70.22% 购物车被弃（50 项研究均值）；59% 头部桌面+移动站点结账 UX「平庸或更差」；**0 家满分**；仅 2% 桌面 / 1% 移动"good"；15% 桌面"poor/very poor"。
- 平均大型电商靠结账设计改进可获 **+35.26%** 转化率提升。
- 四项常见硬伤（2026 基准）：
  1. **56%** 的站点没有把"创建账号"延迟到确认页之后（结账中/前要求注册会导致犹豫与流失）。
  2. **48%** 的站点只显示"配送速度"不显示"送达日期"（用户得自己算）。
  3. **50%** 的站点不标必填/选填；测试中 **32%** 的参与者漏填了必填项（因为只标了选填）。
  4. **95%** 的站点购物车改数量不用"按钮"或"按钮+输入框"（有人在测试中下错数量）。
- 其他数字：17% 最近因"结账太长/太复杂"而放弃；68% 不愿在结账给手机号；结账 116 条（桌面）/ 114 条（移动）UX Standards，分购物车、账号、地址、配送、支付、订单确认、表单设计、错误校验、默认值/自动填充等 17 个主题。

**学到的结账/表单硬规则**
1. **游客结账优先**，账号创建延迟到订单确认页之后（或明确可选）；不要在结账前弹注册。
2. **显示送达日期**，不是"标准配送 3–5 天"；配送方式写清截止时间。
3. **每个字段都标必填/选填**，别只标选填；label 常驻，不靠 placeholder。
4. **数量用 − / + 按钮**（可配输入框），并即时更新小计。
5. 表单**单列**、不要多列；自动检测/自动填充（邮箱、地址、卡号掩码与分段）；信用卡字段顺序符合预期。
6. 错误：定位到字段 + 保留已填数据 + 说怎么改；不要清空表单。
7. 按钮：结账流程里始终一个清晰主按钮（如 "Continue to shipping"），旁边有返回上一步。
8. 订单确认页 + 确认邮件：给全（订单号、明细、地址、送达日期、售后/客服入口）。
9. 不要在结账页塞跨卖/第三方内容/营销弹窗；干扰 = 流失。
10. 移动优先：触控目标 ≥44px；键盘类型匹配字段（邮箱键盘/数字键盘）。

**Baymard 优点 / 缺点**：优点是**证据级**（4,000+ 小时测试、44,000+ 评分），能直接终结"我觉得"的争论、给出可落地 Standards；缺点是**贵**（大量内容在付费订阅后）、覆盖偏欧美与大型电商、偏结账/电商（后台设计、品牌站要看别的）。

---

## 3. Web 审美总纲（12 条，可直接背）

1. **先版面，后风格**：12 列栅格 + max-width 容器（正文 1120–1280px 常见，长文 680–760px）+ 8pt 间距节奏；对齐比装饰更能显高级。
2. **首屏只做三件事**：说清"是什么/给谁" + 给可信理由 + 一个 CTA。5 秒测试不过就重写。
3. **一屏一个焦点**：每屏一个主 message + 一个主按钮；次级按钮描边或文字。
4. **说服序列 > 堆功能**：Landing 按「承诺 → 证明 → 问题 → 能力 → 怎么工作 → 证据 → 价格 → FAQ → 最终 CTA」排。
5. **数字克制**：一页 1 种主色 + 1 种强调色 + 中性色系；不靠渐变救版面；色只用来引导行动/区分状态。
6. **字体是 Web 的骨骼**：1 个标题字族 + 1 个正文字族（或同族两字重）；正文 16–18px、行高 1.5–1.7、行长 60–75 字符；标题靠字号/字重/留白，不靠描边发光。
7. **留白是预算**：区块间距 ≥64px（移动 40–48px），不要用线框把一切框起来。
8. **动效服务理解**：滚动叙事只用于营销页；后台/工具页只留 150–250ms 的状态反馈；必须尊重 `prefers-reduced-motion`。
9. **设计系统化**：先定 tokens（色/字/间距/圆角/层级/阴影）再用组件；一个项目一套主系统。
10. **可访问性 = 底线**：文本对比度 ≥4.5:1；焦点环可见；键盘可达；图片有 alt；表单一 label 一控件。
11. **响应式是重排不是缩小**：360 / 768 / 1024 / 1280 四档；导航在窄屏折叠；表格可横向滚动或换卡片；触控目标 ≥44px。
12. **只借结构，不抄皮**：Land-book 借顺序、Siteinspire 借克制、Awwwards 借张力、Dribbble 借视觉方向、shadcn 借默认结构——最后都必须换成自己的 token 与内容。

**默认拒绝清单（Web 版）**：居中大渐变+玻璃拟态堆满首屏 ／ 首屏 3 个等权按钮 ／ 一页 5 种以上颜色 ／ 正文 14px 以下或行长超过 90 字符 ／ 模板味 SaaS 紫蓝渐变 ／ 全屏 loader ／ 无限滚动却不回顶 ／ 弹窗第一时间要邮箱订阅 ／ 结账前强制注册 ／ 只有配送速度没有送达日期。

---

## 4. Landing 页解剖（区块级查表）

| # | 区块 | 目的 | 必含 | 常见错 |
|---|---|---|---|---|
| 1 | Nav | 让人不迷路 | Logo + 3–5 项 + 一个主 CTA；粘性可选 | 10 个菜单项；CTA 藏起来 |
| 2 | Hero | 5 秒说清是什么 | 一句承诺（结果导向）+ 副标题（给谁/怎么做）+ 主 CTA + 可信视觉（真实产品图/短演示） | 只有口号没信息；抽象 3D 插画；两个等权 CTA |
| 3 | Social proof（首屏下） | 建立信任 | 客户 logo 墙 / 用户数 / 评分 / 媒体引用 | 用不存在的 logo；数字没来源 |
| 4 | Problem | 让用户对号入座 | 2–3 个具体场景痛点 | 写"痛点"但用户无感；太长 |
| 5 | Features / 能力 | 说清能做什么 | 3–4 个，每个=小标题+一句结果+真实截图 | 9 宫格功能墙；只列形容词 |
| 6 | How it works | 降低理解成本 | 3 步，每步一句动词 | 段落化写流程；超过 5 步 |
| 7 | Testimonials / Case | 给证据 | 真人+真名+真公司+具体结果；可配数据 | 泛泛好评；无头像无来源 |
| 8 | Pricing / 方案 | 降低决策成本 | 2–3 档+推荐高亮+权益 3–5 条+可关闭/可联系 | 默认勾年付；隐藏价格；权益写成清单墙 |
| 9 | FAQ | 打消顾虑 | 5–8 个真问题（退款、隐私、迁移、限制） | 全是营销话术问题 |
| 10 | Final CTA | 收尾 | 一个动词 CTA + 一句消除风险的话 | 放 3 个按钮 |
| 11 | Footer | 合规与导航 | 条款/隐私/联系/备案（国内站点必须） | 只放版权；缺备案/合规信息 |

---

## 5. Web 查询工作流（做任何 Web 页面）

1. **定页面类型**：营销落地页 / 产品官网 / Web App 工作台 / 后台管理 / 电商 / 文档内容 → 决定布局比例与导航模式（§3）。
2. **找 3 个流程参考**：Page Flows / Mobbin Web 看同类型流程录屏 → 写流程节点表（屏 / 主操作 / 失败分支 / 空态）。
3. **拆区块**：Land-book / Lapa Ninja / Siteinspire 找同行业区块 → 拆成 block 清单，只借顺序，不借皮。
4. **选系统**：按 §2.3 选型矩阵定 1 套（shadcn / Polaris / Carbon / M3 / 纯手写）。
5. **定 tokens**：颜色（主/强调/中性/状态）、字阶、间距、圆角、层级 → 写进 CSS 变量或 Tailwind theme。
6. **逐 pattern 查细节**：空/加载/错误/表单校验/OTP/确认弹窗 → 翻 UI Garage 手册 A1–E5。
7. **电商/结账**：过 §2.4 的 10 条 + §6 的结账自检。
8. **视觉方向**：Dribbble 手册定「1 色 1 字族 1 主视觉」，不照搬 Awwwards 的重动效。
9. **过自检**：§6 的 Web 自检 18 条，再上线。

---

## 6. Web 交付前自检（18 条）

1. [ ] 首屏 5 秒能答：是什么 / 给谁 / 为什么信 / 点哪？
2. [ ] 全页主 CTA 同一个动词、同一个目标动作，不出现 3 个等权按钮？
3. [ ] 12 列栅格 + 统一 max-width + 8pt 间距节奏？
4. [ ] 一页 ≤1 主色 + 1 强调色 + 中性/状态色？
5. [ ] 字体 ≤2 字族，正文字号 ≥16px、行高 ≥1.5、行长 60–75 字符？
6. [ ] 区块间距 ≥64px（移动 ≥40px），没有多余边框框一切？
7. [ ] 图片/插画是真实产品或高质量图，不是无意义 3D 装饰？
8. [ ] 有可信证据（数据、logo、案例、评价）且真实可核？
9. [ ] 导航 ≤5 项 + 一个主 CTA；窄屏折叠正确？
10. [ ] 所有交互可键盘到达，焦点环可见，对比度 ≥4.5:1？
11. [ ] 已有空/加载/错误/成功四态，且错误可重试、保留输入？
12. [ ] 表单单列、label 常驻、必填/选填都标、错误说怎么改？
13. [ ] 动效 ≤250ms 或营销页滚动叙事；尊重 `prefers-reduced-motion`？
14. [ ] 360 / 768 / 1024 / 1280 四档不破版；触控目标 ≥44px？
15. [ ] 设计系统：1 套主系统，tokens 统一，无两套组件混 import？
16. [ ] 移动端首屏与 CTA 不被折叠线/弹窗遮住？
17. [ ] 页脚齐全：条款、隐私、联系、（国内站点）备案信息？
18. [ ] 没有模板脸/撞脸：至少 1 处品牌记忆点（主视觉/字体/色彩）？

**电商/结账追加 10 条**：游客结账优先｜账号创建延后到确认页｜显示送达日期｜每字段标必填选填｜数量用 −/+ 按钮｜单列表单｜自动检测/自动填充｜错误定位且不清空｜确认页+邮件给全｜结账页无跨卖无营销弹窗。

---

## 7. 应用示例：gatsbyzz.site（面向流量获客的商业化产品矩阵）

> 这是「Web 端设计」而不是「App 设计」的主战场。当前站点已有 AI 面试靶场、简历杀毒、AI 全栈教程、logo 工具等——都属于**工具站 / 产品官网**，不是品牌 campaign。

1. **首页（Landing）**：按 §4 排——Hero 一句说清"AI 面试靶场 + 简历工具 + 教程，帮转行/跳槽拿到 offer" + 一个主 CTA（进靶场）+ 真实界面截图；下方：可信证据（用户数/题目数/上线时间）→ 问题 → 3 个工具卡（能力=结果）→ 3 步怎么用 → 用户评价/案例 → 一个价格或入口 → FAQ（备案/隐私/数据）→ 最终 CTA → 含备案与条款的 Footer。
2. **工具工作台**（靶场、简历杀毒）：选 **shadcn/ui + Radix**，但**必须换 token**（品牌主色、圆角、字体），否则和全网 SaaS 撞脸。
3. **教程/内容页**：单列 680–760px 正文、1 个标题字族+1 个正文字族、TOC 侧栏、代码块可复制；把 Dribbble 手册的"克制"用在阅读页而不是炫技。
4. **视觉方向**：走 **Siteinspire 的克制**，不走 Awwwards 重动效——工具站首先赢在"看起来可信、能用、加载快"。
5. **合规**：页脚放 ICP 备案信息（已通过 ICP 审核）、隐私政策、联系方式；不夸大宣传、不写"保证 offer"这类违规承诺（未验证平台规则时的保守做法）。
6. **不改现有站点前先确认**：当前 gatsbyzz.site 是单文件站点（见经验条 `mianshi-bazhang-resume-studio-integration.md`），新页面/改版要沿现有 build_studio.py 的注入方式落，不要另起一套构建。

---

## 8. 不搞混：四本手册 + 两个权威的边界表

| 手册 / 权威 | 管什么 | 回答的问题 | 什么时候读 |
|---|---|---|---|
| **本手册**（Web 端） | Web 流程 / Landing / 设计系统 / 电商可用性 | "这个 Web 页面/站点怎么搭、用什么系统、怎么转" | 做任何 Web 页面、官网、后台、电商 |
| `app-design-reference.md`（Mobbin App） | App 屏型与流程 A–O | "App 的屏怎么排、要几屏" | 做 App |
| `ui-pattern-garage-reference.md` | 组件/状态模式卡 A1–E5 | "空/错/加载/弹窗/OTP 怎么做好" | 任何端逐 pattern 查细节 |
| `dribbble-visual-reference.md` | 视觉方向：1 色 1 字族 1 主视觉 | "气质/第一眼吸引力怎么定" | 最后上视觉 |
| `behance-case-study-reference.md` | 项目叙事 / 作品集 | "怎么把项目讲成案例" | 作品集、求职 |
| `material3.md` / `nng.md` | M3 设计系统 / NN/g 可用性权威 | "官方规范/可用性原理是什么" | 选 M3、做可用性评估时 |

- 固定顺序不变：**Mobbin/流程库定骨架 → 本手册（Web 层）或 UI Garage（pattern 层）→ Dribbble 上视觉 → Behance 包装**。
- 视觉基线仍只认 Mobbin 手册 §6（暖白/墨黑/朱橙/圆角 20–26）；本手册**不新增第二套色板**（§3 的配色原则只是约束，不是替代色板）。
- 本手册里的「shadcn / Polaris / Carbon / M3」是**系统选型**，不是「视觉参考」；选了系统后视觉方向仍归 Dribbble 手册。
- Page Flows 的录屏、Land-book 的站图、Awwwards 的作品**都有版权**：只能用来学结构与决策，不能直接搬运素材/截图/代码。

---

## 9. 来源与边界

**实抓（2026-12-29）**：`https://pageflows.com/`（流程库、覆盖、价格 $8.25/$13、$2.95 三天试用）；`https://land-book.com/`（导航：灵感/模板/字体/AI 生成器/字体搭配/集合）；`https://lapa.ninja/`（6000+ landing 示例）；`https://www.awwwards.com/`（目录/集合/市场/行业筛）；`https://ui.shadcn.com/docs` 与 `https://ui.shadcn.com/blocks`（"不是组件库"、Dashboard 区块、dashboard-01/sidebar-03/login-01/03/04）；`https://www.radix-ui.com/primitives/docs/overview/introduction` 与 `https://www.radix-ui.com/themes/docs/overview/getting-started`（无样式原语、Theme 配置）；`https://shopify.dev/docs/apps/design`（App Design Guidelines、App Bridge、Polaris、移动优先、Built for Shopify）；`https://carbondesignsystem.com/all-about-carbon/what-is-carbon/`（IBM 开源、IBM Design Language、多框架实现、模式回流）；`https://baymard.com/` 与 `https://baymard.com/research/checkout-usability`（全部结账数字与 4 项硬伤）。

**第三方/未验证**：Siteinspire 站点抓取被合规拦截（「未验证」，其定位按公开常识与搜索结果整理）；Pinterest 需登录且未实抓（第三方口径：图量大、无 Web 专用筛选项）；Land-book / Lapa Ninja 的 Pro 与部分功能描述来自第三方对比页（Otter、portalZine 等）；Page Flows 精确收录条数第三方口径不一（2,000+ / 4,000+），官网未在首屏给出确切数；Mobbin Web 的 153,400 流程 / 600k 屏为 Mobbin 官方 blog 口径；Awwwards 评审四维为公开评审规则常识（Design 40 / Usability 30 / Creativity 20 / Content 10），未逐字核对官方细则页。

**边界声明**：本手册是「Web 端设计参考 + 选型 + 自检」的内化整理；不包含任何站点的截图或受版权保护的内容；§2.4 的数字均为 Baymard 官网公开口径，未对其付费报告做二次断言。