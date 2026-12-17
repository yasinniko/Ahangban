# Changelog

## R005 recovery checkpoint

- Finalize recorded database-committed file operations on startup. Earlier phases remain available for manual review.

## R003 integration preview

- Integrated R001 and R002 onto the UI integration baseline. Kept Flutter Rust Bridge at 2.12.0 and retained the existing asynchronous inspection interfaces.
- Added destination preflight, Windows filename validation, native link and reparse checks, and recovery records for organization, quarantine, and Undo.
- Updated the library index after file operations. Restricted duplicate quarantine to stable, byte-identical files and separated duplicate evidence tiers.
- Added staged SQLite restore with a retained previous database. Backups reserve their destination exclusively. Linux uses the XDG data directory and failed legacy migration stops startup from opening a blank database.
- Added dual-platform verification, package definitions, installation smoke checks, checksums, and a synthetic library benchmark.
- Made native tag I/O asynchronous and converted expected tag and fingerprint failures to bridge errors. Limited experimental WAV fingerprint buffering to 16 MiB.
