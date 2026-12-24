# BLPDF — Fast PDF Text Extraction in BuildLang

**BLPDF** is a dependency-free PDF text extraction library and CLI written entirely in
[BuildLang](https://github.com/HarperZ9/buildlang) 2.11.2. It parses the PDF text layer
with its own pure-BuildLang DEFLATE/zlib inflate implementation and extracts streams in
parallel across CPU cores.

**Benchmark: 66.96 ms median** to extract 489,793 bytes of text from a 259-page,
23 MB PDF (2 warm-ups + 25 timed runs, single machine).

No OCR. No external libraries. No DLLs. Just a ~100 KB Windows executable and one
`.bld` source file.

---

## Why BLPDF

Most PDF text extractors either shell out to a heavyweight library, require a runtime,
or bundle native dependencies. BLPDF is:

- **Pure BuildLang** — one source file, compiled with `buildc` to a native exe.
- **Dependency-free** — includes its own DEFLATE/zlib inflate (stored, fixed Huffman,
  dynamic Huffman blocks).
- **Parallel** — inflates and extracts streams concurrently across all CPU cores.
- **Small** — no third-party DLLs, no runtime, no install step.
- **Portable** — single prebuilt `BLPDF.exe` included in the repo.

## Benchmark

Measured on [Baseten's *Inference Engineering* guide](https://www.baseten.co/inference-engineering/)
(`Inference Engineering.pdf`, 259 pages, 23.03 MB) using `[System.Diagnostics.Stopwatch]`
with 2 warm-up runs followed by timed runs. Medians shown.

| Tool | Runs | Median (ms) | Output |
|---|---|---|---|
| **BLPDF (BuildLang, parallel)** | 25 | **66.96** | 489,793 bytes |
| BLPDF (`BUILD_PAR_THREADS=1`) | — | *pending* | — |
| zpdf | — | *pending re-measurement* | — |

Repeated 25-run medians on the same machine: **66.90 ms**, **67.11 ms**, **66.96 ms**.

> The zpdf row is pending re-measurement on the current build under identical
> conditions (same machine, same PDF, same run count). The historical numbers were
> taken against an older build with different output and are intentionally not
> republished until both tools are benchmarked side by side.

Reproduce:

```powershell
powershell -ExecutionPolicy Bypass -File bench.ps1 -Pdf "<path to any pdf>" -Runs 25