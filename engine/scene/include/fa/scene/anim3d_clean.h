// Cleaning a 3D bone clip (an imported or hand-keyed one): remove jitter from the keys, find where the feet stand, plant them there,
// keep the root over the feet, and cut the keys that are not needed within an error budget. Pure and deterministic (+ - * / and fa::det
// maths, no clock, no random): the same clip gives the same bytes.
//
// HOW IT WORKS. The clip is sampled at `fps` into one dense linear key per frame (the loop seam is kept: a looping clip whose last key
// equals its first is filtered across it), then in this order: (1) a zero-phase Gaussian smoothing per track (rotations are averaged as
// quaternions, so no gimbal flips); (2) the stretches where a foot stands are found from the data (`detectContacts`): its height is
// near its lowest and its horizontal speed, relative to the ground (the clip's `groundSpeed`), is under a limit for a minimum time;
// (3) the root is pulled back to the box around the planted feet where it strays (`rootOverFeet`); (4) each foot is held where it
// stood before the root moved (the average planted position) with the two-bone solver of ik3d.h, blended in and out over a few frames (`lockFeet`);
// (5) keys are removed while the curve stays within `errorBudget` degrees (rotations) and `translationBudget` units (translations
// and scales). The result is a clip of linear keys; the first and last frame, the frames of the events and the edges of the
// contacts are always kept.
#pragma once

#include <string>
#include <vector>

#include "fa/core/types.h"
#include "fa/scene/anim3d.h"
#include "fa/scene/rig3d.h"

namespace fa {

struct CleanOptions {
    float jitter =
        0.0f;  // 0..1: strength of the smoothing (0 = none; 1 = a Gaussian of 3 frames, which also rounds real peaks)
    bool lockFeet = false;  // hold each foot still on the ground while its contact lasts (needs contacts)
    bool rootOverFeet =
        false;  // keep the root over the planted feet (no floating or sliding pelvis; needs contacts and lockFeet, which puts the feet back where they stood)
    bool detectContacts = false;  // find the foot contacts from the motion and put them in the clip
    bool mergeContacts =
        true;  // with detectContacts: keep the contacts the clip already has too (false = replace them)
    // With detectContacts: take each contact up to the frame the foot touches down and leaves (the speed measured
    // over the frames around a frame mixes the swing into the first and last ones). For sync markers.
    bool sharpContacts = false;
    float errorBudget =
        0.5f;  // degrees a rotation track may differ from the cleaned frames after key reduction (0 = exact)
    float translationBudget = 0.002f;  // model units a translation or scale track may differ after key reduction
    float fps = 30.0f;                 // frames per second of the work grid; also the finest key spacing of the result
    float contactHeight = 0.03f;       // model units: a foot is on the ground when this close to its lowest height
    float contactSpeed = 0.3f;    // model units per second: the fastest a planted foot may move relative to the ground
    float minContactTime = 0.1f;  // seconds a foot must stay down to count as a contact
    int blendFrames = 3;          // frames a lock takes to blend in and out at the ends of a contact
    float supportMargin =
        0.4f;  // model units the root may stray from the box around the planted feet (rootOverFeet); a walk's heel strike has the foot ~0.35 ahead of the pelvis
};

struct CleanTrackReport {
    std::string bone;
    std::string channel;  // rotation, translation or scale
    int keysBefore = 0;   // 0 = a track the cleaning added (a leg bone the foot lock had to turn)
    int keysAfter = 0;
    float maxError =
        0.0f;  // degrees (rotation) or units, between the source and the result over the frames of the grid
};

struct CleanReport {
    int keysBefore = 0,
        keysAfter =
            0;  // keysBefore counts the keys of the tracks that play: a repeated bone and channel counts once (the last)
    float maxRotationError =
        0.0f;  // degrees, over every rotation track and frame: how far the result is from the source
    float footSkateBefore = 0.0f,
          footSkateAfter = 0.0f;  // model units per second a planted foot slides, mean over contacts
    float worstSlideBefore = 0.0f, worstSlideAfter = 0.0f;  // model units, the largest slide of any planted foot
    float groundSpeed = 0.0f;                               // the ground speed the result carries
    struct FootContacts {
        std::string bone;
        int contacts = 0;
    };
    std::vector<FootContacts> feet;  // contacts of the result per foot of the rig
    std::vector<CleanTrackReport> tracks;
    std::vector<std::string> notes;
};

struct CleanResult {
    Anim3DClip clip;
    CleanReport report;
};

// How much each foot slides while its contact says it is planted. The ground is taken to move under the character at the clip's
// `groundSpeed` (backwards along +Z in the model's frame), so a foot that stands still on the ground has a slide of 0.
struct FootSkateReport {
    struct Foot {
        std::string bone;
        float from = 0.0f, to = 0.0f;  // the contact, seconds
        float slidePerSecond =
            0.0f;  // model units per second: the horizontal path of the foot over the contact / its length
        float worstSlide = 0.0f;  // model units, the largest horizontal distance from where the contact began
        bool known = true;        // false: the rig has no bone `bone`, so the contact was not measured (slide 0)
    };
    std::vector<Foot> feet;  // one entry per contact of the clip, in the clip's order (also the ones of unknown bones)
    std::string worstBone;   // the foot of the largest worstSlide ("" = no contacts)
    float worstSlide = 0.0f;
};

// Cleans the clip for the rig. An Error says what cannot be done (a clip with no contacts cannot lock feet) and how to fix it.
Result<CleanResult> clean_anim3d(const Anim3DClip& clip, const Rig3D& rig, const CleanOptions& options);
// Measures the foot skate of the clip on the rig.
FootSkateReport foot_skate(const Anim3DClip& clip, const Rig3D& rig);

}  // namespace fa
