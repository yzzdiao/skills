---
name: skill-publish
description: 每次新建、修改或更新任何 Skill（技能）之后，把该技能自动同步推送到 GitHub 仓库 yzzdiao/skills 并更新 README 清单。当用户说「做个技能 / 写个 Skill / 建个技能 / 改一下某个 Skill / 把技能推上去」，或刚完成 .user_skills / .skills 下任一技能目录的新增或改动时使用；收尾阶段必须执行，不需要用户额外提醒。
---

# Skill 推送 · 新建或改动技能后自动上 GitHub

## 规则（硬性）

1. 用户每次让做 / 改一个 Skill，**做完必须推到 `yzzdiao/skills`**，不要问“要不要推”，直接推完告知。
2. 仓库结构固定：`skills/<技能名>/`（含 `SKILL.md` 及可选的 `references/`、`scripts/`、`assets/`）。
3. 推送前只做最低限度检查：`SKILL.md` 存在、frontmatter 有 `name` + `description`、没有 `.DS_Store` / `__pycache__` 这类垃圾。
4. 推送后必须 `git ls-remote` / `gh api` 核对远端文件真的在了，再向用户报告（附 commit 标题与链接）。

## 操作步骤

```bash
set -euo pipefail
REPO=/home/user/Doubao/chats/38462509524698114/skills-repo   # 不存在就重新 clone
if [ ! -d "$REPO/.git" ]; then
  mkdir -p "$(dirname "$REPO")" && gh repo clone yzzdiao/skills "$REPO"
fi
git -C "$REPO" pull --rebase --autostash

NAME=<技能名>
SRC=<技能目录绝对路径，通常在 /runtime/user_skills/$NAME 或 .skills/$NAME>

rm -rf "$REPO/skills/$NAME" && cp -r "$SRC" "$REPO/skills/$NAME"
find "$REPO/skills/$NAME" -name ".DS_Store" -delete
cd "$REPO" && git add -A
git commit -m "feat: 新增 $NAME 技能"     # 更新用 "update: 修订 $NAME —— 一句话说明改了什么"
git push origin HEAD
```

仓库里已自带 `scripts/push-skill.sh <技能目录> "<commit message>"`，能一步完成拷贝 + 提交 + 推送，直接调用即可。

若技能是走豆包 `skill-creator-for-work` 流程产出的，产物通常落在 `/runtime/user_skills/<name>/`，直接推这个目录。

## 同步 README 清单

新增技能时，在仓库 `README.md` 的「二、技能清单」表格补一行（技能链接、一句话干啥、什么时候触发），和技能一起提交。更新已有技能若触发词变了，也顺手改那一行。

## 提交信息规范

| 场景 | 格式 |
| --- | --- |
| 新技能 | `feat: 新增 <name> 技能` |
| 改技能 | `update: 修订 <name> —— <改了什么>` |
| 只修文档/图解 | `docs: ...` |
| 清理/搬迁 | `chore: ...` |

## 收尾核对

```bash
gh api repos/yzzdiao/skills/git/trees/main?recursive=1 --jq '.tree[].path' | grep "skills/$NAME/"
gh repo view yzzdiao/skills --json url --jq .url
```

报告给用户的内容：技能名、改了什么、commit 一句话、仓库链接 `https://github.com/yzzdiao/skills`。不需要再贴大段说明。
