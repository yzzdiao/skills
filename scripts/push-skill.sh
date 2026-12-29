#!/usr/bin/env bash
# 把一个技能目录推回本仓库
# 用法: bash scripts/push-skill.sh <技能目录路径> ["commit message"]
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "用法: bash scripts/push-skill.sh <技能目录路径> [commit message]"
  exit 1
fi

SRC="$(cd "$1" && pwd)"
NAME="$(basename "$SRC")"
MSG="${2:-chore: 同步技能 $NAME}"
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

if [ ! -f "$SRC/SKILL.md" ]; then
  echo "✗ $SRC 里没有 SKILL.md，不是有效技能目录" >&2
  exit 1
fi

mkdir -p "$REPO_ROOT/skills"
rm -rf "${REPO_ROOT:?}/skills/$NAME"
cp -r "$SRC" "$REPO_ROOT/skills/$NAME"
chmod -R u+rwX "$REPO_ROOT/skills/$NAME"
find "$REPO_ROOT/skills/$NAME" -name ".DS_Store" -delete

cd "$REPO_ROOT"
git add -A
if git diff --cached --quiet; then
  echo "✓ 无变化，无需提交：$NAME"
  exit 0
fi
git commit -m "$MSG"
git push origin HEAD
echo "✓ 已推送：$NAME"