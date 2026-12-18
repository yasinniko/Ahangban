# R005 test evidence

At development commit `7408e11`, locked offline dependency resolution succeeded and the focused Flutter file-operation journal suite passed all five tests. The fixture reopens a temporary database and exercises idempotence with unchanged media.

| Source | Windows 2022 | Ubuntu 24.04 | Installation |
| --- | --- | --- | --- |
| [`b149fbb` CI](https://github.com/yasinniko/Ahangban/actions/runs/50170762075) | 140 Flutter passed, 1 existing skip, 22 Rust passed | 140 Flutter passed, 1 existing skip, 22 Rust passed | Both clean installs and synthetic schema v1 to v7 fixtures passed |
| [`1d24e67` CI](https://github.com/yasinniko/Ahangban/actions/runs/50299473759) | Static analysis and native build passed. 143 Flutter passed, 1 existing skip, 26 Rust passed | Static analysis and native build passed. 143 Flutter passed, 1 existing skip, 25 Rust passed | Windows installer compilation failed in Inno Setup. Linux clean install and synthetic schema migration passed. Historical Linux upgrade verification stopped while R003 was opening the schema v1 seed. The two downloaded Linux historical packages passed provenance and SHA-256 checks. |

The later run produced a [Linux preview artifact](https://github.com/yasinniko/Ahangban/actions/runs/50299473759/artifacts/17228541821) with a package SHA-256 manifest. The historical upgrade gate remained red.

[Windows and Persian/English screenshots](R005-SCREENSHOTS.md), the [four-size benchmark](R005-BENCHMARK.md) and the [dependency inventory](R005-LICENSE-AUDIT.md) include their own verification scope. [R004 verification](R004-TEST-EVIDENCE.md) and the [R003 synthetic benchmark](R003-BENCHMARK.md) are historical baselines.
