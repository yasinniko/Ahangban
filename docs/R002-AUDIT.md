# R002 — Conservative file safety candidates

Parent: 325629e6a27977eb06338a05bbf34177bd304f18

## Changes
- Native move publishes via hard link, never overwrites an existing destination, then unlinks source. An unlink failure retains both names. Source symlinks are rejected.
- Cross-volume / unsupported-filesystem moves and sidecar-bearing moves intentionally fail closed. They are not yet recovery-aware. This is a temporary reduction in functionality.
- Release Rust panic mode changed to unwind to permit existing bridge catches; typed error conversion and real release integration verification remain open.
- Apply rejects a failed pre-change read and inconsistent tag request identity before mutating the corresponding file.
- Duplicate resolution validates the retained group member and database presence; automatic bulk quarantine is disabled because heuristic groups are not reliable identity proof.
- Local pseudo-fingerprints are not forwarded to AcoustID by metadata enrichment.
- Added native tests for collision, successful same-filesystem move, sidecar refusal and a Dart test for failed snapshot.

## Remaining blockers
No build/test execution occurred in this session. File link/unlink is not an atomic transaction, directory durability and external concurrent edits are not addressed, and source identity must be revalidated in a persistent journal. Manual quarantine is still not release-approved; database/file state and actual kept-file existence need independent validation. Backup/restore, permanent storage, proper fingerprint decoding, exact tag restoration, CI, UI and packaging remain open. Test only disposable fixtures. Do not merge or release yet.
