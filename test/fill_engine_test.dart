import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:kids_coloring/features/coloring_engine/domain/fill_contracts.dart';
import 'package:kids_coloring/features/coloring_engine/domain/drawing_contracts.dart';
import 'package:kids_coloring/features/coloring_engine/engine/flood_fill_engine.dart';
import 'package:kids_coloring/features/coloring_engine/engine/region_mask_engine.dart';

void main() {
  test('iterative raster fill respects a closed boundary', () {
    final pixels = Uint32List.fromList(<int>[
      0xFFFFFFFF, 0xFFFFFFFF, 0xFFFFFFFF, 0xFFFFFFFF, 0xFFFFFFFF,
      0xFFFFFFFF, 0xFF000000, 0xFF000000, 0xFF000000, 0xFFFFFFFF,
      0xFFFFFFFF, 0xFF000000, 0xFFFFFFFF, 0xFF000000, 0xFFFFFFFF,
      0xFFFFFFFF, 0xFF000000, 0xFF000000, 0xFF000000, 0xFFFFFFFF,
      0xFFFFFFFF, 0xFFFFFFFF, 0xFFFFFFFF, 0xFFFFFFFF, 0xFFFFFFFF,
    ]);
    final source = RasterBuffer(width: 5, height: 5, pixels: pixels);
    final result = const FloodFillEngine().fill(
      source: source,
      seed: const Offset(2, 2),
      replacement: const Color(0xFFFF0000),
    );

    expect(result.changedPixels, 1);
    expect(result.buffer.colorAt(2, 2), 0xFFFF0000);
    expect(source.colorAt(2, 2), 0xFFFFFFFF);
  });

  test('open boundary fills the connected exterior and tolerance is configurable', () {
    final pixels = Uint32List.fromList(List<int>.filled(9, 0xFFFFFFFF));
    pixels[4] = 0xFFFEFEFE;
    final result = const FloodFillEngine().fill(
      source: RasterBuffer(width: 3, height: 3, pixels: pixels),
      seed: const Offset(0, 0),
      replacement: const Color(0xFF00FF00),
      tolerance: 2,
    );

    expect(result.changedPixels, 9);
  });

  test('invalid and out-of-bounds fills do not mutate source', () {
    final source = RasterBuffer(width: 2, height: 2, pixels: Uint32List.fromList(List<int>.filled(4, 1)));
    final result = const FloodFillEngine().fill(
      source: source,
      seed: const Offset(-1, 0),
      replacement: const Color(0xFFFFFFFF),
    );
    expect(result.changedPixels, 0);
    expect(result.buffer.pixels, source.pixels);
  });

  test('region mask identifies stable adjacent regions and repeated coloring is deterministic', () {
    final mask = RegionMask(
      width: 4,
      height: 2,
      regionIds: Uint16List.fromList(<int>[1, 1, 2, 2, 1, 1, 2, 2]),
      regions: const {
        1: RegionDefinition(id: 1, name: 'left'),
        2: RegionDefinition(id: 2, name: 'right'),
      },
    );
    const engine = RegionMaskEngine();
    final first = engine.fillAt(
      mask: mask,
      artworkSize: const Size(400, 200),
      artworkPoint: const Offset(50, 50),
      color: const Color(0xFFFF0000),
      current: const RegionColorState({}),
    );
    final repeated = engine.fillAt(
      mask: mask,
      artworkSize: const Size(400, 200),
      artworkPoint: const Offset(50, 50),
      color: const Color(0xFFFF0000),
      current: first.colors,
    );

    expect(first.regionId, 1);
    expect(first.changedPixels, 4);
    expect(repeated.changedPixels, 0);
    expect(mask.regionAtArtwork(const Offset(350, 50), const Size(400, 200)), 2);
    expect(mask.regionAtArtwork(const Offset(-1, 50), const Size(400, 200)), 0);
  });

  test('region-constrained points cannot cross into adjacent region', () {
    final mask = RegionMask(
      width: 4,
      height: 1,
      regionIds: Uint16List.fromList(<int>[1, 1, 2, 2]),
      regions: const {1: RegionDefinition(id: 1, name: 'left')},
    );
    const points = [
      StrokePoint(position: Offset(10, 50)),
      StrokePoint(position: Offset(150, 50)),
      StrokePoint(position: Offset(350, 50)),
    ];
    final constrained = const RegionMaskEngine().constrainPoints(
      mask: mask,
      artworkSize: const Size(400, 100),
      points: points,
      regionId: 1,
    );

    expect(constrained, hasLength(2));
    expect(constrained.every((point) => point.position.dx < 200), true);
  });

  test('fill limit fails explicitly without silently committing partial pixels', () {
    final source = RasterBuffer(width: 4, height: 4, pixels: Uint32List.fromList(List<int>.filled(16, 1)));

    expect(
      () => const FloodFillEngine().fill(
        source: source,
        seed: const Offset(0, 0),
        replacement: const Color(0xFFFFFFFF),
        maxPixels: 3,
      ),
      throwsA(isA<FloodFillLimitException>()),
    );
    expect(source.pixels.every((pixel) => pixel == 1), true);
  });
}
