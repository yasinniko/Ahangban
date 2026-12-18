# R005 forced-termination evidence

`app/test/db/file_operation_journal_test.dart` launches
`app/tool/journal_crash_child.dart` as a separate Dart process. The child uses
the real on-disk `AppDatabase`, advances one journal entry through
`databaseCommitted`, and atomically renames a sibling marker only after that
transition has returned. It also leaves a separate earlier-phase entry at
`executing`. The parent observes the marker, sends `SIGKILL`
(`TerminateProcess` on Windows), then reopens the same database in the already
running test process and calls the same `completeDatabaseCommitted()` recovery
method used by bootstrap. The test verifies that only the committed entry
becomes `completed`, the earlier entry remains observable, and the media file
remains byte-for-byte unchanged.

Verified locally on Windows with:

```text
flutter test test/db/file_operation_journal_test.dart --plain-name "forced child termination"
00:03 +1: All tests passed!
```

This is evidence of abrupt process termination after a marker rename, not
evidence of physical power loss or storage-device failure. The marker flush is
only a process-level observation aid; it is not a claim about storage hardware
durability. The child is kept alive with an active timer until the parent
terminates it; it does not exit through normal shutdown.

## Instance lease evidence

The same test file also runs a separate owner/contender scenario with
`AppDatabase()` and isolated `APPDATA`/`LOCALAPPDATA` (Windows) or
`XDG_DATA_HOME` (Linux) plus temporary directories. The owner performs a real
query and holds the production file lease. A contender started against the
same profile reports `lock-failure:FileSystemException` with the OS lock error;
after the owner is forcibly terminated, a fresh contender completes a real
query and reports `contender-success`. This is a process-lease check, not a
physical power-loss test.
