import 'dart:ui';

import 'drawing_contracts.dart';
import 'fill_contracts.dart';

enum DrawingCommandKind { brush, eraser, rasterFill, regionFill, colorByNumber }

final class DrawingState {
  DrawingState({
    DrawingSnapshot? drawing,
    this.regionColors = const RegionColorState(<int, Color>{}),
    RasterBuffer? rasterBuffer,
  }) : drawing = drawing ?? DrawingSnapshot(strokes: const [], activeStrokes: const [], revision: 0),
       rasterBuffer = rasterBuffer?.copy();

  final DrawingSnapshot drawing;
  final RegionColorState regionColors;
  final RasterBuffer? rasterBuffer;

  int get memoryBytes {
    final strokeBytes = drawing.strokes.fold<int>(0, (sum, stroke) => sum + 48 + stroke.points.length * 24);
    final rasterBytes = rasterBuffer == null ? 0 : rasterBuffer!.pixels.length * 4;
    return strokeBytes + regionColors.colors.length * 16 + rasterBytes;
  }
}

final class DrawingCommand {
  const DrawingCommand({
    required this.sequence,
    required this.kind,
    required this.before,
    required this.after,
    this.label,
  });

  final int sequence;
  final DrawingCommandKind kind;
  final DrawingState before;
  final DrawingState after;
  final String? label;

  int get memoryBytes => before.memoryBytes + after.memoryBytes + 64;
}

final class CommandHistoryManager {
  CommandHistoryManager({this.maxCommands = 100, this.maxMemoryBytes = 8 * 1024 * 1024, this.snapshotInterval = 20})
      : assert(maxCommands > 0),
        assert(maxMemoryBytes > 0),
        assert(snapshotInterval > 0);

  final int maxCommands;
  final int maxMemoryBytes;
  final int snapshotInterval;
  final List<DrawingCommand> _undo = <DrawingCommand>[];
  final List<DrawingCommand> _redo = <DrawingCommand>[];
  DrawingState _baseState = DrawingState();
  int _memoryBytes = 0;
  int _compactionCount = 0;
  int _generation = 0;

  bool get canUndo => _undo.isNotEmpty;
  bool get canRedo => _redo.isNotEmpty;
  int get undoCount => _undo.length;
  int get redoCount => _redo.length;
  int get memoryBytes => _memoryBytes;
  int get compactionCount => _compactionCount;
  DrawingState get baseState => _baseState;

  bool record(DrawingCommand command) {
    if (_undo.isNotEmpty && command.sequence <= _undo.last.sequence) return false;
    _redo.clear();
    _undo.add(command);
    _memoryBytes += command.memoryBytes;
    _trimIfNeeded();
    return true;
  }

  DrawingState? undo() {
    if (_undo.isEmpty) return null;
    final command = _undo.removeLast();
    _memoryBytes -= command.memoryBytes;
    _redo.add(command);
    return command.before;
  }

  DrawingState? redo() {
    if (_redo.isEmpty) return null;
    final command = _redo.removeLast();
    _undo.add(command);
    _memoryBytes += command.memoryBytes;
    _trimIfNeeded();
    return command.after;
  }

  void clear({DrawingState? state}) {
    _undo.clear();
    _redo.clear();
    _memoryBytes = 0;
    _baseState = state ?? DrawingState();
    _generation++;
  }

  int beginAsyncOperation() => ++_generation;

  bool acceptAsyncResult(int token) => token == _generation;

  void invalidateAsyncResults() => _generation++;

  void _trimIfNeeded() {
    while (_undo.length > maxCommands || _memoryBytes > maxMemoryBytes) {
      final removed = _undo.removeAt(0);
      _memoryBytes -= removed.memoryBytes;
      _baseState = removed.after;
      _compactionCount++;
    }
  }
}
