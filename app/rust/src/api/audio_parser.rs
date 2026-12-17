/// Day-1 audio parsing probe for Phase 1 foundation.
pub fn parse_audio_probe(path: String) -> String {
    format!("parsed:{path}")
}

/// Chromaprint-style acoustic fingerprint generated **locally**.
///
/// The audio file never leaves the device. Only the compact fingerprint string
/// stays local together with its measured duration.
#[derive(Debug, Clone)]
pub struct AcousticFingerprintResult {
    pub fingerprint: String,
    pub duration_secs: f64,
    /// `chromaprint_lite` — pure-Rust chroma energy fingerprint suitable for
    /// experimental local matching only. The value is not an AcoustID fingerprint.
    pub algorithm: String,
}

/// Generate an acoustic fingerprint for [path] without uploading audio.
///
/// Supported foundation formats: uncompressed WAV (PCM). Other containers
/// return an unavailable result so callers can fall back to metadata-only matching.
pub fn generate_acoustic_fingerprint(path: String) -> Result<AcousticFingerprintResult, String> {
    fingerprint_file(&path)
}

fn fingerprint_file(path: &str) -> Result<AcousticFingerprintResult, String> {
    use std::fs::File;
    use std::io::{Read, Seek};

    // This decoder is experimental. Large/unrecognized files stay available
    // for local indexing without buffering their contents for fingerprinting.
    const MAX_WAV_BYTES: u64 = 16 * 1024 * 1024;
    let mut file = File::open(path).map_err(|e| format!("open failed: {e}"))?;
    let mut header = [0u8; 12];
    let read = file.read(&mut header).map_err(|e| format!("read failed: {e}"))?;
    let recognized = read == header.len() && &header[..4] == b"RIFF" && &header[8..] == b"WAVE";
    if !recognized || file.metadata().map_err(|e| e.to_string())?.len() > MAX_WAV_BYTES {
        return Ok(unavailable_fingerprint());
    }

    file.rewind().map_err(|e| e.to_string())?;
    let mut bytes = Vec::new();
    file.take(MAX_WAV_BYTES + 1)
        .read_to_end(&mut bytes)
        .map_err(|e| format!("read failed: {e}"))?;
    if bytes.len() < 44 || bytes.len() as u64 > MAX_WAV_BYTES {
        return Ok(unavailable_fingerprint());
    }
    fingerprint_wav(&bytes)
}
fn unavailable_fingerprint() -> AcousticFingerprintResult {
    AcousticFingerprintResult {
        fingerprint: String::new(),
        duration_secs: 0.0,
        algorithm: "fingerprint_unavailable".into(),
    }
}

fn fingerprint_wav(bytes: &[u8]) -> Result<AcousticFingerprintResult, String> {
    let channels = u16::from_le_bytes([bytes[22], bytes[23]]) as usize;
    let sample_rate = u32::from_le_bytes([bytes[24], bytes[25], bytes[26], bytes[27]]) as usize;
    let bits_per_sample = u16::from_le_bytes([bytes[34], bytes[35]]) as usize;
    if channels == 0 || sample_rate == 0 || !matches!(bits_per_sample, 8 | 16) {
        return Err("invalid WAV header".into());
    }

    let Some(pcm) = find_wav_data_chunk(bytes) else { return Ok(unavailable_fingerprint()); };
    let bytes_per_sample = bits_per_sample / 8;
    if bytes_per_sample == 0 {
        return Err("invalid bits per sample".into());
    }

    let mut samples: Vec<i16> = Vec::with_capacity(pcm.len() / bytes_per_sample.max(1));
    let mut i = 0;
    while i + bytes_per_sample <= pcm.len() {
        let sample = match bits_per_sample {
            8 => ((pcm[i] as i16) - 128) * 256,
            16 => i16::from_le_bytes([pcm[i], pcm[i + 1]]),
            _ => i16::from_le_bytes([pcm[i], pcm[i + 1.min(bytes_per_sample - 1)]]),
        };
        // Downmix: take first channel only.
        if channels == 1 || (i / bytes_per_sample) % channels == 0 {
            samples.push(sample);
        }
        i += bytes_per_sample * channels.max(1);
    }

    let duration_secs = samples.len() as f64 / sample_rate.max(1) as f64;
    let fingerprint = chroma_fingerprint_from_pcm(&samples, sample_rate);
    Ok(AcousticFingerprintResult {
        fingerprint,
        duration_secs,
        algorithm: "chromaprint_lite".to_string(),
    })
}

fn find_wav_data_chunk(bytes: &[u8]) -> Option<&[u8]> {
    let mut offset = 12;
    while offset + 8 <= bytes.len() {
        let id = &bytes[offset..offset + 4];
        let size = u32::from_le_bytes([
            bytes[offset + 4],
            bytes[offset + 5],
            bytes[offset + 6],
            bytes[offset + 7],
        ]) as usize;
        if id == b"data" {
            return bytes.get(offset + 8..(offset + 8).checked_add(size)?);
        }
        offset = offset.checked_add(8)?.checked_add(size)?.checked_add(size % 2)?;
    }
    None
}

/// Simplified Chromaprint-inspired fingerprint:
/// frame energy across coarse bands → quantized bits → compact hex string.
fn chroma_fingerprint_from_pcm(samples: &[i16], sample_rate: usize) -> String {
    if samples.is_empty() {
        return "0".to_string();
    }
    let frame_size = (sample_rate / 10).max(256); // ~100ms
    let bands = 12usize;
    let mut bits: Vec<u8> = Vec::new();

    let mut offset = 0;
    while offset + frame_size <= samples.len() {
        let frame = &samples[offset..offset + frame_size];
        let mut band_energy = vec![0.0f64; bands];
        for (i, sample) in frame.iter().enumerate() {
            let band = (i * bands) / frame_size;
            let s = *sample as f64;
            band_energy[band] += s * s;
        }
        let mut byte = 0u8;
        for (b, energy) in band_energy.iter().enumerate().take(8) {
            let next = band_energy.get(b + 1).copied().unwrap_or(0.0);
            if *energy > next {
                byte |= 1 << b;
            }
        }
        bits.push(byte);
        offset += frame_size;
        if bits.len() >= 256 {
            break;
        }
    }

    if bits.is_empty() {
        // Extremely short audio: hash a few samples.
        let mut acc = 0u64;
        for (i, s) in samples.iter().take(64).enumerate() {
            acc ^= (*s as u64).wrapping_mul(i as u64 + 1);
        }
        return format!("{acc:x}");
    }

    bits.iter().map(|b| format!("{b:02x}")).collect()
}

#[flutter_rust_bridge::frb(init)]
pub fn init_app() {
    flutter_rust_bridge::setup_default_user_utils();
}
#[cfg(test)]
mod tests {
    use super::*;
    use std::env::temp_dir;
    use std::fs::{File, remove_file};
    use std::io::Write;

    fn create_temp_wav(name: &str, content: &[u8]) -> std::path::PathBuf {
        let mut path = temp_dir();
        path.push(name);
        let mut file = File::create(&path).unwrap();
        file.write_all(content).unwrap();
        path
    }

    #[test]
    fn test_fingerprint_wav_valid() {
        let mut data = b"RIFF____WAVEfmt \x10\x00\x00\x00\x01\x00\x01\x00\x44\xAC\x00\x00\x88\x58\x01\x00\x02\x00\x10\x00data____".to_vec();
        let data_size = 4096u32;
        let riff_size = 36 + data_size;
        data[4..8].copy_from_slice(&riff_size.to_le_bytes());
        data[40..44].copy_from_slice(&data_size.to_le_bytes());
        data.extend(vec![0u8; data_size as usize]);

        let path = create_temp_wav("test_valid.wav", &data);
        let res = generate_acoustic_fingerprint(path.to_str().unwrap().to_string()).unwrap();
        assert_eq!(res.algorithm, "chromaprint_lite");
        assert_eq!(res.fingerprint, "0");

        remove_file(path).unwrap();
    }

    #[test]
    fn test_fingerprint_wav_truncated() {
        let data = b"RIFF\x10\x00\x00\x00WAV".to_vec();
        let path = create_temp_wav("test_truncated.wav", &data);
        let res = generate_acoustic_fingerprint(path.to_str().unwrap().to_string()).unwrap();
        assert_eq!(res.algorithm, "fingerprint_unavailable");
        remove_file(path).unwrap();
    }

    #[test]
    fn test_fingerprint_empty() {
        let path = create_temp_wav("test_empty.wav", &[]);
        let res = generate_acoustic_fingerprint(path.to_str().unwrap().to_string()).unwrap();
        assert_eq!(res.algorithm, "fingerprint_unavailable");
        remove_file(path).unwrap();
    }

    #[test]
    fn test_fingerprint_non_wav() {
        let path = create_temp_wav("test_mp3.mp3", b"ID3.....some mp3 data");
        let res = generate_acoustic_fingerprint(path.to_str().unwrap().to_string()).unwrap();
        assert_eq!(res.algorithm, "fingerprint_unavailable");
        remove_file(path).unwrap();
    }
}
