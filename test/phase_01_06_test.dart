import 'dart:typed_data';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import 'package:kids_coloring/features/coloring_engine/application/artwork_persistence_controller.dart';
import 'package:kids_coloring/features/coloring_engine/application/color_by_number_session_controller.dart';
import 'package:kids_coloring/features/coloring_engine/application/drawing_session_controller.dart';
import 'package:kids_coloring/features/coloring_engine/data/local_storage_repository.dart';
import 'package:kids_coloring/features/coloring_engine/data/numbered_artwork_loader.dart';
import 'package:kids_coloring/features/coloring_engine/domain/artwork_session.dart';
import 'package:kids_coloring/features/coloring_engine/domain/color_by_number_contracts.dart';
import 'package:kids_coloring/features/coloring_engine/domain/command_history.dart';
import 'package:kids_coloring/features/coloring_engine/domain/drawing_contracts.dart';
import 'package:kids_coloring/features/coloring_engine/domain/fill_contracts.dart';

RegionMask _mask() => RegionMask(
      width: 4,
      height: 2,
      regionIds: Uint16List.fromList(<int>[1, 1, 2, 2, 1, 1, 2, 2]),
      regions: const <int, RegionDefinition>{
        1: RegionDefinition(id: 1, name: 'left'),
        2: RegionDefinition(id: 2, name: 'right'),
      },
    );

NumberedArtworkDefinition _numberedDefinition() => const NumberedArtworkDefinition(
      artworkId: 'test-art',
      regions: <NumberedRegion>[
        NumberedRegion(regionId: 1, number: 1, requiredColorId: 'red', anchor: Offset(1, 1)),
        NumberedRegion(regionId: 2, number: 2, requiredColorId: 'blue', anchor: Offset(3, 1)),
      ],
      palette: NumberedPalette(colors: <String, Color>{'red': Color(0xFFE53935), 'blue': Color(0xFF1565C0)}),
    );

DrawingSessionController _drawing() => DrawingSessionController()
  ..configureRegionMask(mask: _mask(), artworkSize: const Size(4, 2));

void main() {
  test('undo and redo brush, eraser, region fill, and raster fill', () {
    final controller = _drawing();
    addTearDown(controller.dispose);
    controller.pointerDown(1, const Offset(0, 0));
    controller.pointerUp(1, const Offset(1, 0));
    expect(controller.snapshot.strokes, hasLength(1));
    controller.undo();
    expect(controller.snapshot.strokes, isEmpty);
    controller.redo();
    expect(controller.snapshot.strokes, hasLength(1));

    controller.selectTool(DrawingTool.eraser);
    controller.pointerDown(2, const Offset(0, 0));
    controller.pointerUp(2, const Offset(0, 0));
    expect(controller.canUndo, isTrue);
    controller.undo();
    expect(controller.snapshot.strokes, hasLength(1));

    controller.selectTool(DrawingTool.fill);
    controller.setFillStrategy(FillStrategy.region);
    controller.updateColor(const Color(0xFFE53935));
    controller.pointerDown(3, const Offset(0, 0));
    expect(controller.regionColors.colorFor(1), isNotNull);
    controller.undo();
    expect(controller.regionColors.colors, isEmpty);
    controller.redo();
    expect(controller.regionColors.colorFor(1), isNotNull);

    controller.configureRasterBuffer(RasterBuffer(width: 2, height: 2, pixels: Uint32List.fromList(<int>[0, 0, 0, 0])));
    controller.setFillStrategy(FillStrategy.raster);
    controller.pointerDown(4, const Offset(0, 0));
    expect(controller.rasterBuffer!.pixels[0], const Color(0xFFE53935).toARGB32());
    controller.undo();
    expect(controller.rasterBuffer!.pixels[0], 0);
  });

  test('new operation invalidates redo and history overflow preserves active state', () {
    final controller = _drawing();
    addTearDown(controller.dispose);
    controller.pointerDown(1, const Offset(0, 0));
    controller.pointerUp(1, const Offset(1, 0));
    controller.undo();
    controller.pointerDown(2, const Offset(1, 1));
    controller.pointerUp(2, const Offset(2, 1));
    expect(controller.canRedo, isFalse);

    final history = CommandHistoryManager(maxCommands: 2, maxMemoryBytes: 100000, snapshotInterval: 1);
    for (var index = 1; index <= 4; index++) {
      history.record(DrawingCommand(
        sequence: index,
        kind: DrawingCommandKind.brush,
        before: DrawingState(),
        after: DrawingState(drawing: DrawingSnapshot(strokes: <Stroke>[], activeStrokes: const [], revision: index)),
      ));
    }
    expect(history.undoCount, 2);
    expect(history.compactionCount, 2);
    expect(history.baseState.drawing.revision, 2);
  });

  test('session serialization restores drawing, fills, and raster state', () {
    final original = ArtworkSession(
      schemaVersion: currentSessionSchemaVersion,
      artworkId: 'art',
      artworkVersion: 'v1',
      savedAt: DateTime.utc(2026, 1, 1),
      drawing: DrawingSnapshot(
        strokes: <Stroke>[
          Stroke(id: 's1', tool: DrawingTool.brush, color: const Color(0xFF1565C0), size: 4, points: const [StrokePoint(position: Offset(1, 2))]),
        ],
        activeStrokes: const [],
        revision: 3,
      ),
      regionColors: const RegionColorState(<int, Color>{1: Color(0xFFE53935)}),
      rasterBuffer: RasterBuffer(width: 1, height: 1, pixels: Uint32List.fromList(<int>[0xFF00FF00])),
    );
    final restored = ArtworkSession.decode(original.encode());
    expect(restored.artworkId, 'art');
    expect(restored.drawing.strokes, hasLength(1));
    expect(restored.regionColors.colorFor(1), const Color(0xFFE53935));
    expect(restored.rasterBuffer!.pixels.single, 0xFF00FF00);
  });

  test('persistence restores independent artwork sessions and rejects corruption/version mismatch', () async {
    final repository = InMemoryLocalStorageRepository();
    final first = _drawing();
    final numbered = ColorByNumberSessionController()..configure(definition: _numberedDefinition(), mask: _mask(), artworkSize: const Size(4, 2));
    addTearDown(first.dispose);
    addTearDown(numbered.dispose);
    numbered.selectColor('red');
    numbered.tap(const Offset(0, 0));
    final persistence = ArtworkPersistenceController(repository: repository, artworkId: 'test-art', artworkVersion: 'v1');
    addTearDown(persistence.dispose);
    await persistence.save(drawing: first, numbered: numbered);

    final resumedDrawing = _drawing();
    final resumedNumbered = ColorByNumberSessionController()..configure(definition: _numberedDefinition(), mask: _mask(), artworkSize: const Size(4, 2));
    addTearDown(resumedDrawing.dispose);
    addTearDown(resumedNumbered.dispose);
    expect(await persistence.resume(drawing: resumedDrawing, numbered: resumedNumbered), isTrue);
    expect(resumedNumbered.snapshot!.progress.completedRegions, 1);

    await repository.writeAtomically('artwork_test-art', '{bad');
    expect(await persistence.resume(drawing: resumedDrawing), isFalse);
    expect(persistence.status, AutosaveStatus.failed);
    await repository.writeAtomically('artwork_test-art', '{"schemaVersion":99}');
    expect(await persistence.resume(drawing: resumedDrawing), isFalse);
  });

  test('artwork keys remain independent and file adapter recovers a pending temp write', () async {
    final repository = InMemoryLocalStorageRepository();
    final first = _drawing();
    final second = _drawing();
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    final firstPersistence = ArtworkPersistenceController(repository: repository, artworkId: 'one', artworkVersion: 'v1');
    final secondPersistence = ArtworkPersistenceController(repository: repository, artworkId: 'two', artworkVersion: 'v1');
    addTearDown(firstPersistence.dispose);
    addTearDown(secondPersistence.dispose);
    first.pointerDown(1, const Offset(0, 0));
    first.pointerUp(1, const Offset(1, 0));
    await firstPersistence.save(drawing: first);
    await secondPersistence.save(drawing: second);
    final firstResume = _drawing();
    final secondResume = _drawing();
    addTearDown(firstResume.dispose);
    addTearDown(secondResume.dispose);
    expect(await firstPersistence.resume(drawing: firstResume), isTrue);
    expect(await secondPersistence.resume(drawing: secondResume), isTrue);
    expect(firstResume.snapshot.strokes, hasLength(1));
    expect(secondResume.snapshot.strokes, isEmpty);

    final directory = await Directory.systemTemp.createTemp('kids_coloring_phase_01_06_');
    addTearDown(() => directory.delete(recursive: true));
    final fileRepository = FileLocalStorageRepository(directory);
    await fileRepository.writeAtomically('recovery', 'complete');
    final file = File('${directory.path}${Platform.pathSeparator}recovery.json');
    await file.delete();
    await File('${file.path}.tmp').writeAsString('pending');
    expect(await fileRepository.read('recovery'), 'pending');
  });

  test('records host-only history and persistence timings', () async {
    final stopwatch = Stopwatch()..start();
    final history = CommandHistoryManager(maxCommands: 1000, maxMemoryBytes: 4 * 1024 * 1024);
    for (var index = 1; index <= 100; index++) {
      history.record(DrawingCommand(
        sequence: index,
        kind: DrawingCommandKind.brush,
        before: DrawingState(),
        after: DrawingState(drawing: DrawingSnapshot(strokes: const [], activeStrokes: const [], revision: index)),
      ));
    }
    stopwatch.stop();
    final historyMs = stopwatch.elapsedMicroseconds / 1000;
    final repository = InMemoryLocalStorageRepository();
    final controller = _drawing();
    addTearDown(controller.dispose);
    final persistence = ArtworkPersistenceController(repository: repository, artworkId: 'benchmark', artworkVersion: 'v1');
    addTearDown(persistence.dispose);
    stopwatch
      ..reset()
      ..start();
    for (var index = 0; index < 20; index++) {
      await persistence.save(drawing: controller);
    }
    stopwatch.stop();
    final persistenceMs = stopwatch.elapsedMicroseconds / 1000;
    // ignore: avoid_print
    print('phase1_6_host history100=${historyMs.toStringAsFixed(3)}ms persistence20=${persistenceMs.toStringAsFixed(3)}ms memory=${history.memoryBytes}B');
    expect(history.undoCount, 100);
    expect(persistence.status, AutosaveStatus.saved);
  });

  test('concurrent saves serialize and stale completion cannot overwrite status', () async {
    final repository = InMemoryLocalStorageRepository();
    final controller = _drawing();
    addTearDown(controller.dispose);
    final persistence = ArtworkPersistenceController(repository: repository, artworkId: 'art', artworkVersion: 'v1');
    addTearDown(persistence.dispose);
    final first = persistence.save(drawing: controller);
    controller.pointerDown(1, const Offset(0, 0));
    controller.pointerUp(1, const Offset(1, 0));
    final second = persistence.save(drawing: controller);
    await Future.wait(<Future<void>>[first, second]);
    expect(persistence.status, AutosaveStatus.saved);
    final resumed = _drawing();
    addTearDown(resumed.dispose);
    expect(await persistence.resume(drawing: resumed), isTrue);
    expect(resumed.snapshot.strokes, hasLength(1));
  });
}
