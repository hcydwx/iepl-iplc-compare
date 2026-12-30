<#
    render.ps1 —— 把 data/line-types.csv 渲染成 Markdown 对照表。

    用法：
      .\render.ps1                       # 输出全部列
      .\render.ps1 -Columns name,dedicated,latency,charging,fit
      .\render.ps1 -OutFile table.md     # 同时写入文件

    说明：README 里的对照表就是由本脚本从同一份 CSV 生成的，改 CSV 后重跑即可。
#>
[CmdletBinding()]
param(
    [string]$CsvPath = (Join-Path $PSScriptRoot "..\data\line-types.csv"),
    [string[]]$Columns = @("name", "layers", "dedicated", "bandwidth", "latency", "charging", "compliance", "fit"),
    [string]$OutFile = ""
)

$ErrorActionPreference = "Stop"
$rows = Import-Csv -Path $CsvPath | Sort-Object { [int]$_.order }
if (-not $rows) { throw "数据为空：$CsvPath" }

$headerMap = @{
    name       = "线路类型"
    layers     = "承载层"
    interface  = "接口"
    dedicated  = "是否独享"
    bandwidth  = "带宽"
    latency    = "时延特性"
    charging   = "计费方式"
    leadtime   = "开通周期"
    compliance = "合规要求"
    fit        = "适合谁"
}

$lines = @()
$titles = @()
foreach ($c in $Columns) {
    $t = if ($headerMap.ContainsKey($c)) { $headerMap[$c] } else { $c }
    $titles += $t
}

$lines += "| " + ($titles -join " | ") + " |"
$lines += "| " + (($titles | ForEach-Object { "---" }) -join " | ") + " |"

foreach ($r in $rows) {
    $cells = @()
    foreach ($c in $Columns) {
        $v = $r.$c
        if ($null -eq $v) { $v = "" }
        $cells += ($v -replace "\|", "\|")
    }
    $lines += "| " + ($cells -join " | ") + " |"
}

$lines | ForEach-Object { Write-Output $_ }

if ($OutFile) {
    $lines | Set-Content -Path $OutFile -Encoding UTF8
    Write-Host ("`n已写入：{0}" -f $OutFile)
}
