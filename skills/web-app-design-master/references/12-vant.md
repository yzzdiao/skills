# Vant 参考手册

> 深读日期：2026-12-29 ｜ 版本：vant **4.10.2**（peer: vue ^3.0.0）｜ 来源：GitHub `youzan/vant` main（`packages/vant/src/<组件>/README.zh-CN.md`、`style/css-variables.less`、`style/README.zh-CN.md`、`config-provider/README.zh-CN.md`，共抓 52 篇）。官网 `vant-ui.github.io` 本次探测返回 503（SPA），内容与仓库文档同源。
> 定位：**Vue 3 移动端（H5）组件库**，有赞出品；国内电商 / 工具 / 表单场景事实标准之一。

---

## §0 边界表

| 体系 | 管什么 | 和本手册的关系 |
|---|---|---|
| **Vant** | Vue 3 移动端 H5 组件、交互与默认视觉 | 本册 |
| Ant Design Mobile | React 移动端 | 同类竞品，见 `antd-mobile-reference.md` |
| Tailwind CSS | 原子化 CSS + token | 可配合，preflight 要处理 |
| uni-app / 小程序 | 跨端框架 | **Vant 是 H5 组件库，不是小程序组件库**；小程序端需用 uni-ui / uView 等 |
| Apple HIG / Fluent 2 | 平台规范 | 定方向；Vant 是现成件 |

---

## §1 全局 CSS 变量（`style/css-variables.less` 原值）

### 1.1 色彩

| 变量 | 默认值 |
|---|---|
| `--van-gray-1 … gray-8` | `#f7f8fa` `#f2f3f5` `#ebedf0` `#dcdee0` `#c8c9cc` `#969799` `#646566` `#323233` |
| `--van-red` / `blue` / `green` | `#ee0a24` / `#1989fa` / `#07c160`（微信绿） |
| `--van-orange` / `orange-dark` / `orange-light` | `#ff976a` / `#ed6a0c` / `#fffbe8` |
| `--van-gradient-red` / `orange` | `linear-gradient(to right, #ff6034, #ee0a24)` / `linear-gradient(to right, #ffd01e, #ff8917)` |
| `--van-primary-color` | `var(--van-blue)` |
| `--van-success-color` | `var(--van-green)` |
| `--van-danger-color` | `var(--van-red)` |
| `--van-warning-color` | `var(--van-orange)` |
| `--van-text-color` / `-2` / `-3` | `var(--van-gray-8)` / `var(--van-gray-6)` / `var(--van-gray-5)` |
| `--van-active-color` / `--van-active-opacity` / `--van-disabled-opacity` | `var(--van-gray-2)` / `0.6` / `0.5` |
| `--van-background` / `-2` / `-3` | `var(--van-gray-1)` / `var(--van-white)` / `var(--van-white)` |
| `--van-border-color` / `--van-border-width` | `var(--van-gray-3)` / `1px` |

### 1.2 间距 / 字体 / 动画 / 圆角

| 类别 | 变量与值 |
|---|---|
| Padding | `base 4px` · `xs 8` · `sm 12` · `md 16` · `lg 24` · `xl 32` |
| 字重 | `--van-font-bold: 600` |
| 字号 / 行高 | `xs 10/14` · `sm 12/18` · `md 14/20`（基准） · `lg 16/22` |
| 基础字体 | `-apple-system, BlinkMacSystemFont, 'Helvetica Neue', Helvetica, Segoe UI, Arial, Roboto, 'PingFang SC', 'miui', 'Hiragino Sans GB', 'Microsoft Yahei', sans-serif` |
| 价格字体 | `avenir-heavy, 'PingFang SC', helvetica neue, arial, sans-serif` |
| 动画 | `duration-base 0.3s` · `duration-fast 0.2s` · `ease-out` · `ease-in` |
| 圆角 | `sm 2px` · `md 4px` · `lg 8px` · `max 999px` |

### 1.3 深色模式（`.van-theme-dark`）

`--van-text-color: #f5f5f5`、`text-color-2: #707070`、`text-color-3: #4d4d4d`、`border-color: #3a3a3c`、`active-color: #3a3a3c`、`background: #000`、`background-2: #1c1c1e`、`background-3: #37363b`。
> 注意：开启 `ConfigProvider theme="dark"` 只影响 Vant 组件的 UI，**不会改全局 body 文字和背景**，需要自己加 `.van-theme-dark body { color:#f5f5f5; background:#000 }`。

---

## §2 主题定制（三种方式）

1. **CSS 覆盖**：`:root:root { --van-button-primary-background: red; }`（必须双 `:root` 提优先级）。
2. **ConfigProvider `theme-vars`**：在根节点包 `<van-config-provider :theme-vars="themeVars">`；camelCase 自动转 `--van-*`（`rateIconFullColor` → `--van-rate-icon-full-color`；`buttonPrimaryBackground` → `--van-button-primary-background`）。
3. **作用域**：`theme-vars-scope` 默认挂在组件根节点只影响子树；设为 `global` 写到 HTML 根上。
4. 深色：`<van-config-provider theme="dark">`，可动态绑定 `:theme` 切换。

### 内置样式类（`style/README.zh-CN.md`）

- 省略：`van-ellipsis`（一行）、`van-multi-ellipsis--l2 / l3`
- 1px 边框（Retina hairline）：`van-hairline--top / bottom / left / right / top-bottom / surround`
- 安全区：`van-safe-area-top` / `van-safe-area-bottom`

---

## §3 核心组件规则（README 原文提炼）

| 组件 | 关键 API / 默认值 | 要点 |
|---|---|---|
| **Button** | `type`: default/primary/success/warning/danger；`size`: large/small/mini（默认 normal）；`plain`、`square`、`round`、`hairline`（0.5px 边框）、`block`、`icon`、`loading` / `loading-text` / `loading-type`（默认 circular，可选 spinner）；`color` 支持渐变色 | 五种语义色 + 朴素/细边框/圆角/方形开关 |
| **Cell / CellGroup** | `CellGroup inset` 变圆角卡片样式（≥3.1.0） | 列表的基本单元，左 title 右 value，可带 label 描述 |
| **Field** | `label`、`type`（支持原生 type + `digit`）、`rules`、`error` / `error-message`；`clearable` **默认 false**（≠ AntD Mobile 的 true）；`show-word-limit` 配 `maxlength` | 必须配 Form 使用校验 |
| **Form** | `label-width` 默认 `6.2em`；`show-error` 默认 **false**；`show-error-message` 默认 true；`validate-trigger` 可配；错误文案可直接给 message 或函数 | 校验不通过默认只在下方出文案，不标红输入框（要 `show-error`） |
| **List** | 滚动触底加载：`v-model:loading`、`finished`、`v-model:error`、`error-text`（点击重新触发 load）、`finished-text` | 无限加载标准件 |
| **NavBar** | 标题、左右插槽、返回箭头、占位 | 顶部导航 |
| **Tabbar** | `v-model`、**`fixed` 默认 true**、`border` 默认 true、`active-color` 默认 `#1989fa`、`inactive-color` 默认 `#7d7e80`、`safe-area-inset-bottom`（fixed 时默认开启）、`placeholder`、`before-change` 返回 false/Promise 可拦截切换 | 自带固定定位与徽标 dot/badge |
| **Dialog** | 组件式 + 函数式：`showDialog`（默认带确认按钮）、`showConfirmDialog`（确认+取消）；`messageAlign` 默认 center；**`confirmButtonColor` 默认 `#ee0a24`（红色）**；`showCancelButton` 默认 false；`beforeClose` 可拦关闭 | 确认按钮默认红色是记忆点，做品牌要改 |
| **Popup** | `v-model:show`、`position`: center(默认)/top/bottom/right/left、`overlay` 默认 true、`round` 默认 false、`close-on-click-overlay` 默认 true、`duration` 默认 0.3s、`before-close`、`close-on-popstate` | 默认点遮罩可关（与 AntD Mobile 相反） |
| **ActionSheet** | 底部弹起动作面板，带取消按钮 | — |
| **Toast** | `showToast` / `showLoadingToast` / `showSuccessToast` / `showFailToast`；`position`: middle(默认)/top/bottom；`duration` 默认 **2000ms**；`loadingType` 默认 circular；`overlay` 默认 false | 页中黑色半透明提示 |
| **Search** | `show-action` 默认 false；`clearable` 默认 true；`left-icon` 默认 search；`error` / `error-message` | 搜索输入 |
| **SwipeCell** | 左右滑动露出操作按钮 | 列表删除/置顶 |
| **PullRefresh** | 下拉刷新，配 List 使用 | — |
| **Uploader** | 图片/文件上传预览与进度；**不含上传接口逻辑**，要自己接；`max-count` 等 | — |
| **FloatingBubble** | 悬浮气泡，需 **vant ≥ 4.6.0** | — |
| **DropdownMenu / Calendar / Cascader / Area / Picker / DatePicker / Sticky / Skeleton / Empty / IndexBar / Sidebar / Steps / Progress / Badge / ImagePreview / CountDown / Rate / Slider / ConfigProvider 等** | 常规全量 | 组件总数 70+，移动端电商/工具场景覆盖最全 |

---

## §4 默认视觉画像

- 主色 **#1989fa**，成功 #07c160，危险/确认 **#ee0a24**，警告 #ff976a
- 基准字号 **14px**（10 / 12 / 14 / 16），主文字 #323233，次文字 #969799
- 间距 4 / 8 / 12 / 16 / 24 / 32（16px 最常用）
- 圆角 2 / 4 / 8 / 999（按钮 4、弹层 8）
- 观感：**微信/电商风**、Cell 列表 + 底部 Tabbar + 红色价格/危险；比 AntD Mobile 更「消费级」

---

## §5 优缺点

**优点**
- Vue 3 生态第一梯队，中文文档 + 示例齐全；70+ 组件一次装齐
- API 命名极稳定（`van-` 前缀、CSS 变量全开放、`show*Dialog/show*Toast` 函数式）
- 电商/上传/日历/下拉菜单/索引栏等场景件齐全；`fixed` Tabbar、安全区默认处理舒服
- 内置 hairline、ellipsis、safe-area 工具类

**缺点 / 边界**
- **仅 Vue 3 + H5**：Vue 2 要用 Vant 3；**不支持小程序原生**，uni-app 小程序端不能当组件库
- 默认皮肤太有辨识度（#1989fa、红色确认键），品牌化必须整包换 token
- 一些默认值与直觉相反：Field `clearable` 默认 false、Form `show-error` 默认 false、Popup `round` 默认 false、Dialog 确认按钮红色
- 深色模式不处理全局 body，要自己补
- 官网直连本次 503，文档以 GitHub 仓库为准

---

## §6 用 Vant 的自检

1. 主色 / 危险色是否通过 `:root:root` 或 `ConfigProvider theme-vars` 换过？
2. 用了 `showConfirmDialog` 的地方，红色确认键是否符合语义（删除才红，普通确认用主色）？
3. 需要标红输入框的表单项是否加了 `show-error`？
4. 需要清除按钮的 Field 是否加了 `clearable`？
5. 需要圆角的底部弹层 Popup 是否加了 `round`？
6. 深色模式是否补了 `.van-theme-dark body` 的全局背景/文字？
7. Tabbar 的 `safe-area-inset-bottom` 与 `placeholder` 是否按页面结构需要配好？
8. 小程序端是否误用了 Vant（应改用 uni-ui / uView 等）？

## §7 来源

- `https://raw.githubusercontent.com/youzan/vant/main/packages/vant/package.json`（4.10.2）
- `packages/vant/src/style/css-variables.less`、`style/README.zh-CN.md`、`config-provider/README.zh-CN.md`
- 组件文档 52 篇：`packages/vant/src/<组件>/README.zh-CN.md`（2026-12-29 抓取）