import 'package:flutter/material.dart';

import '../../design_system/kids_components.dart';
import '../../design_system/brand_logo.dart';
import '../../design_system/kids_design_tokens.dart';
import '../../app/app_localizations.dart';
import '../coloring_engine/data/artwork_loader.dart';
import '../coloring_engine/domain/artwork_model.dart';
import '../coloring_engine/rendering/artwork_painter.dart';
import '../coloring_engine/rendering/coordinate_transform.dart';
import 'domain/founding_collection.dart';
import '../coloring_playground/coloring_playground_screen.dart';

class CategoryScreen extends StatelessWidget {
  const CategoryScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Row(children: [const BrandLogo(height: 34), const SizedBox(width: KidsDesignTokens.spaceSmall), Text(AppStrings.of(context).chooseWorld)])),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 920),
                child: GridView.builder(
                  padding: const EdgeInsets.all(KidsDesignTokens.spaceLarge),
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: constraints.maxWidth > constraints.maxHeight ? 280 : 360,
                    mainAxisExtent: 112,
                    crossAxisSpacing: KidsDesignTokens.spaceMedium,
                    mainAxisSpacing: KidsDesignTokens.spaceMedium,
                  ),
                  itemCount: FoundingCollection.categories.length,
                  itemBuilder: (context, index) {
                    final category = FoundingCollection.categories[index];
                    return KidsCategoryCard(
                      title: category.title,
                      icon: category.icon,
                      color: Color(category.colorValue),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ArtworkGalleryScreen(category: category))),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      );
}

class ArtworkGalleryScreen extends StatefulWidget {
  const ArtworkGalleryScreen({super.key, required this.category});
  final ArtworkCategory category;

  @override
  State<ArtworkGalleryScreen> createState() => _ArtworkGalleryScreenState();
}

class _ArtworkGalleryScreenState extends State<ArtworkGalleryScreen> {
  late final Future<List<ArtworkModel>> _artworks;
  late final ArtworkLoader _loader;

  @override
  void initState() {
    super.initState();
    _loader = ArtworkLoader();
    _artworks = BundledCollectionLoader(artworkLoader: _loader).loadCategory(widget.category.id);
  }

  @override
  void dispose() {
    _loader.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Row(children: [const BrandLogo(height: 34), const SizedBox(width: KidsDesignTokens.spaceSmall), Text(widget.category.title)])),
        body: FutureBuilder<List<ArtworkModel>>(
          future: _artworks,
          builder: (context, snapshot) {
            if (snapshot.hasError) return Center(child: Text('Artwork unavailable: ${snapshot.error}'));
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
            return LayoutBuilder(
              builder: (context, constraints) => Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: GridView.builder(
                    padding: const EdgeInsets.all(KidsDesignTokens.spaceLarge),
                    gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: constraints.maxWidth > constraints.maxHeight ? 330 : 380,
                      mainAxisExtent: 260,
                      crossAxisSpacing: KidsDesignTokens.spaceLarge,
                      mainAxisSpacing: KidsDesignTokens.spaceLarge,
                    ),
                    itemCount: snapshot.data!.length,
                    itemBuilder: (context, index) {
                      final model = snapshot.data![index];
                      final entry = BundledContentCatalog.artworks.firstWhere((candidate) => candidate.id == model.id);
                      return KidsArtworkCard(
                        title: entry.title,
                        color: Color(entry.thumbnailColor),
                        preview: ArtworkThumbnail(model: model),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ColoringPlaygroundScreen(artwork: model, artworkVersion: entry.revision))),
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
      );
}

class ArtworkThumbnail extends StatelessWidget {
  const ArtworkThumbnail({super.key, required this.model});
  final ArtworkModel model;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final transform = ArtworkCoordinateTransform.contain(artworkSize: model.size, viewportSize: Size(constraints.maxWidth, constraints.maxHeight));
          return RepaintBoundary(
            child: Stack(
              fit: StackFit.expand,
              children: [
                for (final layer in const [ArtworkLayer.background, ArtworkLayer.coloring, ArtworkLayer.outline]) CustomPaint(painter: ArtworkLayerPainter(model: model, layer: layer, transform: transform)),
              ],
            ),
          );
        },
      );
}

class ColoringPlaygroundPlaceholder extends StatelessWidget {
  const ColoringPlaygroundPlaceholder({super.key, required this.artwork});
  final ArtworkModel artwork;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(artwork.title)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(KidsDesignTokens.spaceLarge),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [ArtworkThumbnail(model: artwork), const SizedBox(height: KidsDesignTokens.spaceMedium), Text('Coloring Playground is next.', style: Theme.of(context).textTheme.titleMedium)]),
          ),
        ),
      );
}
