# R005 native cancellation measurement

## Method

The opt-in Rust unit test creates a valid 64 MiB PCM WAV with a zero-filled
payload in the system temporary directory. It starts the public native
`inspect_audio_operation` on a worker thread with a registered operation ID.
A test-only, thread-local checkpoint waits at the 32nd cancellation check
during payload hashing. The controller waits for that checkpoint, starts a
monotonic timer, calls `cancel_audio_operation`, and resumes the worker.
The worker observes cancellation and returns. The timer stops after joining
the worker. Each iteration asserts the cancellation error and releases the ID.
The fixture is removed after a successful run.

From `app/rust` run

```powershell
cargo test --lib active_wav_inspection_latency -- --ignored --nocapture --test-threads=1
```

## Observed result

Windows NT 10.0.22631, Intel Core i7-4790S, rustc 1.97.1, default
unoptimized test profile. Twenty sequential iterations yielded the following
cancel-to-join times in milliseconds.

| Minimum | Median | p95 | Maximum |
| ---: | ---: | ---: | ---: |
| 0.356 | 0.465 | 0.829 | 0.829 |

Median averages the middle two samples. p95 uses nearest rank (19th of 20).

## Limitations

This measures native cancellation through worker termination for one WAV
inspection path. The operation has already processed payload data when it
reaches the checkpoint. The worker is deliberately paused there to make
cancellation reproducible. The measurement includes controller signaling,
worker scheduling and join overhead, and excludes time spent waiting for the
next checkpoint during uninterrupted processing. It therefore does not bound
worst-case latency under load or during blocking I/O. It does not measure
Flutter/FRB dispatch, other codecs, fingerprinting, or queue state updates.
The zero-filled fixture and warm filesystem cache may differ from real media.
The test-only hook is absent from production builds. No CI threshold is set.
