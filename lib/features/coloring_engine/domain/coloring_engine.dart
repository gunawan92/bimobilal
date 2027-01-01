/// Public boundary for the reusable Coloring Engine.
///
/// Phase 1.1 intentionally defines contracts only. Rendering algorithms,
/// brush input, flood fill, masks, and gameplay are Phase 1.2+ concerns.
abstract interface class ColoringEngine {
  EngineCapabilities get capabilities;
}

final class EngineCapabilities {
  const EngineCapabilities({
    this.supportsRasterLayers = false,
    this.supportsRegionMasks = false,
    this.supportsCommands = false,
  });

  final bool supportsRasterLayers;
  final bool supportsRegionMasks;
  final bool supportsCommands;
}
