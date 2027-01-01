import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kids_coloring/app/application_preferences.dart';
import 'package:kids_coloring/features/coloring_engine/data/local_storage_repository.dart';
import 'package:kids_coloring/features/home/home_screen.dart';
import 'package:kids_coloring/features/settings/parent_settings_screen.dart';

Widget withPreferences(AppPreferencesController controller, Widget child) => AppPreferencesScope(
      controller: controller,
      child: MaterialApp(theme: ThemeData(useMaterial3: true), home: child),
    );

void main() {
  test('preferences persist language and audio flags', () async {
    final storage = InMemoryLocalStorageRepository();
    final first = AppPreferencesController(repository: storage);
    await first.update(language: AppLanguage.indonesian, musicEnabled: false, soundEffectsEnabled: false);
    final second = AppPreferencesController(repository: storage);
    await second.load();
    expect(second.value.language, AppLanguage.indonesian);
    expect(second.value.musicEnabled, isFalse);
    expect(second.value.soundEffectsEnabled, isFalse);
    first.dispose();
    second.dispose();
  });

  testWidgets('adult gate rejects wrong answer, unlocks, and resets on a fresh screen', (tester) async {
    final controller = AppPreferencesController(repository: InMemoryLocalStorageRepository());
    const question = AdultGateQuestion(first: 2, second: 3, operation: '+');
    await tester.pumpWidget(withPreferences(controller, const ParentSettingsScreen(key: ValueKey('first'), initialQuestion: question)));
    expect(find.text('2 + 3 = ?'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '4');
    await tester.tap(find.byType(ElevatedButton));
    await tester.pump();
    expect(find.text('Not quite. Try again.'), findsOneWidget);
    await tester.pumpWidget(withPreferences(controller, const ParentSettingsScreen(key: ValueKey('fresh'), initialQuestion: question)));
    await tester.enterText(find.byType(TextField), '5');
    await tester.tap(find.byType(ElevatedButton));
    await tester.pump();
    expect(find.byType(SwitchListTile), findsNWidgets(2));
    await tester.pumpWidget(withPreferences(controller, const ParentSettingsScreen(key: ValueKey('reset'), initialQuestion: question)));
    expect(find.text('2 + 3 = ?'), findsOneWidget);
    controller.dispose();
  });

  testWidgets('language changes update the Home screen', (tester) async {
    final controller = AppPreferencesController(repository: InMemoryLocalStorageRepository());
    await tester.pumpWidget(withPreferences(controller, const HomeScreen()));
    expect(find.text('What would you like to do?'), findsOneWidget);
    await controller.update(language: AppLanguage.indonesian);
    await tester.pump();
    expect(find.text('Mau melakukan apa?'), findsOneWidget);
    expect(find.text('Main'), findsOneWidget);
    expect(find.text('Karya Saya'), findsOneWidget);
    controller.dispose();
  });
}
