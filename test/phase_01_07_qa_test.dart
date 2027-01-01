import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:kids_coloring/features/coloring_engine/application/drawing_session_controller.dart';
import 'package:kids_coloring/features/coloring_engine/data/artwork_loader.dart';
import 'package:kids_coloring/features/coloring_engine/domain/drawing_contracts.dart';
import 'package:kids_coloring/features/coloring_engine/domain/fill_contracts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('extended 1000-operation mixed session stays bounded and recoverable', () {
    final mask = RegionMask(width: 8, height: 8, regionIds: Uint16List.fromList(List<int>.filled(64, 1)), regions: const <int, RegionDefinition>{1: RegionDefinition(id: 1, name: 'whole')});
    final controller = DrawingSessionController()..configureRegionMask(mask: mask, artworkSize: const Size(8, 8));
    addTearDown(controller.dispose);
    controller.configureRasterBuffer(RasterBuffer(width: 8, height: 8, pixels: Uint32List(64)));
    for (var operation = 0; operation < 1000; operation++) {
      switch (operation % 4) {
        case 0:
          controller.selectTool(DrawingTool.brush);
          controller.pointerDown(operation, Offset(operation % 8, (operation ~/ 8) % 8));
          controller.pointerUp(operation, Offset((operation + 1) % 8, (operation ~/ 8) % 8));
        case 1:
          controller.selectTool(DrawingTool.eraser);
          controller.pointerDown(operation, const Offset(1, 1));
          controller.pointerMove(operation, const Offset(2, 1));
          controller.pointerUp(operation, const Offset(2, 1));
        case 2:
          controller.selectTool(DrawingTool.fill);
          controller.setFillStrategy(FillStrategy.region);
          controller.updateColor(Color(0xFF000000 | (operation & 0x00FFFFFF)));
          controller.pointerDown(operation, const Offset(1, 1));
        case 3:
          controller.selectTool(DrawingTool.fill);
          controller.setFillStrategy(FillStrategy.raster);
          controller.updateColor(const Color(0xFFFFFFFF));
          controller.pointerDown(operation, const Offset(1, 1));
      }
    }
    expect(controller.snapshot.strokes.length, lessThanOrEqualTo(256));
    expect(controller.snapshot.pointCount, lessThanOrEqualTo(20000));
    expect(controller.history.memoryBytes, lessThanOrEqualTo(8 * 1024 * 1024));
    expect(controller.history.compactionCount, greaterThan(0));
  });

  test('rapid artwork switching stays within bounded model cache', () async {
    final cache = ArtworkResourceCache(maxModels: 2);
    final loader = ArtworkLoader(cache: cache);
    addTearDown(loader.dispose);
    for (var i = 0; i < 20; i++) {
      await loader.load(i.isEven ? 'assets/artwork/geometric.json' : 'assets/artwork/butterfly.json');
    }
    expect(cache.modelCount, lessThanOrEqualTo(2));
  });
}
