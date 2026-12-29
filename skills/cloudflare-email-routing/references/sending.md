# 从「只能收」到「能发」：发信通道

Email Routing 是纯入站转发服务，不提供 SMTP 发信。要让 `hello@example.com` 能发出邮件，两条路。

## 两条路径对比

| 维度 | 路径 A：Gmail Send mail as + SMTP 中继 | 路径 B：换成真正的邮箱服务 |
|---|---|---|
| 典型方案 | Gmail「用其他地址发送邮件」+ Brevo / Resend / Mailgun / Amazon SES 的 SMTP | Zoho Mail 免费版、腾讯企业邮箱、Google Workspace、自建 mailcow |
| 成本 | 免费额度起步（各家每日/每月上限不同，量小够用） | 免费版有账号数/域名数限制；付费按人按月；自建要服务器 + 运维 |
| 收件 | 保持现在的 Cloudflare Email Routing 不动 | 通常要换 MX，现有 Email Routing 被替代 |
| 发件身份 | Gmail 里以 `hello@` 发出，回复也走这个地址 | 独立账号，收发一体，有日历/网盘/管理后台 |
| DNS 要改 | 加中继服务商的 SPF include / DKIM / `_dmarc` | MX 换成服务商，SPF/DKIM/DMARC 全换 |
| 适合 | 个人/小产品，偶尔以域名身份回信 | 多成员独立账号、大量事务邮件、要完整邮箱体验 |

## 路径 A 步骤（以 Gmail 为例）

1. 选中继服务商（Brevo / Resend / Mailgun / SES 都提供 SMTP 账号 + API Key + SMTP 服务器/端口/用户名/密码）。注册并完成域名验证。
2. 在 Cloudflare DNS 加该服务商要求的记录，典型为：
   - **SPF**（合并进已有那一条，仍然只能一条）：
     `v=spf1 include:_spf.mx.cloudflare.net include:<relay的include> ~all`
   - **DKIM**：服务商给的 `xxx._domainkey` TXT（或 CNAME）
   - **验证记录**：服务商要求的 TXT/CNAME（如 Brevo 的 `brevo-code`、Resend 的 `_resend` 等，以控制台提示为准）
   - **DMARC**：
     `v=DMARC1; p=none; rua=mailto:yanggatsby@gmail.com`（先 `p=none` 观察，稳定后可 `p=quarantine`）
3. Gmail → 设置 → 查看所有设置 → 账号 → **用其他地址发送邮件** → 添加 `hello@example.com`：
   - 名称：显示给收件人的名字
   - SMTP 服务器 / 端口 / 用户名 / 密码（服务商提供，常见 587 / 465）
4. Gmail 会往 `hello@example.com` 发一封确认信 —— 收件落到 Cloudflare Email Routing 再转回你的 Gmail，点里面链接完成验证。
5. 验收：Gmail 写信时「发件人」下拉能选 `hello@example.com`；给外部邮箱发一封测试，对方看到的 From 是域名地址，SPF/DKIM 通过。

## 路径 B 要点

- 选好服务商后，按其指引删除 Cloudflare 里的 3 条 MX（route1/2/3）和 SPF 中的 `_spf.mx.cloudflare.net`，换成服务商的 MX/SPF/DKIM；Email Routing 会自动变回 Disabled（或手动停用）。
- 之后这套 skill 里的 `check_email_dns.py` 只做参考，MX 校验项会 FAIL（因为已不需要 Cloudflare MX）。

## DMARC 速记

| 值 | 含义 |
|---|---|
| `p=none` | 只观察、不拦截，配合 `rua=mailto:...` 收报告——先从这里开始 |
| `p=quarantine` | 未通过校验的邮件进垃圾箱 |
| `p=reject` | 未通过校验的直接拒收（最强，确认 SPF/DKIM 全绿后再上） |
| `rua=mailto:you@example.com` | 汇总报告接收地址（你已验证的邮箱） |