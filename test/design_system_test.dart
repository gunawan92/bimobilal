import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_coloring/design_system/kids_components.dart';
import 'package:kids_coloring/design_system/kids_design_tokens.dart';
import 'package:kids_coloring/design_system/kids_palette.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads exactly 54 original palette colors across color families', () async {
    final catalog = await const KidsPaletteLoader().load('assets/palette/kids_palette.json');
    expect(catalog.families, hasLength(6));
    expect(catalog.colors, hasLength(54));
    expect(catalog.colors.map((color) => color.id).toSet(), hasLength(54));
  });

  testWidgets('rounded controls expose large interactive targets', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: KidsDesignTheme.light(), home: Scaffold(body: Center(child: KidsPrimaryButton(label: 'Start', onPressed: () {})))));
    await tester.pump();
    expect(find.text('Start'), findsOneWidget);
    expect(tester.getSize(find.byType(ElevatedButton).first).height, greaterThanOrEqualTo(KidsDesignTokens.minTouchTarget));
  });
}
