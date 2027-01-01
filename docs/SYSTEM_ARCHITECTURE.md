# System Architecture

**Version:** v0.1 Draft  
**Status:** Proposed, pending architecture approval

## Principles

Flutter/Dart, Riverpod state management, CustomPainter/Canvas rendering, reusable Coloring Engine, hybrid raster and region-based coloring, modular content, offline-first local persistence, Android-first with iOS-compatible abstractions, and no initial backend.

## Boundaries

| Module | Responsibility | Must not own |
|---|---|---|
| `app_shell` | Bootstrap, routing, theme, lifecycle | Coloring algorithms |
| `catalog` | Artwork-pack discovery and metadata | Canvas pixels |
| `coloring_engine` | Brush, fill, mask, history, render model | UI widgets, asset paths |
| `rendering` | CustomPainter composition and viewport mapping | Product rules |
| `progress` | Draft/completion persistence | Rendering decisions |
| `audio_feedback` | Optional sound cues and policy | Core completion state |
| `content_pipeline` | Pack validation and manifest rules | Runtime editing |
| `storage` | Versioned local records and migrations | Artwork semantics |
| `design_system` | UI tokens, theme, reusable rounded controls, palette presentation | Coloring algorithms, artwork semantics |
| `design_showcase` | Internal visual verification screen for design primitives | Production navigation, engine state |

## Phase 1.2 implementation map

```text
lib/features/coloring_engine/
├── data/artwork_loader.dart       # AssetBundle loader, validation, model/raster cache
├── domain/artwork_model.dart      # Immutable metadata and shape contracts
├── rendering/
│   ├── artwork_canvas.dart         # UI adapter and gesture forwarding only
│   ├── artwork_painter.dart        # Background/coloring/outline/overlay painters
│   └── coordinate_transform.dart   # BoxFit.contain coordinate mapping
└── providers/coloring_engine_providers.dart
```

The loader, model, transform, hit testing, and painters do not depend on product navigation or persistence. `ArtworkCanvas` is the only UI adapter; it forwards pointer coordinates to the engine-facing model and owns the overlay notifier.

Phase 1.3 adds `application/drawing_session_controller.dart`, `domain/drawing_contracts.dart`, `engine/brush_engine.dart`, and `engine/eraser_engine.dart`. These modules own pointer lifecycle, interpolation, bounded stroke memory, and user-stroke erasing without owning artwork or outline data.

Phase 1.4 adds `domain/fill_contracts.dart`, `engine/flood_fill_engine.dart`, `engine/region_mask_engine.dart`, and `data/region_mask_loader.dart`. Raster and region fills are separate strategy boundaries. Raster buffers are copied on success and rejected explicitly on memory limits; region state is keyed by stable region IDs. The development screen loads an original butterfly region mask and exposes both strategy selectors.

Phase 1.6 adds `domain/command_history.dart` and `domain/artwork_session.dart`, `data/local_storage_repository.dart`, and application adapters for bounded history and debounced session persistence. The engine owns reversible state transitions; storage owns versioned serialization and atomic writes. Saved sessions contain current state, not an unbounded command log.

Phase 3.1 adds `lib/design_system/` for centralized tokens, theme, reusable controls, and palette loading, plus `features/design_showcase/` for internal visual verification. The existing development screen remains the application home and links to the Showcase; no production Home or Gallery is introduced.

## Data flow

```mermaid
flowchart TD
  Pack[Original content pack] --> Catalog[Catalog repository]
  Catalog --> Session[Coloring session controller]
  Session --> Engine[Coloring Engine]
  Engine --> Model[Render model]
  Model --> Painter[CustomPainter / Canvas]
  Session --> Progress[Progress repository]
  Progress --> Storage[Local storage]
  UI[Flutter UI] --> Session
```

## Interfaces

Conceptual interfaces: `ArtworkRepository`, `ColoringSession`, `ColoringEngine`, `ProgressRepository`, `AssetPackValidator`, and `FeedbackPolicy`. Interfaces exchange immutable IDs, dimensions, masks, strokes, commands, and progress records; they do not expose widget references.

## Lifecycle and performance

Load metadata first, decode artwork lazily, create a bounded session buffer, render only the visible viewport, interpolate pointer samples, and persist debounced checkpoints in a future phase. Phase 1.3 bounds active pointers, completed strokes, and total retained points; stroke repainting and overlay repainting use separate notifiers from static artwork. Target smooth 60 FPS on supported entry-level Android hardware, but no performance benchmark is claimed until a profiling harness and representative device are available.

Phase 1.4 keeps large raster work off the development screen frame path. Native/desktop callers may schedule pure raster operations in a worker isolate after copying bounded buffers; web background execution remains a future chunked/worker decision.

Phase 1.6 autosave is debounced and serialized through the storage repository. Save generations reject stale asynchronous completions. File persistence uses temporary-file write plus rename and backup recovery without SQLite; the repository interface permits platform-specific adapters later.

## Phase 1.7 performance boundaries

The performance-critical paths are explicitly bounded:

- `FloodFillEngine` uses scanline spans and typed arrays with one result copy plus bounded work buffers.
- `RegionMask` precomputes region areas; region and numbered fills do not perform raster traversal.
- `ArtworkResourceCache` limits retained models/images and disposes evicted images.
- `CommandHistoryManager` limits command count and estimated memory, compacting old history into a base state without altering current artwork.
- File storage serializes writes; autosave generation tokens reject stale state updates.
- `CustomPainter` layers use repaint notifiers and value-equal transforms to isolate static artwork from active strokes/overlays.

The host benchmark is an algorithm/serialization signal only. Android frame build, raster, input latency, and heap acceptance remain blocked until an Android emulator or physical device is available.

Design-system rendering is UI-only and does not cross into engine modules. Gameplay palette data is loaded through a content-facing palette loader; UI theme colors remain centralized design tokens.

## Dependencies decision

Flutter primitives plus Riverpod are sufficient for the proposed baseline. Flame and Rive are not required for static coloring or simple feedback; they remain optional only if measured product requirements later justify them. See `DEPENDENCIES.md`.

## Phase 3.2 application shell

The application shell now starts at `HomeScreen`. Home owns child-facing navigation only; it does not own coloring algorithms or engine state. Temporary Play, My Artwork, and parent settings destinations are UI placeholders with explicit boundaries. `DebugToolsScreen` exposes `DevelopmentScreen` and `DesignSystemShowcase` only when `kDebugMode` is true. Engine modules remain below `features/coloring_engine` and are not imported by Home for gameplay behavior.

```mermaid
flowchart TD
  App[KidsColoringApp] --> Home[HomeScreen]
  Home --> Play[Play placeholder]
  Home --> Art[My Artwork placeholder]
  Home --> Parent[Parent settings placeholder]
  Home -. debug only .-> Tools[DebugToolsScreen]
  Tools --> Dev[Engine Development Screen]
  Tools --> Showcase[Design System Showcase]
```

The Phase 3.3 content layer owns `FoundingCollection`, bundled asset paths, category metadata, stable artwork IDs, and validation of outline/region metadata. `ArtworkLoader` remains reusable infrastructure; it does not know category or catalog policy. Gallery screens request models from the content layer and pass them into the existing painter for thumbnails.

The Phase 3.4 `ColoringPlaygroundScreen` composes existing engine controllers, the renderer, palette loader, content-derived region mask, and per-artwork persistence. It owns only presentation and lifecycle wiring. Region mask generation stays in the content layer; drawing, fill, history, and persistence behavior remain in their existing modules.

The Phase 3.5 My Artwork layer reads session keys through `LocalStorageRepository`, validates `ArtworkSession` version and artwork ID against `FoundingCollection`, and renders saved region colors/strokes through the existing painter contracts. It never mutates or deletes bundled artwork assets. Web memory storage remains a non-durable preview adapter.

## Phase 3.6 settings and preferences

`AppPreferencesController` owns only application preferences and persists a versioned JSON record through the existing `LocalStorageRepository`. `AppPreferencesScope` exposes the controller to the UI without coupling preferences to the Coloring Engine. The IO adapter preserves preferences across supported application restarts; the web adapter is memory-only and is explicitly not durable storage.

`ParentSettingsScreen` keeps the child flow protected with a randomized addition or multiplication question. The gate is session-scoped: leaving the screen disposes its unlocked state. Language, music, and sound-effect preferences are local-only. Music and sound-effect switches are configuration controls and do not claim playback until original audio assets and a reviewed audio implementation exist.

```mermaid
flowchart LR
  Home -->|adult gate| Settings[ParentSettingsScreen]
  Settings --> Preferences[AppPreferencesController]
  Preferences --> Repository[LocalStorageRepository]
  Repository --> IO[File adapter on supported IO platforms]
  Repository --> Web[Memory adapter on web preview]
  Settings -. no engine dependency .-> Engine[Coloring Engine]
```

## Phase 3.7 integration boundary

Phase 3.7 is a UI/integration quality gate. It does not change engine algorithms, content contracts, persistence formats, or the offline boundary. Navigation composes existing screens and returns through standard route results; each stateful screen disposes loaders/controllers it owns. Release builds compile the debug-only tools out of the production Home affordance through `kDebugMode`.
