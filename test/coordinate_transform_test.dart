import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:kids_coloring/features/coloring_engine/rendering/coordinate_transform.dart';

void main() {
  test('contain transform preserves aspect ratio and round trips points', () {
    final transform = ArtworkCoordinateTransform.contain(
      artworkSize: const Size(1000, 700),
      viewportSize: const Size(400, 400),
    );

    expect(transform.viewport, const Rect.fromLTWH(0, 60, 400, 280));
    const artworkPoint = Offset(250, 350);
    expect(transform.screenToArtwork(transform.artworkToScreen(artworkPoint)), artworkPoint);
  });

  test('screen bounds and artwork bounds are explicit', () {
    final transform = ArtworkCoordinateTransform.contain(
      artworkSize: const Size(1000, 700),
      viewportSize: const Size(400, 400),
    );

    expect(transform.containsScreenPoint(const Offset(10, 10)), false);
    expect(transform.containsScreenPoint(const Offset(200, 200)), true);
    expect(transform.containsArtworkPoint(const Offset(999.9, 699.9)), true);
    expect(transform.containsArtworkPoint(const Offset(1001, 700)), false);
  });
}
