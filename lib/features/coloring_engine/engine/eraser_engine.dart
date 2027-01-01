import 'dart:ui';

import '../domain/drawing_contracts.dart';

final class EraserEngine {
  const EraserEngine();

  List<Stroke> eraseAt({
    required List<Stroke> strokes,
    required Offset position,
    required double size,
  }) {
    final radius = size.clamp(1.0, 256.0) / 2;
    final result = <Stroke>[];
    for (final stroke in strokes) {
      if (stroke.tool != DrawingTool.brush) {
        result.add(stroke);
        continue;
      }
      final segments = <List<StrokePoint>>[];
      var current = <StrokePoint>[];
      for (final point in stroke.points) {
        final keep = (point.position - position).distance > radius + stroke.size / 2;
        if (keep) {
          current.add(point);
        } else if (current.isNotEmpty) {
          segments.add(current);
          current = <StrokePoint>[];
        }
      }
      if (current.isNotEmpty) segments.add(current);
      for (var index = 0; index < segments.length; index++) {
        result.add(stroke.copyWith(id: '${stroke.id}-segment-$index', points: segments[index]));
      }
    }
    return List<Stroke>.unmodifiable(result);
  }
}
