# Offline restore review core — RELEASE HOLD

Baseline: `5f6d05355f69c82f0cc4ce676ba6d8fc7bffae12` on
`feature/library-import`. The owner's actual 1,634-Song library and backups
were not accessed. No production restore, deployment, or other repository
operation was performed.

## Scope and safety boundary

This is an unexposed, offline **review** core, not a live restore action.
The existing Settings restore button and RestoreDatabaseUseCase remain
disabled. There is no CLI or UI entry point for the new review core. Even a
committed review receipt cannot select the new database or start the app on
it. The current durable DB and original legacy DB are never overwritten,
deleted, checkpointed for restore, or replaced.

An offline caller must acquire the same legacy and durable advisory locks as
normal app startup. The review API obtains both locks itself and only accepts
an already initialized durable library; it cannot trigger first-run migration
or implicitly create an empty library. It rejects an absent/empty/linked or
protected selected backup, including physical aliases; it validates both
SQLite databases' integrity, foreign keys, schema 7, table set and *exact*
matching SQLite schema definitions. Older schemas and differing DDL are
intentionally not accepted until separate compatibility qualification.
Unknown/active job states, remaining job or discovery leases, and uncertain
physical-operation review flags in either the current or selected database
also refuse review before any intent is created.

The approved source path is retained in a **local** intent marker. The core
creates two new exclusively reserved logical SQLite snapshots in a fixed
private review namespace beside the durable database: the current library
snapshot and the selected backup snapshot. Neither replaces the original.
The existing migration SQLite online backup primitive compares schema, rowids,
typed column values and sequence rows with the exact sources, including
committed WAL data. No raw copy of a live SQLite file or WAL is used.
Both snapshot copies must have no unexpected journal sidecars or same-file
aliases. SHA-256 receipts bind their byte identities to the exact intent;
these are integrity records, not proof of protection against a malicious local
user who can rewrite the whole directory.

The explicit confirmation text is bound to the complete verified record.
Before committing a review, the core rechecks identity and schema, performs
exact logical comparisons against the current and selected source again, and
checks both staged SHA-256 values. A wrong confirmation creates no commit.
An exclusive commit marker only acknowledges an immutable review candidate.
It does not switch the live database. On a subsequent review process, all
markers and snapshots are validated again under both locks.

The private namespace is reserved from normal backup operations. Existing or
partial review artifacts block normal startup without touching any database;
there is no automatic cleanup, reset, retry, rollback, or fallback to a
different database. Invalid input rejected *before* intent publication does
not block normal startup. An intent followed by partial output, a verified
candidate without a commit, or an incomplete/mismatched commit remains
review-only; files are preserved. A fixed namespace allows one review at a
time; clearing or superseding it safely is a future acceptance gate, not an
unqualified file deletion instruction.

## Verified bounded actual tests

Official Flutter 3.44.2 / Dart 3.12.2 on Linux x64, exact locked dependencies
resolved offline with enforcement, official SQLite 3.53.4 native asset SHA-256
`b17729184e5a2818055ecbddd5ed6642521bfe6e56aafa472330e483c0e2e0d2`.
Reused the isolated verified cache; no expensive build or full-suite rerun.
No dependency, schema migration, generated code, previous test or UI changes.

- Dart formatter: three changed Dart files, zero additional changes.
- Flutter analyzer: no issues (1.7 seconds).
- Actual scoped Flutter/SQLite regression: **49 passed, 0 failed**, comprising
  **28 new offline review tests**, 17 existing durable location tests and four
  existing backup/restore tests.
- Selected backup created via the current SQLite VACUUM INTO mechanism.
- Native committed WAL snapshots of both current and selected databases;
  precise original main/WAL byte preservation established.
- Pre-intent rejections: active jobs, leases, physical review flags, schema
  mismatch, older schema, corrupt backup, foreign-key violations,
  protected and hardlinked source paths, uninitialized durable location.
- No-clobber destination, reserved absent review paths, wrong confirmation,
  duplicate commit, stale current/backup and tampered snapshots, valid-intent
  partial copy, verified-only interruption, partial commit and post-commit
  tamper/sidecar refusal.
- Both actual independent Linux advisory process locks refused contenders.
- Normal app startup remains held after committed review; original live rows
  and path remain unchanged. No restored app boot is claimed.

Reproduce only with a disposable test checkout:
```sh
cd app
flutter pub get --enforce-lockfile
flutter analyze --no-pub
flutter test --no-pub --concurrency=1 test/data/offline_restore_review_test.dart test/data/database_location_test.dart test/data/database_backup_location_test.dart
```

## Remaining HOLD

A future separately reviewed **offline active-generation handoff** must
preserve the old durable DB and the verified current snapshot, select a new
generation without overwrite, safely bind activation and post-bootstrap
completion, handle interrupted publication and rollback without ambiguity,
and integrate repeated restores and explicit review resolution. The current
commit marker intentionally is *not* an activation pointer. Native Windows
scratch/process lock/ACL/platform runtime qualification, actual process-crash
and physical power-loss fault injection, and active-generation handoff have
not been completed. SQLite's source transaction and advisory locks protect
against cooperating app writers; same-user adversarial file changes and
non-cooperating external contention are outside this qualification. There
is no instruction to run an upgrade or restore against the owner's library.
