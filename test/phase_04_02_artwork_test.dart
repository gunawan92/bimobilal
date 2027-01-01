import 'package:flutter_test/flutter_test.dart';

import 'package:kids_coloring/features/coloring_engine/data/artwork_loader.dart';
import 'package:kids_coloring/features/gallery/domain/founding_collection.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('all 12 enhanced revisions preserve IDs and expose fillable regions', () async {
    expect(EnhancedFoundingCollection.artworks, hasLength(12));
    expect(EnhancedFoundingCollection.artworks.map((entry) => entry.id).toSet(),
        equals(FoundingCollection.artworks.map((entry) => entry.id).toSet()));
    expect(EnhancedFoundingCollection.artworks.every((entry) => entry.revision == EnhancedFoundingCollection.version), isTrue);

    final loader = ArtworkLoader();
    addTearDown(loader.dispose);
    for (final entry in EnhancedFoundingCollection.artworks) {
      final model = await loader.load(entry.assetPath);
      expect(model.id, entry.id);
      expect(model.shapes.any((shape) => shape.layer.name == 'outline'), isTrue);
      final regionIds = model.shapes.where((shape) => shape.regionId != null).map((shape) => shape.regionId!).toSet();
      expect(regionIds, isNotEmpty);
      final mask = createFoundingRegionMask(model);
      expect(mask.regions.keys, containsAll(regionIds));
    }
  });

  test('legacy and enhanced revisions resolve to separate immutable asset paths', () {
    for (final original in FoundingCollection.artworks) {
      final legacy = BundledContentCatalog.forRevision(original.id, FoundingCollection.version);
      final enhanced = BundledContentCatalog.forRevision(original.id, EnhancedFoundingCollection.version);
      expect(legacy?.assetPath, original.assetPath);
      expect(enhanced?.assetPath, isNot(original.assetPath));
      expect(enhanced?.revision, EnhancedFoundingCollection.version);
    }
  });
}
