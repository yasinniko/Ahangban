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
pub fn read_audio_tags(path: String) -> Result<AudioTags, String> {
    read_tags_inner(&path)
}

/// Atomically write tags: mutate a temp copy, then replace the original.
///
/// Returns the path of the file that now holds the tags (same as [path]).
pub fn write_audio_tags_atomic(path: String, tags: AudioTags) -> Result<String, String> {
    write_tags_atomic_inner(&path, &tags)?;
    Ok(path)
}

/// Move a regular file without overwriting another file. See recovery limitations.
pub fn move_file_atomic(source_path: String, destination_path: String) -> Result<String, String> {
    move_file_atomic_inner(&source_path, &destination_path)?;
    Ok(destination_path)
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
        const MAX_SIDECAR_BYTES: u64 = 256 * 1024;
        let mut data = String::new();
        fs::File::open(&sidecar)
            .map_err(|e| e.to_string())?
            .take(MAX_SIDECAR_BYTES + 1)
            .read_to_string(&mut data)
            .map_err(|e| e.to_string())?;
        if data.len() as u64 > MAX_SIDECAR_BYTES {
            return Err("tag sidecar exceeds size limit".into());
        }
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
// The operating system performs the no-replace rename as one operation.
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
    rename_no_replace(src, dest).map_err(|e| format!("safe move refused: {e}"))
}

#[cfg(windows)]
fn rename_no_replace(src: &Path, dest: &Path) -> std::io::Result<()> {
    use std::ffi::c_void;
    use std::os::windows::ffi::OsStrExt;
    use std::os::windows::fs::OpenOptionsExt;
    use std::os::windows::io::AsRawHandle;

    #[repr(C)]
    struct AttributeTagInfo { attributes: u32, tag: u32 }
    #[repr(C)]
    struct RenameInfo {
        flags: u32,
        root: *mut c_void,
        name_length: u32,
        name: [u16; 1],
    }
    #[link(name = "kernel32")]
    extern "system" {
        fn GetFileInformationByHandleEx(handle: *mut c_void, class: i32, info: *mut c_void, size: u32) -> i32;
        fn SetFileInformationByHandle(handle: *mut c_void, class: i32, info: *const c_void, size: u32) -> i32;
    }

    // Open the final component without following a reparse point. Deny
    // concurrent writes and deletes while the handle identifies the source.
    let file = fs::OpenOptions::new()
        .access_mode(0x0001_0000 | 0x80) // DELETE | FILE_READ_ATTRIBUTES
        .share_mode(1) // FILE_SHARE_READ
        .custom_flags(0x0020_0000) // FILE_FLAG_OPEN_REPARSE_POINT
        .open(src)?;
    let handle = file.as_raw_handle();
    let mut attributes = AttributeTagInfo { attributes: 0, tag: 0 };
    if unsafe { GetFileInformationByHandleEx(handle, 9, (&mut attributes as *mut AttributeTagInfo).cast(), std::mem::size_of::<AttributeTagInfo>() as u32) } == 0 {
        return Err(std::io::Error::last_os_error());
    }
    if !file.metadata()?.is_file() || attributes.attributes & 0x400 != 0 {
        return Err(std::io::Error::new(std::io::ErrorKind::InvalidInput, "source is not a regular non-reparse file"));
    }
    let absolute = std::path::absolute(dest)?;
    let name: Vec<u16> = absolute.as_os_str().encode_wide().collect();
    if name.contains(&0) {
        return Err(std::io::Error::new(std::io::ErrorKind::InvalidInput, "interior NUL"));
    }
    let offset = std::mem::offset_of!(RenameInfo, name);
    let bytes = name.len().checked_mul(2).and_then(|n| n.checked_add(offset))
        .and_then(|n| u32::try_from(n).ok())
        .ok_or_else(|| std::io::Error::new(std::io::ErrorKind::InvalidInput, "destination too long"))?;
    // usize storage provides the alignment required by RenameInfo.
    let mut storage = vec![0usize; (bytes as usize).div_ceil(std::mem::size_of::<usize>())];
    let info = storage.as_mut_ptr().cast::<RenameInfo>();
    unsafe {
        (*info).flags = 0; // ReplaceIfExists = FALSE
        (*info).root = std::ptr::null_mut();
        (*info).name_length = (bytes as usize - offset) as u32;
        std::ptr::copy_nonoverlapping(name.as_ptr(), storage.as_mut_ptr().cast::<u8>().add(offset).cast::<u16>(), name.len());
        // FileRenameInfo renames the opened file, not a fresh source lookup.
        if SetFileInformationByHandle(handle, 3, info.cast(), bytes) == 0 {
            return Err(std::io::Error::last_os_error());
        }
    }
    Ok(())
}

#[cfg(all(target_os = "linux", target_arch = "x86_64", target_pointer_width = "64"))]
fn rename_no_replace(src: &Path, dest: &Path) -> std::io::Result<()> {
    use std::os::unix::ffi::OsStrExt;
    use std::ffi::CString;
    use std::os::raw::c_long;
    extern "C" { fn syscall(number: c_long, ...) -> c_long; }
    let convert = |path: &Path| CString::new(path.as_os_str().as_bytes())
        .map_err(|e| std::io::Error::new(std::io::ErrorKind::InvalidInput, e));
    let src = convert(src)?;
    let dest = convert(dest)?;
    // Linux x86_64 SYS_renameat2, AT_FDCWD, RENAME_NOREPLACE.
    let result = unsafe { syscall(316, -100 as std::os::raw::c_int, src.as_ptr(),
        -100 as std::os::raw::c_int, dest.as_ptr(), 1u32) };
    if result == -1 { Err(std::io::Error::last_os_error()) } else { Ok(()) }
}

#[cfg(not(any(windows, all(target_os = "linux", target_arch = "x86_64", target_pointer_width = "64"))))]
fn rename_no_replace(_: &Path, _: &Path) -> std::io::Result<()> {
    Err(std::io::Error::new(std::io::ErrorKind::Unsupported, "no-replace rename unavailable"))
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
    let mut name = path.as_os_str().to_os_string();
    name.push(".musesync.tags.json");
    PathBuf::from(name)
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
    match &tags.title {
        Some(value) => { tag.set_title(value); }
        None => { tag.remove_title(); }
    }
    match &tags.artist {
        Some(value) => { tag.set_artist(value); }
        None => { tag.remove_artist(); }
    }
    match &tags.album {
        Some(value) => { tag.set_album(value); }
        None => { tag.remove_album(); }
    }
    match tags.year {
        Some(value) => { tag.set_year(value); }
        None => { tag.remove_year(); }
    }
    match tags.track {
        Some(value) => { tag.set_track(value); }
        None => { tag.remove_track(); }
    }
    match &tags.genre {
        Some(value) => { tag.set_genre(value); }
        None => { tag.remove_genre(); }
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
        let src = dir.join("آهنگ.mp3");
        let dest = dir.join("new").join("مقصد.mp3");
        fs::write(&src, b"source").unwrap();
        move_file_atomic_inner(src.to_str().unwrap(), dest.to_str().unwrap()).unwrap();
        assert!(!src.exists());
        assert_eq!(fs::read(&dest).unwrap(), b"source");
        fs::remove_dir_all(dir).unwrap();
    }

    #[cfg(windows)]
    #[test]
    fn move_refuses_source_with_open_writer() {
        let dir = fixture("writer");
        let src = dir.join("source.mp3");
        let dest = dir.join("destination.mp3");
        fs::write(&src, b"source").unwrap();
        let writer = fs::OpenOptions::new().write(true).open(&src).unwrap();
        assert!(move_file_atomic_inner(src.to_str().unwrap(), dest.to_str().unwrap()).is_err());
        assert_eq!(fs::read(&src).unwrap(), b"source");
        assert!(!dest.exists());
        drop(writer);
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
    #[test]
    fn restoring_managed_fields_preserves_artwork_and_other_frames() {
        let dir = fixture("restore");
        let path = dir.join("track.mp3");
        fs::write(&path, b"\xff\xfb\x90\x64").unwrap();
        let mut tag = id3::Tag::new();
        tag.set_title("Before");
        tag.set_artist("Artist");
        tag.add_frame(id3::frame::Comment { lang: "eng".into(), description: "description".into(), text: "Keep this comment".into() });
        tag.add_frame(id3::frame::Picture {
            mime_type: "image/png".into(),
            picture_type: id3::frame::PictureType::CoverFront,
            description: "cover".into(),
            data: vec![1, 2, 3, 4],
        });
        tag.write_to_path(&path, id3::Version::Id3v24).unwrap();
        let changed = AudioTags {
            title: Some("After".into()),
            genre: Some("Rock".into()),
            ..AudioTags::default()
        };
        write_tags_atomic_inner(path.to_str().unwrap(), &changed).unwrap();
        let restored = AudioTags {
            title: Some("Before".into()),
            artist: Some("Artist".into()),
            ..AudioTags::default()
        };
        write_tags_atomic_inner(path.to_str().unwrap(), &restored).unwrap();
        let actual = load_id3(&path).unwrap();
        assert_eq!(actual.title(), Some("Before"));
        assert_eq!(actual.artist(), Some("Artist"));
        assert_eq!(actual.genre(), None);
        assert!(actual.comments().any(|c| c.text == "Keep this comment"));
        assert_eq!(actual.pictures().next().unwrap().data, vec![1, 2, 3, 4]);
        fs::remove_dir_all(dir).unwrap();
    }

}
