import 'package:flutter/material.dart';

import '../domain/artwork_model.dart';
import '../application/drawing_session_controller.dart';
import '../application/color_by_number_session_controller.dart';
import 'artwork_painter.dart';
import 'coordinate_transform.dart';

class ArtworkCanvas extends StatefulWidget {
  const ArtworkCanvas({super.key, required this.artwork, required this.controller, this.numberedController, this.numberedMode = false});

  final ArtworkModel artwork;
  final DrawingSessionController controller;
  final ColorByNumberSessionController? numberedController;
  final bool numberedMode;

  @override
  State<ArtworkCanvas> createState() => _ArtworkCanvasState();
}

class _ArtworkCanvasState extends State<ArtworkCanvas> {
  final ValueNotifier<ArtworkTouchState?> _touch = ValueNotifier<ArtworkTouchState?>(null);
  final Map<int, Offset> _lastArtworkPoints = <int, Offset>{};

  @override
  void dispose() {
    _touch.dispose();
    _lastArtworkPoints.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final transform = ArtworkCoordinateTransform.contain(
          artworkSize: widget.artwork.size,
          viewportSize: Size(constraints.maxWidth, constraints.maxHeight),
        );
        return RepaintBoundary(
          child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (event) => _handlePointerDown(event, transform),
              onPointerMove: (event) => _handlePointerMove(event, transform),
              onPointerUp: (event) => _handlePointerUp(event, transform),
              onPointerCancel: (event) {
                _lastArtworkPoints.remove(event.pointer);
                if (!widget.numberedMode) widget.controller.pointerCancel(event.pointer);
              },
              child: Stack(
                fit: StackFit.expand,
                children: [
                  for (final layer in const [
                    ArtworkLayer.background,
                    ArtworkLayer.coloring,
                  ])
                    CustomPaint(
                      painter: ArtworkLayerPainter(
                        model: widget.artwork,
                        layer: layer,
                        transform: transform,
                        regionColors: layer == ArtworkLayer.coloring
                            ? (widget.numberedMode ? widget.numberedController?.regionColors : widget.controller.regionColors)
                            : null,
                        repaint: layer == ArtworkLayer.coloring && widget.numberedMode
                            ? widget.numberedController?.snapshotListenable
                            : null,
                      ),
                    ),
                  CustomPaint(
                    painter: DrawingStrokePainter(
                      transform: transform,
                      snapshot: widget.controller.snapshotListenable,
                    ),
                  ),
                  if (widget.numberedMode && widget.numberedController?.snapshotListenable != null)
                    CustomPaint(
                      painter: NumberedRegionPainter(
                        transform: transform,
                        snapshot: widget.numberedController!.snapshotListenable!,
                      ),
                    ),
                  CustomPaint(
                    painter: ArtworkLayerPainter(
                      model: widget.artwork,
                      layer: ArtworkLayer.outline,
                      transform: transform,
                    ),
                  ),
                  CustomPaint(
                    painter: InteractionOverlayPainter(transform: transform, touch: _touch),
                  ),
                ],
              ),
          ),
        );
      },
    );
  }

  void _handlePointerDown(PointerDownEvent event, ArtworkCoordinateTransform transform) {
    final state = _touchState(event.localPosition, transform);
    _touch.value = state;
    if (state.inBounds) {
      _lastArtworkPoints[event.pointer] = state.artworkPoint;
      if (widget.numberedMode) {
        widget.numberedController?.tap(state.artworkPoint);
      } else {
        widget.controller.pointerDown(event.pointer, state.artworkPoint);
      }
    }
  }

  void _handlePointerMove(PointerMoveEvent event, ArtworkCoordinateTransform transform) {
    final state = _touchState(event.localPosition, transform);
    _touch.value = state;
    if (state.inBounds) {
      _lastArtworkPoints[event.pointer] = state.artworkPoint;
      if (!widget.numberedMode) widget.controller.pointerMove(event.pointer, state.artworkPoint);
    }
  }

  void _handlePointerUp(PointerUpEvent event, ArtworkCoordinateTransform transform) {
    final state = _touchState(event.localPosition, transform);
    _touch.value = state;
    final lastPoint = _lastArtworkPoints.remove(event.pointer);
    if (lastPoint != null && !widget.numberedMode) widget.controller.pointerUp(event.pointer, state.inBounds ? state.artworkPoint : lastPoint);
  }

  ArtworkTouchState _touchState(Offset screenPoint, ArtworkCoordinateTransform transform) {
    final inBounds = transform.containsScreenPoint(screenPoint);
    final artworkPoint = transform.screenToArtwork(screenPoint);
    final hit = inBounds ? widget.artwork.hitTest(artworkPoint) : null;
    return ArtworkTouchState(
      screenPoint: screenPoint,
      artworkPoint: artworkPoint,
      inBounds: inBounds,
      shapeId: hit?.id,
    );
  }

}
