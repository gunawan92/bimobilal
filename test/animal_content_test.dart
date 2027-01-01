import 'package:flutter_test/flutter_test.dart';

import 'package:kids_coloring/features/coloring_engine/data/artwork_loader.dart';
import 'package:kids_coloring/features/gallery/domain/founding_collection.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('animal expansion exposes one original artwork per unique requested animal', () async {
    expect(AnimalExpansionCollection.artworks, hasLength(15));
    expect(AnimalExpansionCollection.artworks.map((entry) => entry.id).toSet(), hasLength(15));
    expect(AnimalExpansionCollection.artworks.every((entry) => entry.categoryId == 'animals'), isTrue);

    final loader = ArtworkLoader();
    addTearDown(loader.dispose);
    final models = await BundledCollectionLoader(artworkLoader: loader).loadCategory('animals');
    expect(models, hasLength(17));
    for (final model in models) {
      expect(model.shapes.any((shape) => shape.layer.name == 'outline'), isTrue);
      expect(model.shapes.where((shape) => shape.regionId != null).map((shape) => shape.regionId).toSet(), isNotEmpty);
    }
  });
}
