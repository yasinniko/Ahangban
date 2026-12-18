/// Day-1 audio parsing probe for Phase 1 foundation.
pub fn parse_audio_probe(path: String) -> String {
    format!("parsed:{path}")
}

#[path = "audio_decode.rs"]
pub(super) mod audio_decode;

/// Locally generated Chromaprint fingerprint and measured decoded duration.
#[derive(Debug, Clone)]
pub struct AcousticFingerprintResult {
    pub fingerprint: String,
    pub duration_secs: f64,
    /// `chromaprint` for the compressed, URL-safe fingerprint or
    /// `fingerprint_unavailable` when no fingerprint could be generated.
    pub algorithm: String,
}

/// Generate a local Chromaprint fingerprint. No audio is uploaded.
/// The first 120 seconds are fingerprinted, matching fpcalc's default limit.
/// Duration is measured over the entire decoded stream.
pub fn generate_acoustic_fingerprint(path: String) -> Result<AcousticFingerprintResult, String> {
    fingerprint_with_flag(path, None)
}

pub fn fingerprint_audio_operation(
    path: String,
    operation_id: u64,
) -> Result<AcousticFingerprintResult, String> {
    let flag = super::audio_cancel::token(operation_id)?;
    fingerprint_with_flag(path, Some(&flag))
}

fn fingerprint_with_flag(
    path: String,
    flag: Option<&std::sync::atomic::AtomicBool>,
) -> Result<AcousticFingerprintResult, String> {
    use rusty_chromaprint::{Configuration, FingerprintCompressor, Fingerprinter};
    use std::path::Path;

    let config = Configuration::preset_test2();
    let mut printer = Fingerprinter::new(&config);
    let mut started = false;
    let mut fed_frames = 0u64;
    let info =
        audio_decode::decode_file_checked(Path::new(&path), flag, |samples, rate, channels| {
            if !started {
                printer
                    .start(rate, channels as u32)
                    .map_err(|e| format!("fingerprint initialization failed: {e}"))?;
                started = true;
            }
            let remaining = (u64::from(rate) * 120).saturating_sub(fed_frames);
            let frames = (samples.len() / channels).min(remaining as usize);
            if frames > 0 {
                printer.consume(&samples[..frames * channels]);
                fed_frames += frames as u64;
            }
            Ok(())
        })?;
    printer.finish();
    let duration_secs = info.frames as f64 / info.sample_rate as f64;
    if printer.fingerprint().is_empty() {
        return Ok(AcousticFingerprintResult {
            fingerprint: String::new(),
            duration_secs,
            algorithm: "fingerprint_unavailable".into(),
        });
    }
    let compressed = FingerprintCompressor::from(&config).compress(printer.fingerprint());
    Ok(AcousticFingerprintResult {
        fingerprint: base64_url_no_padding(&compressed),
        duration_secs,
        algorithm: "chromaprint".into(),
    })
}

// Chromaprint's compressed representation uses URL-safe base64 without padding.
fn base64_url_no_padding(bytes: &[u8]) -> String {
    const ALPHABET: &[u8; 64] = b"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_";
    let mut out = String::with_capacity((bytes.len() * 4 + 2) / 3);
    for chunk in bytes.chunks(3) {
        let a = chunk[0];
        let b = chunk.get(1).copied().unwrap_or(0);
        let c = chunk.get(2).copied().unwrap_or(0);
        out.push(ALPHABET[(a >> 2) as usize] as char);
        out.push(ALPHABET[(((a & 3) << 4) | (b >> 4)) as usize] as char);
        if chunk.len() > 1 {
            out.push(ALPHABET[(((b & 15) << 2) | (c >> 6)) as usize] as char);
        }
        if chunk.len() > 2 {
            out.push(ALPHABET[(c & 63) as usize] as char);
        }
    }
    out
}

#[flutter_rust_bridge::frb(init)]
pub fn init_app() {
    flutter_rust_bridge::setup_default_user_utils();
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn base64_url_encoding() {
        assert_eq!(base64_url_no_padding(&[0xfb, 0xff]), "-_8");
        assert_eq!(base64_url_no_padding(b"foo"), "Zm9v");
        assert_eq!(base64_url_no_padding(b"f"), "Zg");
    }
    #[test]
    fn chromaprint_matches_reference_fixture() {
        // Generated integer waveform. Reference produced by FFmpeg's libchromaprint
        // muxer with -algorithm 1, using the same 11025 Hz mono PCM input.
        let rate = 11025u32;
        let count = rate * 16;
        let mut wav = Vec::new();
        wav.extend_from_slice(b"RIFF");
        wav.extend_from_slice(&(36 + count * 2).to_le_bytes());
        wav.extend_from_slice(b"WAVEfmt ");
        wav.extend_from_slice(&16u32.to_le_bytes());
        wav.extend_from_slice(&1u16.to_le_bytes());
        wav.extend_from_slice(&1u16.to_le_bytes());
        wav.extend_from_slice(&rate.to_le_bytes());
        wav.extend_from_slice(&(rate * 2).to_le_bytes());
        wav.extend_from_slice(&2u16.to_le_bytes());
        wav.extend_from_slice(&16u16.to_le_bytes());
        wav.extend_from_slice(b"data");
        wav.extend_from_slice(&(count * 2).to_le_bytes());
        let mut phase = 0i32;
        for i in 0..count {
            let note = [220, 330, 247, 392, 262, 294, 349, 196][((i / (rate / 2)) % 8) as usize];
            phase = (phase + note * 65536 / rate as i32) & 65535;
            let tri = (phase - 32768).abs() - 16384;
            let tri2 = (((phase * 3) & 65535) - 32768).abs() - 16384;
            let sample = (tri + tri2.div_euclid(3)) as i16;
            wav.extend_from_slice(&sample.to_le_bytes());
        }
        let path =
            std::env::temp_dir().join(format!("ahangban-reference-{}.wav", std::process::id()));
        std::fs::write(&path, wav).unwrap();
        let result = generate_acoustic_fingerprint(path.to_string_lossy().into_owned()).unwrap();
        std::fs::remove_file(path).unwrap();
        assert_eq!(result.algorithm, "chromaprint");
        assert_eq!(result.duration_secs, 16.0);
        assert_eq!(result.fingerprint, "AQAAbFsi0hSaJErB2BmSBzn-El9yXDmeOpjyLKhOBS-CBD-effiOh9EDT-3xMA_-48iZ4dGOS3oSNLwSoX_wJMJePch-7DlmHn-GKpHRNM2QHcnxZfgU3XiOJ8dkJwuac7gKJAiebRmuF2-SB01ztIt6vPrxImeG-7iU5EJ7KQmaJ7iEPYkM-g-i59jxDz-8eeAPHSc-JeFSPML1YE9TNNcSVL9wJAj-4Ymc4Uk89E-EZnGPpzmeFDkpPMcrlJk1oblwEleE_ciO_Zif4TkcKc3A-0iOHH-JR8lxHU8dTHkWVCYVALQOYAwRpAxhgAFoEBAECgfEQgYYIoADgglnDJBkfQOcQAgBxgQC1AggxEIGEOIYAsIZQ6AgTKlyHDICAUAYYBIwI6BXlADHHJDOQAcgUGodwBgySAE");
    }

    #[test]
    fn decodes_supported_compressed_formats() {
        let root = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/fixtures");
        for name in [
            "generated.flac",
            "generated.mp3",
            "generated.m4a",
            "generated.ogg",
        ] {
            let info = audio_decode::decode_file(&root.join(name), |samples, rate, channels| {
                assert!(!samples.is_empty());
                assert_eq!(rate, 11025);
                assert_eq!(channels, 1);
                Ok(())
            })
            .unwrap_or_else(|e| panic!("{name}: {e}"));
            assert!(
                (info.frames as f64 / info.sample_rate as f64 - 2.0).abs() < 0.15,
                "{name}: {info:?}"
            );
        }
    }

    #[test]
    fn invalid_inputs_never_produce_a_fingerprint() {
        let dir = std::env::temp_dir();
        for (index, bytes) in [b"".as_slice(), b"not audio", b"RIFF\x10\x00\x00\x00WAV"]
            .iter()
            .enumerate()
        {
            let path = dir.join(format!(
                "ahangban-invalid-{}-{index}.wav",
                std::process::id()
            ));
            std::fs::write(&path, bytes).unwrap();
            assert!(generate_acoustic_fingerprint(path.to_string_lossy().into_owned()).is_err());
            std::fs::remove_file(path).unwrap();
        }
        let missing = dir.join(format!("ahangban-missing-{}.wav", std::process::id()));
        assert!(generate_acoustic_fingerprint(missing.to_string_lossy().into_owned()).is_err());
    }

    #[test]
    fn rejects_truncated_flac() {
        let bytes = include_bytes!(concat!(
            env!("CARGO_MANIFEST_DIR"),
            "/tests/fixtures/generated.flac"
        ));
        let path =
            std::env::temp_dir().join(format!("ahangban-truncated-{}.flac", std::process::id()));
        std::fs::write(&path, &bytes[..bytes.len() / 2]).unwrap();
        assert!(generate_acoustic_fingerprint(path.to_string_lossy().into_owned()).is_err());
        std::fs::remove_file(path).unwrap();
    }
}

#[cfg(test)]
// Opt-in parity probe. FFmpeg 8.0 with libchromaprint, algorithm 1.
// On the measured Windows build 11025 Hz mono matched for WAV/FLAC.
// 22050 Hz mono and 44100 Hz stereo differed for both formats. The
// native and reference resampling/downmix paths may differ. The exact
// cause has not been isolated. This probe fails on any mismatch.
// Run: cargo test --lib compare_ffmpeg_chromaprint -- --ignored --nocapture --test-threads=1
mod reference_comparison {
    use super::*;
    use std::process::Command;

    // Integer-only synthesis keeps the input identical across platforms.
    fn synthetic_wav(rate: u32, channels: u16, variant: u32) -> Vec<u8> {
        let frames = rate * 20;
        let size = frames * u32::from(channels) * 2;
        let mut wav = Vec::new();
        wav.extend_from_slice(b"RIFF");
        wav.extend_from_slice(&(36 + size).to_le_bytes());
        wav.extend_from_slice(b"WAVEfmt ");
        wav.extend_from_slice(&16u32.to_le_bytes());
        wav.extend_from_slice(&1u16.to_le_bytes());
        wav.extend_from_slice(&channels.to_le_bytes());
        wav.extend_from_slice(&rate.to_le_bytes());
        wav.extend_from_slice(&(rate * u32::from(channels) * 2).to_le_bytes());
        wav.extend_from_slice(&(channels * 2).to_le_bytes());
        wav.extend_from_slice(&16u16.to_le_bytes());
        wav.extend_from_slice(b"data");
        wav.extend_from_slice(&size.to_le_bytes());
        let mut phase = 0u32;
        for i in 0..frames {
            let note = if variant == 0 {
                [262, 392, 330, 440, 294, 349][((i / (rate / 3)) % 6) as usize]
            } else {
                [110, 165, 220, 147, 196][((i / (rate / 2)) % 5) as usize]
            };
            phase = (phase + note * 65536 / rate) & 65535;
            let triangle = (phase as i32 - 32768).abs() - 16384;
            let harmonic = (((phase * (variant + 2)) & 65535) as i32 - 32768).abs() - 16384;
            for channel in 0..channels {
                let sample = if channel == 0 {
                    triangle + harmonic / 3
                } else {
                    triangle / 2 - harmonic / 2
                };
                wav.extend_from_slice(&(sample as i16).to_le_bytes());
            }
        }
        wav
    }

    #[test]
    #[ignore = "requires FFmpeg with libchromaprint"]
    fn compare_ffmpeg_chromaprint() {
        let mut mismatches = Vec::new();
        for (rate, channels, variant) in [(11025, 1, 0), (11025, 2, 0), (22050, 1, 0), (44100, 2, 1)] {
            let stem =
                std::env::temp_dir().join(format!("ahangban-cp-{}-{rate}-{channels}-{variant}", std::process::id()));
            let wav = stem.with_extension("wav");
            let flac = stem.with_extension("flac");
            std::fs::write(&wav, synthetic_wav(rate, channels, variant)).unwrap();
            let conversion = Command::new("ffmpeg")
                .args(["-v", "error", "-y", "-i"])
                .arg(&wav)
                .args(["-c:a", "flac"])
                .arg(&flac)
                .output()
                .unwrap();
            assert!(
                conversion.status.success(),
                "{}",
                String::from_utf8_lossy(&conversion.stderr)
            );
            let normalized = stem.with_extension("normalized.wav");
            let conversion = Command::new("ffmpeg")
                .args(["-v", "error", "-y", "-i"])
                .arg(&wav)
                .args(["-ar", "11025", "-ac", "1", "-c:a", "pcm_s16le"])
                .arg(&normalized)
                .output()
                .unwrap();
            assert!(
                conversion.status.success(),
                "{}",
                String::from_utf8_lossy(&conversion.stderr)
            );
            let original_reference = Command::new("ffmpeg")
                .args(["-v", "error", "-i"])
                .arg(&wav)
                .args(["-f", "chromaprint", "-algorithm", "1", "-"])
                .output()
                .unwrap();
            assert!(original_reference.status.success());
            let normalized_reference = Command::new("ffmpeg")
                .args(["-v", "error", "-i"])
                .arg(&normalized)
                .args(["-f", "chromaprint", "-algorithm", "1", "-"])
                .output()
                .unwrap();
            assert!(normalized_reference.status.success());
            let normalize = |bytes: Vec<u8>| {
                String::from_utf8(bytes)
                    .unwrap()
                    .trim()
                    .trim_end_matches('=')
                    .replace('+', "-")
                    .replace('/', "_")
            };
            let original_reference = normalize(original_reference.stdout);
            let normalized_reference = normalize(normalized_reference.stdout);
            let normalized_local =
                generate_acoustic_fingerprint(normalized.to_string_lossy().into_owned()).unwrap();
            println!("rate={rate} normalized_local_matches_normalized_reference={} normalized_reference_matches_original_reference={}",
                normalized_local.fingerprint == normalized_reference, normalized_reference == original_reference);
            std::fs::remove_file(normalized).unwrap();
            for path in [&wav, &flac] {
                let output = Command::new("ffmpeg")
                    .args(["-v", "error", "-i"])
                    .arg(path)
                    .args(["-map", "0:a:0", "-f", "chromaprint", "-algorithm", "1", "-"])
                    .output()
                    .unwrap();
                assert!(
                    output.status.success(),
                    "{}",
                    String::from_utf8_lossy(&output.stderr)
                );
                let reference = String::from_utf8(output.stdout)
                    .unwrap()
                    .trim()
                    .trim_end_matches('=')
                    .replace('+', "-")
                    .replace('/', "_");
                let local =
                    generate_acoustic_fingerprint(path.to_string_lossy().into_owned()).unwrap();
                let equal = local.fingerprint == reference;
                println!("rate={rate} channels={channels} format={} equal={equal} local_len={} reference_len={} duration={}",
                    path.extension().unwrap().to_string_lossy(), local.fingerprint.len(), reference.len(), local.duration_secs);
                if !equal {
                    mismatches.push(format!(
                        "{path:?}: first differing byte {:?}",
                        local
                            .fingerprint
                            .bytes()
                            .zip(reference.bytes())
                            .position(|(a, b)| a != b)
                    ));
                }
            }
            std::fs::remove_file(wav).unwrap();
            std::fs::remove_file(flac).unwrap();
        }
        assert!(mismatches.is_empty(), "{}", mismatches.join("\n"));
    }
}
