# Phase 1.7 Report — Performance Optimization & Engine QC

**Version:** v0.1 Draft  
**Workspace:** `C:\rea\kids_coloring`  
**Status:** Host QC complete; Android runtime profiling BLOCKED

## 1. Audit findings before modification

- Flood fill was iterative but queue/visited based; its per-operation working memory included a result copy, `Uint8List` visited buffer, and `Int32List` queue. The implementation comment described scanline behavior inaccurately.
- Region fill scanned the complete mask to calculate changed area on every fill, despite stable precomputed mask data.
- Active-stroke painting allocated a combined completed-plus-active list on every paint.
- Equivalent coordinate transforms compared by object identity, allowing static painter invalidation after parent rebuilds.
- Artwork model/image cache had no explicit capacity; image disposal existed but retention was unbounded.
- History and raster buffers were bounded by policy, but history memory is an estimate of retained payload, not a VM heap measurement.
- Autosave used generation guards and in-memory write serialization; the file adapter needed its own write queue to prevent overlapping file operations.
- Riverpod providers already scope asset loading through cached `FutureProvider`s. The development screen still rebuilds controls on state changes, while canvas layers use repaint notifiers; no broad provider rewrite was justified.
- Android frame/heap profiling and GPU painter timing were unavailable because no Android runtime target exists.

## 2. Changes made

- Replaced the production flood traversal with an iterative scanline span stack using `Uint8List` and `Int32List` bounded work buffers.
- Added precomputed region-area metadata to `RegionMask` and removed per-tap full-mask area scans.
- Added configurable bounded model/image cache capacity with disposal of evicted images.
- Removed active/completed stroke list concatenation in `DrawingStrokePainter`.
- Added value equality to `ArtworkCoordinateTransform` to reduce unnecessary static painter repainting.
- Serialized file adapter writes/deletes through a queue; autosave generation rejection remains in place for stale completion status.
- Added identical-fixture benchmark harness with warmups, seven samples, median, p95, and max.
- Added extended QA for 1,000 mixed drawing operations, cache bounds, corrupted/interrupted storage, concurrent saves, history overflow, restore, and previous-phase regressions.

No new dependency, gameplay mode, backend, Flame, or Rive integration was introduced.

## 3. Benchmark summary

See [ENGINE_BENCHMARK.md](ENGINE_BENCHMARK.md) for full tables. Scanline flood fill reduced host median time by approximately 88.0% at 512², 85.2% at 1024², and 87.5% at 2048² under identical fixtures. Precomputed region fill reduced the measured area-lookup path from 0.476 ms median to 0.013 ms median on the 512² mask.

These are host algorithm/serialization measurements. They are not Android frame, GPU, heap, or input-latency results.

## 4. Quality assurance

- Extended 1,000-operation mixed session: PASS; stroke/point/history limits remained bounded.
- History overflow and compaction: PASS; active state remained available and retained history stayed within configured limits.
- Rapid artwork switching: PASS; model cache stayed within configured capacity.
- Concurrent save requests: PASS; writes serialized and stale completion status was rejected.
- Corrupted/interrupted storage recovery: PASS in memory/file adapter tests.
- Save/restore equivalence: PASS for strokes, region colors, and raster pixels.
- Phase 1.1–1.6 regression suite: PASS.

## 5. Acceptance criteria classification

| Criterion | Status | Evidence/limitation |
|---|---|---|
| Audit before modification | PASS | Existing modules inspected before optimization |
| Flood-fill complexity and allocation audit | PASS | Queue/visited baseline documented; scanline benchmark added |
| Scanline/typed-array evaluation | PASS | Production scanline path and identical-fixture comparison |
| Region-fill prioritization | PASS | Precomputed region areas and numbered region path |
| Repaint isolation | PASS | Notifier layers, active-stroke allocation removal, transform equality |
| Bounded cache/history | PASS | Capacity controls and 1,000-operation QA |
| Snapshot visual-state preservation | PASS | State restoration and compaction tests |
| Autosave race prevention | PASS | Generation guard plus serialized file/memory writes |
| 1,000 mixed operations | PASS | Extended QA test |
| Save/restore/corruption/version recovery | PASS | Functional tests |
| Host benchmark statistics | PASS | Warmups, samples, median, p95, max recorded |
| Android frame/raster/heap profiling | BLOCKED | No emulator or physical Android device |
| Android runtime smoke interaction | BLOCKED | No Android runtime target |
| Android performance readiness | BLOCKED | Must not be inferred from host results |

## 6. Verification

| Command | Result |
|---|---|
| `flutter analyze` | PASS — no issues found |
| `flutter test` | PASS — 39 tests passed |
| `flutter build apk --debug` | PASS — APK generated |

Stop after Phase 1.7.
