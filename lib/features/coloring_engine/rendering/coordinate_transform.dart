import 'package:flutter/painting.dart';

final class ArtworkCoordinateTransform {
  const ArtworkCoordinateTransform({required this.artworkSize, required this.viewport})
      : scale = 0;

  ArtworkCoordinateTransform._({required this.artworkSize, required this.viewport, required this.scale});

  factory ArtworkCoordinateTransform.contain({required Size artworkSize, required Size viewportSize}) {
    final fitted = applyBoxFit(BoxFit.contain, artworkSize, viewportSize);
    final destination = Alignment.center.inscribe(fitted.destination, Offset.zero & viewportSize);
    return ArtworkCoordinateTransform._(
      artworkSize: artworkSize,
      viewport: destination,
      scale: fitted.destination.width / fitted.source.width,
    );
  }

  final Size artworkSize;
  final Rect viewport;
  final double scale;

  Offset artworkToScreen(Offset artworkPoint) =>
      viewport.topLeft + Offset(artworkPoint.dx * scale, artworkPoint.dy * scale);

  Offset screenToArtwork(Offset screenPoint) =>
      Offset((screenPoint.dx - viewport.left) / scale, (screenPoint.dy - viewport.top) / scale);

  bool containsScreenPoint(Offset screenPoint) => viewport.contains(screenPoint);
  bool containsArtworkPoint(Offset artworkPoint) => (Offset.zero & artworkSize).contains(artworkPoint);

  @override
  bool operator ==(Object other) => other is ArtworkCoordinateTransform && other.artworkSize == artworkSize && other.viewport == viewport && other.scale == scale;

  @override
  int get hashCode => Object.hash(artworkSize, viewport, scale);
}
