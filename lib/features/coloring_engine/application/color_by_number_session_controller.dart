import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../data/numbered_artwork_loader.dart';
import '../domain/color_by_number_contracts.dart';
import '../domain/fill_contracts.dart';
import '../domain/command_history.dart';
import '../engine/color_by_number_engine.dart';

final class ColorByNumberSessionController extends ChangeNotifier {
  ColorByNumberSessionController({CommandHistoryManager? history}) : _history = history ?? CommandHistoryManager();

  final CommandHistoryManager _history;
  int _operationSequence = 0;
  ColorByNumberEngine? _engine;
  ValueNotifier<ColorByNumberSnapshot>? _snapshotNotifier;

  bool get isConfigured => _engine != null;
  ColorByNumberSnapshot? get snapshot => _snapshotNotifier?.value;
  ValueListenable<ColorByNumberSnapshot>? get snapshotListenable => _snapshotNotifier;
  RegionColorState get regionColors => _engine?.regionColors ?? const RegionColorState(<int, Color>{});
  CommandHistoryManager get history => _history;
  bool get canUndo => _history.canUndo;
  bool get canRedo => _history.canRedo;

  void configure({required NumberedArtworkDefinition definition, required RegionMask mask, required Size artworkSize}) {
    _snapshotNotifier?.dispose();
    _engine = ColorByNumberEngine(mask: mask, artworkSize: artworkSize, regions: definition.regions, palette: definition.palette);
    _snapshotNotifier = ValueNotifier(_engine!.snapshot);
    notifyListeners();
  }

  void selectColor(String colorId) {
    _engine?.selectColor(colorId);
    _publish();
  }

  ColorByNumberResult? tap(Offset artworkPoint) {
    final engine = _engine;
    if (engine == null) return null;
    final before = DrawingState(regionColors: engine.regionColors);
    final result = engine.tap(artworkPoint);
    if (result.accepted) {
      _history.record(DrawingCommand(
        sequence: ++_operationSequence,
        kind: DrawingCommandKind.colorByNumber,
        before: before,
        after: DrawingState(regionColors: engine.regionColors),
      ));
    }
    _publish();
    return result;
  }

  void eraseRegion(int regionId) {
    final before = _engine == null ? null : DrawingState(regionColors: regionColors);
    _engine?.eraseRegion(regionId);
    if (before != null) {
      _history.record(DrawingCommand(
        sequence: ++_operationSequence,
        kind: DrawingCommandKind.eraser,
        before: before,
        after: DrawingState(regionColors: regionColors),
      ));
    }
    _publish();
  }

  void undo() {
    final state = _history.undo();
    if (state != null) {
      _engine?.restoreRegionColors(state.regionColors);
      _publish();
    }
  }

  void redo() {
    final state = _history.redo();
    if (state != null) {
      _engine?.restoreRegionColors(state.regionColors);
      _publish();
    }
  }

  void restoreRegionColors(RegionColorState colors) {
    _engine?.restoreRegionColors(colors);
    _history.clear(state: DrawingState(regionColors: colors));
    _publish();
  }

  @override
  void dispose() {
    _snapshotNotifier?.dispose();
    super.dispose();
  }

  void _publish() {
    final notifier = _snapshotNotifier;
    if (notifier == null || _engine == null) return;
    notifier.value = _engine!.snapshot;
    notifyListeners();
  }
}
