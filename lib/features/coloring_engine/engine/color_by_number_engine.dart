// The engine stores validated constructor inputs in private fields to keep
// content immutable from callers.
// ignore_for_file: prefer_initializing_formals

import 'dart:ui';

import '../domain/color_by_number_contracts.dart';
import '../domain/fill_contracts.dart';
import 'region_mask_engine.dart';

enum ColorByNumberResultCode { accepted, noColorSelected, invalidRegion, incorrectColor, alreadyCompleted }

final class ColorByNumberResult {
  const ColorByNumberResult({
    required this.code,
    required this.progress,
    this.regionId,
    this.completionTransition = false,
    this.changedPixels = 0,
  });

  final ColorByNumberResultCode code;
  final ColoringProgress progress;
  final int? regionId;
  final bool completionTransition;
  final int changedPixels;

  bool get accepted => code == ColorByNumberResultCode.accepted;
}

final class ColorByNumberEngine {
  ColorByNumberEngine({
    required RegionMask mask,
    required Size artworkSize,
    required List<NumberedRegion> regions,
    required NumberedPalette palette,
    RegionMaskEngine? regionMaskEngine,
  })  : _mask = mask,
        _artworkSize = artworkSize,
        _regions = List<NumberedRegion>.unmodifiable(regions),
        _palette = palette,
        _regionFill = regionMaskEngine ?? const RegionMaskEngine() {
    final ids = <int>{};
    for (final region in _regions) {
      if (region.regionId <= 0 || !ids.add(region.regionId)) {
        throw const FormatException('Numbered region IDs must be unique positive integers.');
      }
      if (_mask.regions[region.regionId] == null || _palette.colorFor(region.requiredColorId) == null) {
        throw const FormatException('Numbered region metadata references an unknown mask or palette ID.');
      }
    }
  }

  final RegionMask _mask;
  final Size _artworkSize;
  final List<NumberedRegion> _regions;
  final NumberedPalette _palette;
  final RegionMaskEngine _regionFill;
  RegionColorState _regionColors = const RegionColorState(<int, Color>{});
  String? _selectedColorId;
  int? _lastRejectedRegionId;
  int _revision = 0;
  bool _wasComplete = false;

  List<NumberedRegion> get regions => _regions;
  NumberedPalette get palette => _palette;
  RegionColorState get regionColors => _regionColors;
  String? get selectedColorId => _selectedColorId;

  void restoreRegionColors(RegionColorState colors) {
    for (final regionId in colors.colors.keys) {
      if (_regions.every((region) => region.regionId != regionId)) {
        throw ArgumentError('Unknown numbered region: $regionId');
      }
    }
    _regionColors = RegionColorState(Map<int, Color>.unmodifiable(colors.colors));
    _wasComplete = progress.isComplete;
    _lastRejectedRegionId = null;
  }

  ColoringProgress get progress => ColoringProgress(
        totalRegions: _regions.length,
        completedRegionIds: _regions
            .where((region) => _regionColors.colorFor(region.regionId) != null)
            .map((region) => region.regionId)
            .toSet(),
      );

  ColorByNumberSnapshot get snapshot => ColorByNumberSnapshot(
        regions: _regions,
        palette: _palette,
        regionColors: _regionColors,
        progress: progress,
        selectedColorId: _selectedColorId,
        lastRejectedRegionId: _lastRejectedRegionId,
        revision: _revision,
      );

  void selectColor(String colorId) {
    if (_palette.colorFor(colorId) == null) throw ArgumentError('Unknown palette color: $colorId');
    _selectedColorId = colorId;
    _lastRejectedRegionId = null;
    _revision++;
  }

  ColorByNumberResult tap(Offset artworkPoint) {
    final before = progress;
    final regionId = _mask.regionAtArtwork(artworkPoint, _artworkSize);
    final numbered = _regions.where((region) => region.regionId == regionId).firstOrNull;
    if (_selectedColorId == null) return ColorByNumberResult(code: ColorByNumberResultCode.noColorSelected, progress: before, regionId: regionId);
    if (numbered == null) return ColorByNumberResult(code: ColorByNumberResultCode.invalidRegion, progress: before, regionId: regionId);
    if (_regionColors.colorFor(regionId) != null) return ColorByNumberResult(code: ColorByNumberResultCode.alreadyCompleted, progress: before, regionId: regionId);
    if (_selectedColorId != numbered.requiredColorId) {
      _lastRejectedRegionId = regionId;
      _revision++;
      return ColorByNumberResult(code: ColorByNumberResultCode.incorrectColor, progress: before, regionId: regionId);
    }
    final result = _regionFill.fillAt(
      mask: _mask,
      artworkSize: _artworkSize,
      artworkPoint: artworkPoint,
      color: _palette.colorFor(_selectedColorId!)!,
      current: _regionColors,
    );
    _regionColors = result.colors;
    _lastRejectedRegionId = null;
    _revision++;
    final after = progress;
    final transition = !_wasComplete && after.isComplete;
    _wasComplete = after.isComplete;
    return ColorByNumberResult(
      code: ColorByNumberResultCode.accepted,
      progress: after,
      regionId: regionId,
      completionTransition: transition,
      changedPixels: result.changedPixels,
    );
  }

  void eraseRegion(int regionId) {
    if (_regions.every((region) => region.regionId != regionId)) return;
    _regionColors = _regionColors.withoutColor(regionId);
    _wasComplete = progress.isComplete;
    _revision++;
  }
}
