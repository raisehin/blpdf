param([string]$Pdf, [string]$Zpdf)
$ErrorActionPreference = 'Stop'
if (-not $Pdf) { Write-Error 'usage: bench.ps1 -Pdf <file.pdf> [-Zpdf <zpdf.exe>]'; exit 1 }
$bpdf = Join-Path $PSScriptRoot 'bpdf.exe'
$zexe = $null
if ($Zpdf -and (Test-Path -LiteralPath $Zpdf)) { $zexe = $Zpdf }
elseif (Get-Command zpdf -ErrorAction SilentlyContinue) { $zexe = (Get-Command zpdf).Source }
$tmp = [System.IO.Path]::GetTempPath()
$zo = Join-Path $tmp 'bench-zpdf.txt'
$bo = Join-Path $tmp 'bench-bpdf.txt'

function Measure-Median([string]$Exe, [string[]]$CmdArgs, [string]$OutFile) {
    # 2 warm-up runs (not counted), then 3 timed runs -> median
    & $Exe @CmdArgs | Out-Null
    & $Exe @CmdArgs | Out-Null
    $times = New-Object System.Collections.Generic.List[double]
    for ($i = 0; $i -lt 3; $i++) {
        $sw = [System.Diagnostics.Stopwatch]::StartNew()
        & $Exe @CmdArgs | Out-Null
        $sw.Stop()
        $times.Add($sw.Elapsed.TotalMilliseconds)
    }
    $sorted = $times | Sort-Object
    return @{ runs = @($times.ToArray()); median = $sorted[1] }
}

Write-Output "PDF: $Pdf"
Write-Output ("Size: {0:N2} MB" -f ((Get-Item -LiteralPath $Pdf).Length / 1MB))
$b = Measure-Median $bpdf @($Pdf, '-o', $bo) $bo
Write-Output ("bpdf runs (ms): {0} | median: {1:N2} ms" -f (($b.runs | ForEach-Object { '{0:N2}' -f $_ }) -join ', '), $b.median)
Write-Output ("bpdf output: {0} bytes" -f (Get-Item $bo).Length)
if ($zexe) {
    $z = Measure-Median $zexe @('extract', '-o', $zo, $Pdf) $zo
    Write-Output ("zpdf runs (ms): {0} | median: {1:N2} ms" -f (($z.runs | ForEach-Object { '{0:N2}' -f $_ }) -join ', '), $z.median)
    Write-Output ("zpdf output: {0} bytes" -f (Get-Item $zo).Length)
    if ($b.median -lt $z.median) {
        Write-Output ("bpdf is {0:N2}x FASTER than zpdf" -f ($z.median / $b.median))
    } else {
        Write-Output ("bpdf is {0:N2}x SLOWER than zpdf" -f ($b.median / $z.median))
    }
}
