import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kids_coloring/features/coloring_engine/rendering/artwork_painter.dart';
import 'package:kids_coloring/features/development/development_screen.dart';

void main() {
  testWidgets('development screen renders foundation status', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: DevelopmentScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Engine:'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is CustomPaint && widget.painter is ArtworkLayerPainter,
      ),
      findsNWidgets(3),
    );
    expect(
      find.byWidgetPredicate(
        (widget) => widget is CustomPaint && widget.painter is InteractionOverlayPainter,
      ),
      findsOneWidget,
    );
  });
}
