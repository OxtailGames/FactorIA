// Skeletal animation without a GPU: sampling clips into poses, blending, skinning matrices, and the Animator system
// that plays them. The runtime calls update_animators() once per FIXED step (after physics, before the step's game
// events are dispatched), so animation, clip events and state machine transitions are deterministic and also run in
// headless runs. The renderer only READS Animator::palette (components.h): one skinning matrix per joint of
// each skin (palette = skin 0, skinPalettes = all), ready to upload as the joint matrices of a skinned draw.
//
// An Animator without a glTF model plays keyframed 2D clips instead (*.anim.json, anim_clip.h): it writes the fields the
// clips animate (Transform, Sprite, ...) of its entity and its descendants.
//
// ORDER IN THE FRAME. update_animators() runs once per fixed step, after physics and before the step's game events are
// dispatched and before anything is drawn (engine.cpp, "After the Animator"). When it returns the 2D pose of every
// Animator is in the components, and everything that must see that pose and still change it runs next, in this order:
// systems that solve on top of the animated pose (update_ik2d, bones2d.h), then skinning / drawing, which only read.
#pragma once

#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/scene/skeleton.h"
#include "fa/scene/world.h"

namespace fa {

struct Animator;  // components.h

// The clip the Animator plays under `name`: a clip file of its `clips` first, then the animations of its model. Null when
// it has none, or before the Animator ran its first step (the skeleton and the clip files are read then).
const AnimClip* animator_clip(const Animator& animator, std::string_view name);

Pose rest_pose(const SkeletonAsset& skeleton);
// Overwrites the nodes the clip animates; the others keep what `pose` has. Morph weight channels set `pose.weights` by target
// name. `time` is clamped to [0, clip.duration].
void sample_clip(const SkeletonAsset& skeleton, const AnimClip& clip, float time, Pose& pose);
// Per node: translation and scale lerp, rotation slerp. weight 0 = a, 1 = b. A morph weight both poses drive is lerped; one only a
// (or only b) drives is blended with 0.

Pose blend_poses(const Pose& a, const Pose& b, float weight);
// Writes the palettes of an Animator (palette, skinPalettes) from `pose`, a pose of the skeleton the Animator plays. The Animator's own
// update does it with the clip's pose (kept in rt.pose); update_ik3d does it again with the IK-adjusted copy.
// `derived`: the pose starts from the one written before and is computed again from it (BoneConstraints, SpringBones), so
// rt.baseSerial keeps naming that one.
void animator_apply_pose(Animator& animator, const Pose& pose, bool derived = false);
// Writes the morph weights of the Animator's current pose (rt.pose.weights) into the MorphWeights of entity `e` by name, adding the
// component the first time there is one to write. The rule: a target some playing clip drives is written every step the pose is built;
// a target the Animator wrote at its last step that no clip drives now (a cross-fade ended, another clip started without a fade, the
// Animator stopped) is written once with 0, its rest value, and then released: from the next step on the game's value stays. A target no
// clip ever drove is never touched. All meshes of the model share the entity's one MorphWeights: the same target name on two meshes is
// one weight. A non-finite weight is written as 0. The animation system calls it after every pose it builds.
void write_morph_weights(World& world, Entity e, Animator& animator);
// World (model-space) matrix of every node.
std::vector<Mat4> pose_globals(const SkeletonAsset& skeleton, const Pose& pose);
// The same into `out`, whose buffer is reused (a system that poses many characters per step keeps one).
void pose_globals_into(const SkeletonAsset& skeleton, const Pose& pose, std::vector<Mat4>& out);
// jointGlobal * inverseBind for each joint of `skin`; empty when the file has no such skin.
std::vector<Mat4> skin_palette(const SkeletonAsset& skeleton, const Pose& pose, int skin = 0);

// ----------------------------------------------------------------------------------------- update rate by distance --
// How far and how far apart the rendering camera sees an Animator with rateByDistance (graphics_preset.h: QualityLimits::animation*Distance).
struct AnimationRateLimits {
    float fullRateDistance = 100000.0f;  // metres: up to here the pose is rebuilt every step
    float bakedDistance = 100000.0f;     // up to here every 2nd step, beyond it every 4th
    // The size in pixels of the game target the cameras draw into (the viewport fractions of Camera count in it); 0 = not known. With it the
    // view cone has the camera's real shape (its vertical field of view and the aspect of its rectangle); without it, or for a camera that
    // counts its viewport in design pixels, the cone is wide enough for any aspect up to 4:1.
    Vec2 target{0.0f, 0.0f};
};
// Writes AnimatorRuntime::rateEvery of every Animator with rateByDistance from the first rendering camera (camera_query.h): by its distance
// from the camera, and 0 (not at all) while its position, with a margin of 3 m, is outside the camera's view cone (the half diagonal of the
// frustum, see AnimationRateLimits::target). No camera, or a camera that is
// not perspective, gives 1 (nothing skipped); an Animator without rateByDistance is set back to 1. Presentation state: it reads the camera, never
// the clock, and nothing it writes is saved or hashed. Run it once per step before update_animators.
void update_animation_rates(World& world, const AnimationRateLimits& limits);

// Builds now the pose a far or off-screen animator (rateByDistance) still owes: for a reader whose result must not depend
// on where the camera is (BoneAttachment, entity.animator.boneTransform). Does nothing when the pose is current.
void animator_catch_up(World& world, Entity e);

// ---------------------------------------------------------------------------------------------------- the system --
// Advances every active Animator by `dt` seconds (already multiplied by the time scale): state machine, clip time,
// cross-fade, clip events (pushed to world.events().game), pose and palette.
void update_animators(World& world, float dt);

// Starts `clip` (glTF animation name), cross-fading from the current pose over `fadeSeconds` (0 = cut). Playing the
// clip that already plays does nothing (it is not restarted). Starting a clip while a fade runs drops the older clip
// of that fade. Errors list the clip names ("did you mean").
Result<void> animator_play(World& world, Entity e, std::string_view clip, float fadeSeconds);
// Back to the bind pose and paused.
Result<void> animator_stop(World& world, Entity e);
// Sets a state machine parameter (number or bool). Unknown names are an error that lists the declared ones.
Result<void> animator_set(World& world, Entity e, std::string_view name, const Json& value);
// Makes a parameter true for the next update only (a one-shot input such as "jump").
Result<void> animator_trigger(World& world, Entity e, std::string_view name);
// Clip names with durations of the model the animator plays: [{"name", "duration"}]. For 2D clips: [{"name", "file",
// "duration", "loop"}] (a file that does not load has "error" instead of "duration").
Result<Json> animator_clips(World& world, Entity e);

// What the Animator is doing now (the command animator.state): the open states, what plays with its weight, the layers,
// the parameters and the last transitions. Reads only.
Result<Json> animator_describe(World& world, Entity e);

// What animator_scrub poses.
struct AnimatorScrub {
    std::string state;               // a state path; "" = the one that plays, else the start state
    std::optional<float> time;       // seconds into it; none = the time it has
    Json values = Json::object();    // parameters that differ from the Animator's
    std::vector<std::string> bones;  // glTF: bones whose position (model space) the result lists
};
// What the Animator shows at a time, evaluated on a copy of it: no event fires, the entity does not move and the world
// stays as it was.
Result<Json> animator_scrub(World& world, Entity e, const AnimatorScrub& request);

// 2D clips only (an Animator with `clips` and no glTF model):
// Poses the entity as clip `clip` is at `time` seconds (clamped to the clip) and leaves the Animator paused there. A
// later play() or an assignment to `clip` plays on.
Result<void> animator_sample(World& world, Entity e, std::string_view clip, float time);

// Aim offsets (anim3d.aim_offset): the yaw and pitch from a bone of the character to a world point, put into two
// parameters of the Animator.
struct AnimAim {
    float yawMin = -90.0f, yawMax = 90.0f;      // degrees the yaw stays in, positive to the character's left (+X)
    float pitchMin = -60.0f, pitchMax = 60.0f;  // degrees the pitch stays in, positive up
    float speed = 360.0f;                       // degrees per second the parameters move at most; 0: at once
    std::string yawParam = "aimYaw", pitchParam = "aimPitch";
    std::string from = "head";  // the bone or role the angles are measured from, at its rest place
};
// Moves the two parameters one step of `dt` seconds towards `point` and returns them (yaw, pitch). A point behind the
// character keeps the side it was aiming at. Changes nothing when it fails.
Result<Vec2> animator_aim(World& world, Entity e, Vec3 point, const AnimAim& aim, float dt);

// Layers (2D and glTF):
// Sets the weight (0..1) of the layer called `layer`. Weight 0 stops the layer, a rising weight starts it from its first
// pose. A layer of a glTF Animator takes the weight at once, or over `fadeSeconds` (2D layers refuse one).
Result<void> animator_set_layer_weight(World& world, Entity e, std::string_view layer, float weight,
                                       float fadeSeconds = 0.0f);
// How playLayer of a glTF Animator plays its clip.
struct AnimLayerPlay {
    bool once = false;      // play it once (from its start, even if it is already playing) and then fade back
    float fadeOut = -1.0f;  // seconds of that fade; < 0: the same as the fade in
};
// Plays `clip` on the layer (which has no `states`; one with them takes the path of a state), cross-fading over
// `fadeSeconds`; "" empties the layer. On a glTF Animator, a layer that plays nothing fades in from the pose below, and
// after `once` the layer goes back to the clip or blend it declares, or fades out when it declares none.
Result<void> animator_play_layer(World& world, Entity e, std::string_view layer, std::string_view clip,
                                 float fadeSeconds, const AnimLayerPlay& options = {});

}  // namespace fa
