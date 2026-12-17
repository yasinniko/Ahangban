# Ahangban (آهنگ‌بان)

Offline-first desktop music library manager (Flutter + Rust via flutter_rust_bridge 2.12.0).

## Features
- Folder scanning and library indexing
- Content-hash and fingerprint duplicate detection (low-confidence duration/bitrate matches are display-only)
- Deep audio integrity inspection and corruption logging
- Reversible file quarantine with Undo support
- ID3 tag metadata extraction with intelligent filename fallback
- Organization preview and template-based folder renaming
- Configurable application settings

## Prerequisites
- Flutter 3.44.6
- Rust stable

## Commands
- Run verification checks (analyze, Flutter test, Cargo test): `.\scripts\verify.ps1`
- Build Windows release: `.\scripts\build_windows.ps1`
- Build Linux release: `./scripts/build_linux.sh`

## Status
Pre-release. See [architecture](ARCHITECTURE.md), [release builds](RELEASE.md), and the [R001 audit](docs/R001-AUDIT.md).

## License
License: not yet chosen.

## Privacy

Library indexing uses local files. Optional online metadata lookups send search queries to configured providers. The bundled experimental fingerprint is unsuitable for AcoustID.
