# Phase 1.5 Report — Color by Number Engine

**Version:** v0.1 Draft  
**Workspace:** `C:\rea\kids_coloring`  
**Status:** Complete; Android runtime unavailable

## 1. Delivered scope

- Added immutable `NumberedRegion`, `NumberedPalette`, `ColoringProgress`, and snapshot contracts.
- Added `ColorByNumberEngine` with stable region IDs, palette validation, matching-color validation, invalid-region handling, and no-mutation rejection for incorrect colors.
- Delegated numbered fills to `RegionMaskEngine`; numbered mode does not use raster flood fill.
- Added completion percentage and a completion-transition flag that is false for repeated completed taps.
- Added `eraseRegion` so progress recalculates when mutable numbered color state is removed.
- Added `NumberedArtworkLoader` with malformed metadata and palette-reference validation at engine construction.
- Added original `butterfly_numbered.json` development fixture.
- Added independent number overlay painter. Unfinished regions show numbers; successful regions hide their numbers.
- Integrated a Numbers mode and palette controls into the internal development screen.
- Preserved existing freehand, brush, eraser, raster fill, region fill, and region-constrained brush controls.

Excluded as required: persistence, undo/redo, backend, Flame, Rive, monetization, and production UI.

## 2. Architecture

```text
numbered metadata asset
        |
NumberedArtworkLoader -> NumberedRegion + NumberedPalette
        |
ColorByNumberSessionController -> ColorByNumberEngine
        |                              |
  overlay snapshot                 RegionMaskEngine
        |                              |
  NumberedRegionPainter        immutable mask + mutable color state
```

The engine contains no artwork filename, geometry, widget, or product content. UI integration is limited to the session controller, palette controls, pointer routing, and CustomPainter overlay.

## 3. Testing

Added tests for incorrect selections, state immutability on rejection, matching fills, shared palette colors, invalid coordinates, repeated taps, completion percentage, completion transition behavior, eraser progress recalculation, valid fixture loading, and malformed numbered metadata. Existing Phase 1.1–1.4 tests remain in the suite.

## 4. Verification

| Command | Result |
|---|---|
| `flutter analyze` | PASS — no issues found |
| `flutter test` | PASS — 29 tests passed |
| `flutter build apk --debug` | PASS — APK generated |
| Android runtime interaction | BLOCKED — no AVD or physical Android device |

The debug APK is generated at `build/app/outputs/flutter-apk/app-debug.apk`. No Android interaction claim is made; only build and automated tests were verified.

## 5. Performance and memory notes

Numbered fills use precomputed region IDs and avoid raster traversal. The Phase 1.4 host algorithm benchmark remains the relevant raster concern. A Phase 1.5 test run also recorded host-only raster timings of 44.861 ms, 152.333 ms, and 595.674 ms for 512×512, 1024×1024, and 2048×2048 buffers; these are not device rendering measurements. The concern is recorded in `DECISION_LOG.md` for Phase 1.7 profiling and isolate/chunking evaluation.

## 6. Dependency and provenance status

No dependency was added. The numbered fixture is original development content and is not derived from the reference APK. Existing research evidence and prior reports remain preserved.

## 7. Phase 1.6 readiness

Ready for the next approved scope after review. Before production content or persistence, Phase 1.7 should measure raster work on representative Android hardware, validate large-mask memory behavior, and decide whether background execution or chunking is required.

Stop after Phase 1.5.

Final benchmark note: the latest `flutter test` run recorded 32.770 ms, 130.479 ms, and 528.850 ms for 512×512, 1024×1024, and 2048×2048 raster buffers. These host-only algorithm timings supersede the earlier run values for this report.
