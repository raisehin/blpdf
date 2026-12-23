# bpdf TLA models

Bounded models of `bpdf`'s state machines, checked with `tla-build` (Odin).

## Run

```
tla-build check tla\content_stream.tla.bld --no-cache
tla-build check tla\parse_lit.tla.bld --no-cache
tla-build check tla\parse_hex.tla.bld --no-cache
tla-build check tla\bit_reader.tla.bld --no-cache
```

`*.tla` and `*.cfg` files are emitted for TLC as well.

## Models and results

| Model | Source | States | Result |
|---|---|---|---|
| `content_stream.tla.bld` | `extract_content` (`bpdf_core.bld:155-234`) | 146 | pass (safety, monotonic position, liveness) |
| `parse_lit.tla.bld` | `parse_lit` (`bpdf_core.bld:82-134`) | 67 | pass (depth >= 0, monotonic position, liveness) |
| `parse_hex.tla.bld` | `parse_hex` (`bpdf_core.bld:136-152`) | 49 | pass (hi-nibble range, monotonic position, liveness) |
| `bit_reader.tla.bld` | `BitReader` / `inflate_huffman_block` (`inflate.bld:4-44, 301-344`) | 243 | pass (underflow fixed; was a violation) |

## Finding: `BitReader::get_bits` underflow at EOF (fixed)

`fill(n)` cannot add bytes once `pos` reaches the stream end, and `get_bits` used to subtract `n` without checking `bitcnt >= n`. In the model, `GetBitsExtraAtEOF` reproduced this in 13 steps: `bitcnt = 4`, `pos = 4`, request 5 bits → `bitcnt = -1`, breaking `BitCountValid`.

`get_bits` now fails closed when `bitcnt < n` after `fill(n)`, and the model's extra-bit action requires `bitcnt >= 5`. The model passes in 243 states.
