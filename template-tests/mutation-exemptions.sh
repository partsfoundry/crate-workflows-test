#!/bin/sh
# shellcheck shell=sh
#
# template-tests/mutation-exemptions.sh: the template's mutation exemption gate and its refusal of
# cargo-mutants output, run against this crate with the real cargo-mutants.
#
#     sh template-tests/mutation-exemptions.sh <template checkout>
#
# The template checkout is partsfoundry/crate-workflows at the commit this repository's callers pin.
# Run from the repository root. Four cases, each on a copy of the repository in a scratch directory:
#
# - an entry keyed by the mutation stays on its mutant when a line is added above the function,
#   where an entry keyed by the line goes stale and lets the survivor through;
# - an entry that names a mutant the tests catch is stale, and the full run refuses it;
# - an entry keyed by the line is still accepted, with a warning in the log;
# - a commit that adds a file under mutants.out/ or mutants.out.old/ is refused, ignored or not.
#
# Prerequisites, on PATH, besides the base tools of a Linux system (GNU sed among them):
#
# - git;
# - a Rust toolchain with cargo and rustc, able to build this crate, from https://rustup.rs;
# - cargo-mutants 27.1.0, on PATH or in cargo's own bin directory, the version
#   .github/workflows/template-tests.yml installs:
#
#       cargo install --locked cargo-mutants@27.1.0
#
# - python3, for the template's helpers/mutants_gate.py; on Debian or Ubuntu:
#
#       apt-get install python3
#
# The script checks for git, cargo, rustc, cargo-mutants and python3 before it runs, and names a
# missing tool with how to install it. A cargo-mutants run that fails prints its output.
#
# Exit 0 when every case comes out as it should, 1 at the first that does not.

set -eu

for tool in git cargo rustc cargo-mutants python3; do
	command -v "$tool" >/dev/null 2>&1 || {
		# cargo also finds a subcommand in its own bin directory, which PATH need not name.
		[ "$tool" = cargo-mutants ] && [ -x "${CARGO_HOME:-${HOME:-}/.cargo}/bin/cargo-mutants" ] && continue
		case "$tool" in
		git) hint='install it with your package manager, for example: apt-get install git' ;;
		cargo | rustc) hint='install a Rust toolchain with rustup, from https://rustup.rs' ;;
		cargo-mutants) hint='install version 27.1.0 with: cargo install --locked cargo-mutants@27.1.0' ;;
		python3) hint='install Python 3 with your package manager, for example: apt-get install python3' ;;
		*) hint='install it with your package manager' ;;
		esac
		echo "mutation-exemptions: $tool is not on PATH; $hint" >&2
		exit 1
	}
done

template="$(cd "$1" && pwd)"
here="$(pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
survivor='src/lib.rs: replace > with >= in saturating_add_percent # at 100 both arms return 100'
caught='src/lib.rs: replace > with < in saturating_add_percent # caught by the tests, so stale'

fail() {
	cat "$work/out" 2>/dev/null || true
	echo "mutation-exemptions: $1" >&2
	exit 1
}

# A copy of the tree, one line added above the function, and a full cargo-mutants run over it.
mkdir -p "$work/tree"
git -C "$here" archive HEAD | tar -x -C "$work/tree"
cd "$work/tree"
line="$(grep -n '    if sum > 100' src/lib.rs | cut -d: -f1)"
[ -n "$line" ] || fail "src/lib.rs no longer holds the clamp this test exempts"
sed -i '1i // A line added above every mutant.' src/lib.rs
"$template/helpers/cargo-mutants.sh" --output "$work" >"$work/out" 2>&1 || rc=$?
case "${rc:-0}" in 0 | 2 | 3) ;; *) fail "cargo mutants exited $rc" ;; esac
moved=$((line + 1))
grep -q "src/lib.rs:$moved:[0-9]*: replace > with >= in saturating_add_percent" "$work/mutants.out/missed.txt" ||
	fail "the clamp's survivor is not at line $moved after the insertion"

judge() {
	# $1 = label, $2 = expected exit, then the exempts file's text.
	printf '%s\n' "$3" >"$work/exempts"
	rc=0
	python3 "$template/helpers/mutants_gate.py" "$work/mutants.out" "$work/exempts" >"$work/out" 2>&1 || rc=$?
	[ "$rc" -eq "$2" ] || fail "$1 exited $rc, want $2"
	echo "==> mutation-exemptions: $1 exited $rc, as it should"
}

judge "an entry by mutation, a line added above it" 0 "$survivor"
judge "an entry by line, a line added above it" 1 "src/lib.rs:$line # at 100 both arms return 100"
grep -q "SURVIVOR src/lib.rs:$moved" "$work/out" || fail "the moved survivor was not named"

judge "an entry naming a caught mutant" 1 "$survivor
$caught"
grep -q 'replace > with < in saturating_add_percent is exempted but no such survivor exists now' "$work/out" ||
	fail "the stale entry was not named"

judge "an entry by line, at the survivor's line" 0 "src/lib.rs:$moved # at 100 both arms return 100"
grep -q "::warning title=mutation exemption keyed by line::.*src/lib.rs:$moved is keyed by its line" "$work/out" ||
	fail "the entry by line passed without a warning"
judge "an entry by mutation gives no warning" 0 "$survivor"
! grep -q '::warning' "$work/out" || fail "an entry by mutation warned"

# cargo-mutants output committed, with the scaffold's ignore rule and without it.
for ignore in kept dropped; do
	for directory in mutants.out mutants.out.old; do
		rm -rf "$work/repo"
		mkdir "$work/repo"
		git -C "$here" archive HEAD | tar -x -C "$work/repo"
		cd "$work/repo"
		git init -q
		[ "$ignore" = kept ] || sed -i '/^mutants\.out/d' .gitignore
		mkdir "$directory"
		echo '{}' >"$directory/outcomes.json"
		git add -A
		git add -f "$directory/outcomes.json"
		git -c user.name=test -c user.email=test@invalid -c commit.gpgsign=false commit -qm "commit $directory"
		rc=0
		sh "$template/helpers/tracked_litter.sh" >"$work/out" 2>&1 || rc=$?
		[ "$rc" -eq 1 ] && grep -q "$directory/outcomes.json" "$work/out" ||
			fail "a committed $directory/outcomes.json with the ignore rule $ignore exited $rc, want 1 and its name"
		echo "==> mutation-exemptions: a committed $directory, ignore rule $ignore, refused, as it should"
		cd "$work"
	done
done
echo "==> mutation-exemptions: ok"
