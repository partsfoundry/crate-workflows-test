# crate_workflows_test

[![check](https://github.com/partsfoundry/crate-workflows-test/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/partsfoundry/crate-workflows-test/actions/workflows/ci.yml?query=branch%3Amain)
[![proofs](https://github.com/partsfoundry/crate-workflows-test/actions/workflows/proofs.yml/badge.svg?branch=main)](https://github.com/partsfoundry/crate-workflows-test/actions/workflows/proofs.yml?query=branch%3Amain)
[![license](https://img.shields.io/badge/license-MIT%20OR%20Apache--2.0-blue.svg)](https://github.com/partsfoundry/crate-workflows-test#license)
[![minimum Rust version](https://img.shields.io/badge/rust-1.85%2B-blue.svg)](https://github.com/partsfoundry/crate-workflows-test/blob/main/Cargo.toml)

The reference canary for the shared crate workflows of partsfoundry/crate-workflows: one function
with its tests, one proof, and a falsification patch. This repository adopts releases of
partsfoundry/crate-workflows so that every shared workflow runs against it. The rule is to adopt
each release before any crate depends on it; `CHANGELOG.md` lists the adoptions and the releases
skipped. It stays in place as the organization's canary; no plan deletes it. Its release path runs with `dry-run` only, and the
manifest carries `publish = false`, so the rehearsal takes the `cargo package` path and nothing
here reaches crates.io.

## EXAMPLES

```rust
assert_eq!(crate_workflows_test::saturating_add_percent(30, 40), 70);
assert_eq!(crate_workflows_test::saturating_add_percent(60, 60), 100);
```

## What is proven

- The result of `saturating_add_percent` never exceeds 100 for every first percentage up to 100
  and every second byte. The Kani harness `proofs::saturating_add_percent_capped` carries the
  proof, and the falsification patch turns it red at its assertion.

## Building and testing

The crate needs Rust installed with `rustup` and a C toolchain; on Debian or Ubuntu, install the
toolchain with `apt-get update` and `apt-get install build-essential`. The minimum Rust version is
1.85.

```sh
cargo build
cargo test
```

### Running the proofs

The proof uses Kani 0.68.0. Install it before the first `cargo kani`, with network access for the
setup step:

```sh
cargo install --locked kani-verifier --version 0.68.0
cargo kani setup
```

Run every proof, or one harness by name:

```sh
cargo kani
cargo kani --harness saturating_add_percent_capped
```

The one proof finishes in seconds. A passing run prints `VERIFICATION:- SUCCESSFUL`. Before that
it shows `warning: use of an unstable feature` and `SAT checker: instance is SATISFIABLE`; neither
is a failure.

### Running one falsification patch

The patch is `falsifications/src.proofs.saturating_add_percent_capped.patch`. It weakens the clamp
so the harness fails at its own assertion. Apply it, run the proof to see the failure, and undo it:

```sh
patch -p1 --no-backup-if-mismatch < falsifications/src.proofs.saturating_add_percent_capped.patch
cargo kani   # fails at assertion failed: saturating_add_percent(a, b) <= 100
patch -R -p1 --no-backup-if-mismatch < falsifications/src.proofs.saturating_add_percent_capped.patch
```

## BUGS

- The crate proves the workflows, not the function. Nothing here is a claim about percentage
  arithmetic worth depending on.

## Minimum Rust version

Rust 1.85. Install the toolchain with `rustup toolchain install 1.85 --profile minimal`, then run
`cargo +1.85 test`.

## License

Licensed under either of the MIT license ([LICENSE-MIT](LICENSE-MIT)) or the Apache License,
Version 2.0 ([LICENSE-APACHE](LICENSE-APACHE)), at your option.
