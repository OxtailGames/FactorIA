// Which built-in components belong to a Feature (docs/design/ARCHITECTURE_CORE.md, "Feature profiles").
#pragma once

#include <span>
#include <string_view>

#include "fa/core/features.h"

namespace fa {

class TypeRegistry;

// A built-in component that a profile can leave out: its registered name (exactly what register_builtin_components passes to
// r.add) and the feature it belongs to.
struct ComponentFeature {
    std::string_view name;
    Feature feature;
};

// The one list of those components, in registration order. Static data: it does not depend on what is registered, so the CLI
// (the export check of a playable ad) reads it in a process that registers every feature. Components of no feature (2D, UI,
// Camera, MusicPlayer, PostProcess, SceneSettings, SpringBones2D...) are not listed. A new component of a feature goes here AND
// inside the registration block that is guarded by that feature (a test compares the two).
std::span<const ComponentFeature> component_features();

// The feature of a component name (exact spelling), or false when the name belongs to no feature.
bool component_feature_of(std::string_view name, Feature& out);

// The error for a component the profile leaves out, found at `at` ("scenes/a.scene.json#/entities/3/components/Light"): the text of
// feature_unavailable_error with "it from <at>" as the way out. The scene loader (a player without the feature) and the export check
// of a playable ad (the full CLI, which reads the names from the table above) both call it, so they say the same words.
Error component_unavailable_error(std::string_view name, Feature feature, std::string_view at);

// Records every name of `feature` in the table as unavailable in `r` (the `else` of a guarded registration block). Names that
// are registered are left alone.
void mark_feature_components_unavailable(TypeRegistry& r, Feature feature);

}  // namespace fa
