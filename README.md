# gunit

Compile-time unit-label safety for Gleam: a pure-Gleam unit-brand library with no FFI. Its guarantee is
compile-time label safety, not dimensional analysis or cross-quantity algebra.

## Owns

- Every physical-quantity and dimensionless semantic brand used by Gleam consumers, including a brand with
  one display unit or no conversion ladder.
- The conversions between units of one family, each factor stored once in its owning module.

## Refuses

- Entity identifiers, wire formats, UI tokens and external application state.
- Implicit conversion between different physical quantities.

## Catalog

One entry per capability in `docs/features/*.toml`, checked in CI by `scripts/verify_catalog.py`.

Browse the [catalog index](docs/features/index.md) for supported units, factors and precision limits.

Import `gunit/information_size` for byte-based `Bytes` and binary B/KiB/MiB/GiB/TiB conversions.
The constructors and decoder return a `Result` and reject negative or non-finite values.
Fractional values are allowed. Large integer counts can lose precision in floating-point arithmetic.

## Checks

Run `gleam test` for the library and `python3 scripts/verify_catalog.py` for the catalog.
