# Engine Benchmark — Phase 1.7

**Version:** v0.1 Draft  
**Workspace:** `C:\rea\kids_coloring`  
**Execution:** Flutter host test runner; not Android runtime

## Method

- Warm-ups: 2 per benchmark path.
- Measured samples: 7 per path.
- Statistics: median, p95, maximum.
- Flood fixtures: uniform `Uint32List` buffers at 512², 1024², and 2048²; same seed/replacement/limit for legacy and scanline paths.
- Legacy comparison: benchmark-local reproduction of the Phase 1.4 queue/visited algorithm, not production code.
- Region fixture: 512² precomputed two-region mask.
- History: 1,000 commands with a 100-command/2 MiB bound, full undo/redo cycle.
- Persistence: 20 in-memory save operations plus restore.
- Brush: 100 strokes × 21 sampled points; command/input path only, not GPU painting.

## Flood fill before/after

| Fixture | Legacy median | Legacy p95 | Legacy max | Scanline median | Scanline p95 | Scanline max |
|---|---:|---:|---:|---:|---:|---:|
| 512 × 512 | 29.354 ms | 39.733 ms | 39.733 ms | 3.334 ms | 5.205 ms | 5.205 ms |
| 1024 × 1024 | 135.557 ms | 150.034 ms | 150.034 ms | 17.283 ms | 19.451 ms | 19.451 ms |
| 2048 × 2048 | 412.591 ms | 448.775 ms | 448.775 ms | 57.751 ms | 70.768 ms | 70.768 ms |

Median reductions were approximately 88.6%, 87.3%, and 86.0% respectively. The scanline path still performs one result-buffer copy and bounded typed-array work allocations; it does not claim Android frame-time improvement.

## Other paths

| Path | Median | p95 | Maximum | Notes |
|---|---:|---:|---:|---|
| Legacy region area scan, 512² | 0.803 ms | 3.762 ms | 3.762 ms | Baseline full-mask area scan |
| Precomputed region fill, 512² | 0.032 ms | 1.362 ms | 1.362 ms | Region area computed at mask load |
| 1,000 history commands + undo/redo | 2.295 ms | 13.225 ms | 13.225 ms | Bounded at 100 commands/2 MiB |
| Brush input, 100 × 21 points | 6.136 ms | 25.781 ms | 25.781 ms | Engine command path, not CustomPainter/GPU |
| 20 memory saves + restore | 1.990 ms | 10.006 ms | 10.006 ms | JSON/in-memory adapter, not disk/Android storage |

## Not measured

- Android frame build duration, raster duration, input latency, and heap growth: BLOCKED — no emulator or physical Android device.
- Actual GPU `CustomPainter` frame cost: not available from the host unit benchmark.
- Durable file-storage latency on Android: not measured; the file adapter is covered by functional recovery tests, while the benchmark uses the deterministic memory adapter.
- Dart isolate speedup: not claimed. Isolate scheduling/copy cost requires a platform runtime benchmark and web has different worker constraints.
