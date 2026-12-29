#!/usr/bin/env bash
# SSH 免密接入预检：密钥 -> 端口 -> 登录 -> 体检
# 用法: bash ssh_preflight.sh <IP> [user] [port] [key]
set -u
IP="${1:-43.143.27.77}"
USER_NAME="${2:-root}"
PORT="${3:-22}"
KEY="${4:-$HOME/.ssh/tencent_deploy}"

echo "== 1) 密钥检查 =="
if [ -f "$KEY" ] && [ -f "$KEY.pub" ]; then
  perm=$(stat -c %a "$KEY" 2>/dev/null || echo "?")
  echo "密钥存在: $KEY (权限 $perm)"
  echo "公钥: $(cat "$KEY.pub")"
  [ "$perm" != "600" ] && echo "⚠ 私钥权限不是 600，执行: chmod 600 $KEY"
else
  echo "✗ 没有密钥。生成: ssh-keygen -t ed25519 -N \"\" -C \"doubao-agent@vm\" -f $KEY"
  exit 1
fi

echo "== 2) 网络层：端口 $IP:$PORT =="
if timeout 5 bash -c "</dev/tcp/$IP/$PORT" 2>/dev/null; then
  echo "✓ PORT_OPEN（网络层通）"
else
  echo "✗ PORT_CLOSED/超时 → 查腾讯云防火墙入站 $PORT、服务器 ufw、sshd 是否监听"
  exit 2
fi

echo "== 3) 认证层：公钥登录 =="
if out=$(ssh -i "$KEY" -p "$PORT" -o BatchMode=yes -o ConnectTimeout=8 \
         -o StrictHostKeyChecking=accept-new "$USER_NAME@$IP" 'hostname; id -un' 2>&1); then
  echo "✓ 免密登录成功:"
  echo "$out" | sed 's/^/   /'
else
  echo "✗ 登录失败:"
  echo "$out" | sed 's/^/   /'
  echo "→ 若是 Permission denied (publickey,password)：网络已通，按 references/troubleshooting.md 的认证层四项查"
  exit 3
fi

echo "== 4) 服务器体检 =="
ssh -i "$KEY" -p "$PORT" -o BatchMode=yes -o ConnectTimeout=8 "$USER_NAME@$IP" '
  echo "[os]   $(. /etc/os-release; echo $PRETTY_NAME)"
  echo "[mem]  $(free -h | awk "/Mem:/{print \$2\" 总 / \"\$7\" 可用\"}")"
  echo "[swap] $(swapon --show --noheadings 2>/dev/null | wc -l) 个"
  echo "[disk] $(df -h / | awk "NR==2{print \$3\" / \"\$2\" (\"\$5\")\"}")"
  echo "[time] $(timedatectl | grep -i "time zone" | sed "s/^ *//")"
  echo "[docker] $(docker ps --format "{{.Names}}:{{.Status}}" 2>/dev/null | tr "\n" " " | cut -c1-160)"
  echo "[nginx] $(nginx -t 2>&1 | tail -1)"
  echo "[ufw]   $(ufw status 2>/dev/null | grep -E "^(22|80|443|Status)" | tr "\n" " ")"
  echo "[ports] $(ss -tlnp 2>/dev/null | grep -E ":(22|80|443)\b" | awk "{print \$4}" | tr "\n" " ")"
' 2>&1 | sed 's/^/   /'