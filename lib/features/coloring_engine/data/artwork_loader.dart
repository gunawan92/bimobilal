import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import '../domain/artwork_model.dart';

final class ArtworkLoadException implements Exception {
  const ArtworkLoadException(this.message);
  final String message;

  @override
  String toString() => 'ArtworkLoadException: $message';
}

final class ArtworkResourceCache {
  ArtworkResourceCache({this.maxModels = 32, this.maxImages = 8})
      : assert(maxModels > 0),
        assert(maxImages > 0);

  final int maxModels;
  final int maxImages;
  final Map<String, ArtworkModel> _models = <String, ArtworkModel>{};
  final Map<String, ui.Image> _images = <String, ui.Image>{};

  int get modelCount => _models.length;
  int get imageCount => _images.length;

  ArtworkModel? model(String path) => _models[path];

  void putModel(String path, ArtworkModel value) {
    _models.remove(path);
    _models[path] = value;
    while (_models.length > maxModels) {
      _models.remove(_models.keys.first);
    }
  }

  ui.Image? image(String path) => _images[path];

  void putImage(String path, ui.Image value) {
    _images.remove(path)?.dispose();
    _images[path] = value;
    while (_images.length > maxImages) {
      final oldest = _images.keys.first;
      _images.remove(oldest)?.dispose();
    }
  }

  void clear() {
    _models.clear();
    for (final image in _images.values) {
      image.dispose();
    }
    _images.clear();
  }

  void dispose() => clear();
}

final class ArtworkLoader {
  ArtworkLoader({AssetBundle? bundle, ArtworkResourceCache? cache})
      : _bundle = bundle ?? rootBundle,
        cache = cache ?? ArtworkResourceCache();

  final AssetBundle _bundle;
  final ArtworkResourceCache cache;
  bool _disposed = false;

  Future<ArtworkModel> load(String assetPath) async {
    _ensureActive();
    final cached = cache.model(assetPath);
    if (cached != null) return cached;
    try {
      final raw = await _bundle.loadString(assetPath);
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        throw const ArtworkLoadException('Root must be a JSON object.');
      }
      final model = _parseModel(decoded, assetPath);
      cache.putModel(assetPath, model);
      return model;
    } on ArtworkLoadException {
      rethrow;
    } on Object catch (error) {
      throw ArtworkLoadException('Unable to load $assetPath: $error');
    }
  }

  Future<ui.Image> loadRasterImage(String assetPath) async {
    _ensureActive();
    final cached = cache.image(assetPath);
    if (cached != null) return cached;
    final data = await _bundle.load(assetPath);
    final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    codec.dispose();
    cache.putImage(assetPath, frame.image);
    return frame.image;
  }

  void dispose() {
    if (_disposed) return;
    cache.dispose();
    _disposed = true;
  }

  ArtworkModel _parseModel(Map<String, dynamic> json, String assetPath) {
    final width = _number(json['width'], 'width', assetPath);
    final height = _number(json['height'], 'height', assetPath);
    final rawShapes = json['shapes'];
    if (rawShapes is! List) {
      throw ArtworkLoadException('$assetPath must contain a shapes array.');
    }
    final shapes = rawShapes.map((item) {
      if (item is! Map<String, dynamic>) {
        throw ArtworkLoadException('$assetPath contains a malformed shape.');
      }
      return _parseShape(item, assetPath);
    }).toList(growable: false);
    return ArtworkModel(
      schemaVersion: _integer(json['schemaVersion'], 'schemaVersion', assetPath),
      id: _string(json['id'], 'id', assetPath),
      title: _string(json['title'], 'title', assetPath),
      size: Size(width, height),
      backgroundColor: _color(json['backgroundColor'], 'backgroundColor', assetPath),
      shapes: shapes,
    );
  }

  ArtworkShape _parseShape(Map<String, dynamic> json, String assetPath) {
    final type = _enumValue(ArtworkShapeType.values, json['type'], 'type', assetPath);
    final layer = _enumValue(ArtworkLayer.values, json['layer'], 'layer', assetPath);
    final fill = json['fill'] == null ? null : _color(json['fill'], 'fill', assetPath);
    final stroke = json['stroke'] == null ? null : _color(json['stroke'], 'stroke', assetPath);
    final points = json['points'] == null ? <Offset>[] : _points(json['points'], assetPath);
    return ArtworkShape(
      id: _string(json['id'], 'shape.id', assetPath),
      layer: layer,
      type: type,
      rect: json['rect'] == null ? null : _rect(json['rect'], assetPath),
      center: json['center'] == null ? null : _point(json['center'], assetPath),
      radius: json['radius'] == null ? null : _number(json['radius'], 'radius', assetPath),
      points: points,
      regionId: json['regionId'] is int ? json['regionId'] as int : null,
      fill: fill,
      stroke: stroke,
      strokeWidth: json['strokeWidth'] == null
          ? 1
          : _number(json['strokeWidth'], 'strokeWidth', assetPath),
    );
  }

  String _string(Object? value, String field, String path) {
    if (value is String && value.isNotEmpty) return value;
    throw ArtworkLoadException('$path has an invalid $field.');
  }

  int _integer(Object? value, String field, String path) {
    if (value is int && value >= 1) return value;
    throw ArtworkLoadException('$path has an invalid $field.');
  }

  double _number(Object? value, String field, String path) {
    if (value is num && value.isFinite && value > 0) return value.toDouble();
    throw ArtworkLoadException('$path has an invalid $field.');
  }

  T _enumValue<T extends Enum>(List<T> values, Object? value, String field, String path) {
    if (value is String) {
      for (final candidate in values) {
        if (candidate.name == value) return candidate;
      }
    }
    throw ArtworkLoadException('$path has an invalid $field.');
  }

  Color _color(Object? value, String field, String path) {
    if (value is! String || !RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(value)) {
      throw ArtworkLoadException('$path has an invalid $field color.');
    }
    return Color(int.parse('FF${value.substring(1)}', radix: 16));
  }

  Offset _point(Object? value, String path) {
    final values = _pointValues(value, path);
    return Offset(values[0], values[1]);
  }

  List<Offset> _points(Object? value, String path) {
    if (value is! List) throw ArtworkLoadException('$path has invalid points.');
    return value.map((point) => _point(point, path)).toList(growable: false);
  }

  List<double> _pointValues(Object? value, String path) {
    if (value is List && value.length == 2 && value[0] is num && value[1] is num) {
      return <double>[(value[0] as num).toDouble(), (value[1] as num).toDouble()];
    }
    throw ArtworkLoadException('$path has an invalid point.');
  }

  Rect _rect(Object? value, String path) {
    if (value is List && value.length == 4 && value.every((item) => item is num)) {
      return Rect.fromLTWH(
        (value[0] as num).toDouble(),
        (value[1] as num).toDouble(),
        (value[2] as num).toDouble(),
        (value[3] as num).toDouble(),
      );
    }
    throw ArtworkLoadException('$path has an invalid rect.');
  }

  void _ensureActive() {
    if (_disposed) throw const ArtworkLoadException('Loader has been disposed.');
  }
}
