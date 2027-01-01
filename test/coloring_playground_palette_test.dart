import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_coloring/design_system/kids_design_tokens.dart';
import 'package:kids_coloring/features/coloring_engine/data/local_storage_repository.dart';
import 'package:kids_coloring/features/coloring_engine/data/artwork_loader.dart';
import 'package:kids_coloring/features/coloring_playground/coloring_playground_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Playground exposes expandable palette and brush size choices', (tester) async {
    final loader = ArtworkLoader();
    addTearDown(loader.dispose);
    final model = await loader.load('assets/artwork/butterfly.json');
    await tester.pumpWidget(MaterialApp(theme: KidsDesignTheme.light(), home: ColoringPlaygroundScreen(artwork: model, storageRepository: InMemoryLocalStorageRepository())));
    await tester.pump();
    expect(find.text('More colors'), findsOneWidget);
    expect(find.text('Small'), findsOneWidget);
    expect(find.text('Big'), findsOneWidget);
    expect(find.text('Inside'), findsOneWidget);
    expect(find.text('Free'), findsOneWidget);
    await tester.tap(find.text('More colors'));
    await tester.pump();
    expect(find.text('Fewer colors'), findsOneWidget);
  });
}
