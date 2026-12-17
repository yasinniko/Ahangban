# ADR 0002 — Filesystem and database recovery

Status: accepted for the R003 preview

SQLite and the filesystem commit independently. Organization, quarantine, and Undo write an intent to SQLite before changing a file. The operation records the file and database phases independently. An interrupted record remains available after restart and exposes its operation ID in the History log. The application currently requires manual review of the recorded paths before an incomplete operation can be retried.

SQLite restore validates a staged snapshot and schedules its application on restart, before Drift and its workers open the library. The restore directory and its file names mark the promotion steps. The previous library remains available after successful promotion.

See the [recovery report](../docs/R003-RECOVERY.md) for the state transitions, verification, and limits.
