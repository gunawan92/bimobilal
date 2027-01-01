# Phase 4.2 — Founding Collection Artwork Enhancement Report

**Version:** v0.1 Draft  
**Status:** Completed for requested scope

## Outcome

The 12 Founding Collection artwork IDs now have enhanced original vector revisions under `assets/artwork/enhanced/`. The historical revision `1.0.0` files remain untouched. New gallery sessions use revision `2.0.0`; legacy sessions resolve their stored `1.0.0` revision to the original asset.

## Enhanced content

- Butterfly, Rabbit
- Car, Airplane
- Apple, Banana
- T-Rex, Triceratops
- Geometric Garden, Star
- Flower, Tree

Enhancements use larger closed regions, more organic silhouettes, stronger rounded outlines, simplified details, and Bimo & Bilal brand-compatible outline color. Existing region IDs remain stable per artwork.

## Compatibility design

`ArtworkCatalogEntry.revision` and `BundledContentCatalog.forRevision()` select the correct immutable asset before rendering. `ColoringPlaygroundScreen` persists the selected artwork revision, and My Artwork passes the saved revision back when resuming. This prevents old progress from being applied to enhanced geometry.

Founding Collection v1.0 remains available through `FoundingCollection` and `FoundingCollectionLoader`; the enhanced catalog is a separate current-content revision.

## Acceptance classification

| Criterion | Result | Evidence |
|---|---|---|
| All 12 enhanced artwork revisions | PASS | `phase_04_02_artwork_test.dart` |
| Original assets preserved | PASS | Enhanced files are separate; historical paths unchanged |
| Stable artwork IDs | PASS | Test compares original and enhanced ID sets |
| Stable region metadata | PASS | Region IDs and generated masks validated |
| Closed coloring regions | PASS | Enhanced vector shapes have explicit outlines and region masks |
| Bucket fill compatibility | PASS | Existing fill/region engine regression suite remains green |
| Region-constrained brush compatibility | PASS | Existing constrained brush tests remain green |
| Gallery/Playground model consistency | PASS | Both resolve catalog-selected model revision |
| Existing saved session compatibility | PASS | Revision-aware catalog resolver preserves `1.0.0` sessions |
| Thumbnail model consistency | PASS | Thumbnail receives the same session/model revision |
| Coloring Engine algorithm changes | PASS | No engine algorithm changes |
| Android runtime validation | BLOCKED | No physical Android device/emulator available |

## Verification

- `flutter analyze` — PASS.
- `flutter test` — PASS — 69 tests total.
- `flutter build apk --debug` — PASS: `build/app/outputs/flutter-apk/app-debug.apk`.
- `flutter build web --release` — PASS: `build/web`.
- Web preview — rebuilt and served on port 8083.

## Remaining limitations

The artwork remains vector JSON rather than PNG upload content. A future authoring/backoffice pipeline can produce PNG/region-mask packages, but that is outside Phase 4.2 and no backend was added.
