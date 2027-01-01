# Owner UAT Checklist — Phase 3

**Version:** v0.1 Draft  
**Preview:** `http://localhost:8083`

Use the web preview for visual/content checks. Mark Android-specific items only after testing on a physical Android device or emulator.

## Child flow

- [x] Home opens with Play and My Artwork visual choices.
- [x] Play opens the six-category screen.
- [x] Each category contains exactly two artworks.
- [x] Artwork opens in the Coloring Playground.
- [ ] Owner manually checks drawing, fill, eraser, undo, redo, and palette on every artwork.
- [ ] Owner checks portrait and landscape on target devices.
- [x] Done feedback is visible.
- [x] Back/leave preserves the local session through existing autosave.

## My Artwork

- [x] Empty state is illustrated and friendly.
- [x] Saved sessions are listed from local storage.
- [x] Saved thumbnails use actual session colors/strokes.
- [x] Resume returns to the selected artwork.
- [x] Delete confirmation removes only saved progress.
- [x] Bundled artwork remains available after deletion.

## Parent settings

- [x] Parent settings require an arithmetic gate.
- [x] Wrong answers are rejected.
- [x] Leaving settings resets the unlocked state.
- [x] English and Bahasa Indonesia can be selected.
- [x] Music and sound-effect switches are visible as inactive preferences.
- [x] About/version and Founding Collection information are visible after unlocking.

## Platform and lifecycle

- [x] Web preview rebuilt on port 8083.
- [ ] Test background → foreground on Android.
- [ ] Test process kill → restart recovery on Android.
- [ ] Test rapid artwork switching on Android.
- [ ] Capture Android frame/heap/input profiling.
- [ ] Decide and implement original audio playback assets.

## Acceptance summary

The host and browser checks are ready for owner review. Android-specific items remain open and must not be treated as passed from web or host test results.
