//! Packet-based decoding shared by local audio analysis.
use std::fs::File;
use std::io::{ErrorKind, Read, Seek, SeekFrom};
use std::path::Path;
use symphonia::core::audio::SampleBuffer;
use symphonia::core::codecs::DecoderOptions;
use symphonia::core::errors::Error;
use symphonia::core::formats::FormatOptions;
use symphonia::core::io::MediaSourceStream;
use symphonia::core::meta::MetadataOptions;
use symphonia::core::probe::Hint;

/// Decode one audio track in bounded packets. The callback receives interleaved
/// signed 16-bit samples, their sample rate and channel count.
pub(in crate::api) fn decode_file(
    path: &Path,
    consume: impl FnMut(&[i16], u32, usize) -> Result<(), String>,
) -> Result<DecodedInfo, String> {
    decode_file_checked(path, None, consume)
}

pub(in crate::api) fn decode_file_checked(
    path: &Path,
    flag: Option<&std::sync::atomic::AtomicBool>,
    mut consume: impl FnMut(&[i16], u32, usize) -> Result<(), String>,
) -> Result<DecodedInfo, String> {
    super::super::audio_cancel::check(flag)?;
    let mut file = File::open(path).map_err(|e| format!("open failed: {e}"))?;
    let mut header = [0u8; 12];
    let wav =
        file.read_exact(&mut header).is_ok() && &header[..4] == b"RIFF" && &header[8..] == b"WAVE";
    file.seek(SeekFrom::Start(0))
        .map_err(|e| format!("rewind failed: {e}"))?;
    let stream = MediaSourceStream::new(Box::new(file), Default::default());
    // Probe the bytes rather than trusting a possibly misleading extension.
    let options = FormatOptions {
        enable_gapless: true,
        ..Default::default()
    };
    let probed = symphonia::default::get_probe()
        .format(&Hint::new(), stream, &options, &MetadataOptions::default())
        .map_err(|e| format!("format unavailable: {e}"))?;
    let mut format = probed.format;
    let track = format.default_track().ok_or("no default audio track")?;
    let track_id = track.id;
    // FLAC STREAMINFO and WAV data chunks declare sample counts. Other
    // demuxers may provide estimates, so their counts cannot prove truncation.
    let declared_frames =
        if wav || track.codec_params.codec == symphonia::core::codecs::CODEC_TYPE_FLAC {
            track.codec_params.n_frames.filter(|n| *n > 0)
        } else {
            None
        };
    let mut decoder = symphonia::default::get_codecs()
        .make(&track.codec_params, &DecoderOptions::default())
        .map_err(|e| format!("decoder unavailable: {e}"))?;
    let mut info: Option<DecodedInfo> = None;
    let mut samples: Option<SampleBuffer<i16>> = None;
    let mut sample_capacity = 0;
    loop {
        super::super::audio_cancel::check(flag)?;
        let packet = match format.next_packet() {
            Ok(packet) => packet,
            Err(Error::IoError(e)) if e.kind() == ErrorKind::UnexpectedEof => break,
            Err(e) => return Err(format!("packet read failed: {e}")),
        };
        if packet.track_id() != track_id {
            continue;
        }
        let audio = decoder
            .decode(&packet)
            .map_err(|e| format!("audio decode failed: {e}"))?;
        let spec = *audio.spec();
        let channels = spec.channels.count();
        if !(1001..=384_000).contains(&spec.rate) || !(1..=32).contains(&channels) {
            return Err("unsupported audio rate or channel count".into());
        }
        let current = info.get_or_insert(DecodedInfo {
            sample_rate: spec.rate,
            channels,
            frames: 0,
        });
        if current.sample_rate != spec.rate || current.channels != channels {
            return Err("audio stream changes sample rate or channels".into());
        }
        // This bounds our conversion buffer. The demuxer and decoder may
        // allocate internally before returning a packet.
        if audio.capacity() > 262_144 {
            return Err("audio packet too large".into());
        }
        if samples.is_none() || audio.capacity() > sample_capacity {
            sample_capacity = audio.capacity();
            samples = Some(SampleBuffer::<i16>::new(sample_capacity as u64, spec));
        }
        let buf = samples.as_mut().expect("sample buffer initialized");
        buf.copy_interleaved_ref(audio);
        let frames = buf.samples().len() / channels;
        current.frames = current
            .frames
            .checked_add(frames as u64)
            .ok_or("audio duration overflow")?;
        if frames > 0 {
            consume(buf.samples(), spec.rate, channels)?;
        }
    }
    let info = info.ok_or("no decoded audio frames")?;
    if info.frames == 0 {
        return Err("no decoded audio frames".into());
    }
    if declared_frames.is_some_and(|expected| info.frames < expected) {
        return Err("audio decode failed: stream ended before declared sample count".into());
    }
    Ok(info)
}

#[derive(Debug)]
pub(in crate::api) struct DecodedInfo {
    pub sample_rate: u32,
    pub channels: usize,
    pub frames: u64,
}

#[cfg(test)]
mod cancellation_tests {
    use super::*;
    use std::sync::atomic::{AtomicBool, Ordering};

    #[test]
    fn cancellation_during_decode_stops_next_packet() {
        let path = Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/fixtures/generated.flac");
        let flag = AtomicBool::new(false);
        let mut packets = 0;
        let result = decode_file_checked(&path, Some(&flag), |_, _, _| {
            packets += 1;
            flag.store(true, Ordering::Release);
            Ok(())
        });
        assert!(packets > 0);
        assert!(matches!(result, Err(ref message) if message == "audio operation cancelled"));
    }
}
