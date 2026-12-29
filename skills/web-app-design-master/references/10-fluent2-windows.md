# Microsoft Fluent 2 设计系统参考手册（fluent2.microsoft.design 内容内化版）

> 2026-12-29 整理。学习对象：`https://fluent2.microsoft.design/`（sitemap 131 个页面，本手册直读其中 40+ 页：Design principles / Color / Color tokens / Typography / Layout / Elevation / Material / Shapes / Iconography / Motion / Accessibility / Design tokens / Onboarding / Wait UX / Handoffs / Content design / Responsible AI / AI harm / Content design / Components: Windows、Web React 及 Button、Dialog、Message bar、Field、Toast、Tree、Searchbox、Nav 等 usage 页）。
> **边界一句话**：**Fluent 2 管「Windows、跨端、企业级、生产力类产品怎么做得统一、可读、有层级、可复用」**——它是一套 **令牌驱动的设计系统**，外加 2026 年新增的 **AI 体验规范**（Responsible AI / AI harm / Wait UX / Handoffs / Content engineering）。
> 与 **Apple HIG** 的关系：HIG 是「平台原生指南」，先融入系统；Fluent 2 是「系统 + 组件库 + 令牌 + 跨端回退」——在 iOS/Android 上它会**主动回退到原生字体与组件**（80% 复用原生），只在 20% 做「signature experiences」。
> 与 **M3** 的关系：M3 是「换源色生成全套颜色角色」的单平台系统；Fluent 2 是「neutral / shared / brand 三套色板 + global/alias 双层令牌 + elevation 阴影 + Windows 材质（Mica/Acrylic/Smoke）」，并在组件结构上更偏 **企业级（列表、树、命令栏、消息条、表单校验、等待体验）**。

---

## 0. 我是谁、不是什么（防搞混）

| | Fluent 2（本手册） | Apple HIG | Material 3 | NN/g |
|---|---|---|---|---|
| 身份 | Microsoft 跨端设计系统（Windows / Web / iOS / Android / React Native） | Apple 官方平台指南 | Google 设计系统 | 可用性方法论 |
| 关键词 | 令牌、层级、材质（Mica/Acrylic/Smoke）、elevation、生产力密度、AI 体验规范 | 原生感、Liquid Glass、系统组件、克制 | 色调 palette、25 个色 role、M3 Expressive | 启发式、研究、验证 |
| 回答 | 一套产品跨 Windows/Web/iOS/Android 怎么统一；列表/表单/审批/AI 助手怎么设计 | iPhone 上怎么做对 | Android/跨端视觉系统怎么做 | 对不对、为什么 |
| 不回答 | iPhone 原生手感细节（会 fallback 到 HIG） | 跨端统一系统、企业密度 | 平台惯例 | 品牌/组件规范 |

**最容易搞混的三条线**：
1. Fluent 2 说「natural on every platform」：**80% 复用平台原生组件**，只把 20% 能量花在 signature experiences——不是「所有端都长 Windows 样」。
2. 「Aesthetic」不是 Fluent 的目标；Fluent 的目标是 **focus（专注）+ hierarchy（层级）+ accessibility**，所以它宁可克制也不炫技。
3. Fluent 2 的「AI 体验」部分（Responsible AI / Wait UX / Handoffs）**不是可选装饰**：2026 年 Copilot 相关的 UX 已是 Fluent 的一等公民（透明、防过度依赖、等待有标签、跨应用交接保持上下文）。

---

## 1. 四条设计原则

| 原则 | 一句话（原文） | 拆开看 |
|---|---|---|
| **Natural on every platform** | 你知道该做什么 | 适配设备与尺寸；**沿用熟悉的原生模式（约 80% 复用原生组件）**，把精力留给「签名时刻」；直觉、符合预期 → 可靠与信任 |
| **Built for focus** | 你保持在心流里 | 技术不挡路：按用户自己的方式完成；**更少的视觉噪音**，让人平静、自信 |
| **One for all, all for one** | 你感到被包含 | 在流程早期就纳入多元能力与视角；功能上带来更多可能，情感上带来归属感 |
| **Unmistakably Microsoft** | 你能认出你要找的 | 从颜色、声音、插画到图标，统一「一个微软」的签名体验；**"A little personality goes a long way"** |

> 注：官网 `personality-principles` 子页需要登录，未能直读，本手册不引用其具体内容（未验证）。

---

## 2. Design tokens（令牌是 Fluent 2 的骨架）

- **双层令牌**：**Global tokens**（上下文无关，存原始值：hex、字号、圆角、描边、动画）→ **Alias tokens**（带语义，如 `colorNeutralBackground1`、`$shadow4`、`colorBrandForeground1`）。
- **为什么**：换主题（light / dark / high-contrast / brand）不改组件；设计-开发说同一种话。
- **Token 命名**：别名一眼看出用途；颜色按 neutral / brand / status / generic 分组（如 `colorNeutralBackground1` 的 rest/hover/pressed/selected 都有独立值）。
- **间距 ramp**（基础单位 **4px**，跨平台 PT/DP/PX）：`sizeNone 0 / size20 2 / size40 4 / size60 6 / size80 8 / size100 10 / size120 12 / size160 16 / size200 20 / size240 24 / size280 28 / size320 32 / size360 36 / size400 40 / size480 48 / size520 52 / size560 56`（2/6/10 是为图标对齐而保留的例外）。
- **圆角 tokens**：None 0（导航栏/tab 栏）、Small 2（小徽章）、Medium 4（按钮/下拉）、Large 8（大按钮）、X-Large 12（按钮表/弹出层）、Circle 50%（头像）。
- **描边 tokens**：Thin 1 / Thick 2 / Thicker 3（移动 4）/ Thickest 4（移动 6）px。
- **阴影 tokens**：见 §5。

---

## 3. Color（三套色板 + 语义 + 状态）

- **三套色板**：
  1. **Neutral（中性）**：黑/白/灰，做表面、文字、分隔与状态（交互时通常变深：rest → hover → pressed → selected）。
  2. **Shared（共享）**：跨 M365 统一的语义色（红=危险、黄=警示、绿=正向）用于头像、日历、徽章等复用组件；**少用**，只做强调。
  3. **Brand（品牌）**：各产品自己的品牌色（Teams 紫、Outlook 蓝、Word 蓝、Excel 绿等）——**不做大面铺底**，只用于按钮/CTA/选中态/品牌锚点。
- **交互状态**：Fluent（Web/Dark）一般是「越交互越深」；**Windows 11 是反的：越交互越亮（lighter）**；**焦点态不改控件颜色，而是容器加粗描边**，区分鼠标与键盘。
- **无障碍**：文字 ≥4.5:1；大文本（≥18.5px Bold 或 24px Regular）≥3:1；图标/控件边界相对相邻色 ≥3:1；**色不是唯一信号**（配文案/图形）；支持用户个性化配色；支持 light / dark / high-contrast。
- **颜色 token**：`colorNeutralBackground1..6`、`colorNeutralForeground*`、`colorBrand*`、`colorStatus*` 等别名；亮/暗各有全局灰阶映射。

---

## 4. Typography（字体与五套 type ramp）

- **字体**：**Segoe UI / Segoe UI Variable** 是 Fluent 签名无衬线（Windows 11 / WinUI / Web）；**跨平台默认回退到各平台原生字体**（macOS/iOS → SF Pro，Android → Roboto）。
- **Type ramp（按平台不同，官方数值）**：
  - **Web（Segoe UI）**：Caption 2 10/14 · Caption 1 12/16 · Body 1 14/20 · Subtitle 2 16/22 · Subtitle 1 20/26 · Title 3 24/32 · Title 2 28/36 · Title 1 32/40 · Large Title 40/52 · Display 68/92（各带 Regular/Semibold/Bold 变体）。
  - **Windows（Segoe UI Variable）**：Caption 12/16 · Body 14/20 · Body large 18/24 · Subtitle 20/28 · Title 28/36 · Large Title 40/52 · Display 68/92。
  - **iOS（SF Pro）**：Caption 2 12/16 · Body 1 17/22 · Title 1 28/34 · Large Title 34/41 · Display 60/70。
  - **Android（Roboto）**：Body 1 16/24 · Title 1 24/32 · Display 60/72。
  - **macOS（SF Pro）**：Body 1 13/16 · Title 1 22/26 · Display 30/40。
- **排版规则**：**sentence case（句首大写）写文案，不用全大写**；左对齐（LTR），右对齐只给 RTL 或短注释；居中有节制；用主/次色与字重拉层级；正文行高约 1.4–1.5；标题可大，正文别小于 12–14。

---

## 5. Layout / Elevation / Material / Shapes / Iconography

### Layout
- **邻近 = 相关**：间距决定分组，不靠线；**留白多 = 更重要**；用空白制造节奏与焦点。
- **4px 基础 grid**，组件/模式/布局/响应式各用不同档位；移动端触控最小：iOS/Web **44×44**，Android **48×48**。
- 支持 fixed / stretch / hybrid 栅格；表单、设置、列表讲究「同一列左对齐」。

### Elevation（阴影系统）
- 阴影 = 方向 + 大小；**Fluent 用「key（锐利方向影）+ ambient（柔和扩散影）」叠加**；阴影 ramp 数值即 blur：`shadow2 / 4 / 8 / 16 / 28 / 64`。
  - Light：shadow2 卡片悬停/按压 FAB；shadow4 卡片/列表项；shadow8 悬浮按钮/抬升 app bar；shadow16 卡片无边框/按压 FAB；shadow28 底部弹层/侧导航/抬升 tab；shadow64 弹窗。
  - Dark：shadow2 丝带/图标/按钮；shadow4 卡片/网格项/列表；shadow8 命令栏/下拉/工具提示；shadow16 标注/悬停卡；shadow28 同上；shadow64 面板/弹窗。
- **Windows 平台差异**：Windows 用 **1px 描边**替代 key shadow 来勾边；彩色表面上的阴影按 **luminosity 公式**调透明度（Luminosity = 0.2126R+0.7152G+0.0722B；shadow1 opacity = round(42−0.116×L)；shadow2 = round(34−0.09×L)），不要直接用主 ramp。

### Material（四种材质）
| 材质 | 透明性 | 用在哪 |
|---|---|---|
| **Solid** | 不透明 | 最常见；用颜色+层级区分区域，支持明暗 |
| **Acrylic** | 半透明磨砂玻璃 | **短暂、轻 dismiss 的浮层**：popover、菜单 |
| **Mica** | 不透明，带桌面壁纸色调 | **窗口底层**（活动窗口染色、非活动窗口变中性——自带焦点提示） |
| **Smoke** | 半透明黑 | 模态下方的遮罩，阻断背景交互（永远是黑） |

### Shapes
- 四种形：**Rectangle（多数容器/按钮/输入/卡片）· Circle（头像）· Pill（滑轨/开关槽/tag/选中）· Beak（气泡指向）**。
- 圆角默认 **4px**；<32px 用 **2px**；大组件 **8px**；XL **12px**；导航/tab 栏 **0**；**别在容器内相邻元素间和屏幕边缘乱加圆角**（避免尴尬的缝）。
- 描边：Thin 1 / Thick 2 / Thicker 3（移动 4）/ Thickest 4（移动 6），按时钟视觉重量调整；**线帽用圆头**。

### Iconography
- 三个集合：**System icons**（MIT 开源；Regular 用于寻路/操作，Filled 用于选中态与小尺寸加重）、**Product launch icons**（微软产品，<48px 简化细节，>48px 用 4 倍档 48/64/96…）、**File type icons**（16/48/96）。
- 12px 图标只给信息、不给交互；**图标按语义命名（Shield 不是 security）**；系统图标配色只用单一实色，产品图标不改色；修饰符放右下角且用 filled。

---

## 6. Motion（动效）

- **四原则**：**Functional（有目的：指示下一步/告知变化/庆祝完成）· Natural（物理感：惯性、重力、重量、速度）· Consistent（跨微软体验统一）· Appealing（带来愉悦与记忆点）**。
- **Duration/Easing**：元素越大/位移越远给越长时间，避免拖拉或突兀；easing 分 linear（只适合旋转等匀速）、ease-in、ease-out、ease-in-out。
- **四类 transition**：**Enter & Exit**（菜单/对话框进出）、**Elevation**（按钮态、拖拽、层级变化）、**Top level**（页面切换用**快速淡入淡出**，别滑动大元素）、**Container transform**（容器尺寸/位置变化，如响应式调整）。
- **Choreography**：使用 **staggering（错峰）** 软化列表进入，但注意总时长；按 **hierarchy** 给重要元素更长时间/更明显动作，次要元素同步。
- **可访问动效**：必须提供 **no-motion** 设置（WCAG 建议）；时长要短、动作自然；避免闪烁/突兀动作（癫痫风险）；动画限制在焦点元素；尊重系统减弱动效。

---

## 7. Accessibility（硬门槛）
- 组件默认达到或超过 **WCAG 2.1 AA**；文本 **4.5:1**，大文本 **3:1**，图标/控件边界 **3:1**。
- 清晰的标题层级（按顺序用 heading，不跳级）；**焦点管理**：Tab 顺序遵循 Z 字形（左到右、上到下），关闭弹窗后焦点不丢；键盘完全可达。
- 响应式：**400% 缩放**不出现横向滚动（按 **320px** 断点设计）；**文本放大 200%** 不截断；信息不丢失。
- 富媒体提供 alt 文本/替代方案；平台差异（Android 缩放因厂商而异）。

---

## 8. Components（常用组件硬规则）

- **Button**：每布局**只一个 primary**；≥3 个同等优先级时全部中性背景；次要动作用 outline / subtle / transparent；primary 放顶部或左侧（RTL 反之）。类型：Button / Split button（主行动 + 菜单，菜单不重复主行动）/ Menu button（只开菜单）/ Compound button（标题+描述）/ Toggle button（工具栏用；设置里用 Switch）。文字 4.5:1、图标 3:1；禁用按钮不必过对比，但要 tooltip 解释为什么不可用。
- **Dialog**：**Modal**（阻断后台、聚焦任务）/ **Non-modal**（可继续交互，如查找替换）/ **Alert**（强制决策；只用于未保存更改、破坏性确认）。Dismiss 路径：Esc、点外部、footer 按钮；无 Cancel 时才加右上角 Close；Alert 只能按 footer 按钮关；页眉/页脚滚动时固定；对话框里的表单要短且相关。
- **Message bar**：info / success / warning / error 四态；**warning 和 error 必须带按钮或链接**；文案**永不截断**；防破坏性操作用 Dialog，跨位置时间敏感用 Toast。
- **Toast**：confirmation / progress / communication 三类；**无操作时 7 秒自动消失**，悬停暂停；关键信息不用 toast（用 dialog/field 错误/message bar）；可点 CTA 直达内容或解决方案。
- **Field 表单**：label + 控件 + 可选 info 按钮/helper text/校验态；**校验态**（success / warning / error）内联提示怎么改；必填用 `required`（红星 + 屏幕阅读器朗读），全表必填时用一句总说明即可。
- **Searchbox**：focus 有动画；有关键字时才出现清除按钮；focus 时先显示**最近项**，输入后换成**建议/预测结果**；400% 缩放下可收成放大镜图标点开全宽。
- **Nav / Tree**：Nav 只支持一层嵌套、按任务（动词）或功能（名词）组织、简短可扫、选中指示清晰（子项选中且分类收起时，指示落在分类上）；更深层级用 **Tree**（branch/leaf；两种模式：只展开折叠 or 导航）；无序结构用 accordion，简单结构用 list。
- **Windows / Web / iOS / Android 各有组件库**：Windows 用 WinUI 3；Web 用 Fluent UI React v9 / Web Components v3；移动端单独 UI Kit（iOS/Android）。

---

## 9. Content design（文案规范）
- 三问：**读者是谁？想完成什么？此刻什么情绪？**（焦虑/困惑/完成时的语气不同）
- 三招：**Keep it simple**（短句、分点、可扫）、**Get to the point fast**（下一步与选择要明显）、**Talk like a person**（一对一的口语）。
- 细则：**现在时**、**主动语态**、**sentence case 句首大写**（不用全大写）、密码/错误等按平台惯例术语统一；UI 文案里的「我们」只在必要时用。

---

## 10. AI 体验规范（2026 Fluent 新增的一等公民，最值钱的部分）

### 10.1 Responsible AI（目标：Build appropriate trust）
- **五原则**：**透明**（说明 AI 在参与、推理逻辑、局限）· **设预期**（能力与不能做什么）· **防过度依赖**（支持用户判断，鼓励验证）· **保持控制**（能引导、纠错、撤销）· **收集反馈**（改进系统）。
- **UX 手法**：标注与出处（可验证来源）；明确告诉用户「接下来会发生什么」与限制；**让 AI 的存在与推理可见**（无指示则用户分不清是不是 AI 输出）；解释推荐依据与数据范围；说明哪些信息会被记住；RAI 专属错误文案。
- **语气红线**：**不要让 AI 表现得有情感/意识/社交关系**；第一人称只在功能性/事实性时用；**不要把 agent 称作人/团队成员**；数据洞察用事实化表达。
- **标准免责**（官方给的一句）：`"AI-generated content may be incorrect. Check for accuracy."` —— 需显示在 AI 输出旁并配合来源。

### 10.2 AI 六大伤害类型（用于设计评审/审计）
**Inaccurate（不准/编造）· Incomplete（漏关键信息）· Biased（偏见）· Inappropriate or unsafe（不当/不安全）· Non-transparent（未披露 AI/来源/局限）· Overreliance（用户盲信）**。每类都有 mitigation：免责+来源+验证摩擦力（不准确）；明确范围+渐进披露（不完整）；跨用户模式审计（偏见）；……（详见官网 ai-harm 页）。

### 10.3 Wait UX（等待体验，AI 与传统通用的框架）
- 三原则：**清晰诚实告知在发生什么**（用进行时动词标签，如 "Uploading photo …"、"Searching …"；能测进度就用确定式，测不了才用不确定式且只用于短等待）· **优化感知性能**（骨架屏+shimmer、微交互；**<1 秒的等待不显示任何动画**）· **保持上下文、限制同时反馈**（留在当前视图；同一屏别堆多个 spinner）。
- 形态选择：**Spinner**（<3s 不确定等待，配 -ing 标签）· **Progress bar**（可追踪的较长等待，上方标签+下方状态/剩余时间）· **Skeleton**（内容渲染等待；Copilot 场景用 Copilot 渐变 shimmer）· **Progress toast**（长后台流程，可离开当前视图）· **Morse code 动画**（AI/Copilot 专属，「在思考」的表现）。
- 反面：空白屏、静态 loader、多个 spinner 竞争、无标签的旋转图标。

### 10.4 Handoffs（跨应用/跨步骤交接）
- 三原则：**Guide seamlessly（告诉用户下一步能去哪，不让人自己想）· Maintain context（保留必要上下文，丢掉不再需要的；用 bookending 消息做路标）· Unify experiences（跨端点保持统一；清晰 CTA 让用户知道控制权还在自己手里）**。
- **AI 在交接中的角色**：理解内容（解析结构/目的/要点）→ 转换内容（大纲转幻灯片、图表转表格）→ 增强内容（排版、语气、摘要、扩写）→ 引导用户（推荐最合适的应用、给预览与可选调整）。
- **意图分级**：Strong（目标明确，可直接建议/触发下一步）/ Semi-formed（有方向但不清晰，需澄清）/ Loose（只是在头脑风暴，先别急着替用户定终点）。
- 2026 还有 **Content engineering** 整章（系统提示、定义输出质量、prompt set、eval、把评估结果转成修复、跟踪质量）——给 AI 功能做内容评测用，属于 Fluent 2 新边界（本轮只读目录与少数页，未逐页内化，标「未验证」）。

---

## 11. 优点 / 缺点

### 优点
- **跨端一整套**：令牌 → 主题 → 组件 → 平台映射，Windows/Web/iOS/Android 各自有 ramp，不是一套硬套到底。
- **企业级密度友好**：列表/树/命令栏/消息条/表单校验/Toast/抽屉，天然适合后台、管理、工具类产品。
- **层级与焦点做得深**：elevation ramp（2→64）+ 四种材质 + 描边替代 + luminosity 公式，这是「看起来专业」的地基。
- **无障碍写入组件默认**（WCAG 2.1 AA、400% zoom、200% text、focus 管理）。
- **AI 体验规范最全**：Responsible AI、AI harm、Wait UX、Handoffs、Content engineering——做 Copilot 类/AI 功能直接抄。
- **文案与 content design 有独立章**：sentence case、现在时、主动语态、三招。

### 缺点
- **品牌感弱**：一切为「专注、统一」，做出来容易像 Office/Copilot 的亲戚；想有强个性得另找 Dribbble/Behance 补。
- **视觉不是最时髦**：阴影、圆角、描边偏保守；2026 的果冻/玻璃/3D 风在这里基本没有（只有 Acrylic/Mica）。
- **知识点分散**：色板、token、组件、平台差异多层嵌套；直接看官网容易迷路。
- **Windows 与其他平台差异要单独记**：交互态反色（越交互越亮）、用描边代替 key shadow、字体 Variable 版本——写手册不标平台就会写错。
- **AI 规范很新、还在迭代**：Content engineering 等章节内容很细但更新频繁，需要定期回读。
- **偏英文语境**：sentence case 等规则搬到中文界面要适配，不能直接照搬大小写规则。

---

## 12. 如何应用到设计上（动手顺序）

1. **先定平台**：Windows 桌面 / Web / 跨端 / iOS/Android——先读对应 type ramp、组件状态与触控尺寸；**移动端 80% 沿用平台原生**（Fluent 自己也这么要求）。
2. **搭令牌**：把颜色按 `neutral / shared / brand / status` 分组，写 alias（background1/2/3、foreground1/2/3、brandForeground、statusDanger…）；圆角 4/8/12、间距 4 的倍数（16/24/32）、阴影只从 ramp 取 2/4/8/16/28/64。
3. **定材质**：窗口底用 Mica（活动窗口染色）；浮层用 Acrylic；模态遮罩用 Smoke；其他一律 Solid。**不要给内容卡片加玻璃**。
4. **组件选型**：一屏一个 primary 按钮；列表里放树/折叠面板；错误用 field 内联或 message bar；短反馈 toast（7s）；破坏性确认才 Alert 对话框。
5. **写文案**：句首大写（英文）、现在时、主动语态、说人话；warning/error 必须带可操作按钮。
6. **AI 功能**：默认加「AI 参与 + 免责 + 来源/依据 + 可撤回/纠正 + 反馈入口」；等待用带标签的 spinner/进度条/骨架屏；<1s 不显示动画；跨应用交接带上下文与下一站 CTA。
7. **过无障碍**：4.5:1 / 3:1、键盘焦点顺序、400% zoom（320 断点）、200% 文本、no-motion。

---

## 13. Fluent 2 生产力审美宪章（12 条）

1. **Token first**：颜色/间距/圆角/阴影/字号不写死，全部走 global → alias。
2. **三色板分工**：neutral 打底、shared 少用点睛、brand 只做 CTA 与选中态，不铺大面积。
3. **4px 网格 + 邻近即相关**：分组靠间距不靠线；多留白 = 更高级。
4. **一个 primary**：每布局只一个主按钮；次要动作让位（outline/subtle/transparent）。
5. **阴影按 ramp**：2/4/8/16/28/64；Windows 用描边替代 key shadow；彩色面用 luminosity 公式。
6. **材质按用途**：Mica 窗底、Acrylic 浮层、Smoke 模态、Solid 其他；玻璃不碰内容卡。
7. **圆角保守**：4 默认 / 2 小件 / 8 大件 / 12 弹层 / 0 导航；不向内缝和屏幕边乱加圆角。
8. **字体回退原生**：Windows 用 Segoe UI Variable；macOS/iOS 用 SF；Android 用 Roboto。
9. **句首大写 + 说人话 + 可执行**：文案是设计材料；warning/error 必带按钮/链接。
10. **状态写全**：rest/hover/pressed/selected/focus（焦点加描边不改色）；disabled 给 tooltip 说原因。
11. **无障碍是默认值**：4.5:1 / 3:1、400% zoom、200% text、焦点不丢、可关动效。
12. **AI 要有边界与撤回**：声明 AI、给依据、防盲信、可纠正；等待用带标签的进度；跨应用交接带上下文。

### 与其他体系的边界
| 问题 | 查哪本 |
|---|---|
| Windows / 企业后台 / 列表表单 / 权限管理 / 跨端 Web | **Fluent 2（本手册）** |
| iPhone 原生体验、Liquid Glass、系统组件 | Apple HIG 手册 |
| Android / 跨端纯视觉系统 | M3 手册 |
| 可用性测试、启发式评估 | NN/g 手册 |
| 模式细节（空态/校验/付费墙） | UI Garage |
| 让单张封面/主视觉更抓人 | Dribbble |
| 整个项目包装成案例 | Behance |

---

## 14. 发布前 12 条自检
1. 是否用了 Fluent 2 alias token（颜色/间距/圆角/阴影），没有硬编码？
2. 三套色板是否分工正确（brand 没铺大面，shared 没滥用）？
3. 是否只有一个 primary 按钮，位置在顶/左（RTL 右）？
4. 圆角是否在 0/2/4/8/12 里选、没有尴尬内缝圆角？描边是否圆帽？
5. 阴影是否取自 ramp、Windows 是否用描边替代 key shadow？
6. 材质用途对吗（Mica 窗底 / Acrylic 浮层 / Smoke 模态 / Solid 其他）？
7. 字体是否按平台用了正确的 ramp 与原生回退？文案是否 sentence case、现在时、主动语态？
8. warning/error 是否带按钮或链接？message bar 是否会截断（不该）？toast 是否无操作 7 秒消失？
9. field 校验是否内联给「怎么改」，必填是否对屏幕阅读器可读？
10. 交互态是否齐（rest/hover/pressed/selected/focus），focus 是否加描边不改色？disabled 是否解释原因？
11. 无障碍：4.5:1 / 3:1、400% zoom（320 断点）、200% 文本、无动效设置？
12. AI 功能：是否声明 AI + 给依据/来源 + 免责 + 可撤回/纠正 + 反馈；等待是否用带进行时标签的指示器、<1s 不显示动画？

---

## 15. 来源与边界
- 直读官方页：`fluent2.microsoft.design` 的 design-principles / color / color-tokens / color-tokens2 / typography / layout / elevation / material / shapes / iconography / motion / accessibility / design-tokens / onboarding / wait-ux / handoffs / content-design / responsible-AI / ai-harm / get-started（whatisnew/design）/ components（windows、web react、button、dialog、messagebar、field、toast、tree、searchbox、nav 等 usage）。
- **未直读（未验证）**：`personality-principles`（需登录）、`content-engineering` 全章（只读目录与标题）、部分 AI 组件 usage（路由 200 但正文为空壳）。
- **边界**：Fluent 2 是微软自家规范；在非微软生态照搬会失去原生手感（它自己也强调 80% 复用原生）。文中所有数值（type ramp、spacing ramp、radius、shadow、7 秒 toast、4.5:1 等）均来自 2026-12-29 抓取的官方页面。