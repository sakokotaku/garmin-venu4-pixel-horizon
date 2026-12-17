<#
.SYNOPSIS
    One-click compiler & simulator launcher for Pixel Horizon (Garmin Venu 4 45mm).
#>
param(
    [switch]$RunSim,
    [switch]$Release
)

$ErrorActionPreference = "Stop"

$Root      = Split-Path -Parent $PSScriptRoot
$Project   = "$Root\watchface"
$OutDir    = "$Root\watchface\bin"
$OutPrg    = "$OutDir\PixelHorizon.prg"
$KeyPath   = "$Root\keys\developer_key.der"
$SdkBase   = "$env:APPDATA\Garmin\ConnectIQ"
$CurSdkCfg = "$SdkBase\current-sdk.cfg"

# 1. Locate Connect IQ SDK
if (-not (Test-Path $CurSdkCfg)) {
    Write-Host "[ERROR] 未检测到 Connect IQ SDK。请先运行 Garmin Connect IQ SDK Manager 并下载最新 SDK 与 Venu 4 (45mm) 设备包。" -ForegroundColor Red
    exit 1
}

$SdkDir = (Get-Content $CurSdkCfg -Raw).Trim()
$MonkeyC = Join-Path $SdkDir "bin\monkeyc.bat"
$MonkeyDo = Join-Path $SdkDir "bin\monkeydo.bat"
$SimExe = Join-Path $SdkDir "bin\simulator.exe"

if (-not (Test-Path $MonkeyC)) {
    Write-Host "[ERROR] 找不到 monkeyc.bat：$MonkeyC" -ForegroundColor Red
    exit 1
}
Write-Host "[OK] 检测到 Connect IQ SDK：$SdkDir" -ForegroundColor Green

# 2. Ensure RSA 4096 Developer Key (DER format) exists
if (-not (Test-Path $KeyPath)) {
    New-Item -ItemType Directory -Force -Path (Split-Path $KeyPath) | Out-Null
    $PemPath = "$Root\keys\developer_key.pem"
    $openssl = Get-Command openssl -ErrorAction SilentlyContinue
    if (-not $openssl) {
        $gitOpenSsl = "C:\Program Files\Git\usr\bin\openssl.exe"
        if (Test-Path $gitOpenSsl) { $openssl = $gitOpenSsl }
    } else {
        $openssl = $openssl.Source
    }

    if (-not $openssl) {
        Write-Host "[ERROR] 找不到 openssl，请先安装或用 VS Code Monkey C 插件生成 developer_key.der 到 $KeyPath" -ForegroundColor Red
        exit 1
    }

    Write-Host "[INFO] 首次编译，正在自动生成 4096-bit 开发者签名密钥..." -ForegroundColor Cyan
    & $openssl genrsa -out $PemPath 4096 2>$null
    & $openssl pkcs8 -topk8 -inform PEM -outform DER -in $PemPath -out $KeyPath -nocrypt 2>$null
    if (-not (Test-Path $KeyPath)) {
        Write-Host "[ERROR] 签名密钥生成失败。" -ForegroundColor Red
        exit 1
    }
    Write-Host "[OK] 签名密钥已生成：$KeyPath" -ForegroundColor Green
}

# 3. Compile .prg for venu445mm
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$ArgsList = @(
    "-d", "venu445mm",
    "-f", "$Project\monkey.jungle",
    "-o", $OutPrg,
    "-y", $KeyPath,
    "-w"
)
if ($Release) {
    $ArgsList += "-r"
}

Write-Host "[INFO] 正在编译 Garmin Venu 4 (45mm) 表盘..." -ForegroundColor Cyan
& $MonkeyC @ArgsList
if ($LASTEXITCODE -ne 0) {
    Write-Host "[ERROR] 编译失败（退出码 $LASTEXITCODE）。" -ForegroundColor Red
    exit $LASTEXITCODE
}

$FileSizeKB = [math]::Round((Get-Item $OutPrg).Length / 1024, 1)
Write-Host "[SUCCESS] 编译成功！产物：$OutPrg ($FileSizeKB KB)" -ForegroundColor Green

# 4. Optionally launch official simulator
if ($RunSim) {
    Write-Host "[INFO] 正在启动官方 Venu 4 (45mm) 模拟器..." -ForegroundColor Cyan
    Start-Process $SimExe
    Start-Sleep -Seconds 3
    & $MonkeyDo $OutPrg "venu445mm"
}
