# 查询 GitHub 仓库信息与 Release 资产，用于确认仓库真实性并选定下载包。
# 用法:
#   Get-GithubRelease.ps1 -Repo "HloongDev/Lumedesktop"
#   Get-GithubRelease.ps1 -Repo "HloongDev/Lumedesktop" -ListReleases
#   Get-GithubRelease.ps1 -Owner "HloongDev" -ListRepos          # 仓库 404 时确认正确名字
#   Get-GithubRelease.ps1 -Repo "o/r" -RawPath "packaging/Setup.iss"   # 直接取仓库内文件

[CmdletBinding(DefaultParameterSetName='Repo')]
param(
    [Parameter(Mandatory, ParameterSetName='Repo', Position=0)]
    [string]$Repo,

    [Parameter(Mandatory, ParameterSetName='Owner')]
    [string]$Owner,

    [Parameter(ParameterSetName='Repo')]
    [string]$RawPath,

    [Parameter(ParameterSetName='Repo')]
    [string]$Branch = 'main',

    [Parameter(ParameterSetName='Repo')]
    [switch]$ListReleases,

    [Parameter(ParameterSetName='Owner')]
    [switch]$ListRepos
)

$ErrorActionPreference = 'Stop'
try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch {}
$ProgressPreference = 'SilentlyContinue'
$hdr = @{ 'User-Agent' = 'ps'; 'Accept' = 'application/vnd.github+json' }

function Invoke-Gh {
    param([string]$Uri, [int]$Retry = 2)
    for ($i = 0; $i -le $Retry; $i++) {
        try { return Invoke-RestMethod -Uri $Uri -Headers $hdr -TimeoutSec 30 }
        catch {
            $code = $_.Exception.Response.StatusCode.value__
            if ($code -eq 404) { return $null }          # 明确的"不存在"，不重试
            if ($i -eq $Retry) { throw }
            Start-Sleep -Seconds 2                        # SSL 抖动等瞬时错误，重试
        }
    }
}

if ($ListRepos) {
    $repos = Invoke-Gh "https://api.github.com/users/$Owner/repos?per_page=100&sort=pushed"
    if (-not $repos) { Write-Output "用户 $Owner 不存在或无公开仓库"; exit 2 }
    Write-Output "=== $Owner 的公开仓库（共 $($repos.Count) 个）==="
    $repos | Select-Object name, language, @{n='MB';e={[math]::Round($_.size/1024,1)}}, pushed_at, description |
        Format-Table -AutoSize
    exit 0
}

if ($RawPath) {
    $url = "https://raw.githubusercontent.com/$Repo/$Branch/$RawPath"
    try {
        $txt = Invoke-RestMethod -Uri $url -TimeoutSec 30
        Write-Output $txt
        exit 0
    } catch {
        Write-Output "取文件失败: $RawPath（检查分支名是否为 $Branch）"
        exit 1
    }
}

$info = Invoke-Gh "https://api.github.com/repos/$Repo"
if (-not $info) {
    $owner = ($Repo -split '/')[0]
    Write-Output "仓库 $Repo 不存在（404）。"
    Write-Output "可能是名字拼写有误，正在列出 $owner 的仓库供核对："
    Write-Output ""
    & $PSCommandPath -Owner $owner -ListRepos
    exit 2
}

Write-Output "=== 仓库 ==="
$info | Select-Object full_name, language, @{n='SizeMB';e={[math]::Round($_.size/1024,1)}}, default_branch, pushed_at, description |
    Format-List

$rel = Invoke-Gh "https://api.github.com/repos/$Repo/releases"
if (-not $rel -or $rel.Count -eq 0) {
    Write-Output "无 Release，只能走源码编译或让用户另找成品包。"
    exit 0
}

if ($ListReleases) { $show = $rel } else { $show = $rel | Select-Object -First 1 }

Write-Output "=== Release ==="
foreach ($r in $show) {
    "Tag: {0}  名称: {1}  预发布: {2}  发布: {3}" -f $r.tag_name, $r.name, $r.prerelease, $r.published_at
    if ($r.body) {
        $first = ($r.body -split "`n" | Where-Object { $_.Trim() } | Select-Object -First 3)
        $first | ForEach-Object { "   | " + $_ }
    }
    foreach ($a in $r.assets) {
        "   资产: {0}  {1} MB  下载数 {2}" -f $a.name, [math]::Round($a.size/1MB, 1), $a.download_count
        "         " + $a.browser_download_url
    }
    Write-Output ""
}

Write-Output "提示：优先选 .exe/.msi 安装包；若为 Inno Setup，用 -RawPath 读取其 .iss 获取 DIR / TASKS 参数。"