# R006 audio validation

The opt-in R005 comparison was repeated with FFmpeg 8.0 full build and
rusty-chromaprint 0.3.0. An additional 11025 Hz stereo control isolates
channel conversion without rate conversion. All fixtures are 20 seconds,
with WAV and lossless FLAC comparisons giving identical outcomes.

| Rate | Channels | Native versus FFmpeg |
| --- | --- | --- |
| 11025 | mono | match |
| 11025 | stereo | match |
| 22050 | mono | mismatch, first base64 difference at 229 |
| 44100 | stereo | mismatch, first base64 difference at 208 |

Positions are zero-based. FFmpeg conversion to 11025 Hz mono PCM produced
matching native and reference fingerprints for every fixture. The converted
reference also matched the original reference in each case.

## Processing evidence

In rusty-chromaprint 0.3.0, src/fingerprinter.rs defines
DEFAULT_SAMPLE_RATE as 11025. In src/audio_processor.rs, load averages
stereo samples using signed integer division by two. reset constructs a
rubato SincFixedIn when the input rate differs from the target, with
sinc_len 16, cutoff 0.8, oversampling 128, nearest interpolation and a
Blackman window. resample converts i16 samples to f64 by division by
i16::MAX and passes the resampled output to the consumer.

The mono 22050 Hz failure establishes that stereo mixing is unnecessary
for a mismatch. The stereo 11025 Hz match shows that mixing alone does
not cause a mismatch for this fixture. Together these implicate the
rate-conversion path. They do not prove which filter, rounding, buffering,
or clock boundary differs from the reference, nor rule out other stereo
signals exposing mixing differences. No reference intermediate PCM or
resampler clock trace was captured.

## Reproduction

From app/rust, with FFmpeg on PATH and its Chromaprint muxer enabled:

    cargo test --offline --locked --lib compare_ffmpeg_chromaprint -- --ignored --nocapture --test-threads=1

The probe intentionally fails on mismatches. Production processing and
fingerprint identifiers remain unchanged. Exact parity and the effect of
any proposed processing change on existing identifiers remain unverified.
