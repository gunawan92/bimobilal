import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../coloring_engine/application/drawing_session_controller.dart';
import '../coloring_engine/application/color_by_number_session_controller.dart';
import '../coloring_engine/application/artwork_persistence_controller.dart';
import '../coloring_engine/data/platform_local_storage.dart';
import '../coloring_engine/domain/drawing_contracts.dart';
import '../coloring_engine/domain/fill_contracts.dart';
import '../coloring_engine/rendering/artwork_canvas.dart';
import '../coloring_engine/providers/coloring_engine_providers.dart';
import '../design_showcase/design_system_showcase.dart';
import '../../design_system/kids_components.dart';
import '../../design_system/kids_design_tokens.dart';

class DevelopmentScreen extends ConsumerStatefulWidget {
  const DevelopmentScreen({super.key});

  @override
  ConsumerState<DevelopmentScreen> createState() => _DevelopmentScreenState();
}

class _DevelopmentScreenState extends ConsumerState<DevelopmentScreen> {
  late final DrawingSessionController _drawing;
  late final ColorByNumberSessionController _numbered;
  late final ArtworkPersistenceController _persistence;
  bool _numberedMode = false;

  @override
  void initState() {
    super.initState();
    _drawing = DrawingSessionController();
    _numbered = ColorByNumberSessionController();
    _persistence = ArtworkPersistenceController(
      repository: createPlatformLocalStorageRepository(),
      artworkId: 'butterfly-dev',
      artworkVersion: '1',
    );
    _drawing.addListener(_onDrawingChanged);
    _numbered.addListener(_onNumberedChanged);
    _persistence.addListener(_onPersistenceChanged);
  }

  @override
  void dispose() {
    _drawing
      ..removeListener(_onDrawingChanged)
      ..dispose();
    _numbered
      ..removeListener(_onNumberedChanged)
      ..dispose();
    _persistence
      ..removeListener(_onPersistenceChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(engineFoundationStatusProvider);
    final capabilities = ref.watch(engineCapabilitiesProvider);
    final artwork = ref.watch(butterflyArtworkProvider);
    final regionMask = ref.watch(butterflyRegionMaskProvider);
    final numberedArtwork = ref.watch(butterflyNumberedArtworkProvider);
    final model = artwork.asData?.value;
    final mask = regionMask.asData?.value;
    final numbered = numberedArtwork.asData?.value;
    if (model != null && mask != null && !_drawing.hasRegionMask) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_drawing.hasRegionMask) {
          _drawing.configureRegionMask(mask: mask, artworkSize: model.size);
        }
      });
    }
    if (model != null && mask != null && numbered != null && !_numbered.isConfigured) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_numbered.isConfigured) {
          _numbered.configure(definition: numbered, mask: mask, artworkSize: model.size);
          if (numbered.palette.colors.isNotEmpty) _numbered.selectColor(numbered.palette.colors.keys.first);
        }
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kids Coloring — Dev Foundation'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: KidsDesignTokens.spaceSmall),
            child: KidsIconButton(
              icon: Icons.palette_outlined,
              tooltip: 'Open design showcase',
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const DesignSystemShowcase())),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                Text('Engine: ${status.name}'),
                ChoiceChip(
                  label: const Text('Brush'),
                  selected: _drawing.tool == DrawingTool.brush,
                  onSelected: (_) => _drawing.selectTool(DrawingTool.brush),
                ),
                ChoiceChip(
                  label: const Text('Eraser'),
                  selected: _drawing.tool == DrawingTool.eraser,
                  onSelected: (_) => _drawing.selectTool(DrawingTool.eraser),
                ),
                ChoiceChip(
                  label: const Text('Fill'),
                  selected: _drawing.tool == DrawingTool.fill,
                  onSelected: (_) => _drawing.selectTool(DrawingTool.fill),
                ),
                ChoiceChip(
                  label: const Text('Numbers'),
                  selected: _numberedMode,
                  onSelected: (selected) => setState(() => _numberedMode = selected),
                ),
                OutlinedButton.icon(
                  onPressed: _numberedMode ? (_numbered.canUndo ? _undo : null) : (_drawing.canUndo ? _undo : null),
                  icon: const Icon(Icons.undo),
                  label: const Text('Undo'),
                ),
                OutlinedButton.icon(
                  onPressed: _numberedMode ? (_numbered.canRedo ? _redo : null) : (_drawing.canRedo ? _redo : null),
                  icon: const Icon(Icons.redo),
                  label: const Text('Redo'),
                ),
                OutlinedButton.icon(onPressed: _save, icon: const Icon(Icons.save), label: const Text('Save')),
                OutlinedButton.icon(onPressed: _resume, icon: const Icon(Icons.restore), label: const Text('Resume')),
                OutlinedButton.icon(onPressed: _resetWithConfirmation, icon: const Icon(Icons.delete_outline), label: const Text('Reset')),
                DropdownButton<BrushMode>(
                  value: _drawing.brushMode,
                  onChanged: (mode) {
                    if (mode != null) _drawing.setBrushMode(mode);
                  },
                  items: const [
                    DropdownMenuItem(value: BrushMode.freehand, child: Text('Freehand')),
                    DropdownMenuItem(value: BrushMode.regionConstrained, child: Text('Region brush')),
                  ],
                ),
                DropdownButton<FillStrategy>(
                  value: _drawing.fillStrategy,
                  onChanged: (strategy) {
                    if (strategy != null) _drawing.setFillStrategy(strategy);
                  },
                  items: const [
                    DropdownMenuItem(value: FillStrategy.raster, child: Text('Raster fill')),
                    DropdownMenuItem(value: FillStrategy.region, child: Text('Region fill')),
                  ],
                ),
                DropdownButton<Color>(
                  value: _drawing.settings.color,
                  onChanged: (color) {
                    if (color != null) _drawing.updateColor(color);
                  },
                  items: const [
                    DropdownMenuItem(value: Color(0xFF1565C0), child: Text('Blue')),
                    DropdownMenuItem(value: Color(0xFFE53935), child: Text('Red')),
                    DropdownMenuItem(value: Color(0xFF2E7D32), child: Text('Green')),
                  ],
                ),
                SizedBox(
                  width: 140,
                  child: Slider(
                    min: 4,
                    max: 64,
                    value: _drawing.settings.size,
                    label: '${_drawing.settings.size.round()} px',
                    onChanged: _drawing.updateSize,
                  ),
                ),
                if (_numberedMode && _numbered.snapshot != null)
                  ..._numbered.snapshot!.palette.colors.keys.map(
                    (colorId) => ChoiceChip(
                      label: Text(_numbered.snapshot!.palette.labels[colorId] ?? colorId),
                      selected: _numbered.snapshot!.selectedColorId == colorId,
                      onSelected: (_) => _numbered.selectColor(colorId),
                    ),
                  ),
                if (_numbered.snapshot != null)
                  Text('Number progress: ${_numbered.snapshot!.progress.completedRegions}/${_numbered.snapshot!.progress.totalRegions} (${_numbered.snapshot!.progress.percentage.toStringAsFixed(0)}%)'),
                Text('Strokes: ${_drawing.snapshot.strokes.length}'),
                Text('Fills: ${_drawing.fillOperations.length}'),
                Text('Commands: ${capabilities.supportsCommands ? 'on' : 'off'}'),
                Text('History: ${_numberedMode ? _numbered.history.undoCount : _drawing.history.undoCount} undo / ${_numberedMode ? _numbered.history.redoCount : _drawing.history.redoCount} redo'),
                Text('Memory: ${_numberedMode ? _numbered.history.memoryBytes : _drawing.history.memoryBytes} B'),
                Text('Autosave: ${_persistence.status.name}'),
              ],
            ),
          ),
          Expanded(
            child: artwork.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => Center(child: Text('Artwork error: $error')),
              data: (model) => ArtworkCanvas(
                artwork: model,
                controller: _drawing,
                numberedController: _numbered,
                numberedMode: _numberedMode,
              ),
            ),
          ),
          if (_drawing.lastFillError != null)
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
              child: Text('Fill unavailable: ${_drawing.lastFillError}'),
            ),
        ],
      ),
    );
  }

  void _onDrawingChanged() {
    _persistence.scheduleAutosave(drawing: _drawing, numbered: _numbered);
    if (mounted) setState(() {});
  }

  void _onNumberedChanged() {
    _persistence.scheduleAutosave(drawing: _drawing, numbered: _numbered);
    if (mounted) setState(() {});
  }

  void _onPersistenceChanged() {
    if (mounted) setState(() {});
  }

  void _undo() {
    if (_numberedMode) {
      _numbered.undo();
    } else {
      _drawing.undo();
    }
  }

  void _redo() {
    if (_numberedMode) {
      _numbered.redo();
    } else {
      _drawing.redo();
    }
  }

  Future<void> _save() => _persistence.save(drawing: _drawing, numbered: _numbered);

  Future<void> _resume() => _persistence.resume(drawing: _drawing, numbered: _numbered).then((_) {
        if (mounted) setState(() {});
      });

  Future<void> _resetWithConfirmation() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset artwork?'),
        content: const Text('All current drawing changes will be cleared.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Reset')),
        ],
      ),
    );
    if (confirmed == true) {
      _drawing.resetArtwork();
      _numbered.restoreRegionColors(const RegionColorState(<int, Color>{}));
    }
  }
}
