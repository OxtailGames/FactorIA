// The constexpr path of core/features.h: a translation unit of a build that fixes its profile. In a normal tree this file
// fixes a mask of its own (Terrain and Video) before the include; in a playable tree (the compiler already defines
// FA_FEATURES_FIXED for every file) it keeps the tree's mask, because a second definition of the inline player_features()
// with another body would be an ODR violation. The checks below are about the mask, whichever it is.
#include <doctest.h>

#ifndef FA_FEATURES_FIXED
#define FA_FEATURES_FIXED ((1u << 2) | (1u << 14))
#endif

#include "fa/core/features.h"

using namespace fa;

static_assert(kFeaturesFixed, "FA_FEATURES_FIXED makes the profile a compile-time value");
static_assert(player_features().mask() == (static_cast<std::uint64_t>(FA_FEATURES_FIXED) & FeatureSet::full().mask()));
static_assert(player_features().has(Feature::Terrain) == bool((FA_FEATURES_FIXED >> 2) & 1u));
static_assert(player_features().has(Feature::Video) == bool((FA_FEATURES_FIXED >> 14) & 1u));
static_assert(player_features().has(Feature::Mesh3D) == bool((FA_FEATURES_FIXED >> 0) & 1u));
static_assert(FeatureSet::playable().count() == 0 && FeatureSet::full().count() == kFeatureCount);

// feature_on ignores its set in a fixed build: a constant expression whatever the caller passes.
static_assert(feature_on(FeatureSet::full(), Feature::Mesh3D) == player_features().has(Feature::Mesh3D));
static_assert(feature_on(FeatureSet::none(), Feature::Terrain) == player_features().has(Feature::Terrain));
static_assert(feature_on(FeatureSet::none(), Feature::Terrain) == bool((FA_FEATURES_FIXED >> 2) & 1u));
static_assert(!feature_on(FeatureSet::full(), Feature::PlatformServices));

namespace {
// A function that takes the profile as a parameter, like register_builtin_components(r, fs): the guard folds without inlining.
constexpr int pick_from(FeatureSet fs) {
    if (feature_on(fs, Feature::PlatformServices)) return 1;
    return 2;
}
static_assert(pick_from(FeatureSet::full()) == 2);

// The shape the engine uses: a condition the compiler knows, so the else branch is the only one that stays.
constexpr int pick() {
    if (player_features().has(Feature::PlatformServices)) return 1;
    return 2;
}
}  // namespace

TEST_CASE("features: a build with a fixed profile decides at compile time") {
    constexpr FeatureSet fixed = player_features();
    CHECK(fixed.mask() == (static_cast<std::uint64_t>(FA_FEATURES_FIXED) & FeatureSet::full().mask()));
    static_assert(pick() == 2, "PlatformServices is not in the mask of this file or of a playable tree");
    CHECK(pick() == 2);
}
