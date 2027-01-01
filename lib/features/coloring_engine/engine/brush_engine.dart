import 'dart:math' as math;
import 'dart:ui';

import '../domain/drawing_contracts.dart';

final class BrushEngine {
  BrushEngine({
    BrushSettings? settings,
    this.maxStrokes = 256,
    this.maxTotalPoints = 20000,
  }) : _settings = settings ?? const BrushSettings();

  final int maxStrokes;
  final int maxTotalPoints;
  BrushSettings _settings;
  final List<Stroke> _strokes = <Stroke>[];
  final Map<int, _ActiveStroke> _active = <int, _ActiveStroke>{};
  int _nextStrokeId = 0;
  int _revision = 0;
  bool _disposed = false;

  BrushSettings get settings => _settings;

  void updateSettings(BrushSettings settings) {
    _ensureActive();
    _settings = settings.copyWith(size: settings.size.clamp(1.0, 256.0));
  }

  DrawingSnapshot pointerDown(int pointerId, Offset position) {
    _ensureActive();
    if (_active.length >= 8 || _active.containsKey(pointerId)) return snapshot;
    _active[pointerId] = _ActiveStroke(
      id: 'stroke-${_nextStrokeId++}',
      color: _settings.color,
      size: _settings.size,
      points: <StrokePoint>[StrokePoint(position: position)],
    );
    return _changed();
  }

  DrawingSnapshot pointerMove(int pointerId, Offset position, {bool Function(Offset)? canUsePoint}) {
    _ensureActive();
    final active = _active[pointerId];
    if (active == null) return snapshot;
    final previous = active.points.last.position;
    final distance = (position - previous).distance;
    if (distance == 0) return snapshot;
    final spacing = math.max(active.size * 0.28, 1.0);
    final steps = math.max(1, (distance / spacing).ceil());
    for (var step = 1; step <= steps; step++) {
      final t = step / steps;
      final interpolated = Offset(
        previous.dx + (position.dx - previous.dx) * t,
        previous.dy + (position.dy - previous.dy) * t,
      );
      if (canUsePoint == null || canUsePoint(interpolated)) {
        active.points.add(StrokePoint(position: interpolated));
      }
    }
    _trimActive(active);
    return _changed();
  }

  DrawingSnapshot pointerUp(int pointerId, Offset position, {bool Function(Offset)? canUsePoint}) {
    _ensureActive();
    pointerMove(pointerId, position, canUsePoint: canUsePoint);
    final active = _active.remove(pointerId);
    if (active == null) return snapshot;
    _strokes.add(active.toStroke());
    _trimCompleted();
    return _changed();
  }

  DrawingSnapshot pointerCancel(int pointerId) {
    _ensureActive();
    if (_active.remove(pointerId) == null) return snapshot;
    return _changed();
  }

  DrawingSnapshot get snapshot => DrawingSnapshot(
        strokes: _strokes,
        activeStrokes: _active.values.map((stroke) => stroke.toStroke()).toList(growable: false),
        revision: _revision,
      );

  void replaceCompletedStrokes(List<Stroke> strokes) {
    _ensureActive();
    _strokes
      ..clear()
      ..addAll(strokes.where((stroke) => stroke.tool == DrawingTool.brush));
    _trimCompleted();
    _changed();
  }

  void dispose() {
    if (_disposed) return;
    _active.clear();
    _strokes.clear();
    _disposed = true;
  }

  DrawingSnapshot _changed() {
    _revision++;
    return snapshot;
  }

  void _trimActive(_ActiveStroke active) {
    if (active.points.length > maxTotalPoints) {
      active.points.removeRange(0, active.points.length - maxTotalPoints);
    }
  }

  void _trimCompleted() {
    while (_strokes.length > maxStrokes || _completedPointCount > maxTotalPoints) {
      if (_strokes.isEmpty) break;
      _strokes.removeAt(0);
    }
  }

  int get _completedPointCount => _strokes.fold(0, (sum, stroke) => sum + stroke.points.length);

  void _ensureActive() {
    if (_disposed) throw StateError('BrushEngine has been disposed.');
  }
}

final class _ActiveStroke {
  _ActiveStroke({required this.id, required this.color, required this.size, required this.points});

  final String id;
  final Color color;
  final double size;
  final List<StrokePoint> points;

  Stroke toStroke() => Stroke(
        id: id,
        tool: DrawingTool.brush,
        color: color,
        size: size,
        points: points,
      );
}
