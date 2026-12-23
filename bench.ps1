param([string]$Pdf = 'C:\Users\rhais\Downloads\ASSIGN_Ethnographic Assignment_fall_2026_02_03_04.pdf')
$ErrorActionPreference = 'Stop'
$zpdf = 'C:\Users\rhais\Documents\zpdf\zig-out\bin\zpdf.exe'
$bpdf = 'C:\Users\rhais\Documents\bpdf-zpdf\bpdf.exe'
$tmp = Join-Path $env:TEMP 'opencode'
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
$z = Measure-Median $zpdf @('extract', '-o', $zo, $Pdf) $zo
$b = Measure-Median $bpdf @($Pdf, '-o', $bo) $bo
Write-Output ("zpdf runs (ms): {0} | median: {1:N2} ms" -f (($z.runs | ForEach-Object { '{0:N2}' -f $_ }) -join ', '), $z.median)
Write-Output ("bpdf runs (ms): {0} | median: {1:N2} ms" -f (($b.runs | ForEach-Object { '{0:N2}' -f $_ }) -join ', '), $b.median)
Write-Output ("zpdf output: {0} bytes | bpdf output: {1} bytes" -f (Get-Item $zo).Length, (Get-Item $bo).Length)
if ($b.median -lt $z.median) {
    Write-Output ("bpdf is {0:N2}x FASTER than zpdf" -f ($z.median / $b.median))
} else {
    Write-Output ("bpdf is {0:N2}x SLOWER than zpdf" -f ($b.median / $z.median))
}
