import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import '../domain/artwork_model.dart';
import '../domain/color_by_number_contracts.dart';
import '../domain/drawing_contracts.dart';
import '../domain/fill_contracts.dart';
import 'coordinate_transform.dart';

final class ArtworkLayerPainter extends CustomPainter {
  ArtworkLayerPainter({required this.model, required this.layer, required this.transform, this.regionColors, super.repaint});

  final ArtworkModel model;
  final ArtworkLayer layer;
  final ArtworkCoordinateTransform transform;
  final RegionColorState? regionColors;

  @override
  void paint(Canvas canvas, Size size) {
    if (layer == ArtworkLayer.background) {
      canvas.drawRect(transform.viewport, Paint()..color = model.backgroundColor);
    }
    canvas.save();
    canvas.clipRect(transform.viewport);
    for (final shape in model.shapes.where((shape) => shape.layer == layer)) {
      _paintShape(canvas, shape);
    }
    canvas.restore();
  }

  void _paintShape(Canvas canvas, ArtworkShape shape) {
    final fill = shape.regionId == null ? shape.fill : regionColors?.colorFor(shape.regionId!) ?? shape.fill;
    final paint = Paint()
      ..style = fill == null ? PaintingStyle.stroke : PaintingStyle.fill
      ..color = fill ?? shape.stroke ?? const Color(0x00000000)
      ..strokeWidth = shape.strokeWidth * transform.scale
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final outline = shape.stroke == null ? null : (Paint()
      ..style = PaintingStyle.stroke
      ..color = shape.stroke!
      ..strokeWidth = shape.strokeWidth * transform.scale
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round);
    switch (shape.type) {
      case ArtworkShapeType.circle:
        final center = transform.artworkToScreen(shape.center ?? Offset.zero);
        canvas.drawCircle(center, (shape.radius ?? 0) * transform.scale, paint);
        if (outline != null) canvas.drawCircle(center, (shape.radius ?? 0) * transform.scale, outline);
      case ArtworkShapeType.rect:
        final rect = _transformRect(shape.rect ?? Rect.zero);
        canvas.drawRect(rect, paint);
        if (outline != null) canvas.drawRect(rect, outline);
      case ArtworkShapeType.polygon:
        final path = _path(shape.points);
        canvas.drawPath(path, paint);
        if (outline != null) canvas.drawPath(path, outline);
      case ArtworkShapeType.line:
        final path = _path(shape.points);
        canvas.drawPath(path, outline ?? paint);
    }
  }

  Path _path(List<Offset> points) {
    final path = Path();
    if (points.isEmpty) return path;
    path.moveTo(transform.artworkToScreen(points.first).dx, transform.artworkToScreen(points.first).dy);
    for (final point in points.skip(1)) {
      final screen = transform.artworkToScreen(point);
      path.lineTo(screen.dx, screen.dy);
    }
    if (layer != ArtworkLayer.outline) path.close();
    return path;
  }

  Rect _transformRect(Rect rect) => Rect.fromPoints(
        transform.artworkToScreen(rect.topLeft),
        transform.artworkToScreen(rect.bottomRight),
      );

  @override
  bool shouldRepaint(covariant ArtworkLayerPainter oldDelegate) =>
      oldDelegate.model != model || oldDelegate.layer != layer || oldDelegate.transform != transform ||
      oldDelegate.regionColors != regionColors;
}

final class InteractionOverlayPainter extends CustomPainter {
  InteractionOverlayPainter({required this.transform, required this.touch}) : super(repaint: touch);

  final ArtworkCoordinateTransform transform;
  final ValueListenable<ArtworkTouchState?> touch;

  @override
  void paint(Canvas canvas, Size size) {
    final state = touch.value;
    if (state == null) return;
    final point = state.screenPoint;
    final paint = Paint()
      ..color = state.inBounds ? const Color(0xFF1565C0) : const Color(0xFFC62828)
      ..strokeWidth = 2;
    canvas.drawLine(Offset(point.dx - 12, point.dy), Offset(point.dx + 12, point.dy), paint);
    canvas.drawLine(Offset(point.dx, point.dy - 12), Offset(point.dx, point.dy + 12), paint);
    canvas.drawCircle(point, 6, paint..style = PaintingStyle.stroke);
  }

  @override
  bool shouldRepaint(covariant InteractionOverlayPainter oldDelegate) =>
      oldDelegate.transform != transform;
}

final class DrawingStrokePainter extends CustomPainter {
  DrawingStrokePainter({required this.transform, required this.snapshot}) : super(repaint: snapshot);

  final ArtworkCoordinateTransform transform;
  final ValueListenable<DrawingSnapshot> snapshot;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(transform.viewport);
    final current = snapshot.value;
    for (final stroke in current.strokes) {
      _paintStroke(canvas, stroke);
    }
    for (final stroke in current.activeStrokes) {
      _paintStroke(canvas, stroke);
    }
    canvas.restore();
  }

  void _paintStroke(Canvas canvas, Stroke stroke) {
    final paint = Paint()
      ..color = stroke.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke.size * transform.scale
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (stroke.points.length == 1) {
      final point = transform.artworkToScreen(stroke.points.first.position);
      canvas.drawCircle(point, stroke.size * transform.scale / 2, paint..style = PaintingStyle.fill);
      return;
    }
    final path = Path();
    final first = transform.artworkToScreen(stroke.points.first.position);
    path.moveTo(first.dx, first.dy);
    for (final point in stroke.points.skip(1)) {
      final screen = transform.artworkToScreen(point.position);
      path.lineTo(screen.dx, screen.dy);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant DrawingStrokePainter oldDelegate) =>
      oldDelegate.transform != transform;
}

final class NumberedRegionPainter extends CustomPainter {
  NumberedRegionPainter({required this.transform, required this.snapshot}) : super(repaint: snapshot);

  final ArtworkCoordinateTransform transform;
  final ValueListenable<ColorByNumberSnapshot> snapshot;

  @override
  void paint(Canvas canvas, Size size) {
    for (final region in snapshot.value.regions) {
      if (snapshot.value.progress.completedRegionIds.contains(region.regionId)) continue;
      final center = transform.artworkToScreen(region.anchor);
      final circle = Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.92);
      final ring = Paint()
        ..color = const Color(0xFF6A1B9A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawCircle(center, 14 * transform.scale, circle);
      canvas.drawCircle(center, 14 * transform.scale, ring);
      final text = TextPainter(
        text: TextSpan(text: '${region.number}', style: TextStyle(color: const Color(0xFF4A148C), fontSize: 14 * transform.scale, fontWeight: FontWeight.bold)),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, center - Offset(text.width / 2, text.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant NumberedRegionPainter oldDelegate) => oldDelegate.transform != transform;
}

final class ArtworkTouchState {
  const ArtworkTouchState({required this.screenPoint, required this.artworkPoint, required this.inBounds, this.shapeId});

  final Offset screenPoint;
  final Offset artworkPoint;
  final bool inBounds;
  final String? shapeId;
}
