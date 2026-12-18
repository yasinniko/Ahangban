# R005 real package upgrade rehearsal

The desktop verification workflow retains the clean-install smoke checks and
adds an isolated, in-place upgrade path for each supported platform:

1. Seed a fresh profile with a pre-v7 database and settings.
2. Authenticate to the Actions artifact API and download the pinned R003
   package, then the pinned R004 package, verifying both artifact and package
   SHA-256 values.
3. Install and launch the actual R003 binary, install and launch R004 over it,
   then install and launch the R005 package (1.0.1-2 / 1.0.1).
4. Verify the migrated database, sentinel data, and settings remain present.

The provenance downloader fails when the token is absent, an artifact is
expired or missing, the API digest changes, or a package checksum differs. The
reproducible `upgrade_fixture.py` remains useful for clean-install migration
coverage, but it is not treated as evidence of a real prior-binary upgrade.
The profile is created below the runner's temporary directory and is never an
existing user profile.
