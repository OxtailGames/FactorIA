// Cleaning a 3D bone clip (an imported or hand-keyed one): remove jitter from the keys, plant the feet where the clip's contacts say
// they stand, keep the root over the feet, and report how far the result is from the source. Pure and deterministic: the same clip
// gives the same bytes. NOT BUILT YET: clean_anim3d returns an error and foot_skate an empty report until their package fills them in.
#pragma once

#include <string>
#include <vector>

#include "fa/core/types.h"
#include "fa/scene/anim3d.h"
#include "fa/scene/rig3d.h"

namespace fa {

struct CleanOptions {
    float jitter = 0.0f;    // 0 = keep every key; above 0, the strength (0..1) of the smoothing that removes noisy keys
    bool lockFeet = false;  // hold each foot still on the ground while its contact lasts
    bool rootOverFeet = false;  // keep the root between the planted feet (no floating or sinking pelvis)
    float errorBudget = 0.5f;   // degrees (rotation) the cleaned clip may differ from the source at any key
    float fps = 30.0f;          // keys per second of the result
};

struct CleanReport {
    int keysBefore = 0, keysAfter = 0;
    float maxRotationError = 0.0f;                        // degrees, over every bone and key
    float footSkateBefore = 0.0f, footSkateAfter = 0.0f;  // model units a planted foot slides per second
    std::vector<std::string> notes;
};

struct CleanResult {
    Anim3DClip clip;
    CleanReport report;
};

// How much each foot slides while its contact says it is planted.
struct FootSkateReport {
    struct Foot {
        std::string bone;
        float slidePerSecond = 0.0f;  // model units per second, average over the contact
        float worstSlide = 0.0f;      // model units, the largest distance from where the contact began
    };
    std::vector<Foot> feet;
};

// Cleans the clip for the rig. An Error says what cannot be done (a clip with no contacts cannot lock feet) and how to fix it.
Result<CleanResult> clean_anim3d(const Anim3DClip& clip, const Rig3D& rig, const CleanOptions& options);
// Measures the foot skate of the clip on the rig.
FootSkateReport foot_skate(const Anim3DClip& clip, const Rig3D& rig);

}  // namespace fa
