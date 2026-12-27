# Contributing

Issues first: the bug report and feature request forms are the front door, and blank issues are
off so a report lands in a shape somebody can act on. Changes go through pull requests; the
shared workflows are the gate, and a red job names its own fix.

## Who contributes

Outside contributions are welcome and are reviewed by what the diff does and what the proofs say.
Contributors may use any tools they like. Whether to say which is up to the author; the project
neither requires nor forbids it.

The maintainers' own agents end every commit message with a `Co-Authored-By:` trailer that names
the model. The `.githooks/commit-msg` hook holds them to it. The hook is off in a fresh clone, and
`git config core.hooksPath .githooks` enables it. Once enabled, it refuses every message without
the trailer, whoever wrote it. An outside contributor needs neither the hook nor the trailer.

## What the gates will ask of a change

- The crate uses the standard library, is dual licensed `MIT OR Apache-2.0`, and is free of
  vocabulary from any other tree (the `standalone` job reads for it).
- A proof harness carries a falsification patch, or a reason of at least 200 characters that it
  cannot.
- A dependency new to the graph holds the pull request until a maintainer approves it, and so does a
  breaking change against the last release. The hold check stays red until the maintainer clears
  the hold.

## Running the gates locally

The gates are the jobs of the shared workflows in
[partsfoundry/crate-workflows](https://github.com/partsfoundry/crate-workflows). Each job and its
rules are in
[docs/reusable-workflows.md](https://github.com/partsfoundry/crate-workflows/blob/main/docs/reusable-workflows.md)
and [docs/nife-gates.md](https://github.com/partsfoundry/crate-workflows/blob/main/docs/nife-gates.md).
Clone that repository and check out the commit that `.github/workflows/` pins, then run these
commands from this repository's root, replacing `/path/to/crate-workflows` with the clone's path:

```sh
template=/path/to/crate-workflows
base=$(git merge-base HEAD origin/main)
python3 "$template/helpers/standalone.py" --manifest-dir . --allow-unpublished
python3 "$template/helpers/falsify.py" --check --exact-patches --require-regions
python3 "$template/helpers/falsify.py"
git diff --unified=1000000 "$base" HEAD | python3 "$template/helpers/architect-label-rules.py" --base-rev "$base" --owner partsfoundry
sh "$template/helpers/semver-rule.sh" Cargo.toml "$base" semver-findings.txt
sh "$template/helpers/held-on-check.sh" partsfoundry/crate-workflows-test 12
```

Replace `12` with the pull request number for the `Held on` check. The commands need `python3`, `jq`
and a logged-in GitHub command line tool, `gh`. Commit first: the dependency and semver rules compare
commits, not the working tree.

These commands do not cover every job. Also run `cargo fmt --check`,
`cargo clippy --all-targets -- -D warnings` and `cargo test`. The `coverage`, `miri build`,
`supply-chain` and `mutation-diff` jobs run on the pull request. The `clippy` job also lints
`src/proofs.rs`, which the local Clippy command does not compile.

- `standalone.py` checks the crate's files, manifest, vocabulary, rustfmt channel and README
  headings. The `standalone` job also runs rustdoc and the prose, naming, link and spelling checks,
  whose commands are in that job in the template's `.github/workflows/check.yml`.
- `falsify.py --check` checks each harness record and patch without Kani. `falsify.py` replays each
  patch and requires its harness to fail, after Kani is installed as `README.md` says.
- `architect-label-rules.py` exits 0 when a dependency new to the graph holds the pull request and 1
  when none is new. The labeler adds `needs-architect`, and a maintainer clears the hold.
- `semver-rule.sh` needs `cargo-semver-checks`, installed with
  `cargo install --locked cargo-semver-checks`. It compares against the last release. This crate has
  none, so the rule finds no break here, whatever the change. It can leave `semver-findings.txt`,
  `semver-report.txt` and `semver.err` in the working tree; delete them.
- `held-on-check.sh` reports each `Held on` line's target as merged or still holding, and prints
  nothing when there is no such line. The hold check also reads `needs-architect` and `held-by-lane`
  on the pull request.

## Git hooks

The repository keeps optional hooks in `.githooks/`. Enable them in your checkout with:

    git config core.hooksPath .githooks

Turn them off again with `git config --unset core.hooksPath`.

With them enabled, `commit-msg` requires a `Co-Authored-By:` trailer with a non-empty value on a
commit made from a shell where `CLAUDECODE=1`, `OPENCODE=1` or `HERMES_SESSION_ID` is set, and
leaves a commit with none of them set untouched; a merge commit is exempt. The `pre-commit`,
`pre-merge-commit` and `pre-push` hooks refuse a commit, merge or push in a worktree whose open pull
request names another lane owner than the worktree's `lane.owner`; they allow where `lane.owner` is
unset, as in a contributor's checkout. The hooks run only in your local checkout, and no pull
request check depends on them.
