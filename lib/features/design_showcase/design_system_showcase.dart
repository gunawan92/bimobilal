import 'package:flutter/material.dart';

import '../../design_system/kids_components.dart';
import '../../design_system/kids_design_tokens.dart';
import '../../design_system/kids_palette.dart';

class DesignSystemShowcase extends StatefulWidget {
  const DesignSystemShowcase({super.key, this.paletteFuture});

  final Future<KidsPaletteCatalog>? paletteFuture;

  @override
  State<DesignSystemShowcase> createState() => _DesignSystemShowcaseState();
}

class _DesignSystemShowcaseState extends State<DesignSystemShowcase> {
  late final Future<KidsPaletteCatalog> _paletteFuture;
  String? _selectedColorId;
  String _selectedTool = 'Brush';

  @override
  void initState() {
    super.initState();
    _paletteFuture = widget.paletteFuture ?? const KidsPaletteLoader().load('assets/palette/kids_palette.json');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Design Playroom')),
        body: FutureBuilder<KidsPaletteCatalog>(
          future: _paletteFuture,
          builder: (context, snapshot) {
            if (snapshot.hasError) return Center(child: Text('Palette unavailable: ${snapshot.error}'));
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
            final catalog = snapshot.data!;
            _selectedColorId ??= catalog.colors.first.id;
            return LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 720;
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(KidsDesignTokens.spaceLarge),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1100),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Let’s make something!', style: Theme.of(context).textTheme.headlineSmall),
                        const SizedBox(height: KidsDesignTokens.spaceSmall),
                        Text('Playful colors, simple choices.', style: Theme.of(context).textTheme.bodyMedium),
                        const SizedBox(height: KidsDesignTokens.spaceLarge),
                        _Section(title: 'Buttons', child: Wrap(spacing: KidsDesignTokens.spaceMedium, runSpacing: KidsDesignTokens.spaceMedium, children: [
                          KidsPrimaryButton(label: 'Start', icon: Icons.play_arrow_rounded, onPressed: () {}),
                          KidsSecondaryButton(label: 'More', icon: Icons.star_outline_rounded, onPressed: () {}),
                          KidsIconButton(icon: Icons.favorite_outline_rounded, tooltip: 'Favorite', onPressed: () {}),
                        ])),
                        _Section(title: 'Artwork cards', child: SizedBox(height: 210, child: ListView(scrollDirection: Axis.horizontal, children: const [
                          KidsArtworkCard(title: 'Butterfly', color: KidsDesignTokens.secondary, icon: Icons.flutter_dash_rounded),
                          SizedBox(width: KidsDesignTokens.spaceMedium),
                          KidsArtworkCard(title: 'Rainbow', color: KidsDesignTokens.primary, icon: Icons.wb_sunny_outlined),
                          SizedBox(width: KidsDesignTokens.spaceMedium),
                          KidsArtworkCard(title: 'Garden', color: KidsDesignTokens.accent, icon: Icons.local_florist_outlined),
                        ]))),
                        const _Section(title: 'Categories', child: Wrap(spacing: KidsDesignTokens.spaceMedium, runSpacing: KidsDesignTokens.spaceMedium, children: [
                          KidsCategoryCard(title: 'Animals', icon: Icons.pets_outlined, color: KidsDesignTokens.secondary),
                          KidsCategoryCard(title: 'Nature', icon: Icons.eco_outlined, color: KidsDesignTokens.success),
                          KidsCategoryCard(title: 'Magic', icon: Icons.auto_awesome_outlined, color: KidsDesignTokens.primary),
                        ])),
                        _Section(title: 'Tools', child: Wrap(spacing: KidsDesignTokens.spaceSmall, runSpacing: KidsDesignTokens.spaceSmall, children: [
                          KidsToolButton(label: 'Brush', icon: Icons.brush_outlined, selected: _selectedTool == 'Brush', onPressed: () => setState(() => _selectedTool = 'Brush')),
                          KidsToolButton(label: 'Fill', icon: Icons.format_color_fill_outlined, selected: _selectedTool == 'Fill', onPressed: () => setState(() => _selectedTool = 'Fill')),
                          KidsToolButton(label: 'Erase', icon: Icons.auto_fix_normal_outlined, selected: _selectedTool == 'Erase', onPressed: () => setState(() => _selectedTool = 'Erase')),
                        ])),
                        _Section(title: '54-color palette', child: KidsColorPalette(catalog: catalog, selectedId: _selectedColorId, onSelected: (color) => setState(() => _selectedColorId = color.id))),
                        if (wide) const _ResponsiveNote(),
                      ]),
                    ),
                  ),
                );
              },
            );
          },
        ),
      );
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: KidsDesignTokens.spaceLarge),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: Theme.of(context).textTheme.titleLarge), const SizedBox(height: KidsDesignTokens.spaceMedium), child]),
      );
}

class _ResponsiveNote extends StatelessWidget {
  const _ResponsiveNote();

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(KidsDesignTokens.spaceMedium),
        decoration: BoxDecoration(color: KidsDesignTokens.surfaceSoft, borderRadius: BorderRadius.circular(KidsDesignTokens.radiusMedium)),
        child: const Text('Tablet layout: content stays centered with generous touch space.'),
      );
}
