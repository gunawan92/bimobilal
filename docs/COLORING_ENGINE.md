# Coloring Engine

**Version:** v0.1 Draft  
**Status:** Proposed

## Responsibilities

The engine consumes artwork metadata, raster layers, region masks, input commands, and palette definitions. It returns immutable render state and progress events. It contains no artwork filenames, product labels, UI widgets, or hardcoded content.

## Phase 1.2 contracts

`ArtworkModel` owns schema version, stable ID, title, canvas size, background color, and immutable shape metadata. `ArtworkLoader` reads JSON through an injected `AssetBundle`, validates required fields, caches parsed models, and exposes a disposable raster-image cache for future raster packs. The loader reports missing or malformed assets as typed `ArtworkLoadException` values.

## Phase 1.3 drawing contracts

`BrushSettings`, `StrokePoint`, `Stroke`, and `DrawingSnapshot` are immutable contracts. `BrushEngine` owns pointer lifecycle, interpolation, active pointers, completed strokes, and bounded point/stroke retention. `EraserEngine` only transforms user brush strokes into retained segments; it never edits `ArtworkModel` shapes or outline data. `DrawingSessionController` selects brush/eraser, updates settings, and publishes snapshots.

Pointer cancellation drops the active brush stroke. Multiple pointer IDs are tracked independently, with a bounded active-pointer count. A single tap remains a one-point stroke. Fast movement is interpolated at a spacing derived from brush size.

## Phase 1.4 fill contracts

`FloodFillEngine` and `RegionMaskEngine` are separate strategies. The raster engine uses an iterative queue and bounded `RasterBuffer`; it never recursively traverses the stack and never mutates its source on a limit failure. Color tolerance is configurable per operation. The region engine uses precomputed `RegionMask` IDs, stable region metadata, deterministic region-color state, and region-constrained stroke predicates.

Fill operations receive monotonically increasing sequence numbers in `DrawingSessionController`, providing deterministic ordering for future undo/redo without implementing undo/redo yet. Eraser operations restore raster pixels from the configured original buffer and remove region colors at the erased region while preserving the immutable artwork and outline layers.

## Phase 1.5 color-by-number contracts

`NumberedRegion` maps a stable positive `regionId` to a display number, required palette ID, and artwork-space label anchor. `NumberedPalette` is content data, not engine logic. `ColoringProgress` derives completion from completed numbered region IDs rather than pixel counts. `ColorByNumberEngine` validates metadata at construction, selects palette IDs, rejects incorrect selections without mutation, and delegates matching fills to `RegionMaskEngine`.

The numbered engine uses precomputed region IDs and never invokes raster flood fill. A successful fill changes only mutable region-color state. The original artwork, outline, and numbered metadata remain immutable. Completion is reported as a transition from incomplete to complete; repeated taps on completed regions do not emit another completion transition. `eraseRegion` removes mutable color state and recalculates progress for future eraser integration.

## Phase 1.6 command history

`DrawingCommand` stores an immutable before/after `DrawingState`, a monotonically increasing sequence, and a tool kind. `CommandHistoryManager` owns bounded undo/redo stacks, redo invalidation after a new command, memory accounting, and snapshot compaction. When a command or memory limit is reached, the oldest state becomes a base checkpoint and only history reach is reduced; the current artwork state is never discarded. Commands are recorded only after an atomic user operation completes, so a rejected fill or cancelled pointer does not create a history entry.

Undo and redo restore drawing strokes, region colors, and raster buffers as a single state. Color-by-number uses the same command contract and restores its region-color state, which recalculates progress. Async generation tokens reject stale results before they update visible state.

## Phase 1.7 performance controls

Raster fill uses an iterative scanline span stack with typed arrays. It copies the immutable source once for the result and uses bounded `Uint8List`/`Int32List` work buffers; it does not recurse or mutate the source. Region masks precompute region areas at load time, so a region fill does not rescan the complete mask for every tap. Numbered mode continues to use precomputed region IDs.

Artwork resource caches have configurable model/image limits and dispose evicted images. The drawing painter avoids combining completed and active strokes into a temporary list on every paint. Coordinate transforms compare by value, so static painters do not repaint solely because a LayoutBuilder created an equivalent transform. File writes are serialized; autosave generation tokens prevent stale completions from updating status.

The benchmark harness reports warm-up count, sample count, median, p95, and maximum on the host test runner. Flutter frame build/raster timing and Android heap data require a real runtime target and are not inferred from these algorithm benchmarks.

## Hybrid model

- Raster layer: original line art, texture, highlights, and compositing surfaces.
- Region layer: region IDs, adjacency, fill eligibility, and optional number targets.
- Stroke layer: normalized brush commands for freehand drawing.
- Composite: raster + region colors + strokes + effects rendered by `CustomPainter`.

The current original test packs are vector shape metadata in `assets/artwork/`; no reference APK asset is used.

## Artwork revision compatibility

Phase 4.2 keeps the engine revision-agnostic. Content catalogs select the asset path for a revision before passing the `ArtworkModel` into the engine. Founding Collection revision `1.0.0` remains available for existing sessions; enhanced revision `2.0.0` preserves artwork IDs and stable region IDs for new sessions. No engine algorithm or raster/fill behavior changes are required.

## Rendering layers

1. Background: artwork background color and background shapes.
2. Coloring: original static fills plus user brush strokes.
3. Outline: original test outlines and line shapes, always painted after user strokes.
4. Interaction: debug touch crosshair and in-bounds state, isolated through a notifier.

Color-by-number labels are an independent overlay painter. Labels are drawn only for incomplete regions and are hidden after a successful matching fill; the overlay consumes anchors from content metadata and does not alter the original artwork.

Layers are composed in a `Stack` inside a `RepaintBoundary`. The stroke painter listens only to the drawing snapshot notifier and the interaction painter listens only to touch state; static artwork painters do not depend on either notifier.

## Coordinates and hit testing

`ArtworkCoordinateTransform.contain` uses Flutter `applyBoxFit(BoxFit.contain, ...)` and centered destination bounds. Screen points can be mapped to artwork coordinates and checked against both viewport and artwork bounds. Shape hit testing is debug-only and returns a shape ID; it does not mutate color state.

## Algorithms

Brush samples are transformed from viewport coordinates into artwork coordinates, interpolated, clipped to the canvas, and recorded as immutable strokes. Freehand mode accepts all in-bounds artwork points; region-constrained mode tests every interpolated point against the pointer's starting region, so a stroke cannot bridge adjacent regions. The eraser removes brush stroke segments and user fill content while leaving original shapes/outlines untouched. A bounded stroke, point, and raster-buffer policy prevents silent data loss: limit failures return an explicit exception/error and do not commit partial output.

## Expensive raster work

Raster fill is synchronous and deterministic in the current engine API. The UI integration uses the region strategy for the vector development artwork, so it does not run large raster fills on the frame path. Native/desktop callers can schedule `FloodFillEngine` work in a Dart isolate after copying the bounded `Uint32List`; web builds do not provide the same isolate execution model and require a future chunked/worker implementation. No platform frame-time claim is made by this phase.

## Rendering lifecycle

```mermaid
sequenceDiagram
  participant UI
  participant Session
  participant Engine
  participant Painter
  UI->>Session: pointer / tool command
  Session->>Engine: apply(command)
  Engine-->>Session: render state + progress event
  Session-->>Painter: invalidate visible region
  Painter->>Painter: compose raster, masks, strokes
```

## Unresolved technical questions

Exact mask encoding, anti-aliasing policy, texture blending, export format, and target-device memory budgets require original-art prototypes and benchmarks. They are not inferred from the reference APK.
