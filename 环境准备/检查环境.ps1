# 环境准备\检查环境.ps1
# 只检查本机是否已安装 Man 语言工具链（lanc），不下载任何大文件。
# 用法：powershell -NoProfile -ExecutionPolicy Bypass -File 环境准备\检查环境.ps1
param(
    [string]$仓库根 = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = 'Stop'
$失败 = $false

$候选 = @()
$cmd = Get-Command lanc -ErrorAction SilentlyContinue
if ($cmd) { $候选 += $cmd.Source }
if ($env:MAN_HOME) {
    $候选 += (Join-Path $env:MAN_HOME 'bin\lanc.exe')
    $候选 += (Join-Path $env:MAN_HOME 'bin/lanc')
}
$候选 = $候选 | Where-Object { $_ -and (Test-Path $_) } | Select-Object -Unique

if (-not $候选) {
    "[FAIL] 未找到 lanc。请先安装 Man 语言 full 包（含私有 LLVM/LLD），再运行本脚本。"
    "       安装后设置 MAN_HOME，或把 bin 加入 PATH。"
    exit 1
}

$lanc = $候选[0]
"找到 lanc：$lanc"
try {
    $版本 = (& $lanc --version 2>&1 | Out-String).Trim()
    if ($版本) { $版本 -split "`n" | ForEach-Object { "  $_" } }
} catch {
    "[WARN] lanc 存在但 --version 失败：$($_.Exception.Message)"
    $失败 = $true
}

if ($env:MAN_HOME) { "MAN_HOME = $env:MAN_HOME" } else { "[提示] 未设置 MAN_HOME；建议安装器设置它，方便编辑器/构建定位。" }

if ($失败) { exit 1 }
"环境检查通过。"
exit 0
