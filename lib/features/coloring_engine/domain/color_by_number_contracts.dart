import 'dart:ui';

import 'fill_contracts.dart';

final class NumberedRegion {
  const NumberedRegion({
    required this.regionId,
    required this.number,
    required this.requiredColorId,
    required this.anchor,
    this.label,
  });

  final int regionId;
  final int number;
  final String requiredColorId;
  final Offset anchor;
  final String? label;
}

final class NumberedPalette {
  const NumberedPalette({required this.colors, this.labels = const {}});

  final Map<String, Color> colors;
  final Map<String, String> labels;

  Color? colorFor(String colorId) => colors[colorId];
}

final class ColoringProgress {
  const ColoringProgress({required this.totalRegions, required this.completedRegionIds});

  final int totalRegions;
  final Set<int> completedRegionIds;

  int get completedRegions => completedRegionIds.length;
  double get percentage => totalRegions == 0 ? 0 : completedRegions / totalRegions * 100;
  bool get isComplete => totalRegions > 0 && completedRegions == totalRegions;
}

final class ColorByNumberSnapshot {
  const ColorByNumberSnapshot({
    required this.regions,
    required this.palette,
    required this.regionColors,
    required this.progress,
    this.selectedColorId,
    this.lastRejectedRegionId,
    this.revision = 0,
  });

  final List<NumberedRegion> regions;
  final NumberedPalette palette;
  final RegionColorState regionColors;
  final ColoringProgress progress;
  final String? selectedColorId;
  final int? lastRejectedRegionId;
  final int revision;
}
