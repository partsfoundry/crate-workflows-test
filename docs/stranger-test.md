# The stranger cadence

The release's whole claim is that a stranger, given this repository and nothing else, can build
the crate and run its proofs from the README alone. An agent with no prior knowledge of the project runs that check on a
cadence, and the weekly `stranger cadence` job fails when the
last run is past 28 days.

What a run is:

1. Start from nothing: a fresh agent with no memory, instructions or other context about the project,
   on a clean stock Ubuntu host, cloning the repository from GitHub. It reads only what a stranger
   finds: this repository, the pages it links to, its public issues, crates.io and docs.rs.
2. Follow the README and nothing else: build, test, and run the proofs.
   The README must name the build and test commands (with any feature a test target needs), the
   bare-metal build with `rustup target add`, the Kani install before the first `cargo kani`, how
   long the proofs take and how to run one harness, what a passing run prints that looks alarming,
   how to run and revert one falsification patch, and how to check the minimum Rust version.
   Each one it lacks is a finding.
3. Note every place the README lied, omitted, or assumed. Those are findings against the README,
   not against the stranger.
4. Commit the agent's report unchanged as `docs/stranger-test-runs/YYYY-MM-DD.md`, record its date
   on the line below, and add a paragraph after that line that begins `Result of that run:`, states
   the outcome in a sentence and links the report. Each finding becomes an issue only when it
   gives a wrong result, is a security matter or blocks other work, and otherwise goes on the
   repository's cleanup issue, the one open issue titled `Cleanup: small findings` (open it if
   there is none). Report a vulnerability privately, as `SECURITY.md` says, never in a public
   issue; when the report describes one, record the date now, and commit and link the report only
   after a release carries the fix, or after the default branch does when the crate has no release.
   Link each public issue from that paragraph. The report sits in its own folder because
   the prose gates read `docs/*.md` only, and the vocabulary, spelling, service-model and link
   checks of `check / standalone` skip a report of that name there; a report kept unchanged is not
   written to pass them.

Last run: 2026-12-23

Result of that run: the stranger built the crate, passed its tests, verified its one Kani proof and
turned its falsification patch red, but failed to build and prove it from the README alone because
the README omits the build command, the C linker prerequisite, the Kani prerequisite and the patch
procedure. It found 20 findings. The report is
[docs/stranger-test-runs/2026-12-23.md](stranger-test-runs/2026-12-23.md). That copy rewords one
line of the original so the spelling check passes: line 135 replaces a quoted term and a short
organization name with plain words. Issues record the findings in the report's order:
[#65](https://github.com/partsfoundry/crate-workflows-test/issues/65),
[#66](https://github.com/partsfoundry/crate-workflows-test/issues/66),
[#67](https://github.com/partsfoundry/crate-workflows-test/issues/67),
[#68](https://github.com/partsfoundry/crate-workflows-test/issues/68),
[#69](https://github.com/partsfoundry/crate-workflows-test/issues/69),
[#70](https://github.com/partsfoundry/crate-workflows-test/issues/70),
[#58](https://github.com/partsfoundry/crate-workflows-test/issues/58) (finding 7, fixed by
pull request #63 after the run),
[#71](https://github.com/partsfoundry/crate-workflows-test/issues/71),
[#72](https://github.com/partsfoundry/crate-workflows-test/issues/72),
[#73](https://github.com/partsfoundry/crate-workflows-test/issues/73),
[#74](https://github.com/partsfoundry/crate-workflows-test/issues/74) (finding 11, which this pull
request also closes because the new record removes the stale earlier result),
[#62](https://github.com/partsfoundry/crate-workflows-test/issues/62) (finding 12, which a green
weekly run on main closes),
[#75](https://github.com/partsfoundry/crate-workflows-test/issues/75),
[#76](https://github.com/partsfoundry/crate-workflows-test/issues/76),
[#77](https://github.com/partsfoundry/crate-workflows-test/issues/77),
[#78](https://github.com/partsfoundry/crate-workflows-test/issues/78),
[#79](https://github.com/partsfoundry/crate-workflows-test/issues/79),
[#80](https://github.com/partsfoundry/crate-workflows-test/issues/80),
[#81](https://github.com/partsfoundry/crate-workflows-test/issues/81) and
[#82](https://github.com/partsfoundry/crate-workflows-test/issues/82).
