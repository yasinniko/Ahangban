# Linux move safety

On Linux x86_64 the move opens each parent component relative to an
already-open directory, refusing symlinks and parent traversal. Missing
destination directories are created relative to the verified directory
handles and reopened without following links. The source must be a regular
file when inspected. Sidecars at either name cause refusal. The final
rename uses renameat2 with RENAME_NOREPLACE and the two directory handles.
Cross-filesystem moves and unavailable syscall support fail closed.

The directory handles anchor the rename to the directories opened during
traversal. They do not establish trusted roots or prevent a directory from
being moved elsewhere. Linux does not provide a rename-by-file-descriptor
operation here. A concurrent writer to the source directory can replace the
source name after inspection and before the rename. Sidecar checks can also
race. Use only where those limitations are acceptable. A failed move can
leave newly created destination directories.

Tests cover ordinary moves, destination collisions, sidecars, symlinks and
parent traversal using temporary directories. Run the native Rust tests on
Linux x86_64 to verify the Linux implementation.
