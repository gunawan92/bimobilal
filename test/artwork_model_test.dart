import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:kids_coloring/features/coloring_engine/domain/artwork_model.dart';

void main() {
  test('hit detection finds shapes and rejects out-of-bounds points', () {
    const shape = ArtworkShape(
      id: 'circle',
      layer: ArtworkLayer.coloring,
      type: ArtworkShapeType.circle,
      center: Offset(50, 50),
      radius: 20,
    );
    const model = ArtworkModel(
      schemaVersion: 1,
      id: 'test',
      title: 'Test',
      size: Size(100, 100),
      backgroundColor: Color(0xFFFFFFFF),
      shapes: [shape],
    );

    expect(model.hitTest(const Offset(50, 50))?.id, 'circle');
    expect(model.hitTest(const Offset(90, 90)), isNull);
    expect(model.hitTest(const Offset(-1, 50)), isNull);
  });

  test('layer order is background, coloring, outline, interaction', () {
    expect(ArtworkLayerOrder.paintOrder, const [
      ArtworkLayer.background,
      ArtworkLayer.coloring,
      ArtworkLayer.outline,
      ArtworkLayer.interaction,
    ]);
  });
}
