import 'dart:ui';

enum ArtworkLayer { background, coloring, outline, interaction }

extension ArtworkLayerOrder on ArtworkLayer {
  static const paintOrder = <ArtworkLayer>[
    ArtworkLayer.background,
    ArtworkLayer.coloring,
    ArtworkLayer.outline,
    ArtworkLayer.interaction,
  ];
}

enum ArtworkShapeType { circle, line, polygon, rect }

final class ArtworkModel {
  const ArtworkModel({
    required this.schemaVersion,
    required this.id,
    required this.title,
    required this.size,
    required this.backgroundColor,
    required this.shapes,
  });

  final int schemaVersion;
  final String id;
  final String title;
  final Size size;
  final Color backgroundColor;
  final List<ArtworkShape> shapes;

  ArtworkShape? hitTest(Offset artworkPoint) {
    if (artworkPoint.dx < 0 || artworkPoint.dy < 0 ||
        artworkPoint.dx > size.width || artworkPoint.dy > size.height) {
      return null;
    }
    for (final shape in shapes.reversed) {
      if (shape.layer == ArtworkLayer.interaction) continue;
      if (shape.contains(artworkPoint)) return shape;
    }
    return null;
  }
}

final class ArtworkShape {
  const ArtworkShape({
    required this.id,
    required this.layer,
    required this.type,
    this.rect,
    this.center,
    this.radius,
    this.points = const <Offset>[],
    this.regionId,
    this.fill,
    this.stroke,
    this.strokeWidth = 1,
  });

  final String id;
  final ArtworkLayer layer;
  final ArtworkShapeType type;
  final Rect? rect;
  final Offset? center;
  final double? radius;
  final List<Offset> points;
  final int? regionId;
  final Color? fill;
  final Color? stroke;
  final double strokeWidth;

  bool contains(Offset point) {
    return switch (type) {
      ArtworkShapeType.circle => center != null && radius != null &&
          (point - center!).distance <= radius!,
      ArtworkShapeType.rect => rect?.contains(point) ?? false,
      ArtworkShapeType.polygon => _pointInPolygon(point, points),
      ArtworkShapeType.line => _distanceToPolyline(point, points) <= strokeWidth * 2,
    };
  }

  bool _pointInPolygon(Offset point, List<Offset> polygon) {
    if (polygon.length < 3) return false;
    var inside = false;
    for (var i = 0, j = polygon.length - 1; i < polygon.length; j = i++) {
      final a = polygon[i];
      final b = polygon[j];
      final crosses = ((a.dy > point.dy) != (b.dy > point.dy)) &&
          point.dx < (b.dx - a.dx) * (point.dy - a.dy) / (b.dy - a.dy) + a.dx;
      if (crosses) inside = !inside;
    }
    return inside;
  }

  double _distanceToPolyline(Offset point, List<Offset> line) {
    if (line.length < 2) return double.infinity;
    var minimum = double.infinity;
    for (var i = 1; i < line.length; i++) {
      final start = line[i - 1];
      final end = line[i];
      final segment = end - start;
      final lengthSquared = segment.distanceSquared;
      final t = lengthSquared == 0
          ? 0.0
          : ((point - start).dx * segment.dx +
                  (point - start).dy * segment.dy) /
              lengthSquared;
      final projection = start + segment * t.clamp(0.0, 1.0);
      minimum = minimum < (point - projection).distance
          ? minimum
          : (point - projection).distance;
    }
    return minimum;
  }
}
