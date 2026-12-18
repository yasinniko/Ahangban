# R005 test evidence

At development commit `7408e11`, locked offline dependency resolution succeeded and the focused Flutter file-operation journal suite passed all five tests. The fixture reopens a temporary database and exercises idempotence with unchanged media.

| Source | Windows 2022 | Ubuntu 24.04 | Installation |
| --- | --- | --- | --- |
| [`b149fbb` CI](https://github.com/yasinniko/Ahangban/actions/runs/50170762075) | 140 Flutter passed, 1 existing skip, 22 Rust passed | 140 Flutter passed, 1 existing skip, 22 Rust passed | Both installer smoke tests with synthetic schema v1 to v7 fixtures passed |
| [`1d24e67` CI](https://github.com/yasinniko/Ahangban/actions/runs/50299473759) | Static analysis and native build passed. 143 Flutter passed, 1 existing skip, 26 Rust passed | Static analysis and native build passed. 143 Flutter passed, 1 existing skip, 25 Rust passed | Windows installer compilation failed in Inno Setup. Linux clean install and synthetic schema migration passed. Historical Linux upgrade verification stopped while R003 was opening the schema v1 seed. The two downloaded Linux historical packages passed provenance and SHA-256 checks. |
| [`93f5275` CI](https://github.com/yasinniko/Ahangban/actions/runs/50375748642) | 143 Flutter passed, 1 existing skip, 26 Rust passed | 143 Flutter passed, 1 existing skip, 25 Rust passed | Clean startup, synthetic schema v1 migration, and independent direct R003 and R004 upgrades passed on both platforms |

The green build used the actual historical installer or DEB for each isolated case. The old application created its own schema. The test seeded a representative song record and locale/theme preferences, then verified the database before and after the R005 install. Both historical editions already use schema v7. The separate v1 fixture exercises migration to v7.

| Verified preview artifact | File | SHA-256 |
| --- | --- | --- |
| [Windows](https://github.com/yasinniko/Ahangban/actions/runs/50375748642/artifacts/17263675436) | `Ahangban-Setup.exe` | `890a119a3cf8cd958c0ffd379052443b1a976624b9775e858ccc1a6f10a5b87b` |
| [Windows](https://github.com/yasinniko/Ahangban/actions/runs/50375748642/artifacts/17263675436) | `Ahangban-Portable.zip` | `7d2caeec2a7c8b1887c16fa19176d9010b5f2d07f6be0724431cb6e01e3718c2` |
| [Linux](https://github.com/yasinniko/Ahangban/actions/runs/50375748642/artifacts/17261929761) | `ahangban_1.0.1-2_amd64.deb` | `a9102dbbed439d7661ae504d71079d1d38d3a853ebcf5b01691324d69065d3e5` |


[English and Persian Windows screenshots](R005-SCREENSHOTS.md), the [four-size benchmark](R005-BENCHMARK.md) and the [dependency inventory](R005-LICENSE-AUDIT.md) include their own verification scope. [R004 verification](R004-TEST-EVIDENCE.md) and the [R003 synthetic benchmark](R003-BENCHMARK.md) are historical baselines.
