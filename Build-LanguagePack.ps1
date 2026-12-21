param(
    # ROBOGUIDE 的 bin 資料夾
    [string]$Bin = "${env:ProgramFiles(x86)}\FANUC\ROBOGUIDE\bin",
    # 產生後直接安裝到 ROBOGUIDE（需要系統管理員權限）
    [switch]$Install
)
$ErrorActionPreference = 'Stop'
$root  = $PSScriptRoot
$build = Join-Path $root 'build'
$out   = Join-Path $build 'zh-TW'
$zh    = Join-Path $Bin 'zh'

Write-Host ''
Write-Host '=== ROBOGUIDE 繁體中文語言包產生工具 ===' -ForegroundColor Cyan

if (-not (Test-Path $zh)) {
    Write-Host "找不到簡體中文資源資料夾：$zh" -ForegroundColor Red
    Write-Host '請先安裝 ROBOGUIDE，或用 -Bin 指定 ROBOGUIDE 的 bin 資料夾。'
    exit 1
}

$csc = Join-Path $env:WINDIR 'Microsoft.NET\Framework\v4.0.30319\csc.exe'
if (-not (Test-Path $csc)) { Write-Host '找不到 .NET Framework 4 編譯器 (csc.exe)。' -ForegroundColor Red; exit 1 }

# 舊版 csc 不支援過長的路徑，先在短路徑的暫存資料夾建置
$tmp = Join-Path $env:TEMP ('RGzhTW_' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Force -Path $tmp | Out-Null
Copy-Item (Join-Path $root 'src\Hant.cs') (Join-Path $tmp 'Hant.cs')

Write-Host '1. 編譯轉換工具...'
Push-Location $tmp
& $csc /nologo /platform:x86 /out:Hant.exe Hant.cs
$ok = ($LASTEXITCODE -eq 0)
Pop-Location
if (-not $ok) { Write-Host '編譯失敗。' -ForegroundColor Red; exit 1 }

Write-Host '2. 將簡體中文資源轉換為繁體中文...'
& (Join-Path $tmp 'Hant.exe') $zh (Join-Path $tmp 'zh-TW')
if ($LASTEXITCODE -ne 0) { Write-Host '轉換失敗。' -ForegroundColor Red; exit 1 }

New-Item -ItemType Directory -Force -Path $build | Out-Null
if (Test-Path $out) { Remove-Item -LiteralPath $out -Recurse -Force }
Copy-Item (Join-Path $tmp 'zh-TW') $out -Recurse
Remove-Item -LiteralPath $tmp -Recurse -Force
Write-Host "   已產生：$out" -ForegroundColor Green

if ($Install) {
    $dst = Join-Path $Bin 'zh-TW'
    $fanucRoot = Split-Path (Split-Path $Bin -Parent) -Parent
    $running = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.Path -and $_.Path.StartsWith($fanucRoot, [StringComparison]::OrdinalIgnoreCase) }
    if ($running) {
        Write-Host '   ROBOGUIDE 正在執行，語言檔會被鎖住無法更新。' -ForegroundColor Yellow
        Write-Host '   請先關閉 ROBOGUIDE，再重新執行一次。' -ForegroundColor Yellow
        exit 1
    }
    Write-Host "3. 安裝到 $dst（會要求系統管理員權限）..."
    $cmd = "New-Item -ItemType Directory -Force -Path '$dst' | Out-Null; Copy-Item -Path '$out\*.dll' -Destination '$dst' -Force"
    Start-Process powershell.exe -Verb RunAs -Wait -ArgumentList '-NoProfile', '-Command', $cmd
    # 逐一比對，確認真的有更新
    $bad = @(Get-ChildItem $out -Filter '*.dll' | Where-Object {
        $t = Join-Path $dst $_.Name
        -not (Test-Path $t) -or (Get-FileHash $t).Hash -ne (Get-FileHash $_.FullName).Hash
    })
    if ($bad.Count -eq 0) {
        Write-Host '   完成。重新開啟 ROBOGUIDE 即可看到繁體中文介面。' -ForegroundColor Green
    } else {
        Write-Host "   有 $($bad.Count) 個檔案沒有更新成功（可能取消了系統管理員權限要求，或 ROBOGUIDE 仍在執行）。" -ForegroundColor Yellow
        exit 1
    }
}
