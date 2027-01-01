# Bimo & Bilal Brand Identity

**Version:** v0.1 Draft  
**Status:** Phase 4.1 approved integration

## Product identity

- Brand: **Bimo & Bilal**
- Product: **Bimo & Bilal — Coloring Book**
- Audience: children ages 2–5
- Official source asset: `assets/branding/BB.jpg`
- Provenance: supplied by the project owner from `C:\Users\windows-10\Documents\Yes Perfect\Konten\Bimo\BB.jpg`

The source logo and character appearance are preserved. The runtime does not redraw, recolor, or modify the characters.

## Brand tokens

| Token | Value | Usage |
|---|---|---|
| Primary | `#80C6DF` | Main brand surfaces and selected states |
| Secondary | `#FFCC55` | Supporting brand surfaces |
| Outline | `#543025` | Brand ink and UI outlines |
| Background | `#FFF3E1` | App background and splash background |
| Accent | `#FFAC75` | Warm highlights and feedback |

These tokens are UI/brand colors. The 54-color gameplay palette remains independent and continues to load from `assets/palette/kids_palette.json`.

## Usage rules

- Full `BB.jpg` is used in Home, splash, About, web favicon/manifest icons, and branded headers.
- A derived character-focused crop from the same source image is used for small Android/iOS launcher icons so the characters remain recognizable at icon size.
- The crop is a raster presentation asset only; it does not alter the source logo or character artwork.
- Branding does not cover or reduce the dominant coloring canvas.
- Rounded controls, bold outline icons, warm background, and large touch targets remain mandatory.

## Platform identity

- Android display name: `Bimo & Bilal — Coloring Book`
- iOS display name: `Bimo & Bilal — Coloring Book`
- Web title and manifest name: `Bimo & Bilal — Coloring Book`
- Android application ID remains `com.kidscoloring.kids_coloring`.
- Existing iOS bundle identifier remains unchanged.

## Restrictions

No proprietary reference APK assets, backend, monetization, audio dependency, Flame, Rive, or engine algorithm changes are introduced by this branding integration.
