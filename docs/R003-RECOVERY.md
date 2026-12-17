# R003 recovery report

## File operations

Journal keys begin with `file-operation:` in SQLite `app_metas`. The states are `prepared`, `executing`, `fileCommitted`, `databaseCommitted`, and `completed`. Existing operation IDs cannot be prepared again. Any record short of `completed` is reported in History after startup. The record contains original and target paths, operation-specific data, and the pre-change tag snapshot for organization.

Inspect both paths and preserve both copies if the record is interrupted. The journal records evidence for reconciliation. Automatic replay, rollback, and byte-level identity tracking of interrupted tag changes remain open. The same-volume native move publishes the destination without overwriting an existing entry. When source removal fails, both entries remain available for inspection. Cross-volume and paired-sidecar moves are refused.

## SQLite restore

The app takes a SQLite snapshot of the selected backup and checks its schema signature, version, and integrity. It publishes a restore intent only after staging finishes. At next startup SQLite retires WAL/SHM using its own journal transition before the app moves the previous database aside. The app then promotes the staged database by rename. A restart between these two renames resumes promotion. The previous database is retained in the sibling `.restore-saved-*` directory.

Tests use isolated temporary data. They cover rejection of the live path and unrelated SQLite databases, promotion, preservation of the previous database, and restart between the two rename operations. Abrupt power loss, multi-instance access throughout promotion, and failed-volume scenarios require separate validation.
