import 'dart:convert';

import 'package:flutter/services.dart';

// The injected private bundle keeps loading testable without exposing asset
// plumbing to UI callers.
// ignore_for_file: prefer_initializing_formals

final class KidsPaletteColor {
  const KidsPaletteColor({required this.id, required this.name, required this.family, required this.color});

  final String id;
  final String name;
  final String family;
  final Color color;
}

final class KidsPaletteFamily {
  const KidsPaletteFamily({required this.id, required this.name, required this.colors});

  final String id;
  final String name;
  final List<KidsPaletteColor> colors;
}

final class KidsPaletteCatalog {
  const KidsPaletteCatalog({required this.families});

  final List<KidsPaletteFamily> families;

  List<KidsPaletteColor> get colors => families.expand((family) => family.colors).toList(growable: false);
}

final class KidsPaletteLoader {
  const KidsPaletteLoader({AssetBundle? bundle}) : _bundle = bundle;

  final AssetBundle? _bundle;

  Future<KidsPaletteCatalog> load(String assetPath) async {
    final raw = await (_bundle ?? rootBundle).loadString(assetPath);
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic> || decoded['families'] is! List<dynamic>) {
      throw const FormatException('Palette root must contain families.');
    }
    final families = <KidsPaletteFamily>[];
    for (final familyValue in decoded['families'] as List<dynamic>) {
      if (familyValue is! Map<String, dynamic> || familyValue['id'] is! String || familyValue['name'] is! String || familyValue['colors'] is! List<dynamic>) {
        throw const FormatException('Palette family is malformed.');
      }
      final familyId = familyValue['id'] as String;
      final colors = <KidsPaletteColor>[];
      for (final colorValue in familyValue['colors'] as List<dynamic>) {
        if (colorValue is! Map<String, dynamic> || colorValue['id'] is! String || colorValue['name'] is! String || colorValue['hex'] is! String) {
          throw const FormatException('Palette color is malformed.');
        }
        colors.add(KidsPaletteColor(id: colorValue['id'] as String, name: colorValue['name'] as String, family: familyId, color: _parseColor(colorValue['hex'] as String)));
      }
      families.add(KidsPaletteFamily(id: familyId, name: familyValue['name'] as String, colors: List<KidsPaletteColor>.unmodifiable(colors)));
    }
    final catalog = KidsPaletteCatalog(families: List<KidsPaletteFamily>.unmodifiable(families));
    if (catalog.colors.length != 54) throw FormatException('Expected 54 palette colors, got ${catalog.colors.length}.');
    return catalog;
  }

  Color _parseColor(String value) {
    if (!RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(value)) throw const FormatException('Palette color must be a six-digit hex value.');
    return Color(int.parse('FF${value.substring(1)}', radix: 16));
  }
}
