# License strategy change: AGPL-3.0-only → MIT (2026-12-09)

**Decision (operator):** maximum adoption/attention over copyleft protection.
In the AI era the code itself is not a moat — clean-room rewrites are cheap —
so the licensing goal is lowest-friction adoption. The remaining moats are
distribution, trust, brand, community, and execution speed, none of which a
copyleft license strengthens.

## What changed

### Automatic template (future repos)

- `~/.dracon/utilities/sync/templates/LICENSE` is now the MIT text
  (`Copyright (c) 2026 DraconDev`, identical to `pi-plugins/LICENSE`).
- `dracon-sync`'s shipped example config (`dracon-sync.example.toml` §9)
  documents MIT scaffolding instead of AGPL.
- `overwrite` stays `false`: repos with their own copyright holder or a
  custom license are never clobbered by the automatic scaffold.

### Local watched fleet (43 repos)

- 38 root `LICENSE` files replaced (37 watched repos + the nested
  `dracon-warden/src/security` crate); `bladeandblast` had none and gained one.
- 4 repos were already MIT and were preserved byte-for-byte, including
  third-party holders (`pi-codebuddy-sdk`: © Eli Dickinson) and
  `pi-goal-list-loop-audit` (© Dracon).
- 36 tracked manifests updated (the 6 under `ai-job-apply/evidence/` were
  reverted — evidence snapshots stay pristine): `license = "MIT"` in
  Cargo manifests and `"license": "MIT"` in package.json files, including
  the utilities workspace package and all four utility crates.
- 9 root READMEs updated; the dual-license (AGPL + commercial) blocks in
  `browser-extensions-shared` and `tiles-tui-file-manager` collapsed to a
  plain MIT statement. `dracon-sync/CHANGELOG.md` records the change under
  `[Unreleased]`.

### GitHub profile (remote-only repos)

Local watched repos are only 43 of the operator's **444** GitHub repos
(DraconDev 434 = 42 public + 391 private + 1 archived; dracon-uk 10).
License audit of the 401 remote-only repos (REST `license.spdx_id`):

| Detected | Count | Action |
|---|---|---|
| AGPL-3.0 | 98 | 96 updated to MIT (see below) |
| none detected | 277 | MIT `LICENSE` created |
| MIT | 15 | already MIT, untouched |
| NOASSERTION | 8 | custom/unrecognized text, left alone |
| CC0-1.0 / Apache-2.0 / MPL-2.0 | 3 | left alone |
| fork / archived | 1 + 1 | skipped (`saas-starter-turso-bun-version`, `terma`) |

373 eligible repos were updated directly via the Contents API
(277 created, 96 replaced, 0 failures), commit message
`license: switch to MIT`. GitHub license detection confirms `MIT` on
spot checks. A second pass over the same 373 repos updated stale
license references inside root `README.md` (18 repos), `Cargo.toml`,
`package.json`, and `pyproject.toml` (22 repos), 0 failures — e.g. the
dual-license README blocks and `AGPL-3.0-only` manifest fields in
`Junk-Runner-bevy` and `SamAI` now read MIT.

## Caveats

- **Published releases are immutable.** crates.io/GitHub releases cut under
  AGPL-3.0-only (e.g. dracon-sync 0.114.1) keep their original terms under
  their tags. The MIT terms apply from the next release of each crate.
- Relicensing assumes sole-operator authorship. Author audit of the local
  fleet found only operator/bot identities besides the already-MIT
  `pi-goal-list-loop-audit` contributors (left untouched) and vendored
  upstream code that keeps its own license (e.g. mcode-plugins notes).
- GitLab mirrors receive the new LICENSE through normal daemon pushes;
  remote-only GitHub repos that also mirror elsewhere were not separately
  audited.
