# Ahangban Coding Standards

## Core Rules
- No business logic inside widgets.
- Preserve backward compatibility at the API and data-contract level.
- Avoid O(n^2) (and worse) algorithms. Prefer streaming and incremental processing where possible.
- Use memory efficiently and profile performance for critical paths.

## Feature Delivery Checklist
Every feature must include:
- Unit tests.
- Repository.
- UseCases.
- Models.
- DTOs.
- Error handling using `fpdart` (e.g., `Either`/`TaskEither` patterns).
- Logging.

## Error Handling
- Use `fpdart` for explicit success/failure modeling.
- Errors must carry enough context to diagnose offline/online behavior and job retries.
- Never swallow errors; either recover explicitly or return an error up the stack.

## Logging Requirements
- Every important action must be logged:
  - Debug: expected state transitions and decisions.
  - Error: failures with enough context to reproduce.
  - Performance: timings for critical paths and batch/scanner operations.

## Security
- Never hardcode API keys.
- Support encrypted local storage for sensitive data.
- Treat all online provider responses as untrusted input; validate/normalize before persistence.

