# gunit

Compile-time unit-label safety for Gleam: a pure-Gleam unit-brand library with no FFI. Its guarantee is
compile-time label safety, not dimensional analysis or cross-quantity algebra.

## Owns

- Every physical-quantity and dimensionless semantic brand used by Gleam consumers, including a brand with
  one display unit or no conversion ladder.
- The conversions between units of one family, each factor stored once in its owning module.

## Refuses

- Entity, member and section IDs (`gids` owns those), wire formats, UI tokens and COM unit state.
- Wire-unit authority: Rust's unit brands are the wire contract; gunit is the Gleam-side brand owner, not a
  second wire schema.
- App-local unit types or copied conversion tables in a consumer: a missing brand is added here.

## Catalog

One entry per capability in `docs/features/*.toml`, checked in CI by `scripts/verify_catalog.py`.

The [catalog index](docs/features/index.md) is written by hand. The information-size family exposes checked byte-base `Bytes`, typed negative/nonfinite refusals, a checked decoder and binary B/KiB/MiB/GiB/TiB conversions. Its source is the output of struct-core's unit generator, bound by the SHA-256 in its catalog entry; fractions are allowed and floating-point values are not exact integer counters beyond their representable precision. Import `gunit/information_size` and handle its Result-returning constructors.

To refresh it, copy struct-core's `docs/generated/unit-twins/gleam/information_size.gleam` over the module and record the new SHA-256.

## Shared library instruction gate

Local standing gate: `py -3.15 scripts/check.py`.

Set `REPO_SEED` to the absolute path of a reviewed repo-seed checkout containing
`scripts/sync_agents_block.py` and `shared/agents/library-family.md`. The local
gate checks this repository's generated library-family block against that source.
Missing source or block drift refuses the gate; there is no network or sibling-path fallback.
