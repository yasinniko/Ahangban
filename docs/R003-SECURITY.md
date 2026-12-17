# R003 defensive security review

Destination checks run in both preview and apply. Native hard-link publication fails when a destination entry already exists. Native operations reject observed symbolic links and Windows reparse points. This check is path-based, and another process can replace a component after inspection. Hostile concurrent filesystem writes require a handle-based implementation and separate validation.

Duplicate jobs reject missing retained-file evidence, path aliases, and unequal full-file SHA-256 hashes before calling the move. Whole-file hashing streams from disk. Tag I/O and experimental fingerprint failures cross Flutter Rust Bridge as explicit Result errors. The tag operations are dispatched asynchronously, and bridge code was regenerated with version 2.12.0.

Restore accepts only matching versioned table signatures and an integrity-checked SQLite snapshot. Application identity is inferred from schema because legacy backups lack a permanent application identifier. SQLite is already a locked dependency through Drift. R003 makes that dependency direct for validation and staging. Distribution licensing and a vulnerability inventory of the full dependency graph remain open.
