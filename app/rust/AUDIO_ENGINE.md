# Local audio analysis

The Rust decoder uses Symphonia 0.5.4 with explicitly enabled WAV/PCM,
FLAC, MP3, ISO MP4/M4A (AAC-LC and ALAC), and Ogg/Vorbis support.
Opus, HE-AAC and other codecs are not enabled. Recognition depends on the
actual container and codec. Unsupported inputs return an error to the caller.

The decoder converts each decoded packet to interleaved signed 16-bit samples.
It bounds its own conversion buffer and feeds only the first 120 seconds to the
fingerprinter. It decodes the remainder to measure duration. Decoder and demuxer
internal allocations occur before the conversion-buffer check and are not
bounded by that check. A stream that changes rate or channel count is rejected.
WAV and FLAC declared sample counts are checked when available. Other formats
can report an ordinary end of stream after truncation, especially when they
lack a reliable declared length. Inspection provides additional header checks.

Fingerprinting uses rusty-chromaprint 0.3.0 preset test2 (algorithm ID 1),
Chromaprint compression and URL-safe unpadded base64. Empty fingerprints are
reported as unavailable. A generated 16-second 11025 Hz mono waveform is checked
against FFmpeg's libchromaprint muxer with algorithm 1, including the complete
encoded output. This verifies that fixture, not every codec, resampler, platform
or AcoustID service response. Duration is measured over decoded frames.

Cargo metadata identifies rusty-chromaprint as MIT and the enabled Symphonia
crates as MPL-2.0. Review the dependency licenses and codec patent obligations
for each distribution target. Cargo.lock records the full resolved dependency
set. No external binaries are required at runtime.

The small audio files under tests/fixtures are generated from the integer
waveform in the `chromaprint_matches_reference_fixture` test. They contain no
recorded music. FFmpeg was used to encode the first two seconds as FLAC, MP3,
AAC in M4A, and Vorbis in Ogg for decoder tests.
