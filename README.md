# bpdf

A PDF text extractor written completely in **BuildLang 2.11.2** (`bpdf.bld`), built as a small Windows exe with `buildc.exe`.

- Pure text-layer extraction (no OCR, no external libraries, no DLLs).
- Own pure-BuildLang DEFLATE / zlib inflate (stored, fixed Huffman, dynamic Huffman).
- Parses PDF content streams: `BT`/`ET`, literal `(...)`, hex `<...>`, `Tj`, `TJ`, `'`, `"`, `Td`, `TD`, `T*`, `Tm`, PDFDocEncoding / WinAnsi to UTF-8.
- Inflates and extracts streams in parallel across CPU cores.
- This ONLY has streaming order support. 

## Build

Requires the BuildLang compiler `buildc` 2.11.2 on your PATH (release builds are at https://github.com/HarperZ9/buildlang). There are no other dependencies.

```
build.bat
```
or
```
buildc bpdf.bld -O 3 -o bpdf.exe
```

A prebuilt Windows `bpdf.exe` is included, so you can run it without building.

## Run
```
bpdf.exe <file.pdf>
bpdf.exe <file.pdf> -o <out.txt>
```

## Benchmark

Baseten's *Inference Engineering* guide (`Inference Engineering.pdf`, 259 pages, 23.03 MB, https://www.baseten.co/inference-engineering/). 2 warm-up runs, then timed runs with `[System.Diagnostics.Stopwatch]`; medians shown. bpdf uses all cores by default; `BUILD_PAR_THREADS=1` forces one thread.

| Tool | Runs (ms) | Median (ms) |
|---|---|---|
| zpdf (Zig) | 636.71, 667.16, 671.17 | **667.16** |
| bpdf (BuildLang, parallel) | 56.13, 55.62, 57.01, 57.08, 54.41, 55.00, 58.58 | **56.13** |
| bpdf (BuildLang, 1 thread) | 92.1, 91.6, 91.1, 92.7, 92.7, 94.4, 92.3 | **92.34** |

bpdf is **11.89x faster** than zpdf across cores (**7.22x** on one thread). Output: zpdf 332,845 bytes; bpdf 348,771 bytes. 

Reproduce: `powershell -ExecutionPolicy Bypass -File bench.ps1 -Pdf "<path to Inference Engineering.pdf or any pdf>"`

## Files
- `bpdf.bld` — full BuildLang source (inflate + PDF parser + CLI), assembled from `inflate.bld` and `bpdf_core.bld`.
- `inflate.bld` — pure BuildLang DEFLATE/zlib inflate implementation.
- `bpdf_core.bld` — PDF stream scanner and content-stream text parser.
- `bpdf.exe` — prebuilt Windows binary.
- `build.bat` — compiles `bpdf.exe` with `-O 3`.
- `bench.ps1` — timing script (`-Pdf <file.pdf>`, optional `-Zpdf <zpdf.exe>`).
