# R006 readiness

| Workstream | Verified starting point | Release work open |
| --- | --- | --- |
| Data safety | Same-volume no-replace moves and reconciliation of a recorded database commit. Earlier phases can be inspected in the Recovery Center. | Verified and durable cross-volume publication, sidecar transactions, automatic recovery and queue and index reconciliation, rollback conflicts, disk-full and permission injection. |
| Audio | Bounded FLAC metadata inspection and integrity-job cancellation. The R005 reference comparison found exact agreement at 11025 Hz mono and mismatches at 22050 Hz mono and 44100 Hz stereo. | Resolve reference compatibility, validate remaining formats and operations, review Opus and evidence for bounds and cancellation latency. |
| Product | Incremental scanning, missing-file reporting, and partial Persian and English localization. | Integrated player, seek and queue, artwork, library browsing and filters, batch editing, import/export, Recovery Center workflows, design and localization completion. |
| Verification and distribution | R005 installation evidence, synthetic library benchmark, partial dependency inventory and selected Windows screenshots. | Direct R005 upgrade, audio and queue benchmarks, complete screenshots, SBOM, notices, transitive and native license requirements, reproducible build and independent release audit. |

[Verified R005 preview](R005-TEST-EVIDENCE.md) · [R005 recovery contract](R005-RECOVERY.md) · [R005 reference comparison](R005-CHROMAPRINT.md)
