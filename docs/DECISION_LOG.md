# Decision Log

**Version:** v0.1 Draft

| ID | Decision | Status |
|---|---|---|
| ADR-001 | Keep the engine independent from UI and content. | Accepted for proposal |
| ADR-002 | Use hybrid raster + region-based coloring. | Proposed |
| ADR-003 | Use offline-first local persistence with no backend in initial release. | Proposed |
| ADR-004 | Start Android-first while preserving iOS-compatible interfaces. | Proposed |
| ADR-005 | Do not require Flame or Rive without measured need. | Proposed |
| ADR-006 | Reference APK findings remain evidence-classified and cannot define implementation details. | Accepted governance |
| ADR-007 | Color by Number uses precomputed stable region mappings and RegionMaskEngine, not raster flood fill. | Accepted for Phase 1.5 |
| ADR-008 | Completion is derived from completed numbered region IDs and emitted only on incomplete-to-complete transitions. | Accepted for Phase 1.5 |
| ADR-009 | The Phase 1.4 raster fill timing concern is deferred to Phase 1.7 profiling/isolate evaluation. | Open follow-up |
| ADR-010 | Use immutable before/after commands with bounded history and checkpoint compaction; never discard the active artwork state on overflow. | Accepted for Phase 1.6 |
| ADR-011 | Persist versioned current session state through a repository abstraction; use file atomic writes before considering SQLite. | Accepted for Phase 1.6 |
| ADR-012 | Reject stale asynchronous save completions using generation tokens. | Accepted for Phase 1.6 |
| ADR-013 | Replace the Phase 1.4 queue traversal with bounded iterative scanline flood fill after identical-fixture measurement. | Accepted for Phase 1.7 |
| ADR-014 | Precompute region areas and bound artwork resource caches; retain Flutter/Dart primitives and add no dependency. | Accepted for Phase 1.7 |
| ADR-015 | Do not claim Android frame or heap readiness from host benchmarks; require a real Android runtime. | Accepted governance |
| ADR-016 | Establish a centralized Playful Minimalist design system for ages 2–5 with a 64 dp minimum target and rounded primitives. | Accepted for Phase 3.1 |
| ADR-017 | Keep UI theme colors separate from the 54-color gameplay palette, which is loaded and validated as content data. | Accepted for Phase 3.1 |
| ADR-018 | Keep the Engine Development Screen as home and expose DesignSystemShowcase as an internal screen; defer production Home/Gallery. | Accepted for Phase 3.1 |
| ADR-019 | Keep parent preferences outside the Coloring Engine and persist them through the existing local repository. | Accepted for Phase 3.6 |
| ADR-020 | Use a randomized addition/multiplication gate whose unlocked state exists only while ParentSettingsScreen is mounted. | Accepted for Phase 3.6 |
| ADR-021 | Add no localization or audio dependency in Phase 3.6; use a small in-app English/Indonesian string contract and inactive audio preference switches. | Accepted for Phase 3.6 |
| ADR-022 | Keep Phase 3.7 as an integration/QC phase; do not rewrite engine algorithms or add dependencies for visual polish. | Accepted for Phase 3.7 |
| ADR-023 | Use the supplied full Bimo & Bilal logo for in-app/web/splash branding and a derived character-focused crop for small launcher icons. | Accepted for Phase 4.1 |
| ADR-024 | Map the shared UI theme to the approved Bimo & Bilal colors while keeping the 54-color gameplay palette independent. | Accepted for Phase 4.1 |

## Unresolved questions

- What is the reference package name and manifest declaration?
- Does the reference implement brush, fill, eraser, region masks, color-by-number, audio, or animation, and through what state transitions?
- What local storage format and persistence triggers does it use?
- What exact asset taxonomy and texture pipeline does it use?
- Which device memory/frame-time budgets should define Phase 1?
- Can the Phase 1.4 raster fill path meet target device frame budgets, or must large operations move to isolates/chunked workers? Measure in Phase 1.7 on representative Android hardware; web worker limitations remain unresolved.
- What platform-specific application-data directory adapter should replace the development file path before production release?
- What Android frame, raster, heap, and input-latency budgets pass on representative entry-level hardware?
- Which final iconography/font licenses and localized child labels will be used for production packs?
