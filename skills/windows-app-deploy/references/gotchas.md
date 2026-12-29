# 部署细节与常见坑

## 打包器参数速查

| 打包器 | 静默 | 指定目录 | 桌面图标 | 日志 |
|---|---|---|---|---|
| Inno Setup | `/VERYSILENT /SUPPRESSMSGBOXES /NORESTART` | `/DIR="D:\App"` | `/TASKS="desktopicon"` | `/LOG="x.log"` |
| MSI | `/qn /norestart` | `INSTALLDIR="D:\App"` | 由 MSI 决定 | `/l*v "x.log"` |
| NSIS | `/S` | `/D=D:\App`（放最后、不加引号） | 由脚本决定 | 多数不支持 |
| InstallShield | `/s /v"/qn INSTALLDIR=\"D:\App\""` | 内嵌于 `/v` | — | `/v"/l\"x.log\""` |

Inno Setup 其他常用参数：

- `/SILENT` 显示进度条但不提问；`/VERYSILENT` 完全无界面
- `/SUPPRESSMSGBOXES` 必须与 SILENT 同用，否则报错框仍会卡住自动化
- `/SP-` 跳过"这是一个早期版本"提示
- `/CLOSEAPPLICATIONS` 自动关闭占用文件的程序（仅在 `CloseApplications=yes` 时生效）
- `/TASKS="desktopicon,quicklaunchicon"` 可多选，任务名必须与 `[Tasks]` 段完全一致
- `/MERGETASKS="!desktopicon"` 反向取消某任务

## Inno Setup 退出码

| 码 | 含义 |
|---|---|
| 0 | 成功 |
| 3010 | 成功，需重启 |
| 1641 | 成功，已发起重启 |
| 1602 | 用户取消 |
| 1603 | 致命错误 |
| 2 | 命令行参数错误（常见于 `/TASKS` 引号处理不当） |

## `{autodesktop}` 与桌面重定向（最容易误判的坑）

Inno Setup 的目录常量：

- `{userdesktop}` — 当前用户桌面
- `{commondesktop}` — 公共桌面（`C:\Users\Public\Desktop`）
- `{autodesktop}` — **管理员模式安装时等于 `{commondesktop}`**，否则等于 `{userdesktop}`

因此 `PrivilegesRequired=admin` 的安装包，桌面快捷方式几乎总是落在公共桌面。

用户桌面被重定向（企业策略、OneDrive、手动改路径）时：

- `C:\Users\<user>\Desktop` 可能根本不存在
- 实际桌面是 `D:\桌面` 之类
- 此时公共桌面上的图标**仍会合并显示**（除非策略关闭了合并）

判断可见性的唯一可靠方式：

```powershell
$sh = New-Object -ComObject Shell.Application
$sh.NameSpace(0).Items() | ForEach-Object { $_.Name }
```

`NameSpace(0)` 是 ssfDESKTOP，即用户真实看到的合并桌面。用 `Test-Path` 判断某个 lnk 文件是否存在，无法回答"用户能不能看到"。

想确认合并是否生效：如果公共桌面上的其他已知图标（如 `微信.lnk`）出现在 `NameSpace(0)` 列表中，说明合并正常，公共桌面新建的图标用户也能看到，无需重复创建。

## 何时必须手动建快捷方式

- Release 只有 zip / portable
- 安装包不提供桌面图标任务（NSIS 常见）
- 装完后 `NameSpace(0)` 里查不到目标名

建之前先用 `[Environment]::GetFolderPath('Desktop')` 取真实路径。写公共桌面需要管理员权限，写用户桌面不需要。

## 依赖运行库

| 依赖 | 检测位置 |
|---|---|
| WebView2 | `HKLM:\SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}` 的 `pv` |
| .NET Framework 4.8 | `HKLM:\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full` 的 `Release` ≥ 528040 |
| VC++ 2015-2022 x64 | `HKLM:\SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64` 的 `Installed` |
| DirectX / d3dcompiler | 通常随程序目录携带 dll |

WebView2 缺失时程序常见表现是启动后白屏或黑屏，不带报错。

## 安全软件干扰

修改任务栏、注入 DLL、挂全局钩子的程序（桌面美化、输入法、录屏、剪贴板工具）容易被火绒、360、Defender 的主动防御拦截。典型表现：

- 安装后主程序启动即退出
- 托盘图标出现但功能失效
- DLL 被隔离，目录里少文件

部署前提醒用户注意放行，或让其把安装目录加入白名单。不要替用户关闭安全软件。

## 卸载入口

| 打包器 | 卸载方式 |
|---|---|
| Inno Setup | `<安装目录>\unins000.exe /VERYSILENT` |
| MSI | `msiexec /x {ProductCode} /qn` |
| NSIS | 安装目录下 `uninst.exe /S` |

注意 Inno Setup 的 `Flags: uninsneveruninstall` 目录（常见于 `Data`、`Wallpapers`）卸载时不会删除，会长期占用空间，需要在汇报里说明。