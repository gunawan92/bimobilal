import 'dart:ui';

import '../domain/drawing_contracts.dart';
import '../domain/fill_contracts.dart';

final class RegionFillResult {
  const RegionFillResult({required this.regionId, required this.colors, required this.changedPixels});

  final int regionId;
  final RegionColorState colors;
  final int changedPixels;
}

final class RegionMaskEngine {
  const RegionMaskEngine();

  RegionFillResult fillAt({
    required RegionMask mask,
    required Size artworkSize,
    required Offset artworkPoint,
    required Color color,
    required RegionColorState current,
  }) {
    final regionId = mask.regionAtArtwork(artworkPoint, artworkSize);
    if (regionId == 0 || !mask.regions.containsKey(regionId)) {
      return RegionFillResult(regionId: 0, colors: current, changedPixels: 0);
    }
    final changed = current.colorFor(regionId) == color ? 0 : mask.areaFor(regionId);
    return RegionFillResult(
      regionId: regionId,
      colors: current.withColor(regionId, color),
      changedPixels: changed,
    );
  }

  bool isInRegion({
    required RegionMask mask,
    required Size artworkSize,
    required Offset artworkPoint,
    required int regionId,
  }) => mask.regionAtArtwork(artworkPoint, artworkSize) == regionId;

  List<StrokePoint> constrainPoints({
    required RegionMask mask,
    required Size artworkSize,
    required List<StrokePoint> points,
    required int regionId,
  }) => List<StrokePoint>.unmodifiable(
        points.where((point) => isInRegion(
              mask: mask,
              artworkSize: artworkSize,
              artworkPoint: point.position,
              regionId: regionId,
            )),
      );

}
