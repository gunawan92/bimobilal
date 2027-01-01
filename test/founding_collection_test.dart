import 'package:flutter_test/flutter_test.dart';
import 'package:kids_coloring/features/coloring_engine/data/artwork_loader.dart';
import 'package:kids_coloring/features/gallery/domain/founding_collection.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Founding Collection v1.0 contains exactly two artworks per category', () {
    expect(FoundingCollection.version, '1.0.0');
    expect(FoundingCollection.categories, hasLength(6));
    expect(FoundingCollection.artworks, hasLength(12));
    for (final category in FoundingCollection.categories) {
      expect(FoundingCollection.artworks.where((artwork) => artwork.categoryId == category.id), hasLength(2));
    }
    expect(FoundingCollection.artworks.map((artwork) => artwork.id).toSet(), hasLength(12));
  });

  test('all founding artwork assets load with stable IDs, outlines, and regions', () async {
    final loader = ArtworkLoader();
    addTearDown(loader.dispose);
    final models = await FoundingCollectionLoader(artworkLoader: loader).loadAll();
    expect(models, hasLength(12));
    for (final model in models) {
      expect(model.shapes.any((shape) => shape.layer.name == 'outline'), isTrue);
      expect(model.shapes.where((shape) => shape.regionId != null).map((shape) => shape.regionId).toSet(), isNotEmpty);
    }
  });
}
