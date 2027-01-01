import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart';

import '../domain/fill_contracts.dart';

final class RegionMaskLoader {
  RegionMaskLoader({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  Future<RegionMask> load(String assetPath) async {
    final raw = await _bundle.loadString(assetPath);
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) throw const FormatException('Region mask root must be an object.');
    final width = decoded['width'];
    final height = decoded['height'];
    final runs = decoded['runs'];
    if (width is! int || height is! int || runs is! List) {
      throw const FormatException('Region mask requires width, height, and runs.');
    }
    final ids = <int>[];
    for (final run in runs) {
      if (run is! List || run.length != 2 || run[0] is! int || run[1] is! int || run[1] <= 0) {
        throw const FormatException('Region mask contains an invalid run.');
      }
      ids.addAll(List<int>.filled(run[1] as int, run[0] as int));
    }
    final regionMap = <int, RegionDefinition>{};
    final rawRegions = decoded['regions'];
    if (rawRegions is Map<String, dynamic>) {
      for (final entry in rawRegions.entries) {
        final id = int.tryParse(entry.key);
        final name = entry.value;
        if (id != null && name is String) regionMap[id] = RegionDefinition(id: id, name: name);
      }
    }
    return RegionMask(
      width: width,
      height: height,
      regionIds: Uint16List.fromList(ids),
      regions: regionMap,
    );
  }
}
