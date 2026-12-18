# R005 recovery contract

At startup, a SQLite transaction advances entries from databaseCommitted to completed. Existing callers set databaseCommitted after their database writes. A restart can repeat the scan without advancing an entry twice. The recovery uses the stored phase marker and performs no filesystem I/O.

Entries in prepared, executing, and fileCommitted still require inspection. Open Recovery Center from the Operations Queue to view recorded unfinished phases and inspect current path types and available SHA-256 values. The marker does not independently verify current file identity or contents, repair the library index, or complete a job-queue record. [R004 inspection procedure](R004-FILE-RECOVERY.md)

This checkpoint has no cross-volume or sidecar transfer changes. A synthetic test forcibly terminates the child after recording databaseCommitted, then verifies reconciliation and preserves media. Physical power interruption remains untested. [Process termination evidence](R005-CHILD-CRASH.md)

On Windows, same-volume no-replace rename now uses an open source handle. This reduces substitution after the handle is opened. Destination and ancestor races, cross-volume moves, and sidecar moves remain separate work. [Windows move contract](R005-WINDOWS-MOVE.md)
