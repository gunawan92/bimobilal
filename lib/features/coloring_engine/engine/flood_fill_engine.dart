import 'dart:typed_data';
import 'dart:ui';

import '../domain/fill_contracts.dart';

final class FloodFillLimitException implements Exception {
  const FloodFillLimitException(this.message);
  final String message;

  @override
  String toString() => 'FloodFillLimitException: $message';
}

final class RasterFillResult {
  const RasterFillResult({required this.buffer, required this.changedPixels});

  final RasterBuffer buffer;
  final int changedPixels;
}

/// Iterative scanline flood fill. The source is never mutated; a successful
/// result owns a new buffer, so callers cannot silently lose previous data.
final class FloodFillEngine {
  const FloodFillEngine({this.defaultTolerance = 0, this.defaultMaxPixels = 4000000});

  final int defaultTolerance;
  final int defaultMaxPixels;

  RasterFillResult fill({
    required RasterBuffer source,
    required Offset seed,
    required Color replacement,
    int? tolerance,
    int? maxPixels,
  }) {
    final x = seed.dx.floor();
    final y = seed.dy.floor();
    if (!source.contains(x, y)) return RasterFillResult(buffer: source.copy(), changedPixels: 0);
    final limit = maxPixels ?? defaultMaxPixels;
    final target = source.colorAt(x, y);
    final replacementValue = _argb(replacement);
    if (_withinTolerance(target, replacementValue, tolerance ?? defaultTolerance)) {
      return RasterFillResult(buffer: source.copy(), changedPixels: 0);
    }

    final output = source.copy();
    final queued = Uint8List(source.pixels.length);
    final stack = Int32List(source.pixels.length);
    var stackLength = 0;
    stack[stackLength++] = source.index(x, y);
    queued[source.index(x, y)] = 1;
    var changed = 0;
    while (stackLength > 0) {
      final index = stack[--stackLength];
      final px = index % source.width;
      final py = index ~/ source.width;
      if (!_withinTolerance(source.pixels[index], target, tolerance ?? defaultTolerance)) continue;
      var left = px;
      while (left >= 0 && _withinTolerance(output.pixels[source.index(left, py)], target, tolerance ?? defaultTolerance)) {
        final pixel = source.index(left, py);
        output.pixels[pixel] = replacementValue;
        changed++;
        if (changed > limit) throw FloodFillLimitException('Flood fill exceeded maxPixels=$limit; source was not committed.');
        left--;
      }
      var right = px + 1;
      while (right < source.width && _withinTolerance(output.pixels[source.index(right, py)], target, tolerance ?? defaultTolerance)) {
        final pixel = source.index(right, py);
        output.pixels[pixel] = replacementValue;
        changed++;
        if (changed > limit) throw FloodFillLimitException('Flood fill exceeded maxPixels=$limit; source was not committed.');
        right++;
      }
      stackLength = _queueRuns(output, source, target, tolerance ?? defaultTolerance, left + 1, right - 1, py - 1, queued, stack, stackLength);
      stackLength = _queueRuns(output, source, target, tolerance ?? defaultTolerance, left + 1, right - 1, py + 1, queued, stack, stackLength);
    }
    return RasterFillResult(buffer: output, changedPixels: changed);
  }

  int _queueRuns(RasterBuffer output, RasterBuffer source, int target, int tolerance, int left, int right, int y, Uint8List queued, Int32List stack, int stackLength) {
    if (y < 0 || y >= source.height) return stackLength;
    var x = left;
    while (x <= right) {
      final index = source.index(x, y);
      if (queued[index] != 0 || !_withinTolerance(output.pixels[index], target, tolerance)) {
        x++;
        continue;
      }
      while (x <= right && queued[source.index(x, y)] == 0 && _withinTolerance(output.pixels[source.index(x, y)], target, tolerance)) {
        queued[source.index(x, y)] = 1;
        x++;
      }
      if (stackLength >= stack.length) throw const FloodFillLimitException('Flood fill stack exceeded bounded buffer capacity.');
      stack[stackLength++] = source.index(x - 1, y);
    }
    return stackLength;
  }

  bool _withinTolerance(int a, int b, int tolerance) {
    final ar = (a >> 16) & 0xFF;
    final ag = (a >> 8) & 0xFF;
    final ab = a & 0xFF;
    final br = (b >> 16) & 0xFF;
    final bg = (b >> 8) & 0xFF;
    final bb = b & 0xFF;
    return (ar - br).abs() <= tolerance &&
        (ag - bg).abs() <= tolerance &&
        (ab - bb).abs() <= tolerance;
  }

  int _argb(Color color) => color.toARGB32();
}
