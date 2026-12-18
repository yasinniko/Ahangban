# R006 recovery evidence

The Windows targeted test launches a separate Dart child for each journal phase
(prepared, executing, fileCommitted, databaseCommitted, completed). Each child
uses an isolated temporary SQLite database and synthetic media, advances the
real journal to the requested phase, publishes a flushed marker by rename,
and stays alive. The parent kills it, waits for exit, and reopens the database.

The test checks the recorded phase, recovery count, idempotence, unresolved
entries and unchanged media content. Only databaseCommitted is auto-completed.
Prepared, executing and fileCommitted remain unresolved, and completed stays
completed. Windows temporary-directory cleanup retries briefly for file locks.

Verified with Flutter on Windows using
`flutter test --no-pub test/db/file_operation_journal_test.dart --plain-name "forced child termination"`
(five passed), and targeted Flutter analysis of the test and child (no issues).

This exercises abrupt process termination after each recorded transition.
It does not perform a production media move, interrupt a transition in flight,
or simulate hardware power loss or storage failure.
