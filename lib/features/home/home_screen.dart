import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../design_system/kids_components.dart';
import '../../design_system/brand_logo.dart';
import '../../design_system/kids_design_tokens.dart';
import '../../app/app_localizations.dart';
import '../design_showcase/design_system_showcase.dart';
import '../development/development_screen.dart';
import '../gallery/gallery_screens.dart';
import '../gallery/saved_artwork_gallery.dart';
import '../settings/parent_settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Row(mainAxisSize: MainAxisSize.min, children: [const BrandLogo(height: 36), const SizedBox(width: KidsDesignTokens.spaceSmall), Text(strings.appTitle)]),
        actions: [
          if (kDebugMode)
            Padding(
              padding: const EdgeInsets.only(right: KidsDesignTokens.spaceSmall),
              child: KidsIconButton(
                icon: Icons.build_circle_outlined,
                tooltip: 'Development tools',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const DebugToolsScreen()),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final landscape = constraints.maxWidth > constraints.maxHeight;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(KidsDesignTokens.spaceLarge),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 920),
                child: Center(
                  child: Column(
                    children: [
                      _WelcomeHeader(prompt: strings.homePrompt),
                      const SizedBox(height: KidsDesignTokens.spaceLarge),
                      if (landscape)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _playCard(context)),
                            const SizedBox(width: KidsDesignTokens.spaceLarge),
                            Expanded(child: _artworkCard(context)),
                          ],
                        )
                      else
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [_playCard(context), const SizedBox(height: KidsDesignTokens.spaceLarge), _artworkCard(context)],
                        ),
                      const SizedBox(height: KidsDesignTokens.spaceLarge),
                      KidsIconButton(
                        icon: Icons.lock_outline_rounded,
                        tooltip: 'Parent settings',
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (_) => const ParentSettingsScreen()),
                        ),
                      ),
                      const SizedBox(height: KidsDesignTokens.spaceSmall),
                      Text(strings.grownUps, style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _playCard(BuildContext context) => _HomeNavigationCard(
        title: AppStrings.of(context).play,
        subtitle: AppStrings.of(context).playSubtitle,
        color: KidsDesignTokens.primary,
        icon: Icons.brush_outlined,
        illustration: const _HomeIllustration(kind: _IllustrationKind.play),
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const CategoryScreen())),
      );

  Widget _artworkCard(BuildContext context) => _HomeNavigationCard(
        title: AppStrings.of(context).myArtwork,
        subtitle: AppStrings.of(context).myArtworkSubtitle,
        color: KidsDesignTokens.secondary,
        icon: Icons.photo_library_outlined,
        illustration: const _HomeIllustration(kind: _IllustrationKind.artwork),
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MyArtworkScreen())),
      );
}

class _WelcomeHeader extends StatelessWidget {
  const _WelcomeHeader({required this.prompt});
  final String prompt;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          const BrandLogo(height: 168),
          const SizedBox(height: KidsDesignTokens.spaceSmall),
          Text(prompt, style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center),
        ],
      );
}

class _HomeNavigationCard extends StatelessWidget {
  const _HomeNavigationCard({required this.title, required this.subtitle, required this.color, required this.icon, required this.illustration, required this.onTap});

  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;
  final Widget illustration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: title,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(KidsDesignTokens.radiusLarge),
            splashColor: color.withValues(alpha: 0.18),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 220),
              child: Ink(
                padding: const EdgeInsets.all(KidsDesignTokens.spaceLarge),
                decoration: BoxDecoration(
                  color: KidsDesignTokens.surface,
                  borderRadius: BorderRadius.circular(KidsDesignTokens.radiusLarge),
                  border: Border.all(color: color.withValues(alpha: 0.45), width: 3),
                  boxShadow: [BoxShadow(color: color.withValues(alpha: 0.12), blurRadius: 16, offset: const Offset(0, 6))],
                ),
                child: Row(
                  children: [
                    Expanded(child: illustration),
                    const SizedBox(width: KidsDesignTokens.spaceMedium),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          KidsOutlineIcon(icon: icon, color: color, size: 46),
                          const SizedBox(height: KidsDesignTokens.spaceSmall),
                          Text(title, style: Theme.of(context).textTheme.titleLarge),
                          Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

enum _IllustrationKind { welcome, play, artwork }

class _HomeIllustration extends StatelessWidget {
  const _HomeIllustration({required this.kind});
  final _IllustrationKind kind;

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _HomeIllustrationPainter(kind),
        child: const SizedBox(width: 150, height: 112),
      );
}

class _HomeIllustrationPainter extends CustomPainter {
  const _HomeIllustrationPainter(this.kind);
  final _IllustrationKind kind;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / 112;
    canvas.save();
    canvas.scale(scale, scale);
    final outline = Paint()..color = KidsDesignTokens.ink..style = PaintingStyle.stroke..strokeWidth = 5..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round;
    final fill = Paint()..style = PaintingStyle.fill;
    const center = Offset(56, 56);
    fill.color = switch (kind) {
      _IllustrationKind.welcome => KidsDesignTokens.accent,
      _IllustrationKind.play => KidsDesignTokens.surfaceSoft,
      _IllustrationKind.artwork => const Color(0xFFDDF3F1),
    };
    canvas.drawCircle(center, 42, fill);
    canvas.drawCircle(center, 42, outline);
    if (kind == _IllustrationKind.play) {
      final path = Path()..moveTo(35, 75)..lineTo(52, 34)..quadraticBezierTo(56, 28, 62, 35)..lineTo(78, 75)..close();
      fill.color = KidsDesignTokens.primary;
      canvas.drawPath(path, fill);
      canvas.drawPath(path, outline);
      canvas.drawCircle(const Offset(55, 45), 5, Paint()..color = Colors.white);
    } else if (kind == _IllustrationKind.artwork) {
      final rect = RRect.fromRectAndRadius(const Rect.fromLTWH(28, 30, 56, 48), const Radius.circular(10));
      fill.color = Colors.white;
      canvas.drawRRect(rect, fill);
      canvas.drawRRect(rect, outline);
      canvas.drawCircle(const Offset(46, 48), 6, Paint()..color = KidsDesignTokens.accent);
      final mountain = Path()..moveTo(34, 70)..lineTo(50, 54)..lineTo(59, 63)..lineTo(67, 55)..lineTo(79, 70);
      canvas.drawPath(mountain, Paint()..color = KidsDesignTokens.secondary..style = PaintingStyle.fill);
      canvas.drawPath(mountain, outline);
    } else {
      canvas.drawCircle(const Offset(42, 48), 12, Paint()..color = KidsDesignTokens.primary);
      canvas.drawCircle(const Offset(70, 48), 12, Paint()..color = KidsDesignTokens.secondary);
      canvas.drawArc(const Rect.fromLTWH(39, 48, 34, 28), 0, 3.14, false, outline);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _HomeIllustrationPainter oldDelegate) => oldDelegate.kind != kind;
}

class DebugToolsScreen extends StatelessWidget {
  const DebugToolsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Development Tools')),
        body: Padding(
          padding: const EdgeInsets.all(KidsDesignTokens.spaceLarge),
          child: Wrap(
            spacing: KidsDesignTokens.spaceMedium,
            runSpacing: KidsDesignTokens.spaceMedium,
            children: [
              KidsPrimaryButton(label: 'Engine screen', icon: Icons.brush_outlined, onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const DevelopmentScreen()))),
              KidsSecondaryButton(label: 'Design showcase', icon: Icons.palette_outlined, onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const DesignSystemShowcase()))),
            ],
          ),
        ),
      );
}

class PlayDestinationScreen extends StatelessWidget {
  const PlayDestinationScreen({super.key});
  @override
  Widget build(BuildContext context) => const _TemporaryDestination(title: 'Play', icon: Icons.brush_outlined, message: 'Your coloring library will live here.');
}

class ArtworkDestinationScreen extends StatelessWidget {
  const ArtworkDestinationScreen({super.key});
  @override
  Widget build(BuildContext context) => const _TemporaryDestination(title: 'My Artwork', icon: Icons.photo_library_outlined, message: 'Your saved pictures will live here.');
}

class _TemporaryDestination extends StatelessWidget {
  const _TemporaryDestination({required this.title, required this.icon, required this.message});
  final String title;
  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(KidsDesignTokens.spaceLarge),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [KidsOutlineIcon(icon: icon, size: 64, color: KidsDesignTokens.primary), const SizedBox(height: KidsDesignTokens.spaceMedium), Text(message, style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center)],),
          ),
        ),
      );
}
