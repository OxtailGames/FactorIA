// What the engine makes of a tracked hand (docs/XR.md, "Bare hands"): how hard it pinches and grabs, where it points and
// pokes, and the compact form its joints take in a recording. Pure functions of the values, so a replay gets the same.
#pragma once

#include <string>
#include <string_view>

#include "fa/platform/xr_types.h"

namespace fa::xr {

// The first joint of each finger's chain (its metacarpal) and its length: 0 thumb, 1 index, 2 middle, 3 ring, 4 little.
inline constexpr int kFingers = 5;
int finger_first_joint(int finger);
int finger_joint_count(int finger);        // 4 for the thumb, 5 for the others
std::string_view finger_name(int finger);  // "thumb", "index", "middle", "ring", "little"

// 0 (apart) to 1 (touching) between the thumb's tip and the tip of `finger` (1..4). 0 for a hand nobody sees.
float pinch_strength(const HandJoints& hand, int finger);
// How far a finger is bent: 0 straight, 1 folded into the palm.
float finger_curl(const HandJoints& hand, int finger);
// 0 (open) to 1 (a fist). A pointing hand (index out) is no grab.
float grab_strength(const HandJoints& hand);
// Where the hand points when the runtime does not say: from the first knuckle of the index, along the palm.
Pose hand_aim(const HandJoints& hand);
// The tip of the index finger, what presses a button.
Pose hand_poke(const HandJoints& hand);

// A hand as a person holds it, around the place `grip` holds (the palm), for the simulated headset and for showing a
// hand whose joints nothing tracks. `amount` goes from the open hand (0) to the whole gesture (1).
enum class Gesture : u8 { Open, Pinch, Fist, Point };
std::string_view to_string(Gesture gesture);  // "open", "pinch", "fist", "point"
HandJoints make_hand(Hand side, const Pose& grip, Gesture gesture, float amount = 1);

// Fills what a tracked hand (source Hand) does not get from the runtime: with `asControllers`, pinching is the trigger
// and closing the hand the grip (and without, the controls stay at zero); grip and aim poses from the joints.
void complete_hand(HandState& hand, bool asControllers);

// Rounds a hand to the precision a recording keeps, which is far below what tracking sees: what the game reads is then
// exactly what a replay of it reads.
void quantise_hand(HandState& hand);
Pose quantised(const Pose& pose);

// The joints as short text (base64url): the wrist's place, and every joint around it to a tenth of a millimetre.
std::string encode_joints(const HandJoints& hand);
bool decode_joints(std::string_view text, HandJoints& hand);  // keeps the radii; false: not what encode_joints writes
std::string encode_radii(const HandJoints& hand);
bool decode_radii(std::string_view text, HandJoints& hand);

}  // namespace fa::xr
