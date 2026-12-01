# Goggles Bridge 还原英文
# 从 _原始备份 文件夹恢复原始界面文件

$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path

function Find-Ui {
    $roots = @()
    foreach ($hive in @('HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall',
                        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall',
                        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall')) {
        if (-not (Test-Path $hive)) { continue }
        Get-ChildItem $hive -ErrorAction SilentlyContinue | ForEach-Object {
            $p = Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue
            if ($p.DisplayName -match 'Goggles Bridge' -and $p.InstallLocation) { $roots += $p.InstallLocation }
        }
    }
    $roots += 'E:\Goggles Bridge'
    $roots += (Join-Path $env:LOCALAPPDATA 'Goggles Bridge')
    $roots += 'C:\Program Files\Goggles Bridge'
    foreach ($r in $roots) {
        $ui = Join-Path $r '_internal\goggles_bridge\app\ui'
        if (Test-Path (Join-Path $ui 'app.js')) { return $ui }
    }
    return $null
}

$ui = Find-Ui
if (-not $ui) { Write-Host "没找到 Goggles Bridge 安装目录。" -ForegroundColor Red; Read-Host "按回车退出"; exit 1 }

$bak = Join-Path $ui '_原始备份'
if (-not (Test-Path $bak)) { Write-Host "没有找到备份，可能从未汉化过。" -ForegroundColor Yellow; Read-Host "按回车退出"; exit 0 }

$n = 0
foreach ($f in @('index.html', 'app.js', 'demo.js')) {
    $b = Join-Path $bak $f
    $t = Join-Path $ui $f
    if (Test-Path $b) {
        Copy-Item $b $t -Force
        Write-Host ("  已还原 " + $f)
        $n++
    }
}
Write-Host ("完成，还原 " + $n + " 个文件。关闭并重新打开 Goggles Bridge 生效。") -ForegroundColor Green
Read-Host "按回车退出"