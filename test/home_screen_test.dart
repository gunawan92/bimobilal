import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_coloring/design_system/kids_design_tokens.dart';
import 'package:kids_coloring/features/home/home_screen.dart';

void main() {
  testWidgets('home presents primary visual navigation', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: KidsDesignTheme.light(), home: const HomeScreen()));
    expect(find.text('Play'), findsOneWidget);
    expect(find.text('My Artwork'), findsOneWidget);
    expect(find.byTooltip('Parent settings'), findsOneWidget);
  });

  testWidgets('play card opens temporary destination', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: KidsDesignTheme.light(), home: const HomeScreen()));
    await tester.tap(find.text('Play'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a world'), findsOneWidget);
  });
}
