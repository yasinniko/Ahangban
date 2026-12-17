# R003 synthetic library benchmark

Windows, Dart 3.12.2. Run from the app directory with `dart run tool/library_benchmark.dart <file-count>`. Each size used a separate Dart process and synthetic PCM WAV fixtures with Persian filenames. Index timing includes a second scan and Drift batch insertion. Search measurements use 50 substring queries ordered by title with 50 results per query.

| Files | Scan ms | Files/s | Scan and index ms | Peak RSS bytes | SQLite bytes | Search p50 ms | Search p95 ms |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 1,000 | 35.067 | 28,517 | 305.022 | 347,820,032 | 360,448 | 0.866 | 1.482 |
| 10,000 | 93.509 | 106,942 | 675.815 | 347,439,104 | 2,936,832 | 1.901 | 2.843 |
| 50,000 | 240.748 | 207,686 | 2,398.898 | 347,238,400 | 14,815,232 | 19.540 | 28.712 |
| 100,000 | 418.431 | 238,988 | 4,498.932 | 347,058,176 | 29,487,104 | 33.219 | 37.097 |

Scans ran immediately after creating fixtures. Cache state was uncontrolled. RSS includes runtime startup. The measured paths exclude queue execution, decoding, UI rendering, and provider calls. CPU utilization, UI frame timing, cancellation latency, and timed recovery are pending.
