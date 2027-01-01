# Phase 01 — APK Fingerprint

**Version:** v0.1 Draft  
**Reference:** `C:\REA\Research\BimiBoo\test.apk`  
**Research mode:** read-only static inspection

## Evidence ledger

| Finding | Classification | Evidence / limitation |
|---|---|---|
| Target is an APK archive named `test.apk`. | VERIFIED | REA `ev_3da69009c3a6e58d1a5ee5a61903918b6929a274d84903fbd7e0a0630d15857f`; SHA-256 `5cae8387389833b7d7b5c3ff74d7592db86b525f790c7f6618d7c84f08fd5194`. |
| ZIP inventory is complete within the central directory: 1,583 file occurrences, 1,572 nodes, 1,582 edges, zero integrity contradictions. | VERIFIED | REA summary linked to parent `ev_da87f179bc84c25f88a6357268d6224102a19af9224968a4a0408d05f784b7d5`; inventory `ev_11b6cbaa755d26912251272201836cfeed92103fd5e94cfb0252f4c3678ff9a6`. |
| `AndroidManifest.xml`, `classes.dex`, and `resources.arsc` are present and hash-verified in the inventory. | VERIFIED | REA inventory view `ev_034c1e2edf73b5c00a1a8fe471a228d0dd061099d5a474bc347c88885d12c056`. |
| No Flutter AOT payload was detected; no `lib/*/libapp.so` was found by the Flutter detector. | VERIFIED | REA `ev_82eb0c2d625aa5a74c39bad9534b1fd6ee6925d8dab9de5f29c519d1e4411bc2`, complete coverage, `flutter_detected=false`. |
| The package name, version, SDK declarations, permissions, and component graph are known from the APK. | UNRESOLVED | JADX Android provider unavailable: `REA_JADX_MCP_JAR` is not configured. No package metadata is guessed. |
| The archive is likely organized around a game/content runtime because it contains a large `assets/` tree and native libraries. | HYPOTHESIS | Supplementary read-only ZIP listing found 1,487 `assets/*` entries, 6 native libraries, 58 `res/*` entries, and 1 DEX. This is not proof of runtime technology. |

## Provider boundary

REA artifact inventory does not execute the APK, decode gameplay semantics, verify signatures, or establish runtime behavior. APK signing-block bytes and ZIP comments are outside the central-directory occurrence inventory. Static evidence must not be treated as observation of navigation, rendering, storage, or network behavior.

## Next probes

When a caller-supplied JADX MCP JAR is available, inspect the manifest and focused classes. If runtime observation is authorized and a controlled Android device is available, record navigation, input, storage, audio, and offline scenarios separately from static evidence.
