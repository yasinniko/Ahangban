# MuseSync Release Builds (Phase 11)

## Prerequisites

| Platform | Tools |
|----------|--------|
| Windows  | Flutter SDK, Rust (`cargo` / `rustc`), Visual Studio C++ desktop workload |
| Linux    | Flutter SDK, Rust, GTK 3 / Clang / CMake, `dpkg-deb` (Debian/Ubuntu) |

From the repo root, ensure Flutter desktop targets are enabled:

```bash
flutter config --enable-windows-desktop
flutter config --enable-linux-desktop
```

## Windows

```powershell
.\scripts\build_windows.ps1
```

Optional flags:

```powershell
.\scripts\build_windows.ps1 -SkipIcons -BuildName 1.0.1 -BuildNumber 2
```

Outputs:

- `dist/windows/MuseSync/` — runnable release folder (`musesync.exe`)
- `dist/windows/symbols/` — obfuscation debug info (keep private for crash symbolication)

## Linux (.deb for Debian / Ubuntu / XFCE)

```bash
chmod +x scripts/build_linux.sh
./scripts/build_linux.sh
```

Optional environment:

```bash
SKIP_ICONS=1 BUILD_NAME=1.0.1 BUILD_NUMBER=2 ./scripts/build_linux.sh
SKIP_DEB=1 ./scripts/build_linux.sh   # bundle only, no .deb
```

Outputs:

- `dist/linux/MuseSync/` — Flutter Linux bundle
- `dist/linux/musesync_1.0.0-1_amd64.deb` — Debian package under `/opt/musesync`
- `dist/linux/symbols/` — split debug info

Install:

```bash
sudo dpkg -i dist/linux/musesync_*.deb
musesync
```

GTK on XFCE uses classic window decorations (not GNOME header bars) via the Linux runner.

## What the scripts always do

1. **Rust first** — `cargo build --release --locked` in `app/rust` (LTO, single codegen unit, stripped symbols via `Cargo.toml` `[profile.release]` + `cargokit.yaml`).
2. **Flutter release** — `flutter build … --release --obfuscate --split-debug-info=…`
3. **Cargokit** still links the Rust cdylib into the Flutter plugin during the Flutter build; the explicit Cargo step warms/verifies the optimized artifact.

## Branding

Placeholder assets live in `app/assets/branding/`:

- `app_icon.png` — launcher / window icon source
- `splash.png` — native splash source

Regenerate placeholders:

```powershell
.\scripts\generate_placeholder_icons.ps1
```

Then apply to platform projects (also run automatically by the release scripts unless `-SkipIcons` / `SKIP_ICONS=1`):

```bash
cd app
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

Replace the PNGs with final artwork before a public store/release.
