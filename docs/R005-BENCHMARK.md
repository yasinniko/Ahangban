# R005 synthetic library benchmark

This is an observed benchmark of the existing `app/tool/library_benchmark.dart`
harness. It was run on Windows in four separate Dart processes, sequentially,
after `flutter pub get --offline` completed successfully. The tool generated
silent, one-sample PCM16 WAV fixtures with Persian filenames; fixture creation
is excluded from the timers. Other system workload was not controlled.

Environment: Flutter 3.44.6, Dart 3.12.2. Command (from `app/`):
`dart run tool/library_benchmark.dart <file-count>`.

| Files | Scan ms | Files/s | Scan and index ms | Peak RSS bytes | SQLite bytes | Search p50 ms | Search p95 ms |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 1,000 | 57.497 | 17,392 | 476.381 | 346,472,448 | 356,352 | 1.519 | 2.923 |
| 10,000 | 193.024 | 51,807 | 1,219.618 | 350,633,984 | 2,932,736 | 4.931 | 7.909 |
| 50,000 | 495.057 | 100,998 | 4,603.617 | 353,165,312 | 14,585,856 | 29.065 | 53.631 |
| 100,000 | 626.070 | 159,727 | 5,107.575 | 348,073,984 | 29,487,104 | 36.550 | 41.847 |

The scan timer walks the generated directory and counts supported files. The
index timer performs a second scan and Drift batch insertion (500 rows per
batch). Search is 50 ordered substring queries with a 50-row limit; p50 and
p95 are the 25th and 48th sorted samples, respectively. Peak RSS includes Dart
runtime startup and was reported by `ProcessInfo.maxRss`; SQLite bytes are the
temporary database file length.

These runs do not measure audio decoding, fingerprinting, integrity analysis,
queue execution, queue CPU, UI rendering, provider calls, cancellation, or
recovery. CPU utilization and decode/queue CPU are **not measured** by this
harness and must not be inferred from these timings. Cache state was not
controlled beyond using a fresh temporary fixture and database for each
process.
