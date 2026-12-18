# R005 forced-termination evidence

`app/test/db/file_operation_journal_test.dart` launches
`app/tool/journal_crash_child.dart` as a separate Dart process. The child uses
the real on-disk `AppDatabase`, advances a journal entry through
`databaseCommitted`, and writes a marker only after that persisted transition.
The parent observes the marker, sends `SIGKILL` (`TerminateProcess` on
Windows), then reopens the same database in a new process and runs startup
reconciliation. The test verifies that the entry becomes `completed`, earlier
unresolved entries remain observable in the existing coverage, and the media
file remains byte-for-byte unchanged.

Verified locally on Windows with:

```text
flutter test test/db/file_operation_journal_test.dart --plain-name "forced child termination"
00:03 +1: All tests passed!
```

This is evidence of abrupt process termination after a durable journal marker,
not evidence of physical power loss or storage-device failure. The child is
kept alive with an active timer until the parent terminates it; it does not
exit through normal shutdown.
