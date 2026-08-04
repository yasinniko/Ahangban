/// Day-1 audio parsing probe for Phase 1 foundation.
///
/// Real metadata parsing will be implemented in later phases.
#[flutter_rust_bridge::frb(sync)]
pub fn parse_audio_probe(path: String) -> String {
    format!("parsed:{path}")
}

#[flutter_rust_bridge::frb(init)]
pub fn init_app() {
    flutter_rust_bridge::setup_default_user_utils();
}
