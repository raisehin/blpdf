# bpdf-zpdf

A PDF text extractor written completely in **BuildLang 2.11.2** (`bpdf.bld`), built as a small Windows exe with `buildc.exe`.

- Pure text-layer extraction (no OCR, no external libraries, no DLLs).
- Own pure-BuildLang DEFLATE / zlib inflate (stored, fixed Huffman, dynamic Huffman).
- Parses PDF content streams: `BT`/`ET`, literal `(...)`, hex `<...>`, `Tj`, `TJ`, `'`, `"`, `Td`, `TD`, `T*`, `Tm`, PDFDocEncoding / WinAnsi to UTF-8.

## Build
```
build.bat
```
or
```
C:\Users\rhais\Documents\buildlang-v2.11.2-x86_64-pc-windows-msvc\buildc.exe bpdf.bld -O 3 -o bpdf.exe
```

## Run
```
bpdf.exe <file.pdf>
bpdf.exe <file.pdf> -o <out.txt>
```

## Benchmark

Benchmarked with Baseten's *Inference Engineering* guide (23.03 MB, 259 pages):

| Tool | Median | Output |
|---|---|---|
| zpdf (Zig) | 667.16 ms | 332,845 bytes |
| bpdf (BuildLang) | 79.62 ms | 232,270 bytes |

bpdf is **8.38x faster** than zpdf. Times are medians of 3 timed runs after 2 warm-ups.

## Files
- `bpdf.bld` — full BuildLang source (inflate + PDF parser + CLI), assembled from `inflate.bld` and `bpdf_core.bld`.
- `inflate.bld` — pure BuildLang DEFLATE/zlib inflate implementation.
- `bpdf_core.bld` — PDF stream scanner and content-stream text parser.
- `build.bat` — compiles `bpdf.exe` with `-O 3`.
