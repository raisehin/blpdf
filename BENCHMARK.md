# bpdf vs zpdf benchmark

PDF: Baseten's *Inference Engineering* guide: `C:\Users\rhais\Downloads\Inference Engineering.pdf` (259 pages, 23.03 MB)
Method: 2 warm-up runs (not counted), then 3 timed runs with `[System.Diagnostics.Stopwatch]` around `zpdf.exe extract -o out.txt <pdf>` and `bpdf.exe <pdf> -o out.txt`. Median of the 3 runs shown.

## Run A
| Tool | Runs (ms) | Median (ms) |
|---|---|---|
| zpdf (Zig) | 706.48, 707.62, 730.45 | **707.62** |
| bpdf (BuildLang) | 183.92, 180.26, 181.65 | **181.65** |

bpdf **3.90x faster**.

## Run B (confirmation)
| Tool | Runs (ms) | Median (ms) |
|---|---|---|
| zpdf (Zig) | 668.72, 708.93, 657.97 | **668.72** |
| bpdf (BuildLang) | 234.93, 185.54, 200.93 | **200.93** |

bpdf **3.33x faster**.

Output: zpdf 332,845 bytes; bpdf 232,270 bytes (text-layer, no OCR).
Reproduce: `powershell -ExecutionPolicy Bypass -File bench.ps1 -Pdf "C:\Users\rhais\Downloads\Inference Engineering.pdf"`
