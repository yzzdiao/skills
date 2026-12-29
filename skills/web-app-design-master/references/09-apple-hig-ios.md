# Apple HIG 人机界面指南参考手册（开发者官网内容内化版）

> 2026-12-29 整理。学习对象：`https://developer.apple.com/design/human-interface-guidelines/`（Apple Developer 官网）。本站提供 **Markdown 版正文**（页面路径加 `.md` 即可），本手册直读原页 30 篇：Design principles / Designing for iOS / iPhone Duo / Foundations（Accessibility、Color、Layout、Materials、Typography、App icons）/ Inputs（Gestures）/ Patterns（Onboarding、Loading、Feedback、Modality、Launching、Privacy、Settings）/ Components（Tab bars、Toolbars、Buttons、Alerts、Sheets）。
> **边界一句话**：**Apple HIG 管「在 Apple 平台上，怎么做得像一个原生 App」——导航结构、系统组件、安全区、触感与动效、权限与隐私、无障碍。** 它不回答 Android/Windows 怎么做（那是 M3 / Fluent）；也不教你品牌插画、作品集包装（那是 Dribbble / Behance）。
> 与 **M3** 的关系：M3 是 Google 可换肤的跨端设计系统（令牌驱动）；Apple HIG 是**平台指南**（先站进系统框架里，再谈品牌）。与 **NN/g** 的关系：HIG 给的是平台规范与官方最佳实践，NN/g 给的是可验证的可用性方法与量化阈值——HIG 的规范不等于经过验证的结论。

---

## 0. 我是谁、不是什么（防搞混）

| | Apple HIG（本手册） | Fluent 2（另一本） | Material 3（已有） | NN/g（已有） |
|---|---|---|---|---|
| 身份 | Apple 平台官方人机界面指南 | Microsoft 设计系统（Windows / 跨端 / M365） | Google 跨端设计系统 | 可用性研究方法论 |
| 回答 | iOS 上「应该怎样」：结构、组件、系统行为、平台惯例 | Windows/企业生产力「怎么样一又不难看」：令牌、层级、材质、AI 体验 | 跨端视觉与组件令牌 | 流程对不对、怎么测 |
| 不回答 | 跨平台统一系统、品牌插画、作品集包装 | iOS 原生手感（它直接 fallback native） | 平台惯例（它给的是自己的规范） | 具体色板/组件规范 |
| 适用 | **iPhone 优先的 App、想学克制原生视觉** | Windows / 企业后台 / 工具型 / AI 功能体验 | Android / 跨端统一 | 任何产品的可用性验收与测试 |

**最容易搞混的三条线**：
1. HIG 里的「Alerts / Sheets / Tab bar」不是建议你「发明」一个新组件，而是说**优先用系统组件**——自定义只允许在系统组件做不到的地方发生。
2. HIG 的「简洁（Simplicity）」不是极简风：原文写着 **"Simplicity isn't minimalism"**，是聚焦和删掉不必要。
3. HIG 的「Liquid Glass」是**功能层**（控件/导航浮在内容之上），不是装饰材质——**不能用进内容层**。

---

## 1. 学到什么（一句话版）

Apple HIG 2026 的核心是 **「先懂平台，再做品牌」**：把系统当底座（系统组件 + 系统字体 + 语义色 + 安全区 + 玻璃功能层），把设计让给内容，把细节做到能过真机与无障碍；任何「AI 乱加的自定义装饰」都会破坏这套直觉。它由 **8 条设计原则**、**5 大 Foundations**、**系统组件与模式**、**无障碍与隐私硬门槛** 构成。

---

## 2. 八条设计原则（2026-06-08 重新发布）

| 原则 | 一句话 | 原文要点 |
|---|---|---|
| **Purpose（目的）** | 做有意义的东西 | 先确认对用户最重要的是什么，只把那些做到很好；调查现有方案，避免重复造；问「这个产品用来干嘛、设计是否服务于它」 |
| **Agency（能动性）** | 让人按自己的方式做事 | 让用户直接到任务/内容；**Guided flow 要能跳过、能退出**；错误可恢复（撤销/回退）制造探索自由 |
| **Responsibility（责任）** | 以用户利益为先 | 透明说明产品做什么、为什么；权限请求给清晰理由；只收集功能所需的数据，预防误用 |
| **Familiarity（熟悉）** | 建立在用户已知之上 | 用现实世界与其他软件的概念；一致的外观与行为；提供清晰反馈（可用/变化/结果） |
| **Flexibility（灵活）** | 适配不同情境与需求 | 设计面向所有人、**从第一天就把无障碍当优先级**；保留用户上下文；支持语音/触控/键盘等多种输入；每个平台都认真对待 |
| **Simplicity（简洁）** | 清晰直接，不是极简主义 | **Simplicity isn't minimalism**；只说必要的话；建立层级，让人知道「在哪、下一步是什么」 |
| **Craft（工艺）** | 在意每个细节 | 质量定调：视觉、动画、措辞、音频；尽早原型、反复试验、敢于丢弃；发布不是终点 |
| **Delight（愉悦）** | 让人感到人味 | 先确定要激发的情绪（健身→振奋、冥想→平静、游戏→刺激）；创造定义性时刻；**别把 delight 做成 decoration**；delight 是整个体验的总和 |

**用法**：出现取舍时拿八条当砝码——比如「加一个炫酷引导页」vs Agency（可跳过）+ Simplicity（不挡主任务）+ Delight（别变装饰），答案就清楚了。

---

## 3. Foundations（五个地基）

### 3.1 Layout（布局）
- **视觉层级**：按阅读顺序把最重要内容放顶部/起始侧；对齐让扫描容易，缩进表达从属；用留白、容器、分隔线分组；**渐进披露**（披露三角、菜单、嵌套视图、可滚动分区）；**控件与内容分化**——用 Liquid Glass + scroll edge effect 把控件「浮」在内容上，而不是给控件铺底色；全屏背景图要延伸到侧栏/工具栏/标签栏之下（可用 background extension effect 翻转模糊延展）。
- **适配**：按 **Size class（compact/regular）** 布局，而不是按设备型号或横竖屏；所有组合都要考虑；尺寸变化时**功能不变、只改可见量**（如 tab bar ↔ sidebar、溢出菜单）；尊重 **Safe area**（避让灵动岛、状态栏、工具栏）；支持 **Dynamic Type**（大字号时横向并排要能改纵向堆叠、行高增长、别截断）；用最大/最小字号与多语言先自测。
- **平台注意**：macOS 别把关键控件放窗口底部（窗口底可能被移出屏幕）；tvOS 安全区上下 60pt、左右 80pt，焦点元素放大要留间距。

### 3.2 Color（颜色）
- **语义色优先**：系统动态色按「用途」定义（label / secondaryLabel / separator / 背景分级），随亮/暗/增强对比自动变化；**别硬编码系统色值，也别重新定义语义**（如把 separator 当文字色）。
- **一致含义**：同一颜色不表达两件事（品牌色既做可点控件又做装饰文字=混淆）。
- **亮/暗/增强对比三态都要成立**，还要在不同光照、不同设备（True Tone / P3）下测；**别只靠颜色**传递信息（色盲/弱视）。
- **克制用色（Liquid Glass）**：玻璃默认无固有颜色，从背后内容取色；给玻璃上色只用于真正需要强调的元素（状态指示、主操作），**主操作给背景上色、不要给多个控件同时上色**；图文丰富背景上的工具栏/标签栏优先单色外观；有彩色背景时避免控件文字用相近色。
- **色彩管理**：sRGB 保准，支持 P3 宽色（16bit PNG），必要时做色彩空间差异版本。

### 3.3 Materials（材质：Liquid Glass + 标准材质）
- **Liquid Glass = 功能层**：控件与导航（tab bar、sidebar、toolbar）浮在内容层上；**不要用在内容层**（例外：内容层里 transient 交互控件如 slider/toggle）；**克制使用**——系统组件自动获得，别给一堆自定义控件都加玻璃；**clear 变体只用于视觉丰富背景之上的控件**，需要时加 35% 暗化层；**regular 变体**（默认）模糊+调亮度，保证文字可读（alert、sidebar、popover 用）。
- **标准材质**（内容层）：ultraThin / thin / regular / thick + vibrancy（label/fill/separator），厚材质对比好、薄材质保留上下文；**语义选材质而不是看它好看**。
- **平台**：macOS 有 behind-window / within-window 混合模式；visionOS 窗口用玻璃、优先半透；watchOS 全屏模态靠材质分层给上下文。

### 3.4 Typography（字体与字阶）
- **字体**：**San Francisco（SF Pro / SF Compact / SF Mono / Rounded 等）** 为系统无衬线，**New York（NY）** 为衬线；可变字体带动态光学尺寸；SF Symbols 与文字等重，图标跟字号自动对齐。
- **可读性硬数**：默认字号 / 最小字号——iOS/iPadOS **17pt / 11pt**；macOS 13/10；tvOS 29/23；visionOS 17/12；watchOS 16/12；**避免 Light/Thin/Ultralight 细字重**，小字要用更重字重或更大字号。
- **层级**：用字重、字号、颜色组层级；**少用字族**；字号变大时优先放大重要内容，不要全屏等比放大（tab 标题不一定跟着变）。
- **Dynamic Type**：布局必须适配所有字号（含 Larger Accessibility Text Sizes）；图标随字号缩放（SF Symbols 自动）；减少截断（多行、允许换行）；大字号时考虑改堆叠布局、减列；保持层级稳定（主元素仍在顶部）。
- **平台**：iOS/iPadOS 用 SF Pro，可选 NY；macOS 不支持 Dynamic Type；visionOS 有 Extra Large Title 1/2 与编辑器式大标题，慎用 3D 文字。

### 3.5 App icons（应用图标）
- 图标出现在主屏、搜索、通知、设置、分享表——**一眼可辨**是首要目标。
- **分层设计（Layered icon）**：背景层 + 一个或多个前景层，系统自动加 **Liquid Glass 高光/折射/半透明**等效果，并随尺寸与系统版本自动适配；tvOS 用 2–5 层随焦点变化。
- 跨平台保持身份一致（同一套图层，不同平台系统套不同效果）。

---

## 4. Components 与 Patterns（最常直接用到的硬规则）

### 导航
- **Tab bar 用来导航，不用来放动作**（动作放 toolbar）。**切换页面时 tab bar 要保持可见**（模态覆盖除外）。**不要禁用/隐藏 tab 按钮**（哪怕内容为空，也解释为什么空）。**标签带文字**、尽量单个词；图标优先 SF Symbols 的 **filled** 版本；避免溢出成 More。
- **Toolbar**：克制放项，定义好变窄时哪些进 overflow（系统自动加，不要手动加 overflow 菜单）；低频动作放 More；iPadOS/macOS 可让用户自定义 toolbar；**少给 toolbar 铺背景/上色**，让内容决定外观；标准组件圆角与栏同心；专注时可临时隐藏。

### 按钮与操作
- **命中区至少 44×44 pt**（visionOS 60×60）；自定义按钮**必须有按压态**。
- 用**样式（style）而不是尺寸**表达优先级；**每屏 1–2 个 prominent 按钮**；主行动才用 accent 色背景；彩色内容层上的按钮文字用默认单色。
- 每个按钮都要说清楚干什么（动词/结果），图标按钮要有明确语义。

### 弹层与打断
- **Alerts 少用**：只承载关键信息 + 有用动作；**别用 alert 只做通知**（放回上下文里）；**常见可撤销的破坏性动作别弹窗**（只有不可撤销的少见破坏才弹）；**启动时别弹 alert**（用缓存数据/非侵入提示）；文案直接、中性、说清发生了什么；标题短而具体；最多三按钮。
- **Sheets**：一次只从主界面弹**一个** sheet（避免 sheet 套 sheet）；复杂长流程改用全屏 modal 或新窗口；有 Done 必须配 Cancel 或 Back（**三者不同时出现**）；非模态 sheet 用于辅助性内容。
- **Modality**：模态会打断任务，只在必要时用；给清晰的退出路径。

### 引导、加载与反馈
- **Onboarding**：**边做边学**（互动式）> 一次性灌输；用**情境提示（context tips）**而不是长引导；必须做引导时保持简短、有趣、不要求记住大量信息；**教程可跳过，且跳过之后不要老弹，但要能找到**；引导只讲你的 App，不教系统操作；splash 能短就短；别让大下载挡在引导前。
- **Loading**：**尽快显示点什么**（占位/骨架/动画，而不是空白）；让用户等待时还能做别的；长等待给点有意思的内容（提示/玩法）；进度可用系统 progress indicator（确定/不确定）；游戏可定制加载视图。
- **Feedback**：反馈强度匹配信息重要性（状态被动展示、数据丢失打断确认）；反馈要**多通道**（颜色+文字+声音+触觉，照顾静音/离开屏幕/VoiceOver）；触觉用系统 Haptics 规范。

### 隐私、权限与设置
- **只请求真正需要的数据**；在用户表现出兴趣后再请求（情境化）；**透明说明怎么采集、怎么用**；能端上处理就端上处理（Apple Neural Engine / CreateML）；尊重 Hide My Email 等系统保护；使用系统标准权限弹窗并写好目的说明。
- **Settings**：给大多数用户最佳默认值；**尽量少给设置项**；按平台惯例位置放（macOS ⌘,）；能自动检测就别问用户；**不要重复系统全局设置**（暗黑模式、无障碍、滚动行为等）。

### 手势与输入
- 不只支持一种交互方式（语音、键盘、Switch Control 等）；手势响应要符合期望（tap 激活/选择，别用熟悉手势做独有动作，也别为新动作造怪手势）；**自定义手势只在频繁、专属任务（游戏/绘画）且可发现、可学习、不是唯一路径时加**；手势不可用时明确提示。

### 无障碍（硬门槛）
- 可用性三特征：**Intuitive / Perceivable / Adaptable**；文本可放大 **≥200%**（watchOS ≥140%）；对比度、色非唯一通道、VoiceOver 标签、Reduce Motion 等全部支持；用 Accessibility Inspector 审计，并可用 App Store **Accessibility Nutrition Labels** 说明支持项。

---

## 5. 2025–2026 新东西（必须知道）

1. **Liquid Glass（2025-06 引入、2025-09 更新）**：统一 Apple 平台的动态材质层，控件/导航「浮」在内容上、让内容从底下透出；分 **regular** 与 **clear** 两变体；`scroll edge effect` 在滚动边缘模糊内容保可读；**禁止用在内容层、克制使用**。
2. **设计原则改版（2026-06-08 重新引入）**：从旧四原则换成 **Purpose / Agency / Responsibility / Familiarity / Flexibility / Simplicity / Craft / Delight** 八条（见 §2）。
3. **iPhone Duo（折叠双屏，2026 新增）**：内外两块屏；用 **size class** 自适应（外屏 compact、内屏 regular），**不要为每种姿态重画布局**；工具栏/标签栏会自动移到侧边以最大化纵向空间；用标准组件并支持 resize，系统会自动适配姿态。
4. **App icon 分层 + Liquid Glass 效果**：系统自动加高光/折射/半透，图标要按图层设计而不是一张死图。

---

## 6. 优点 / 缺点

### 优点
- **直接可用**：官方最佳实践 + 大量具体数值（44pt、17/11pt、60/80pt、35% 暗化、≥200% 放大），不是空泛美学。
- **系统一致性白送**：系统组件自动拿到亮暗/增强对比/无障碍/玻璃/动态字体——少写很多状态。
- **克制、干净、原生手感**：能治「AI 乱加装饰」的病——原则直接说别把 delight 做成 decoration。
- **无障碍与隐私当硬要求**：200% 放大、色非唯一通道、权限情境化、端上处理，这些是很多国产 App 缺的。
- **随平台演进**：Liquid Glass、iPhone Duo、分层图标都写在里面，是本轮最新版。

### 缺点
- **只覆盖 Apple 平台**：Android、Windows、Web 得去 M3 / Fluent；照搬到跨端会出现「iOS 皮 Android 壳」。
- **HIG 是规范不是验证**：它告诉你「系统这么做」，不保证你的业务这样做用户就能完成任务——验证要 NN/g 方法。
- **系统组件长得太像**：只按 HIG 做会显得「像另一个系统 App」，品牌辨识度弱；品牌表达要靠内容/插画/图标/动效，而不是改组件。
- **信息分散在几十个子页**：同一主题散落 Foundations/Components/Patterns/Inputs/Technologies，需要自己按「动线」重组。
- **部分数值随版本变**：系统色值、Liquid Glass 行为会随系统更新变化，不要写死。
- **英文原站体量大**：设计原则与章节导航偏长，新手容易「全读完但记不住」。

---

## 7. 如何应用到设计上（动手清单）

### 7.1 做一个 iPhone 优先 App 的顺序
1. 选 **导航骨架**：Tab bar（3–5 个顶级分区、带文字）+ 每分区里的 Toolbar 动作；动作 vs 导航分清。
2. 设 **布局底线**：安全区 → 8pt 网格（口径）→ 屏幕边距 16pt（常用）→ 内容下延伸到栏目下方（scroll edge effect）。
3. 套 **字体**：SF Pro text styles（Large Title / Title / Body / Subheadline / Footnote / Caption），默认正文 17pt，最小 11pt，禁用 Light 细字重。
4. 用 **语义色**：背景 systemBackground/secondarySystemBackground，文字 label/secondaryLabel/tertiaryLabel，分隔 separator，品牌色只做 accent。
5. 加 **一个强调动作**：每屏 1 个 prominent 按钮（accent 背景、白/黑字），次级用 gray/tinted/plain。
6. **控件浮于内容**：tab bar / toolbar 用系统默认（自动 Liquid Glass）；内容层用标准材质，不给控件手铺底色。
7. **状态写全**：空、加载（尽快出现内容/骨架）、错误（非 alert 的上下文提示）、权限（情境化 + 用途说明）、撤销（toast/undo 而不是弹窗）。
8. **过真机闸门**：亮/暗/增强对比、最大 Dynamic Type、VoiceOver、Reduce Motion、44pt 命中区、iPad 尺寸与横屏。
9. **图标分层**：背景 + 前景 1–2 层，留出系统会加的高光/折射空间；名字短、主视觉一眼可辨。

### 7.2 「三不要」原则
- **不要发明导航**：不用自定义底部栏、不用汉堡菜单、不用手势替代返回（有系统返回手势）。
- **不要用 alert 做通知**：非阻塞信息用 inline/指示器；只有不可撤销破坏才 modal。
- **不要把玻璃当装饰**：Liquid Glass 只在功能层，且别到处用。

---

## 8. Apple 原生审美宪章（12 条）

1. **Platform first**：先站进系统框架（系统组件、系统字体、系统色），再做品牌。
2. **Content leads, controls float**：内容当主角，控件浮于其上；玻璃只做功能层。
3. **One prominent action per view**：每屏至多 1–2 个强调按钮，用样式表达层级。
4. **44pt 是底线**：所有命中区 ≥44×44（visionOS 60）；40px 别碰。
5. **SF + 语义色**：SF Pro/NY + 动态系统色；品牌色只给强调动作。
6. **Dynamic Type 优先**：从 11pt 到 Accessibility 大字级都可用；该换行换行、该堆叠堆叠。
7. **Feedback 多通道**：视觉 + 文案 + 触觉/声音；强度匹配重要性。
8. **撤销优先于确认**：可恢复错误的小动作别弹窗；不可撤销才 alert。
9. **引导边做边学**：上下文提示 > 长引导；教程可跳过、可回来。
10. **少即是多（不是极简风）**：删掉不服务目的的元素，让每个控件都挣得位置。
11. **无障碍不是补丁**：对比度、VoiceOver、Reduce Motion、200% 放大从第一天做。
12. **Privacy by context**：什么时候用什么时候问，说清为什么，能端上就不上云。

### 与其他体系的边界
| 问题 | 查哪本 |
|---|---|
| iPhone 上导航/组件/权限/无障碍怎么写 | **Apple HIG（本手册）** |
| Android / 跨端统一视觉令牌 | Material 3 手册 |
| Windows / 企业后台 / AI 功能 UX | Fluent 2 手册 |
| 该不该用这个流程、怎么测 | NN/g 手册 |
| 已上线产品别人怎么做这个屏 | Mobbin |
| 单张封面/主视觉够不够抓人 | Dribbble |
| 整个项目怎么包装成案例 | Behance |

---

## 9. 发布前 12 条自检
1. 导航是否只用系统 tab bar + toolbar，没自造底栏/汉堡菜单？
2. Tab 是否 3–5 个、带文字、无禁用/隐藏、不会溢出成 More？
3. 是否每屏只有 1–2 个强调按钮，命中区 ≥44×44？
4. 是否用了系统字体与 text styles，没加 Light/Thin 细字重？
5. 亮/暗/增强对比三态是否都检查过？文字对比是否足够？
6. Dynamic Type 拉到最大（含 Larger Accessibility），布局是否还成立、不截断？
7. 玻璃是否只在功能层，内容层用的是标准材质？
8. Alert 是否只用于不可撤销/关键决策？可撤销动作是否用 undo/inline？
9. 启动时是否没有弹窗？加载是否尽快有反馈？空态是否有解释？
10. 权限是否在情境中点出、说明了用途？没有上来就申请全部？
11. 手势是否都有替代路径（VoiceOver/语音/键盘）？自定义手势是否可发现？
12. App icon 是否分层、跨平台一致、一眼可辨？

## 10. 来源
- 直读官方 Markdown：`developer.apple.com/design/Human-Interface-Guidelines/*.md`（2026-12-29 抓取，30 篇）。
- 具体数值（44pt、17/11pt、60/80pt、35% 暗化、≥200%）均出自对应页面原文；系统色值因版本变化，手册只记语义不记死值。
- **边界**：HIG 为官方规范与建议，不等于经实验验证的可用性结论；跨平台时回到本平台指南或 M3/Fluent。