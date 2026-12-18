use std::collections::HashMap;
use std::sync::atomic::{AtomicBool, AtomicU64, Ordering};
use std::sync::{Arc, Mutex, OnceLock};

static NEXT: AtomicU64 = AtomicU64::new(1);
static TOKENS: OnceLock<Mutex<HashMap<u64, Arc<AtomicBool>>>> = OnceLock::new();
fn tokens() -> &'static Mutex<HashMap<u64, Arc<AtomicBool>>> {
    TOKENS.get_or_init(Default::default)
}

#[flutter_rust_bridge::frb(sync)]
pub fn register_audio_operation() -> u64 {
    let id = NEXT.fetch_add(1, Ordering::Relaxed);
    tokens()
        .lock()
        .unwrap()
        .insert(id, Arc::new(AtomicBool::new(false)));
    id
}

#[flutter_rust_bridge::frb(sync)]
pub fn cancel_audio_operation(id: u64) {
    if let Some(flag) = tokens().lock().unwrap().get(&id) {
        flag.store(true, Ordering::Release);
    }
}

#[flutter_rust_bridge::frb(sync)]
pub fn release_audio_operation(id: u64) {
    tokens().lock().unwrap().remove(&id);
}

pub(super) fn token(id: u64) -> Result<Arc<AtomicBool>, String> {
    tokens()
        .lock()
        .unwrap()
        .get(&id)
        .cloned()
        .ok_or_else(|| "unknown audio operation".into())
}

#[cfg(test)]
thread_local! {
    static CHECKPOINT: std::cell::RefCell<Option<Box<dyn FnMut()>>> = const { std::cell::RefCell::new(None) };
}

#[cfg(test)]
pub(super) fn set_checkpoint(callback: Box<dyn FnMut()>) {
    CHECKPOINT.with(|slot| *slot.borrow_mut() = Some(callback));
}

pub(super) fn check(flag: Option<&AtomicBool>) -> Result<(), String> {
    #[cfg(test)]
    if flag.is_some() {
        CHECKPOINT.with(|slot| {
            if let Some(callback) = slot.borrow_mut().as_mut() {
                callback();
            }
        });
    }
    if flag.is_some_and(|f| f.load(Ordering::Acquire)) {
        Err("audio operation cancelled".into())
    } else {
        Ok(())
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn cancellation_is_scoped_and_release_rejects_reuse() {
        let first = register_audio_operation();
        let second = register_audio_operation();
        let first_flag = token(first).unwrap();
        let second_flag = token(second).unwrap();
        cancel_audio_operation(first);
        assert!(check(Some(&first_flag)).is_err());
        assert!(check(Some(&second_flag)).is_ok());
        release_audio_operation(first);
        assert!(token(first).is_err());
        release_audio_operation(second);
    }
}

#[cfg(test)]
mod latency_measurement {
    use super::*;
    use std::io::Write;
    use std::sync::mpsc;
    use std::time::{Duration, Instant};

    #[test]
    #[ignore = "opt-in native cancellation latency measurement"]
    fn active_wav_inspection_latency() {
        let path = std::env::temp_dir().join(format!(
            "ahangban-cancel-measure-{}.wav",
            std::process::id()
        ));
        let size = 64u32 * 1024 * 1024;
        {
            let mut file = std::fs::OpenOptions::new()
                .write(true)
                .create_new(true)
                .open(&path)
                .unwrap();
            file.write_all(b"RIFF").unwrap();
            file.write_all(&(36 + size).to_le_bytes()).unwrap();
            file.write_all(b"WAVEfmt \x10\0\0\0\x01\0\x01\0").unwrap();
            file.write_all(&44100u32.to_le_bytes()).unwrap();
            file.write_all(&88200u32.to_le_bytes()).unwrap();
            file.write_all(b"\x02\0\x10\0data").unwrap();
            file.write_all(&size.to_le_bytes()).unwrap();
            file.set_len(44 + u64::from(size)).unwrap();
        }
        let mut samples = Vec::new();
        for _ in 0..20 {
            let id = register_audio_operation();
            let (ready_tx, ready_rx) = mpsc::channel();
            let (resume_tx, resume_rx) = mpsc::channel();
            let filename = path.to_string_lossy().into_owned();
            let worker = std::thread::spawn(move || {
                let mut count = 0;
                set_checkpoint(Box::new(move || {
                    count += 1;
                    if count == 32 {
                        ready_tx.send(()).unwrap();
                        resume_rx.recv().unwrap();
                    }
                }));
                super::super::audio_inspector::inspect_audio_operation(filename, id)
            });
            ready_rx.recv_timeout(Duration::from_secs(30)).unwrap();
            let start = Instant::now();
            cancel_audio_operation(id);
            resume_tx.send(()).unwrap();
            let result = worker.join().unwrap();
            let elapsed = start.elapsed();
            assert!(matches!(result, Err(ref e) if e == "audio operation cancelled"));
            release_audio_operation(id);
            samples.push(elapsed.as_secs_f64() * 1000.0);
        }
        std::fs::remove_file(path).unwrap();
        samples.sort_by(f64::total_cmp);
        println!(
            "cancel-to-join ms (n=20): min={:.3} median={:.3} p95={:.3} max={:.3}",
            samples[0],
            (samples[9] + samples[10]) / 2.0,
            samples[18],
            samples[19]
        );
    }
}
