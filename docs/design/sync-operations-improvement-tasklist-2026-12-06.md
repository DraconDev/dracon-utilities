# Sync operations improvement task list

Date: 2026-12-06

## Current evidence

- The daemon is running and policy validation passes.
- Repository pushes generally succeed, but publication admission is delayed when long pushes occupy the two configured sync workers.
- Health remains unhealthy because roughly 62 GiB of aged staging spools remain. The largest backlog is `dracon-strategy/ai-auto-writer`.
- `dracon-platform` repeatedly reports `STALE: home, music, books, jobs` from its post-commit freshness hook. The commit is already durable, but the non-zero hook result is surfaced as a post-commit or push failure.
- The desktop notifier previously read the masked user daemon journal, could start with an empty cursor, and only parsed the legacy alert wording.

## Completed

- [x] Correct the notifier to read `dracon-sync-operator.service` from the system journal.
- [x] Recover an empty notifier cursor by initializing it to a recent timestamp.
- [x] Parse the current `Stuck Ahead (Unpushed)` alert wording.
- [x] Run the notifier service successfully and verify the cursor advances.
- [x] Publish the notifier fix through the `.dracon` repository.
- [x] Repair the `ai-auto-writer` publication failure by uploading its missing LFS object and verify the branch converges at 0/0.

## Priority 1

### Classify post-commit freshness failures separately

Owner: dracon-sync

Change the publication result model so a non-zero post-commit freshness hook records an advisory freshness warning after the commit succeeds. It must not be reported as a failed push or cause a false stuck-ahead alert.

Acceptance checks:

- A fixture with a stale build exits the freshness hook non-zero.
- The commit remains successful.
- The push result is classified independently from the freshness warning.
- `dracon-sync repos` shows a freshness warning without showing a failed push.
- A real push failure still enters the existing retry and stuck-push paths.

### Add fair publication admission

Owner: dracon-sync

Keep at least one publication slot available for small or aging repositories when a large push is running. The scheduler should expose queue age and the repository currently holding each slot.

Acceptance checks:

- A small repository committed during a long push is admitted within a bounded interval.
- Large pushes retain their existing timeout and isolation behavior.
- Queue admission does not increase daemon memory beyond its configured limit.
- `dracon-sync repos` reports queued age and active owner consistently.

## Priority 2

### Preflight LFS completeness before branch publication

Owner: dracon-sync

Before attempting a branch push, compare the LFS objects referenced by the outgoing range with the remote LFS store. Report the missing object IDs directly and avoid repeated whole-branch retries until the objects are available.

Acceptance checks:

- A missing remote LFS object is identified before the branch push is retried repeatedly.
- The diagnostic names the object ID and the affected path when available.
- Uploading the missing object allows the existing branch push to converge without rewriting commits.
- A genuine LFS upload failure remains distinct from a Git branch rejection.

### Add a spool growth circuit breaker

Owner: dracon-sync

When one repository's aged spool bytes or directory count grows continuously, slow or pause new staging for that repository while allowing unrelated repositories to sync. Preserve all unproven spools.

Acceptance checks:

- The circuit opens only after configured byte, count, and growth thresholds are met.
- Existing worktree content and private recovery data remain preserved.
- Other repositories continue committing and publishing.
- The circuit closes after backlog growth stops and reclaim makes progress.
- Health reports the affected repository and the reason for containment.

### Separate sync health from storage pressure

Owner: dracon-sync

Expose repository publication health independently from spool reclaim health. The overall status can retain a storage warning while showing that pushes are succeeding.

Acceptance checks:

- A repo with successful pushes and a spool backlog reports publication healthy.
- A real push failure still reports unhealthy publication.
- The CLI output identifies the exact failing dimension.
- Desktop alerts use the publication state for stuck-push notifications.

## Priority 3

### Batch generated daemon state

Owner: dracon-sync configuration

Reduce repeated commits from generated `.dracon` state files such as `guard-mitigations.json`, `events.jsonl`, and ledgers. Preserve the commit-all policy while using a short batching window for high-frequency generated state.

Acceptance checks:

- Generated state remains recoverable after daemon interruption.
- Commit frequency and queue pressure decrease during a controlled churn test.
- User-authored changes in `.dracon` are still committed promptly.
- No state file is excluded from recovery or publication.

## Operational follow-up

- [ ] Measure spool bytes and publication latency at fixed intervals for one hour during normal `ai-auto-writer` activity.
- [ ] Capture one failed `dracon-platform` push unit with its complete unit journal before changing the freshness classification.
- [ ] Add regression tests for stale post-commit results, fair admission, spool containment, and health-dimension reporting.
- [ ] Recheck disk free space after the next safe spool-reclaim pass.
