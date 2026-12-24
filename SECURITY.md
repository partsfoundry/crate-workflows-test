# Security policy

This repository is the unpublished fixture crate for the shared crate workflows of
partsfoundry/crate-workflows. It ships no library to crates.io: `Cargo.toml` carries
`publish = false`, and the crate's whole surface is one function, `saturating_add_percent`, with
its tests and one Kani proof. A security report here is about a way to make the proof verify a
property that does not hold, or a way to make the crate's checks pass when they should refuse.
Report through GitHub's private vulnerability reporting, which this repository has enabled. What
you get back is a real person reading the report, not a triage queue.

Two facts about how this code is written are worth knowing before you read it. Most of it was
written by AI agents working in parallel, with one human reviewing the design and the
outcomes. And every property the crate claims is a Kani harness in the tree, with a falsification
patch that shows what turns it red; a report that contradicts a harness is also a bug in the
harness, and both halves are interesting.

## Supported versions

This repository has no releases and no tags, and it publishes nothing to crates.io, so there is no
released version to support yet. Before the first release, the supported version is the newest
commit on `main`; a fix lands there as a new commit, and no version bump exists to take.
