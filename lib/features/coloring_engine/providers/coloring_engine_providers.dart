import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/artwork_loader.dart';
import '../data/region_mask_loader.dart';
import '../data/numbered_artwork_loader.dart';
import '../domain/coloring_engine.dart';
import '../domain/artwork_model.dart';

enum EngineFoundationStatus { readyForImplementation }

final engineFoundationStatusProvider =
    Provider<EngineFoundationStatus>((ref) {
  return EngineFoundationStatus.readyForImplementation;
});

final engineCapabilitiesProvider = Provider<EngineCapabilities>((ref) {
  return const EngineCapabilities();
});

final artworkLoaderProvider = Provider<ArtworkLoader>((ref) {
  final loader = ArtworkLoader();
  ref.onDispose(loader.dispose);
  return loader;
});

final regionMaskLoaderProvider = Provider<RegionMaskLoader>((ref) => RegionMaskLoader());

final numberedArtworkLoaderProvider = Provider<NumberedArtworkLoader>((ref) => const NumberedArtworkLoader());

final butterflyArtworkProvider = FutureProvider<ArtworkModel>((ref) {
  return ref.watch(artworkLoaderProvider).load('assets/artwork/butterfly.json');
});

final butterflyRegionMaskProvider = FutureProvider((ref) {
  return ref.watch(regionMaskLoaderProvider).load('assets/artwork/butterfly_regions.json');
});

final butterflyNumberedArtworkProvider = FutureProvider((ref) {
  return ref.watch(numberedArtworkLoaderProvider).load('assets/artwork/butterfly_numbered.json');
});
