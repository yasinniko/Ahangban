# Ahangban startup hotfix: AppMetas logical key

## Observed owner Windows evidence

On `feature/library-import` at `fcd21e0650f99061c70cbc4121385f7c007ff3bd`,
the owner verified dependency locks/hashes, ran Flutter analysis successfully,
ran the Windows suite (83 pass, 1 Linux-only permission skip), and built the
Windows debug executable successfully. Actual startup then failed with SQLite
extended error code **2067**, unique constraint `app_metas.key`. The previous
bootstrap generated an INSERT with `ON CONFLICT(id) DO UPDATE` for the phase
marker. This is a runtime startup failure, not a successful Windows smoke
test. No private logs, credentials or DevTools addresses are included here.

## Repair

`app_metas.id` is an auto-incremented primary key; the logical marker is
`app_metas.key`, which is UNIQUE. Consequently a repeated marker insert
conflicts on **key**, not **id**. Use Drift 2.34.3's explicit
`DoNothing(target: [appMetas.key])`, so an existing phase marker's value
(including values above 1), identity and all unrelated rows are untouched.
First startup still creates the default marker. Move the existing exclusive
application-process lock check before the first persistence operation;
recovery and native probe remain in their existing order after that check.
The only other AppMetas writer, settings persistence, already selects and
updates using the logical key; it does not use the faulty default-id upsert.
Its implementation is not modified by this narrowly scoped hotfix.

No schema migration, database reset, deletion, production deployment, or
manual generated-file changes are required. Existing queue leases and schema
7 import data are preserved; stale Running attempts are recovered only inside
the lock-guarded startup.

## Verification

Independent raw SQLite execution reproduced code 2067 using the old
`ON CONFLICT(id)` query. Executing the corrected `ON CONFLICT(key) DO NOTHING`
twice preserved the pre-existing phase=9 and unrelated settings row exactly,
including IDs, values and row count. The pinned Drift implementation explicitly
supports the targeted DoNothing clause. An independent actual Dart smoke harness
using the patched BootstrapUseCase, Drift's native SQLite backend and a
disposable on-disk database also reproduced the old Drift API error 2067,
verified no-lock rejection, and successfully booted the reopened database twice
with the exact original phase=9, settings, row IDs and cleared Running lease.
The native audio probe is injected only in these isolated tests.

The regression suite runs the actual BootstrapUseCase and Drift queue on
disposable SQLite databases, with only the external process-lock predicate and
Rust bridge probe injected to avoid live data/FFI dependencies:
- old exact default-id conflict API reproduces SQLite 2067;
- fresh database boot twice creates one stable phase marker;
- two reopened disk startups preserve original phase>1, unrelated settings and
  metadata, recover Running→Pending, and preserve Paused/Completed/Cancelled;
- absent lock refuses any marker insertion, queue recovery or Rust probe.

Actual qualification on Linux, Flutter 3.44.2 / Dart 3.12.2, using the
official Flutter tool and SHA-verified locked dependencies:

- Dart formatting (2 changed Dart files): 0 formatting changes.
- Flutter analyzer: no issues (10.1 seconds).
- Scoped actual Flutter bootstrap tests: **4 passed, 0 failed**.
- Full sequential Flutter suite: **86 passed, 2 failed**, exit 1.
  Both failures were independently reproduced on the previous baseline and
  are unrelated Windows-path expectations on Linux:
  `PreviewOrganizationUseCase dry-run rename-only template stays in same directory`,
  and `RouteUnknownSongsUseCase routes untagged tracks to Unknown/ preserving filename`.
  The full suite is therefore not declared PASS; no additional failures were observed.
- The existing native import, queue recovery/concurrency and migration tests passed
  in this full run.

Native Windows startup must be rerun on this hotfix; previous successful
build/test does not establish startup or native import acceptance.

Reproduce on a clean branch checkout:

```sh
cd app
flutter pub get
flutter analyze --no-pub
flutter test --no-pub --concurrency=1 test/bootstrap/bootstrap_use_case_test.dart
flutter test --no-pub --concurrency=1
flutter run -d windows
```

Do not delete the existing database or reset the branch. On Windows an
existing running Ahangban process must be closed normally before testing.
