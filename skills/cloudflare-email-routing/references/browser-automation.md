# 操作通道：浏览器自动化 & Cloudflare API

## 0. 通道选择

| 通道 | 适用 | 优缺点 |
|---|---|---|
| 用户手工点 | 用户主动说「教我怎么弄/我自己来」 | 最稳，但要来回；只给分步指引即可 |
| 浏览器自动化（gcu 驱动桌面 Chrome） | 用户说「你弄吧，要什么我帮你登」 | 实测可行；需已登录 Google 的 Chrome；Cloudflare 有 Turnstile 风控 |
| Cloudflare API + Token | 用户能提供 API Token | 最可靠可重放；本 skill 未带脚本，可按下方 curl 手写 |
| 云电脑（vm）内置浏览器 | ✗ | 本次在 vm 上撞 Cloudflare Turnstile 无限循环，**不要再走这条** |

> 本次成功路径：用户本机 Windows 的 Chrome（已登录 `yanggatsby@gmail.com` 的 Google 账号）里，通过 gcu 用 UIA 动作操作 `dash.cloudflare.com`。注意 gcu 操作的是 **Windows 客户端环境**（`client:582478:…`）的桌面，不是 vm；若当前在 vm，需 `manage_environment(switch)` 到该环境。

## 1. 未登录时的重新登录

- 若用 `chrome.exe <url>` 在现有 Chrome 进程里新开 tab 时被踢到 `/login`：
  - 读 AX 找到按钮 `Continue as <你的 Google 账号> using Google` → `performSecondaryAction(idx, 'invoke')`；
  - URL 变 `/login/google?oidcJwt=…` 后自动进 dashboard。
- 若完全没有 Google 登录态 → 让用户手工登一次（cookie 会留在本机 Chrome 里）。

## 2. 打开正确的页面

- Dashboard 是 SPA：
  - 直接对 `.../email-service/routing/<zone>/overview` 深链刷新 → **404 Page not found** 或长时间 "Loading dashboard…"；
  - 可靠路径：打开 `https://dash.cloudflare.com/<account>/email-service/routing` → 点域名行超链接 → 进入 zone 的 Email Routing → 点 `Overview / Routing rules / Destination addresses` 这些 `tabitem`。
- 标签页会越开越多（Gmail、DNS、多个 Email Routing 页混在一起）。**每次操作前先确认当前要动的 tab 在 AX 树里的段落**，用 `window "<弹窗名>"` 或 `document "<页面标题>"` 做切片锚点，避免误点其它 tab。

## 3. 锁定屏幕 / 无前台焦点时的动作白名单（本次实测）

Windows 会话为锁屏（WTS_LOCKED）状态时：

- ❌ `click / pressKey / typeText / scroll` → `DESKTOP_PREPARATION_FAILED` 或 `bring_window_to_top failed`
- ✅ `chromeApp.getState({emit:false, disableDiffing:true})` → 读 AX 文本
- ✅ `chromeApp.getState({screenshot:true})` → 截屏（截的是当前活动 tab）
- ✅ `chromeApp.performSecondaryAction(idx, 'invoke')` → 按钮/超链接/menuitem 点击
- ✅ `chromeApp.performSecondaryAction(idx, 'select')` → listitem / tabitem 选中
- ✅ `chromeApp.performSecondaryAction(idx, 'expand' | 'collapse' | 'toggle')` → combobox / switch
- ✅ `chromeApp.setValue(idx, value)` → 输入框（不聚焦，但能触发 React onChange 让 Save 按钮可用）

从命令行动态开 tab：PowerShell `& "C:\Program Files\Google\Chrome\Application\chrome.exe" "<url>"`。

## 4. 本次踩过的交互细节

1. **弹窗是 `window "<标题>"` 节点**：Create routing rule / Edit catch-all rule 滚动时 AX 里其它 tab 的内容夹在中间，读内容要 `slice(i, i+40)` 截断。
2. **combobox 展开后的 listitem 可能先 disabled 且无文本**（异步加载占位）。做法：`expand` → 等 1–3 秒 → 重新 `getState` → 找 `listitem "<目标邮箱>"` → `select`。若仍没有，收起再展开或关弹窗重开。
3. **Save 按钮 disabled 的判断**：AX 行里出现 `disabled` 字样即不可点；选了 Destination 后该字样消失 → 再 `invoke`。
4. **保存后弹窗消失 ≠ 成功**：要重新 `getState` 并找规则列表中 `dataitem "hello@<域名>"` + `dataitem "Enable hello@<域名> Active"` + 相邻 `dataitem "<目标邮箱>"`。
5. **Catch-all 行**：`dataitem "Pinned to top Catch-all"` 之后紧跟 action 值（Drop / 邮箱）+ 状态（`Enable Catch-all Active` / `Disabled`）。判断是否误设靠这一行。
6. gcu 偶发 `CONTEXT_CLOSED` / `CU_PREPARATION_FAILED: Another Computer Use task or desktop transition is in progress` / `Another GCU CU execution is active` → 等 30 秒左右自动恢复，最多重试 2 次。

## 5. Cloudflare API 替代方案（有 Token 时最稳）

在 `dash.cloudflare.com/profile/api-tokens` 创建 Token，权限至少：
- `Zone → Email Routing Rules → Edit`
- `Zone → Zone → Read`（可选，找 zone_id）
- 若要管 MX/SPF/DKIM：`Zone → DNS → Edit`

常用端点（`X-Auth-Token: <token>`）：

```bash
# 查 zone_id
curl -s "https://api.cloudflare.com/client/v4/zones?name=example.com" -H "X-Auth-Token: $CF_TOKEN"

# 查目标地址 / 添加目标地址
curl -s "https://api.cloudflare.com/client/v4/accounts/$ACCOUNT/email/routing/addresses" -H "X-Auth-Token: $CF_TOKEN"
curl -s -X POST "https://api.cloudflare.com/client/v4/accounts/$ACCOUNT/email/routing/addresses" \
  -H "X-Auth-Token: $CF_TOKEN" -H "Content-Type: application/json" \
  -d '{"email":"you@gmail.com"}'

# 启用 Email Routing / 建规则 / 设 Catch-all
curl -s -X POST "https://api.cloudflare.com/client/v4/zones/$ZONE/email/routing/enable" -H "X-Auth-Token: $CF_TOKEN"
curl -s -X POST "https://api.cloudflare.com/client/v4/zones/$ZONE/email/routing/rules" \
  -H "X-Auth-Token: $CF_TOKEN" -H "Content-Type: application/json" -d '{
    "matchers":[{"type":"literal","field":"to","value":"hello@example.com"}],
    "actions":[{"type":"forward","value":["you@gmail.com"]}],
    "enabled":true
  }'
curl -s "https://api.cloudflare.com/client/v4/zones/$ZONE/email/routing/rules/catch_all" -H "X-Auth-Token: $CF_TOKEN"
# 设 Catch-all（注意 actions 必须是 forward，不能留 drop）
curl -s -X PUT "https://api.cloudflare.com/client/v4/zones/$ZONE/email/routing/rules/catch_all" \
  -H "X-Auth-Token: $CF_TOKEN" -H "Content-Type: application/json" \
  -d '{"actions":[{"type":"forward","value":["you@gmail.com"]}],"matchers":[{"type":"all"}],"enabled":true}'
```

（以上 API 结构为 Cloudflare 公开 v4 文档口径，未在本 skill 创建流程中实测；用前先 GET 一次看返回结构再对 PUT/POST 做小改。）