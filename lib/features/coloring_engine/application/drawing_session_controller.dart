import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../domain/drawing_contracts.dart';
import '../domain/fill_contracts.dart';
import '../domain/artwork_session.dart';
import '../domain/command_history.dart';
import '../engine/brush_engine.dart';
import '../engine/eraser_engine.dart';
import '../engine/flood_fill_engine.dart';
import '../engine/region_mask_engine.dart';

final class DrawingSessionController extends ChangeNotifier {
  DrawingSessionController({BrushSettings settings = const BrushSettings(), CommandHistoryManager? history})
      : _settings = settings,
        _brush = BrushEngine(settings: settings),
        _history = history ?? CommandHistoryManager();

  final BrushEngine _brush;
  final EraserEngine _eraser = const EraserEngine();
  final FloodFillEngine _floodFill = const FloodFillEngine();
  final RegionMaskEngine _regionFill = const RegionMaskEngine();
  final CommandHistoryManager _history;
  final ValueNotifier<DrawingSnapshot> _snapshotNotifier = ValueNotifier<DrawingSnapshot>(
    DrawingSnapshot(strokes: const [], activeStrokes: const [], revision: 0),
  );
  final Map<int, DrawingTool> _pointerTools = <int, DrawingTool>{};
  final Map<int, int> _pointerRegions = <int, int>{};
  final Map<int, DrawingState> _pointerBeforeStates = <int, DrawingState>{};
  final List<FillOperation> _fillOperations = <FillOperation>[];
  BrushSettings _settings;
  DrawingTool _tool = DrawingTool.brush;
  BrushMode _brushMode = BrushMode.freehand;
  FillStrategy _fillStrategy = FillStrategy.region;
  RegionMask? _regionMask;
  Size? _artworkSize;
  RasterBuffer? _rasterBuffer;
  RasterBuffer? _rasterOriginal;
  RegionColorState _regionColors = const RegionColorState(<int, Color>{});
  String? _lastFillError;
  int _operationSequence = 0;
  bool _disposed = false;

  DrawingTool get tool => _tool;
  BrushSettings get settings => _settings;
  BrushMode get brushMode => _brushMode;
  FillStrategy get fillStrategy => _fillStrategy;
  RegionColorState get regionColors => _regionColors;
  RasterBuffer? get rasterBuffer => _rasterBuffer;
  List<FillOperation> get fillOperations => List<FillOperation>.unmodifiable(_fillOperations);
  String? get lastFillError => _lastFillError;
  bool get hasRegionMask => _regionMask != null;
  DrawingSnapshot get snapshot => _snapshotNotifier.value;
  ValueListenable<DrawingSnapshot> get snapshotListenable => _snapshotNotifier;
  CommandHistoryManager get history => _history;
  bool get canUndo => _history.canUndo;
  bool get canRedo => _history.canRedo;

  void selectTool(DrawingTool tool) {
    _ensureActive();
    _tool = tool;
    notifyListeners();
  }

  void setBrushMode(BrushMode mode) {
    _ensureActive();
    _brushMode = mode;
    notifyListeners();
  }

  void setFillStrategy(FillStrategy strategy) {
    _ensureActive();
    _fillStrategy = strategy;
    notifyListeners();
  }

  void configureRegionMask({required RegionMask mask, required Size artworkSize}) {
    _ensureActive();
    if (identical(_regionMask, mask) && _artworkSize == artworkSize) return;
    _regionMask = mask;
    _artworkSize = artworkSize;
    notifyListeners();
  }

  void configureRasterBuffer(RasterBuffer buffer) {
    _ensureActive();
    _rasterBuffer = buffer;
    _rasterOriginal = buffer.copy();
    notifyListeners();
  }

  void clearFillError() {
    _lastFillError = null;
    notifyListeners();
  }

  void updateColor(Color color) {
    _ensureActive();
    _settings = _settings.copyWith(color: color);
    _brush.updateSettings(_settings);
    notifyListeners();
  }

  void updateSize(double size) {
    _ensureActive();
    _settings = _settings.copyWith(size: size.clamp(1.0, 256.0));
    _brush.updateSettings(_settings);
    notifyListeners();
  }

  void pointerDown(int pointerId, Offset artworkPoint) {
    _ensureActive();
    _pointerTools[pointerId] = _tool;
    _pointerBeforeStates[pointerId] = _captureState();
    if (_tool == DrawingTool.brush) {
      final regionId = _brushRegionAt(artworkPoint);
      _pointerRegions[pointerId] = regionId;
      if (_brushMode == BrushMode.regionConstrained && regionId == 0) return;
      _publish(_brush.pointerDown(pointerId, artworkPoint));
    } else if (_tool == DrawingTool.fill) {
      _applyFill(artworkPoint);
    }
  }

  void pointerMove(int pointerId, Offset artworkPoint) {
    _ensureActive();
    final tool = _pointerTools[pointerId];
    if (tool == DrawingTool.brush) {
      final regionId = _pointerRegions[pointerId];
      final canUsePoint = _brushMode == BrushMode.regionConstrained && regionId != null && _regionMask != null && _artworkSize != null
          ? (point) => _regionFill.isInRegion(
                mask: _regionMask!,
                artworkSize: _artworkSize!,
                artworkPoint: point,
                regionId: regionId,
              )
          : null;
      _publish(_brush.pointerMove(pointerId, artworkPoint, canUsePoint: canUsePoint));
    } else if (tool == DrawingTool.eraser) {
      _erase(artworkPoint);
    }
  }

  void pointerUp(int pointerId, Offset artworkPoint) {
    _ensureActive();
    final regionId = _pointerRegions[pointerId];
    final tool = _pointerTools.remove(pointerId);
    final before = _pointerBeforeStates.remove(pointerId);
    _pointerRegions.remove(pointerId);
    if (tool == DrawingTool.brush) {
      final canUsePoint = _brushMode == BrushMode.regionConstrained && regionId != null && _regionMask != null && _artworkSize != null
          ? (point) => _regionFill.isInRegion(
                mask: _regionMask!,
                artworkSize: _artworkSize!,
                artworkPoint: point,
                regionId: regionId,
              )
          : null;
      _publish(_brush.pointerUp(pointerId, artworkPoint, canUsePoint: canUsePoint));
      if (before != null) _recordCommand(DrawingCommandKind.brush, before);
    } else if (tool == DrawingTool.eraser) {
      _erase(artworkPoint);
      if (before != null) _recordCommand(DrawingCommandKind.eraser, before);
    }
  }

  void pointerCancel(int pointerId) {
    _ensureActive();
    final tool = _pointerTools.remove(pointerId);
    _pointerBeforeStates.remove(pointerId);
    _pointerRegions.remove(pointerId);
    if (tool == DrawingTool.brush) _publish(_brush.pointerCancel(pointerId));
  }

  @override
  void dispose() {
    if (_disposed) return;
    _pointerTools.clear();
    _pointerRegions.clear();
    _pointerBeforeStates.clear();
    _brush.dispose();
    _snapshotNotifier.dispose();
    _disposed = true;
    super.dispose();
  }

  void _erase(Offset artworkPoint) {
    var changed = false;
    final before = snapshot.strokes;
    final erased = _eraser.eraseAt(
      strokes: snapshot.strokes,
      position: artworkPoint,
      size: _settings.size,
    );
    _brush.replaceCompletedStrokes(erased);
    changed = erased.length != before.length ||
        erased.asMap().entries.any((entry) => entry.value.points.length != before[entry.key].points.length);
    final mask = _regionMask;
    final artworkSize = _artworkSize;
    if (mask != null && artworkSize != null) {
      final regionId = mask.regionAtArtwork(artworkPoint, artworkSize);
      if (regionId != 0 && _regionColors.colorFor(regionId) != null) {
        _regionColors = _regionColors.withoutColor(regionId);
        changed = true;
      }
    }
    if (_eraseRaster(artworkPoint)) changed = true;
    if (changed) _publish(_brush.snapshot);
  }

  bool _eraseRaster(Offset artworkPoint) {
    final buffer = _rasterBuffer;
    final original = _rasterOriginal;
    final artworkSize = _artworkSize;
    if (buffer == null || original == null || artworkSize == null) return false;
    final centerX = (artworkPoint.dx / artworkSize.width * buffer.width).floor();
    final centerY = (artworkPoint.dy / artworkSize.height * buffer.height).floor();
    final radius = (_settings.size / artworkSize.width * buffer.width / 2).ceil();
    var changed = false;
    for (var y = centerY - radius; y <= centerY + radius; y++) {
      for (var x = centerX - radius; x <= centerX + radius; x++) {
        if (!buffer.contains(x, y)) continue;
        final dx = x - centerX;
        final dy = y - centerY;
        if (dx * dx + dy * dy > radius * radius) continue;
        final index = buffer.index(x, y);
        if (buffer.pixels[index] != original.pixels[index]) {
          buffer.pixels[index] = original.pixels[index];
          changed = true;
        }
      }
    }
    return changed;
  }

  void _applyFill(Offset artworkPoint) {
    final before = _captureState();
    try {
      if (_fillStrategy == FillStrategy.region) {
        final mask = _regionMask;
        final artworkSize = _artworkSize;
        if (mask == null || artworkSize == null) {
          throw StateError('Region fill requires a configured region mask.');
        }
        final result = _regionFill.fillAt(
          mask: mask,
          artworkSize: artworkSize,
          artworkPoint: artworkPoint,
          color: _settings.color,
          current: _regionColors,
        );
        _regionColors = result.colors;
        _recordFill(FillOperation(
          sequence: ++_operationSequence,
          strategy: FillStrategy.region,
          color: _settings.color,
          regionId: result.regionId == 0 ? null : result.regionId,
          changedPixels: result.changedPixels,
        ));
        _recordCommand(DrawingCommandKind.regionFill, before);
      } else {
        final buffer = _rasterBuffer;
        if (buffer == null) throw StateError('Raster fill requires a configured raster buffer.');
        final result = _floodFill.fill(
          source: buffer,
          seed: artworkPoint,
          replacement: _settings.color,
        );
        _rasterBuffer = result.buffer;
        _recordFill(FillOperation(
          sequence: ++_operationSequence,
          strategy: FillStrategy.raster,
          color: _settings.color,
          changedPixels: result.changedPixels,
        ));
        _recordCommand(DrawingCommandKind.rasterFill, before);
      }
      _lastFillError = null;
      notifyListeners();
    } on Object catch (error) {
      _lastFillError = error.toString();
      notifyListeners();
    }
  }

  int _brushRegionAt(Offset point) {
    if (_regionMask == null || _artworkSize == null) return 0;
    return _regionMask!.regionAtArtwork(point, _artworkSize!);
  }

  void _recordFill(FillOperation operation) {
    _fillOperations.add(operation);
  }

  DrawingState exportState() => _captureState();

  ArtworkSession exportSession({required String artworkId, required String artworkVersion}) => ArtworkSession(
        schemaVersion: currentSessionSchemaVersion,
        artworkId: artworkId,
        artworkVersion: artworkVersion,
        savedAt: DateTime.now().toUtc(),
        drawing: snapshot,
        regionColors: _regionColors,
        rasterBuffer: _rasterBuffer,
      );

  void restoreSession(ArtworkSession session) {
    _restoreState(DrawingState(drawing: session.drawing, regionColors: session.regionColors, rasterBuffer: session.rasterBuffer));
    _history.clear(state: _captureState());
  }

  void undo() {
    final state = _history.undo();
    if (state != null) _restoreState(state);
  }

  void redo() {
    final state = _history.redo();
    if (state != null) _restoreState(state);
  }

  void resetArtwork() {
    _brush.replaceCompletedStrokes(const []);
    _regionColors = const RegionColorState(<int, Color>{});
    _rasterBuffer = _rasterOriginal?.copy();
    _fillOperations.clear();
    _operationSequence = 0;
    _history.clear(state: _captureState());
    _publish(_brush.snapshot);
  }

  void _recordCommand(DrawingCommandKind kind, DrawingState before) {
    final after = _captureState();
    if (!_hasChanged(before, after)) return;
    _history.record(DrawingCommand(sequence: ++_operationSequence, kind: kind, before: before, after: after));
  }

  DrawingState _captureState() => DrawingState(drawing: snapshot, regionColors: _regionColors, rasterBuffer: _rasterBuffer);

  void _restoreState(DrawingState state) {
    _brush.replaceCompletedStrokes(state.drawing.strokes);
    _regionColors = state.regionColors;
    _rasterBuffer = state.rasterBuffer?.copy();
    _snapshotNotifier.value = DrawingSnapshot(strokes: state.drawing.strokes, activeStrokes: const [], revision: snapshot.revision + 1);
    notifyListeners();
  }

  bool _hasChanged(DrawingState before, DrawingState after) {
    if (before.drawing.strokes.length != after.drawing.strokes.length || before.regionColors.colors.length != after.regionColors.colors.length) return true;
    if (before.drawing.pointCount != after.drawing.pointCount) return true;
    if (before.regionColors.colors.entries.any((entry) => after.regionColors.colorFor(entry.key) != entry.value)) return true;
    final beforeRaster = before.rasterBuffer;
    final afterRaster = after.rasterBuffer;
    if (beforeRaster?.width != afterRaster?.width || beforeRaster?.height != afterRaster?.height) return true;
    if (beforeRaster != null && afterRaster != null) {
      for (var index = 0; index < beforeRaster.pixels.length; index++) {
        if (beforeRaster.pixels[index] != afterRaster.pixels[index]) return true;
      }
    }
    return false;
  }

  void _publish(DrawingSnapshot next) {
    _snapshotNotifier.value = next;
    notifyListeners();
  }

  void _ensureActive() {
    if (_disposed) throw StateError('DrawingSessionController has been disposed.');
  }
}
