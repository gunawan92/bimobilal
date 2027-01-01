import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_coloring/design_system/kids_design_tokens.dart';
import 'package:kids_coloring/features/coloring_engine/data/artwork_loader.dart';
import 'package:kids_coloring/features/coloring_engine/data/local_storage_repository.dart';
import 'package:kids_coloring/features/coloring_playground/coloring_playground_screen.dart';
import 'package:kids_coloring/features/gallery/domain/founding_collection.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final entry in FoundingCollection.artworks) {
    final artworkEntry = entry;
    testWidgets('Playground opens ${artworkEntry.id}', (tester) async {
      final loader = ArtworkLoader();
      addTearDown(loader.dispose);
      final model = await loader.load(artworkEntry.assetPath);
      await tester.pumpWidget(MaterialApp(theme: KidsDesignTheme.light(), home: ColoringPlaygroundScreen(artwork: model, storageRepository: InMemoryLocalStorageRepository())));
      await tester.pump();
      expect(find.text(model.title), findsOneWidget);
      expect(find.text('Brush'), findsOneWidget);
      expect(find.text('Fill'), findsOneWidget);
      expect(find.text('Erase'), findsOneWidget);
      expect(find.byTooltip('Undo'), findsOneWidget);
      expect(find.byTooltip('Redo'), findsOneWidget);
    });
  }

}
