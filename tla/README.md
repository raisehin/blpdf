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
| `bit_reader.tla.bld` | `BitReader` / `inflate_huffman_block` (`inflate.bld:4-44, 301-344`) | 243 | **violation found** |

## Finding: `BitReader::get_bits` underflow at EOF

`inflate.bld:27-37`:

```
fn get_bits(&mut self, n: i32) -> i32 {
    if n <= 0 { return 0; }
    self.fill(n);
    let mask: i32 = (1 << n) - 1;
    let v: i32 = self.bitbuf & mask;
    self.bitbuf = self.bitbuf >> n;
    self.bitcnt -= n;
    return v;
}
```

`fill(n)` cannot add bytes once `pos` reaches `data.len()`, and `get_bits` never checks `bitcnt >= n`. `inflate_huffman_block` only guards its loop with `has_bits(1)`, so a length/distance extra-bit read of up to 5 bits near the end of a truncated stream can subtract more bits than `bitcnt` holds. In the model, `GetBitsExtraAtEOF` reproduces this in 13 steps: `bitcnt = 4`, `pos = 4`, request 5 bits → `bitcnt = -1`, breaking `BitCountValid`.

A fix would be to return an error (or fail closed) in `get_bits` when `bitcnt < n` after `fill(n)`. No `bpdf` source files were changed.
