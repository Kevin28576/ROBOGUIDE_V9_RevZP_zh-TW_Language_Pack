param([string]$Bin = "${env:ProgramFiles(x86)}\FANUC\ROBOGUIDE\bin")
$dst = Join-Path $Bin 'zh-TW'
Write-Host ''
Write-Host '=== 移除 ROBOGUIDE 繁體中文語言包 ===' -ForegroundColor Cyan
if (Test-Path $dst) {
    Remove-Item -LiteralPath $dst -Recurse -Force
    Write-Host '已移除繁體中文語言包，ROBOGUIDE 會恢復為簡體中文介面。' -ForegroundColor Green
} else {
    Write-Host '沒有找到繁體中文語言包，不需要移除。'
}
