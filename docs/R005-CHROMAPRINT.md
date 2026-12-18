# R005 Chromaprint reference comparison

## Reproduction

The opt-in test `api::audio_parser::reference_comparison::compare_ffmpeg_chromaprint`
in `app/rust/src/api/audio_parser.rs` generates 20-second integer PCM signals
locally. It encodes each WAV to FLAC using FFmpeg and compares the native
fingerprint with FFmpeg's Chromaprint muxer using algorithm 1. Base64 padding
and alphabet are normalized before comparison. No network service is used.

From `app/rust`, with FFmpeg on PATH and its Chromaprint muxer enabled

```powershell
ffmpeg -version
ffmpeg -hide_banner -h muxer=chromaprint
cargo test --lib compare_ffmpeg_chromaprint -- --ignored --nocapture --test-threads=1
```

The test is ignored in ordinary CI. It exits unsuccessfully if any exact
comparison differs. The synthetic generator and comparison are versioned in Git
with the native code, so a checkout of this commit reproduces the inputs without
external media fixtures. The existing 11025 Hz reference test remains unchanged.

## Observations

Measured on Windows 11 (build 22631) with FFmpeg 8.0 full build by Gyan,
configured with `--enable-chromaprint`, and the default Rust test profile.

| Input | WAV | FLAC |
| --- | --- | --- |
| 11025 Hz mono | match | match |
| 22050 Hz mono | mismatch, first encoded byte 229 | same mismatch |
| 44100 Hz stereo | mismatch, first encoded byte 208 | same mismatch |

Byte positions are zero-based. The 22050 Hz case produced 526 native and 527
reference base64 characters. The 44100 Hz case produced 490 characters on both
sides. All native durations were 20 seconds.

As a diagnostic, FFmpeg converted each input to 11025 Hz mono signed 16-bit PCM
using `-ar 11025 -ac 1 -c:a pcm_s16le`. For all three signals, the native
fingerprint of this converted WAV matched the reference of the converted WAV,
and the reference matched the reference of the original WAV. This establishes
that the compared paths agree after this conversion for these fixtures. It does
not isolate the precise difference in native resampling, channel mixing, or
other processing. Higher-rate exact parity remains open. Production processing
and fingerprint identifiers were left unchanged.
