import 'package:flutter/material.dart';

import 'kids_design_tokens.dart';
import 'kids_palette.dart';

class KidsOutlineIcon extends StatelessWidget {
  const KidsOutlineIcon({super.key, required this.icon, this.color, this.size = KidsDesignTokens.iconSize});

  final IconData icon;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) => Icon(icon, color: color ?? KidsDesignTokens.ink, size: size);
}

class KidsIconButton extends StatelessWidget {
  const KidsIconButton({super.key, required this.icon, required this.onPressed, this.tooltip, this.selected = false, this.color});

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final bool selected;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: selected ? KidsDesignTokens.primary.withValues(alpha: 0.16) : KidsDesignTokens.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(KidsDesignTokens.radiusMedium),
        side: BorderSide(color: selected ? KidsDesignTokens.primary : KidsDesignTokens.outline, width: 2),
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(KidsDesignTokens.radiusMedium),
        child: SizedBox(width: KidsDesignTokens.minTouchTarget, height: KidsDesignTokens.minTouchTarget, child: Center(child: KidsOutlineIcon(icon: icon, color: color ?? (selected ? KidsDesignTokens.primaryDark : null)))),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}

class KidsPrimaryButton extends StatelessWidget {
  const KidsPrimaryButton({super.key, required this.label, required this.onPressed, this.icon});

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => ElevatedButton.icon(onPressed: onPressed, icon: icon == null ? const SizedBox.shrink() : KidsOutlineIcon(icon: icon!, color: Colors.white), label: Text(label));
}

class KidsSecondaryButton extends StatelessWidget {
  const KidsSecondaryButton({super.key, required this.label, required this.onPressed, this.icon});

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(onPressed: onPressed, icon: icon == null ? const SizedBox.shrink() : KidsOutlineIcon(icon: icon!, color: KidsDesignTokens.primaryDark), label: Text(label));
}

class KidsArtworkCard extends StatelessWidget {
  const KidsArtworkCard({super.key, required this.title, required this.color, this.icon = Icons.auto_awesome_outlined, this.preview, this.subtitle, this.onTap});

  final String title;
  final Color color;
  final IconData icon;
  final Widget? preview;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: onTap != null,
        label: title,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(KidsDesignTokens.radiusLarge),
          child: Ink(
              width: 180,
            padding: const EdgeInsets.all(KidsDesignTokens.spaceMedium),
            decoration: BoxDecoration(color: KidsDesignTokens.surface, borderRadius: BorderRadius.circular(KidsDesignTokens.radiusLarge), border: Border.all(color: KidsDesignTokens.outline, width: 2)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(height: 110, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(KidsDesignTokens.radiusMedium)), child: ClipRRect(borderRadius: BorderRadius.circular(KidsDesignTokens.radiusMedium), child: preview ?? Center(child: KidsOutlineIcon(icon: icon, size: 52, color: Colors.white))))),
              const SizedBox(height: KidsDesignTokens.spaceMedium),
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleMedium),
              if (subtitle != null) Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodyMedium),
            ]),
          ),
        ),
      );
}

class KidsCategoryCard extends StatelessWidget {
  const KidsCategoryCard({super.key, required this.title, required this.icon, required this.color, this.onTap});

  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(KidsDesignTokens.radiusMedium),
        child: Ink(
          width: 150,
          padding: const EdgeInsets.all(KidsDesignTokens.spaceMedium),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.22), borderRadius: BorderRadius.circular(KidsDesignTokens.radiusMedium)),
          child: Row(children: [KidsOutlineIcon(icon: icon, color: color, size: 34), const SizedBox(width: KidsDesignTokens.spaceSmall), Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium))]),
        ),
      );
}

class KidsToolButton extends StatelessWidget {
  const KidsToolButton({super.key, required this.label, required this.icon, required this.selected, required this.onPressed});

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        label: label,
        child: Material(
          color: selected ? KidsDesignTokens.primary.withValues(alpha: 0.18) : KidsDesignTokens.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(KidsDesignTokens.radiusMedium), side: BorderSide(color: selected ? KidsDesignTokens.primary : KidsDesignTokens.outline, width: 2)),
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(KidsDesignTokens.radiusMedium),
            child: SizedBox(width: 96, height: KidsDesignTokens.minTouchTarget, child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [KidsOutlineIcon(icon: icon, color: selected ? KidsDesignTokens.primaryDark : null, size: 26), Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800))])),
          ),
        ),
      );
}

class KidsColorSwatch extends StatelessWidget {
  const KidsColorSwatch({super.key, required this.color, required this.label, required this.selected, required this.onTap});

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        label: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(KidsDesignTokens.radiusMedium),
          child: SizedBox(width: KidsDesignTokens.minTouchTarget, height: KidsDesignTokens.minTouchTarget, child: DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: Border.all(color: selected ? KidsDesignTokens.ink : Colors.white, width: selected ? 4 : 2)), child: selected ? const Center(child: Icon(Icons.check_rounded, color: Colors.white, size: 28)) : null)),
        ),
      );
}

class KidsColorPalette extends StatelessWidget {
  const KidsColorPalette({super.key, required this.catalog, required this.selectedId, required this.onSelected});

  final KidsPaletteCatalog catalog;
  final String? selectedId;
  final ValueChanged<KidsPaletteColor> onSelected;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final family in catalog.families) ...[
          Text(family.name, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: KidsDesignTokens.spaceSmall),
          Wrap(spacing: KidsDesignTokens.spaceSmall, runSpacing: KidsDesignTokens.spaceSmall, children: [for (final color in family.colors) KidsColorSwatch(color: color.color, label: color.name, selected: color.id == selectedId, onTap: () => onSelected(color))]),
          const SizedBox(height: KidsDesignTokens.spaceMedium),
        ],
      ]);
}
