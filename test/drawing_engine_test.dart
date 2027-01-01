import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:kids_coloring/features/coloring_engine/application/drawing_session_controller.dart';
import 'package:kids_coloring/features/coloring_engine/domain/drawing_contracts.dart';
import 'package:kids_coloring/features/coloring_engine/domain/fill_contracts.dart';
import 'package:kids_coloring/features/coloring_engine/engine/brush_engine.dart';
import 'package:kids_coloring/features/coloring_engine/engine/eraser_engine.dart';

void main() {
  test('brush interpolates fast pointer movement and preserves settings', () {
    final engine = BrushEngine(
      settings: const BrushSettings(color: Color(0xFFE53935), size: 20),
    );

    engine.pointerDown(1, const Offset(10, 10));
    final snapshot = engine.pointerUp(1, const Offset(110, 10));

    expect(snapshot.strokes, hasLength(1));
    expect(snapshot.strokes.single.points.length, greaterThan(2));
    expect(snapshot.strokes.single.color, const Color(0xFFE53935));
    expect(snapshot.strokes.single.size, 20);
    engine.dispose();
  });

  test('single tap creates a one-point brush mark', () {
    final engine = BrushEngine();
    engine.pointerDown(1, const Offset(40, 40));
    final snapshot = engine.pointerUp(1, const Offset(40, 40));

    expect(snapshot.strokes.single.points, hasLength(1));
    engine.dispose();
  });

  test('multiple pointers and cancellation are isolated', () {
    final engine = BrushEngine();
    engine.pointerDown(1, const Offset(10, 10));
    engine.pointerDown(2, const Offset(90, 90));
    engine.pointerMove(1, const Offset(20, 20));
    engine.pointerCancel(2);
    final snapshot = engine.pointerUp(1, const Offset(30, 30));

    expect(snapshot.strokes, hasLength(1));
    expect(snapshot.activeStrokes, isEmpty);
    engine.dispose();
  });

  test('eraser splits brush strokes without changing original stroke data', () {
    final original = Stroke(
      id: 'line',
      tool: DrawingTool.brush,
      color: const Color(0xFF1565C0),
      size: 10,
      points: const [
        StrokePoint(position: Offset(0, 0)),
        StrokePoint(position: Offset(50, 0)),
        StrokePoint(position: Offset(100, 0)),
      ],
    );
    final erased = const EraserEngine().eraseAt(
      strokes: [original],
      position: const Offset(50, 0),
      size: 10,
    );

    expect(original.points, hasLength(3));
    expect(erased, hasLength(2));
    expect(erased.every((stroke) => stroke.tool == DrawingTool.brush), true);
  });

  test('controller supports tool changes, color/size changes, and disposal', () {
    final controller = DrawingSessionController();
    controller.updateColor(const Color(0xFF2E7D32));
    controller.updateSize(40);
    controller.selectTool(DrawingTool.eraser);
    expect(controller.settings.color, const Color(0xFF2E7D32));
    expect(controller.settings.size, 40);
    expect(controller.tool, DrawingTool.eraser);

    controller.dispose();
    expect(() => controller.updateSize(10), throwsStateError);
  });

  test('point budget remains bounded', () {
    final engine = BrushEngine(maxTotalPoints: 10, maxStrokes: 2);
    for (var index = 0; index < 4; index++) {
      engine.pointerDown(index, Offset(index * 10, 0));
      engine.pointerUp(index, Offset(index * 10 + 100, 0));
    }

    expect(engine.snapshot.strokes.length, lessThanOrEqualTo(2));
    expect(engine.snapshot.pointCount, lessThanOrEqualTo(10));
    engine.dispose();
  });

  test('region-constrained brush and eraser preserve region boundaries and fill state', () {
    final controller = DrawingSessionController();
    final mask = RegionMask(
      width: 2,
      height: 1,
      regionIds: Uint16List.fromList(<int>[1, 2]),
      regions: const {
        1: RegionDefinition(id: 1, name: 'left'),
        2: RegionDefinition(id: 2, name: 'right'),
      },
    );
    controller.configureRegionMask(mask: mask, artworkSize: const Size(100, 50));
    controller.setBrushMode(BrushMode.regionConstrained);
    controller.pointerDown(1, const Offset(10, 25));
    controller.pointerMove(1, const Offset(90, 25));
    controller.pointerUp(1, const Offset(90, 25));

    expect(controller.snapshot.strokes.single.points.every((point) => point.position.dx < 50), true);

    controller.updateColor(const Color(0xFFE53935));
    controller.setFillStrategy(FillStrategy.region);
    controller.selectTool(DrawingTool.fill);
    controller.pointerDown(2, const Offset(10, 25));
    expect(controller.regionColors.colorFor(1), const Color(0xFFE53935));

    controller.selectTool(DrawingTool.eraser);
    controller.pointerDown(3, const Offset(10, 25));
    controller.pointerUp(3, const Offset(10, 25));
    expect(controller.regionColors.colorFor(1), isNull);
    expect(controller.fillOperations, hasLength(1));
    controller.dispose();
  });
}
