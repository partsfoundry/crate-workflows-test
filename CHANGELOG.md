# Changelog

Dates are UTC. One line per release, what changed and why, so a reader of the diff has the
sentence beside it.

## Unreleased

- First version.
- The manifest carries `publish = false` and an unanchored `include` list, so the release dry run
  rehearses the `cargo package` path a held crate takes.
- As of 2026-12-23, the callers pin
  `partsfoundry/crate-workflows@894ab0b3168d3c16732504d09461661967a17da0` (release v36). The files
  in `.github/workflows/` hold the pin in force.

## Adopted releases

Each line below records one adoption of a `partsfoundry/crate-workflows` release since v8, with the
UTC date of its adoption commit. `git log` holds the earlier ones. This repository did not adopt
v26, v27, v28, v30, v31, v32 or v33.

- v8, 2026-11-18.
- v9, 2026-11-21.
- v10, 2026-11-23.
- v11, 2026-11-30.
- v12, 2026-11-30.
- v13, 2026-12-02.
- v14, 2026-12-02.
- v15, 2026-12-07.
- v16, 2026-12-07.
- v17, 2026-12-08.
- v18, 2026-12-12.
- v19, 2026-12-13.
- v20, 2026-12-13.
- v21, 2026-12-13.
- v22, 2026-12-13.
- v23, 2026-12-14.
- v24, 2026-12-14.
- v25, 2026-12-14.
- v29, 2026-12-16.
- v34, 2026-12-17.
- v35, 2026-12-21.
- v36, 2026-12-23.

## BUGS

- The template's lag check guards the CI pin, not this file; a change that matters to a user of
  the crate belongs in a release line here.
