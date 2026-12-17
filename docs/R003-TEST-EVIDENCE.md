# R003 test evidence

Windows verification passed with 122 Flutter tests, 20 Rust tests, and clean Flutter analysis. One pre-existing Flutter test remains skipped for metadata HTTP injection. The native integration tests used the locked Cargo debug build.

The Windows release build and portable startup passed. The executable initialized a separate SQLite profile. The first build encountered pub.dev authorization for Cargokit’s yaml dependency. Release scripts now bundle the library built through locked Cargo. Default plugin builds still use Cargokit.

Restore tests used isolated SQLite files and exercised staging, unrelated-database rejection, preservation of the original, and interruption between the rename steps. Other regressions exercised destination collisions, persistent journal state, cross-tier duplicate edges, and ID3 writes.

The final engineering commit passed CI on Ubuntu 24.04 and Windows Server 2022. Both jobs passed analysis, Flutter and Rust tests, their native integration tests, release builds, and installation smoke checks. [Successful workflow run](https://github.com/yasinniko/Ahangban/actions/runs/50091796048)
