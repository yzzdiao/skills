# Tailwind CSS v4 设计令牌参考手册

> 深读日期：2026-12-29 ｜ 文档版本：Tailwind CSS **v4.3**（tailwindcss.com/docs，直读 13 个文档页）｜ 定位：**原子化 CSS 框架 + 以 `@theme` 为中心的 design token 系统**。
> 一句话：Tailwind 不是组件库，它是「把间距、字号、圆角、阴影、颜色、响应式统一成 token」的那一层；页面只允许用 token 拼，不允许每页自由写样式。

---

## §0 边界表

| 体系 | 管什么 | 和本手册的关系 |
|---|---|---|
| **Tailwind CSS** | 原子类 + token 变量 + 状态/响应式变体 | 本册 |
| Ant Design Mobile / Vant | 现成移动端组件（自带样式与 token） | 组件库的 CSS 与 Tailwind 并存时要处理 **Preflight 冲突** 与分层 |
| Fluent 2 / M3 tokens | 设计系统的 token 语义（alias/role） | Tailwind 是**实现载体**；语义命名（primary/surface/danger）由你定义 |
| CSS 变量 / W3C Design Tokens | 通用标准 | Tailwind `@theme` 会把 token 编译成 CSS 变量 + 工具类 |

---

## §1 v4 的核心变化：CSS-first 配置

v4 不再以 `tailwind.config.js` 为中心，直接在 CSS 里写：

```css
@import "tailwindcss";

@theme {
  --font-display: "Satoshi", sans-serif;
  --breakpoint-3xl: 120rem;
  --color-avocado-500: oklch(0.72 0.19 140);
  --spacing: 0.25rem;
}
```

- `@theme` 里的每个变量会自动生成**对应的工具类**（`font-display`、`3xl:*`、`bg-avocado-500`）并输出为普通 CSS 变量，可在任意值或内联样式里 `var(--color-avocado-500)`。
- 想彻底禁用默认主题只用自定义 token：`@theme { --*: initial; ... }`（全局命名空间置 `initial`）。
- `@theme inline`：当 token 引用其它变量、需要把值内联到工具类里时用；`@theme static`：始终输出变量、不摇树。

### 命名空间 → 工具类 / 变体 对照

| 命名空间 | 生成的工具类或变体 |
|---|---|
| `--color-*` | `bg-*` `text-*` `border-*` `fill-*` `stroke-*` 等 |
| `--font-*` | `font-sans` 等字体族 |
| `--text-*` | `text-xs` … 字号（可带 `--text-xl--line-height`） |
| `--font-weight-*` | `font-thin` … `font-black` |
| `--tracking-*` / `--leading-*` | `tracking-wide` / `leading-tight` |
| `--breakpoint-*` | `sm:*` `md:*` 响应式变体 |
| `--container-*` | `@sm:*` 容器查询变体 + `max-w-md` 等 |
| `--spacing-*` | `px-4` `max-h-16` `size-*` 等间距/尺寸 |
| `--radius-*` | `rounded-sm` … |
| `--shadow-*` / `--inset-shadow-*` / `--drop-shadow-*` | `shadow-md` / `inset-shadow-xs` / `drop-shadow-md` |
| `--blur-*` / `--perspective-*` / `--zoom-*` / `--aspect-*` | `blur-md` / `perspective-near` / `zoom-compact` / `aspect-video` |
| `--ease-*` / `--animate-*` | `ease-out` / `animate-spin` |

---

## §2 默认主题 Token（v4 默认值，来自 docs/theme）

### 2.1 间距与断点

- `--spacing: 0.25rem`（**4px 基准**），间距工具类是动态乘出来的：`mt-17` 等价 `calc(var(--spacing) * 17)`；CSS 里可用 `--spacing(4)` 函数。
- 断点：`sm 40rem(640px)` · `md 48rem(768px)` · `lg 64rem(1024px)` · `xl 80rem(1280px)` · `2xl 96rem(1536px)`；移动优先（`md:*` = `@media (width >= 48rem)`）。
- 容器尺寸：`--container-3xs 16rem` … `7xl 80rem`。

### 2.2 字号（含行高）

| Token | 字号 | 行高 |
|---|---|---|
| `text-xs` | 0.75rem (12px) | `calc(1/0.75)` ≈ 16px |
| `text-sm` | 0.875rem (14px) | 20px |
| `text-base` | 1rem (16px) | `calc(1.5/1)` = 24px |
| `text-lg` | 1.125rem (18px) | 28px |
| `text-xl` | 1.25rem (20px) | 28px |
| `text-2xl` | 1.5rem (24px) | 32px |
| `text-3xl` | 1.875rem (30px) | 36px |
| `text-4xl` … `text-9xl` | 2.25 / 3 / 3.75 / 4.5 / 6 / 8 rem | 各自配 |
| 字重 | `thin 100` … `black 900`（normal 400、medium 500、semibold 600、bold 700） | — |
| 字距 | `tighter -0.05em` · `tight -0.025em` · `normal 0` · `wide 0.025em` · `wider 0.05em` · `widest 0.1em` | — |
| 行高 | `tight 1.25` · `snug 1.375` · `normal 1.5` · `relaxed 1.625` · `loose 2` | — |

单行改行高：`text-sm/6`。

### 2.3 圆角 / 阴影（v4 重命名后的档位）

- 圆角：`radius-xs 0.125rem` · `sm 0.25rem(4px)` · `md 0.375rem(6px)` · `lg 0.5rem(8px)` · `xl 0.75rem(12px)` · `2xl 1rem` · `3xl 1.5rem` · `4xl 2rem`
- 阴影：`shadow-2xs 0 1px rgb(0 0 0/.05)` · `xs 0 1px 2px` · `sm 0 1px 3px,0 1px 2px -1px` · `md 0 4px 6px -1px,0 2px 4px -2px` · `lg 0 10px 15px -3px,0 4px 6px -4px` · `xl 0 20px 25px -5px,0 8px 10px -6px` · `2xl 0 25px 50px -12px`
- 颜色：默认色板每个色系 **11 档**（`50` 最浅 → `950` 最深），v4 用 **oklch** 定义（覆盖更广的 P3 色域）；透明度修饰 `bg-sky-500/50`。
- 字体族默认：`--font-sans`（`ui-sans-serif, system-ui, sans-serif, "Apple Color Emoji"…`）、`--font-serif`、`--font-mono`（`ui-monospace, SFMono-Regular, Menlo…`）。

### 2.4 指令与函数速查（docs/functions-and-directives）

| 指令/函数 | 用途 |
|---|---|
| `@theme` | 定义 token → 生成工具类与 CSS 变量 |
| `@utility` | 自定义工具类，**支持 `hover:`、`lg:` 等变体** |
| `@custom-variant` | 自定义变体（如 `@custom-variant dark (&:where(.dark, .dark *));`） |
| `@apply` | 在自定义 CSS 里内联工具类 |
| `@reference` | 在 Vue/Svelte `<style>` 或 CSS Modules 里用 `@apply` 时引入主题 |
| `--alpha(color / 50%)` | 给颜色变量调透明度（编译成 `color-mix`） |
| `--spacing(4)` | 按间距 token 生成尺寸（`calc(var(--spacing) * 4)`） |

---

## §3 状态与响应式（v4 默认能力）

- **状态变体**：`hover:` `focus:` `focus-visible:` `active:` `disabled:` `first:` `last:` `odd:` `even:` `before:` `after:` `placeholder:` `file:` `open:` 等。
- **组合变体**：`group-hover:*`（父态）、`peer-checked:*`（兄态）、`aria-expanded:*`、`data-[state=open]:*`、`has-[>img]:*`、`supports-[display:grid]:*`。
- **动效偏好**：`motion-safe:*` / `motion-reduce:*`；打印 `print:*`；强制颜色 `forced-colors:*`。
- **深色模式**：默认跟随 `prefers-color-scheme`；要用 class 切换就写
  `@custom-variant dark (&:where(.dark, .dark *));`；用 data 属性则
  `@custom-variant dark (&:where([data-theme=dark], [data-theme=dark] *));`；三态（亮/暗/跟随系统）用 `window.matchMedia()` + `localStorage`。
- **响应式**：移动优先 `sm:` → `2xl:`；支持任意变体（如 `max-md:`、`min-[900px]:`）与容器查询 `@container` + `@sm:*`。
- **任意值**：`bg-[#316ff6]`、`grid-cols-[1fr_500px_2fr]`、`w-(--my-var)`；优先用 token，必要时才用任意值。

---

## §4 和组件库一起用：Preflight 冲突与处理

`@import "tailwindcss"` 会带上 **Preflight**（base 层重置：去掉所有 margin、标题/段落继承、按钮背景变透明、列表去符号等）。与 Ant Design Mobile / Vant 同用时：

- 组件库自己的样式必须晚于 Preflight（放在 `components` 层或更高层），否则按钮/列表会被重置。
- 要彻底关闭 Preflight（集成进已有项目时最稳）：**按部分引入**
  ```css
  @layer theme, base, components, utilities;
  @import "tailwindcss/theme.css" layer(theme);
  @import "tailwindcss/utilities.css" layer(utilities);
  /* 不引入 preflight.css；组件库样式放 base/components 层 */
  ```
  （`@import "tailwindcss/preflight.css" layer(base);` 想吃回重置时再加。）
- Vant / AntD Mobile 都有 CSS 变量：**不要让 Tailwind 抢它们的组件内部样式**，Tailwind 只负责布局、间距、字色与自研组件；把组件库的主色同步到 `@theme` 里（如 `--color-brand: var(--van-primary-color)` 或直接写同值），保持一套视觉。

---

## §5 移动端 Design Tokens 起手模板（可直接抄）

```css
@import "tailwindcss";

@theme {
  /* 颜色：语义命名，值对齐你选的组件库 */
  --color-bg: #f7f8fa;
  --color-surface: #ffffff;
  --color-text: #323233;
  --color-text-2: #969799;
  --color-text-3: #c8c9cc;
  --color-border: #ebedf0;
  --color-brand: #1989fa;
  --color-brand-pressed: #0570db;
  --color-success: #07c160;
  --color-warning: #ff976a;
  --color-danger: #ee0a24;

  /* 圆角：三档 + 胶囊 */
  --radius-sm: 4px;
  --radius-md: 8px;
  --radius-lg: 12px;
  --radius-full: 999px;

  /* 字号（移动端 12/14/16/20/28） */
  --text-caption: 12px;
  --text-caption--line-height: 18px;
  --text-body: 14px;
  --text-body--line-height: 20px;
  --text-title: 16px;
  --text-title--line-height: 22px;
  --text-headline: 20px;
  --text-headline--line-height: 28px;

  /* 阴影：只留 2 档，别每页发明 */
  --shadow-card: 0 1px 3px rgb(0 0 0 / 0.08);
  --shadow-overlay: 0 12px 32px rgb(0 0 0 / 0.16);

  /* 触控下限：用 size-11 = 44px */
  --spacing: 0.25rem;
}
```

约束：**页面里只出现 token 对应的类**（`bg-surface` `text-text-2` `rounded-md` `shadow-card` `p-4` `gap-3` `size-11`），不出现 `bg-[#f7f8fa]` 这类硬编码（除非临时验证）。

---

## §6 优缺点

**优点**
- Token 与工具类一体：改 `@theme` 一处，全站跟着变；v4 直接生成 CSS 变量，能喂给组件库和内联样式
- 状态、响应式、暗色、容器查询、ARIA/data 变体齐全，减少手写 CSS
- 动态间距（4px 乘数）、oklch 宽色域、CSS-first 配置
- 产物按需生成，体积可控

**缺点 / 边界**
- 模板里 class 长、可读性差，复杂组件仍要抽组件或 `@utility`
- **Preflight 会和 AntD Mobile / Vant 抢基础样式**，必须分层或关闭 Preflight
- 不是组件库：Dialog/Toast/表单校验/下拉刷新这些得靠组件库或自己写
- v4 有重命名（`shadow-sm → shadow-xs`、`outline-none → outline-hidden`、`ring` 默认 3px 等），老项目迁移要过 upgrade guide
- 小程序（uni-app）不能直接用标准 Tailwind，需要 `weapp-tailwindcss` 等适配方案（生态方案，未在官方文档验证）

---

## §7 自检（用 Tailwind 时）

1. 颜色/间距/圆角/阴影/字号是否全部来自 `@theme` token，而不是任意值？
2. 是否定义了语义色（bg/surface/text/border/brand/success/warning/danger），而不是到处 `blue-500`？
3. 是否只有一个间距基准（`--spacing: 0.25rem`）且移动端触控 ≥ `size-11`（44px）？
4. 深色模式是否用 `@custom-variant dark` 明确策略（class 或 data 属性）？
5. 与组件库同用时，Preflight 是否分层或关闭，组件库样式是否没被重置？
6. hover 效果是否配了 `motion-safe:`，且触屏端不依赖 hover 才能操作？
7. 响应式是否移动优先（先写基础样式再 `sm:/md:`）？
8. 升级 v4 是否检查了 shadow/radius/blur 重命名与 `outline-hidden`？

## §8 来源

- `https://tailwindcss.com/docs/theme`、`/docs/colors`、`/docs/font-family`、`/docs/styling-with-utility-classes`、`/docs/hover-focus-and-other-states`、`/docs/responsive-design`、`/docs/dark-mode`、`/docs/preflight`、`/docs/functions-and-directives`、`/docs/upgrade-guide`、`/docs/adding-custom-styles`、`/docs/detecting-classes-in-source-files`、`/docs/installation`（文档版本 v4.3，2026-12-29 抓取）