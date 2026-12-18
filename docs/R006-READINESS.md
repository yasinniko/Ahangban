# R006 readiness

| Workstream | Verified starting point | Release work open |
| --- | --- | --- |
| Data safety | Same-volume no-replace moves and reconciliation of a recorded database commit. Earlier phases can be inspected in the Recovery Center. R006 adds a separate synthetic process-kill check for each persisted journal phase. | Verified and durable cross-volume publication, sidecar transactions, automatic recovery and queue and index reconciliation, rollback conflicts, disk-full and permission injection. |
| Audio | Bounded FLAC metadata inspection and integrity-job cancellation. R006 reproduced the R005 reference mismatches at 22050 Hz mono and 44100 Hz stereo. A new 11025 Hz stereo control matched. | Resolve reference compatibility, validate remaining formats and operations, review Opus and evidence for bounds and cancellation latency. |
| Product | Incremental scanning, missing-file reporting, and partial Persian and English localization. | Integrated player, seek and queue, artwork, library browsing and filters, batch editing, import/export, Recovery Center workflows, design and localization completion. |
| Verification and distribution | R006 passed dual-platform CI and the direct R005 upgrade. The synthetic library benchmark, partial dependency inventory and selected Windows screenshots are from R005. | Audio and queue benchmarks, complete screenshots, SBOM, notices, transitive and native license requirements, reproducible build and independent release audit. |

[Verified R005 preview](R005-TEST-EVIDENCE.md) · [R005 recovery contract](R005-RECOVERY.md) · [R005 reference comparison](R005-CHROMAPRINT.md)

[R006 recovery evidence](R006-RECOVERY.md) · [R006 audio validation](R006-AUDIO-VALIDATION.md) · [R006 verification](R006-TEST-EVIDENCE.md)
