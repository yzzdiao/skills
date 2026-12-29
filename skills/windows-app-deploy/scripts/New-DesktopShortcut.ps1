# 在用户"真实"桌面上创建快捷方式，并验证其是否真的可见。
# 解决的核心问题：安装程序把 lnk 写到公共桌面，但用户桌面被重定向到其他盘（如 D:\桌面）时看不到。
# 用法:
#   New-DesktopShortcut.ps1 -TargetPath D:\App\App.exe -Name App -WorkingDirectory D:\App
#   New-DesktopShortcut.ps1 -TargetPath D:\App\App.exe -Name App -Arguments "--tray-only" -Location Public

[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$TargetPath,

    # 快捷方式显示名，不带 .lnk
    [string]$Name,

    [string]$Arguments = '',
    [string]$WorkingDirectory,

    # 图标文件；默认取目标 exe 自身
    [string]$IconPath,

    # User = 当前用户桌面（跟随重定向）; Public = 公共桌面（所有用户可见，删除需管理员）
    [ValidateSet('User', 'Public')]
    [string]$Location = 'User',

    # 不创建，仅检查是否已可见
    [switch]$VerifyOnly
)

$ErrorActionPreference = 'Stop'

if (-not $Name) { $Name = [IO.Path]::GetFileNameWithoutExtension($TargetPath) }
if (-not $WorkingDirectory) { $WorkingDirectory = Split-Path -Parent $TargetPath }
if (-not $IconPath) { $IconPath = $TargetPath }

# ---------- 1. 解析真实桌面路径 ----------
$desktop = if ($Location -eq 'Public') {
    [Environment]::GetFolderPath('CommonDesktopDirectory')
} else {
    [Environment]::GetFolderPath('Desktop')   # 会自动跟随文件夹重定向
}

Write-Output "=== 桌面路径 ==="
"模式: {0}" -f $Location
"解析结果: {0}" -f $desktop

if (-not (Test-Path -LiteralPath $desktop)) {
    Write-Output "⚠ 路径不存在，尝试直接创建"
    New-Item -ItemType Directory -Path $desktop -Force | Out-Null
}

# 提示常见的认知误区
$classic = Join-Path $env:USERPROFILE 'Desktop'
if ($Location -eq 'User' -and $desktop -ne $classic) {
    "注意: 桌面已重定向（常规路径 {0} 并不在使用）。快捷方式必须写到上面的解析结果。" -f $classic
}

$lnkPath = Join-Path $desktop "$Name.lnk"

# ---------- 2. 创建 ----------
if (-not $VerifyOnly) {
    if (-not (Test-Path -LiteralPath $TargetPath)) {
        Write-Output "✗ 目标程序不存在: $TargetPath"
        exit 1
    }

    $moved = $false
    for ($i = 0; $i -lt 5; $i++) {
        try {
            $ws = New-Object -ComObject WScript.Shell
            $sc = $ws.CreateShortcut($lnkPath)
            $sc.TargetPath = $TargetPath
            $sc.WorkingDirectory = $WorkingDirectory
            if ($Arguments) { $sc.Arguments = $Arguments }
            $sc.IconLocation = "$IconPath,0"
            $sc.Description = $Name
            $sc.Save()
            break
        } catch {
            if ($i -eq 4) { Write-Output "✗ 创建失败: $($_.Exception.Message)"; exit 1 }
            Start-Sleep -Milliseconds 400   # 占用时重试
        }
    }
    Start-Sleep -Milliseconds 500
    Write-Output "已写入: $lnkPath"
}

# ---------- 3. 校验快捷方式内容 ----------
if (Test-Path -LiteralPath $lnkPath) {
    $check = (New-Object -ComObject WScript.Shell).CreateShortcut($lnkPath)
    Write-Output "=== 快捷方式内容 ==="
    "目标: {0}" -f $check.TargetPath
    "起始位置: {0}" -f $check.WorkingDirectory
    if ($check.Arguments) { "参数: {0}" -f $check.Arguments }
    "图标: {0}" -f $check.IconLocation

    if ($check.TargetPath -ne $TargetPath) {
        Write-Output "⚠ 目标路径与预期不一致"
    }
} else {
    Write-Output "✗ 快捷方式文件不存在: $lnkPath"
    exit 1
}

# ---------- 4. 验证"用户是否真的能在桌面看到" ----------
Write-Output "=== 桌面可见性（合并视图）==="
$sh = New-Object -ComObject Shell.Application
$names = @()
foreach ($item in $sh.NameSpace(0).Items()) { $names += $item.Name }

if ($names -contains $Name) {
    Write-Output "✓ 「$Name」已出现在桌面"
} else {
    Write-Output "⚠ 「$Name」未出现在桌面合并视图，可能原因："
    Write-Output "  - 快捷方式写到了错误的桌面路径（当前写到 $desktop）"
    Write-Output "  - 桌面视图需要刷新（按 F5 或重启资源管理器）"
    exit 5
}

# 顺带列出同目录下是否已有同名冲突
$dupes = @()
$pub = [Environment]::GetFolderPath('CommonDesktopDirectory')
$usr = [Environment]::GetFolderPath('Desktop')
foreach ($d in @($pub, $usr) | Select-Object -Unique) {
    $p = Join-Path $d "$Name.lnk"
    if (Test-Path -LiteralPath $p) { $dupes += $p }
}
if ($dupes.Count -gt 1) {
    Write-Output "提示: 检测到多处同名快捷方式，桌面上可能显示重复图标："
    $dupes | ForEach-Object { "  " + $_ }
}