import 'package:flutter/material.dart';
import 'dart:typed_data';

import '../../coloring_engine/data/artwork_loader.dart';
import '../../coloring_engine/domain/artwork_model.dart';
import '../../coloring_engine/domain/fill_contracts.dart';

final class ArtworkCatalogEntry {
  const ArtworkCatalogEntry({required this.id, required this.categoryId, required this.title, required this.assetPath, required this.thumbnailColor, this.revision = '1.0.0'});

  final String id;
  final String categoryId;
  final String title;
  final String assetPath;
  final int thumbnailColor;
  final String revision;
}

final class ArtworkCategory {
  const ArtworkCategory({required this.id, required this.title, required this.icon, required this.colorValue});

  final String id;
  final String title;
  final IconData icon;
  final int colorValue;
}

final class FoundingCollection {
  const FoundingCollection._();

  static const version = '1.0.0';

  static const categories = <ArtworkCategory>[
    ArtworkCategory(id: 'animals', title: 'Animals', icon: Icons.pets_outlined, colorValue: 0xFFEA6A8B),
    ArtworkCategory(id: 'vehicles', title: 'Vehicles', icon: Icons.directions_car_outlined, colorValue: 0xFF67B7B2),
    ArtworkCategory(id: 'fruits', title: 'Fruits', icon: Icons.apple, colorValue: 0xFFF6C85F),
    ArtworkCategory(id: 'dinosaurs', title: 'Dinosaurs', icon: Icons.terrain_outlined, colorValue: 0xFF77B978),
    ArtworkCategory(id: 'shapes', title: 'Shapes', icon: Icons.category_outlined, colorValue: 0xFF9B8AFB),
    ArtworkCategory(id: 'nature', title: 'Nature', icon: Icons.local_florist_outlined, colorValue: 0xFF8BC6A8),
  ];

  static const artworks = <ArtworkCatalogEntry>[
    ArtworkCatalogEntry(id: 'original_butterfly_01', categoryId: 'animals', title: 'Butterfly', assetPath: 'assets/artwork/butterfly.json', thumbnailColor: 0xFFFFB4A2),
    ArtworkCatalogEntry(id: 'founding_rabbit_01', categoryId: 'animals', title: 'Rabbit', assetPath: 'assets/artwork/founding/rabbit.json', thumbnailColor: 0xFFFFD6E0),
    ArtworkCatalogEntry(id: 'founding_car_01', categoryId: 'vehicles', title: 'Car', assetPath: 'assets/artwork/founding/car.json', thumbnailColor: 0xFFBDE0FE),
    ArtworkCatalogEntry(id: 'founding_airplane_01', categoryId: 'vehicles', title: 'Airplane', assetPath: 'assets/artwork/founding/airplane.json', thumbnailColor: 0xFFCDEAC0),
    ArtworkCatalogEntry(id: 'founding_apple_01', categoryId: 'fruits', title: 'Apple', assetPath: 'assets/artwork/founding/apple.json', thumbnailColor: 0xFFFFB4A2),
    ArtworkCatalogEntry(id: 'founding_banana_01', categoryId: 'fruits', title: 'Banana', assetPath: 'assets/artwork/founding/banana.json', thumbnailColor: 0xFFFFE08A),
    ArtworkCatalogEntry(id: 'founding_trex_01', categoryId: 'dinosaurs', title: 'T-Rex', assetPath: 'assets/artwork/founding/trex.json', thumbnailColor: 0xFFCDEAC0),
    ArtworkCatalogEntry(id: 'founding_triceratops_01', categoryId: 'dinosaurs', title: 'Triceratops', assetPath: 'assets/artwork/founding/triceratops.json', thumbnailColor: 0xFFBDE0FE),
    ArtworkCatalogEntry(id: 'original_geometric_01', categoryId: 'shapes', title: 'Geometric Garden', assetPath: 'assets/artwork/geometric.json', thumbnailColor: 0xFFFFD6A5),
    ArtworkCatalogEntry(id: 'founding_star_01', categoryId: 'shapes', title: 'Star', assetPath: 'assets/artwork/founding/star.json', thumbnailColor: 0xFFFFE08A),
    ArtworkCatalogEntry(id: 'founding_flower_01', categoryId: 'nature', title: 'Flower', assetPath: 'assets/artwork/founding/flower.json', thumbnailColor: 0xFFFFAFCC),
    ArtworkCatalogEntry(id: 'founding_tree_01', categoryId: 'nature', title: 'Tree', assetPath: 'assets/artwork/founding/tree.json', thumbnailColor: 0xFFCDEAC0),
  ];
}

/// Additional original animal content. Founding Collection v1.0 remains immutable.
final class AnimalExpansionCollection {
  const AnimalExpansionCollection._();

  static const artworks = <ArtworkCatalogEntry>[
    ArtworkCatalogEntry(id: 'animal_giraffe_01', categoryId: 'animals', title: 'Giraffe', assetPath: 'assets/artwork/animals/giraffe.json', thumbnailColor: 0xFFFFCC55),
    ArtworkCatalogEntry(id: 'animal_hippo_01', categoryId: 'animals', title: 'Hippo', assetPath: 'assets/artwork/animals/hippo.json', thumbnailColor: 0xFF80C6DF),
    ArtworkCatalogEntry(id: 'animal_parrot_01', categoryId: 'animals', title: 'Parrot', assetPath: 'assets/artwork/animals/parrot.json', thumbnailColor: 0xFFFFAC75),
    ArtworkCatalogEntry(id: 'animal_cheetah_01', categoryId: 'animals', title: 'Cheetah', assetPath: 'assets/artwork/animals/cheetah.json', thumbnailColor: 0xFFFFCC55),
    ArtworkCatalogEntry(id: 'animal_elephant_01', categoryId: 'animals', title: 'Elephant', assetPath: 'assets/artwork/animals/elephant.json', thumbnailColor: 0xFF80C6DF),
    ArtworkCatalogEntry(id: 'animal_monkey_01', categoryId: 'animals', title: 'Monkey', assetPath: 'assets/artwork/animals/monkey.json', thumbnailColor: 0xFFFFAC75),
    ArtworkCatalogEntry(id: 'animal_rhino_01', categoryId: 'animals', title: 'Rhino', assetPath: 'assets/artwork/animals/rhino.json', thumbnailColor: 0xFF80C6DF),
    ArtworkCatalogEntry(id: 'animal_zebra_01', categoryId: 'animals', title: 'Zebra', assetPath: 'assets/artwork/animals/zebra.json', thumbnailColor: 0xFFFFF3E1),
    ArtworkCatalogEntry(id: 'animal_lion_01', categoryId: 'animals', title: 'Lion', assetPath: 'assets/artwork/animals/lion.json', thumbnailColor: 0xFFFFCC55),
    ArtworkCatalogEntry(id: 'animal_fox_01', categoryId: 'animals', title: 'Fox', assetPath: 'assets/artwork/animals/fox.json', thumbnailColor: 0xFFFFAC75),
    ArtworkCatalogEntry(id: 'animal_cat_01', categoryId: 'animals', title: 'Cat', assetPath: 'assets/artwork/animals/cat.json', thumbnailColor: 0xFFFFCC55),
    ArtworkCatalogEntry(id: 'animal_dolphin_01', categoryId: 'animals', title: 'Dolphin', assetPath: 'assets/artwork/animals/dolphin.json', thumbnailColor: 0xFF80C6DF),
    ArtworkCatalogEntry(id: 'animal_horse_01', categoryId: 'animals', title: 'Horse', assetPath: 'assets/artwork/animals/horse.json', thumbnailColor: 0xFFFFAC75),
    ArtworkCatalogEntry(id: 'animal_owl_01', categoryId: 'animals', title: 'Owl', assetPath: 'assets/artwork/animals/owl.json', thumbnailColor: 0xFF80C6DF),
    ArtworkCatalogEntry(id: 'animal_wolf_01', categoryId: 'animals', title: 'Wolf', assetPath: 'assets/artwork/animals/wolf.json', thumbnailColor: 0xFF80C6DF),
  ];
}

final class EnhancedFoundingCollection {
  const EnhancedFoundingCollection._();

  static const version = '2.0.0';
  static const artworks = <ArtworkCatalogEntry>[
    ArtworkCatalogEntry(id: 'original_butterfly_01', categoryId: 'animals', title: 'Sunny Butterfly', assetPath: 'assets/artwork/enhanced/butterfly.json', thumbnailColor: 0xFF80C6DF, revision: version),
    ArtworkCatalogEntry(id: 'founding_rabbit_01', categoryId: 'animals', title: 'Rabbit', assetPath: 'assets/artwork/enhanced/rabbit.json', thumbnailColor: 0xFFFFAC75, revision: version),
    ArtworkCatalogEntry(id: 'founding_car_01', categoryId: 'vehicles', title: 'Car', assetPath: 'assets/artwork/enhanced/car.json', thumbnailColor: 0xFF80C6DF, revision: version),
    ArtworkCatalogEntry(id: 'founding_airplane_01', categoryId: 'vehicles', title: 'Airplane', assetPath: 'assets/artwork/enhanced/airplane.json', thumbnailColor: 0xFF80C6DF, revision: version),
    ArtworkCatalogEntry(id: 'founding_apple_01', categoryId: 'fruits', title: 'Apple', assetPath: 'assets/artwork/enhanced/apple.json', thumbnailColor: 0xFFFFAC75, revision: version),
    ArtworkCatalogEntry(id: 'founding_banana_01', categoryId: 'fruits', title: 'Banana', assetPath: 'assets/artwork/enhanced/banana.json', thumbnailColor: 0xFFFFCC55, revision: version),
    ArtworkCatalogEntry(id: 'founding_trex_01', categoryId: 'dinosaurs', title: 'T-Rex', assetPath: 'assets/artwork/enhanced/trex.json', thumbnailColor: 0xFF80C6DF, revision: version),
    ArtworkCatalogEntry(id: 'founding_triceratops_01', categoryId: 'dinosaurs', title: 'Triceratops', assetPath: 'assets/artwork/enhanced/triceratops.json', thumbnailColor: 0xFFFFAC75, revision: version),
    ArtworkCatalogEntry(id: 'original_geometric_01', categoryId: 'shapes', title: 'Geometric Garden', assetPath: 'assets/artwork/enhanced/geometric.json', thumbnailColor: 0xFF80C6DF, revision: version),
    ArtworkCatalogEntry(id: 'founding_star_01', categoryId: 'shapes', title: 'Star', assetPath: 'assets/artwork/enhanced/star.json', thumbnailColor: 0xFFFFCC55, revision: version),
    ArtworkCatalogEntry(id: 'founding_flower_01', categoryId: 'nature', title: 'Flower', assetPath: 'assets/artwork/enhanced/flower.json', thumbnailColor: 0xFFFFAC75, revision: version),
    ArtworkCatalogEntry(id: 'founding_tree_01', categoryId: 'nature', title: 'Tree', assetPath: 'assets/artwork/enhanced/tree.json', thumbnailColor: 0xFF80C6DF, revision: version),
  ];
}

final class BundledContentCatalog {
  const BundledContentCatalog._();

  static const artworks = <ArtworkCatalogEntry>[
    ...EnhancedFoundingCollection.artworks,
    ...AnimalExpansionCollection.artworks,
  ];

  static ArtworkCatalogEntry? forRevision(String artworkId, String revision) {
    for (final entry in [...FoundingCollection.artworks, ...EnhancedFoundingCollection.artworks, ...AnimalExpansionCollection.artworks]) {
      if (entry.id == artworkId && entry.revision == revision) return entry;
    }
    return null;
  }
}

final class FoundingCollectionLoader {
  const FoundingCollectionLoader({required this.artworkLoader});
  final ArtworkLoader artworkLoader;

  Future<List<ArtworkModel>> loadCategory(String categoryId) async {
    final entries = FoundingCollection.artworks.where((entry) => entry.categoryId == categoryId).toList(growable: false);
    if (entries.length != 2) throw StateError('Founding Collection category $categoryId must contain exactly two artworks.');
    final models = await Future.wait(entries.map((entry) => artworkLoader.load(entry.assetPath)));
    for (final model in models) {
      final entry = entries.firstWhere((candidate) => candidate.id == model.id);
      if (model.id != entry.id) throw StateError('Asset ${entry.assetPath} has unstable artwork ID ${model.id}.');
      if (!model.shapes.any((shape) => shape.layer == ArtworkLayer.outline)) throw StateError('Artwork ${model.id} has no outline layer.');
      if (model.shapes.where((shape) => shape.regionId != null).map((shape) => shape.regionId).toSet().isEmpty) throw StateError('Artwork ${model.id} has no region metadata.');
    }
    return models;
  }

  Future<List<ArtworkModel>> loadAll() async {
    final models = <ArtworkModel>[];
    for (final category in FoundingCollection.categories) {
      models.addAll(await loadCategory(category.id));
    }
    return models;
  }

  RegionMask createRegionMask(ArtworkModel model) {
    return createFoundingRegionMask(model);
  }
}

final class BundledCollectionLoader {
  const BundledCollectionLoader({required this.artworkLoader});
  final ArtworkLoader artworkLoader;

  Future<List<ArtworkModel>> loadCategory(String categoryId) async {
    final entries = BundledContentCatalog.artworks.where((entry) => entry.categoryId == categoryId).toList(growable: false);
    if (entries.isEmpty) throw StateError('No bundled artwork exists for category $categoryId.');
    final models = await Future.wait(entries.map((entry) => artworkLoader.load(entry.assetPath)));
    for (final model in models) {
      final entry = entries.firstWhere((candidate) => candidate.id == model.id);
      if (!model.shapes.any((shape) => shape.layer == ArtworkLayer.outline)) throw StateError('Artwork ${model.id} has no outline metadata.');
      if (model.shapes.where((shape) => shape.regionId != null).map((shape) => shape.regionId).toSet().isEmpty) throw StateError('Artwork ${model.id} has no region metadata.');
      if (model.id != entry.id) throw StateError('Asset ${entry.assetPath} has unstable artwork ID ${model.id}.');
    }
    return models;
  }
}

RegionMask createFoundingRegionMask(ArtworkModel model) {
  const width = 160;
  const height = 112;
  final ids = Uint16List(width * height);
  final regionIds = model.shapes.where((shape) => shape.layer == ArtworkLayer.coloring && shape.regionId != null).map((shape) => shape.regionId!).toSet();
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final point = Offset((x + 0.5) / width * model.size.width, (y + 0.5) / height * model.size.height);
      for (final shape in model.shapes.reversed) {
        if (shape.layer == ArtworkLayer.coloring && shape.regionId != null && shape.contains(point)) {
          ids[y * width + x] = shape.regionId!;
          break;
        }
      }
    }
  }
  return RegionMask(width: width, height: height, regionIds: ids, regions: {for (final id in regionIds) id: RegionDefinition(id: id, name: 'Region $id')});
}
