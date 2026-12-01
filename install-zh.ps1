# Goggles Bridge 简体中文补丁 —— 安装脚本
# 用法：右键“使用 PowerShell 运行”，或双击同目录的「一键汉化.cmd」
# 还原英文：运行 restore-en.ps1

$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path

Write-Host "== Goggles Bridge 简体中文补丁 ==" -ForegroundColor Cyan

# --- 1. 找界面目录 ---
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
if (-not $ui) {
    Write-Host "没找到 Goggles Bridge 安装目录。" -ForegroundColor Red
    Write-Host "请先安装 Goggles Bridge，或把它的安装路径作为参数传入："
    Write-Host "  powershell -ExecutionPolicy Bypass -File install-zh.ps1 -Root `"E:\Goggles Bridge`""
    Read-Host "按回车退出"
    exit 1
}
Write-Host "界面目录：$ui"

# --- 2. 读映射表 ---
$mapFile = Join-Path $here 'map.json'
if (-not (Test-Path $mapFile)) {
    Write-Host "缺少 map.json，补丁包不完整。" -ForegroundColor Red
    Read-Host "按回车退出"
    exit 1
}
$map = Get-Content $mapFile -Raw -Encoding UTF8 | ConvertFrom-Json
$pairs = @()
foreach ($prop in $map.PSObject.Properties) { $pairs += ,@($prop.Name, $prop.Value) }
Write-Host ("映射条目：" + $pairs.Count)

# --- 3. 备份原文件 ---
$bak = Join-Path $ui '_原始备份'
if (-not (Test-Path $bak)) { New-Item -ItemType Directory -Path $bak | Out-Null }

function Apply-File($path) {
    if (-not (Test-Path $path)) { return 0 }
    $name = Split-Path -Leaf $path
    $bakFile = Join-Path $bak $name
    if (-not (Test-Path $bakFile)) { Copy-Item $path $bakFile -Force }
    $src = [IO.File]::ReadAllText($path, [Text.Encoding]::UTF8)
    $n = 0
    foreach ($p in $pairs) {
        $en = $p[0]; $zh = $p[1]
        foreach ($q in @('"', "'", '`')) {
            $lit = $q + $en + $q
            if ($src.Contains($lit)) {
                $n += ([regex]::Matches($src, [regex]::Escape($lit))).Count
                $src = $src.Replace($lit, $q + $zh + $q)
            }
        }
        if ($path -like '*.html') {
            foreach ($pat in @(">$en<", "aria-label=`"$en`"", "title=`"$en`"", "placeholder=`"$en`"")) {
                if ($src.Contains($pat)) {
                    $n += ([regex]::Matches($src, [regex]::Escape($pat))).Count
                    $src = $src.Replace($pat, $pat.Replace($en, $zh))
                }
            }
        }
    }
    [IO.File]::WriteAllText($path, $src, (New-Object Text.UTF8Encoding($false)))
    return $n
}

$total = 0
foreach ($f in @('index.html', 'app.js', 'demo.js')) {
    $c = Apply-File (Join-Path $ui $f)
    $total += $c
    Write-Host ("  {0,-12} 替换 {1} 处" -f $f, $c)
}

# 语言标记
$h = Join-Path $ui 'index.html'
$s = [IO.File]::ReadAllText($h, [Text.Encoding]::UTF8)
if ($s.Contains('<html lang="en">')) {
    $s = $s.Replace('<html lang="en">', '<html lang="zh-CN">')
    [IO.File]::WriteAllText($h, $s, (New-Object Text.UTF8Encoding($false)))
    Write-Host "  index.html   语言标记改为 zh-CN"
}

Write-Host ""
Write-Host ("完成，合计替换 " + $total + " 处。") -ForegroundColor Green
Write-Host "如果 Goggles Bridge 正在运行，请关闭后重新打开才能看到中文。"
Write-Host ""
Read-Host "按回车退出"