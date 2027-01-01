import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_coloring/features/coloring_engine/data/artwork_loader.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads original butterfly artwork metadata from the asset bundle', () async {
    final loader = ArtworkLoader();
    final artwork = await loader.load('assets/artwork/butterfly.json');

    expect(artwork.id, 'original_butterfly_01');
    expect(artwork.size.width, 1000);
    expect(artwork.shapes, isNotEmpty);
    loader.dispose();
  });

  test('reports missing artwork assets', () async {
    final loader = ArtworkLoader(bundle: _MapAssetBundle(const <String, String>{}));

    expect(
      () => loader.load('assets/artwork/missing.json'),
      throwsA(isA<ArtworkLoadException>()),
    );
    loader.dispose();
  });

  test('reports malformed artwork assets', () async {
    final loader = ArtworkLoader(
      bundle: _MapAssetBundle(const <String, String>{'bad.json': '{"id":"bad"}'}),
    );

    expect(
      () => loader.load('bad.json'),
      throwsA(isA<ArtworkLoadException>()),
    );
    loader.dispose();
  });

  test('dispose clears the model cache and rejects future loads', () async {
    final loader = ArtworkLoader();
    await loader.load('assets/artwork/geometric.json');
    expect(loader.cache.model('assets/artwork/geometric.json'), isNotNull);

    loader.dispose();

    expect(loader.cache.model('assets/artwork/geometric.json'), isNull);
    expect(
      () => loader.load('assets/artwork/geometric.json'),
      throwsA(isA<ArtworkLoadException>()),
    );
  });
}

final class _MapAssetBundle extends CachingAssetBundle {
  _MapAssetBundle(this.values);
  final Map<String, String> values;

  @override
  Future<ByteData> load(String key) async {
    final value = values[key];
    if (value == null) throw FlutterError('Missing $key');
    return ByteData.view(Uint8List.fromList(value.codeUnits).buffer);
  }
}
