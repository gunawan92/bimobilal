import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kids_coloring/design_system/brand_logo.dart';
import 'package:kids_coloring/design_system/brand_tokens.dart';
import 'package:kids_coloring/design_system/kids_design_tokens.dart';
import 'package:kids_coloring/features/home/home_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('approved Bimo & Bilal tokens remain exact and separate from gameplay palette', () {
    expect(BrandTokens.primary, const Color(0xFF80C6DF));
    expect(BrandTokens.secondary, const Color(0xFFFFCC55));
    expect(BrandTokens.outline, const Color(0xFF543025));
    expect(BrandTokens.background, const Color(0xFFFFF3E1));
    expect(BrandTokens.accent, const Color(0xFFFFAC75));
    expect(KidsDesignTokens.ink, BrandTokens.outline);
    expect(KidsDesignTokens.canvas, BrandTokens.background);
  });

  test('official logo is available through the Flutter asset bundle', () async {
    final data = await rootBundle.load('assets/branding/BB.jpg');
    expect(data.lengthInBytes, greaterThan(0));
  });

  testWidgets('Home renders the official brand logo', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: KidsDesignTheme.light(), home: const HomeScreen()));
    expect(find.byType(BrandLogo), findsWidgets);
    expect(find.text('Bimo & Bilal'), findsOneWidget);
  });
}
