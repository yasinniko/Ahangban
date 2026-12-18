//! Deep audio inspection: corruption detection + audio-payload-only hashing.
//!
//! Public APIs never panic — callers map `is_corrupted` / `error_message` to
//! Dart `CorruptionFailure` / `InfrastructureFailure`.

use sha2::{Digest, Sha256};
use std::fs::File;
use std::io::{Read, Seek, SeekFrom};
use std::path::Path;
use std::sync::atomic::AtomicBool;

/// Structured inspection result (safe across the FRB boundary).
#[derive(Debug, Clone)]
pub struct AudioInspectionResult {
    pub path: String,
    pub is_readable: bool,
    pub is_corrupted: bool,
    /// Semicolon-separated reasons (empty when healthy).
    pub corruption_reasons: String,
    pub format: String,
    pub duration_ms: Option<i64>,
    pub bitrate_kbps: Option<i32>,
    pub sample_rate_hz: Option<i32>,
    pub channels: Option<i32>,
    pub is_lossless: bool,
    /// SHA-256 of the **audio payload only** (ID3/tags excluded when possible).
    pub audio_payload_sha256: Option<String>,
    pub file_size_bytes: u64,
    /// Non-fatal I/O / decode message when inspection partially failed.
    pub error_message: Option<String>,
}

/// Inspect [path] for corruption and compute an audio-payload SHA-256.
///
/// Never panics. Broken headers / truncated streams set `is_corrupted = true`.
pub fn inspect_audio_file(path: String) -> AudioInspectionResult {
    inspect_with_flag(path, None)
}

pub fn inspect_audio_operation(
    path: String,
    operation_id: u64,
) -> Result<AudioInspectionResult, String> {
    let flag = super::audio_cancel::token(operation_id)?;
    super::audio_cancel::check(Some(&flag))?;
    let result = inspect_with_flag(path, Some(&flag));
    super::audio_cancel::check(Some(&flag))?;
    Ok(result)
}

fn inspect_with_flag(path: String, flag: Option<&AtomicBool>) -> AudioInspectionResult {
    match inspect_inner(&path, flag) {
        Ok(mut result) => {
            // Decode recognized streams to measure duration from actual frames.
            // Unsupported codecs remain distinguishable from damaged streams.
            if !result.is_corrupted && matches!(result.format.as_str(), "wav" | "mp3" | "flac") {
                match super::audio_parser::audio_decode::decode_file_checked(
                    Path::new(&path),
                    flag,
                    |_, _, _| Ok(()),
                ) {
                    Ok(info) => {
                        result.duration_ms = Some(
                            (info.frames as f64 * 1000.0 / info.sample_rate as f64).round() as i64,
                        );
                        result.sample_rate_hz = Some(info.sample_rate as i32);
                        result.channels = Some(info.channels as i32);
                    }
                    Err(message) => {
                        result.duration_ms = None;
                        if message.starts_with("audio decode failed:")
                            || message.starts_with("packet read failed:")
                            || message == "no decoded audio frames"
                        {
                            result.is_corrupted = true;
                            result.corruption_reasons = "audio_decode_failed".into();
                        }
                        result.error_message = Some(message);
                    }
                }
            }
            result
        }
        Err(message) => AudioInspectionResult {
            path: path.clone(),
            is_readable: false,
            is_corrupted: true,
            corruption_reasons: format!("unreadable:{message}"),
            format: "unknown".into(),
            duration_ms: None,
            bitrate_kbps: None,
            sample_rate_hz: None,
            channels: None,
            is_lossless: false,
            audio_payload_sha256: None,
            file_size_bytes: 0,
            error_message: Some(message),
        },
    }
}

/// Convenience: SHA-256 of the audio payload only (empty string on failure).
pub fn hash_audio_payload(path: String) -> String {
    let result = inspect_audio_file(path);
    result.audio_payload_sha256.unwrap_or_default()
}

fn inspect_inner(path: &str, flag: Option<&AtomicBool>) -> Result<AudioInspectionResult, String> {
    let path_obj = Path::new(path);
    if !path_obj.exists() {
        return Err(format!("file not found: {path}"));
    }

    let mut file = File::open(path_obj).map_err(|e| format!("open failed: {e}"))?;
    let file_size = file
        .seek(SeekFrom::End(0))
        .map_err(|e| format!("seek failed: {e}"))?;
    file.seek(SeekFrom::Start(0))
        .map_err(|e| format!("rewind failed: {e}"))?;

    if file_size == 0 {
        return Ok(AudioInspectionResult {
            path: path.to_string(),
            is_readable: true,
            is_corrupted: true,
            corruption_reasons: "empty_file".into(),
            format: "unknown".into(),
            duration_ms: None,
            bitrate_kbps: None,
            sample_rate_hz: None,
            channels: None,
            is_lossless: false,
            audio_payload_sha256: None,
            file_size_bytes: 0,
            error_message: Some("file is empty".into()),
        });
    }

    // Stream into memory with a hard cap to avoid OOM on huge files during
    // header/frame inspection; hashing uses a second streaming pass for MP3.
    let mut header_buf = vec![0u8; file_size.min(2 * 1024 * 1024) as usize];
    file.seek(SeekFrom::Start(0)).ok();
    let n = file
        .read(&mut header_buf)
        .map_err(|e| format!("read failed: {e}"))?;
    header_buf.truncate(n);

    let ext = path_obj
        .extension()
        .and_then(|e| e.to_str())
        .unwrap_or("")
        .to_ascii_lowercase();

    if ext == "wav" || is_riff_wave(&header_buf) {
        return inspect_wav(path, file_size, &header_buf, path_obj, flag);
    }
    if ext == "mp3" || is_id3_or_mpeg(&header_buf) {
        return inspect_mp3(path, file_size, path_obj, &header_buf, flag);
    }
    if ext == "flac" || header_buf.starts_with(b"fLaC") {
        return inspect_flac(path, file_size, &header_buf, flag);
    }

    // Unknown containers cannot be safely stripped of metadata.
    Ok(AudioInspectionResult {
        path: path.to_string(),
        is_readable: true,
        is_corrupted: false,
        corruption_reasons: String::new(),
        format: if ext.is_empty() {
            "unknown".into()
        } else {
            ext
        },
        duration_ms: None,
        bitrate_kbps: None,
        sample_rate_hz: None,
        channels: None,
        is_lossless: false,
        audio_payload_sha256: None,
        file_size_bytes: file_size,
        error_message: Some("unknown_format: audio payload boundaries unavailable".into()),
    })
}

fn inspect_wav(
    path: &str,
    file_size: u64,
    bytes: &[u8],
    path_obj: &Path,
    flag: Option<&AtomicBool>,
) -> Result<AudioInspectionResult, String> {
    let mut reasons: Vec<&str> = Vec::new();
    if bytes.len() < 44 || !is_riff_wave(bytes) {
        reasons.push("broken_wav_header");
        return Ok(corrupted(
            path,
            file_size,
            "wav",
            true,
            reasons,
            None,
            Some("invalid WAV/RIFF header".into()),
        ));
    }

    let channels = u16::from_le_bytes([bytes[22], bytes[23]]) as i32;
    let sample_rate = u32::from_le_bytes([bytes[24], bytes[25], bytes[26], bytes[27]]) as i32;
    let bits_per_sample = u16::from_le_bytes([bytes[34], bytes[35]]) as i32;
    if channels <= 0 || sample_rate <= 0 || bits_per_sample <= 0 {
        reasons.push("invalid_wav_format_fields");
    }

    let data_offset = find_wav_data_chunk(bytes).unwrap_or(44);
    if data_offset >= bytes.len() && (data_offset as u64) >= file_size {
        reasons.push("missing_wav_data_chunk");
    }

    let data_size = if let Some(off) = find_wav_data_chunk(bytes) {
        // size is 4 bytes before data payload in chunk header
        if off >= 8 {
            let size_pos = off - 4;
            if size_pos + 4 <= bytes.len() {
                u32::from_le_bytes([
                    bytes[size_pos],
                    bytes[size_pos + 1],
                    bytes[size_pos + 2],
                    bytes[size_pos + 3],
                ]) as u64
            } else {
                file_size.saturating_sub(off as u64)
            }
        } else {
            file_size.saturating_sub(off as u64)
        }
    } else {
        reasons.push("missing_wav_data_chunk");
        0
    };

    if data_size == 0 {
        reasons.push("truncated_wav_audio");
    }
    if (data_offset as u64) + data_size > file_size {
        reasons.push("truncated_wav_audio");
    }

    let hash = if reasons.is_empty() {
        Some(hash_file_range(
            path_obj,
            data_offset as u64,
            data_size,
            flag,
        )?)
    } else {
        None
    };
    let bytes_per_sec = (sample_rate.max(1) as i64)
        * (channels.max(1) as i64)
        * ((bits_per_sample.max(1) / 8) as i64);
    let duration_ms = if bytes_per_sec > 0 {
        Some(
            (((u128::from(data_size) * 1000) / bytes_per_sec as u128).min(i64::MAX as u128)) as i64,
        )
    } else {
        None
    };
    let bitrate = if duration_ms.unwrap_or(0) > 0 {
        Some(
            (((u128::from(data_size) * 8)
                / u128::from((duration_ms.unwrap() as u64 / 1000).max(1)))
                / 1000)
                .min(i32::MAX as u128) as i32,
        )
    } else {
        None
    };

    let is_corrupted = !reasons.is_empty();
    Ok(AudioInspectionResult {
        path: path.to_string(),
        is_readable: true,
        is_corrupted,
        corruption_reasons: reasons.join(";"),
        format: "wav".into(),
        duration_ms,
        bitrate_kbps: bitrate,
        sample_rate_hz: Some(sample_rate),
        channels: Some(channels),
        is_lossless: true,
        audio_payload_sha256: hash,
        file_size_bytes: file_size,
        error_message: None,
    })
}

fn inspect_mp3(
    path: &str,
    file_size: u64,
    path_obj: &Path,
    header: &[u8],
    flag: Option<&AtomicBool>,
) -> Result<AudioInspectionResult, String> {
    let mut reasons: Vec<String> = Vec::new();
    let id3_skip = id3v2_size(header);
    let id3v1_tail: u64 = if file_size >= 128 {
        // Peek last 128 bytes for "TAG"
        let mut f = File::open(path_obj).map_err(|e| e.to_string())?;
        f.seek(SeekFrom::End(-128)).ok();
        let mut tag = [0u8; 3];
        if f.read_exact(&mut tag).is_ok() && &tag == b"TAG" {
            128
        } else {
            0
        }
    } else {
        0
    };

    let audio_start = id3_skip as u64;
    let audio_end = file_size.saturating_sub(id3v1_tail);
    if audio_start >= audio_end {
        reasons.push("no_audio_payload_after_tags".into());
        return Ok(corrupted(
            path,
            file_size,
            "mp3",
            false,
            reasons.iter().map(|s| s.as_str()).collect(),
            None,
            Some("MP3 has no audio frames between tags".into()),
        ));
    }

    // Validate first MPEG frame sync after ID3.
    let mut f = File::open(path_obj).map_err(|e| e.to_string())?;
    f.seek(SeekFrom::Start(audio_start))
        .map_err(|e| e.to_string())?;
    let mut probe = [0u8; 4];
    let probe_ok = f.read_exact(&mut probe).is_ok();
    if !probe_ok || !is_mpeg_frame_sync(&probe) {
        // Some files have padding; scan a small window.
        f.seek(SeekFrom::Start(audio_start)).ok();
        let window = ((audio_end - audio_start).min(64 * 1024)) as usize;
        let mut buf = vec![0u8; window];
        let n = f.read(&mut buf).unwrap_or(0);
        if find_mpeg_sync(&buf[..n]).is_none() {
            reasons.push("broken_mpeg_frame_sync".into());
        }
    }

    let payload_len = audio_end - audio_start;
    if payload_len < 64 {
        reasons.push("truncated_mpeg_stream".into());
    }

    let hash = hash_file_range(path_obj, audio_start, payload_len, flag)?;

    // A frame bitrate is not a reliable duration estimate for VBR audio.
    let bitrate_kbps = estimate_mp3_bitrate(&probe);
    let duration_ms = None;

    let is_corrupted = !reasons.is_empty();
    Ok(AudioInspectionResult {
        path: path.to_string(),
        is_readable: true,
        is_corrupted,
        corruption_reasons: reasons.join(";"),
        format: "mp3".into(),
        duration_ms,
        bitrate_kbps,
        sample_rate_hz: None,
        channels: None,
        is_lossless: false,
        audio_payload_sha256: Some(hash),
        file_size_bytes: file_size,
        error_message: None,
    })
}

fn inspect_flac(
    path: &str,
    file_size: u64,
    bytes: &[u8],
    flag: Option<&AtomicBool>,
) -> Result<AudioInspectionResult, String> {
    let mut reasons: Vec<&str> = Vec::new();
    if !bytes.starts_with(b"fLaC") {
        reasons.push("broken_flac_header");
        return Ok(corrupted(
            path,
            file_size,
            "flac",
            true,
            reasons,
            None,
            Some("missing fLaC marker".into()),
        ));
    }

    // FLAC: skip metadata blocks; hash from first audio frame onward.
    let Some(audio_start) = find_flac_audio_start(Path::new(path), file_size, flag)? else {
        return Ok(corrupted(
            path,
            file_size,
            "flac",
            true,
            vec!["truncated_flac_stream", "invalid_flac_metadata"],
            None,
            Some("incomplete FLAC metadata".into()),
        ));
    };
    if (audio_start) >= file_size {
        reasons.push("truncated_flac_stream");
    }
    let payload_len = file_size.saturating_sub(audio_start);
    if payload_len < 16 {
        reasons.push("truncated_flac_stream");
    }

    let hash = hash_file_range(Path::new(path), audio_start, payload_len, flag)?;
    let is_corrupted = !reasons.is_empty();
    Ok(AudioInspectionResult {
        path: path.to_string(),
        is_readable: true,
        is_corrupted,
        corruption_reasons: reasons.join(";"),
        format: "flac".into(),
        duration_ms: None,
        bitrate_kbps: None,
        sample_rate_hz: None,
        channels: None,
        is_lossless: true,
        audio_payload_sha256: Some(hash),
        file_size_bytes: file_size,
        error_message: None,
    })
}

fn corrupted(
    path: &str,
    file_size: u64,
    format: &str,
    lossless: bool,
    reasons: Vec<&str>,
    hash: Option<String>,
    error: Option<String>,
) -> AudioInspectionResult {
    AudioInspectionResult {
        path: path.to_string(),
        is_readable: true,
        is_corrupted: true,
        corruption_reasons: reasons.join(";"),
        format: format.into(),
        duration_ms: None,
        bitrate_kbps: None,
        sample_rate_hz: None,
        channels: None,
        is_lossless: lossless,
        audio_payload_sha256: hash,
        file_size_bytes: file_size,
        error_message: error,
    }
}

fn is_riff_wave(bytes: &[u8]) -> bool {
    bytes.len() >= 12 && &bytes[0..4] == b"RIFF" && &bytes[8..12] == b"WAVE"
}

fn is_id3_or_mpeg(bytes: &[u8]) -> bool {
    (bytes.len() >= 3 && &bytes[0..3] == b"ID3") || (bytes.len() >= 2 && is_mpeg_frame_sync(bytes))
}

fn is_mpeg_frame_sync(bytes: &[u8]) -> bool {
    bytes.len() >= 2 && bytes[0] == 0xFF && (bytes[1] & 0xE0) == 0xE0
}

fn find_mpeg_sync(bytes: &[u8]) -> Option<usize> {
    if bytes.len() < 2 {
        return None;
    }
    for i in 0..bytes.len() - 1 {
        if bytes[i] == 0xFF && (bytes[i + 1] & 0xE0) == 0xE0 {
            return Some(i);
        }
    }
    None
}

/// ID3v2 header size (10 + synchsafe size), or 0 if absent.
fn id3v2_size(bytes: &[u8]) -> usize {
    if bytes.len() < 10 || &bytes[0..3] != b"ID3" {
        return 0;
    }
    let size = ((bytes[6] as usize) & 0x7F) << 21
        | ((bytes[7] as usize) & 0x7F) << 14
        | ((bytes[8] as usize) & 0x7F) << 7
        | ((bytes[9] as usize) & 0x7F);
    10 + size
}

fn find_wav_data_chunk(bytes: &[u8]) -> Option<usize> {
    let mut offset = 12usize;
    while offset + 8 <= bytes.len() {
        let id = &bytes[offset..offset + 4];
        let size = u32::from_le_bytes([
            bytes[offset + 4],
            bytes[offset + 5],
            bytes[offset + 6],
            bytes[offset + 7],
        ]) as usize;
        if id == b"data" {
            return Some(offset + 8);
        }
        offset = offset
            .checked_add(8)?
            .checked_add(size)?
            .checked_add(size % 2)?;
        if offset > bytes.len() {
            break;
        }
    }
    None
}

// Read only block headers. Metadata bodies can contain large artwork.
fn find_flac_audio_start(
    path: &Path,
    file_size: u64,
    flag: Option<&AtomicBool>,
) -> Result<Option<u64>, String> {
    let mut file = File::open(path).map_err(|e| e.to_string())?;
    let mut marker = [0; 4];
    if file.read_exact(&mut marker).is_err() || &marker != b"fLaC" {
        return Ok(None);
    }
    let mut offset = 4u64;
    loop {
        super::audio_cancel::check(flag)?;
        if file_size.saturating_sub(offset) < 4 {
            return Ok(None);
        }
        let mut header = [0; 4];
        file.read_exact(&mut header).map_err(|e| e.to_string())?;
        let length = u64::from(header[1]) << 16 | u64::from(header[2]) << 8 | u64::from(header[3]);
        offset += 4;
        if length > file_size - offset {
            return Ok(None);
        }
        offset += length;
        if header[0] & 0x80 != 0 {
            return Ok(Some(offset));
        }
        file.seek(SeekFrom::Start(offset))
            .map_err(|e| e.to_string())?;
    }
}

fn estimate_mp3_bitrate(header: &[u8]) -> Option<i32> {
    // MPEG1 Layer III bitrate table (kbps), index from bits.
    if header.len() < 3 || !is_mpeg_frame_sync(header) {
        return None;
    }
    let bitrate_index = (header[2] >> 4) & 0x0F;
    const TABLE: [i32; 16] = [
        0, 32, 40, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320, 0,
    ];
    let br = TABLE.get(bitrate_index as usize).copied().unwrap_or(0);
    if br == 0 {
        None
    } else {
        Some(br)
    }
}

fn hash_file_range(
    path: &Path,
    start: u64,
    length: u64,
    flag: Option<&AtomicBool>,
) -> Result<String, String> {
    let mut file = File::open(path).map_err(|e| e.to_string())?;
    file.seek(SeekFrom::Start(start))
        .map_err(|e| e.to_string())?;
    let mut hasher = Sha256::new();
    let mut remaining = length;
    let mut buf = [0u8; 64 * 1024];
    while remaining > 0 {
        super::audio_cancel::check(flag)?;
        let to_read = remaining.min(buf.len() as u64) as usize;
        let n = file.read(&mut buf[..to_read]).map_err(|e| e.to_string())?;
        if n == 0 {
            return Err("audio payload truncated during hashing".into());
        }
        hasher.update(&buf[..n]);
        remaining = remaining.saturating_sub(n as u64);
    }
    Ok(hex::encode(hasher.finalize()))
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::env::temp_dir;
    use std::fs::{remove_file, File};
    use std::io::Write;

    fn create_temp_file(name: &str, content: &[u8]) -> std::path::PathBuf {
        let mut path = temp_dir();
        path.push(name);
        let mut file = File::create(&path).unwrap();
        file.write_all(content).unwrap();
        path
    }

    #[test]
    fn test_inspect_wav_valid() {
        let mut data = b"RIFF____WAVEfmt \x10\x00\x00\x00\x01\x00\x01\x00\x44\xAC\x00\x00\x88\x58\x01\x00\x02\x00\x10\x00data____".to_vec();
        let data_size = 4096u32;
        let riff_size = 36 + data_size;
        data[4..8].copy_from_slice(&riff_size.to_le_bytes());
        data[40..44].copy_from_slice(&data_size.to_le_bytes());
        data.extend(vec![0u8; data_size as usize]);

        let path = create_temp_file("inspect_valid.wav", &data);
        let res = inspect_audio_file(path.to_str().unwrap().to_string());

        assert_eq!(res.is_corrupted, false);
        assert_eq!(res.format, "wav");
        assert_eq!(res.is_lossless, true);
        assert!(res.audio_payload_sha256.is_some());

        remove_file(path).unwrap();
    }

    #[test]
    fn test_inspect_wav_truncated() {
        let data = b"RIFF\x10\x00\x00\x00WAVE".to_vec();
        let path = create_temp_file("inspect_truncated.wav", &data);
        let res = inspect_audio_file(path.to_str().unwrap().to_string());

        assert_eq!(res.is_corrupted, true);
        assert_eq!(res.format, "wav");

        remove_file(path).unwrap();
    }

    #[test]
    fn test_inspect_empty() {
        let path = create_temp_file("inspect_empty.wav", &[]);
        let res = inspect_audio_file(path.to_str().unwrap().to_string());

        assert_eq!(res.is_corrupted, true);
        assert_eq!(res.corruption_reasons, "empty_file");

        remove_file(path).unwrap();
    }

    #[test]
    fn test_inspect_random_bytes() {
        let path = create_temp_file("inspect_random.bin", b"xyz123random");
        let res = inspect_audio_file(path.to_str().unwrap().to_string());

        assert_eq!(res.is_corrupted, false); // treated as unknown
        assert_eq!(res.format, "bin");
        assert!(res.error_message.unwrap().contains("unknown_format"));

        remove_file(path).unwrap();
    }

    #[test]
    fn test_corrupted_truncated_mp3() {
        let data = vec![0xFF, 0xFB, 0x90, 0x44, 0x00, 0x00, 0x00];
        let path = create_temp_file("corrupted_trunc.mp3", &data);
        let res = inspect_audio_file(path.to_str().unwrap().to_string());

        assert_eq!(res.is_corrupted, true);
        assert_eq!(res.format, "mp3");
        assert!(res.corruption_reasons.contains("truncated"));

        remove_file(path).unwrap();
    }

    #[test]
    fn test_corrupted_huge_id3_size() {
        let data = vec![
            0x49, 0x44, 0x33, 0x04, 0x00, 0x00, 0x7F, 0x7F, 0x7F, 0x7F, 0xFF, 0xFB, 0x90, 0x44,
        ];
        let path = create_temp_file("corrupted_huge_id3.mp3", &data);
        let res = inspect_audio_file(path.to_str().unwrap().to_string());

        assert_eq!(res.is_corrupted, true);
        assert_eq!(res.format, "mp3");
        assert!(res
            .corruption_reasons
            .contains("no_audio_payload_after_tags"));

        remove_file(path).unwrap();
    }

    #[test]
    fn test_corrupted_bad_id3_frame_len() {
        let data = vec![
            0x49, 0x44, 0x33, 0x03, 0x00, 0x00, 0x00, 0x00, 0x00, 0x20, 0x54, 0x49, 0x54, 0x32,
            0xFF, 0xFF, 0xFF, 0xFF,
        ];
        let path = create_temp_file("corrupted_bad_frame.mp3", &data);
        let res = inspect_audio_file(path.to_str().unwrap().to_string());

        assert_eq!(res.is_corrupted, true);
        assert_eq!(res.format, "mp3");
        assert!(res
            .corruption_reasons
            .contains("no_audio_payload_after_tags"));

        remove_file(path).unwrap();
    }

    #[test]
    fn test_corrupted_empty_file() {
        let path = create_temp_file("corrupted_empty.mp3", &[]);
        let res = inspect_audio_file(path.to_str().unwrap().to_string());

        assert_eq!(res.is_corrupted, true);
        assert_eq!(res.corruption_reasons, "empty_file");

        remove_file(path).unwrap();
    }

    #[test]
    fn test_corrupted_all_ff() {
        let data = vec![0xFF; 1024];
        let path = create_temp_file("corrupted_all_ff.mp3", &data);
        let res = inspect_audio_file(path.to_str().unwrap().to_string());

        assert_eq!(res.format, "mp3");

        remove_file(path).unwrap();
    }

    #[test]
    fn test_corrupted_truncated_flac() {
        let data = vec![0x66, 0x4C, 0x61, 0x43, 0x00, 0x00, 0x00, 0x22];
        let path = create_temp_file("corrupted_trunc.flac", &data);
        let res = inspect_audio_file(path.to_str().unwrap().to_string());

        assert_eq!(res.is_corrupted, true);
        assert_eq!(res.format, "flac");
        assert!(res.corruption_reasons.contains("truncated_flac_stream"));

        remove_file(path).unwrap();
    }

    #[test]
    fn test_corrupted_truncated_m4a() {
        let data = vec![
            0x00, 0x00, 0x00, 0x20, 0x66, 0x74, 0x79, 0x70, 0x4D, 0x34, 0x41, 0x20,
        ];
        let path = create_temp_file("corrupted_trunc.m4a", &data);
        let res = inspect_audio_file(path.to_str().unwrap().to_string());

        assert_eq!(res.format, "m4a");

        remove_file(path).unwrap();
    }

    #[test]
    fn test_corrupted_huge_wav_chunk() {
        let data = vec![
            0x52, 0x49, 0x46, 0x46, 0x24, 0x00, 0x00, 0x00, 0x57, 0x41, 0x56, 0x45, 0x66, 0x6D,
            0x74, 0x20, 0x10, 0x00, 0x00, 0x00, 0x01, 0x00, 0x01, 0x00, 0x44, 0xAC, 0x00, 0x00,
            0x88, 0x58, 0x01, 0x00, 0x02, 0x00, 0x10, 0x00, 0x64, 0x61, 0x74, 0x61, 0xFF, 0xFF,
            0xFF, 0x7F, 0x00, 0x00,
        ];
        let path = create_temp_file("corrupted_huge_chunk.wav", &data);
        let res = inspect_audio_file(path.to_str().unwrap().to_string());

        assert_eq!(res.is_corrupted, true);
        assert_eq!(res.format, "wav");
        assert!(res.corruption_reasons.contains("truncated_wav_audio"));

        remove_file(path).unwrap();
    }
}

#[cfg(test)]
mod metadata_bounds_tests {
    use super::*;

    #[test]
    fn large_metadata_is_streamed_and_truncation_rejected() {
        let path =
            std::env::temp_dir().join(format!("ahangban-large-meta-{}.flac", std::process::id()));
        let original = include_bytes!(concat!(
            env!("CARGO_MANIFEST_DIR"),
            "/tests/fixtures/generated.flac"
        ));
        let mut offset = 4;
        let last = loop {
            let header = &original[offset..offset + 4];
            let current = offset;
            offset +=
                4 + ((header[1] as usize) << 16 | (header[2] as usize) << 8 | header[3] as usize);
            if header[0] & 0x80 != 0 {
                break current;
            }
        };
        let mut bytes = original[..offset].to_vec();
        bytes[last] &= 0x7f;
        let size = 3 * 1024 * 1024usize;
        bytes.extend_from_slice(&[0x81, (size >> 16) as u8, (size >> 8) as u8, size as u8]);
        bytes.resize(bytes.len() + size, 0);
        let start = bytes.len() as u64;
        bytes.extend_from_slice(&original[offset..]);
        std::fs::write(&path, &bytes).unwrap();
        assert_eq!(
            find_flac_audio_start(&path, bytes.len() as u64, None).unwrap(),
            Some(start)
        );
        let result = inspect_flac(
            path.to_str().unwrap(),
            bytes.len() as u64,
            &bytes[..12],
            None,
        )
        .unwrap();
        assert!(!result.is_corrupted);
        assert!(result.audio_payload_sha256.is_some());
        std::fs::write(&path, &bytes[..100]).unwrap();
        assert_eq!(find_flac_audio_start(&path, 100, None).unwrap(), None);
        std::fs::remove_file(path).unwrap();
    }
}
