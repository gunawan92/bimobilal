import 'dart:ui';

enum DrawingTool { brush, eraser, fill }

enum BrushMode { freehand, regionConstrained }

enum FillStrategy { raster, region }

final class BrushSettings {
  const BrushSettings({this.color = const Color(0xFF1565C0), this.size = 24});

  final Color color;
  final double size;

  BrushSettings copyWith({Color? color, double? size}) => BrushSettings(
        color: color ?? this.color,
        size: size ?? this.size,
      );
}

final class StrokePoint {
  const StrokePoint({required this.position, this.pressure = 1});

  final Offset position;
  final double pressure;
}

final class Stroke {
  Stroke({
    required this.id,
    required this.tool,
    required this.color,
    required this.size,
    required List<StrokePoint> points,
  }) : points = List<StrokePoint>.unmodifiable(points);

  final String id;
  final DrawingTool tool;
  final Color color;
  final double size;
  final List<StrokePoint> points;

  Stroke copyWith({String? id, List<StrokePoint>? points}) => Stroke(
        id: id ?? this.id,
        tool: tool,
        color: color,
        size: size,
        points: points ?? this.points,
      );
}

final class DrawingSnapshot {
  DrawingSnapshot({
    required List<Stroke> strokes,
    required List<Stroke> activeStrokes,
    required this.revision,
  })  : strokes = List<Stroke>.unmodifiable(strokes),
        activeStrokes = List<Stroke>.unmodifiable(activeStrokes);

  final List<Stroke> strokes;
  final List<Stroke> activeStrokes;
  final int revision;

  int get pointCount => strokes.fold(0, (sum, stroke) => sum + stroke.points.length) +
      activeStrokes.fold(0, (sum, stroke) => sum + stroke.points.length);
}
