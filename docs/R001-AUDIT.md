# R001 — Initial release-readiness review

Baseline: 4e8861a383c148cef19b98f8a8da5f47f994fd10. Static inspection only; no Flutter/Rust build or tests were executed in the connected environment.

## Candidate changes
- Fix MP3 format detection during temporary-file tag editing; regression test checks actual ID3 title and absence of sidecar.
- Reject existing database backup destinations and known live database paths rather than deleting existing files; regression test preserves destination bytes.
- Add root README describing limitations and build commands.

## Release blockers (open)
- File moves: existing destination overwrite, cross-volume copy verification, sidecar migration, symlinks and concurrent moves.
- Apply/Undo: persistent pre-write journal, failure recovery, exact restoration of absent tags, stale previews, database consistency.
- Restore: validate backup schema/integrity, quiesce jobs, stage and preserve live database, rollback, and restart safely.
- Database currently lives in system temp; migrate to per-user durable storage with a recovery path.
- Rust native APIs panic on ordinary I/O errors while release profile uses panic=abort; convert to typed bridge errors and regenerate bindings.
- Fingerprinting currently uses coarse byte/energy heuristics; do not claim AcoustID-compatible Chromaprint or automatically delete files based on them.
- Full Windows/Linux CI, release artifacts and native integration tests; branding, localization, final UI review, license decision.
- Backup path races and symlink aliases need further adversarial testing.

## Acceptance
Use synthetic disposable fixtures. Require passing Rust/Dart tests, analysis, desktop builds, failure injection, no data loss, and explicit release approval. No production release or merge from this review.
