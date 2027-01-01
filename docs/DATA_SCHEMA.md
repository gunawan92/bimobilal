# Data Schema

**Version:** v0.1 Draft  
**Status:** Proposed

## Local entities

| Entity | Key fields |
|---|---|
| `ArtworkMeta` | `artworkId`, `packId`, `schemaVersion`, `canvasSize`, `mode`, `assetRefs` |
| `RegionMeta` | `regionId`, `maskRef`, `number`, `requiredColorId`, `anchor` |
| `NumberedPalette` | `colorId`, `color`, optional localized `label` |
| `ColoringProgress` | `artworkId`, `status`, `updatedAt`, `completion`, `checkpointRef` |
| `ArtworkSession` | `schemaVersion`, `artworkId`, `artworkVersion`, `savedAt`, `drawing`, `regionColors`, optional `raster` |
| `ArtworkProgress` | `schemaVersion`, `artworkId`, `artworkVersion`, `completedRegionIds`, `savedAt` |
| `StrokeCommand` | `sessionId`, `tool`, `color`, `width`, `points`, `timestamp` |
| `PackManifest` | `packId`, `version`, `artworkRefs`, `licenseRefs`, `checksum` |

## Storage rules

Use a versioned local repository with atomic writes, schema migrations, corruption detection, and debounced checkpoints. Large raster buffers should not be serialized on every pointer event; store compact commands or checkpoints according to measured memory and restore time.

Phase 1.6 uses schema version `1`. `ArtworkSession.encode/decode` validates the version, artwork identity, field types, stroke tools, raster dimensions, and base64 pixel payload. Unsupported versions and malformed data are rejected without replacing the active session. The file adapter writes a temporary file and renames it into place, retaining a backup/recovery path; the in-memory adapter provides deterministic platform-independent tests. SQLite is not used.

## Data flow

```mermaid
erDiagram
  PACK ||--o{ ARTWORK : contains
  ARTWORK ||--o{ REGION : defines
  ARTWORK ||--o{ PROGRESS : tracks
  PROGRESS ||--o{ COMMAND : checkpoints
```

This is a conceptual schema, not an implementation commitment.

## Phase 1.6 command and persistence state

`DrawingCommand` is an in-memory history record, not a persistence format. A saved session stores the compact current state required to resume; history stacks are intentionally not serialized. On resume, history starts from the restored checkpoint so old commands cannot reference incompatible artwork versions.

## Phase 1.5 in-memory contracts

`NumberedRegion` and `NumberedPalette` are immutable runtime contracts loaded from a content asset. `ColoringProgress` stores the set of completed stable region IDs and derives `completedRegions`, `totalRegions`, percentage, and completion state. The current phase does not persist these values; persistence remains a later phase with versioned migration and atomic writes.

## Phase 3.6 application preferences

`AppPreferences` is a separate versioned record stored under `app_preferences`:

```json
{"schemaVersion":1,"language":"english","musicEnabled":true,"soundEffectsEnabled":true}
```

Unknown or malformed preference records fall back to safe defaults and never affect artwork sessions. Preferences are independent from `ArtworkSession`, and web memory storage is preview-only rather than durable persistence.
