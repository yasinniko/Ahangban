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

/// Move a regular file without overwriting another file. See recovery limitations.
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
    reject_link_components(dest)?;
    if !dest.is_file() {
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

    if !is_mp3(dest) {
        let sidecar_tmp = PathBuf::from(format!("{}.musesync.tags.json.tmp", dest.to_string_lossy()));
        let sidecar_final = sidecar_path(dest);
        reject_link_components(&sidecar_final)?;
        let json = serde_json::to_vec_pretty(tags).map_err(|e| e.to_string())?;
        return atomic_write_bytes(&sidecar_tmp, &sidecar_final, &json);
    }

    // Reserve the temporary path without replacing a prior recovery file.
    let mut original = fs::File::open(dest).map_err(|e| format!("open original failed: {e}"))?;
    let mut staged = fs::OpenOptions::new().create_new(true).write(true).open(&tmp)
        .map_err(|e| format!("reserve temporary tag file failed: {e}"))?;
    let copied = std::io::copy(&mut original, &mut staged)
        .and_then(|_| staged.set_permissions(original.metadata()?.permissions()));
    drop(staged);
    drop(original);
    if let Err(error) = copied {
        let _ = fs::remove_file(&tmp);
        return Err(format!("temp copy failed: {error}"));
    }

    if let Err(error) = write_id3(&tmp, tags)
        .and_then(|_| fs::OpenOptions::new().write(true).open(&tmp).and_then(|file| file.sync_all()).map_err(|e| e.to_string()))
    {
        let _ = fs::remove_file(&tmp);
        return Err(error);
    }

    replace_with_backup(&tmp, dest, &bak)?;
    Ok(())
}

// Conservative no-clobber move for regular files on one filesystem.
// Hard-link publication fails if the destination exists, including dangling links.
// Cross-volume moves and sidecar pairs require a durable recovery journal.
fn move_file_atomic_inner(source: &str, destination: &str) -> Result<(), String> {
    let src = Path::new(source);
    let dest = Path::new(destination);
    reject_link_components(src)?;
    reject_link_components(dest)?;
    let metadata = fs::symlink_metadata(src).map_err(|e| format!("source unavailable: {e}"))?;
    if !metadata.file_type().is_file() {
        return Err("source must be a regular file, not a symlink".into());
    }
    if src == dest {
        return Ok(());
    }
    for path in [sidecar_path(src), sidecar_path(dest)] {
        match fs::symlink_metadata(&path) {
            Ok(_) => return Err("sidecar move requires recovery-aware migration".into()),
            Err(e) if e.kind() == std::io::ErrorKind::NotFound => {},
            Err(e) => return Err(format!("sidecar check failed: {e}")),
        }
    }
    if let Some(parent) = dest.parent().filter(|p| !p.as_os_str().is_empty()) {
        fs::create_dir_all(parent).map_err(|e| format!("mkdir failed: {e}"))?;
    }
    reject_link_components(dest)?;
    fs::hard_link(src, dest).map_err(|e| format!("safe move refused; source retained: {e}"))?;
    // If removal fails, preserve both names for manual recovery; never delete
    // the published destination on an ambiguous outcome.
    fs::remove_file(src).map_err(|e| format!("source removal failed; inspect both paths: {e}"))
}

fn reject_link_components(path: &Path) -> Result<(), String> {
    for component in path.ancestors().filter(|part| !part.as_os_str().is_empty()) {
        let metadata = match fs::symlink_metadata(component) {
            Ok(metadata) => metadata,
            Err(error) if error.kind() == std::io::ErrorKind::NotFound => continue,
            Err(error) => return Err(format!("path inspection failed for {}: {error}", component.display())),
        };
        let is_link = metadata.file_type().is_symlink();
        #[cfg(windows)]
        let is_link = {
            use std::os::windows::fs::MetadataExt;
            is_link || metadata.file_attributes() & 0x0400 != 0
        };
        if is_link {
            return Err(format!("symbolic link or reparse point refused: {}", component.display()));
        }
    }
    Ok(())
}

fn replace_with_backup(tmp: &Path, dest: &Path, bak: &Path) -> Result<(), String> {
    if fs::symlink_metadata(bak).is_ok() {
        return Err("a previous tag backup exists; recovery required".into());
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
        let mut file = fs::OpenOptions::new().create_new(true).write(true).open(tmp).map_err(|e| e.to_string())?;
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

fn load_id3(path: &Path) -> Result<id3::Tag, String> {
    id3::no_tag_ok(id3::Tag::read_from_path(path))
        .map(|tag| tag.unwrap_or_default())
        .map_err(|error| format!("id3 read failed: {error}"))
}

fn read_id3(path: &Path) -> Result<AudioTags, String> {
    let tag = load_id3(path)?;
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
    let mut tag = load_id3(path)?;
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

    fn fixture(label: &str) -> PathBuf {
        let nonce = std::time::SystemTime::now()
            .duration_since(std::time::UNIX_EPOCH).unwrap().as_nanos();
        let dir = std::env::temp_dir().join(format!("ahangban-{label}-{}-{nonce}", std::process::id()));
        fs::create_dir(&dir).unwrap();
        dir
    }

    #[test]
    fn move_never_overwrites_existing_destination() {
        let dir = fixture("collision");
        let src = dir.join("source.mp3");
        let dest = dir.join("destination.mp3");
        fs::write(&src, b"source").unwrap();
        fs::write(&dest, b"destination").unwrap();
        let result = move_file_atomic_inner(src.to_str().unwrap(), dest.to_str().unwrap());
        assert!(result.is_err());
        assert_eq!(fs::read(&src).unwrap(), b"source");
        assert_eq!(fs::read(&dest).unwrap(), b"destination");
        fs::remove_dir_all(dir).unwrap();
    }

    #[test]
    fn move_to_empty_destination_preserves_bytes() {
        let dir = fixture("move");
        let src = dir.join("source.mp3");
        let dest = dir.join("new").join("destination.mp3");
        fs::write(&src, b"source").unwrap();
        move_file_atomic_inner(src.to_str().unwrap(), dest.to_str().unwrap()).unwrap();
        assert!(!src.exists());
        assert_eq!(fs::read(&dest).unwrap(), b"source");
        fs::remove_dir_all(dir).unwrap();
    }

    #[test]
    fn move_with_sidecar_refuses_without_changing_files() {
        let dir = fixture("sidecar");
        let src = dir.join("source.flac");
        let dest = dir.join("destination.flac");
        fs::write(&src, b"source").unwrap();
        fs::write(sidecar_path(&src), b"metadata").unwrap();
        assert!(move_file_atomic_inner(src.to_str().unwrap(), dest.to_str().unwrap()).is_err());
        assert_eq!(fs::read(&src).unwrap(), b"source");
        assert_eq!(fs::read(sidecar_path(&src)).unwrap(), b"metadata");
        assert!(!dest.exists());
        fs::remove_dir_all(dir).unwrap();
    }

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
