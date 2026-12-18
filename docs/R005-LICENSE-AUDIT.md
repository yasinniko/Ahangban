# R005 license and packaging inventory

This is an observed manifest inventory for release review, not an independent
or legal audit. It records what is declared in the repository at this commit;
it does not grant a license to distribute Ahangban or any dependency.

## Observed manifests

- `README.md` says: “License: not yet chosen.” No project distribution license
  grant was observed.
- `app/pubspec.yaml` declares the direct Flutter/Dart runtime dependencies:
  `flutter`, `flutter_localizations`, `cupertino_icons`, `flutter_riverpod`,
  `go_router`, `get_it`, `injectable`, `fpdart`, `logger`, `drift`, `sqlite3`
  (pinned to 3.5.1), `sqlite3_flutter_libs`, `flutter_rust_bridge` (2.12.0),
  `path_provider`, `path`, local `musesync_audio`, `freezed_annotation`,
  `uuid`, `dynamic_color`, `crypto`, `dio`, `archive`, and
  `flutter_native_splash`. The same manifest declares build/test tooling under
  `dev_dependencies`; `app/pubspec.lock` records the resolved Dart package set.
- `app/rust/Cargo.toml` and `app/rust/Cargo.lock` are the native manifests.
  The direct native dependencies are `flutter_rust_bridge = 2.12.0`, `id3`
  1.16, `serde` with `derive`, `serde_json`, `sha2`, `hex`,
  `symphonia = 0.5.4` with `wav`, `pcm`, `flac`, `mp3`, `isomp4`, `aac`,
  `alac`, `ogg`, and `vorbis` features, and `rusty-chromaprint = 0.3.0`.
  The lockfile resolves the complete transitive crate set and includes
  checksums for registry crates.
- `app/rust_builder/pubspec.yaml` is the local Flutter FFI plugin/build
  manifest. It declares `plugin_platform_interface` at runtime and `ffi`,
  `ffigen`, `flutter_test`, and `flutter_lints` as development dependencies.

## Direct audio dependency observations

`app/rust/AUDIO_ENGINE.md` records Symphonia’s enabled formats and identifies
`rusty-chromaprint` as MIT and the enabled Symphonia crates as MPL-2.0. This
inventory does not independently verify those notices, the licenses of every
transitive crate, codec/patent status, or obligations of generated/bundled
artifacts. `id3`, SQLite, Flutter, the Rust bridge, and all other direct and
transitive dependencies still require notice/license review for each target.

## Packaging and other direct changes observed

`docs/R005-PACKAGING.md` describes the R005 packaging change: clean-install
smoke checks plus an in-place upgrade rehearsal for Windows and Linux, using
pinned prior packages, SHA-256 verification, isolated profiles, and migration
sentinel checks. It is workflow/release evidence; it does not change the
project’s distribution-license decision. The repository’s packaging configs
and platform manifests remain subject to their own third-party notices.

## Unreviewed obligations

Before distribution, obtain a complete `cargo metadata`/license report and
review every resolved Dart and Rust package, native/runtime library, generated
artifact, platform SDK/runtime, bundled notice, and codec/patent obligation
for each target. Confirm how required notices and source-offer terms are
shipped in installers and archives. No independent audit was performed here,
and no legal conclusion or license grant is made by this document.
