# R004 release readiness

R004 continues R003 at 4868de3. Eight workstreams used isolated worktrees. Accepted changes were integrated after review of their diffs and targeted evidence.

| Area | Integrated capability | Remaining release gate |
| --- | --- | --- |
| File operations | Same-volume no-replace operating-system rename on supported Windows and Linux x86-64. The journal can inspect existing paths and SHA-256 without mutating files. | Cross-volume and sidecar moves, handle-pinned checks, portable support beyond current targets, automatic recovery, and real power-loss tests. |
| Audio | Packet decoding for enabled WAV/PCM, FLAC, MP3, AAC/ALAC in M4A, and Vorbis in Ogg. Chromaprint algorithm 1 matched an independently generated reference fixture. | Opus, native cancellation, bounds for demuxer-internal allocation, and wider recording, platform, and AcoustID compatibility evidence. |
| SQLite | Startup lease excludes cooperative app instances during recovery and the open Drift connection. Older schema upgrades avoid adding existing columns. First-install restore replay requires an explicit marker. | Broader historical fixture coverage, interruption on real filesystems, abrupt power-loss coverage, and third-party writers, which do not honor the application lease. |
| Tags and duplicate evidence | Versioned managed-tag Undo verifies the expected current state. MP3 edits preserve artwork in the native regression fixture. Sidecar snapshots preserve raw bytes or absence with an input-size limit. Duplicate cards name evidence tiers. | More embedded tag formats, handle-pinned verification and commit, atomic paired sidecar moves, and manual recovery of interrupted filesystem/SQLite transitions. |
| Library and design | Database-backed search over all pages with literal matching and genre/year filters. Scoped search does not alter organization input. | Incremental indexing, larger browsing workflows, playback, import/export, and a complete design system. |
| Localization | Persisted system/English/Persian selection. Flutter localization delegates supply Persian RTL. Shell and language-selector strings have English and Persian translations. | Complete feature-page translation, mixed-direction file-path review, and desktop screenshots for both languages. |
| Verification | Added focused cross-border FFI, SQLite, Undo, search concurrency, recovery evidence, and locale fixtures. Reused the R003 four-size baseline. | Wider workload, forced-failure and recovery tests, native cancellation latency, and independent audit. |
| Packages | The workflow installs preview packages against an isolated version-1 SQLite profile and verifies the sentinel after migration. | Actual R003 binary-in-place upgrade, dependency and patent obligations review for supported targets, and owner-approved release. |

The branch is a preview. An independent audit and owner approval remain required for the official release.
