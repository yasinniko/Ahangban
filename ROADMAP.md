# Ahangban Roadmap

## Phase 1: Foundation
- Project setup.
- Rust bridge setup via `flutter_rust_bridge`.
- Drift (SQLite) isolate setup for background operations.

## Phase 2: Core Domain & Plugin Interfaces
- Define core domain models and repository abstractions.
- Define plugin interface contracts for online providers.
- Establish DTO boundaries and error contracts (fpdart-based).

## Phase 3: Scanner & Job Queue Implementation
- Implement scanner pipeline for local library discovery.
- Implement persistent job queue for long-running operations.
- Implement resumable/pauseable/cancelable job execution semantics.

## Phase 4: UI Integration
- Integrate features into Flutter UI using Riverpod.
- Wire navigation via GoRouter.
- Ensure offline-first behavior is reflected in user flows.

## Approval Rule
After completing each phase, wait for approval before starting the next phase.

