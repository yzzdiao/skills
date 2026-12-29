# 排错手册 · 网络层 vs 认证层

## 快速分层

| 现象 | 层 | 说明 |
|---|---|---|
| `Connection timed out` / 端口探测超时 | 网络层 | 还没走到密钥，先查防火墙 |
| `Connection refused` | 网络层 | 端口没服务监听，或安全组把包丢回 RST |
| `Permission denied (publickey,password)` | 认证层 | TCP 通了，服务器拒绝这把公钥 |
| `Host key verification failed` | 主机指纹 | 换过机器/IP 重用；确认无误后 `ssh-keygen -R <IP>` |
| `REMOTE HOST IDENTIFICATION HAS CHANGED` | 同上 | 先确认不是中间人，再删 known_hosts 里旧条目 |

---

## ① 网络层：端口不通

依次查（用户侧经 OrcaTerm AI 执行的，写成自然语言）：

1. 腾讯云控制台 → 实例 → 防火墙 / 安全组：确认入站放行 `22`（以及 80/443），来源 `0.0.0.0/0` 或按需限制。
2. 服务器上：`ufw status`（应见 22 放行）；`ss -tlnp | grep :22`（sshd 在监听）。
3. `systemctl status ssh`（未跑则 `systemctl restart ssh`）。
4. 换手机热点再测一次，排除本地网络/云电脑出口问题。
5. 端口不是 22 时，sshd 配置的 `Port` 与防火墙必须同时改。

> 若用 `nc -zv` 成功但 `ssh` 失败，说明是认证层，不要继续查防火墙。

---

## ② 认证层：Permission denied (publickey,password)

四项按顺序核对（这是当时真实踩过的坑）：

1. **账号对不对**：OrcaTerm 以 `root` 登录，公钥就必须写 `/root/.ssh/authorized_keys`；以 `ubuntu` 登录就写 `/home/ubuntu/.ssh/authorized_keys`。两边都要和 `ssh <user>@IP` 的 user 一致。
2. **权限对不对**：`.ssh` 必须 `700`；`authorized_keys` 必须 `600`；属主必须是对应账号（`root:root` 或 `ubuntu:ubuntu`）。`~/.ssh` 或家目录组写权限会让 sshd 直接忽略 authorized_keys。
3. **sshd 配置**：`PubkeyAuthentication yes`；`PermitRootLogin prohibit-password`（允许公钥，不允许密码）或 `yes`；注意有没有 `Match` 段把设置覆盖掉；`AllowUsers`/`DenyUsers` 是否限制了账号。
4. **生效**：改完必须 `systemctl reload sshd`（不是重启也行，但必须重载）。另外腾讯云控制台「绑定密钥」「重置实例」会**整段重写** `authorized_keys`，之前手加的公钥会被冲掉——重查文件里那行还在不在。

**自查命令**（服务器侧，经 OrcaTerm）：

```bash
grep -n "tencent_deploy\|doubao-agent" /root/.ssh/authorized_keys
ls -ld /root/.ssh; ls -l /root/.ssh/authorized_keys
sshd -t && grep -Ei "^\s*(PubkeyAuthentication|PermitRootLogin|AllowUsers)" /etc/ssh/sshd_config /etc/ssh/sshd_config.d/* 2>/dev/null
```

**重发公钥的自然语言指令（给 OrcaTerm AI）**：

> 把「<公钥那一行>」追加写入 /root/.ssh/authorized_keys（已存在就跳过），设置 chmod 700 /root/.ssh、chmod 600 /root/.ssh/authorized_keys、chown -R root:root /root/.ssh，确认 PubkeyAuthentication 是 yes 且没有冲突的 Match 段，最后 systemctl reload sshd。

---

## ③ 主机指纹

```bash
ssh-keygen -R 43.143.27.77          # 清理旧指纹
ssh -i ~/.ssh/tencent_deploy -o StrictHostKeyChecking=accept-new root@43.143.27.77 'hostname'
```

---

## ④ 延长排错

```bash
ssh -vvv -i ~/.ssh/tencent_deploy root@43.143.27.77 'hostname' 2>&1 | grep -Ei "Offering public key|Authentications that can continue|Server accepts key|denied"
```

- 没出现 `Offering public key` → 本机没读到私钥（权限/路径）。
- 出现 `Offering` 但被继续要求认证 → 服务器侧不认这把公钥，回到第 ② 节。