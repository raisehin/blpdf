param([string]$Pdf, [int]$Runs = 3)
$ErrorActionPreference = 'Stop'
if (-not $Pdf) { Write-Error 'usage: bench.ps1 -Pdf <file.pdf> [-Runs <n>]'; exit 1 }
if ($Runs -lt 1) { Write-Error '-Runs must be at least 1'; exit 1 }
$blpdf = Join-Path $PSScriptRoot 'blpdf.exe'
$tmp = [System.IO.Path]::GetTempPath()
$bo = Join-Path $tmp 'bench-blpdf.txt'

function Measure-Median([string]$Exe, [string[]]$CmdArgs, [int]$Count) {
    # 2 warm-up runs (not counted), then $Count timed runs -> median
    & $Exe @CmdArgs | Out-Null
    & $Exe @CmdArgs | Out-Null
    $times = New-Object System.Collections.Generic.List[double]
    for ($i = 0; $i -lt $Count; $i++) {
        $sw = [System.Diagnostics.Stopwatch]::StartNew()
        & $Exe @CmdArgs | Out-Null
        $sw.Stop()
        $times.Add($sw.Elapsed.TotalMilliseconds)
    }
    $sorted = @($times | Sort-Object)
    $mid = [int](($sorted.Count - 1) / 2)
    return @{ runs = @($times.ToArray()); median = $sorted[$mid] }
}

Write-Output "PDF: $Pdf"
Write-Output ("Size: {0:N2} MB" -f ((Get-Item -LiteralPath $Pdf).Length / 1MB))
$b = Measure-Median $blpdf @($Pdf, '-o', $bo) $Runs
Write-Output ("blpdf runs (ms): {0} | median: {1:N2} ms" -f (($b.runs | ForEach-Object { '{0:N2}' -f $_ }) -join ', '), $b.median)
Write-Output ("blpdf output: {0} bytes" -f (Get-Item $bo).Length)
