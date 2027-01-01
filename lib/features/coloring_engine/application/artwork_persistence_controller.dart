import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/local_storage_repository.dart';
import '../domain/artwork_session.dart';
import 'color_by_number_session_controller.dart';
import 'drawing_session_controller.dart';

enum AutosaveStatus { idle, scheduled, saving, saved, failed, restored }

final class ArtworkPersistenceController extends ChangeNotifier {
  ArtworkPersistenceController({required this.repository, required this.artworkId, required this.artworkVersion, this.debounce = const Duration(milliseconds: 350)});

  final LocalStorageRepository repository;
  final String artworkId;
  final String artworkVersion;
  final Duration debounce;
  Timer? _timer;
  int _saveGeneration = 0;
  AutosaveStatus _status = AutosaveStatus.idle;
  String? _error;
  DateTime? _lastSavedAt;

  AutosaveStatus get status => _status;
  String? get error => _error;
  DateTime? get lastSavedAt => _lastSavedAt;
  String get storageKey => 'artwork_$artworkId';

  void scheduleAutosave({required DrawingSessionController drawing, ColorByNumberSessionController? numbered}) {
    _timer?.cancel();
    _status = AutosaveStatus.scheduled;
    notifyListeners();
    _timer = Timer(debounce, () {
      unawaited(save(drawing: drawing, numbered: numbered));
    });
  }

  Future<void> save({required DrawingSessionController drawing, ColorByNumberSessionController? numbered}) async {
    final token = ++_saveGeneration;
    _status = AutosaveStatus.saving;
    _error = null;
    notifyListeners();
    final drawingSession = drawing.exportSession(artworkId: artworkId, artworkVersion: artworkVersion);
    final regionColors = numbered != null && numbered.regionColors.colors.isNotEmpty ? numbered.regionColors : drawingSession.regionColors;
    final session = ArtworkSession(
      schemaVersion: drawingSession.schemaVersion,
      artworkId: drawingSession.artworkId,
      artworkVersion: drawingSession.artworkVersion,
      savedAt: drawingSession.savedAt,
      drawing: drawingSession.drawing,
      regionColors: regionColors,
      rasterBuffer: drawingSession.rasterBuffer,
    );
    try {
      await repository.writeAtomically(storageKey, session.encode());
      if (token != _saveGeneration) return;
      _lastSavedAt = session.savedAt;
      _status = AutosaveStatus.saved;
      notifyListeners();
    } on Object catch (error) {
      if (token != _saveGeneration) return;
      _status = AutosaveStatus.failed;
      _error = error.toString();
      notifyListeners();
    }
  }

  Future<bool> resume({required DrawingSessionController drawing, ColorByNumberSessionController? numbered}) async {
    final raw = await repository.read(storageKey);
    if (raw == null) return false;
    try {
      final session = ArtworkSession.decode(raw);
      if (session.artworkId != artworkId || session.artworkVersion != artworkVersion) {
        throw const SessionFormatException('Artwork version is incompatible with the current content.');
      }
      drawing.restoreSession(session);
      numbered?.restoreRegionColors(session.regionColors);
      _status = AutosaveStatus.restored;
      _error = null;
      notifyListeners();
      return true;
    } on Object catch (error) {
      _status = AutosaveStatus.failed;
      _error = error.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> clear() async {
    _timer?.cancel();
    ++_saveGeneration;
    await repository.delete(storageKey);
    _status = AutosaveStatus.idle;
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    ++_saveGeneration;
    super.dispose();
  }
}
