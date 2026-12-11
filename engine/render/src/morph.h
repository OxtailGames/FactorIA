// Constants of the morph targets (blend shapes) of the renderer (M108.1). The layout of the delta texture and the blend shader
// belong to the package that draws them (P4); this header only holds what the packages share.
#pragma once

namespace fa {

// The most morph targets one mesh may have in the renderer, whatever the quality preset says (QualityLimits::maxActiveMorphTargets
// caps how many are blended per frame; a mesh with more targets than this keeps its first ones and says so).
inline constexpr int kMorphMaxTargetsHard = 64;

}  // namespace fa
