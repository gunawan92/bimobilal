import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kids_coloring/features/coloring_engine/providers/coloring_engine_providers.dart';

void main() {
  test('engine foundation exposes no implementation capabilities yet', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(
      container.read(engineFoundationStatusProvider),
      EngineFoundationStatus.readyForImplementation,
    );
    expect(container.read(engineCapabilitiesProvider).supportsCommands, false);
  });
}
