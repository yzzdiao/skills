# Cloudflare 控制台逐屏路径备忘

> 界面名称为英文 + 中文对照；Cloudflare 经常改版，路径以侧边栏「Email / 电子邮件」入口为准。

## 1. 接入域名（Add a domain）

1. `https://dash.cloudflare.com/` → 首页 **Add a domain / 添加域**。
2. 输入根域（`example.com`，不带 `www`）→ 选 **Free** → 扫描 DNS。
3. **Review DNS records**：保留所有指向现有网站的 A/AAAA/CNAME（迁移后要核对 IP 一致）；代理状态选 **DNS only / 仅 DNS**（灰云）最稳，避免 HTTPS 证书/回源变动。
4. 记录 Cloudflare 分配的两个 NS（形如 `carla.ns.cloudflare.com` / `elliott.ns.cloudflare.com`；每个账号/域名不同）。
5. 等状态 **Active**。

## 2. 注册商改 NS 的路径

### 腾讯云（DNSPod）—— 本次实际用到的
- 网页 `cloud.tencent.com` → 登录（主账号或扫码）→ **域名与网站 / DNSPod** → 域名列表找到该域名 → **DNS 修改** → **自定义 DNS** → 填两条 Cloudflare NS → 保存。
- 顺手：在该页面/「DNSSEC」处确认 **DNSSEC 为关闭**。
- 旧 NS 通常是 `xxx.dnspod.net`（免费版两条）；改完一般几分钟~数小时全球生效。

### 阿里云
- 阿里云控制台 → 域名 → 域名列表 → 管理 → DNS 修改 → 使用自定义 DNS → 填 Cloudflare NS。

### 其它
- Cloudflare Registrar：直接在 Cloudflare 购买/转入的域名无需改 NS。
- 通用原则：找到「Nameservers / 自定义 DNS」把两条默认值替换为 Cloudflare 给的两条。

## 3. 开启 Email Routing（Onboarding）

- zone 页 → 左侧 **Email / 电子邮件** → **Email Routing / 电子邮件路由** → **Get started / 开始使用** → 系统检测域名记录 → **Add records and enable**。
- 自动写入：3 条 MX（route1/2/3，优先级 3/51/82）、SPF TXT（`v=spf1 include:_spf.mx.cloudflare.net ~all`）、DKIM TXT（`cf2024-1._domainkey`）。
- 已存在旧 MX 或旧 SPF 时向导会报冲突：回 **DNS → Records** 删除旧 MX、把旧 SPF 的 include 合并进一条 SPF，再完成向导。
- 完成后概览页 `gatsbyzz.site` 行状态 **Enabled**，DNS Records 总数约 9 条（3 A + 3 MX + 2 TXT + 旧记录）。

## 4. 目标地址（Destination addresses）

- 路径：Email Routing → **Destination addresses** → 输入邮箱 → **Add address**。
- 验证邮件由 Cloudflare 发出，主题通常为 "Verify your email address" / 「验证您的电子邮件地址」，链接形如 `https://dash.cloudflare.com/.../verify?...`。
- 状态变 **Verified** 才算可用；未验证时可点 **Resend verification email** 重发。
- 同一个账号下目标地址跨 zone 共享，最多 200 个。

## 5. 路由规则（Routing rules）

- 路径：Routing rules → **Create routing rule**（弹窗标题同）。
- 字段：Email pattern（自定义地址前缀 / 或表达式）、Select a domain（多域名下拉）、Action（`Send to an email` / `Send to a Worker` / `Drop`）、Destination（下拉选已验证地址）。
- 三条动作含义：`Send to an email` 转发；`Send to a Worker` 交给 Workers 脚本处理；`Drop` 直接丢弃（不转发）。
- 规则列表每行有三点菜单：**Edit / Disable / Delete**；开关列显示 Active/Disabled。
- 命中优先级：精确规则 > Catch-all；规则之间按地址精确匹配，不按顺序。

## 6. Catch-all

- Routing rules 页顶部固定行 `Pinned to top  Catch-all`；**默认 Disabled 且动作 = Drop**。
- 正确开启姿势：三点菜单 → **Edit** → Action 改 **Send to an email** → Destination 选已验证邮箱 → **Save**（此时行会显示邮箱地址）→ 开关拨到 Active。
- ⚠️ 若先点了开关再编辑：中间那段窗口期是 Active+Drop，未匹配信会被静默丢弃——发现后立刻 Edit 修正即可。
- 想收信范围可控就别开（垃圾邮件会少很多）。

## 7. DNS 记录速查（Cloudflare DNS 页应见到的）

| 类型 | 名称 | 内容 | 代理 |
|---|---|---|---|
| A | `@` | 原网站 IP | DNS only |
| A | `www` / 其他子域 | 原网站 IP | DNS only |
| MX | `@` | `route1.mx.cloudflare.net` priority 3 | — |
| MX | `@` | `route2.mx.cloudflare.net` priority 51 | — |
| MX | `@` | `route3.mx.cloudflare.net` priority 82 | — |
| TXT | `@` | `v=spf1 include:_spf.mx.cloudflare.net ~all` | — |
| TXT | `cf2024-1._domainkey` | `v=DKIM1; h=sha256; k=rsa; p=MIIBIjAN…`（约 400 字符） | — |
| TXT（可选） | `_dmarc` | `v=DMARC1; p=none; rua=mailto:<邮箱>` | — |

## 8. 页面 URL 速查（账号 ID / zone ID 不同，仅示意）

- zone Email Routing 概览：`https://dash.cloudflare.com/<account>/email-service/routing/<zone>/overview`
- 路由规则：`.../email-service/routing/<zone>/routing-rules`
- 目标地址：`.../email-service/routing/destination-addresses`
- 该路由 SPA 有一个坑：直接在新标签打开或刷新 zone 内深链可能返回 **404 Page not found** 或长时间 "Loading dashboard…" → 从 `.../email-service/routing` 列表页点域名进。

## 9. 官方文档

- Email Routing 概览：`https://developers.cloudflare.com/email-routing/`
- DMARC 指南：`https://developers.cloudflare.com/dmarc-management/`（免费 DMARC Management 不在本 skill 范围，可手动加 TXT）