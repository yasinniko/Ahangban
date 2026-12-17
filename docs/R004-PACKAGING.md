# R004 packaging verification

The desktop workflow now exercises a clean-profile launch and an upgrade
profile for both the Windows Installer (`.exe`) and Linux Debian (`.deb`).
The upgrade test uses `scripts/packaging/upgrade_fixture.py` to create a
reproducible pre-v7 SQLite profile containing a sentinel user value. The
current package starts against that profile, runs Drift migrations, and the
fixture verifier checks schema version 7, preserved data, and representative
post-migration tables. This is deliberately useful when the prior release
package is not available to the runner; it is not a substitute for testing a
real prior R003 package in an in-place upgrade rehearsal. The fixture is
created before package installation so the workflow also detects installers
that unexpectedly replace or reset the user profile.

The smoke checks use an isolated data directory, assert the database exists,
and fail if the process exits early. The Linux check runs the installed
`/usr/bin/ahangban` wrapper under Xvfb; the Windows check launches the installed
`ahangban.exe` with an isolated `%APPDATA%`.

## Native audio license inventory

Direct native dependencies introduced by audio commit `82a01cb`:

| Dependency | Version | License noted for review |
| --- | ---: | --- |
| `symphonia` and selected `symphonia-*` codec/format crates | 0.5.4/0.5.5 | MPL-2.0 |
| `rusty-chromaprint` | 0.3.0 | MIT |

The Symphonia feature set includes WAV/PCM, FLAC, MP3, ISO-MP4/AAC/ALAC,
Ogg/Vorbis support. The lockfile also brings transitive renderer/instrumentation
and utility crates; no additional renderer/instrumentation crate is a direct
dependency in `app/rust/Cargo.toml`. Their exact notices and any generated-artifact obligations
still need a release-time `cargo metadata`/license audit and bundling review;
this document is an inventory, not legal sign-off. Existing Flutter, GTK,
SQLite, and Rust dependencies remain subject to their own notices.
