# File operation recovery

An interrupted journal entry requires review. `FileOperationJournal.inspect(id)`
returns the recorded phase and details, and observes the current type and SHA-256
of each recorded file path. Inspection never changes files or journal state.
The observations are sequential and can become stale immediately.

1. Stop other applications that might modify the paths. Back up both paths and
   any associated `.musesync.tags.json`, `.musesync.bak`, or `.musesync.tmp`
   files before attempting recovery.
2. Compare the recorded paths, current files, sidecars and library entry. A
   matching digest indicates matching bytes at inspection time only. Preserve
   both copies until the intended operation and the indexed path are confirmed.
   Different digests indicate a conflict requiring individual review.
3. If only one path exists, verify it against a known backup or the intended
   content before repairing the library entry. If neither exists, recover from
   backup. Tag changes can legitimately alter file digests.
4. Resolve the file and library state with verified backups available. Keep the
   journal record for investigation until the operation has been reconciled.

At startup, entries already marked `databaseCommitted` are marked `completed`
in the journal. This changes journal metadata only. Earlier phases remain for
manual review. Native moves currently refuse sidecar pairs and cross-volume
moves. No automatic file replay, deletion, or rollback is performed. Same-volume
moves use the operating system's no-replace rename on Windows and Linux x86-64. Unsupported platforms
or filesystems refuse the operation. Path changes by other processes during
preflight remain a risk.
