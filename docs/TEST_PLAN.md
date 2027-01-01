# Test Plan

**Version:** v0.1 Draft

## Test layers

1. Unit tests for coordinate transforms, masks, fill boundaries, command history, schema migration, and progress calculations.
2. Golden/render tests for deterministic composition, viewport scaling, alpha, and texture ordering.
3. Widget tests for navigation, tool selection, accessibility labels, and recovery states.
4. Integration tests for pack loading, offline launch, persistence, and restart recovery.
5. Performance tests for frame time, decode latency, memory, large masks, long strokes, and rapid input.

## Negative cases

Malformed manifests, missing assets, invalid masks, mismatched dimensions, corrupted progress, unsupported schema versions, empty palettes, extreme brush sizes, out-of-bounds points, rapid undo/redo, interrupted writes, audio unavailable, and low-memory pressure.

## Acceptance gate

No Phase 1 implementation is accepted until the architecture is approved, original content provenance is recorded, and baseline performance budgets are measured on representative Android devices.
