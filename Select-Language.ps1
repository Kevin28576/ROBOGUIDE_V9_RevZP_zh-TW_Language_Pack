param(
    # zh-TW：繁體中文（台灣用語）、zh-CN：簡體中文（原廠）、en：English、ja：日本語。留空則顯示選單
    [ValidateSet('', 'zh-TW', 'zh-CN', 'en', 'ja')]
    [string]$Lang = '',
    # ROBOGUIDE 的 bin 資料夾
    [string]$Bin = "${env:ProgramFiles(x86)}\FANUC\ROBOGUIDE\bin",
    # 先執行上一層資料夾的原廠 setup.exe，安裝結束後再選擇語言
    [switch]$RunSetup
)
$ErrorActionPreference = 'Stop'
$names = [ordered]@{ 'zh-TW' = '繁體中文（台灣用語）'; 'zh-CN' = '簡體中文（原廠）'; 'en' = 'English'; 'ja' = '日本語' }

Write-Host ''
Write-Host '=== ROBOGUIDE 介面語言設定 ===' -ForegroundColor Cyan

# ---------- 1. 視需要先執行原廠安裝程式 ----------
if ($RunSetup) {
    $root  = Split-Path $PSScriptRoot -Parent
    $setup = Join-Path $root 'setup.exe'
    if (-not (Test-Path $setup)) { Write-Host "找不到 $setup" -ForegroundColor Red; exit 1 }
    Write-Host '執行 ROBOGUIDE 原廠安裝程式，請依照畫面完成安裝...'
    (Start-Process -FilePath $setup -WorkingDirectory $root -PassThru).WaitForExit()
    do {   # InstallShield 會再啟動其他程序，等全部結束
        Start-Sleep -Seconds 3
        $busy = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '^(setup|ISBEW64|IDriver|ISSetup|_IS.*)$' }
    } while ($busy)
    Write-Host '原廠安裝程式已結束。' -ForegroundColor Green
}

if (-not (Test-Path (Join-Path $Bin 'zh'))) {
    Write-Host "找不到 ROBOGUIDE：$Bin" -ForegroundColor Red
    Write-Host '請先安裝 ROBOGUIDE，或用 -Bin 指定 ROBOGUIDE 的 bin 資料夾。'
    exit 1
}
$dst    = Join-Path $Bin 'zh-TW'
$marker = Join-Path $dst 'language.txt'

# ---------- 2. 顯示目前語言並選擇 ----------
$current = 'zh-CN'
if (Test-Path $dst) { $current = if (Test-Path $marker) { (Get-Content $marker -TotalCount 1).Trim() } else { 'zh-TW' } }
Write-Host ("目前介面語言：" + $names[$current])

if (-not $Lang) {
    Write-Host ''
    Write-Host '請選擇 ROBOGUIDE 的介面語言：'
    Write-Host '  [1] 繁體中文（台灣用語）'
    Write-Host '  [2] 簡體中文（原廠）'
    Write-Host '  [3] English'
    Write-Host '  [4] 日本語'
    Write-Host '  [Enter] 不變更'
    $c = Read-Host '輸入數字'
    switch ($c.Trim()) {
        '1' { $Lang = 'zh-TW' } '2' { $Lang = 'zh-CN' } '3' { $Lang = 'en' } '4' { $Lang = 'ja' }
        default { Write-Host '未變更語言。'; exit 0 }
    }
}
if ($Lang -eq $current) { Write-Host ("介面已經是" + $names[$Lang] + "，不需要變更。"); exit 0 }

# ---------- 3. ROBOGUIDE 執行中會鎖住語言檔 ----------
$fanucRoot = Split-Path (Split-Path $Bin -Parent) -Parent
while (Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.Path -and $_.Path.StartsWith($fanucRoot, [StringComparison]::OrdinalIgnoreCase) }) {
    Write-Host 'ROBOGUIDE 正在執行，請先關閉 ROBOGUIDE 後按 Enter 繼續（輸入 q 取消）。' -ForegroundColor Yellow
    if ((Read-Host) -eq 'q') { exit 1 }
}

# ---------- 4. 套用 ----------
try {
    if ($Lang -eq 'zh-CN') {
        if (Test-Path $dst) { Remove-Item -LiteralPath $dst -Recurse -Force }
    }
    else {
        $src = @((Join-Path $PSScriptRoot 'src\Hant.cs'), (Join-Path $PSScriptRoot 'Hant.cs')) | Where-Object { Test-Path $_ } | Select-Object -First 1
        $csc = Join-Path $env:WINDIR 'Microsoft.NET\Framework\v4.0.30319\csc.exe'
        if (-not $src -or -not (Test-Path $csc)) { throw '找不到 Hant.cs 或 .NET Framework 4 編譯器。' }
        $tmp = Join-Path $env:TEMP ('RGLang_' + [guid]::NewGuid().ToString('N').Substring(0, 8))
        New-Item -ItemType Directory -Force -Path $tmp | Out-Null
        Copy-Item $src (Join-Path $tmp 'Hant.cs')
        Write-Host ("產生" + $names[$Lang] + "語言檔...")
        Push-Location $tmp
        & $csc /nologo /platform:x86 /out:Hant.exe Hant.cs | Out-Null
        $ok = ($LASTEXITCODE -eq 0)
        Pop-Location
        if (-not $ok) { throw '編譯轉換工具失敗。' }
        & (Join-Path $tmp 'Hant.exe') $Lang $Bin (Join-Path $tmp 'out') | Out-Null
        if ($LASTEXITCODE -ne 0) { throw '產生語言檔失敗。' }
        Set-Content -Path (Join-Path $tmp 'out\language.txt') -Value $Lang -Encoding ASCII
        if (Test-Path $dst) { Remove-Item -LiteralPath $dst -Recurse -Force }
        Copy-Item (Join-Path $tmp 'out') $dst -Recurse
        Remove-Item -LiteralPath $tmp -Recurse -Force
    }
}
catch {
    Write-Host ("失敗：" + $_.Exception.Message) -ForegroundColor Red
    if ($_.Exception -is [UnauthorizedAccessException]) { Write-Host '請以系統管理員身分執行（使用 Select_Language.bat）。' }
    exit 1
}

# ---------- 5. 確認結果 ----------
$now = 'zh-CN'
if (Test-Path $dst) { $now = if (Test-Path $marker) { (Get-Content $marker -TotalCount 1).Trim() } else { 'zh-TW' } }
if ($now -eq $Lang) {
    Write-Host ("完成：介面語言已設為" + $names[$Lang] + "。重新開啟 ROBOGUIDE 即可生效。") -ForegroundColor Green
    exit 0
}
Write-Host '語言沒有變更成功。' -ForegroundColor Red
exit 1
