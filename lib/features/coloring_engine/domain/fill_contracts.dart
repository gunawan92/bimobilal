import 'dart:typed_data';
import 'dart:ui';

import 'drawing_contracts.dart';

final class RasterBuffer {
  RasterBuffer({required this.width, required this.height, required Uint32List pixels})
      : pixels = Uint32List.fromList(pixels) {
    if (width <= 0 || height <= 0 || this.pixels.length != width * height) {
      throw ArgumentError('RasterBuffer dimensions and pixel count must agree.');
    }
  }

  final int width;
  final int height;
  final Uint32List pixels;

  int index(int x, int y) => y * width + x;

  bool contains(int x, int y) => x >= 0 && y >= 0 && x < width && y < height;

  int colorAt(int x, int y) => pixels[index(x, y)];

  RasterBuffer copy() => RasterBuffer(width: width, height: height, pixels: pixels);
}

final class RegionDefinition {
  const RegionDefinition({required this.id, required this.name});

  final int id;
  final String name;
}

final class RegionMask {
  RegionMask({
    required this.width,
    required this.height,
    required Uint16List regionIds,
    required Map<int, RegionDefinition> regions,
  })  : regionIds = Uint16List.fromList(regionIds),
        regions = Map<int, RegionDefinition>.unmodifiable(regions),
        regionAreas = _computeAreas(regionIds) {
    if (width <= 0 || height <= 0 || this.regionIds.length != width * height) {
      throw ArgumentError('Region mask dimensions and ID count must agree.');
    }
  }

  final int width;
  final int height;
  final Uint16List regionIds;
  final Map<int, RegionDefinition> regions;
  final Map<int, int> regionAreas;

  int areaFor(int regionId) => regionAreas[regionId] ?? 0;

  int regionAtPixel(int x, int y) {
    if (x < 0 || y < 0 || x >= width || y >= height) return 0;
    return regionIds[y * width + x];
  }

  int regionAtArtwork(Offset point, Size artworkSize) {
    if (point.dx < 0 || point.dy < 0 || point.dx >= artworkSize.width || point.dy >= artworkSize.height) return 0;
    final x = (point.dx / artworkSize.width * width).floor().clamp(0, width - 1);
    final y = (point.dy / artworkSize.height * height).floor().clamp(0, height - 1);
    return regionAtPixel(x, y);
  }

  static Map<int, int> _computeAreas(Uint16List ids) {
    final areas = <int, int>{};
    for (final id in ids) {
      if (id != 0) areas[id] = (areas[id] ?? 0) + 1;
    }
    return Map<int, int>.unmodifiable(areas);
  }
}

final class RegionColorState {
  const RegionColorState(this.colors);

  final Map<int, Color> colors;

  Color? colorFor(int regionId) => colors[regionId];

  RegionColorState withColor(int regionId, Color color) => RegionColorState(
        Map<int, Color>.unmodifiable({...colors, regionId: color}),
      );

  RegionColorState withoutColor(int regionId) => RegionColorState(
        Map<int, Color>.unmodifiable({...colors}..remove(regionId)),
      );
}

final class FillOperation {
  const FillOperation({
    required this.sequence,
    required this.strategy,
    required this.color,
    required this.changedPixels,
    this.regionId,
  });

  final int sequence;
  final FillStrategy strategy;
  final Color color;
  final int changedPixels;
  final int? regionId;
}
