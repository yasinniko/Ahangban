# R003 release readiness matrix

| Area | Preview evidence | Open release gate |
| --- | --- | --- |
| Branch integration | Both source tips fetched and reviewed. Conflicts and FFI decisions recorded. | Independent owner-approved audit and merge. |
| File operations | Destination preflight and no-clobber publication. File operation intent persists before mutation. | Cross-volume and sidecar transactions, full race resistance, automated reconciliation, failure injection on real filesystems. |
| Restore | Snapshot validation, staging, restart recovery, and retention of previous database. | Forced power-loss checks, broad schema fixtures, multi-instance locking, and migration from every supported release. |
| Metadata and audio | MP3 routes to embedded ID3. Existing frames are retained when tag parsing succeeds. Experimental fingerprints are excluded from AcoustID. | Exact Undo of absent tags, native tags for additional formats, standard acoustic fingerprints, real multiformat decoding, bounded working sets, and native cancellation. |
| Duplicates | Disjoint evidence tiers. Queue workers compare full-file SHA-256 before moving a candidate. | Native pinned handles through commit and user-visible evidence for every pair. An audio-payload match with different tags can fail the byte-level quarantine check. |
| Product | Existing library, scan, review, and operations flows remain available. | Incremental indexing, richer library management, playback, import/export, complete localization, and the requested design system. |
| Packages | Windows and Linux CI passed package installation and launch smoke checks. All three preview package checksums were independently verified. | Clean-machine upgrade verification and reviewed dependencies and distribution licensing. |

The project remains a pre-release. The owner has not selected a distribution license.
