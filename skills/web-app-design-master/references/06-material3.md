# Material Design 3（M3 / M3 Expressive）设计系统参考手册

> 2026-12-28 整理。学习对象：`https://m3.material.io/`（Angular SPA，需浏览器渲染；本机直连间歇性 503，用 Chromium 无头渲染 + 重试抓取，共抓取 150 个关键页：Foundations / Styles 全量 + 主要组件 overview & guidelines，全量清单见 §16）。
> **边界一句话**：**M3 管「长什么样、怎么长这样、组件怎么配」——它是视觉语言与组件系统；它不负责证明流程对不对、用户会不会错。** 可用性与研究看同目录的 `nng-usability-research-reference.md`（下称「NN/g 手册」）。
> M3 官网的 Usability 页自己引用 NN/g 的可用性五要素——**M3 在用 NN/g 的结论，不是 NN/g 的替代品**。

---

## 0. 我是谁、不是什么（防搞混）

| | M3（本手册） | NN/g（另一本） |
|---|---|---|
| 身份 | Google 的开源设计系统：设计规范 + 组件库 + 令牌 + 实现（Compose / Flutter / Web） | 可用性研究与 UX 方法论机构 |
| 输出物 | 颜色角色、色调调色板、字阶、圆角刻度、形状库、弹簧动效、状态层、布局脚手架、40+ 组件规范 | 启发式、研究法、量化阈值、检查表 |
| 回答「怎么好看、怎么一致、怎么表达」 | ✅ | ❌（只给「别让多余信息竞争注意力」） |
| 回答「这个流程对不对、用户为什么失败」 | ❌（只给了 Usability 原则页做提醒） | ✅ |
| 来源 | Google Material 团队，基于 Material 1（2014）→ M2（2018）→ M3（2021）→ **M3 Expressive（2025-05）** 与 2026 年持续更新 | Nielsen 等，1994→2026 持续发文 |
| 在 App 流程里 | 流程定了之后，把所有屏幕「装进」一个可换肤、可自适应、可复用的系统 | 流程之前定义问题、之后验收 |

**三条最容易搞混的线**：
1. M3 的「对比度 3:1 / 7:1」是**颜色角色配对规则**；NN/g 的「低对比不可读」是**可用性判断**。角色配对了 ≠ 内容不竞争注意力。
2. M3 的「无障碍」是内建在组件与对比度里（accessibility by default）；NN/g 的「可用性」是任务层面的效率/错误/学习/记忆/满意度。**无障碍 ≠ 可用**。
3. NN/g 第 8 条「Aesthetic and Minimalist」不是「极简风」；M3 Expressive 反而鼓励大胆形状、弹簧与形状变形。**一个管信息优先级，一个管表达手段，不矛盾。**

---

## 1. 学到什么（一句话版）

M3 是一套**用「角色 + 令牌」而不是「手挑色值和像素」来驱动界面**的语言，2025 年 5 月的 M3 Expressive 让它从「规范」升级成「有情绪与表达力的系统」。核心心法 7 条：

1. **颜色用角色，不用色值**：26 个标准颜色角色（primary / secondary / tertiary / error / surface / outline 六组）+ 「on-」「container」「-variant」命名法，算法保证亮暗主题与对比度。
2. **一个源色生成整套配色**：源色（壁纸 / 应用内图片 / 手选）→ 5 个关键色（primary、secondary、tertiary、neutral、neutral variant）→  tonal palettes（0–100）→ 映射到角色 → 亮/暗两套主题与三档对比度（Standard / Medium 3:1 / High 7:1）。
3. **字阶是「5 个角色 × 3 个尺寸」的 15 式，Expressive 再加 15 式强调体**：Display / Headline / Title / Body / Label；大字号可用表现型字体（brand typeface），小字号必须可读（plain typeface，默认 Roboto）。
4. **圆角有刻度，形状有语义外的表达**：10 级圆角刻度（0 → full）、35 个形状库、**形状变形（shape morph）**用于按压/选中/展开。
5. **动效是物理弹簧**：stiffness + damping + initial velocity；两套预设方案 **expressive**（有回弹，用于主角时刻）与 **standard**（几乎不回弹，用于工具型产品）；旧的 easing/duration 仍在过渡动画里用，但组件动效迁到弹簧。
6. **状态靠叠「状态层」**：hover 8%、focus 10%、press 10%、drag 16%、disabled 38% 的内容色不透明度，一次只叠一层；state layer 40dp、交互目标 48dp。
7. **布局是「bar + rail + pane」的脚手架 + 5 档断点**：Compact <600dp / Medium 600–839 / Expanded 840–1199 / Large 1200–1599 / Extra-large 1600+；三种经典布局（Feed / List-detail / Supporting pane）+ 导航随断点换：手机底部导航栏 → 中大屏导航栏轨道（rail）→ 展开式 rail 取代抽屉。

---

## 2. 系统地图（M3 官网的四个分区）

| 分区 | 内容 | 本手册对应 |
|---|---|---|
| **Foundations** | 设计令牌、可用性、无障碍与包容性、交互（状态/手势/输入/选择）、内容设计/UX 写作、布局、响应式/自适应 | §3、§10 |
| **Styles** | Color、Typography、Shape、Elevation、Motion、Icons、Spacing | §4–§9 |
| **Components** | 40+ 组件（按钮、FAB、卡片、列表、对话框、导航、输入、搜索…）的 overview / specs / guidelines / accessibility | §11 |
| **Layout** | 断点、栅格与间距、经典布局、脚手架、桌面/手表/XR | §10 |

**设计令牌三层（design tokens）**：`md.ref.*` 参考令牌（静态值/调色板，如 `md.ref.palette.secondary90`）→ `md.sys.*` 系统令牌（语义用途，主题换肤发生在这层，如 color role、type scale token）→ `md.comp.*` 组件令牌（具体组件属性，如 `md.comp.fab.primary.container.color`，官网标注「in development」）。**原则：值可换，名不变。**

---

## 3. 可用性（M3 自己的 Usability 页）

- M3 直接引用 **NN/g 的可用性五要素**：Efficiency（效率）、Errors（错误可防可改）、Learnability（可学）、Memorability（可记）、Satisfaction（满意）。可用性 vs 无障碍：后者针对残障用户的可感知/可操作/可理解/健壮（POUR 思路），前者面向所有人。
- M3 的「可用性设计战术」：**Color & contrast**（主/次色对比建层级）、**Containment & grouping**（用容器分组）、**Motion**（少用，用于强调关键时刻）、**Shape & shape morph**（35 种形状；形状与变形用于强调、引导注意、区分容器/按钮、传递状态、定情绪）、**Size**（最重要 CTA 最大）、**Typography**（用字号/字重区分层级）。
- 设计方法：按**主/次/三级目标（primary / secondary / tertiary goals）**分配强调；一页一个主任务；**不要同时用太多表达战术**；持续测试迭代。
- M3 的无障碍原则（Foundations › Accessibility）：**Honor individuals**（允许个性化调整）、**Learn before, not after**（先研究再设计）、**Requirements as a starting point**（把 WCAG 最低要求当起点和机会：暗色模式、语音朗读、语音转文字都源于无障碍需求）。

> 这一页是 M3 与 NN/g 的**接口页**：M3 在这里承认 NN/g 的可用性框架，然后用视觉战术去实现。做评审时：可用性/流程问题引 NN/g 条目，视觉系统问题引 M3 规则，别互相顶替。

---

## 4. 颜色系统（Color）

### 4.1 核心概念

- **像数字油画**：每个界面元素分到一个「号码」（颜色角色），每个角色填一个颜色。
- **Static color**：手选（可来自 Material Theme Builder）；**Baseline** 是默认静态方案；**Dynamic color**：从用户壁纸（user-generated）或应用内图片/内容（content-based）取一个源色→ 算法生成整套无障碍配色；内容变，色变。
- **HCT**：Hue（色相）、Chroma（色度）、Tone（明度 0–100，0 黑 100 白）。同明度下不同色相能存在的色度有物理上限（所以调色板里色度会上下浮动）。对比度用 tone 差来保证。
- **5 个关键色**：Primary、Secondary、Tertiary、Neutral、Neutral variant；每个生成 10 级（0,10,…,100 以及 95,98,99）色调调色板。
- **26 个标准颜色角色（6 组）**：primary / secondary / tertiary / error / surface / outline，以及附加角色（surface container 系列、fixed accent、add-on 等）。
  - 命名法：**Container** = 按钮等前景填充色（不用于文字/图标本身）；**On** = 叠在父色上的文字/图标色（如 on primary 放在 primary 上）；**Variant** = 低强调版本。
  - 分工：**Primary** 最高强调（FAB、高亮按钮、激活态）；**Secondary** 次之（筛选 chip、选中态、次要按钮）；**Tertiary** 小面积特别强调（徽标、通知）；**Error** 错误；**Surface** 背景/大面积低强调；**Outline** 边界。
- **成对使用**：只能按规定的 pairing / layering 用（例如 primary 上放 on primary，primary container 上放 on primary container）；乱配会在动态对比度下变得不可读。
- **亮/暗两套主题共用一套角色**：同一组角色自动映射到亮暗两套 tone。
- **三档对比度**：Standard（默认，混合高低对比降认知负荷）、Medium（≥3:1，适合怕高对比眩光的人）、High（7:1，只给关键内容，不给容器）。对比度设置对亮暗同时生效；自定义组件也要用角色（如 primary container / on primary container）才能吃上这三档。
- 颜色算法：**Material Color Utilities（MCU）**，有 Java/TS/Flutter 等库（这是 M3 官方给的实现入口；本次抓取只见到 MCU 提法与 Material Theme Builder，具体库版本未验证）。

### 4.2 颜色落地规则（背下来）

1. 不要在组件里写死 hex，用角色/令牌。
2. 亮暗主题不是两套颜色，是同一组角色两张映射表。
3. 品牌色走 **source color** 或 **custom brand / extended color**（增加 key color → 生成 custom scheme）；「harmonize」把自定义色和主色做统一。
4. 颜色是**层级工具**：一屏只让 primary 出现 1–2 处；大面积用 surface/neutral。
5. 动态取色是加分项，不是必需；静态源色也能跑完整套角色。

---

## 5. 字体（Typography）

- **一套字阶，两套样式**：15 个 baseline + 15 个 emphasized（Expressive 新增，字重更高、字距/行高微调），共 **30 个 style token**（`md.sys.typescale.*` 与 `md.sys.typescale.emphasized.*`）。
- **5 个角色 × 3 个尺寸**：
  - **Display**（L/M/S）：最大字，短文案或大数字，适合大屏；可用表达型字体（手写/花体）
  - **Headline**：较小屏幕上的高强调短文案、重要区块标题
  - **Title**：中强调标题，用于分隔次要段落/区域（App bar 标题等）
  - **Body**：长正文，必须用可读字体，禁用装饰字体
  - **Label**：小号实用字，按钮（label large）、标签、说明
- **品牌字体 vs 普通字体**（brand typeface / plain typeface token）：大字号（Display、Headline）用有性格的字体，小字号（Body、Label）用可读字体；默认都是 Roboto，可替换（如 Roboto Flex）。
- **Emphasized 样式怎么用**：不是默认开启；在组件里把 baseline token 换成同级的 emphasized token——用于选中项、未读消息、主操作按钮、徽章、Extended FAB、选中的列表项/菜单项。
- **语言高度（language height）适配**：行高按语言高度类别 small / medium / large / extra-large 自动调整；默认按 medium，按检测语言切换；**忽略它会导致文字重叠/UI 断裂**。
- **数值**：官网写明基于 **Major Second（1.125）**、以 14 为基准字号；Web 用 `SP_SIZE/16 = rem`。（各 style 的精确 sp 表在本次无头抓取里未渲染出表格数值——**未验证**，以 Figma Design Kit / Material Theme Builder 为准。常用基线值参考：Display L 57/64、M 45/52、S 36/44；Headline L 32/40、M 28/36、S 24/32；Title L 22/28、M 16/24、S 14/20；Body L 16/24、M 14/20、S 12/16；Label L 14/20、M 12/16、S 11/16。）
- 书写规则（字体与内容设计页）：句子式大小写（sentence case）；按钮文字 1–3 个词不换行不截断；UX 写作要简洁、用用户语言（与 NN/g 第 2 条一致）。

---

## 6. 形状（Shape）

- **10 级圆角刻度**（M3 与 M2 的区别：M2 按容器大小三级，M3 按「圆角程度」十级）：
  `None 0dp → Extra small 4 → Small 8 → Medium 12 → Large 16 → Large increased 20 → Extra large 28 → Extra large increased 32 → Extra extra large 48 → Full（全圆）`（Expressive 新增 20/32/48，Full 取代旧的 50% 写法）。
- **对称/非对称**：同一套刻度可只改某些角（菜单、split button 的「内角 inner corner」）。
- **35 个形状库**（Expressive 新增，Figma Design Kit + Compose Shape Library）：每个形状都能 morph 成另一个 → **shape morph** 用于按压、选中、展开时的形变。
- **形状原则**（Shape overview & principles）：与文字呼应；用形状变形连接功能与感受；敢于制造张力的形状；**形状是表达性的不是语义性的**（别指望用户从形状读出含义）；抽象形状少用；用于强调「美学时刻」；可以做 2.5D。
- **什么时候别用大圆角**：信息密集组件（卡片、列表）慎用大/全圆角，会裁内容。
- 组件映射：按钮默认 full 圆角（可 remap 到小/中圆角或 square 风格）；卡片 medium/large（默认 12dp 一带）；对话框 large；bottom sheet 顶部 28dp。

---

## 7. 动效（Motion）

- **M3 Expressive（2025-05）引入物理动效系统**：用**弹簧**取代旧的 easing+duration 作为组件动效语言。弹簧三个参数：**stiffness（刚度）、damping（阻尼）、initial velocity（初速度）**。好处：可中断、可重定目标、手势衔接自然、一个弹簧可复用于转场/按压/手势。
- **两套运动方案（motion scheme）**：
  - **Expressive**：能超过终点回弹，有弹性——默认、多数场景、主角时刻。
  - **Standard**：几乎不回弹，平稳收尾——工具型/实用型产品。
  - 可按需切换，也可自定义 scheme；一个产品大多用同一套，只对关键瞬间换。
- **弹簧令牌**：按「空间运动（spatial）」与「效果（effects）」分两组，各三档时长（default / fast / slow）；组件默认用 expressive fast spatial / expressive fast effects 等（具体数值在 specs 页，本次未逐条核对）。
- **旧 easing 体系**（仍在用、但不再维护、用于转场）：Emphasized / Emphasized decelerate `cubic-bezier(0.05, 0.7, 0.1, 1.0)` / Emphasized accelerate `cubic-bezier(0.3, 0, 0.8, 0.15)`；Standard `cubic-bezier(0.2, 0, 0, 1.0)` / decelerate `(0, 0, 0, 1)` / accelerate `(0.3, 0, 1, 1)`。Duration 有 short/medium/long/extra-long 四档（数值见 tokens 页）。
- **六种转场模式**（transitions；官方注明目前仍用 easing 体系，将来迁到弹簧）：
  1. **Container transform**：一个容器无缝展开成详情（卡片→详情、列表项→全屏、搜索框→全屏）——关系最强、最具表达力，应优先做。
  2. Forward and backward（前进/后退）
  3. Lateral（同级切换）
  4. Top level（顶层切换）
  5. Enter and exit（元素出现/消失）
  6. Skeleton loaders（骨架屏；对应 NN/g 的 skeleton-screens）
- 原则：**转场是动效的最高优先级**；动效要说明状态变化；少用、别炫技（与 NN/g「动效要有理由」一致）。

---

## 8. 高度（Elevation）

- **Elevation = 两层表面在 z 轴上的距离（dp）**；令牌化为**等级 0–5**（surface tint color 已弃用，用 level token）。
- M3 默认**无阴影**：用**色调表面色（tonal surface）**表达层级；只有需要与背景区分或鼓励交互时才加 shadow。
- 组件有默认高度；hover/focus 时**升高一级**。
- **别改默认 elevation；层级种类越少越好。**
- 常见映射：卡片 low（0–1）、导航条 0–1、对话框 3、FAB 3（pressed 4）、bottom sheet 1、菜单 2–3 一带（具体数值见 elevation/tokens 页与各组件 specs；本次抓到的 tokens 只看到 4=8dp、5=12dp 的片段，完整表**未逐一核对**）。

---

## 9. 间距、图标、交互状态

### 9.1 间距
- **8dp 基准**：`space100 = 8dp`，其余是它的倍数（4dp 半档）；只定义推荐值，可按需扩展；spacing token 用于 margin/padding/gap；按上下文（手机 vs 桌面、密度）自适应。

### 9.2 图标
- **Material Symbols** 可变图标字体：3 种风格 outlined / rounded / sharp；**4 个可调轴：weight（粗细）、fill（填充）、optical size（视觉大小）、grade（灰度/对比微调）**；Google Fonts 站可直接改色改大小复制；Figma 插件 + keyline 模板。
- 规则：图标必须是系统图标且有清晰含义（别自造含混图标——参 NN/g 的 ✨ 火花图标文章）；toggle 图标未选中用 outlined、选中用 filled；Web 上悬停给 tooltip。

### 9.3 交互状态与状态层
- 6 个状态：**Enabled、Disabled、Hover、Focus、Pressed、Dragged**。
- **State layer**：用内容色（on color）叠加的固定不透明度，一次只叠一层：**Hover 8% / Focus 10% / Press 10% / Drag 16% / Disabled 38%**。
- **State layer 40dp，交互目标 48dp**（与 NN/g 的 ≥1cm 目标一致）。
- Disabled：不满足对比要求、不可聚焦、不可拖拽、不继承 hover；FAB 没有 disabled 态（动作不可用时 FAB 就不该出现）。
- Disabled 只继承于动作/选择/输入类组件（按钮、卡片、复选、chip、列表项、单选、开关、输入框）；不继承于通信/容器/导航类（app bar、徽章、对话框、FAB、菜单、导航条/栏、sheet、tab、tooltip）。

---

## 10. 布局与自适应（Layout）

- **5 档断点**：Compact <600dp（竖屏手机）｜Medium 600–839（竖屏平板、展开的折叠屏）｜Expanded 840–1199（横屏手机、横屏平板、折叠屏横屏、桌面）｜Large 1200–1599（桌面）｜Extra-large ≥1600（超宽）。应按断点而不是具体设备设计（多窗口、折叠、旋屏都会变）。
- **布局脚手架三部分**：
  - **Bars**：App bar（顶部：描述页面 + 1–2 个关键动作）/ Navigation bar（底部，compact/medium）；
  - **Rails**：导航栏轨道（medium 以上，3–7 个目的地 + 可选 FAB；Expressive 有折叠/展开两态，展开式 rail 取代 drawer）；也可放 toolbar、FAB、聊天输入；
  - **Panes**：所有内容都在 pane 里，1–3 个 pane，随断点变化；多 pane 用颜色和紧间距表明关系（隐式/显式分组）。
- **栅格**：列数/列宽/间距随断点变化；先在网格上放 bar 和 rail（贴近屏幕边缘），再放 pane；M3 还给了 **ruler（标尺/对齐线）**：margin、bar/safety region、title、content 列。
- **三种经典布局（Canonical layout examples）**：
  1. **Feed**：卡片网格/瀑布，大量内容扫视（首页信息流）。
  2. **List-detail**：列表 + 详情两栏（邮件、设置、聊天列表）；大屏双栏、小屏拆两页。
  3. **Supporting pane**：主内容约 2/3 + 辅助面板（如文档 + 评论/属性）。
  - 进阶：**Layering（levitate）**：把 pane 叠在主内容上（购物车复核、回复评论、建日程），聚焦任务。
- **自适应原则**：断点切换时决定元素「揭示 / 分割 / 改尺寸 / 换位置 / 替换（reveal, divide, resize, reposition, swap）」。
- 其他设备：桌面（窗口自适应）、手表（M3 watches 规范，本次未细读，**未验证**具体条目）、XR（M3 XR 设计页已抓取但未细读）。

---

## 11. 组件速查表（做什么 → 用什么 → M3 Expressive 变了什么）

| 需求 | 组件 | 关键规则 / Expressive 变化 |
|---|---|---|
| 一般动作 | **Button** | 5 种颜色配置：elevated / filled / tonal / outlined / text（强调从低到高：text < outlined < tonal < filled；elevated 用于有背景图时）。**5 种尺寸 XS/S/M/L/XL**；圆/方两种形状；按压/选中可 shape morph；默认与 toggle 两种变体；label 1–3 词、sentence case、不换行。同一屏别堆按钮（次要动作用 icon button / overflow） |
| 只有图标的动作 | **Icon button** | 必须用有明确含义的系统图标；默认与 toggle；outlined ↔ filled 表示选中；放在按钮组里会联动形变 |
| 一组相关动作 | **Button group** | 新增标准 / 连接式两种；**连接式取代 segmented button**；支持单选/多选/必选；可混按钮与 icon button |
| 屏幕唯一主操作 | **FAB** | 三档：FAB / **Medium FAB（最推荐）** / Large FAB；旧的 small FAB 不再推荐；可动态色；无 disabled 态 |
| 主操作需要文字 | **Extended FAB** | 三档：small 56dp / medium 80dp / large 96dp；旧的 baseline extended FAB 与 surface FAB 不再推荐 |
| 主操作展开多个动作 | **FAB menu** | 从任意尺寸 FAB 展开 2–6 个动作；取代 speed dial / 堆叠小 FAB；三种颜色集 primary/secondary/tertiary |
| 选项筛选/输入 | **Chip** | Expressive：filter 与 input chip 更新形状/颜色；assist / suggestion chip 建议迁移到按钮；「people chips」等新变体（原文提到，未细读） |
| 内容容器 | **Card** | 三种：elevated / filled / outlined；默认低 elevation 无阴影；内容可含图片、标题、支持文字、按钮、列表 |
| 列表 | **List** | 条目短、格式一致、按逻辑排序；Expressive 新「segmented」样式 + 选中高亮 + flexible slots |
| 确认/单任务打断 | **Dialog** | basic 与 full-screen；只做一个任务；用于高风险确认（删除等）——**与 NN/g #3/#5 配套** |
| 底部次要内容 | **Bottom sheet** | 标准与 modal；**顶部圆角 28dp**、最大宽 640dp、拖拽把手 48dp 热区；只放次要内容 |
| 侧边面板 | **Side sheet** | 从侧边滑出的次要内容/动作，不打断主内容；standard 与 modal 两变体；modal 圆角 16dp；可含返回图标、可导航到面板内另一区域 |
| 手机主导航 | **Navigation bar** | compact/medium；**3–5 个**同等重要目的地，不随页面变；Expressive 新增 flexible nav bar（更矮、支持 medium 横向导航项）；基线版不再推荐 |
| 中大屏主导航 | **Navigation rail** | medium 以上；**3–7 个**目的地 + 可选 FAB；固定在原位；Expressive 新增折叠/展开两版，展开式取代 drawer |
| 旧抽屉 | **Navigation drawer** | **Expressive 后不再推荐**，用展开式 navigation rail 替代 |
| 顶栏 | **App bars** | 四种：Search app bar（指向搜索视图）、small、medium flexible、large flexible（后两者取代旧 medium/large）；描述当前页 + 1–2 个关键动作；滚动时加填充色分隔正文 |
| 分类切换 | **Tabs** | primary / secondary；可横向滚动；图标与文字垂直居中 |
| 输入框 | **Text fields** | filled / outlined；空、有值、错误三态一眼可见；标签与错误简洁可执行；Expressive：去掉 active indicator、改为全圆角、outlined 标签位置对齐 filled |
| 搜索 | **Search bar / Search view** | 主导航外的查询入口；输入时给建议；search app bar 是全局强调入口 |
| 轻提示 | **Snackbar** | 底部短更新；可自动消失或等用户操作；用于「已保存 + 撤销」——与 NN/g #3/#9 配套 |
| 临时动作集 | **Menu** | 垂直菜单（Expressive 新增，推荐）：新形状、标准/vibrant 两色系、选中态、子菜单动效；取代旧 dropdown menu 叫法 |
| 开关/复选/单选 | **Switch / Checkbox / Radio** | 语义别混：独立开关用 switch；多选用 checkbox；互斥单选（2–5 项）用 radio（大集合可用 segmented/connected button group 或菜单） |
| 徽标/提示 | **Badges / Tooltips / Divider** | Badge：small / large 两变体，内容 ≤4 字符（含 +），贴在图标右上角，颜色用默认映射（tertiary 一类）；Tooltip：plain（描述图标按钮/元素）与 rich（可含标题、链接、按钮）；Divider：只在空白分不开组时用，分组不分隔单项，可竖向 |
| 日期/时间 | **Date picker / Time picker** | 日期三变体：docked、modal、modal input；时间：dial、input、**scroll**（Expressive 新增），可 12/24 小时、横竖方向，只选时和分 |
| 轮播 | **Carousel** | 六种布局：multi-browse、uncontained、uncontained multi-aspect ratio、hero、center-aligned hero、full-screen；滚动时视差 + 尺寸变化 |
| 加载 | **Loading indicator** | Expressive 新组件（2025-05），**取代多数不定圆环进度**；用于 **<5 秒**的等待与下拉刷新；分 contained / uncontained，可缩放；只用形状与动效抓注意，不用于「不确定→确定」型进度（那种用 progress indicator）；整页加载用骨架屏 |

**平台可用性提醒（官网 Availability 表）**：Expressive 的组件样式在 **Jetpack Compose / Android Views 覆盖最全**，Flutter 部分，Web 上大多数 Expressive 组件标注 Unavailable——做 Web 项目时 M3 主要拿来做设计规则（色/字/形/间距/断点），组件实现需自己写或找社区库。

---

## 12. 优点（为什么它值钱）

1. **成体系且可执行**：从「一个源色」到「整套亮暗配色 + 对比度档」全自动，设计师不用手调 hex；令牌三层让 Figma 和代码同源。
2. **一致性最强的方案**：40+ 组件、状态、无障碍规则（48dp 热区、对比度、语义角色）内建，团队里谁画都一样。
3. **有表达力且克制**：Expressive 的弹簧、形状变形、大字号/大按钮给了情绪；同时官网反复说「少用、别同时叠太多战术」。
4. **自适应/多端完整**：5 档断点 + scaffold + 三种经典布局，手机/折叠/平板/桌面/手表/XR 都有规范。
5. **开源、多平台实现**：Figma Design Kit、Compose、Flutter、Android Views、Material Symbols 字体、Material Theme Builder、MCU 色彩库。
6. **有「活」的更新机制**：2025-05 Expressive 大版本、2026 年仍在更新组件（expressive list 2025-12、vertical menus 2025-11、text fields 2026-06、people chips 2026-08）。

---

## 13. 缺点（别把它当全能）

1. **「谷歌味」很重**：圆润、大色块、胶囊、回弹——做出来容易一眼「这像某个 Google 应用」；品牌差异化要靠源色、字体（brand typeface）和形状定制，但官网也警告不要乱改组件默认值。
2. **它是答案不是问题**：M3 不告诉你「这一屏该放什么、流程对不对、用户会不会错」——没有 NN/g 那层，M3 只会做出「规范但难用」的界面。
3. **移动端 Android 原生优先**：Expressive 组件在 Web、Flutter 覆盖不全；iOS 上照搬 Material 会被觉得「不是这个平台的 App」（违反 NN/g #4 的外部一致性 / Jakob's Law）。
4. **学习成本不低**：颜色角色 26 个 + 令牌三层 + 10 级圆角 + 弹簧参数 + 断点 + 40 个组件，新手容易记混；日常真正用到的其实只有十几条（见 §14）。
5. **规范页极长且工具依赖强**：很多细节在 specs 表格/交互 demo 里，纯文本抓取抓不全（本手册里标「未逐一核对」的地方即是）；真落地需要 Figma Kit / Compose 代码。
6. **审美上偏「安全」**：适合大众化工具、社交、效率产品；做先锋、艺术、奢华、极繁风格时需要大量偏离，M3 只能当骨架。
7. **动态取色依赖系统壁纸**：iOS/Web 上难以真正动态取色，只能在 Android 原生上吃到完整红利。
8. **版本迁移成本**：Expressive 一次废掉/替换了不少组件（segmented button、navigation drawer、baseline FAB、旧 app bar…），跟旧版教程会打架。

---

## 14. 如何应用到设计（做 App 时的 M3 工作流）

1. **定源色**：品牌主色 or 主视觉图取色（content-based source）。用 **Material Theme Builder**（Figma 插件或网页工具）一键生成 5 个 key color 的 tonal palettes 与 26 个角色，导出令牌。
2. **建三张表**：亮/暗主题的角色表、字阶（选 5–8 个 style 就够：Display S/M、Headline S、Title M、Body M/L、Label L/M）、圆角映射（按钮 full、卡片 16、对话框 28、输入框 full 或 small）。
3. **选运动方案**：多数产品用 expressive；工具/效率/金融用 standard；只在关键转场（打开卡片→详情）做 container transform。
4. **搭布局**：先按 Compact 做一版：App bar + 内容 pane + Navigation bar（3–5 项）；再按 Medium/Expanded 加 rail + 双 pane（list-detail），不要只做手机。
5. **选组件**：按 §11 的表选，别自创组件；按钮：一个主 filled、次要 tonal/outlined、其余 text/icon button。
6. **落状态**：可用/禁用/悬停/聚焦/按压/拖拽全上 state layer；加载用骨架屏或进度条；结果提示用 snackbar + 可撤销。
7. **查无障碍**：所有文字用配对的 on 色；触控目标 ≥48dp；对比档 Standard 起步，给 Medium/High 留出 token 桥接。
8. **别忘 NN/g 的验收**：M3 只管「视觉系统对」；上线前用 NN/g 的启发式评估 + 5 人测试过一遍。

---

## 15. 做 App 时从 M3 来的 12 条视觉审美准则

1. **色不靠挑，靠生成**：从 1 个源色生成整套；一屏 primary 只出现 1–2 次。
2. **主角色只给主角**：primary 给最重要的一个动作；secondary/tertiary 给次级与小强调。
3. **亮暗同源**：做亮色时就当暗色也存在，每块颜色都要有 on- 配对。
4. **字阶是角色不是字号**：先问「这是 Display/Headline/Title/Body/Label 哪个角色」，再选大小。
5. **大标题可以有性格，正文必须老实**：品牌字体只上大字，小字用可读字体。
6. **圆角有刻度，不要随手填**：0/4/8/12/16/20/28/32/48/full 十档里选；信息密集处别用大圆角。
7. **动效是弹簧不是曲线**：默认 expressive，主角时刻回弹；工具产品用 standard；能形变就形变（shape morph）。
8. **层级靠 tone 不靠阴影**：默认无阴影，用 surface tone 分层；只在需要区隔时加阴影。
9. **状态是可计算的**：hover 8%、focus 10%、press 10%、drag 16%；设计稿里每个组件画全状态。
10. **热区永远比图形大**：图形 40dp、热区 48dp；FAB 用 medium 起步。
11. **布局先看断点**：手机一栏、平板两栏、桌面三栏；导航从底部栏进化到 rail。
12. **少即是多，但可以有情绪**：表达战术（形状、大字号、弹簧）同时最多用 1–2 个，其余保持安静。

---

## 16. 常见误用

- 把 M3 当作「扁平风模板」——M3 不是扁平，z 轴、tone、阴影、弹簧都在。
- 在 iOS App 里强上 Material 组件而不做平台适配（违反外部一致性）。
- 全套 26 个颜色角色 + 30 个字阶全部用上（官网明说「没有产品会用到全部样式」）。
- 自改组件默认圆角/高度/elevation（官网：一般不要改默认；改动走 token remap）。
- 用 hover/press 颜色替代 state layer（手挑灰，不透明度不统一）。
- 还在用 segmented button / navigation drawer / baseline FAB（Expressive 已不再推荐）。
- 把 Expressive 的「有回弹、大胆」理解成「所有动效都弹、所有形状都变」——官网反复提醒克制。
- 用 M3 的 Usability 页当可用性圣经——那只是它向 NN/g 借来的框架。

---

## 17. 来源与抓取说明

- **抓取方式**：`m3.material.io` 为 Angular SPA，直接 curl 只得到壳且上游间歇 503；本次用 Playwright 驱动本机 Chromium，无头渲染、`main` 区域 `innerText` 提取、3 并发、失败重试，**150 个 URL 全部抓取完成（149 个入库文件）**，清单见 `/tmp/m3-pick.txt`；原始文本存 `/tmp/m3corpus/`。个别页面（`building-with-m3-expressive`、`whats-new-at-io26`）只渲染出页头约 1KB 文本，未纳入引用；`overview/principles` 实际返回的是 Accessibility overview 内容。另有 `all-buttons`、`watches/styles` 等汇总页已抓取但未逐条引用。
- **已引用/已核对的页面**：
  - Foundations：`design-tokens/overview`、`how-to-use-tokens`、`usability/overview`、`usability/applying-m3-expressive`、`overview/principles`（实际为 Accessibility overview）、`building-for-all/user-needs`、`glossary`、`interaction/states/*`、`interaction/gestures`、`interaction/inputs`、`interaction/selection`、`content-design/*`、`layout/breakpoints/*`、`layout/layout-overview/*`、`layout/grids-spacing/*`、`layout/canonical-examples/*`、`layout/scaffold/*`、`desktop/overview`、`watches/overview`、`xr/design/overview`。
  - Styles：`color/system/*`、`color/roles`、`color/choosing-a-scheme`、`color/static/*`、`color/dynamic/*`、`color/advanced/*`、`typography/overview`、`typography/fonts`、`typography/type-scale-tokens`、`typography/applying-type`、`typography/editorial-treatments`、`shape/overview-principles`、`shape/corner-radius-scale`、`shape/shape-morph`、`elevation/*`、`motion/overview/*`、`motion/easing-and-duration/*`、`motion/transitions/*`、`icons/*`、`spacing/*`。
  - Components：`buttons`、`icon-buttons`、`button-groups`、`segmented-buttons`、`floating-action-button`、`extended-fab`、`fab-menu`、`chips`、`cards`、`lists`、`dialogs`、`bottom-sheets`、`side-sheets`、`navigation-bar`、`navigation-rail`、`navigation-drawer`、`app-bars`、`tabs`、`text-fields`、`search`、`snackbar`、`menus`、`date-pickers`、`time-pickers`、`carousel`、`switch`、`checkbox`、`radio-button`、`badges`、`tooltips`、`divider`、`loading-indicator`（各 overview，多数含 guidelines）。
- **未覆盖/未验证**：M3 站点 sitemap 另有 blog、2026-wrapped、whats-new-at-io26、`building-with-m3-expressive`、`m3-expressive-motion-theming` 等页未成功渲染；各组件 specs 页的具体 dp 数值、字阶精确 sp、弹簧 token 精确参数只在页面图表/表格里，本次文本抓取未拿到全表——需要精确数值时请查 Material Theme Builder 或 Figma Design Kit。手势/输入/选择三页、桌面/手表/XR 三页只作浏览未逐条引用。**本手册只声称读过上面这些页面。**