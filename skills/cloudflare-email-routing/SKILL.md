---
name: cloudflare-email-routing
description: 用 Cloudflare Email Routing 给自有域名搭建免费「自建域名邮箱」（收信转发/别名路由到 Gmail 等已有邮箱）。当用户说「自建域名邮箱」「域名邮箱怎么配」「Cloudflare Email Routing」「把 hello@我的域名 转发到 Gmail」「国内注册的域名能不能接 Cloudflare」「域名邮箱收不到信」「域名邮箱只能收不能发怎么办」时使用。覆盖：注册商改 NS 接入 Cloudflare、DNS 记录（NS/MX/SPF/DKIM/DMARC）写入与核验、目标地址验证、路由规则与 Catch-all 配置（含 Catch-all 默认 Drop 陷阱）、发信通道（Gmail Send mail as + SMTP 中继）、DNS 故障排查，以及 Cloudflare 控制台的浏览器自动化操作要点。
---

# Cloudflare Email Routing · 域名邮箱收信转发

## 0. 先给判断（30 秒）

你要搭的几乎一定不是「自建邮件服务器」，而是 **Cloudflare Email Routing 收信转发**：`hello@你的域名` 对外是品牌地址，实际落进你已有的 Gmail / QQ 邮箱。零成本、零服务器、零运维。

- **能做什么**：收信 → 按规则转发到已验证的目标邮箱；别名无限建（`support@`、`hr@`…）；Catch-all 兜底任意前缀；免费；国内注册的域名（腾讯云/阿里云/其他）**可以**接，只要能把域名的 NS 改成 Cloudflare；与 ICP 备案无关。
- **不能做什么**：不能发信（回复/发通知要另配发信通道，见 Phase 7）；不存邮件（Cloudflare 只中转，不留副本，没有网页邮箱/独立账号/密码）；不能当真正的 `user@域名` 登录邮箱。
- **何时别用它**：要给多名成员开独立邮箱账号、要收发一体+日历网盘、要批量事务邮件 → 直接上 Zoho Mail / 腾讯企业邮箱 / Google Workspace / mailcow。
- **核心风险**：Catch-all 打开后默认动作是 **Drop（丢信）**，不改成 `Send to an email` 会悄悄吞邮件；SPF 只能有一条，冲突会失效；旧服务商 MX 必须清干净，否则收信被分流。

架构与数据流：

```
发件人 ──①查 MX──▶ route1/2/3.mx.cloudflare.net（Cloudflare 收下）
                        │②查 Routing rules / Catch-all
                        ▼
                 Send to an email ─▶ 目标邮箱（已验证的 Gmail 等）
                        │
           Gmail 用你 DNS 里的 SPF / DKIM / DMARC 判断是否进垃圾箱
```

需要带在身上的 DNS 记录：

| 记录 | 类型 | 值 |
|---|---|---|
| `@` | MX | `route1.mx.cloudflare.net` 优先级 3；`route2…` 51；`route3…` 82 |
| `@` | TXT | `v=spf1 include:_spf.mx.cloudflare.net ~all` |
| `cf2024-1._domainkey` | TXT | `v=DKIM1; h=sha256; k=rsa; p=<公钥>` |
| `@` / `www` / 子域 | A | 原来指向网站的记录（迁 NS 时一并搬，**先核对再继续**） |
| `_dmarc`（可选） | TXT | `v=DMARC1; p=none; rua=mailto:<你的邮箱>` |

---

## 1. 前置信息清单（开工前收集，缺什么问什么）

1. **域名**：例如 `gatsbyzz.site`。
2. **注册商与谁有权改 NS**：腾讯云 / 阿里云 / Cloudflare Registrar / 其它；登录方式是密码、微信扫码还是用户手工。
3. **目标收件邮箱**：要转发到哪个邮箱（如 `yanggatsby@gmail.com`），用户能否打开它点验证链接。
4. **要建哪些别名**：至少一个（如 `hello@`），是否要 Catch-all。
5. **现状检查**（用脚本 + DNS 查，别问用户）：
   ```bash
   python3 <skill>/scripts/check_email_dns.py <domain>
   ```
   关注：当前 NS 是否已是 Cloudflare、是否已有其它服务商的 MX（如 `mxbiz1.qq.com` / `mx1.qiye.aliyun.com`）、SPF 是否已存在。
6. **DNSSEC**：注册商/DNSPod 侧如果开了 DNSSEC，改 NS 前必须关掉并等 DS 记录消失，否则解析会被全世界拒。
7. **Cloudflare 账号登录态**：浏览器是否登录；没有就让用户登一次（Google 登录通常最省事）。

---

## 2. 标准流程（6 个阶段，每阶段有验收标准）

> 页面名称按 Cloudflare 英文界面写，中文界面为对照译名。

### Phase 0 · 预检与备份

- 记录现有 DNS 关键记录（A/CNAME/TXT/MX），特别是网站指向（如 `@ / www / resume` → 服务器 IP）。迁 NS 它们必须跟着搬进 Cloudflare，否则网站会挂。
- 检查是否有旧邮箱服务商的 MX / SPF / `_dmarc` / DKIM 记录；**要么删除，要么合并**（SPF 只能有一条）。
- 若注册商开了 DNSSEC → 关闭并等待 DS 失效。
- 验收：手上有一张「必须保留的记录」清单。

### Phase 1 · 域名接入 Cloudflare（改 NS）

1. 浏览器登录 `dash.cloudflare.com` → **Add a domain / Onboard a domain** → 输入域名 → 选 **Free** 计划。
2. Cloudflare 自动扫描现有 DNS 记录 → **逐条核对**（尤其 A 记录 IP、代理状态建议选 **DNS only / 仅 DNS** 避免动到现有 HTTPS 证书）→ 继续。
3. 页面给出两个专属 NS，形如 `xxx.ns.cloudflare.com` / `yyy.ns.cloudflare.com`，**以页面实际给的为准，不同账号不同**。
4. 去注册商把域名的 NS 改成这两个（各家路径见 `references/cloudflare-console-walkthrough.md`；腾讯云：`cloud.tencent.com` → 域名与网站 / DNSPod → 域名 → DNS 修改 → 自定义 DNS → 填两条 NS → 保存）。
5. 回 Cloudflare 点 **Check nameservers / Done**，等状态从 Pending 变 **Active**（通常几分钟到 24h；实际常见 5–30 分钟）。
6. 验收（任选其一，用脚本最省事）：
   ```bash
   python3 <skill>/scripts/check_email_dns.py <domain>   # NS 项 PASS
   ```
   或 DoH 单查：
   ```bash
   curl -s "https://dns.alidns.com/resolve?name=<domain>&type=NS"
   ```
   ⚠️ 递归 DNS 有缓存：刚改完可能仍返回旧 NS，隔几分钟再查；权威判断以「上线后 MX 已变成 Cloudflare 记录」为准。

> **改 NS 的影响**（用户会问）：域名解析从此归 Cloudflare 管；网站 A 记录必须已跟着引进，否则会解析不到；NS 切换期间可能有短暂波动；DNS 免费计划仍可用 HTTPS(CDN)/基础防护等 Cloudflare 特性，但不强制用。

### Phase 2 · 开启 Email Routing

1. Cloudflare zone → 左侧 **Email / 电子邮件** → **Email Routing / 电子邮件路由** → **Get started / 开始使用**。
2. Onboarding 向导会自动检测并建议写入 **MX（route1/2/3）+ SPF TXT + DKIM TXT** → 点 **Add records and enable / 添加记录并启用**。
   - 若提示冲突（已有 MX/SPF）→ 回 DNS → Records 手动删掉旧 MX、把旧 SPF 合并进新 SPF，再重跑向导。
   - 向导有时只写入部分记录，**以最终 DNS 实际结果为准**。
3. 验收：Email Routing 概览页域名状态 **Enabled**；Cloudflare DNS 的 Records 页应有至少 9 条记录（原 A 记录 + 3 MX + 1 SPF + 1 DKIM + 原有 TXT 等）；再跑一次核验脚本，MX/SPF/DKIM 三项全 PASS。
4. 顺带留意一条历史遗留 `_dnsauth` TXT（早期验证用），留着无害，想干净可删。

### Phase 3 · 验证目标邮箱（Destination address）

1. Email Routing → **Destination addresses / 目标地址** → 输入目标邮箱 → **Add address / 添加地址**。
2. Cloudflare 发验证邮件到该邮箱（标题含 Cloudflare 验证 / "Verify your email address"）→ 用户去收件箱点链接（看垃圾箱）。
3. 验收：目标地址列表状态显示 **Verified**；未验证的地址在建规则时选不到/不可用。
4. 没收到：在列表里对地址点 **Resend verification email**；换 Gmail 而不是企业 QQ 邮箱通常更省事。

### Phase 4 · 建路由规则（Routing rule）

1. Email Routing → **Routing rules / 路由规则** → **Create routing rule / 创建路由规则**。
2. 弹窗表单：
   - **Email pattern** = 前缀（如 `hello`）
   - **domain** = 你的域名（多域名时下拉选）
   - **Action** = `Send to an email`
   - **Destination** = 选已验证的目标邮箱（下拉可能先出现 disabled、无文本的占位项 = **异步加载中**，等 1–3 秒重读，或收起再展开一次，直到出现带邮箱名的 listitem）
   - **Save** 变可点 → 保存。
3. 验收：规则列表出现 `hello@<域名>` → 目标邮箱，状态 **Active**，开关是开着的。
4. 其它别名：重复第 2 步即可；「Send to a Worker」适合程序化处理邮件（本 skill 不展开）。

### Phase 5 · Catch-all（按需，默认建议开且指向同一邮箱）

1. Routing rules 页最顶端固定行 **Catch-all**，默认 **Disabled**，动作是 **Drop**。
2. 若需要（任意 `xxx@域名` 都收）：点 **Actions for Catch-all**（三个点）→ **Edit** → **Action** 选 **Send to an email** → **Destination** 选已验证邮箱 → **Save**；再把开关打开（或直接打开开关后编辑）。
3. ⛔ **最大陷阱**：直接点开关会把 Catch-all **Active + Drop** 打开——所有未命中具体规则的邮件被**静默丢弃**。凡是打开 Catch-all，必须确认列表行显示的是 **目标邮箱地址**，不是 **Drop**。
4. 不想要通配收信：保持 Disabled 即可（更少垃圾邮件）。
5. 验收：Catch-all 行显示 `目标邮箱` + `Active`。

### Phase 6 · 验收（DNS + 真实发信）

1. DNS 层（脚本自动，退出码 0 表示核心项全过）：
   ```bash
   python3 <skill>/scripts/check_email_dns.py <domain> [--dkim-selector cf2024-1] [--json]
   ```
   期望：NS PASS / MX PASS / SPF PASS / DKIM PASS；DMARC 未配是 WARN（不影响收信）。
2. 真实投递：让用户用**另一个邮箱**（QQ/163/手机邮件 App 都行）给 `hello@<域名>` 和任一随机前缀（若开了 Catch-all）各发一封；去目标 Gmail 收件箱查，**第一封记得看垃圾邮件并点「不是垃圾邮件」**（这是以后不进垃圾箱的关键信号）。
3. 让用户确认收到即可收尾；若 2 分钟没到，检查：规则是否 Active、目标是否 Verified、垃圾箱、MX 是否真生效、旧 MX 是否残留。

### Phase 7 ·（可选）要「也能发」→ 见 `references/sending.md`

- 路径 A（推荐，降到零成本）：**Gmail「Send mail as」+ 第三方 SMTP 中继**（Brevo / Resend / Mailgun / Amazon SES 免费额度起步），在 Cloudflare DNS 补该服务商的 SPF include + DKIM + `_dmarc`。
- 路径 B：换真正的邮箱服务（Zoho / 腾讯企业邮 / mailcow），会替换掉现有 Email Routing 的 MX。
- 判断标准：只是「以域名身份回信/偶尔发邮件」→ 路径 A；多成员独立账号或批量事务邮件 → 路径 B / 邮件 API。

---

## 3. 交付给用户的说明模板（收尾时直接套）

1. **一句结论**：邮箱已配好，`<别名>@<域名>` 与任意前缀（若开 Catch-all）都会转进 `<目标邮箱>`。
2. **当前配置表**：Email Routing Enabled / 目标邮箱 Verified / 规则 Active / Catch-all 状态 / DNS 记录已生效（脚本 PASS 作证）。
3. **只需一步验证**：从另一个邮箱给 `<别名>@<域名>` 发测试信 → 去 Gmail 收件箱（垃圾箱）查看。
4. **硬边界**：只能收不能发；不存邮件；Catch-all 有垃圾邮件风险；要发信需配 SMTP 中继（是否继续由用户定）。
5. **后续可加**：想加别名直接给前缀。

---

## 4. 常见故障速查（完整版见 `references/troubleshooting.md`）

| 现象 | 最可能原因 | 处置 |
|---|---|---|
| 改完 NS 状态一直 Pending | 只改了一条 NS / 注册商 DNSSEC 未关 / 缓存 | 两条 NS 都核对、关 DNSSEC、等 TTL |
| 域名打不开、网站挂了 | 迁 NS 时 A/CNAME 没跟着搬或代理状态没设对 | 补记录、先设 DNS only |
| 排除了全部 MX 但收不到信 | 旧服务商 MX 残留分流 / 规则未 Active | 删旧 MX；把规则开关打开 |
| 开完 Catch-all 邮件全没了 | Catch-all 处于 **Drop** 状态 | Edit 改为 Send to an email |
| 建规则时 Destination 下拉空/不可点 | 选项异步加载中 / 目标未 Verified | 等 1–3 秒重读；先完成验证 |
| 收信进了垃圾箱 | SPF 多条 / DKIM 缺失 / 发件人侧问题 / 首封新地址 | 跑核验脚本；Gmail 标「不是垃圾邮件」 |
| 验证邮件收不到 | 在垃圾箱 / 企业邮箱拦截 | 页面点 Resend；换 Gmail |
| 控制台白屏/404/一直 Loading | Cloudflare SPA 刷新丢路由 | 从域名列表或 tab 点进去；刷新；重登 |
| Cloudflare 登录卡 Turnstile 循环 | 非常用 IP/自动化特征 | 换到已登录 Google 的本机 Chrome，或用户手工登录 |

---

## 5. 操作通道

- **优先用浏览器自动化直接做**（用户偏好：能做完就别让他手点）。Dashboard 自动化可用的动作、锁定屏幕/无前台焦点下的替代路径、多标签页 AX 树切片等，见 `references/browser-automation.md`。
- **需要用户出手的只有三件事**：注册商侧改 NS（若自动化不可行或需扫码登录）、点目标邮箱验证链接、发一封外部测试信。一次说清，别来回问。
- **DNS 验证**：国内网络环境优先 `https://dns.alidns.com/resolve?name=...&type=...`（alidns DoH）；`dns.google` / Cloudflare DoH 在部分环境不通（自测若超时/503 直接忽略）。

---

## 6. 文件导航

- `scripts/check_email_dns.py` — 一键核验 NS/MX/SPF/DKIM/DMARC 是否满足 Cloudflare Email Routing（纯 DNS，DoH，无需 API key）。
- `references/cloudflare-console-walkthrough.md` — 控制台逐屏路径、注册商改 NS 路径（腾讯云为例）、记录清单、发信通道（Gmail send-as / 中继 / DMARC 模板）。
- `references/troubleshooting.md` — 故障与边界条件详细排查表。
- `references/browser-automation.md` — 用 `omni_device_use`/gcu 驱动本机 Chrome 操作 Cloudflare 的可行路径和踩坑记录。
- `references/sending.md` — 从「只能收」到「能发」：两条路径对比与配置步骤。