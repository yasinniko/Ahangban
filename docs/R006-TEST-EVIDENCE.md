# R006 verification evidence

R005 CI run 50383039926 remains the accepted baseline. Both systems passed 148 Flutter tests and one existing test was skipped. Windows passed 26 Rust tests and Linux passed 29. [R005 test and installer evidence](R005-TEST-EVIDENCE.md)

R006 passed five focused Windows forced-termination cases and targeted Flutter analysis in the safety worktree. Each case kills a separate child after it records a specific journal phase and verifies media preservation, the recorded phase, and idempotent reconciliation. [Recovery evidence](R006-RECOVERY.md)

The opt-in audio comparison on Windows matched the reference for 11025 Hz mono and stereo fixtures. The 22050 Hz mono and 44100 Hz stereo mismatches were reproduced. [Audio validation and reproduction](R006-AUDIO-VALIDATION.md)
