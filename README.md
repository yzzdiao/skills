# 我的 Skills 仓库

> 给 AI 写的所有「工作手册」都收在这里。每个文件夹 = 一个技能，写一次，永久复用。

![它是什么、怎么运转](docs/how-it-works.png)

---

## 一、大白话：Skill 到底是什么？

**Skill = 给 AI 的岗位操作手册。**

AI 每次开新对话都像新来的同事：能力有，但不知道你的习惯、流程和坑在哪。
Skill 就是把「这件事该怎么做才对」提前写成一份说明书（`SKILL.md`），放进 `skills/<技能名>/`。
下次只要说到触发词（比如“设计总师”“自建域名邮箱”“帮我部署到服务器”），AI 直接翻开手册照做，不用每次从头教。

- **不写技能**：每次重新解释背景 → 步骤 → 踩过的坑，输出时好时坏。
- **写了技能**：流程、判断标准、排障清单固化下来，稳定复现，还能跨会话、跨工具复用。

### 一个技能长什么样

```text
skills/
└── web-app-design-master/     # 一个文件夹 = 一个技能，名字用英文短横线（kebab-case）
    ├── SKILL.md               # 必填：说明书本体（开头 frontmatter 写 name + description 触发条件）
    ├── references/            # 可选：厚内容放这里（参考手册、排障清单、细节文档）
    ├── scripts/               # 可选：现成脚本，一条命令搞定重复动作
    └── assets/                # 可选：模板、示例图等配套素材
```

`SKILL.md` 开头的 `description` 最关键——它决定 AI 在什么场景下会想起这本手册。

---

## 二、技能清单

| 技能 | 一句话干啥 | 什么时候触发 |
| --- | --- | --- |
| [cloudflare-email-routing](skills/cloudflare-email-routing/SKILL.md) | 用 Cloudflare Email Routing 免费搭「自建域名邮箱」，`hello@你的域名` 转发到 Gmail；含 DNS 配置、Catch-all 陷阱、发信通道与排障 | “自建域名邮箱”“域名邮箱怎么配”“收不到信” |
| [english-word-translator](skills/english-word-translator/SKILL.md) | 只发一个英文单词时，直接给中文释义 + 音标 + 近似读法 + 例句 | 直接发来单个英文单词 |
| [tencent-cloud-ssh](skills/tencent-cloud-ssh/SKILL.md) | 云电脑 SSH 免密登录腾讯云服务器并远程部署；含密钥生成、给 OrcaTerm AI 的自然语言指令、分层预检 | “连一下我的云服务器”“帮我部署到服务器” |
| [visual-teaching-playbook](skills/visual-teaching-playbook/SKILL.md) | 「图文教学」写法八件套：结论前置、问题式标题、对比表格、结构图、选项卡收尾 | “用图文讲”“教我 / 带我学 / 讲清楚” |
| [web-app-design-master](skills/web-app-design-master/SKILL.md) | 设计总师：14 本设计手册总入口（Mobbin / UI Garage / Dribbble / Behance / M3 / NN-g / Apple HIG / Fluent 2 / AntD Mobile / Vant / Tailwind 等） | “设计总师”“用你学过的所有设计知识”“帮我设计/评审” |
| [windows-app-deploy](skills/windows-app-deploy/SKILL.md) | 在 Windows 上把 GitHub 项目装到 D 盘等指定盘符并创建桌面快捷方式；官方包优先、签名校验、静默安装、快捷方式排查 | “把 github 上 XXX 部署到 D 盘” |
| [skill-publish](skills/skill-publish/SKILL.md) | 本仓库的自动发布规则：每次新建或改动任何 Skill，收尾自动 push 到 `yzzdiao/skills` 并同步 README 清单 | “做个技能 / 改一下某 Skill”（每次做完技能自动触发） |

---

## 三、以后怎么运转

```text
你说「做个 XX 技能」
      → 我写 SKILL.md（+ references / scripts / assets）
      → 放进 skills/<技能名>/，commit 并 push 到本仓库
      → 下次说触发词直接调用；换到别的 AI 工具，clone 下来也能接着用
```

**约定：每次新建或修改技能，都会同步推到 `github.com/yzzdiao/skills`。**
只用提交说明（commit message）记录改了什么，例如 `feat: 新增 xxx 技能` / `update: 修订 xxx`。

### 换台机器 / 换个 AI 工具怎么用

```bash
# 1. 拉下来
git clone https://github.com/yzzdiao/skills.git

# 2. 把想要的技能复制到目标工具的 skills 目录
#    豆包：~/.doubao/agent_mode/workspace/.user_skills/
#    Claude Code / 其他支持 SKILL.md 的工具：放进对应的 skills 目录即可
cp -r skills/web-app-design-master ~/.doubao/agent_mode/workspace/.user_skills/

# 3. 手动把一个技能推回仓库（可选，平时由 AI 代劳）
bash scripts/push-skill.sh /path/to/my-skill "feat: 新增 my-skill"
```

`scripts/push-skill.sh` 做的事：把技能目录拷进 `skills/`，自动提交并推送。

---

## 四、目录速览

```text
.
├── README.md                 # 你正在看的这份
├── docs/
│   ├── how-it-works.png      # 大白话图解
│   └── how-it-works.html     # 图解的源文件（改完重新截图即可）
├── scripts/
│   └── push-skill.sh         # 手动推送一个技能到本仓库
└── skills/                   # 所有技能
```