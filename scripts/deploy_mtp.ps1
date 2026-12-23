<#
.SYNOPSIS
    Deploy PixelHorizon.prg directly to a USB-connected Garmin Venu 4 via Windows MTP (Shell.Application).
#>
$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $PSScriptRoot
$PrgPath = Join-Path $Root "watchface\bin\PixelHorizon.prg"

if (-not (Test-Path $PrgPath)) {
    Write-Host "[ERROR] 找不到编译产物：$PrgPath，请先运行 .\scripts\build.ps1 -Release" -ForegroundColor Red
    exit 1
}

$shell = New-Object -ComObject Shell.Application
$thisPC = $shell.NameSpace(17)

$garminDev = $null
foreach ($item in $thisPC.Items()) {
    if ($item.Name -match "Venu|Garmin") {
        $garminDev = $item
        break
    }
}

if (-not $garminDev) {
    Write-Host "[WARN] 当前未检测到通过 USB MTP 连接的 Garmin 手表。" -ForegroundColor Yellow
    Write-Host "请检查：1) 手表是否已用数据线接入电脑；2) 手表屏幕是否点了允许 MTP / 传输文件；3) 如 Garmin Express 正在占用连接，可先退出后重试。" -ForegroundColor Gray
    exit 2
}

Write-Host "[OK] 检测到设备：$($garminDev.Name)" -ForegroundColor Green

function Find-ChildFolder($parentFolder, [string[]]$candidates) {
    foreach ($child in $parentFolder.Items()) {
        foreach ($pat in $candidates) {
            if ($child.Name -ieq $pat -or $child.Name -match $pat) {
                return $child.GetFolder
            }
        }
    }
    return $null
}

$devFolder = $garminDev.GetFolder
$storage = Find-ChildFolder $devFolder @("Internal Storage", "内部存储", "Primary")
if (-not $storage) {
    Write-Host "[ERROR] 未能在 $($garminDev.Name) 下找到 Internal Storage / 内部存储。" -ForegroundColor Red
    exit 3
}

$garminDir = Find-ChildFolder $storage @("^GARMIN$")
if (-not $garminDir) {
    Write-Host "[ERROR] 未找到 GARMIN 目录。" -ForegroundColor Red
    exit 4
}

$appsDir = Find-ChildFolder $garminDir @("^APPS$")
if (-not $appsDir) {
    Write-Host "[ERROR] 未找到 GARMIN\APPS 目录。" -ForegroundColor Red
    exit 5
}

Write-Host "[INFO] 正在通过 MTP 复制 PixelHorizon.prg 到 $($garminDev.Name)\GARMIN\APPS\ ..." -ForegroundColor Cyan
# 16 = Yes to All (replace existing), 4 = hide progress dialog
$appsDir.CopyHere($PrgPath, 20)
Start-Sleep -Seconds 2

$copied = $null
foreach ($f in $appsDir.Items()) {
    if ($f.Name -ieq "PixelHorizon.prg") {
        $copied = $f
        break
    }
}

if ($copied) {
    Write-Host "[SUCCESS] 已成功导入到手表：$($garminDev.Name)\GARMIN\APPS\PixelHorizon.prg" -ForegroundColor Green
    Write-Host "安全拔线后，在手表上长按表盘 -> 自定义 -> 设置，即可切换全部 8 套表盘样式。" -ForegroundColor Cyan
    exit 0
} else {
    Write-Host "[WARN] 复制命令已发送，请稍等 2 秒或在文件资源管理器确认 GARMIN\APPS\PixelHorizon.prg 是否存在。" -ForegroundColor Yellow
    exit 0
}
