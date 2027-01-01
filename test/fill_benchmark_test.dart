import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:kids_coloring/features/coloring_engine/domain/fill_contracts.dart';
import 'package:kids_coloring/features/coloring_engine/engine/flood_fill_engine.dart';

void main() {
  test('records raster fill measurements for required buffer sizes', () {
    const engine = FloodFillEngine();
    for (final size in [512, 1024, 2048]) {
      final pixels = Uint32List(size * size);
      final source = RasterBuffer(width: size, height: size, pixels: pixels);
      final stopwatch = Stopwatch()..start();
      final result = engine.fill(
        source: source,
        seed: Offset(size / 2, size / 2),
        replacement: const Color(0xFFFFFFFF),
        maxPixels: size * size,
      );
      stopwatch.stop();
      // ignore: avoid_print
      print('raster_fill size=${size}x$size changed=${result.changedPixels} elapsedMs=${stopwatch.elapsedMicroseconds / 1000}');
      expect(result.changedPixels, size * size);
    }
  });
}
