# Ant Design Mobile 参考手册

> 深读日期：2026-12-29 ｜ 版本：antd-mobile **5.43.0** ｜ 来源：GitHub `ant-design/ant-design-mobile` master（`docs/guide/theming.zh.md`、`src/global/theme-default.less`、43 个组件 `index.zh.md`），官网 mobile.ant.design 为 SPA 外壳，内容与仓库文档同源。
> 定位：**React 移动端组件库**，用 CSS 变量做主题，主打「原子化 + 手势 + 流畅」。

---

## §0 边界表（不要和别的搞混）

| 体系 | 管什么 | 和本手册的关系 |
|---|---|---|
| **Ant Design Mobile** | React 移动端（H5）组件、交互与默认视觉 | 本册 |
| Vant | Vue 3 移动端（H5）组件库 | 同类竞品，见 `vant-reference.md` |
| Tailwind CSS | 原子化样式 + token 框架 | 可与本库配合，但 preflight 要处理，见 `tailwind-tokens-reference.md` |
| Ant Design（桌面） | 中后台 Web 桌面端 | 不是同一个库（组件名相似但包不同） |
| Apple HIG / Fluent 2 / M3 | 平台规范 / 设计系统 | 定「应该长什么样」；AntD Mobile 是「现成实现」 |

---

## §1 官方自述的四个特点

- **Fast**：为苛刻场景优化，零配置就有体积与性能。
- **Customizable**：基于 CSS variables 可靠地改外观 / 做主题。
- **Atomic**：每个组件「不多不少」，只做自己该做的。
- **Fluent**：顺滑手势与细腻动画。

---

## §2 主题 Token（`theme-default.less` 原值，2026-12-29）

### 2.1 用户可覆盖的全局 CSS 变量

| 变量 | 默认值 | 用途 |
|---|---|---|
| `--adm-color-primary` | `#1677ff` | 主色（蚂蚁蓝） |
| `--adm-color-success` | `#00b578` | 成功 |
| `--adm-color-warning` | `#ff8f1f` | 警告 |
| `--adm-color-danger` | `#ff3141` | 危险 |
| `--adm-color-yellow` / `orange` / `wathet` | `#ff9f18` / `#ff6430` / `#e7f1ff` | 辅助色 |
| `--adm-color-text` | `#333333` | 主文字 |
| `--adm-color-text-secondary` | `#666666` | 次文字 |
| `--adm-color-weak` | `#999999` | 弱文字 |
| `--adm-color-light` | `#cccccc` | 更弱 / 占位 |
| `--adm-color-border` | `#eeeeee` | 边框 / 分隔 |
| `--adm-color-box` | `#f5f5f5` | 填充块 |
| `--adm-color-background` | `#ffffff` | 背景 |
| `--adm-color-highlight` | `var(--adm-color-danger)` | 高亮 |
| `--adm-font-size-main` | `var(--adm-font-size-5)` → **13px** | 基准字号 |
| `--adm-font-family` | `-apple-system, blinkmacsystemfont, 'Helvetica Neue', helvetica, segoe ui, arial, roboto, 'PingFang SC', 'miui', 'Hiragino Sans GB', 'Microsoft Yahei', sans-serif` | 字体栈 |

> 注意：`--adm-border-color` 自 **5.14.0 起弃用**，请改用 `--adm-color-border`。

### 2.2 内部尺度变量（不建议直接依赖，用来理解体系）

- 圆角：`--adm-radius-s: 4px` / `--adm-radius-m: 8px` / `--adm-radius-l: 12px`
- 字号阶梯：`--adm-font-size-1..10` = **9 / 10 / 11 / 12 / 13 / 14 / 15 / 16 / 17 / 18 px**（奇数号，基准 5 号 = 13px）

### 2.3 主题覆盖的正确姿势

```css
/* 必须写两个 :root 提高优先级，否则可能被组件库自己的 :root 覆盖 */
:root:root {
  --adm-color-primary: #a062d4;
}
/* 局部主题：挂在任意节点上 */
.purple-theme { --adm-color-primary: #a062d4; }
```

每个组件还有自己的变量，如 Button 的 `--border-radius / --background-color / --text-color`，对应全局变量 `--adm-button-border-radius` 等；Popup 的 `--z-index` 默认 `1000`；CenterPopup `--border-radius` 默认 `8px`、`--max-width: 75vw`、`--min-width: 280px`、`--background-color: #ffffff`。

---

## §3 核心组件规则（按组件文档整理）

| 组件 | 关键 props / 默认 | 设计要点 |
|---|---|---|
| **Button** | `color`: default/primary/success/warning/danger；`fill`: solid/outline/none；`shape`: default/rounded/rectangular；`size`: mini/small/middle/large（默认 middle）；`block`；`loading` 支持 `'auto'`（自动监听 onClick 的 Promise） | 圆角默认 4px；按钮状态由 `color × fill × shape` 三维组合 |
| **Form** | `layout`: vertical(默认)/horizontal；`mode`: default/card；`validateTrigger` 默认 `onChange`；`requiredMarkStyle`: asterisk(默认)/text-required/text-optional/none；`footer`；`validateFields({validateOnly:true})` 静默校验 | 校验时机偏「边填边校验」；卡片表单适合移动端 |
| **Input** | 前后置标签、清除按钮、字数统计、校验态 | — |
| **List** | `mode`: default/card；`header`；CSS 变量控制点击底色、内边框、extra 最大宽 70%、body 字号 17px | 列表项 = 左主右辅 |
| **TabBar** | `safeArea` 默认 false；**组件本身不含 fixed 定位**（FAQ 明确：需配合 Popup 或自行 CSS） | 与很多库不同：布局由业务自己做 |
| **NavBar** | 返回箭头、标题、左右内容、安全区 | 顶部导航 |
| **Dialog** | `actions`（支持二级数组并排多按钮）、`closeOnMaskClick` 默认 false、`closeOnAction` 默认 false；支持指令式 `Dialog.show()` | 遮罩默认点不掉；按钮以 actions 数组声明 |
| **Popup** | `position`: bottom(默认)/top/left/right；`closeOnMaskClick` 默认 false；`closeOnSwipe` 默认 false；`showCloseButton` 默认 false；z-index 1000 | 底层弹层容器；CenterPopup 由 Dialog/Modal 实现 |
| **ActionSheet** | actions 列表 + 取消 + 关闭 | 底部动作面板 |
| **Toast** | **只支持指令式** `Toast.show()`；`duration` 默认 **2000ms**；`position`: top/bottom/center(默认)；`maskClickable` 默认 true；**同一时间只允许一个**，新的挤掉旧的；`Toast.clear()` / `Toast.config()` | 轻量反馈，无需用户操作 |
| **Picker / CascadePicker / DatePicker** | 滚轮选择；**少于 5 个选项建议直接用 Radio 平铺** | 选择器家族统一 API |
| **SearchBar** | `showCancelButton` 默认 false；`clearable` 默认 true；取消后清空 `clearOnCancel` 默认 true | 搜索框自带左侧放大镜、右侧取消 |
| **SwipeAction** | `leftActions` / `rightActions`；`closeOnAction` 默认 true；`closeOnTouchOutside` 默认 true | 滑动露出操作按钮 |
| **PullToRefresh** | PullStatus：`pulling / canRelease / refreshing / complete`；`completeDelay` 默认 500ms | 下拉刷新 |
| **InfiniteScroll** | 触底加载 | 长列表分页 |
| **FloatingBubble** | 可拖拽的悬浮气泡（文档标 Experimental） | 页面边缘常驻入口 |
| **Selector / IndexBar / SideBar / Steps / Badge / Avatar / Tag / Card / NoticeBar / Result / Empty / ErrorBlock / ImageViewer / ProgressBar / Collapse / Grid / Space / Divider** | 常规全量覆盖 | 移动端「一屏一页」常见组件齐全 |

---

## §4 默认视觉画像

- 主色 **#1677ff**，成功 #00b578，警告 #ff8f1f，危险 #ff3141
- 基准字号 **13px**（最小 9px，最大 18px 阶梯），文字 #333 / #666 / #999 / #ccc
- 圆角 4 / 8 / 12，按钮 4px，弹层 8px
- 背景白 + 内容盒 #f5f5f5，边框 #eee
- 整体观感：**紧凑、规整、信息密度偏高、蓝色主操作**；表单默认竖排、卡片模式可选

---

## §5 优缺点

**优点**
- React 移动端最完整的一档：50+ 组件、属性表清晰、`loading="auto"` 等细节贴心
- 全量 CSS 变量，换主题不需要构建配置
- 体积与性能有明确设计目标；`Dialog.show / Toast.show` 指令式 API 省事

**缺点 / 边界**
- **只支持 React**：Vue / uni-app 项目不能直接用（只能借鉴结构）
- 默认风格「蚂蚁蓝 + 紧凑」辨识度高，做品牌需整体换 token
- 部分默认值反直觉：TabBar 不自带 fixed、Popup/Dialog 遮罩默认不可点关闭、Toast 全局只留一个
- 复杂组件（Form/DatePicker）有学习曲线，中文文档组件页以 demo 为主，props 表要自己读

---

## §6 和 Vant 的差异速查

| 项 | Ant Design Mobile | Vant |
|---|---|---|
| 框架 | React | Vue 3 |
| 版本 | 5.43.0 | 4.10.2 |
| 主色 | #1677ff | #1989fa |
| 成功/危险 | #00b578 / #ff3141 | #07c160 / #ee0a24 |
| 基准字号 | 13px | 14px |
| 按钮圆角 | 4px | 4px（medium） |
| 弹层圆角 | 8px（CenterPopup） | 8px（lg）；Popup 默认圆角需 `round` |
| TabBar 定位 | 不含 fixed | 默认 `fixed=true` |
| Toast 默认时长 | 2000ms | 2000ms |
| Dialog 确认按钮默认色 | 主色 | **红色 #ee0a24** |
| 遮罩点击关闭默认 | Popup/Dialog 都 false | Popup 默认 true |

---

## §7 用于你的技术栈

- 项目是 **Vue + uni-app**：AntD Mobile 不能直接用，把它当「React 端的参考答案」；实际落地选 Vant（H5）/ uni-ui（小程序端）。
- 如果另开 React 移动端项目：直接 `npm install antd-mobile`，用 `:root:root` 覆盖 token；与 Tailwind 同用时先解决 preflight 冲突。

## §8 自检（用 AntD Mobile 时）

1. 是否用 `:root:root` 覆盖了主色且没有写 `--adm-border-color`？
2. TabBar 的固定定位、底部安全区是否自己处理了？
3. Dialog/Popup 遮罩点击关闭是否符合业务预期（默认 false）？
4. Toast 是否避免了多实例依赖（全局只显示一个）？
5. Picker 选项 < 5 个是否改用了 Radio？
6. `loading="auto"` 是否用在真正返回 Promise 的 onClick 上？

## §9 来源

- `https://raw.githubusercontent.com/ant-design/ant-design-mobile/master/README.md`
- `docs/guide/theming.zh.md`、`src/global/theme-default.less`
- 组件文档：`src/components/<button|form|input|list|tab-bar|dialog|popup|toast|picker|search-bar|swipe-action|pull-to-refresh|floating-bubble|...>/index.zh.md`（共 43 篇，2026-12-29 抓取）