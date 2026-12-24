# gunit agent contract

- Do read README.md before editing this library.
- Do use `docs/features/*.toml` as the capability catalog; calc intensity is mixed: conversions are calc and brand-only contracts are light.
- Never add TypeScript or another implementation language here; new information-size units are generated Gleam twins of Rust unit declarations through wire-codegen.
- Never hand-edit generated unit twins or code-derived factor facts; copy the module from struct-core's `docs/generated/unit-twins/gleam/` and record its SHA-256 as `producer_sha256` in its catalog entry.

<!-- shared:library-family:begin (generated from repo-seed shared/agents/library-family.md; do not edit) -->
## Shared library-family rules

- Do retain the presence literal `lf-T4M9-H6P2`.
- Do read D:\Code\Library\ROADMAP.md before changing this library's scope or public surface.
- Do read repo-seed `docs/rulings/library-family-current.md` through the reviewed checkout selected by `REPO_SEED`, then only the group files the task needs; search the history `library-family.md` by ruling id, never read it whole; project-only decisions stay local.
<!-- shared:library-family:end -->

- Do run `py -3.15 scripts/check.py`; `REPO_SEED` must name an absolute reviewed repo-seed checkout containing the shared-block generator, family block, coordinator process tools and seed gate boundary.
