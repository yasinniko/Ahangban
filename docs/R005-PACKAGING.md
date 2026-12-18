# R005 real package upgrade rehearsal

1. Download the pinned R003 and R004 packages from the GitHub Actions API with authentication and verify the artifact and package SHA-256 values.
2. Install and launch each old binary against its own empty profile. After it creates its historical schema, seed a representative library record and language and theme settings.
3. Install R005 over each older package and launch it against the same profile. The two paths are R003 to R005 and R004 to R005. R005 uses version 1.0.1 on Windows and 1.0.1-2 on Linux.
4. Verify the database, library record and settings before and after each upgrade.

CI also checks clean-profile startup, synthetic schema v1 to v7 migration and Windows portable launch from the extracted ZIP. All profiles are in runner temporary directories. The synthetic migration and historical installer cases exercise different starting states.

The provenance check fails if credentials or pinned artifacts are unavailable, the archive digest changes, or a package SHA-256 differs. [Run and verified package downloads](R005-TEST-EVIDENCE.md)
