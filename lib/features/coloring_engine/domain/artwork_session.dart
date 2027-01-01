import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';

import 'drawing_contracts.dart';
import 'fill_contracts.dart';

const currentSessionSchemaVersion = 1;

final class ArtworkSession {
  const ArtworkSession({
    required this.schemaVersion,
    required this.artworkId,
    required this.artworkVersion,
    required this.savedAt,
    required this.drawing,
    required this.regionColors,
    this.rasterBuffer,
  });

  final int schemaVersion;
  final String artworkId;
  final String artworkVersion;
  final DateTime savedAt;
  final DrawingSnapshot drawing;
  final RegionColorState regionColors;
  final RasterBuffer? rasterBuffer;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'schemaVersion': schemaVersion,
        'artworkId': artworkId,
        'artworkVersion': artworkVersion,
        'savedAt': savedAt.toUtc().toIso8601String(),
        'drawing': {
          'revision': drawing.revision,
          'strokes': drawing.strokes.map(_strokeToJson).toList(growable: false),
        },
        'regionColors': regionColors.colors.map((key, value) => MapEntry(key.toString(), value.toARGB32())),
        if (rasterBuffer != null) 'raster': _rasterToJson(rasterBuffer!),
      };

  String encode() => jsonEncode(toJson());

  static ArtworkSession decode(String raw) {
    try {
      final value = jsonDecode(raw);
      if (value is! Map<String, dynamic>) throw const FormatException('Session root must be an object.');
      final schemaVersion = value['schemaVersion'];
      if (schemaVersion != currentSessionSchemaVersion) throw UnsupportedSessionSchemaException(schemaVersion);
      final artworkId = value['artworkId'];
      final artworkVersion = value['artworkVersion'];
      final savedAt = value['savedAt'];
      final drawing = value['drawing'];
      final colors = value['regionColors'];
      if (artworkId is! String || artworkVersion is! String || savedAt is! String || drawing is! Map<String, dynamic> || colors is! Map<String, dynamic>) {
        throw const FormatException('Session fields are malformed.');
      }
      final strokesData = drawing['strokes'];
      if (strokesData is! List<dynamic> || drawing['revision'] is! num) throw const FormatException('Drawing state is malformed.');
      final strokes = strokesData.map(_strokeFromJson).toList(growable: false);
      final regionColors = <int, Color>{};
      for (final entry in colors.entries) {
        final id = int.tryParse(entry.key);
        if (id == null || entry.value is! num) throw const FormatException('Region color state is malformed.');
        regionColors[id] = Color((entry.value as num).toInt());
      }
      return ArtworkSession(
        schemaVersion: schemaVersion as int,
        artworkId: artworkId,
        artworkVersion: artworkVersion,
        savedAt: DateTime.parse(savedAt),
        drawing: DrawingSnapshot(strokes: strokes, activeStrokes: const [], revision: (drawing['revision'] as num).toInt()),
        regionColors: RegionColorState(Map<int, Color>.unmodifiable(regionColors)),
        rasterBuffer: value['raster'] is Map<String, dynamic> ? _rasterFromJson(value['raster'] as Map<String, dynamic>) : null,
      );
    } on UnsupportedSessionSchemaException {
      rethrow;
    } on Object catch (error) {
      throw SessionFormatException(error.toString());
    }
  }

  static Map<String, dynamic> _strokeToJson(Stroke stroke) => <String, dynamic>{
        'id': stroke.id,
        'tool': stroke.tool.name,
        'color': stroke.color.toARGB32(),
        'size': stroke.size,
        'points': stroke.points.map((point) => <String, dynamic>{'x': point.position.dx, 'y': point.position.dy, 'pressure': point.pressure}).toList(growable: false),
      };

  static Stroke _strokeFromJson(dynamic value) {
    if (value is! Map<String, dynamic> || value['id'] is! String || value['tool'] is! String || value['color'] is! num || value['size'] is! num || value['points'] is! List<dynamic>) {
      throw const FormatException('Stroke is malformed.');
    }
    final tool = DrawingTool.values.where((item) => item.name == value['tool']).firstOrNull;
    if (tool == null) throw const FormatException('Stroke tool is invalid.');
    final points = (value['points'] as List<dynamic>).map((point) {
      if (point is! Map<String, dynamic> || point['x'] is! num || point['y'] is! num) throw const FormatException('Stroke point is malformed.');
      return StrokePoint(position: Offset((point['x'] as num).toDouble(), (point['y'] as num).toDouble()), pressure: (point['pressure'] as num?)?.toDouble() ?? 1);
    }).toList(growable: false);
    return Stroke(id: value['id'] as String, tool: tool, color: Color((value['color'] as num).toInt()), size: (value['size'] as num).toDouble(), points: points);
  }

  static Map<String, dynamic> _rasterToJson(RasterBuffer buffer) => <String, dynamic>{
        'width': buffer.width,
        'height': buffer.height,
        'pixels': base64Encode(Uint8List.view(buffer.pixels.buffer)),
      };

  static RasterBuffer _rasterFromJson(Map<String, dynamic> value) {
    if (value['width'] is! num || value['height'] is! num || value['pixels'] is! String) throw const FormatException('Raster state is malformed.');
    final bytes = base64Decode(value['pixels'] as String);
    final pixels = Uint32List.view(Uint8List.fromList(bytes).buffer);
    return RasterBuffer(width: (value['width'] as num).toInt(), height: (value['height'] as num).toInt(), pixels: pixels);
  }
}

final class ArtworkProgress {
  const ArtworkProgress({required this.artworkId, required this.artworkVersion, required this.completedRegionIds, required this.savedAt});

  final String artworkId;
  final String artworkVersion;
  final Set<int> completedRegionIds;
  final DateTime savedAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'schemaVersion': currentSessionSchemaVersion,
        'artworkId': artworkId,
        'artworkVersion': artworkVersion,
        'completedRegionIds': completedRegionIds.toList()..sort(),
        'savedAt': savedAt.toUtc().toIso8601String(),
      };

  static ArtworkProgress fromJson(Map<String, dynamic> value) {
    if (value['schemaVersion'] != currentSessionSchemaVersion || value['artworkId'] is! String || value['artworkVersion'] is! String || value['completedRegionIds'] is! List<dynamic> || value['savedAt'] is! String) {
      throw const SessionFormatException('Progress fields are malformed or unsupported.');
    }
    final ids = <int>{};
    for (final id in value['completedRegionIds'] as List<dynamic>) {
      if (id is! num) throw const SessionFormatException('Progress region ID is malformed.');
      ids.add(id.toInt());
    }
    return ArtworkProgress(
      artworkId: value['artworkId'] as String,
      artworkVersion: value['artworkVersion'] as String,
      completedRegionIds: Set<int>.unmodifiable(ids),
      savedAt: DateTime.parse(value['savedAt'] as String),
    );
  }
}

final class UnsupportedSessionSchemaException implements Exception {
  const UnsupportedSessionSchemaException(this.version);
  final Object? version;
  @override
  String toString() => 'UnsupportedSessionSchemaException: $version';
}

final class SessionFormatException implements Exception {
  const SessionFormatException(this.message);
  final String message;
  @override
  String toString() => 'SessionFormatException: $message';
}
