# Ahangban Architecture

## Tech Stack
- Flutter (UI)
- Riverpod (state management)
- get_it (Dependency Injection)
- Drift (SQLite), configured to run in a Background Isolate
- GoRouter (navigation)
- fpdart (functional types, especially Either/TaskEither)
- flutter_rust_bridge (Day 1 integration for audio parsing)

## Architectural Pattern
Clean Architecture, Feature-first, Repository Pattern, and SOLID principles.

Key separation rules:
- Widgets are presentation only; no business logic in widgets.
- Feature modules own their domain and use-cases.
- Data access is performed only through repositories.
- External systems (online providers, parsing, indexers) are accessed via adapter interfaces behind repositories.

## Core Systems

### Plugin System
Every online provider (Spotify, MusicBrainz, etc.) must be implemented as a Plugin that conforms to the same interface.

Plugin interface responsibilities:
- Fetch provider data (search, lookup, and enrichment).
- Translate provider responses into Ahangban domain models or provider-neutral DTOs.
- Provide metadata confidence signals for conflict resolution.

### Offline-First
The app must work completely offline.

Rules:
- All online responses must be cached locally.
- Reads must prefer local persisted data.
- Online sync must be resumable and should not block core browsing operations.

### Persistent Job Queue
Every long operation is a Job.

Job requirements:
- Survives crashes and app restarts.
- Can be paused, resumed, and cancelled.
- Has an explicit progress and outcome model.
- All side effects are idempotent or guarded to support safe retries.

### Conflict Resolution
When providers disagree:
- Compute a confidence score per candidate metadata field and per source.
- Never overwrite metadata automatically below the configured confidence threshold.
- Record provenance (which providers contributed, timestamps, and computed confidences).


## File changes and startup recovery

File operations persist separate filesystem and index phases. SQLite restore stages a verified snapshot before startup promotion. See [ADR 0002](ADR/0002-filesystem-and-restore-recovery.md) and the [R003 recovery report](docs/R003-RECOVERY.md).
