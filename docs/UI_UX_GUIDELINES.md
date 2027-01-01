# UI/UX Guidelines

**Version:** v0.1 Draft

## Phase 3.1 direction

Target ages are 2–5 years. The visual direction is **Playful Minimalist**: soft pastel surfaces, bold visual icons, rounded geometry, short labels, and one clear choice at a time. The centralized implementation is documented in `DESIGN_SYSTEM.md`.

- Use large touch targets, simple verbs/icons, forgiving hit regions, and clear selected-tool states.
- Keep navigation shallow: library → artwork → coloring → completion.
- Provide undo, reset confirmation, and recovery after interruption.
- Never require audio to understand success; use visual and haptic alternatives where available.
- Avoid pressure, timers, ads, unsafe external links, and accidental purchases in the child flow.
- Keep parent/settings controls separated behind an intentional adult gate to be designed in Phase 1.
- Support portrait baseline first while keeping layout constraints adaptable for tablets and iOS.
- Respect reduced motion, mute, contrast, and localization settings.

## Interaction tokens

- Every interactive component has a minimum 64 × 64 logical-pixel target.
- Use rounded containers with 18–32 dp radii; avoid sharp corners.
- Prefer visual navigation, icons, color, and simple verbs over paragraphs or nested menus.
- Keep selected states obvious through color, outline, and/or check marks; do not rely on color alone when semantic state matters.
- UI theme colors remain separate from artwork/gameplay palette colors.
- Use gentle feedback only for an action result; do not add distracting continuous animation.

## Phase 3.4 gameplay surface

- Keep the artwork canvas as the dominant surface and place controls in a compact rounded tray.
- Use visual tool labels and large hit areas for Brush, Fill, Erase, Undo, and Redo.
- Keep the quick palette visible; reveal the complete 54-color palette only on request.
- Region-constrained brush and region fill are the forgiving defaults; freehand remains an engine capability for later internal/product exposure.
- Save automatically when drawing changes and save before leaving the Playground.
- Never expose engine diagnostics, memory values, or technical persistence status in the child flow.

## Phase 3.2 navigation

- Home is the default child-facing entry point.
- Play and My Artwork are the primary choices and use large visual cards with minimal labels.
- Parent settings use a small rounded lock entry and remain visually separate from the child flow.
- Temporary destinations must communicate their scope without exposing unfinished engine controls.
- Development and showcase screens are debug-only navigation and must not be treated as production product surfaces.

## Phase 3.6 settings and localization

- Parent settings are protected by a short randomized arithmetic gate and reset when the protected screen is left.
- Settings use the same rounded cards and minimum 64 × 64 interaction targets as the child-facing UI.
- English and Indonesian are supported for the application shell and settings; language changes are immediately visible.
- Music and sound-effect switches describe preferences only until original audio assets and playback are implemented.
- About information identifies the application version and Founding Collection v1.0 without collecting personal data.

## Phase 3.7 integration QC

- Audit every production route as one visual system: shared pastel tokens, rounded surfaces, bold outline icons, consistent spacing, and 64 dp minimum interactive targets.
- Keep the Playground canvas visually dominant and preserve safe-area padding around the control tray or landscape rail.
- Verify child journeys remain shallow and reversible: Home → Category → Artwork → Coloring → My Artwork or Home.
- Treat live browser screenshots as visual smoke evidence only; Android lifecycle, heap, and frame profiling require a real Android target.

## Phase 4.1 brand integration

- Use the official Bimo & Bilal logo without redrawing or changing the characters.
- Apply the warm brand background and chocolate-brown outline consistently across application chrome.
- Keep the full logo in welcome, splash, About, and web contexts; use only the derived small launcher crop where icon legibility requires it.
- Keep brand decoration outside the coloring canvas so coloring remains the dominant child activity.
