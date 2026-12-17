# Ahangban | آهنگ‌بان

An offline-first local music library manager built with Flutter, Dart, Rust and SQLite (Drift). Formerly named MuseSync in the source.

## Development status

**Pre-release / not production-ready.** Existing source includes library scanning, a persistent job queue, metadata provider interfaces, organization previews, tag editing, duplicate candidates and database tools. These features require end-to-end verification before use on valuable music collections. Some formats use sidecar metadata rather than embedded tags; the existing fingerprint implementation is not a validated Chromaprint implementation.

## Build and test

Install Flutter compatible with the Dart SDK constraint in `app/pubspec.yaml`, Rust, and the platform desktop build dependencies. From the repository root:

```sh
cd app
flutter pub get
flutter analyze
flutter test
cd rust
cargo test --locked
```

See [RELEASE.md](RELEASE.md) for Windows and Linux build scripts. Back up your music and database before experimenting. Do not run destructive operations on original collections until the safety gates in [R001 audit](docs/R001-AUDIT.md) pass.

## Architecture

See [ARCHITECTURE.md](ARCHITECTURE.md), [ADR](ADR/0001-initial-architecture.md), and [CODING_STANDARDS.md](CODING_STANDARDS.md).

## Privacy

The project is designed around local files. Optional online metadata lookups may send queries or fingerprints to external providers. Offline behavior and provider privacy controls still require verification.
