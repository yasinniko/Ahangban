# R005 test evidence

At development commit `7408e11`, locked offline dependency resolution succeeded and the focused Flutter file-operation journal suite passed all five tests. The fixture reopens a temporary database and exercises idempotence with unchanged media.

| Source | Windows 2022 | Ubuntu 24.04 | Installation |
| --- | --- | --- | --- |
| [`b149fbb` CI](https://github.com/yasinniko/Ahangban/actions/runs/50170762075) | 140 Flutter passed, 1 existing skip, 22 Rust passed | 140 Flutter passed, 1 existing skip, 22 Rust passed | Both installer smoke tests with synthetic schema v1 to v7 fixtures passed |
| [`1d24e67` CI](https://github.com/yasinniko/Ahangban/actions/runs/50299473759) | Static analysis and native build passed. 143 Flutter passed, 1 existing skip, 26 Rust passed | Static analysis and native build passed. 143 Flutter passed, 1 existing skip, 25 Rust passed | Windows installer compilation failed in Inno Setup. Linux clean install and synthetic schema migration passed. Historical Linux upgrade verification stopped while R003 was opening the schema v1 seed. The two downloaded Linux historical packages passed provenance and SHA-256 checks. |
| [`93f5275` CI](https://github.com/yasinniko/Ahangban/actions/runs/50375748642) | 143 Flutter passed, 1 existing skip, 26 Rust passed | 143 Flutter passed, 1 existing skip, 25 Rust passed | Clean startup, synthetic schema v1 migration, and independent direct R003 and R004 upgrades passed on both platforms |
| [`c9ab797` CI](https://github.com/yasinniko/Ahangban/actions/runs/50383039926) | 148 Flutter passed, 1 existing skip, 26 Rust passed | 148 Flutter passed, 1 existing skip, 29 Rust passed | Clean startup, synthetic schema v1 migration, independent direct R003 and R004 upgrades and separate Windows portable launch passed |

The green build used the actual historical installer or DEB for each isolated case. The old application created its own schema. The test seeded a representative song record and locale/theme preferences, then verified the database before and after the R005 install. Both historical editions already use schema v7. The separate v1 fixture exercises migration to v7.

| Verified preview artifact | File | SHA-256 |
| --- | --- | --- |
| [Windows](https://github.com/yasinniko/Ahangban/actions/runs/50383039926/artifacts/17266525224) | `Ahangban-Setup.exe` | `a263e88e5538c5dd2a89ca39c6ce22233b5362be8f10c3fd5a2639f1a7ba0949` |
| [Windows](https://github.com/yasinniko/Ahangban/actions/runs/50383039926/artifacts/17266525224) | `Ahangban-Portable.zip` | `9e4542fc73159991bcf2656d3e7869bf9de56b903fb3a4b137bbe8b01fc6a0f2` |
| [Linux](https://github.com/yasinniko/Ahangban/actions/runs/50383039926/artifacts/17265271131) | `ahangban_1.0.1-2_amd64.deb` | `47aee2dc0a0f56d9efb3803573632bd6a4ae189f21560c4c801ecf47ec687975` |

Both jobs passed the child-process termination and production instance-lease tests. Two opt-in Rust diagnostics run separately from CI. The WAV cancellation measurement passed locally and the Chromaprint diagnostic reproduced higher-rate differences. [Process evidence](R005-CHILD-CRASH.md) · [Cancellation measure](R005-CANCELLATION.md) · [Fingerprint comparisons](R005-CHROMAPRINT.md)

[English and Persian Windows screenshots](R005-SCREENSHOTS.md), the [four-size benchmark](R005-BENCHMARK.md) and the [dependency inventory](R005-LICENSE-AUDIT.md) include their own verification scope. [R004 verification](R004-TEST-EVIDENCE.md) and the [R003 synthetic benchmark](R003-BENCHMARK.md) are historical baselines.
