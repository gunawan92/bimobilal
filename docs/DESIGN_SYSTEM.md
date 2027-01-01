# Kids Coloring Design System

**Version:** v0.1 Draft  
**Status:** Phase 3.2 Home and navigation foundation

## Direction

The design direction is **Playful Minimalist** for children ages 2–5. Interfaces use soft pastel surfaces, bold visual hierarchy, rounded containers, minimal text, large visual choices, and immediate but gentle feedback. This document defines reusable primitives; it does not define the production Home, Gallery, or full coloring flow.

## Tokens

Tokens live in `lib/design_system/kids_design_tokens.dart`.

| Token group | Values |
|---|---|
| UI canvas/surface | warm canvas, white surface, soft peach surface |
| UI accent | pink primary, teal secondary, yellow accent, green success |
| UI ink | dark purple ink, muted purple secondary text |
| Corner radii | 18 dp small, 24 dp medium, 32 dp large |
| Spacing | 8, 16, 24, 32 dp |
| Minimum target | 64 × 64 logical pixels |
| Base icon | 30 dp, with larger 52 dp artwork-card icon option |

UI tokens are intentionally separate from the 54-color gameplay palette. Gameplay colors are loaded from `assets/palette/kids_palette.json` and must not be substituted for interface status colors without a product decision.

## Theme

`KidsDesignTheme.light()` centralizes Material 3 color scheme, typography, AppBar, Card, button, and chip shapes. All interactive controls use rounded shapes and the 64 dp minimum target. There are no sharp-corner design-system components.

## Components

`lib/design_system/kids_components.dart` provides:

- `KidsOutlineIcon` and `KidsIconButton` for bold, visual icon actions.
- `KidsPrimaryButton` and `KidsSecondaryButton`.
- `KidsArtworkCard` and `KidsCategoryCard`.
- `KidsToolButton` with selected state and semantic label.
- `KidsColorSwatch` and `KidsColorPalette`.

Material outline icon variants are used as the original/appropriately licensed icon source. Containers, hit regions, and selected states use rounded geometry. Child-facing controls provide semantics labels where the visual icon alone is insufficient.

## Gameplay palette

`assets/palette/kids_palette.json` contains exactly 54 original product palette entries in six families of nine colors: Reds, Sunny, Greens, Blues, Purples, and Earth. Each entry has a stable ID, display name, family ID, and six-digit hex color. `KidsPaletteLoader` validates the shape and exact 54-color count.

## Layout and motion

- Portrait smartphone is the baseline.
- Tablet layouts center content within a maximum width and retain generous spacing.
- Cards and controls use wrapping/scrolling rather than dense menus.
- Motion should be short, gentle, and functional: selection feedback, navigation transition, or completion response only.
- No autoplay, timer, confetti loop, or decorative animation is introduced in Phase 3.1.
- Reduced-motion and mute preferences remain product integration work for a later phase.

## Production Home

`HomeScreen` is now the default application entry point. It provides two large visual navigation cards—Play and My Artwork—and a small rounded parent settings entry. Cards use original CustomPainter illustrations, rounded hit regions, and immediate Material tap feedback. Destination screens are temporary placeholders until the corresponding product scopes are approved.

The layout uses a vertical stack for portrait and a two-card row for landscape/tablet widths. Content is centered within a bounded width and remains scrollable when vertical space is limited.

## Debug navigation

`DevelopmentScreen` and `DesignSystemShowcase` are reachable only through the debug-only Development Tools entry. The production Home does not expose engine controls or showcase content in non-debug builds. The existing Engine Development Screen remains available for internal testing and is not part of the child-facing flow.

## Founding Collection gallery

Phase 3.3 adds the permanent bundled Founding Collection v1.0: exactly two original artworks in each of Animals, Vehicles, Fruits, Dinosaurs, Shapes, and Nature. Gallery thumbnails reuse the existing artwork layer painter. Category and artwork IDs are content contracts and must remain stable in future app versions.

## Phase 3.7 QC rules

Phase 3.7 revalidates the same tokens across Home, Category, Gallery, Playground, My Artwork, and Parent Settings. Text buttons inherit the 64 dp minimum target, tool/swatches remain at least 64 dp, and all production cards, controls, and fields use rounded shapes. The Playground keeps the canvas as the dominant surface: controls occupy a compact bottom tray in portrait and a fixed side rail in landscape.

Debug tools are conditionally reachable only under `kDebugMode`; release builds do not expose the Development Tools entry from the production Home screen. No engine or artwork contracts are changed by UI QC.

## Phase 4.1 Bimo & Bilal branding

The application now uses the owner-provided Bimo & Bilal identity. `BrandTokens` in `lib/design_system/brand_tokens.dart` is separate from the gameplay palette, while the existing `KidsDesignTokens` map the shared UI theme to the approved brand colors. `BrandLogo` loads the unchanged `assets/branding/BB.jpg` with aspect-ratio preservation.

Home uses the full logo as its visual welcome. Gallery, Playground, My Artwork, and Parent Settings use a restrained compact brand mark in their headers. Platform launchers use a derived character-focused raster crop, while web icons and splash surfaces use the full official logo. The coloring canvas remains free of decorative branding.
