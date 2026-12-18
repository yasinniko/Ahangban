# R006 verification evidence

R005 CI run 50383039926 remains the accepted baseline. Both systems passed 148 Flutter tests and one existing test was skipped. Windows passed 26 Rust tests and Linux passed 29. [R005 test and installer evidence](R005-TEST-EVIDENCE.md)

R006 passed five focused Windows forced-termination cases and targeted Flutter analysis in the safety worktree. Each case kills a separate child after it records a specific journal phase and verifies media preservation, the recorded phase, and idempotent reconciliation. [Recovery evidence](R006-RECOVERY.md)

The opt-in audio comparison on Windows matched the reference for 11025 Hz mono and stereo fixtures. The 22050 Hz mono and 44100 Hz stereo mismatches were reproduced. [Audio validation and reproduction](R006-AUDIO-VALIDATION.md)

## Integrated Windows and Linux verification

[CI run 50399081520](https://github.com/yasinniko/Ahangban/actions/runs/50399081520) passed on source `e533a76b17e6971528fd74e0e14559c5535cc318`. Each platform passed 152 Flutter tests with one existing skip, including all five isolated process-kill cases. Windows passed 26 Rust tests and Linux passed 29. The two opt-in Rust diagnostics run separately.

Clean startup, synthetic schema v1 migration, Windows portable ZIP launch, and the independent R003, R004, and R005 upgrades passed. In the R005 case, each runner installed and launched its pinned historical package, seeded the app-created database, and verified the library record, locale and theme before and after the R006 install in the same profile.

| Artifact | File | SHA-256 |
| --- | --- | --- |
| [Windows](https://github.com/yasinniko/Ahangban/actions/runs/50399081520/artifacts/17272911518) | Ahangban-Setup.exe | `bfd5ed9ae797d3a9ce33037a9592cd111e368d869e89e7b8860f342eb92d235d` |
| [Windows](https://github.com/yasinniko/Ahangban/actions/runs/50399081520/artifacts/17272911518) | Ahangban-Portable.zip | `a50f8083d5e23c25c60ffdcaf2a5f1b9556566852995ef5e604a19b2d36af96f` |
| [Linux](https://github.com/yasinniko/Ahangban/actions/runs/50399081520/artifacts/17272731057) | ahangban_1.0.2-3_amd64.deb | `953c60ac654a2f7a4691f64825ac1c40bafc2204a0fe084756480b611b927599` |

The CI archives also contain their SHA-256 manifests.
