import 'package:flutter/material.dart';

import '../../design_system/kids_components.dart';
import '../../design_system/brand_logo.dart';
import '../../design_system/kids_design_tokens.dart';
import '../../design_system/kids_palette.dart';
import '../../app/app_localizations.dart';
import '../coloring_engine/application/artwork_persistence_controller.dart';
import '../coloring_engine/application/drawing_session_controller.dart';
import '../coloring_engine/data/platform_local_storage.dart';
import '../coloring_engine/data/local_storage_repository.dart';
import '../coloring_engine/domain/artwork_model.dart';
import '../coloring_engine/domain/drawing_contracts.dart';
import '../coloring_engine/rendering/artwork_canvas.dart';
import '../gallery/domain/founding_collection.dart';

class ColoringPlaygroundScreen extends StatefulWidget {
  const ColoringPlaygroundScreen({super.key, required this.artwork, this.artworkVersion = FoundingCollection.version, this.storageRepository});
  final ArtworkModel artwork;
  final String artworkVersion;
  final LocalStorageRepository? storageRepository;

  @override
  State<ColoringPlaygroundScreen> createState() => _ColoringPlaygroundScreenState();
}

class _ColoringPlaygroundScreenState extends State<ColoringPlaygroundScreen> {
  late final DrawingSessionController _drawing;
  late final ArtworkPersistenceController _persistence;
  late final Future<KidsPaletteCatalog> _palette;
  bool _paletteExpanded = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _drawing = DrawingSessionController();
    _drawing.setBrushMode(BrushMode.regionConstrained);
    _drawing.setFillStrategy(FillStrategy.region);
    _drawing.configureRegionMask(mask: createFoundingRegionMask(widget.artwork), artworkSize: widget.artwork.size);
    _persistence = ArtworkPersistenceController(
      repository: widget.storageRepository ?? createPlatformLocalStorageRepository(),
      artworkId: widget.artwork.id,
      artworkVersion: widget.artworkVersion,
    );
    _palette = const KidsPaletteLoader().load('assets/palette/kids_palette.json');
    _drawing.addListener(_onDrawingChanged);
    _persistence.addListener(_onPersistenceChanged);
    _restore();
  }

  @override
  void dispose() {
    _drawing
      ..removeListener(_onDrawingChanged)
      ..dispose();
    _persistence
      ..removeListener(_onPersistenceChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          leadingWidth: 72,
          leading: KidsIconButton(icon: Icons.arrow_back_rounded, tooltip: AppStrings.of(context).back, onPressed: _leave),
          title: Row(children: [const BrandLogo(height: 34), const SizedBox(width: KidsDesignTokens.spaceSmall), Text(widget.artwork.title)]),
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final landscape = constraints.maxWidth > constraints.maxHeight;
              final canvas = RepaintBoundary(child: ArtworkCanvas(artwork: widget.artwork, controller: _drawing));
              final controls = _Controls(
                drawing: _drawing,
                persistence: _persistence,
                palette: _palette,
                paletteExpanded: _paletteExpanded,
                done: _done,
                onTool: _selectTool,
                onColor: (color) => _drawing.updateColor(color.color),
                onSize: _drawing.updateSize,
                onUndo: _drawing.undo,
                onRedo: _drawing.redo,
                onTogglePalette: () => setState(() => _paletteExpanded = !_paletteExpanded),
                onDone: _markDone,
              );
              return landscape
                  ? Row(children: [Expanded(child: canvas), SizedBox(width: 300, child: controls)])
                  : Column(children: [Expanded(child: canvas), controls]);
            },
          ),
        ),
      );

  void _selectTool(DrawingTool tool) {
    _drawing.selectTool(tool);
    if (mounted) setState(() {});
  }

  void _onDrawingChanged() {
    _persistence.scheduleAutosave(drawing: _drawing);
    if (mounted) setState(() {});
  }

  void _onPersistenceChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _restore() async {
    await _persistence.resume(drawing: _drawing);
    if (mounted) setState(() {});
  }

  Future<void> _leave() async {
    await _persistence.save(drawing: _drawing);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _markDone() async {
    await _persistence.save(drawing: _drawing);
    if (mounted) setState(() => _done = true);
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.drawing, required this.persistence, required this.palette, required this.paletteExpanded, required this.done, required this.onTool, required this.onColor, required this.onSize, required this.onUndo, required this.onRedo, required this.onTogglePalette, required this.onDone});

  final DrawingSessionController drawing;
  final ArtworkPersistenceController persistence;
  final Future<KidsPaletteCatalog> palette;
  final bool paletteExpanded;
  final bool done;
  final ValueChanged<DrawingTool> onTool;
  final ValueChanged<KidsPaletteColor> onColor;
  final ValueChanged<double> onSize;
  final VoidCallback onUndo;
  final VoidCallback onRedo;
  final VoidCallback onTogglePalette;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) => Material(
        color: KidsDesignTokens.surface,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(KidsDesignTokens.spaceSmall),
          child: Column(
            children: [
              Builder(builder: (context) {
                final strings = AppStrings.of(context);
                return Column(children: [
              Wrap(
                alignment: WrapAlignment.center,
                spacing: KidsDesignTokens.spaceSmall,
                runSpacing: KidsDesignTokens.spaceSmall,
                children: [
                  KidsToolButton(label: strings.brush, icon: Icons.brush_outlined, selected: drawing.tool == DrawingTool.brush, onPressed: () => onTool(DrawingTool.brush)),
                  KidsToolButton(label: strings.fill, icon: Icons.format_color_fill_outlined, selected: drawing.tool == DrawingTool.fill, onPressed: () => onTool(DrawingTool.fill)),
                  KidsToolButton(label: strings.erase, icon: Icons.auto_fix_normal_outlined, selected: drawing.tool == DrawingTool.eraser, onPressed: () => onTool(DrawingTool.eraser)),
                  KidsIconButton(icon: Icons.undo_rounded, tooltip: strings.undo, onPressed: drawing.canUndo ? onUndo : null),
                  KidsIconButton(icon: Icons.redo_rounded, tooltip: strings.redo, onPressed: drawing.canRedo ? onRedo : null),
                ],
              ),
              const SizedBox(height: KidsDesignTokens.spaceSmall),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                KidsToolButton(label: strings.small, icon: Icons.circle_outlined, selected: drawing.settings.size <= 18, onPressed: () => onSize(12)),
                const SizedBox(width: KidsDesignTokens.spaceSmall),
                KidsToolButton(label: strings.big, icon: Icons.circle, selected: drawing.settings.size > 18, onPressed: () => onSize(34)),
              ]),
              const SizedBox(height: KidsDesignTokens.spaceSmall),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                KidsToolButton(label: strings.inside, icon: Icons.crop_free_rounded, selected: drawing.brushMode == BrushMode.regionConstrained, onPressed: () => drawing.setBrushMode(BrushMode.regionConstrained)),
                const SizedBox(width: KidsDesignTokens.spaceSmall),
                KidsToolButton(label: strings.free, icon: Icons.gesture_rounded, selected: drawing.brushMode == BrushMode.freehand, onPressed: () => drawing.setBrushMode(BrushMode.freehand)),
              ]),
              const SizedBox(height: KidsDesignTokens.spaceSmall),
              FutureBuilder<KidsPaletteCatalog>(
                future: palette,
                builder: (context, snapshot) {
                  final colors = snapshot.data?.colors ?? const <KidsPaletteColor>[];
                  final quick = colors.take(8).toList(growable: false);
                  return Column(children: [
                    Wrap(alignment: WrapAlignment.center, spacing: 4, children: [for (final color in quick) KidsColorSwatch(color: color.color, label: color.name, selected: drawing.settings.color == color.color, onTap: () => onColor(color))]),
                    TextButton.icon(onPressed: onTogglePalette, icon: Icon(paletteExpanded ? Icons.expand_less : Icons.expand_more), label: Text(paletteExpanded ? strings.fewerColors : strings.moreColors)),
                    if (paletteExpanded && snapshot.hasData) KidsColorPalette(catalog: snapshot.data!, selectedId: colors.where((color) => color.color == drawing.settings.color).map((color) => color.id).firstOrNull, onSelected: onColor),
                  ]);
                },
              ),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                if (done) const Padding(padding: EdgeInsets.only(right: KidsDesignTokens.spaceSmall), child: Icon(Icons.check_circle_rounded, color: KidsDesignTokens.success, size: 30)),
                KidsPrimaryButton(label: done ? strings.allDone : strings.done, icon: Icons.check_rounded, onPressed: onDone),
              ]),
              if (persistence.status == AutosaveStatus.saving) const LinearProgressIndicator(minHeight: 2),
            ]);
              }),
            ],
          ),
        ),
      );
}
