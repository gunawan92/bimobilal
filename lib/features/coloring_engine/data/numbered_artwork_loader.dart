// Private bundle injection is intentionally kept behind the loader boundary.
// ignore_for_file: prefer_initializing_formals

import 'dart:convert';
import 'package:flutter/services.dart';

import '../domain/color_by_number_contracts.dart';

final class NumberedArtworkDefinition {
  const NumberedArtworkDefinition({required this.artworkId, required this.regions, required this.palette});

  final String artworkId;
  final List<NumberedRegion> regions;
  final NumberedPalette palette;
}

final class NumberedArtworkLoadException implements Exception {
  const NumberedArtworkLoadException(this.message);
  final String message;
  @override
  String toString() => 'NumberedArtworkLoadException: $message';
}

final class NumberedArtworkLoader {
  const NumberedArtworkLoader({AssetBundle? bundle}) : _bundle = bundle;
  final AssetBundle? _bundle;

  Future<NumberedArtworkDefinition> load(String assetPath) async {
    try {
      final raw = await (_bundle ?? rootBundle).loadString(assetPath);
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) throw const NumberedArtworkLoadException('Root must be an object.');
      final id = decoded['artworkId'];
      final paletteData = decoded['palette'];
      final regionsData = decoded['regions'];
      if (id is! String || id.isEmpty || paletteData is! Map<String, dynamic> || regionsData is! List<dynamic>) {
        throw const NumberedArtworkLoadException('Missing artworkId, palette, or regions.');
      }
      final colors = <String, Color>{};
      final labels = <String, String>{};
      for (final entry in paletteData.entries) {
        final value = entry.value;
        if (value is! Map<String, dynamic> || value['color'] is! String) throw const NumberedArtworkLoadException('Malformed palette entry.');
        colors[entry.key] = _parseColor(value['color'] as String);
        if (value['label'] is String) labels[entry.key] = value['label'] as String;
      }
      final regions = <NumberedRegion>[];
      for (final value in regionsData) {
        if (value is! Map<String, dynamic> || value['regionId'] is! num || value['number'] is! num || value['requiredColorId'] is! String || value['anchor'] is! Map<String, dynamic>) {
          throw const NumberedArtworkLoadException('Malformed numbered region entry.');
        }
        final anchor = value['anchor'] as Map<String, dynamic>;
        if (anchor['x'] is! num || anchor['y'] is! num) throw const NumberedArtworkLoadException('Malformed region anchor.');
        regions.add(NumberedRegion(
          regionId: (value['regionId'] as num).toInt(),
          number: (value['number'] as num).toInt(),
          requiredColorId: value['requiredColorId'] as String,
          anchor: Offset((anchor['x'] as num).toDouble(), (anchor['y'] as num).toDouble()),
          label: value['label'] as String?,
        ));
      }
      return NumberedArtworkDefinition(artworkId: id, regions: regions, palette: NumberedPalette(colors: colors, labels: labels));
    } on NumberedArtworkLoadException {
      rethrow;
    } on Object catch (error) {
      throw NumberedArtworkLoadException('Could not load $assetPath: $error');
    }
  }

  Color _parseColor(String value) {
    final normalized = value.replaceFirst('#', '');
    final withAlpha = normalized.length == 6 ? 'FF$normalized' : normalized;
    final parsed = int.tryParse(withAlpha, radix: 16);
    if (parsed == null) throw const NumberedArtworkLoadException('Invalid palette color.');
    return Color(parsed);
  }
}
