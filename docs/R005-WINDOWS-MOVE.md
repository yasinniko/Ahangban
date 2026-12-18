# Windows move safety

The Windows same-volume move opens the source with delete access and permits
only shared reads. It checks the opened handle for a regular, non-reparse file
and renames that handle with replacement disabled. An existing writer or
incompatible handle causes the move to fail. The source handle remains open
through the rename.

This protects the opened source against replacement during the rename. Path
components are still inspected by name before opening, and destination parent
components may change concurrently. The checks do not establish a trusted
directory boundary. Sidecar checks remain subject to races. Cross-volume moves
and sidecar pairs are refused. No copy is published and no automatic recovery
or deletion is performed. See R005-LINUX-MOVE.md for Linux behavior and limitations.

The native tests cover collisions, successful Unicode moves, sidecar refusal
and an open writer on Windows. These tests do not simulate power loss or
concurrent ancestor replacement.
