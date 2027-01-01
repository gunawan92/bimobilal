import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:kids_coloring/features/coloring_engine/application/artwork_persistence_controller.dart';
import 'package:kids_coloring/features/coloring_engine/application/drawing_session_controller.dart';
import 'package:kids_coloring/features/coloring_engine/data/local_storage_repository.dart';
import 'package:kids_coloring/features/coloring_engine/domain/command_history.dart';
import 'package:kids_coloring/features/coloring_engine/domain/drawing_contracts.dart';
import 'package:kids_coloring/features/coloring_engine/domain/fill_contracts.dart';
import 'package:kids_coloring/features/coloring_engine/engine/flood_fill_engine.dart';
import 'package:kids_coloring/features/coloring_engine/engine/region_mask_engine.dart';

void main() {
  test('reports identical-fixture Phase 1.7 benchmark statistics', () async {
    const warmups = 2;
    const samples = 7;
    const flood = FloodFillEngine();
    for (final size in <int>[512, 1024, 2048]) {
      for (var i = 0; i < warmups; i++) {
        _legacyFill(size);
        flood.fill(source: RasterBuffer(width: size, height: size, pixels: Uint32List(size * size)), seed: Offset(size / 2, size / 2), replacement: const Color(0xFFFFFFFF), maxPixels: size * size);
      }
      final legacy = <double>[];
      final optimized = <double>[];
      for (var i = 0; i < samples; i++) {
        var stopwatch = Stopwatch()..start();
        _legacyFill(size);
        stopwatch.stop();
        legacy.add(stopwatch.elapsedMicroseconds / 1000);
        stopwatch = Stopwatch()..start();
        final result = flood.fill(source: RasterBuffer(width: size, height: size, pixels: Uint32List(size * size)), seed: Offset(size / 2, size / 2), replacement: const Color(0xFFFFFFFF), maxPixels: size * size);
        stopwatch.stop();
        optimized.add(stopwatch.elapsedMicroseconds / 1000);
        expect(result.changedPixels, size * size);
      }
      _report('flood_legacy_${size}x$size', legacy);
      _report('flood_scanline_${size}x$size', optimized);
    }

    final mask = _largeMask(512);
    const regionEngine = RegionMaskEngine();
    final legacyRegionTimes = <double>[];
    final regionTimes = <double>[];
    for (var i = 0; i < samples; i++) {
      var stopwatch = Stopwatch()..start();
      expect(_legacyRegionArea(mask, 1), 512 * 256);
      stopwatch.stop();
      legacyRegionTimes.add(stopwatch.elapsedMicroseconds / 1000);
      stopwatch = Stopwatch()..start();
      final result = regionEngine.fillAt(mask: mask, artworkSize: const Size(512, 512), artworkPoint: const Offset(10, 10), color: const Color(0xFFE53935), current: const RegionColorState(<int, Color>{}));
      stopwatch.stop();
      expect(result.changedPixels, 512 * 256);
      regionTimes.add(stopwatch.elapsedMicroseconds / 1000);
    }
    _report('region_legacy_scan_512x512', legacyRegionTimes);
    _report('region_precomputed_512x512', regionTimes);

    final historyTimes = <double>[];
    for (var i = 0; i < samples; i++) {
      final stopwatch = Stopwatch()..start();
      final history = CommandHistoryManager(maxCommands: 100, maxMemoryBytes: 2 * 1024 * 1024);
      for (var sequence = 1; sequence <= 1000; sequence++) {
        history.record(DrawingCommand(sequence: sequence, kind: DrawingCommandKind.brush, before: DrawingState(), after: DrawingState(drawing: DrawingSnapshot(strokes: const [], activeStrokes: const [], revision: sequence))));
      }
      while (history.canUndo) {
        history.undo();
      }
      while (history.canRedo) {
        history.redo();
      }
      stopwatch.stop();
      historyTimes.add(stopwatch.elapsedMicroseconds / 1000);
      expect(history.memoryBytes, lessThanOrEqualTo(2 * 1024 * 1024));
    }
    _report('history_1000_compacted_undo_redo', historyTimes);

    final brushTimes = <double>[];
    for (var i = 0; i < samples; i++) {
      final drawing = DrawingSessionController();
      final stopwatch = Stopwatch()..start();
      for (var stroke = 0; stroke < 100; stroke++) {
        drawing.pointerDown(stroke, const Offset(1, 1));
        for (var point = 1; point <= 20; point++) {
          drawing.pointerMove(stroke, Offset(1 + point.toDouble(), 1));
        }
        drawing.pointerUp(stroke, const Offset(21, 1));
      }
      stopwatch.stop();
      brushTimes.add(stopwatch.elapsedMicroseconds / 1000);
      drawing.dispose();
    }
    _report('brush_input_100x21_points', brushTimes);

    final persistenceTimes = <double>[];
    for (var i = 0; i < samples; i++) {
      final drawing = DrawingSessionController();
      final persistence = ArtworkPersistenceController(repository: InMemoryLocalStorageRepository(), artworkId: 'benchmark', artworkVersion: 'v1');
      final stopwatch = Stopwatch()..start();
      for (var operation = 0; operation < 20; operation++) {
        await persistence.save(drawing: drawing);
      }
      await persistence.resume(drawing: drawing);
      stopwatch.stop();
      persistenceTimes.add(stopwatch.elapsedMicroseconds / 1000);
      drawing.dispose();
      persistence.dispose();
    }
    _report('memory_save_restore_20', persistenceTimes);
  });
}

int _legacyRegionArea(RegionMask mask, int regionId) {
  var count = 0;
  for (final id in mask.regionIds) {
    if (id == regionId) count++;
  }
  return count;
}

void _report(String name, List<double> values) {
  final sorted = List<double>.from(values)..sort();
  final p95Index = ((sorted.length * 0.95).ceil() - 1).clamp(0, sorted.length - 1);
  // ignore: avoid_print
  print('phase1_7_benchmark name=$name warmups=2 samples=${values.length} median=${sorted[sorted.length ~/ 2].toStringAsFixed(3)}ms p95=${sorted[p95Index].toStringAsFixed(3)}ms max=${sorted.last.toStringAsFixed(3)}ms');
}

RegionMask _largeMask(int size) {
  final ids = Uint16List(size * size);
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      ids[y * size + x] = x < size ~/ 2 ? 1 : 2;
    }
  }
  return RegionMask(width: size, height: size, regionIds: ids, regions: const <int, RegionDefinition>{1: RegionDefinition(id: 1, name: 'left'), 2: RegionDefinition(id: 2, name: 'right')});
}

void _legacyFill(int size) {
  final source = RasterBuffer(width: size, height: size, pixels: Uint32List(size * size));
  final output = source.copy();
  final visited = Uint8List(source.pixels.length);
  final queue = Int32List(source.pixels.length);
  var head = 0;
  var tail = 0;
  queue[tail++] = source.index(size ~/ 2, size ~/ 2);
  visited[queue[0]] = 2;
  while (head < tail) {
    final index = queue[head++];
    if (visited[index] == 1) continue;
    visited[index] = 1;
    final x = index % size;
    final y = index ~/ size;
    output.pixels[index] = 0xFFFFFFFF;
    for (final point in <(int, int)>[(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)]) {
      if (point.$1 < 0 || point.$2 < 0 || point.$1 >= size || point.$2 >= size) continue;
      final neighbor = source.index(point.$1, point.$2);
      if (visited[neighbor] != 0) continue;
      visited[neighbor] = 2;
      queue[tail++] = neighbor;
    }
  }
}
