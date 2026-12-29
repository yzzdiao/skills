# 故障排查与边界条件

## A. DNS / 解析层

| 现象 | 原因 | 处置 |
|---|---|---|
| Cloudflare 一直 Pending | 只改了一条 NS；注册商把 NS 托管在 DNSPod 且有锁；DNSSEC 开启 | 逐条比对注册商页面两条 NS 与 Cloudflare 给的完全一致；关闭 DNSSEC 等待 DS 过期；24h 内正常 |
| 查 NS 仍是旧 DNSPod | 递归缓存（TTL 可能 86400） | 换权威/换个 DoH 端点再看；实际以 MX 已指向 `*.mx.cloudflare.net` 为准 |
| 改 NS 后网站打不开 | 原 A/CNAME 记录没迁全，或代理（橙云）导致证书/回源问题 | Cloudflare DNS 补齐原记录；代理先改 **DNS only** |
| 加了 MX 但收不到信 | 旧服务商 MX 仍在（如 `mxbiz1.qq.com`、`mxbiz2.qq.com`、`mx1.qiye.aliyun.com`、`aspmx.l.google.com`）分流 | 在 Cloudflare DNS 删掉所有非 Cloudflare MX；跑 `check_email_dns.py` 确认无 extra MX |
| SPF 多条 / 校验失败 | 旧 SPF（如腾讯企业邮 `include:spf.mail.qq.com`）与新 SPF 并存 | 合并成一条：`v=spf1 include:_spf.mx.cloudflare.net <其它 include> ~all`；保留一条 |
| 原有其它 TXT 验证记录（`_dnsauth` 等） | 历史遗留 | 不影响；可留可删 |

## B. 控制台层

| 现象 | 原因 | 处置 |
|---|---|---|
| 打开 zone 深链 404 / 无限 Loading | Cloudflare Dashboard 是 SPA，深链刷新会丢路由 | 从 `https://dash.cloudflare.com/<account>/email-service/routing` 列表点域名进入；或刷新重试 |
| 控制台被踢回 `/login` | 新窗口/新会话丢 cookie | 点 **Continue as `<google账号>` using Google**（Google 登录态还在浏览器里） |
| 登录页一直 Turnstile 验证循环 | 云电脑/数据中心 IP 或自动化指纹 | 换到已登录 Google 的本机 Chrome；或请用户手工登一次 |
| 「Create routing rule」弹窗里 **Destination** 下拉是 3 个 disabled、无文字的 listitem | 下拉选项异步请求中/尚未加载完 | 等 1–3 秒重新 getState；收起再展开；实在不行关弹窗重开。出现 `listitem "目标邮箱"` 后再选 |
| Destination 里没有目标邮箱 | 目标地址未验证 / 还没有添加 | 去 Destination addresses 添加并让用户点验证邮件链接，状态变 Verified |
| 找不到 Catch-all 入口 | 它固定钉在 Routing rules 列表最顶部，不是 tab | Routing rules 页顶部 `Pinned to top Catch-all` 行，三点菜单 → Edit |
| 开了 Catch-all 以后任意前缀的信都没有了 | Catch-all 是 **Active + Drop** | Edit → Action `Send to an email` → 选目标 → Save；核对列表行显示邮箱地址 |
| Gmail 网页版一直「正在加载...」 | Gmail 网页版在部分网络/窗口下加载极慢 | 不依赖网页版，让用户手机 Gmail App 或别的设备点验证链接/看测试信 |

## C. 投递与垃圾箱

| 现象 | 原因 | 处置 |
|---|---|---|
| 首次测试信进 Gmail 垃圾箱 | 新转发域名、首封、发件人侧 SPF/DKIM 不佳 | 属正常；在垃圾箱里点「不是垃圾邮件」，以后转正常；配 DMARC 更好 |
| 经 Gmail 登录的账号收不到外部信 | 极少见：Gmail 侧过滤规则 | 检查 Gmail 的「过滤器/屏蔽地址」；用 Gmail 搜索 `to:hello@<域名>` 或 `deliveredto:` 找 |
| 附件、大邮件被丢 | Cloudflare Email Routing 对邮件大小有限制（约 25MB 级，具体以文档为准） | 超大附件别走域名转发 |
| 发给 `A@域名` 和 `a@域名` | 邮箱地址不区分大小写 | 规则按前缀字面匹配，大写规则需另外建 / 或用 Catch-all |

## D. 能力边界（对用户必须讲清）

1. **只能收不能发**：Email Routing 是入站转发；发信要另配通道（见 `sending.md`）。
2. **不存邮件**：没有收件箱、没有网页端、没有独立账号密码；删了目标邮箱里的信就没了。
3. **不是邮件服务器**：不涉及 Postfix/Dovecot/反垃圾；垃圾邮件控制完全依赖 Cloudflare 基础过滤 + 目标邮箱（Gmail）的过滤。
4. **Catch-all 的代价**：任何随机前缀都会转进你的 Gmail，垃圾邮件概率升高；对外只留固定别名时建议关掉。
5. **和目标邮箱绑定**：目标 Gmail 的配额、封禁、改密都会影响收信。
6. **验证链接一次性**：目标地址验证链接别外泄；目标邮箱改动要重新验证。

## E. 一次完整成功的验收清单（照着打勾）

- [ ] `check_email_dns.py <domain>` 退出码 0（NS/MX/SPF/DKIM PASS；DMARC 可 WARN）
- [ ] Email Routing 概览页状态 **Enabled**
- [ ] Destination address 状态 **Verified**
- [ ] Routing rules 里有 `<别名>@<域名>` → 目标邮箱，**Active**
- [ ] Catch-all：要么 Disabled，要么显示「目标邮箱 + Active」（**绝不能是 Drop**）
- [ ] 用户从外部邮箱发测试信 → 目标 Gmail 收到（垃圾箱也算，标非垃圾）