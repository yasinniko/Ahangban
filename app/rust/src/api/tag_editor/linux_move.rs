use std::ffi::{CString, OsStr, OsString};
use std::fs::File;
use std::io;
use std::os::raw::{c_char, c_int, c_long, c_uint};
use std::os::unix::ffi::OsStrExt;
use std::os::unix::fs::OpenOptionsExt;
use std::os::unix::io::{AsRawFd, FromRawFd};
use std::path::{Component, Path};

// Linux x86_64 values from the kernel ABI.
const O_PATH: c_int = 0x200000;
const O_DIRECTORY: c_int = 0x10000;
const O_NOFOLLOW: c_int = 0x20000;
const O_CLOEXEC: c_int = 0x80000;
extern "C" {
    fn openat(dir: c_int, path: *const c_char, flags: c_int, ...) -> c_int;
    fn mkdirat(dir: c_int, path: *const c_char, mode: c_uint) -> c_int;
    fn syscall(number: c_long, ...) -> c_long;
}

fn invalid(message: &str) -> io::Error {
    io::Error::new(io::ErrorKind::InvalidInput, message)
}

fn name(value: &OsStr) -> io::Result<CString> {
    CString::new(value.as_bytes()).map_err(|_| invalid("interior NUL"))
}

fn open_at(dir: &File, entry: &OsStr, directory: bool) -> io::Result<File> {
    let entry = name(entry)?;
    let flags = O_PATH | O_NOFOLLOW | O_CLOEXEC | if directory { O_DIRECTORY } else { 0 };
    let fd = unsafe { openat(dir.as_raw_fd(), entry.as_ptr(), flags) };
    if fd < 0 {
        return Err(io::Error::last_os_error());
    }
    Ok(unsafe { File::from_raw_fd(fd) })
}

// Each lookup is relative to an already opened directory. No component is
// followed through a symlink. Refuse parent traversal and ambiguous leaf names.
fn parent(path: &Path, create: bool) -> io::Result<(File, OsString)> {
    let bytes = path.as_os_str().as_bytes();
    if bytes.is_empty() || bytes.ends_with(b"/") || bytes.ends_with(b"/.") || bytes == b"." {
        return Err(invalid("missing file name"));
    }
    if path
        .components()
        .any(|part| matches!(part, Component::ParentDir))
        || bytes.contains(&0)
    {
        return Err(invalid("parent traversal or NUL refused"));
    }
    let leaf = path
        .file_name()
        .ok_or_else(|| invalid("missing file name"))?
        .to_os_string();
    let mut parts = path.components().peekable();
    let mut dir = std::fs::OpenOptions::new()
        .read(true)
        .custom_flags(O_PATH | O_DIRECTORY | O_NOFOLLOW | O_CLOEXEC)
        .open(if path.is_absolute() { "/" } else { "." })?;
    if path.is_absolute() {
        parts.next();
    }
    while let Some(part) = parts.next() {
        match part {
            Component::CurDir => {}
            Component::Normal(_) if parts.peek().is_none() => break,
            Component::Normal(entry) => {
                dir = match open_at(&dir, entry, true) {
                    Ok(next) => next,
                    Err(e) if create && e.kind() == io::ErrorKind::NotFound => {
                        let entry_c = name(entry)?;
                        let result = unsafe { mkdirat(dir.as_raw_fd(), entry_c.as_ptr(), 0o777) };
                        if result < 0 {
                            let error = io::Error::last_os_error();
                            if error.kind() != io::ErrorKind::AlreadyExists {
                                return Err(error);
                            }
                        }
                        open_at(&dir, entry, true)?
                    }
                    Err(e) => return Err(e),
                };
            }
            _ => return Err(invalid("parent traversal refused")),
        }
    }
    Ok((dir, leaf))
}

fn no_sidecar(dir: &File, leaf: &OsStr) -> io::Result<()> {
    let mut sidecar = leaf.to_os_string();
    sidecar.push(".musesync.tags.json");
    match open_at(dir, &sidecar, false) {
        Ok(_) => Err(invalid("sidecar move requires recovery-aware migration")),
        Err(e) if e.kind() == io::ErrorKind::NotFound => Ok(()),
        Err(e) => Err(e),
    }
}

pub(super) fn move_file(source: &Path, destination: &Path) -> io::Result<()> {
    let (src_dir, src_name) = parent(source, false)?;
    let source_file = open_at(&src_dir, &src_name, false)?;
    if !source_file.metadata()?.is_file() {
        return Err(invalid("source must be a regular non-symlink file"));
    }
    if source == destination {
        return Ok(());
    }
    no_sidecar(&src_dir, &src_name)?;
    let (dst_dir, dst_name) = parent(destination, true)?;
    no_sidecar(&dst_dir, &dst_name)?;
    let src = name(&src_name)?;
    let dst = name(&dst_name)?;
    // SYS_renameat2, RENAME_NOREPLACE. EXDEV and unsupported kernels fail closed.
    // Linux has no rename-by-file-descriptor operation. A concurrent writer
    // with access to src_dir can replace src_name after the metadata check.
    let result = unsafe {
        syscall(
            316,
            src_dir.as_raw_fd(),
            src.as_ptr(),
            dst_dir.as_raw_fd(),
            dst.as_ptr(),
            1u32,
        )
    };
    if result < 0 {
        Err(io::Error::last_os_error())
    } else {
        Ok(())
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::fs;

    fn fixture(label: &str) -> std::path::PathBuf {
        let nonce = std::time::SystemTime::now()
            .duration_since(std::time::UNIX_EPOCH)
            .unwrap()
            .as_nanos();
        let dir =
            std::env::temp_dir().join(format!("ahangban-{label}-{}-{nonce}", std::process::id()));
        fs::create_dir(&dir).unwrap();
        dir
    }

    #[test]
    fn refuses_linked_parents_and_leaf() {
        use std::os::unix::fs::symlink;
        let dir = fixture("linux-links");
        fs::create_dir(dir.join("real")).unwrap();
        fs::write(dir.join("real/source"), b"original").unwrap();
        symlink(dir.join("real"), dir.join("link")).unwrap();
        symlink(dir.join("real/source"), dir.join("leaf")).unwrap();
        assert!(move_file(&dir.join("link/source"), &dir.join("out")).is_err());
        assert!(move_file(&dir.join("leaf"), &dir.join("out")).is_err());
        assert!(move_file(&dir.join("real/source"), &dir.join("link/new/out")).is_err());
        assert!(!dir.join("real/new").exists());
        assert_eq!(fs::read(dir.join("real/source")).unwrap(), b"original");
        fs::remove_dir_all(dir).unwrap();
    }

    #[test]
    fn opened_parent_remains_anchored_after_directory_rename() {
        let dir = fixture("linux-anchor");
        fs::create_dir(dir.join("parent")).unwrap();
        fs::write(dir.join("parent/source"), b"original").unwrap();
        let (handle, leaf) = parent(&dir.join("parent/source"), false).unwrap();
        fs::rename(dir.join("parent"), dir.join("renamed")).unwrap();
        fs::create_dir(dir.join("parent")).unwrap();
        fs::write(dir.join("parent/source"), b"replacement").unwrap();
        let opened = open_at(&handle, &leaf, false).unwrap();
        let original = fs::metadata(dir.join("renamed/source")).unwrap();
        use std::os::unix::fs::MetadataExt;
        assert_eq!(opened.metadata().unwrap().ino(), original.ino());
        fs::remove_dir_all(dir).unwrap();
    }

    #[test]
    fn refuses_directory_source_and_dangling_destination() {
        use std::os::unix::fs::symlink;
        let dir = fixture("linux-nonregular");
        fs::create_dir(dir.join("directory")).unwrap();
        fs::write(dir.join("source"), b"original").unwrap();
        symlink(dir.join("missing"), dir.join("dest")).unwrap();
        assert!(move_file(&dir.join("directory"), &dir.join("out")).is_err());
        assert!(move_file(&dir.join("source"), &dir.join("dest")).is_err());
        assert_eq!(fs::read(dir.join("source")).unwrap(), b"original");
        assert!(fs::symlink_metadata(dir.join("dest"))
            .unwrap()
            .file_type()
            .is_symlink());
        fs::remove_dir_all(dir).unwrap();
    }

    #[test]
    fn refuses_parent_traversal_and_destination_sidecar() {
        let dir = fixture("linux-sidecar");
        fs::write(dir.join("source"), b"original").unwrap();
        fs::write(dir.join("dest.musesync.tags.json"), b"tags").unwrap();
        assert!(move_file(&dir.join("source"), &dir.join("../out")).is_err());
        assert!(move_file(&dir.join("source"), &dir.join("dest")).is_err());
        assert_eq!(fs::read(dir.join("source")).unwrap(), b"original");
        fs::remove_dir_all(dir).unwrap();
    }
}
