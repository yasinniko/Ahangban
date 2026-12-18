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

pub(super) fn check(flag: Option<&AtomicBool>) -> Result<(), String> {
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
