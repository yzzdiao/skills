---
name: tencent-cloud-ssh
description: 让云电脑（Agent 所在 Linux 机器）通过 SSH 免密登录用户的腾讯云/云服务器并远程部署。当用户说「连一下我的云服务器」「SSH 登录服务器」「登进腾讯云」「把公钥加到服务器」「配置免密登录」「帮我部署到服务器」「服务器上执行命令」「OrcaTerm 写入公钥」或提供 IP + 账号 + 端口希望接管机器时使用。覆盖：生成专用 ed25519 部署密钥、把公钥写成一条可直接粘给 OrcaTerm AI 的自然语言指令、网络层/认证层分层预检、Permission denied (publickey) 排查、首次登录体检、后续 ssh/scp 远程部署。
---

# tencent-cloud-ssh · 云服务器 SSH 免密接入

## 0. 先给判断（30 秒）

把「我（云电脑）连上用户的服务器」拆成两件事，别混在一起查：

1. **网络层**：这个 IP 的 22 端口通不通（超时/拒绝 = 防火墙、安全组、sshd 没监听）。
2. **认证层**：端口通了，服务器认不认我手里的私钥（`Permission denied (publickey,password)` = 公钥没写到对的地方、权限不对、账号不对、PubkeyAuthentication 关了）。

推荐路线：**云电脑生成专用密钥 → 用户把公钥那段自然语言粘给 OrcaTerm AI → 网络预检 → 公钥登录 → 体检 → 接管**。
不要一上来让用户给密码（会把密码写进对话，还会踩 sshpass 不可用、交互确认的坑）。

---

## 1. 前置信息清单（缺什么问什么）

| 要什么 | 例 | 说明 |
|---|---|---|
| 公网 IP | `43.143.27.77` | 腾讯云控制台实例页可见 |
| 登录账号 | `root` / `ubuntu` | **决定公钥写哪个 authorized_keys**，最重要 |
| SSH 端口 | `22` | |
| 用户侧通道 | 腾讯云控制台 **OrcaTerm**（网页终端） | 用户能把一条自然语言指令贴给 OrcaTerm AI 执行 |
| 是否已有密钥 | `~/.ssh/tencent_deploy` | 有就复用，别覆盖 |

**本机已有配置（先查再说）**：
- 部署密钥：`~/.ssh/tencent_deploy`（私钥，600）+ `~/.ssh/tencent_deploy.pub`
- 目标：`root@43.143.27.77:22`（Ubuntu 24.04，宿主机名 `VM-0-16-ubuntu`）
- 一键预检脚本：`bash <skill>/scripts/ssh_preflight.sh <IP> [user] [port] [key]`

---

## 2. 标准流程

### Phase 0 · 预检与生成密钥（云电脑侧）

```bash
# 已存在就跳过，不要覆盖：私钥一换，服务器上的公钥就全作废
test -f ~/.ssh/tencent_deploy || ssh-keygen -t ed25519 -N "" -C "doubao-agent@vm" -f ~/.ssh/tencent_deploy
chmod 600 ~/.ssh/tencent_deploy
cat ~/.ssh/tencent_deploy.pub        # 只把这一行交出去
```

**红线**：私钥永不出云电脑；只给 `.pub` 那一行，绝不在对话里回显或索要私钥/密码。

### Phase 1 · 让用户把公钥写进服务器（只给自然语言）

按用户偏好，用户侧只发**可直接粘贴给 OrcaTerm AI 的自然语言**，不要写成让用户手敲的 shell：

> 把「`<~/.ssh/tencent_deploy.pub 的那一行>`」这一行写入 `/root/.ssh/authorized_keys`（不在末尾就追加，已有就跳过），然后设置 chmod 700 /root/.ssh、chmod 600 /root/.ssh/authorized_keys、chown -R root:root /root/.ssh，确认 /etc/ssh/sshd_config 里 PubkeyAuthentication 是 yes 且没有冲突的 Match 段，最后 systemctl reload sshd。

- 账号不是 root 时，把上面所有路径/属主换成 `/home/<user>/.ssh/...` 与 `<user>:<user>`（**最常见的翻车就是 OrcaTerm 以 root 登录，却把公钥写给 ubuntu，或反过来**）。
- 用 `>>` 追加，别用 `>` 覆盖已有公钥。

### Phase 2 · 网络层预检（先测端口，再谈密钥）

```bash
timeout 5 bash -c '</dev/tcp/43.143.27.77/22' && echo PORT_OPEN || echo PORT_CLOSED
# 或
nc -zv 43.143.27.77 22
```

- `PORT_OPEN` / `succeeded` → 进 Phase 3。
- 超时/拒绝 → 查：腾讯云控制台「防火墙」入站 22、服务器 `ufw status`、`ss -tlnp | grep :22`、`systemctl status ssh`、换手机热点排除本地出口问题。

### Phase 3 · 认证层登录测试

```bash
ssh -i ~/.ssh/tencent_deploy -o BatchMode=yes -o ConnectTimeout=8 \
    -o StrictHostKeyChecking=accept-new root@43.143.27.77 'hostname; id -un'
```

- 返回 `VM-0-16-ubuntu` + `root` → 成功，进 Phase 4。
- `Permission denied (publickey,password)` → 网络已通，按 `references/troubleshooting.md` 的认证层四项逐条查。

### Phase 4 · 首次登录体检（摸清现状再动手）

```bash
ssh -i ~/.ssh/tencent_deploy root@43.143.27.77 '
  cat /etc/os-release | head -2; free -h; swapon --show; df -h /; timedatectl | head -3;
  docker ps 2>/dev/null | head; nginx -t 2>&1 | tail -2; ufw status 2>/dev/null | head -8;
  ss -tlnp | grep -E ":(22|80|443)\b"'
```

记录：系统版本、内存/swap、磁盘、时区（应 Asia/Shanghai）、Docker 容器状态、Nginx 站点、ufw 放行 22/80/443。

### Phase 5 · 日常接管

- 远程命令：`ssh -i ~/.ssh/tencent_deploy root@43.143.27.77 '...'`（多条命令合并成一次调用，减少往返）
- 上传文件：`scp -i ~/.ssh/tencent_deploy 本地文件 root@43.143.27.77:/路径`，或 `tar -C 目录 -cf - . | ssh -i ... root@IP 'tar -xf - -C /路径'`
- 长任务：`tmux new -d -s deploy '...'` 或 `nohup ... &`；改 Nginx 前先备份到 `/root/nginx-backups/`，改完 `nginx -t && systemctl reload nginx`。

---

## 3. 验收标准

- [ ] `~/.ssh/tencent_deploy` 权限 600，`.pub` 一行已发给用户
- [ ] `PORT_OPEN`
- [ ] `ssh ... 'hostname; id -un'` 返回主机名与目标账号，无交互提示
- [ ] 体检输出已拿到（系统/内存/盘/时区/Docker/Nginx/ufw）

---

## 4. 安全与红线

- 不让用户在对话里贴私钥或密码；不用 sshpass 硬扛交互。
- 只给 `.pub`，不要用 `cat` 把私钥打印出来。
- 不覆盖已有密钥（`ssh-keygen` 前先 `test -f`）。
- 收紧安全项（关密码登录、PermitRootLogin prohibit-password、fail2ban、禁用 root 密码）**必须先经用户确认**，别擅自锁门把自己或用户关在外面。
- 云控制台「绑定密钥」「重置实例」会整段重写 `authorized_keys`，之后需复查公钥是否还在。

---

## 5. 脚本与参考

- `scripts/ssh_preflight.sh <IP> [user] [port] [key]` — 一次输出：密钥检查 → 端口探测 → 登录测试 → 体检摘要。
- `references/troubleshooting.md` — 网络层/认证层症状、根因对照表与逐条修复指令（发给 OrcaTerm 的自然语言版）。
- `assets/ssh-flow.html` — 全流程图解（1080px 宽、暖色卡片风，用 Chromium 截图为 PNG）。