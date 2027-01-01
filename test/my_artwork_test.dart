import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_coloring/design_system/kids_design_tokens.dart';
import 'package:kids_coloring/features/coloring_engine/data/local_storage_repository.dart';
import 'package:kids_coloring/features/coloring_engine/data/artwork_loader.dart';
import 'package:kids_coloring/features/coloring_engine/domain/artwork_session.dart';
import 'package:kids_coloring/features/coloring_engine/domain/drawing_contracts.dart';
import 'package:kids_coloring/features/coloring_engine/domain/fill_contracts.dart';
import 'package:kids_coloring/features/gallery/saved_artwork_gallery.dart';
import 'package:kids_coloring/features/gallery/domain/founding_collection.dart';

ArtworkSession _session({required String id, Map<int, Color> colors = const <int, Color>{1: Colors.pink}}) => ArtworkSession(
      schemaVersion: currentSessionSchemaVersion,
      artworkId: id,
      artworkVersion: FoundingCollection.version,
      savedAt: DateTime.utc(2026, 1, 1),
      drawing: DrawingSnapshot(strokes: const [], activeStrokes: const [], revision: 1),
      regionColors: RegionColorState(colors),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('empty, saved, corrupted, and independent sessions are handled safely', () async {
    final storage = InMemoryLocalStorageRepository();
    await storage.writeAtomically('artwork_original_butterfly_01', _session(id: 'original_butterfly_01').encode());
    await storage.writeAtomically('artwork_founding_rabbit_01', _session(id: 'founding_rabbit_01').encode());
    await storage.writeAtomically('artwork_corrupt', '{bad json');
    final loader = ArtworkLoader();
    addTearDown(loader.dispose);
    final result = await SavedArtworkGalleryRepository(storage: storage, artworkLoader: loader).load();
    expect(result.items, hasLength(2));
    expect(result.skippedCount, 1);
    expect(result.items.map((item) => item.entry.title), containsAll(<String>['Butterfly', 'Rabbit']));
    expect(result.items.every((item) => !item.isComplete), isTrue);
    await SavedArtworkGalleryRepository(storage: storage, artworkLoader: loader).delete(result.items.first);
    expect(await storage.read('artwork_original_butterfly_01'), isNull);
  });

  testWidgets('empty gallery renders friendly illustration', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: KidsDesignTheme.light(), home: MyArtworkScreen(storageRepository: InMemoryLocalStorageRepository())));
    await tester.pump();
    await tester.pump();
    expect(find.text('Your pictures will appear here.'), findsOneWidget);
  });

}
