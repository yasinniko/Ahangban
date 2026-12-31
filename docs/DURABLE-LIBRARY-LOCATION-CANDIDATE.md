# Durable database location candidate — acceptance HOLD

Baseline: `b41fcb0c56249aeb2b687a9fbd8d3ffbdbbd6e52` on
`feature/library-import`. Previous native Windows owner evidence is retained.
The real owner library (1,634 Songs) was not opened, edited, copied or migrated
during this task. Additional owner-observed native scratch-only evidence:
one discovery session cancelled with 57 queued and cancelled, zero processed,
failed or active leases; a new explicit scan of the same synthetic folder
completed 600/600, exactly 600 completed jobs/Songs, no failures or active
leases, integrity ok. This establishes real cancel during discovery and rescan,
not pause observation, in-flight worker cancellation or a physical crash.

## Location and activation

Existing SQLite path was relative to the system temporary directory.
The candidate resolves the platform-specific application support directory via
existing `path_provider`, with a stable database subdirectory, before Drift,
dependency injection, bootstrap recovery, or job execution. On Windows this is
the user's application support/AppData path as resolved by the plugin, not a
hard-coded Windows path. Actual native plugin location and ACLs remain HOLD.
There is no environment-based QA redirection into the live durable database.
Tests inject only explicitly isolated synthetic paths into the location API.

Legacy and durable lock files are acquired in that order and stay held for
the app lifetime. A legacy DB is read-only; SQLite's online backup captures
committed WAL content logically, without copying a live file or its journals
or checkpointing the original. When no sidecars exist, immutable read-only
access under the old application lock prevents creation of empty legacy WAL
files; it is never used when WAL/journal sidecars exist. The candidate
compares integrity, foreign keys, known schema version/table set, exact schema
entries, rowids and typed column values (streamed cursor comparison including
sqlite_sequence). The original source and WAL are never explicitly modified or
removed. A read-only WAL connection can participate in SHM coordination; do
not claim that SHM metadata remains byte-for-byte immutable.

The copy is reserved with exclusive file creation and is validated before the
first-run confirmation. The confirmation shows the exact old and new paths
only on the owner's screen, and activation repeats snapshot verification.
A genuinely fresh setup also requires explicit confirmation; missing legacy
data is not automatically treated as a new library. This is especially
important when temporary-directory environment changes could select a scratch
library. A completed initialization binds to the original legacy location;
changed temporary-directory identity is treated as a review gate, not a new
database. No paths, filenames, media or owner records are published here.

Exclusive intent, verified, activation and completion markers make partial
states fail closed. A declined, verified, not-yet-activated copy can be
offered again only after exact re-verification. An activated but incomplete
copy, unknown pre-existing destination, missing completed DB, sidecars without
main DB, path alias, symlink, access error or conflicting lock stops startup.
No reset or automatic cleanup is attempted. A completed durable DB is reopened
without recopying; newer durable data is authoritative. Marker publication and
file flushes are not a claim of physical power-loss durability; NTFS behavior
and actual independent native Windows process contention remain unverified.
Advisory locks cover cooperating app processes, not malicious same-user tools.

## Backup and restore

Backup still uses Drift's logical `VACUUM INTO` on the activated connection.
Destination must be new: an exclusive reservation refuses existing targets
including symlinks, and the database/legacy paths, locks, markers and sidecars
are reserved. Failed output is preserved rather than deleting an unknown file.

The old restore method directly copied a backup over the live database after
closing Drift, with no safe maintenance boundary. It is intentionally disabled
in both the use case and UI until a separately qualified offline restore can
validate and publish a snapshot without data loss. The durable candidate does
not expose the original legacy DB to that workflow.

## Actual synthetic verification

Reproduce using an isolated checkout with official Flutter:
```sh
cd app
flutter pub get
flutter analyze --no-pub
flutter test --no-pub --concurrency=1 test/data/database_location_test.dart test/data/database_backup_location_test.dart test/data/import_migration_test.dart test/bootstrap/bootstrap_use_case_test.dart test/phase10_polish_test.dart
flutter test --no-pub --concurrency=1
```

Actual Linux x64: official Flutter 3.44.2, Dart 3.12.2, all locked public
archives SHA-verified and SQLite 3.53.4 native asset
`b17729184e5a2818055ecbddd5ed6642521bfe6e56aafa472330e483c0e2e0d2`.
The official offline resolver promoted the existing sqlite3 3.5.1 package
from direct dev to direct main; its version and hash, all other package
versions and generated Drift/Injectable code remain unchanged. No new
migration is needed: relocation preserves the schema before normal Drift
upgrade.

- Dart formatting: eight changed Dart files, zero additional changes.
- Flutter analyzer: no issues (6.0 seconds).
- Scoped real Flutter/SQLite tests: **33 passed, 0 failed**, including 17
  location tests and four backup/restore tests. They verify real committed WAL
  data and byte-exact source/WAL preservation, clean WAL-mode source without
  new sidecars, exact v6→7 upgrade, withheld confirmation, revalidation,
  repeated and interrupted activation, tampered copy/source, destination/
  symlink collision, orphan/corrupt source, missing initialized database,
  changed temporary path, two actual independent Linux OS lock conflicts,
  no-clobber backup and disabled restore.
- Full sequential Flutter suite: **109 passed, 2 failed**, exit 1. Both
  failures are established unrelated Linux Windows-path baseline failures:
  `RouteUnknownSongsUseCase routes untagged tracks to Unknown/ preserving filename`
  and `PreviewOrganizationUseCase dry-run rename-only template stays in same directory`.
  No new test failures observed; full suite is not declared PASS.

These results do not establish a Windows app launch, actual Windows path
provider behavior, native NTFS ACL/lock behavior, adversarial same-user
filesystem modification, or physical power-loss durability. The SQLite
backup API can wait during contention; the old/new app locks and the
source read transaction exclude cooperating writers, but non-cooperating
external process contention is not qualified.

Native Windows scratch acceptance must follow a separate review. Do not run the
candidate against the owner's real database until that gate is explicitly
cleared. No user remediation or destructive reset is prescribed.
