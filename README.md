# crate_workflows_test

[![check](https://github.com/partsfoundry/crate-workflows-test/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/partsfoundry/crate-workflows-test/actions/workflows/ci.yml?query=branch%3Amain)
[![proofs](https://github.com/partsfoundry/crate-workflows-test/actions/workflows/proofs.yml/badge.svg?branch=main)](https://github.com/partsfoundry/crate-workflows-test/actions/workflows/proofs.yml?query=branch%3Amain)
[![license](https://img.shields.io/badge/license-MIT%20OR%20Apache--2.0-blue.svg)](https://github.com/partsfoundry/crate-workflows-test#license)
[![minimum Rust version](https://img.shields.io/badge/rust-1.85%2B-blue.svg)](https://github.com/partsfoundry/crate-workflows-test/blob/main/Cargo.toml)

The reference canary for the shared crate workflows of
[partsfoundry/crate-workflows](https://github.com/partsfoundry/crate-workflows): one function with
its tests, one proof, and two falsification patches. This repository adopts releases of the template so
that every
[shared workflow](https://github.com/partsfoundry/crate-workflows/tree/main/.github/workflows) runs
against it. The rule is to adopt each release before any crate depends on it; `CHANGELOG.md` lists
the adoptions and the releases skipped. It stays in place as the organization's canary; no plan
deletes it. Its release path runs with `dry-run` only, and the manifest carries `publish = false`,
so the rehearsal takes the `cargo package` path and nothing here reaches crates.io.

## EXAMPLES

The crate is not published, so a project adds it by path from a local clone. In an empty directory,
clone this repository and create the project beside the clone:

```sh
git clone https://github.com/partsfoundry/crate-workflows-test
cargo new use-example
cd use-example
cargo add --path ../crate-workflows-test
```

Put this in `src/main.rs` and run it with `cargo run`:

```rust
fn main() {
    assert_eq!(crate_workflows_test::saturating_add_percent(30, 40), 70);
    assert_eq!(crate_workflows_test::saturating_add_percent(60, 60), 100);
}
```

`cargo run` prints nothing when the assertions hold. This repository's `cargo test` compiles and
runs this README example as a documentation test, along with the example in `src/lib.rs`.

## What is proven

- The result of `saturating_add_percent` is the exact sum of its two arguments when the sum is at
  most 100, and 100 when it is above. The Kani harness
  `proofs::saturating_add_percent_capped` carries the proof, and each falsification patch turns it
  red at its assertion.

## Building and testing

The crate needs Rust installed with `rustup` and a C toolchain; on Debian or Ubuntu, install the
toolchain with `apt-get update` and `apt-get install build-essential`. The minimum Rust version is
1.85.

```sh
cargo build
cargo test
```

### Running the proofs

The proof uses Kani 0.69.0. Install it before the first `cargo kani`, with network access for the
setup step:

```sh
cargo install --locked kani-verifier --version 0.69.0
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

Two patches break the function, and each makes the harness fail at its own assertion.
`falsifications/src.proofs.saturating_add_percent_capped.patch` weakens the clamp.
`falsifications/src.proofs.saturating_add_percent_capped.below_the_cap.patch` returns 0 for a sum
of at most 100. Apply one, run the proof to see the failure, and undo it. The commands below use
the first:

```sh
patch -p1 --no-backup-if-mismatch < falsifications/src.proofs.saturating_add_percent_capped.patch
cargo kani   # fails at assertion failed: saturating_add_percent(a, b) == expected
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
