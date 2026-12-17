# R004 integration checkpoint

Base: R003 `4868de3`. Implementation is performed in separate task branches and worktrees. This branch is the review and integration branch.

| Assignment | Ownership | Acceptance evidence |
| --- | --- | --- |
| 01 File operations | Native transfer and file-operation journal | Destination collision tests, preservation of unverifiable data, restart and reconciliation fixtures |
| 02 Audio engine | Native decode, inspection and fingerprint APIs | Real fixture decoding, verified compatibility before AcoustID forwarding, bounded memory and native error coverage |
| 03 Database | Backup, restore and legacy migration | Real SQLite fixtures, process exclusion and restore interruption coverage |
| 04 Metadata and duplicates | Undo snapshots, metadata and duplicate behavior | Undo round trip, missing fields, stale file and duplicate evidence cases |
| 05 Product UI | Library workflow and desktop design | Widget coverage, keyboard and empty states, real application screenshots |
| 06 Localization | App locale, strings and RTL | Persian and English, directionality and mixed-script widget tests |
| 07 Verification | Failure fixtures, benchmarks and evidence | Reproducible measurements and platform results, with explicit exclusions |
| 08 Packaging | CI, installer checks and release evidence | Install and upgrade checks, verified packages and dependency license inventory |

A release gate remains open until the integrated code and the relevant platform evidence support closure. Packaging does not authorize an official release or a merge to master.
