# Roadmap

**Version:** v0.1 Draft

| Phase | Scope | Acceptance gate |
|---|---|---|
| 0 | Research, requirements, architecture, governance | Docs consistent; evidence classified; open questions recorded |
| 1 | Engine spike with original test art; no product content | Brush/fill/mask/undo measured and reviewed |
| 2 | Offline app shell, catalog, persistence, and first original pack | Android prototype survives restart and offline use |
| 3 | UX refinement, accessibility, audio/animation options, performance | Device benchmark and child-flow review pass |
| 4 | Release hardening and commercial readiness | QA, provenance, privacy, store-readiness gates pass |

Phase 1 must not begin until Phase 0 architecture approval is explicit.

## Phase 1.2 checkpoint

Canvas rendering and original artwork loading are established. The next scope may add render-state models and interaction contracts, but brush, eraser, flood fill, persistence, and production UI remain gated for later approved work. Android runtime profiling remains blocked until an emulator or physical device is available.

## Phase 1.3 checkpoint

Brush and eraser contracts, pointer lifecycle, interpolation, bounded stroke memory, and isolated drawing repainting are established. Flood fill, region clipping, persistence, undo/redo, and production UI remain gated for later phases. Performance values remain unverified estimates until measured on a controlled runtime.

## Phase 1.4 checkpoint

Iterative raster flood fill, precomputed region masks, region-based fill, freehand/region-constrained brush modes, fill operation sequencing, and explicit memory-limit errors are established. Persistence, undo/redo, color-by-number, and production UI remain gated. Algorithm timings are recorded separately from device rendering performance.

## Phase 1.5 checkpoint

Color-by-number contracts, validated numbered metadata, stable region-to-palette mappings, precomputed region filling, independent number overlays, incorrect-selection rejection, unfinished-region display, progress calculation, and single completion transitions are established. Existing freehand, brush, eraser, and bucket-fill paths remain available outside numbered mode. Persistence, undo/redo, production UI, and audio remain gated. The Phase 1.4 raster performance concern is explicitly deferred to Phase 1.7 profiling.

## Phase 1.6 checkpoint

Bounded immutable command history, undo/redo for drawing and Color by Number state, redo invalidation, snapshot compaction, versioned session serialization, repository-based local persistence, debounced autosave, resume, atomic file adapter, corruption/version rejection, and development diagnostics are established. History is not persisted; resume starts from a validated current-state checkpoint. Production application-data directory integration, device profiling, and production UI remain gated.

## Phase 1.7 checkpoint

Host benchmark audit and targeted optimization are established: iterative scanline flood fill, precomputed region areas, bounded resource caches, active-stroke allocation reduction, value-equal transform repaint isolation, serialized file writes, stale-save guards, and extended mixed-operation QA. Host medians/p95/max are recorded in `docs/reports/ENGINE_BENCHMARK.md`. Android runtime, device frame/heap profiling, and production readiness remain blocked until a real Android target is available.

## Phase 3.1 checkpoint

Centralized Playful Minimalist tokens/theme, rounded icon and control primitives, artwork/category/tool cards, 54-color grouped gameplay palette JSON, color swatches, responsive Showcase, and preserved Engine Development Screen are established. Full Home/Gallery, production content navigation, Phase 2 scope, and Android optimized-build profiling remain deferred.

## Phase 3.2 checkpoint

Production HomeScreen is the default entry point with Play, My Artwork, and parent settings navigation placeholders. Portrait and landscape layouts, original UI illustrations, gentle tap feedback, and debug-only access to DevelopmentScreen and DesignSystemShowcase are established. Full gallery, artwork catalog, parent gate, and production coloring flow remain deferred.

## Phase 3.3 checkpoint

Founding Collection v1.0 is bundled as permanent local content with exactly 12 original artworks across six categories, including the preserved butterfly and geometric engine fixtures. CategoryScreen, ArtworkGalleryScreen, renderer-backed thumbnails, stable IDs, region metadata validation, and navigation from Home Play are established. Coloring Playground remains the Phase 3.4 scope; Phase 2, persistence-backed gallery state, and parent gate remain deferred.

## Phase 3.4 checkpoint

Functional Coloring Playground is established for all 12 Founding Collection artworks. It composes the existing canvas, brush, eraser, region fill, undo/redo, palette, and local persistence capabilities with responsive child-facing controls. Production diagnostics remain hidden. Android runtime and device profiling remain blocked until a real Android target is available.

## Phase 3.5 checkpoint

My Artwork is a functional local session gallery with actual saved thumbnails, completed/unfinished recognition, resume, safe deletion, corrupted-session skipping, empty state, and responsive layouts. Bundled content remains immutable and web memory storage is not considered durable persistence. Backend, cloud sync, and Phase 2 remain deferred.

## Phase 3.6 checkpoint

ParentSettingsScreen, randomized adult arithmetic gating, versioned local application preferences, English/Indonesian shell localization, audio preference switches, About information, and Founding Collection information are established. The gate resets when leaving protected settings. Audio playback, backend services, accounts, monetization, Phase 2, and Android optimized-build profiling remain deferred or unverified.

## Phase 3.7 checkpoint

Application integration and UI/UX QC are complete for the current scope. Shared tokens, rounded controls, 64 dp targets, Playground canvas dominance, production navigation, Founding Collection validation, offline flows, and release-safe debug navigation were audited. Live browser smoke checks passed for Home → Category → Gallery → Playground and Parent Settings gate. Physical Android validation, lifecycle profiling, durable web storage, and audio playback remain blocked or deferred.

## Phase 4.1 checkpoint

Bimo & Bilal brand integration is established using the owner-provided original logo, centralized brand tokens, branded Home and application chrome, Android/iOS launcher assets, native splash assets, and web metadata. Package/bundle identifiers, Founding Collection v1.0, gameplay palette, engine algorithms, Phase 2 deferral, and offline architecture remain unchanged.

## Animals content expansion checkpoint

The Animals category now exposes 17 individual bundled artworks: the two permanent Founding Collection entries plus 15 unique original animal additions. The expansion is cataloged separately so Founding Collection v1.0 remains stable. Each new asset has closed coloring regions, outline metadata, and stable artwork IDs.

## Phase 4.2 checkpoint

All 12 Founding Collection artwork IDs now have enhanced original revision `2.0.0` assets with larger child-friendly regions and stronger rounded outlines. Historical revision `1.0.0` assets remain bundled and are selected for legacy saved sessions. Gallery and Playground resolve the same revision, and region masks are generated from the selected model.
