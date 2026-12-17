use id3::TagLike;
use serde::{Deserialize, Serialize};
use std::fs;
use std::io::{Read, Write};
use std::path::{Path, PathBuf};

#[derive(Debug, Clone, Default, Serialize, Deserialize)]
pub struct AudioTags {
    pub title: Option<String>,
    pub artist: Option<String>,
    pub album: Option<String>,
    pub year: Option<i32>,
    pub track: Option<u32>,
    pub genre: Option<String>,
}

/// Read tags from an audio file (ID3 for MP3; sidecar JSON otherwise).
#[flutter_rust_bridge::frb(sync)]
pub fn read_audio_tags(path: String) -> AudioTags {
    match read_tags_inner(&path) {
        Ok(tags) => tags,
        Err(message) => panic!("{message}"),
    }
}

/// Atomically write tags: mutate a temp copy, then replace the original.
///
/// Returns the path of the file that now holds the tags (same as [path]).
#[flutter_rust_bridge::frb(sync)]
pub fn write_audio_tags_atomic(path: String, tags: AudioTags) -> String {
    match write_tags_atomic_inner(&path, &tags) {
        Ok(()) => path,
        Err(message) => panic!("{message}"),
    }
}

/// Atomically move/rename a file, creating parent directories as needed.
#[flutter_rust_bridge::frb(sync)]
pub fn move_file_atomic(source_path: String, destination_path: String) -> String {
    match move_file_atomic_inner(&source_path, &destination_path) {
        Ok(()) => destination_path,
        Err(message) => panic!("{message}"),
    }
}

fn read_tags_inner(path: &str) -> Result<AudioTags, String> {
    let path_obj = Path::new(path);
    if !path_obj.exists() {
        return Err(format!("file not found: {path}"));
    }

    if is_mp3(path_obj) {
        return read_id3(path_obj);
    }

    let sidecar = sidecar_path(path_obj);
    if sidecar.exists() {
        let data = fs::read_to_string(&sidecar).map_err(|e| e.to_string())?;
        let tags: AudioTags = serde_json::from_str(&data).map_err(|e| e.to_string())?;
        return Ok(tags);
    }

    Ok(AudioTags {
        title: path_obj
            .file_stem()
            .and_then(|s| s.to_str())
            .map(|s| s.to_string()),
        ..AudioTags::default()
    })
}

fn write_tags_atomic_inner(path: &str, tags: &AudioTags) -> Result<(), String> {
    let dest = Path::new(path);
    if !dest.exists() {
        return Err(format!("file not found: {path}"));
    }

    let parent = dest
        .parent()
        .ok_or_else(|| "missing parent directory".to_string())?;
    let file_name = dest
        .file_name()
        .and_then(|s| s.to_str())
        .ok_or_else(|| "invalid file name".to_string())?;

    let tmp = parent.join(format!("{file_name}.musesync.tmp"));
    let bak = parent.join(format!("{file_name}.musesync.bak"));

    // 1) Copy original → temp
    fs::copy(dest, &tmp).map_err(|e| format!("temp copy failed: {e}"))?;

    // 2) Write tags onto temp (or sidecar for non-mp3)
    if is_mp3(dest) {
        // The temporary file ends in .tmp, not .mp3. Detect the original format.
        if let Err(error) = write_id3(&tmp, tags) {
            let _ = fs::remove_file(&tmp);
            return Err(error);
        }
    } else {
        let sidecar_tmp = PathBuf::from(format!(
            "{}.musesync.tags.json.tmp",
            dest.to_string_lossy()
        ));
        let sidecar_final = sidecar_path(dest);
        let json = serde_json::to_string_pretty(tags).map_err(|e| e.to_string())?;
        atomic_write_bytes(&sidecar_tmp, &sidecar_final, json.as_bytes())?;
        // Non-mp3: audio bytes unchanged; remove audio temp copy.
        let _ = fs::remove_file(&tmp);
        return Ok(());
    }

    // 3) Replace original with temp using backup swap (Windows-safe).
    replace_with_backup(&tmp, dest, &bak)?;
    Ok(())
}

fn move_file_atomic_inner(source: &str, destination: &str) -> Result<(), String> {
    let src = Path::new(source);
    let dest = Path::new(destination);
    if !src.exists() {
        return Err(format!("source not found: {source}"));
    }
    if let Some(parent) = dest.parent() {
        fs::create_dir_all(parent).map_err(|e| format!("mkdir failed: {e}"))?;
    }

    // Same-volume rename when possible; otherwise copy+delete.
    match fs::rename(src, dest) {
        Ok(()) => Ok(()),
        Err(_) => {
            fs::copy(src, dest).map_err(|e| format!("copy failed: {e}"))?;
            fs::remove_file(src).map_err(|e| format!("remove source failed: {e}"))?;
            // Move sidecar if present.
            let src_side = sidecar_path(src);
            if src_side.exists() {
                let dest_side = sidecar_path(dest);
                let _ = fs::rename(&src_side, &dest_side)
                    .or_else(|_| fs::copy(&src_side, &dest_side).and_then(|_| fs::remove_file(&src_side)));
            }
            Ok(())
        }
    }
}

fn replace_with_backup(tmp: &Path, dest: &Path, bak: &Path) -> Result<(), String> {
    if bak.exists() {
        fs::remove_file(bak).map_err(|e| format!("cleanup bak failed: {e}"))?;
    }
    fs::rename(dest, bak).map_err(|e| format!("backup rename failed: {e}"))?;
    match fs::rename(tmp, dest) {
        Ok(()) => {
            let _ = fs::remove_file(bak);
            Ok(())
        }
        Err(e) => {
            // Attempt rollback.
            let _ = fs::rename(bak, dest);
            let _ = fs::remove_file(tmp);
            Err(format!("final replace failed: {e}"))
        }
    }
}

fn atomic_write_bytes(tmp: &Path, dest: &Path, bytes: &[u8]) -> Result<(), String> {
    {
        let mut file = fs::File::create(tmp).map_err(|e| e.to_string())?;
        file.write_all(bytes).map_err(|e| e.to_string())?;
        file.sync_all().map_err(|e| e.to_string())?;
    }
    if dest.exists() {
        let bak = PathBuf::from(format!("{}.bak", dest.to_string_lossy()));
        replace_with_backup(tmp, dest, &bak)?;
    } else {
        fs::rename(tmp, dest).map_err(|e| e.to_string())?;
    }
    Ok(())
}

fn is_mp3(path: &Path) -> bool {
    path
        .extension()
        .and_then(|e| e.to_str())
        .map(|e| e.eq_ignore_ascii_case("mp3"))
        .unwrap_or(false)
}

fn sidecar_path(path: &Path) -> PathBuf {
    PathBuf::from(format!("{}.musesync.tags.json", path.to_string_lossy()))
}

fn read_id3(path: &Path) -> Result<AudioTags, String> {
    let tag = id3::Tag::read_from_path(path).unwrap_or_default();
    Ok(AudioTags {
        title: tag.title().map(|s| s.to_string()),
        artist: tag.artist().map(|s| s.to_string()),
        album: tag.album().map(|s| s.to_string()),
        year: tag.year(),
        track: tag.track(),
        genre: tag.genre().map(|s| s.to_string()),
    })
}

fn write_id3(path: &Path, tags: &AudioTags) -> Result<(), String> {
    let mut tag = id3::Tag::read_from_path(path).unwrap_or_default();
    if let Some(title) = &tags.title {
        tag.set_title(title);
    }
    if let Some(artist) = &tags.artist {
        tag.set_artist(artist);
    }
    if let Some(album) = &tags.album {
        tag.set_album(album);
    }
    if let Some(year) = tags.year {
        tag.set_year(year);
    }
    if let Some(track) = tags.track {
        tag.set_track(track);
    }
    if let Some(genre) = &tags.genre {
        tag.set_genre(genre);
    }
    tag
        .write_to_path(path, id3::Version::Id3v24)
        .map_err(|e| format!("id3 write failed: {e}"))?;
    Ok(())
}

#[allow(dead_code)]
fn ensure_readable(path: &Path) -> Result<(), String> {
    let mut f = fs::File::open(path).map_err(|e| e.to_string())?;
    let mut buf = [0u8; 1];
    let _ = f.read(&mut buf);
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn mp3_tag_write_updates_id3_not_sidecar() {
        let nonce = std::time::SystemTime::now()
            .duration_since(std::time::UNIX_EPOCH)
            .unwrap()
            .as_nanos();
        let dir = std::env::temp_dir().join(format!("ahangban-id3-{}-{nonce}", std::process::id()));
        fs::create_dir(&dir).unwrap();
        let path = dir.join("track.MP3");
        // Empty ID3v2.4 header plus a synthetic MPEG frame header. No copyrighted audio.
        fs::write(&path, b"ID3\x04\x00\x00\x00\x00\x00\x00\xff\xfb\x90\x64").unwrap();
        let tags = AudioTags {
            title: Some("Updated title".into()),
            ..AudioTags::default()
        };
        let result = write_tags_atomic_inner(path.to_str().unwrap(), &tags);
        let actual = read_id3(&path);
        let sidecar_exists = sidecar_path(&path).exists();
        fs::remove_dir_all(&dir).unwrap();
        result.unwrap();
        assert_eq!(actual.unwrap().title.as_deref(), Some("Updated title"));
        assert!(!sidecar_exists);
    }
}
