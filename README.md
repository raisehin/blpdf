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

Baseten's *Inference Engineering* guide (`Inference Engineering.pdf`, 259 pages, 23.03 MB, https://www.baseten.co/inference-engineering/). 2 warm-up runs, then timed runs with `[System.Diagnostics.Stopwatch]`; medians shown. bpdf uses all cores by default; `BUILD_PAR_THREADS=1` forces one thread. The bpdf rows are medians of 25 runs on the same machine.

| Tool | Runs | Median (ms) |
|---|---|---|
| zpdf (Zig) | 3 | **667.16** |
| bpdf (BuildLang, parallel) | 25 | **50.56** |
| bpdf (BuildLang, 1 thread) | 25 | **86.79** |

bpdf is **13.20x faster** than zpdf across cores (**7.69x** on one thread). Output: zpdf 332,845 bytes; bpdf 348,771 bytes.

Reproduce: `powershell -ExecutionPolicy Bypass -File bench.ps1 -Pdf "<path to Inference Engineering.pdf or any pdf>" -Runs 25`

## Files
- `bpdf.bld` — full BuildLang source (inflate + PDF parser + CLI), assembled from `inflate.bld` and `bpdf_core.bld`.
- `inflate.bld` — pure BuildLang DEFLATE/zlib inflate implementation.
- `bpdf_core.bld` — PDF stream scanner and content-stream text parser.
- `bpdf.exe` — prebuilt Windows binary.
- `build.bat` — compiles `bpdf.exe` with `-O 3`.
- `bench.ps1` — timing script (`-Pdf <file.pdf>`, optional `-Runs <n>`).
