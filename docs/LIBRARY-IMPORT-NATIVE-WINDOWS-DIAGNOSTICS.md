# Native Windows import evidence and header diagnostics

## Observed on the existing branch

The owner supplied a native Windows import result following the startup fix
`8f1beff6443ea1ffd59d18d0f2848b1e26b34175`, using schema 7:

| Counter | Observed |
|---|---:|
| Total ordinary files | 1,646 |
| Discovered and queued audio candidates | 1,642 |
| Processed / Songs | 1,634 |
| Unsupported files | 4 |
| Failed jobs | 8 |
| Scan errors / active jobs | 0 |

The eight failed candidates had an MP3 extension: four zero-byte files, one
unknown header, one Ogg signature, one FLAC signature, and one ID3-tagged
candidate that the native inspector rejected. This is aggregate owner evidence,
not an independently repeated full native library test. No personal filenames,
paths, files, tags, media payloads or hashes are recorded.

## Narrow repair

The preflight previously used the same error for empty, mismatched and unknown
headers. `audioImportHeaderError` now distinguishes them, while keeping the
existing extension-to-signature admission predicate. A file that lost its
header bytes after the initial stat is rejected separately. A matching
signature always proceeds to the existing native inspection; it is not a
codec or audio-quality guarantee. Native rejection remains distinct and
unchanged. Native file drift checks and transactional job failure/publication
remain in place. No database, migration, generated code, dependency, file
rename, conversion, or accepted-format change is introduced. Existing stored
historical failures are not rewritten. A new explicit import may retry failed
paths once their prior leases are released; completed jobs are not rerun.

Why not automatically import mismatched extensions? The current Rust inspector
selects WAV/MP3/FLAC using extension **or** header and checks MP3 before FLAC.
Consequently an Ogg/FLAC-signature file named MP3 is routed into MP3 inspection.
The Rust tag editor also selects ID3 reading/writing by filename extension,
rather than a verified codec. Unconditionally accepting mismatch could route
subsequent edits to the wrong format handler. No integrated playback engine
or player dependency is present in the inspected current app, so playback
compatibility cannot be established. Ogg signatures cannot alone distinguish
Vorbis, Opus or other streams, ID3 does not prove valid MPEG audio, and MPEG
versus AAC sync bits overlap. Inspection, tag routing and playback would need
separately proven format-aware behavior before any mismatch acceptance.
No automatic rename or transcoding is proposed.

## Synthetic regression

- Reproducible pure Dart (after Flutter dependency resolution): `cd app && dart test/data/audio_import_header_cases.dart`.
- Framework test: `flutter test --no-pub --concurrency=1 test/data/audio_import_header_test.dart test/data/library_import_test.dart`.
- Each fixture is a short header-only byte sequence, not playable audio.
- Matching signatures, empty, unknown, mismatch, and truncated prefixes are
  covered, alongside exhaustive preservation of the MP3 and AAC sync-mask
  admission rules.
- A queue integration case exercises four invalid MP3-labelled files using
  the real preflight; jobs store distinct error messages, no Songs are created,
  and the original bytes remain unchanged.

Actual qualification, Linux x64, official Flutter 3.44.2 / Dart 3.12.2,
SHA-verified locked packages and SQLite 3.53.4 native asset:

- Formatting: all five changed Dart files, zero further changes.
- Full Flutter analyzer: no issues (5.2 seconds).
- Standalone Dart: 27 explicit cases and 131,072 exhaustive MP3/AAC
  sync-mask comparisons passed.
- Scoped Flutter header, import and job queue tests: **23 passed, 0 failed**.
  This includes actual persisted distinct failures, unchanged file bytes,
  zero Songs for invalid candidates, the 2,048-file import test, actual
  Linux permission check, and queue lifecycle/recovery.
- Full sequential Flutter suite: **88 passed, 2 failed**, exit 1. Both failures
  are the same independently reproduced baseline Windows-path expectations
  on Linux: `RouteUnknownSongsUseCase routes untagged tracks to Unknown/ preserving filename`
  and `PreviewOrganizationUseCase dry-run rename-only template stays in same directory`.
  No new failures observed. The full suite is not declared PASS.


## Native Windows retest (2026-12-31, owner-observed)

After a normal application restart, the owner supplied a successful native
Windows launch log: the build completed in 17.4 seconds, Drift connected,
zero interrupted claims were recovered, the Rust bridge responded, and
bootstrap completed in 168 ms. Temporary build-directory warnings were
nonfatal. This is a restart with a completed queue, not a crash-in-flight test.

Two subsequent explicit imports of the same folder (one before and one after
the diagnostics change) each recorded the following SQLite results:

| Counter | Each repeat import |
|---|---:|
| Schema | 7 |
| Total files | 1,646 |
| Discovered audio candidates | 1,642 |
| New queued | 8 |
| New processed Songs | 0 |
| Skipped | 1,638 |
| Duplicate disposition | 1,634 |
| Unsupported disposition | 4 |
| Failed | 8 |
| Cancelled / scan errors | 0 |
| Total persisted Songs | 1,634 |

Both sessions finished with scan_complete=1 and only eight failed jobs in
their respective session's queue. The final post-change session persisted
four empty-file diagnostics, one MP3/FLAC header mismatch, one MP3/Ogg
header mismatch, one unknown/invalid header, and one unchanged native
inspection rejection. Counts and diagnostic categories match the original
observations. No additional Songs were created in either repeat import.

**Owner-observed native acceptance:** normal restart, repeat discovery,
completed-job deduplication, retry of failed candidates, and distinct
post-change error messages PASS for this specific folder. No source files,
paths, tags, session identifiers or debugger addresses are published. Native
pause/cancel during execution, crash-in-flight recovery, physical interruption,
mobile/scoped storage, and broad playback/codec claims remain unverified.
The Windows test command was provided but its framework test output was not
supplied; the native database/diagnostic observations are not a claim that
the complete post-hotfix Windows test suite passed.
