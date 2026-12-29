# 14 · 平台落地手册：原型规格、原型→真应用、桌面便签硬约束、Logo 生成、验证与沉淀方法

> 这本分册不重复 01–13 的设计规则，只收「把设计变成交付物」的工程级规矩——全部来自真实项目里用户认可或纠正过的做法。

---

## 1. 原型形态的硬规矩

### 1.1 桌面端原型（Windows / macOS 软件）
- **按桌面窗口固定设计稿**：如 1280×800（灵感便签 Windows）或 1120×720（苹果风便签），带窗口标题栏与三键。桌面双栏/三栏结构（左导航 + 主区 + 右面板）全程保留。
- **窄预览窗用整体等比缩放**，绝不写「≤820px 退化成手机单栏」的媒体查询——用户明确否定过：「我要的是电脑桌面端而不是手机移动端」。
  ```js
  function fit(){
    const s = Math.max(.35, Math.min(1, (innerWidth-32)/1280, (innerHeight-60)/800));
    win.style.transform = `scale(${s})`; stage.style.width = 1280*s+'px'; stage.style.height = 800*s+'px';
  }
  ```
  注意：一旦原型要变成真窗口，要记得把 `fit()` 与 `stage.style` 的 inline 尺寸整段删掉，否则会覆盖「铺满窗口」的 CSS。
- 桌面原型允许配「设计依据抽屉 / 说明面板」，但真应用要全部去掉。
- 桌面端交互：悬停态要明显（Fluent/HIG 都有 hover 规范）；快捷键要可见（Ctrl K / Ctrl N / Esc / Enter）。

### 1.2 手机端原型（App 形态 H5）
- **先做手机 App 形态的 H5 前端**（手机壳 + 底部导航 + AppBar 返回 + 底部固定操作栏 + 安全区），不要一上来搓原生工程——用户明确拦过「不用直接做 app，我就先看前端效果」。
- 桌面预览时套手机壳（392×822 等）并配演示跳转按钮；`≤440px` 自动铺满全屏（隐藏假状态栏、用 `env(safe-area-inset-*)`），触控目标 ≥44px。
- 全屏版注意：`.phone{height:100%}` 需要祖先 `.stage` 也给 `height:100%`，否则会被内容撑高。
- 支持 `prefers-reduced-motion`。

### 1.3 双端同产品
- 同一产品做 Windows + App 时：平台分工不混（Windows=Fluent 2，Android=M3 Expressive，iPhone=Apple HIG），品牌统一（同一强调色/字样/主视觉，如朱橙色 #B85C38 + 纸感便签）。
- 页面里显性标注「用了哪些规则」（原型可放设计依据抽屉），审阅者能逐条对上。
- 两端共用一套演示数据模型，交互逻辑对称（新建/整理/撤销/删除/回收站）。
- Android 端 M3 动态取色可用 HSL 近似实现：源色 → 12 个角色 → 亮暗两套映射。

---

## 2. 从原型到可安装软件（`prototype → app`）

**核心决策：别推倒重写。** 高保真 HTML 原型已带全部交互与 mock AI 时：
1. 写一个 `build_web.py` 从原型派生「应用壳版」HTML：
   - 删在线字体外链，用系统字体栈（离线可用）
   - 删原型外壳（说明面板、手机壳、设计依据抽屉、「原型不执行」文案）
   - 壳适配 CSS（全屏/铺满窗口）
   - 在 `</body>` 前追加 `native-patch` 脚本：**localStorage 持久化**（包一层 `renderAll/renderBody` 存盘 + 启动读取 + `window.__flushSave` 给原生 onPause 用）、安全兜底、原生桥接
2. 原生薄壳：
   - **Android**：纯 Java `Activity` + `WebView`（零三方依赖，release APK ~38KB，Gradle 离线秒编）加载 `assets/www/index.html`。
     - `setDecorFitsSystemWindows(false)` 全屏后，在 `OnApplyWindowInsetsListener` 里把 statusBars / navigationBars / ime 高度注入 CSS 变量 `--sat / --sab / --ikey`，页面用 `padding-top:var(--sat); padding-bottom:var(--ikey)` 避让。
     - 返回键：`onBackPressed()` → `evaluateJavascript("window.__handleBack()")`，页面返回 `'1'` 表示已处理（关弹层→退详情→回首页），`'0'` 才 `finish()`。
     - 状态栏图标明暗：`WindowInsetsController.setSystemBarsAppearance`，由页面主题切换时通过 `@JavascriptInterface` 通知。
     - 导出 CSV：API 29+ 用 `MediaStore.Downloads`（`IS_PENDING` 1→0），免存储权限。
     - `WebViewClient.shouldOverrideUrlLoading` 拦掉一切非 `file://` 外链。
     - proguard 里 keep `@JavascriptInterface` 的方法名。
   - **Windows（Tauri 2）**：新建独立工程，别往用户已上线的老工程（如 desk-notes，76KB lib.rs 带 WorkerW 贴桌面）里塞。
     - `tauri.conf.json`：`decorations:false`、`withGlobalTauri:true`、`windows:[{label:"main", width, height, minWidth, minHeight, center, backgroundColor}]`、`frontendDist: "../dist"`。
     - Rust 命令 `win_min / win_toggle_max / win_close`（用 `WebviewWindow` 注入参数，不需 window ACL）；页面 `window.__TAURI__.core.invoke('win_min')`。
     - 拖拽用 `data-tauri-drag-region` + 权限 `core:window:allow-start-dragging`；双击最大化加 `core:window:allow-internal-toggle-maximize`。
     - 离线构建：复制同机已构建工程的 `Cargo.lock`（改包名）→ `cargo build --release --offline` 复用本机 registry 缓存；release 关 LTO（`lto=false, codegen-units=16, opt-level="s"`）约 4 分钟出 ~3.9MB exe。
     - 构建日志重定向到文件后台跑，用轮询看进度（管道 `Select-Object -Last` 会缓冲到结束才输出）。
3. **诚实清单**：交付说明里必须分「已实现 / 仍为模拟 / 未验证」三栏（例如 AI 全是本机规则模拟、语音是随机示例句、提醒开关不注册系统通知、未上真机）。
4. 安装落位：`D:\Apps\<AppName>\` + 桌面快捷方式（WScript.Shell CreateShortcut）+ 图标；Android 签名 keystore 独立存放并写进 README。

---

## 3. 灵感便签（desk-notes）的视觉硬约束（用户反复纠正过）

- **两段式**：「悬浮胶囊工具条（高 40 / 圆角 20）+ 8px 透明缝 + 纸卡（圆角 16）」，浮动态与贴桌面态**共用同一套纯色纸样式**，不按状态分叉 class、不切毛玻璃。
- **全局零 box-shadow、零 inset 白描边、零最外层矩形边框**；用户说「有边框/阴影」时：先按像素采样区分是 CSS 外投影、CSS inset 白描边、DWM 系统边框，还是 Tauri 的 `TAURI_DRAG_RESIZE_BORDERS` 子窗口白边；是 CSS 就全局删掉，不要绕 Win32 修 CSS 问题。
- **圆角同心**：外圆角 8（DWM）+ 壳内边距 8 = 内容圆角 16；内外圆角差 ≤8px，不用 20–22px。
- **贴桌面层纸面 100% 不透明纯色**（没有系统毛玻璃垫底，半透明会透壁纸弄脏纸色），半透明渐变只留给有系统模糊垫底的浮动态。
- 贴桌面裁剪：窗口区域 = 胶囊圆角矩形 ∪ 纸卡圆角矩形（`CreateRectRgn + CombineRgn RGN_OR`），常量用前端上报的 `devicePixelRatio` 而不是窗口 DPI。
- 字体：`Segoe UI Variable` / `Microsoft YaHei UI` 回退栈；强调色朱橙 `#C0562F`（Windows）/ `#B85C38`（App）。
- 状态文案：回收站 30 天可恢复；AI 结果标「AI 草稿 · 请核对」。

---

## 4. 验证方法（不打扰用户）

- **桌面应用验证顺序**：无头浏览器 + 固定尺寸 iframe 量 CSS 几何 → 只读 Win32 查询（GetWindowRect / GetWindowRgnBox / GetPixel）→ 需要看「贴到桌面层」真实观感时，让用户自己确认。
- **禁止**最小化/隐藏/移动/恢复用户打开的前台窗口，禁止模拟鼠标点击被遮挡区域去点自己的窗口——只要用户屏幕上的窗口跳动/消失/失焦，就是接管桌面，立即停。
- **单文件 HTML 自检**：`python3 .../html/scripts/shot.py <file> --only mobile --mobile 393x852 --mobile-shot /tmp/x.png --eval-file check.js`；eval 脚本写成 IIFE 返回 `JSON.stringify(结果)`，断言：控制台 0 错误、`.panel` 隐藏、`phoneW==innerWidth`、`screenH==innerHeight`、记一条保存后卡片数 +1、localStorage 有 key、`__handleBack()` 返回值。
- 桌面视口：`--desktop 1280x800`，断言 `.win` 的宽高等于视口宽高（铺满）且不再被 `fit()` 写 inline 尺寸。
- 常见自查坑：`.r-btn` 与浮动按钮类名撞名；`<button>` 里嵌 `<button>`（卡片改 `div role=button tabindex=0` + keydown Enter/Space）；bash 双引号里写 `$()` 被命令替换（用 `--eval-file`）；Snackbar 隐藏位移用 `translateY(calc(100% + 130px))`；标题自动生成按首句标点切段再截断。

---

## 5. Logo / 品牌图形生成（拒绝固定图形库拼装）

- 用户否定「固定图形库 + 固定色板」拼装（换名字仍出同一批图，模板感重）。
- **生成式做法**：品牌名当原料——取首字（或字母组合）渲染成掩膜 → 用算子做变形（印章、切片、点阵、负形、镜像、描边、重影、阵列、条纹）→ 配色由色相环规则随机推导 → 每个方案带可复现种子 → 配变异度、配色/字体切换、样机（名片/图标/门头/T恤/社媒）与 PNG/海报导出。
- 参考实现：`logo-lab.html`。

---

## 6. 展示站与版权

- 个人作品展示站内不展示 MIT 角标、不设「许可与源码」导航、不放「下载整站源码」按钮；页脚简洁署名「© 2026 XXX」；开源协议与 README 收在 GitHub 仓库层。

---

## 7. 学习与沉淀方法（元能力）

1. **先判性质再动笔**：视觉/组件系统（M3、Fluent 2）、平台指南（HIG）、可用性方法（NN/g）、品牌/流程库（Mobbin）、作品社区（Dribbble、Behance）、组件库（AntD Mobile、Vant、Tailwind）、证据库（Baymard）。一本手册只写一个性质，第 0 节放「边界表 + 最容易搞混的三条线」。
2. **来源**：优先直读官方原文（Apple HIG 路径加 `.md`；Fluent 2 sitemap；M3 用无头浏览器渲染 `main.innerText`；组件库读 GitHub raw 文档；GitHub API 限流就用 raw 路径猜文件）。
3. **抓不到就标「未验证」**：不把搜索索引摘要当原文核对结果。
4. **手册结构固定**：定位 / 事实档案 / 学到什么 / 优点 / 缺点 / 如何应用 / 审美宪章 / 自检清单 / 来源与边界。
5. **配单文件交互 Demo**：边界判断器、违规→修复实验室、滑块、自检清单；纯 CSS/JS 内联、无外部资源；用 html skill 发布并 present_files。
6. **回复口径**：结论先行 → 学到了什么 → 不同点 → 优点与缺点 → 如何应用 → 以后做 App 的审美 → 不搞混的边界表。
7. **写进经验库**：每学完一套写一条 experience，带「何时读 / 先读完整手册 / 硬规则 / 边界 / 踩过的坑 / 可复用产物」。