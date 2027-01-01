import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kids_coloring/features/coloring_engine/application/color_by_number_session_controller.dart';
import 'package:kids_coloring/features/coloring_engine/data/numbered_artwork_loader.dart';
import 'package:kids_coloring/features/coloring_engine/domain/color_by_number_contracts.dart';
import 'package:kids_coloring/features/coloring_engine/domain/fill_contracts.dart';
import 'package:kids_coloring/features/coloring_engine/engine/color_by_number_engine.dart';

RegionMask _mask() => RegionMask(
      width: 4,
      height: 2,
      regionIds: Uint16List.fromList(<int>[1, 1, 2, 2, 1, 1, 2, 2]),
      regions: const <int, RegionDefinition>{
        1: RegionDefinition(id: 1, name: 'Left'),
        2: RegionDefinition(id: 2, name: 'Right'),
      },
    );

ColorByNumberEngine _engine() => ColorByNumberEngine(
      mask: _mask(),
      artworkSize: const Size(4, 2),
      regions: const <NumberedRegion>[
        NumberedRegion(regionId: 1, number: 1, requiredColorId: 'red', anchor: Offset(1, 1)),
        NumberedRegion(regionId: 2, number: 2, requiredColorId: 'blue', anchor: Offset(3, 1)),
      ],
      palette: const NumberedPalette(
        colors: <String, Color>{'red': Color(0xFFE53935), 'blue': Color(0xFF1565C0)},
      ),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('rejects incorrect colors without changing region state', () {
    final engine = _engine()..selectColor('blue');
    final result = engine.tap(const Offset(0, 0));
    expect(result.code, ColorByNumberResultCode.incorrectColor);
    expect(engine.progress.completedRegions, 0);
    expect(engine.regionColors.colors, isEmpty);
  });

  test('fills matching regions and emits completion only on transition', () {
    final engine = _engine();
    engine.selectColor('red');
    expect(engine.tap(const Offset(0, 0)).accepted, isTrue);
    expect(engine.progress.percentage, 50);
    expect(engine.tap(const Offset(0, 0)).code, ColorByNumberResultCode.alreadyCompleted);
    engine.selectColor('blue');
    final completed = engine.tap(const Offset(3, 1));
    expect(completed.completionTransition, isTrue);
    expect(engine.progress.isComplete, isTrue);
    expect(engine.tap(const Offset(3, 1)).completionTransition, isFalse);
  });

  test('supports shared colors, invalid coordinates, and progress recalculation', () {
    final engine = ColorByNumberEngine(
      mask: _mask(),
      artworkSize: const Size(4, 2),
      regions: const <NumberedRegion>[
        NumberedRegion(regionId: 1, number: 1, requiredColorId: 'red', anchor: Offset(1, 1)),
        NumberedRegion(regionId: 2, number: 2, requiredColorId: 'red', anchor: Offset(3, 1)),
      ],
      palette: const NumberedPalette(colors: <String, Color>{'red': Color(0xFFE53935)}),
    )..selectColor('red');
    expect(engine.tap(const Offset(-1, 0)).code, ColorByNumberResultCode.invalidRegion);
    engine.tap(const Offset(0, 0));
    engine.tap(const Offset(3, 1));
    expect(engine.progress.percentage, 100);
    engine.eraseRegion(1);
    expect(engine.progress.percentage, 50);
  });

  test('loads the original numbered fixture and rejects malformed metadata', () async {
    const loader = NumberedArtworkLoader();
    final definition = await loader.load('assets/artwork/butterfly_numbered.json');
    expect(definition.regions, hasLength(3));
    expect(definition.palette.colorFor('red'), isNotNull);

    final bundle = _MapAssetBundle(<String, String>{'bad.json': '{"artworkId":"x","regions":[]}'});
    await expectLater(
      NumberedArtworkLoader(bundle: bundle).load('bad.json'),
      throwsA(isA<NumberedArtworkLoadException>()),
    );
  });

  test('session controller recalculates after erasing a completed region', () {
    final controller = ColorByNumberSessionController();
    addTearDown(controller.dispose);
    controller.configure(
      definition: const NumberedArtworkDefinition(
        artworkId: 'test',
        regions: <NumberedRegion>[
          NumberedRegion(regionId: 1, number: 1, requiredColorId: 'red', anchor: Offset(1, 1)),
          NumberedRegion(regionId: 2, number: 2, requiredColorId: 'blue', anchor: Offset(3, 1)),
        ],
        palette: NumberedPalette(colors: <String, Color>{'red': Color(0xFFE53935), 'blue': Color(0xFF1565C0)}),
      ),
      mask: _mask(),
      artworkSize: const Size(4, 2),
    );
    controller.selectColor('red');
    controller.tap(const Offset(0, 0));
    expect(controller.snapshot!.progress.completedRegions, 1);
    controller.eraseRegion(1);
    expect(controller.snapshot!.progress.completedRegions, 0);
  });
}

final class _MapAssetBundle extends CachingAssetBundle {
  _MapAssetBundle(this.values);
  final Map<String, String> values;

  @override
  Future<ByteData> load(String key) async {
    final value = values[key];
    if (value == null) throw StateError('missing $key');
    return ByteData.view(Uint8List.fromList(value.codeUnits).buffer);
  }
}
