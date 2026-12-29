---
name: windows-app-deploy
description: 在 Windows 上把 GitHub 上的项目部署到指定盘符（如 D 盘）并创建桌面快捷方式。当用户说"把 github 上 XXX 部署/安装到 D 盘""下载安装这个开源软件并创建桌面快捷方式""这个项目怎么装到指定目录"时使用。覆盖仓库名核对、优先使用官方已签名安装包而非源码编译、数字签名与哈希校验、Inno Setup 静默安装参数、桌面被重定向导致快捷方式"看起来没生成"的排查、运行库依赖检查、杀软拦截提示。
---

# Windows 应用部署（GitHub → 指定盘 + 桌面快捷方式）

## 核心原则

**先找官方安装包，再考虑编译。** 用户说"部署"时多数人想要的是装好能用，而不是从源码构建。C++/Electron 项目编译需要 VS2022、Windows SDK、CMake、数 GB 依赖，耗时长且产物不如官方包可靠。只在确实没有 Release 且用户明确要源码时编译。

## 0. 核对仓库名（必做）

用户给的仓库名常有拼写误差（少字母、大小写错）。用 API 精确验证，不要凭想象拼 URL：

```powershell
& "<skill>/scripts/Get-GithubRelease.ps1" -Repo "owner/name"
```

返回 404 时，列出该用户全部仓库让用户确认，而不是直接断言"仓库不存在"：

```powershell
Invoke-RestMethod "https://api.github.com/users/<owner>/repos?per_page=100" -Headers @{'User-Agent'='ps'} |
  Select-Object name,language,size,pushed_at,description
```

`Invoke-RestMethod` 偶发 `SSL connection could not be established`，重试一次，或先执行
`[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12`。

## 1. 判定部署路径

| Release 情况 | 做法 |
|---|---|
| 有 `.exe` / `.msi` 安装包 | **首选**，走第 2~4 步 |
| 只有 `.zip` / portable | 解压到目标目录，用第 6 步建快捷方式 |
| 无 Release，纯源码 | 先向用户说明编译成本（工具链、耗时、体积），确认后再做 |

## 2. 下载并校验

下载到用户盘下的 `Downloads`，不要塞进系统盘临时目录（安装包常几十上百 MB）。

```powershell
$out='D:\Downloads\AppSetup.exe'
Invoke-WebRequest -Uri '<asset browser_download_url>' -OutFile $out -UseBasicParsing -TimeoutSec 600
& "<skill>/scripts/Install-SilentSetup.ps1" -InstallerPath $out -VerifyOnly
```

`-VerifyOnly` 只做校验，输出 Authenticode 状态、签名者、SHA256、版本信息。

判定标准：

- `Status = Valid` → 可继续
- `Status = NotSigned` → 停下，告知用户该包未签名，问是否仍要安装
- 签名者与发布方明显不符 → 停下询问

## 3. 读安装脚本，摸清参数（关键一步）

若项目是 Inno Setup 打包（仓库里通常有 `packaging/*.iss`），**先读它**，能直接拿到：

- `DefaultDirName` — 官方默认安装目录
- `[Tasks]` 里 `desktopicon` 是否存在、叫什么
- `[Icons]` 用的是 `{autodesktop}` 还是 `{userdesktop}`
- `PrivilegesRequired` — 是否需要管理员
- `[Code]` 里的依赖检查（WebView2、VC++ 运行库等）

```powershell
Invoke-RestMethod "https://raw.githubusercontent.com/<owner>/<repo>/<branch>/<path>/Setup.iss" -TimeoutSec 30
```

其他打包器：MSI 用 `msiexec /i x.msi /qn INSTALLDIR="D:\App"`；NSIS 用 `/S /D=D:\App`（`/D` 必须放最后且不加引号）。判断方式：安装包二进制里搜 `Inno Setup` 或 `Nullsoft`。

## 4. 静默安装

```powershell
& "<skill>/scripts/Install-SilentSetup.ps1" `
    -InstallerPath 'D:\Downloads\AppSetup.exe' `
    -TargetDir 'D:\AppName' `
    -DesktopIcon `
    -LogPath 'D:\Downloads\install.log'
```

等效 Inno Setup 命令：

```
AppSetup.exe /VERYSILENT /SUPPRESSMSGBOXES /NORESTART /DIR="D:\AppName" /TASKS="desktopicon" /LOG=...
```

需要 UAC 时脚本用 `Start-Process -Verb RunAs -Wait`，会弹窗，提前告知用户点"是"。

## 5. 验证（不要省）

四项全查，缺一项都可能"看起来成功其实没装好"：

1. 目标目录存在且体积合理
2. 主程序 exe 存在，`VersionInfo.ProductVersion` 与预期版本一致
3. 依赖运行库在位（WebView2、VC++ 运行库等）
4. 快捷方式真实可见 —— 见第 6 步，最容易误判

## 6. 桌面快捷方式：最常见的坑

**症状**：安装日志显示写了 `C:\Users\Public\Desktop\App.lnk`，但用户桌面上看不到。

**原因**：Inno Setup 在 `PrivilegesRequired=admin` 时，`{autodesktop}` 解析成 `{commondesktop}`（公共桌面）。而用户桌面常被重定向到别的盘（如 `D:\桌面`），`C:\Users\<user>\Desktop` 甚至根本不存在。

**正确做法**：

1. 用 `[Environment]::GetFolderPath('Desktop')` 取真实桌面路径（会跟随重定向）
2. 在那里建快捷方式
3. 用 Shell 命名空间验证是否真的可见

```powershell
& "<skill>/scripts/New-DesktopShortcut.ps1" -TargetPath 'D:\App\App.exe' -Name 'App' -WorkingDirectory 'D:\App'

# NameSpace(0) 是合并后的虚拟桌面，能反映用户真实看到的内容
$sh = New-Object -ComObject Shell.Application
$names = @()
foreach ($i in $sh.NameSpace(0).Items()) { $names += $i.Name }
if ($names -contains 'App') { '已显示在桌面' } else { '未显示，需排查' }
```

不要用"文件是否存在"代替"桌面是否可见"来判断。

## 7. 汇报要点

- 说明用了官方安装包而非编译，以及原因（省时、产物更可靠）
- 列出：版本、安装路径、占用大小、快捷方式位置、依赖运行库状态
- 提示风险：改任务栏、注入钩子类的程序易被杀软（火绒、360）拦截，首次运行注意放行
- 给出卸载入口：`<安装目录>\unins000.exe`

---

## 参考

- 各打包器参数差异、退出码、桌面重定向细节：`references/gotchas.md`
- 脚本：`scripts/Get-GithubRelease.ps1`、`scripts/Install-SilentSetup.ps1`、`scripts/New-DesktopShortcut.ps1`