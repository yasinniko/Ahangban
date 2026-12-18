# Changelog

## R005 integration preview

- Finalize recorded database-committed file operations at startup and expose earlier phases through the bilingual Recovery Center.
- Pin the source handle during same-volume Windows moves and keep the no-replace rule.
- Cancel native audio integrity jobs cooperatively and inspect large FLAC metadata blocks without loading their contents.
- Skip unchanged media during library scans, allow a full recheck, and report missing indexed files after a successful scan while retaining their library records.
- Add English and Persian Dashboard and Operations Queue text and capture both screens in the Windows app.
- Exercise separate R003-to-R005 and R004-to-R005 installer upgrades with checksum-pinned packages and isolated profiles.

## R003 integration preview

- Integrated R001 and R002 onto the UI integration baseline. Kept Flutter Rust Bridge at 2.12.0 and retained the existing asynchronous inspection interfaces.
- Added destination preflight, Windows filename validation, native link and reparse checks, and recovery records for organization, quarantine, and Undo.
- Updated the library index after file operations. Restricted duplicate quarantine to stable, byte-identical files and separated duplicate evidence tiers.
- Added staged SQLite restore with a retained previous database. Backups reserve their destination exclusively. Linux uses the XDG data directory and failed legacy migration stops startup from opening a blank database.
- Added dual-platform verification, package definitions, installation smoke checks, checksums, and a synthetic library benchmark.
- Made native tag I/O asynchronous and converted expected tag and fingerprint failures to bridge errors. Limited experimental WAV fingerprint buffering to 16 MiB.
