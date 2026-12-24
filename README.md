# BLPDF

A PDF text extractor written completely in **BuildLang 2.11.2** (`blpdf.bld`), built as a small Windows exe with `buildc.exe`.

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
buildc blpdf.bld -O 3 -o blpdf.exe
```

A prebuilt Windows `BLPDF.exe` is included, so you can run it without building.

## Run
```
BLPDF.exe <file.pdf>
BLPDF.exe <file.pdf> -o <out.txt>
```

## Benchmark

Baseten's *Inference Engineering* guide (`Inference Engineering.pdf`, 259 pages, 23.03 MB, https://www.baseten.co/inference-engineering/). 2 warm-up runs, then timed runs with `[System.Diagnostics.Stopwatch]`; medians shown. BLPDF uses all cores by default; `BUILD_PAR_THREADS=1` forces one thread. The BLPDF rows are medians of 25 runs on the same machine.

| Tool | Runs | Median (ms) |
|---|---|---|
| BLPDF (BuildLang, parallel) | 25 | **66.96** |

Repeated 25-run medians on the same machine: 66.90 ms, 67.11 ms, 66.96 ms. Output: BLPDF 489,793 bytes. (The historical zpdf comparison was measured against an older build with different output and has been removed pending re-measurement.)

Reproduce: `powershell -ExecutionPolicy Bypass -File bench.ps1 -Pdf "<path to Inference Engineering.pdf or any pdf>" -Runs 25`

## Files
- `blpdf.bld` — full BuildLang source (inflate + PDF parser + CLI), assembled from `inflate.bld` and `blpdf_core.bld`.
- `inflate.bld` — pure BuildLang DEFLATE/zlib inflate implementation.
- `blpdf_core.bld` — PDF stream scanner and content-stream text parser.
- `blpdf.exe` — prebuilt Windows binary.
- `build.bat` — compiles `blpdf.exe` with `-O 3`.
- `bench.ps1` — timing script (`-Pdf <file.pdf>`, optional `-Runs <n>`).
