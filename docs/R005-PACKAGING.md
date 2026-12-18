# R005 real package upgrade rehearsal

The desktop verification workflow retains the clean-install smoke checks and
adds an isolated, in-place upgrade path for each supported platform:

1. Launch each historical binary against an empty isolated profile so it
   creates its own authentic historical schema, then seed a library record and
   settings into that closed database.
2. Authenticate to the Actions artifact API and download the pinned R003 and
   R004 packages, verifying both artifact and package SHA-256 values.
3. In separate profiles, install and launch R003 then R005, and R004 then R005
   (1.0.1-2 / 1.0.1).
4. Verify the database, library record, sentinel data, and settings remain
   present in each direct upgrade.

The clean-install path separately uses a pre-v7 fixture to exercise the
current migration guard. The provenance downloader fails when the token is
missing, an artifact is expired, the API digest changes, or a package checksum differs. The
reproducible `upgrade_fixture.py` remains useful for clean-install migration
coverage, but it is not treated as evidence of a real prior-binary upgrade.
The profile is created below the runner's temporary directory and is never an
existing user profile.
