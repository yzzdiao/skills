# 校验安装包签名，并以静默方式安装到指定目录（默认创建桌面快捷方式）。
# 用法:
#   Install-SilentSetup.ps1 -InstallerPath D:\Downloads\App.exe -VerifyOnly
#   Install-SilentSetup.ps1 -InstallerPath D:\Downloads\App.exe -TargetDir D:\App -DesktopIcon
#   Install-SilentSetup.ps1 -InstallerPath D:\Downloads\App.msi -TargetDir D:\App -DesktopIcon

[CmdletBinding()]
param(
    [Parameter(Mandatory, Position=0)]
    [string]$InstallerPath,

    [string]$TargetDir,

    [switch]$DesktopIcon,

    [string]$LogPath,

    # 只做签名与哈希校验，不安装
    [switch]$VerifyOnly,

    # 期望的签名者关键字（如发布方公司名），用于额外核对
    [string]$ExpectedSigner,

    # 额外的安装任务名（Inno Setup [Tasks]），逗号分隔
    [string]$Tasks = 'desktopicon',

    [int]$TimeoutSeconds = 900
)

$ErrorActionPreference = 'Stop'

function Fail($msg) { Write-Output "✗ $msg"; exit 1 }

if (-not (Test-Path -LiteralPath $InstallerPath)) { Fail "安装包不存在: $InstallerPath" }
$file = Get-Item -LiteralPath $InstallerPath

# ---------- 1. 签名校验 ----------
Write-Output "=== 签名校验 ==="
$sig = Get-AuthenticodeSignature -LiteralPath $InstallerPath
"文件: {0}" -f $file.Name
"大小: {0} MB" -f [math]::Round($file.Length / 1MB, 1)
"签名状态: {0}" -f $sig.Status

if ($sig.SignerCertificate) {
    "签名者: {0}" -f $sig.SignerCertificate.Subject
    "颁发者: {0}" -f $sig.SignerCertificate.Issuer
    "证书有效期至: {0}" -f $sig.SignerCertificate.NotAfter
}

"SHA256: " + (Get-FileHash -LiteralPath $InstallerPath -Algorithm SHA256).Hash

$v = $file.VersionInfo
if ($v.ProductName) { "产品: {0}  版本: {1}  公司: {2}" -f $v.ProductName, $v.ProductVersion, $v.CompanyName }

if ($sig.Status -ne 'Valid') {
    Write-Output ""
    Write-Output "⚠ 签名无效或未签名。请勿在未确认来源的情况下静默安装（静默安装不会给用户任何确认机会）。"
    exit 3
}

if ($ExpectedSigner) {
    if ($sig.SignerCertificate.Subject -notlike "*$ExpectedSigner*") {
        Write-Output ""
        Write-Output "⚠ 签名者与预期不符（期望包含: $ExpectedSigner）。请人工确认后再安装。"
        exit 4
    }
    Write-Output "签名者与预期一致 ✓"
}

if ($VerifyOnly) {
    Write-Output ""
    Write-Output "仅校验模式，未执行安装。"
    exit 0
}

if (-not $TargetDir) { Fail "安装模式需要 -TargetDir（如 D:\AppName）" }

# 目标盘剩余空间预检：至少留 2 倍安装包体积
$drive = (Split-Path -Qualifier (Resolve-Path -LiteralPath (Split-Path -Parent $TargetDir) -ErrorAction SilentlyContinue).Path 2>$null)
if (-not $drive) { $drive = ($TargetDir -split ':')[0] + ':' }
try {
    $disk = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$drive'"
    $needMB = [math]::Round($file.Length / 1MB * 2, 0)
    "目标盘 {0} 可用 {1} GB（预估需要 ≥ {2} MB）" -f $drive, [math]::Round($disk.FreeSpace / 1MB / 1024, 1), $needMB
    if ($disk.FreeSpace -lt ($file.Length * 2)) { Fail "$drive 剩余空间不足" }
} catch { Write-Output "（磁盘空间预检跳过）" }

# ---------- 2. 判定打包器并组装参数 ----------
$isMsi = $file.Extension -ieq '.msi'
if (-not $isMsi) {
    # 读二进制头部特征判断 Inno Setup / NSIS
    try {
        $fs = [IO.File]::OpenRead($InstallerPath)
        $buf = New-Object byte[] ([Math]::Min(2MB, $file.Length))
        $null = $fs.Read($buf, 0, $buf.Length)
        $fs.Close()
        $ascii = [Text.Encoding]::ASCII.GetString($buf)
        $isInno = $ascii -match 'Inno Setup'
        $isNsis = $ascii -match 'Nullsoft'
    } catch { $isInno = $false; $isNsis = $false }
}

$argList = @()
if ($isMsi) {
    $argList += '/qn', '/norestart'
    $argList += "INSTALLDIR=`"$TargetDir`""
    if ($LogPath) { $argList += "/l*v", "`"$LogPath`"" }
    $exe = 'msiexec.exe'
    Write-Output "打包器: MSI"
}
elseif ($isInno) {
    $argList += '/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART'
    $argList += "/DIR=`"$TargetDir`""
    if ($DesktopIcon) { $argList += "/TASKS=`"$Tasks`"" }
    if ($LogPath) { $argList += "/LOG=`"$LogPath`"" }
    $exe = $InstallerPath
    Write-Output "打包器: Inno Setup"
}
elseif ($isNsis) {
    # NSIS: /D 必须放在最后，且路径不能带引号
    $argList += '/S'
    $argList += "/D=$TargetDir"
    $exe = $InstallerPath
    Write-Output "打包器: NSIS（桌面快捷方式由安装包脚本决定，/D 无法控制）"
}
else {
    Write-Output "打包器: 未识别，按 Inno Setup 参数尝试"
    $argList += '/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART', "/DIR=`"$TargetDir`""
    if ($DesktopIcon) { $argList += "/TASKS=`"$Tasks`"" }
    if ($LogPath) { $argList += "/LOG=`"$LogPath`"" }
    $exe = $InstallerPath
}

Write-Output ""
Write-Output "=== 执行安装 ==="
Write-Output ("命令: {0} {1}" -f $exe, ($argList -join ' '))
Write-Output "（如需 UAC 授权，请在弹窗中点“是”）"

if ($LogPath -and (Test-Path -LiteralPath $LogPath)) { Remove-Item -LiteralPath $LogPath -Force }

# PriviledgedRequired=admin 的安装包必须提权；已是管理员则直接运行
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

try {
    if ($isAdmin) {
        $p = Start-Process -FilePath $exe -ArgumentList $argList -Wait -PassThru
    } else {
        $p = Start-Process -FilePath $exe -ArgumentList $argList -Verb RunAs -Wait -PassThru
    }
} catch {
    Fail "启动安装程序失败: $($_.Exception.Message)（用户可能拒绝了 UAC 授权）"
}

$code = $p.ExitCode
Write-Output "退出码: $code"

# ---------- 3. 退出码解释 ----------
switch ($code) {
    0     { Write-Output "结果: 安装成功 ✓" }
    3010  { Write-Output "结果: 成功，但需要重启系统才能完全生效" }
    1641  { Write-Output "结果: 成功，安装程序已主动触发重启" }
    1602  { Write-Output "结果: 用户取消安装" }
    1603  { Write-Output "结果: 致命错误（常见原因：已有实例在运行未关闭、权限不足）" }
    default {
        if ($code -ne 0) { Write-Output "结果: 非零退出码 $code，请查看日志确认" }
    }
}

if ($code -ne 0 -and $code -ne 3010 -and $code -ne 1641) { exit $code }

# ---------- 4. 安装结果核对 ----------
Write-Output ""
Write-Output "=== 安装结果核对 ==="
if (Test-Path -LiteralPath $TargetDir) {
    $sum = (Get-ChildItem -LiteralPath $TargetDir -Recurse -Force -File -ErrorAction SilentlyContinue |
            Measure-Object Length -Sum).Sum
    "目录: {0}  占用 {1} MB" -f $TargetDir, [math]::Round($sum / 1MB, 1)

    $exes = Get-ChildItem -LiteralPath $TargetDir -Filter '*.exe' -Force -ErrorAction SilentlyContinue |
            Sort-Object Length -Descending | Select-Object -First 5
    if ($exes) {
        Write-Output "主要可执行文件:"
        $exes | ForEach-Object {
            "  {0,-28} {1,8} MB  版本 {2}" -f $_.Name, [math]::Round($_.Length / 1MB, 2), $_.VersionInfo.ProductVersion
        }
    }
} else {
    Write-Output "⚠ 目标目录不存在: $TargetDir —— 安装可能被重定向到其他位置，请检查日志"
}

# WebView2 是 Electron / WebView2 类应用的常见依赖
$wv = 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}'
if (Test-Path $wv) { "WebView2 运行库: 已安装 " + (Get-ItemProperty $wv).pv } else { "WebView2 运行库: 未安装（若程序启动黑屏，需补装）" }