import 'package:flutter/material.dart';

import '../../design_system/kids_components.dart';
import '../../design_system/brand_logo.dart';
import '../../design_system/kids_design_tokens.dart';
import '../../app/app_localizations.dart';
import '../coloring_engine/data/artwork_loader.dart';
import '../coloring_engine/data/local_storage_repository.dart';
import '../coloring_engine/data/platform_local_storage.dart';
import '../coloring_engine/domain/artwork_model.dart';
import '../coloring_engine/domain/artwork_session.dart';
import '../coloring_engine/domain/drawing_contracts.dart';
import '../coloring_engine/rendering/artwork_painter.dart';
import '../coloring_engine/rendering/coordinate_transform.dart';
import '../coloring_playground/coloring_playground_screen.dart';
import 'domain/founding_collection.dart';

final class SavedArtworkItem {
  const SavedArtworkItem({required this.entry, required this.model, required this.session});

  final ArtworkCatalogEntry entry;
  final ArtworkModel model;
  final ArtworkSession session;

  bool get isComplete {
    final regions = model.shapes.where((shape) => shape.regionId != null).map((shape) => shape.regionId!).toSet();
    return regions.isNotEmpty && regions.every((region) => session.regionColors.colorFor(region) != null);
  }
}

final class SavedArtworkGalleryResult {
  const SavedArtworkGalleryResult({required this.items, required this.skippedCount});
  final List<SavedArtworkItem> items;
  final int skippedCount;
}

final class SavedArtworkGalleryRepository {
  const SavedArtworkGalleryRepository({required this.storage, required this.artworkLoader});
  final LocalStorageRepository storage;
  final ArtworkLoader artworkLoader;

  Future<SavedArtworkGalleryResult> load() async {
    final keys = await storage.listKeys(prefix: 'artwork_');
    final items = <SavedArtworkItem>[];
    var skipped = 0;
    for (final key in keys) {
      final raw = await storage.read(key);
      if (raw == null) {
        skipped++;
        continue;
      }
      try {
        final session = ArtworkSession.decode(raw);
        final entry = BundledContentCatalog.forRevision(session.artworkId, session.artworkVersion);
        if (entry == null) throw const SessionFormatException('Artwork revision is incompatible.');
        final model = await artworkLoader.load(entry.assetPath);
        items.add(SavedArtworkItem(entry: entry, model: model, session: session));
      } on Object {
        skipped++;
      }
    }
    items.sort((a, b) => b.session.savedAt.compareTo(a.session.savedAt));
    return SavedArtworkGalleryResult(items: List<SavedArtworkItem>.unmodifiable(items), skippedCount: skipped);
  }

  Future<void> delete(SavedArtworkItem item) => storage.delete('artwork_${item.entry.id}');
}

class MyArtworkScreen extends StatefulWidget {
  const MyArtworkScreen({super.key, this.storageRepository, this.artworkLoader, this.galleryOverride});
  final LocalStorageRepository? storageRepository;
  final ArtworkLoader? artworkLoader;
  final Future<SavedArtworkGalleryResult>? galleryOverride;

  @override
  State<MyArtworkScreen> createState() => _MyArtworkScreenState();
}

class _MyArtworkScreenState extends State<MyArtworkScreen> {
  late final LocalStorageRepository _storage;
  late final ArtworkLoader _loader;
  late final bool _ownsLoader;
  late Future<SavedArtworkGalleryResult> _gallery;

  @override
  void initState() {
    super.initState();
    _storage = widget.storageRepository ?? createPlatformLocalStorageRepository();
    _loader = widget.artworkLoader ?? ArtworkLoader();
    _ownsLoader = widget.artworkLoader == null;
    _gallery = widget.galleryOverride ?? SavedArtworkGalleryRepository(storage: _storage, artworkLoader: _loader).load();
  }

  @override
  void dispose() {
    if (_ownsLoader) _loader.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Row(children: [const BrandLogo(height: 34), const SizedBox(width: KidsDesignTokens.spaceSmall), Text(AppStrings.of(context).myArtwork)])),
        body: FutureBuilder<SavedArtworkGalleryResult>(
          future: _gallery,
          builder: (context, snapshot) {
            if (snapshot.hasError) return _EmptyArtworkState(message: AppStrings.of(context).emptyArtwork);
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
            final result = snapshot.data!;
            if (result.items.isEmpty) return _EmptyArtworkState(message: AppStrings.of(context).emptyArtwork);
            return LayoutBuilder(
              builder: (context, constraints) => GridView.builder(
                padding: const EdgeInsets.all(KidsDesignTokens.spaceLarge),
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: constraints.maxWidth > constraints.maxHeight ? 330 : 380,
                  mainAxisExtent: 290,
                  crossAxisSpacing: KidsDesignTokens.spaceLarge,
                  mainAxisSpacing: KidsDesignTokens.spaceLarge,
                ),
                itemCount: result.items.length,
                itemBuilder: (context, index) => _SavedArtworkCard(item: result.items[index], onOpen: _open, onDelete: _confirmDelete),
              ),
            );
          },
        ),
      );

  void _refresh() {
    _gallery = SavedArtworkGalleryRepository(storage: _storage, artworkLoader: _loader).load();
  }

  Future<void> _open(SavedArtworkItem item) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ColoringPlaygroundScreen(artwork: item.model, artworkVersion: item.session.artworkVersion, storageRepository: _storage)));
    if (mounted) setState(_refresh);
  }

  Future<void> _confirmDelete(SavedArtworkItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.of(context).deletePictureQuestion),
        content: Text(AppStrings.of(context).deletePictureContent),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(AppStrings.of(context).cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(AppStrings.of(context).delete)),
        ],
      ),
    );
    if (confirmed == true) {
      await SavedArtworkGalleryRepository(storage: _storage, artworkLoader: _loader).delete(item);
      if (mounted) setState(_refresh);
    }
  }
}

class _SavedArtworkCard extends StatelessWidget {
  const _SavedArtworkCard({required this.item, required this.onOpen, required this.onDelete});
  final SavedArtworkItem item;
  final ValueChanged<SavedArtworkItem> onOpen;
  final ValueChanged<SavedArtworkItem> onDelete;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: item.entry.title,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => onOpen(item),
            borderRadius: BorderRadius.circular(KidsDesignTokens.radiusLarge),
            child: Ink(
              padding: const EdgeInsets.all(KidsDesignTokens.spaceMedium),
              decoration: BoxDecoration(color: KidsDesignTokens.surface, borderRadius: BorderRadius.circular(KidsDesignTokens.radiusLarge), border: Border.all(color: KidsDesignTokens.outline, width: 2)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: SavedArtworkThumbnail(item: item)),
                const SizedBox(height: KidsDesignTokens.spaceSmall),
                Row(children: [Expanded(child: Text(item.entry.title, style: Theme.of(context).textTheme.titleMedium, overflow: TextOverflow.ellipsis)), KidsIconButton(icon: Icons.delete_outline_rounded, tooltip: '${AppStrings.of(context).deleteTooltip} ${item.entry.title}', onPressed: () => onDelete(item))]),
                Text(item.isComplete ? AppStrings.of(context).finished : AppStrings.of(context).keepColoring, style: Theme.of(context).textTheme.bodyMedium),
              ]),
            ),
          ),
        ),
      );
}

class SavedArtworkThumbnail extends StatelessWidget {
  const SavedArtworkThumbnail({super.key, required this.item});
  final SavedArtworkItem item;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final transform = ArtworkCoordinateTransform.contain(artworkSize: item.model.size, viewportSize: Size(constraints.maxWidth, constraints.maxHeight));
          return RepaintBoundary(
            child: Stack(fit: StackFit.expand, children: [
              for (final layer in const [ArtworkLayer.background, ArtworkLayer.coloring, ArtworkLayer.outline]) CustomPaint(painter: ArtworkLayerPainter(model: item.model, layer: layer, transform: transform, regionColors: item.session.regionColors)),
              CustomPaint(painter: _SessionStrokePainter(transform: transform, snapshot: item.session.drawing)),
            ]),
          );
        },
      );
}

class _SessionStrokePainter extends CustomPainter {
  const _SessionStrokePainter({required this.transform, required this.snapshot});
  final ArtworkCoordinateTransform transform;
  final DrawingSnapshot snapshot;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(transform.viewport);
    for (final stroke in snapshot.strokes) {
      final paint = Paint()..color = stroke.color..style = PaintingStyle.stroke..strokeWidth = stroke.size * transform.scale..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round;
      if (stroke.points.length == 1) {
        canvas.drawCircle(transform.artworkToScreen(stroke.points.first.position), stroke.size * transform.scale / 2, paint..style = PaintingStyle.fill);
      } else if (stroke.points.isNotEmpty) {
        final path = Path()..moveTo(transform.artworkToScreen(stroke.points.first.position).dx, transform.artworkToScreen(stroke.points.first.position).dy);
        for (final point in stroke.points.skip(1)) {
          final screen = transform.artworkToScreen(point.position);
          path.lineTo(screen.dx, screen.dy);
        }
        canvas.drawPath(path, paint);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SessionStrokePainter oldDelegate) => oldDelegate.snapshot.revision != snapshot.revision || oldDelegate.transform != transform;
}

class _EmptyArtworkState extends StatelessWidget {
  const _EmptyArtworkState({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(KidsDesignTokens.spaceLarge), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [const _EmptyArtworkIllustration(), const SizedBox(height: KidsDesignTokens.spaceMedium), Text(message, style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center)])));
}

class _EmptyArtworkIllustration extends StatelessWidget {
  const _EmptyArtworkIllustration();
  @override
  Widget build(BuildContext context) => CustomPaint(size: const Size(180, 130), painter: _EmptyArtworkPainter());
}

class _EmptyArtworkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final outline = Paint()..color = KidsDesignTokens.ink..style = PaintingStyle.stroke..strokeWidth = 6..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = KidsDesignTokens.surfaceSoft;
    final rect = RRect.fromRectAndRadius(const Rect.fromLTWH(25, 20, 130, 90), const Radius.circular(24));
    canvas.drawRRect(rect, fill);
    canvas.drawRRect(rect, outline);
    canvas.drawCircle(const Offset(65, 58), 12, Paint()..color = KidsDesignTokens.accent);
    final mountain = Path()..moveTo(42, 93)..lineTo(78, 60)..lineTo(100, 80)..lineTo(120, 62)..lineTo(143, 93);
    canvas.drawPath(mountain, Paint()..color = KidsDesignTokens.secondary);
    canvas.drawPath(mountain, outline);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
