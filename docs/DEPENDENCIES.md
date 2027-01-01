# Dependency Evaluation

**Version:** v0.1 Draft

| Technology | Decision | Justification |
|---|---|---|
| Flutter/Dart | Required | Cross-platform UI and rendering baseline |
| Riverpod | Proposed | Explicit, testable state boundaries |
| `flutter_riverpod` | Selected: `^3.5.0` | Resolved successfully with Flutter 3.44.9 / Dart 3.12.2; supplies `ProviderScope`, `ConsumerWidget`, and provider wiring without code generation |
| `flutter_lints` | Selected: `^6.0.0` | Static analysis baseline compatible with the installed Flutter toolchain |
| CustomPainter/Canvas | Required baseline | Direct control of coloring composition |
| Flame | Not required initially | No game loop or scene graph is required for the baseline coloring flow |
| Rive | Not required initially | Simple feedback can use Flutter animation primitives |
| Image/codec packages | Evaluate later | Add only for a measured format or performance gap |
| File-based local storage (`dart:io`) | Selected for Phase 1.6 adapter | Atomic temporary-file write/rename and backup recovery satisfy the current session size and offline scope without a package; injected repository abstraction preserves future platform adapters |
| SQLite/database package | Deferred | Not justified before measured query volume, migrations, or multi-record catalog requirements; avoid binary/dependency cost in the current phase |

Any added dependency requires a written justification covering capability gap, license, maintenance, binary size, offline behavior, and fallback plan.

## Phase 1.1 resolution

`flutter pub get` resolved `flutter_riverpod 3.5.0`, `riverpod 3.5.0`, and `flutter_lints 6.0.0`. No Flame, Rive, backend, database, image codec, or code-generation dependency was added. The Riverpod version was selected because its published minimum Dart SDK is 3.12 for the current stable release line, matching the installed Dart 3.12.2 toolchain.

## Phase 1.6 resolution

No dependency was added. The first persistence implementation evaluates file-based storage through `LocalStorageRepository`, `InMemoryLocalStorageRepository`, and `FileLocalStorageRepository`. SQLite was explicitly deferred because the phase stores one bounded session per artwork and does not yet need relational queries. A database may be reconsidered only after measured catalog/progress requirements justify its capability, maintenance, binary-size, and migration costs.

## Phase 3.6 resolution

No dependency was added. Settings use Flutter `ChangeNotifier`, `InheritedNotifier`, Material controls, and the existing repository abstraction. A localization package is not justified for the current two-language, small UI string surface; audio packages are also deferred because original audio assets and playback requirements are not yet available.
