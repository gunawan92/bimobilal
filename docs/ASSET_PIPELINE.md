# Asset Pipeline

**Version:** v0.1 Draft  
**Status:** Proposed

## Ownership rule

All artwork, masks, fonts, audio, animation, and source files must be original or commercially licensed with recorded provenance. Reference APK assets must not be extracted, reused, traced, or redistributed.

## Pack structure

Each pack should have a versioned manifest, artwork ID, preview, line-art/raster layers, optional region mask, palette/number metadata, localized labels, accessibility text, optional audio, and optional animation metadata. Runtime code consumes manifests and IDs, not hardcoded paths.

Phase 1.2 introduces two original development-only JSON fixtures: `assets/artwork/geometric.json` and `assets/artwork/butterfly.json`. They are schema-versioned vector shape metadata with explicit layer, geometry, fill, and outline fields. They are test fixtures, not production content.

Phase 1.4 adds `assets/artwork/butterfly_regions.json`, an original precomputed region-ID mask fixture. It uses run-length encoding for deterministic loading and includes stable region names for the butterfly wings and body. It is a development mask, not a reference-derived asset.

Phase 1.5 adds `assets/artwork/butterfly_numbered.json`, an original development-only numbered metadata fixture. It contains stable region IDs, display numbers, palette IDs/colors, and artwork-space label anchors. It is loaded and validated separately from line art and masks; numbered metadata may not embed geometry or proprietary source assets.

## Animals expansion content

The Animals category now includes an original vector expansion under `assets/artwork/animals/`. It contains one separate artwork for each unique animal requested from the owner references: Giraffe, Hippo, Parrot, Cheetah, Elephant, Monkey, Rhino, Zebra, Lion, Fox, Cat, Dolphin, Horse, Owl, and Wolf. Butterfly and Rabbit remain the two original Founding Collection v1.0 entries; duplicate animals visible in the reference sheets are not duplicated in the catalog.

These assets are simple closed vector regions with explicit outline shapes and stable IDs. They are original product artwork and are not extracted or traced from the supplied reference sheets. `FoundingCollection` remains immutable; `BundledContentCatalog` adds the expansion for the application gallery.

## Phase 4.2 enhanced Founding Collection

Enhanced revisions are stored under `assets/artwork/enhanced/` with revision `2.0.0`. The 12 original files remain unchanged as historical revision `1.0.0` assets. Enhanced files preserve the original artwork IDs and stable region IDs while improving organic silhouettes, outline weight, spacing, and region size for ages 2–5.

The catalog chooses revision `2.0.0` for new gallery sessions. A saved session explicitly carrying revision `1.0.0` resolves to the historical asset, so progress is never silently rendered against a different geometry revision. Masks are generated from the selected model using the existing region-mask contract, and thumbnails use the same selected model as the Playground.

## Validation gates

Validate dimensions, color space, alpha, mask IDs, region bounds, number references, palette references, unique stable IDs, label anchors, file size, license/provenance, localization completeness, and deterministic checksums before packaging.

The current loader validates schema version, identity, title, dimensions, background color, shape type/layer, geometry, and color syntax. Raster image caching is implemented as a disposable resource cache but is not exercised by the vector fixtures.

Region-mask packaging must validate mask dimensions, run totals, region ID declarations, stable IDs, and artwork-coordinate mapping before a pack is accepted.

## Audio and animation

Audio and animation are optional enhancements. Core coloring and completion must remain functional with audio disabled and on low-power devices. Prefer lightweight Flutter animation primitives; evaluate Rive only for authored vector state machines that cannot be represented by simpler primitives.
