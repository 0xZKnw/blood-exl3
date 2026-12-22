# blood-exl3

Experimental EXL3 inner matrix operations for macOS on Apple Silicon. Requires
Blood 0.0.19 and a Metal-capable GPU. The Makefile fetches
[blood-metal](https://github.com/0xZKnw/blood-metal) at the revision pinned in
`package.lock`. A separate local checkout is unnecessary.

```sh
make test
make bench
```

Create `exl3.Kernels.new(device)?` once, then `exl3.Matrix.new(rows, cols, rate2, .Mul1)?`.
Rows are input channels, columns are outputs. Both must be positive multiples
of 16. `rate2` is **twice** the bits per weight: 2, 4, …, 16 for `.Default`,
`.Mcg` or `.Mul1`; 3, 5 and 7 also work for `.Mul1`.

- `kernels.pack(enc, matrix, symbols, packed)?` takes 256 u16 symbols per
  tile in stream order. Only the low bits are used. Fractional rates alternate
  the smaller and larger widths, starting with the smaller one.
- `kernels.decode(enc, matrix, packed, states, values)?` writes u16 states
  and FP16 codewords, both in stream order. `matrix.packed_bytes()` gives
  the packed allocation size.
- `kernels.qmv(enc, matrix, packed, x, y)?` computes `x W` directly from
  packed tiles with FP16 vectors and FP32 accumulation. No dense scratch.
  Floating point reduction order can differ from other implementations.

Use distinct, non-overlapping buffers. The caller ends the encoder, submits,
waits before CPU reads and closes all resources including `kernels`.
This is the inner transform only: rotations, scaling, checkpoint loading
and model execution belong to the caller.

Tests compare all 27 supported combinations to a CPU reference. The benchmark
compares against a scalar Metal K4 Mul1 control on synthetic data, with three
warmups and 15 interleaved samples per variant. It measures one operation;
it does not measure model throughput. See [format attribution](exl3/NOTICE.md).
