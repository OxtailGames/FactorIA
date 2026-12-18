// Faces that speak and feel (M108): the shared vocabulary of lip sync, eyes and moods, and the two documents that carry it.
//   * Viseme: the 15 mouth shapes of a voice (sil PP FF TH DD kk CH SS nn RR aa E I O U, the Oculus set).
//   * FaceChannel: abstract face controls (blink, brows, jaw, smile, look...) that a mood, the eyes and the visemes drive, and that
//     map to morph targets (with aliases for imported faces), Puppet2D parameters or sprite frames.
//   * `*.visemes.json` (`factoria.visemes/1`): the timed visemes of one voice clip; `sample_visemes` gives the blend at a time.
// GPU-free and deterministic: no clock, no randomness. docs/animation/ANIMATION_FACES.md explains it for users.
#pragma once

#include <array>
#include <cstdint>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa {

// ------------------------------------------------------------------------------------------------------------------ visemes --

enum class Viseme : std::uint8_t { sil, PP, FF, TH, DD, kk, CH, SS, nn, RR, aa, E, I, O, U, Count };
inline constexpr int kVisemeCount = int(Viseme::Count);

// One weight per viseme, indexed by int(Viseme).
using VisemeWeights = std::array<float, kVisemeCount>;

// The canonical name: "sil", "PP", "FF", "TH", "DD", "kk", "CH", "SS", "nn", "RR", "aa", "E", "I", "O", "U" ("" for Count).
std::string_view viseme_name(Viseme v);
// Every canonical name in enum order (for did-you-mean lists).
const std::vector<std::string>& viseme_names();
// The viseme called `name`, ignoring case ("pp", "PP" and "Pp" are PP). Nothing for any other text.
std::optional<Viseme> parse_viseme(std::string_view name);
// The name of the morph target the engine's own faces use for `v`: "viseme_" + the lowercase name ("viseme_pp", "viseme_aa").
std::string_view viseme_morph_name(Viseme v);

// ------------------------------------------------------------------------------------------------------------ face channels --

// The face controls that moods, eyes and visemes write. Each is 0..1 except lookX and lookY (-1..1).
enum class FaceChannel : std::uint8_t {
    blinkL,       // the left eyelid closes (1 = closed); "left" is the character's left
    blinkR,       // the right eyelid closes
    squintL,      // the cheek pushes the lower left lid up (a smile in the eyes, a glare)
    squintR,      //
    browUpL,      // the outer left brow rises
    browUpR,      //
    browDown,     // both brows are pulled down and together (a frown, anger)
    browInnerUp,  // the inner ends of both brows rise (worry, sadness)
    lookX,        // eyes turn on the CHARACTER's side, like Puppet2D.headTurn, in 3D and 2D: -1 its left, +1 its right
    lookY,        // eyes turn: -1 down, +1 up
    jawOpen,      // the jaw drops
    smile,        // the corners of the mouth go up
    frown,        // the corners of the mouth go down
    mouthRound,   // the lips round and push forward ('o', 'u')
    mouthWide,    // the lips stretch sideways ('ee')
    sneer,        // the nose wrinkles and the upper lip rises (disgust)
    cheekPuff,    // the cheeks inflate (pp, b, m)
    Count
};
inline constexpr int kFaceChannelCount = int(FaceChannel::Count);

// One weight per channel, indexed by int(FaceChannel).
using FaceWeights = std::array<float, kFaceChannelCount>;

// The canonical name: "blinkL", "blinkR", "squintL", "squintR", "browUpL", "browUpR", "browDown", "browInnerUp", "lookX", "lookY",
// "jawOpen", "smile", "frown", "mouthRound", "mouthWide", "sneer", "cheekPuff" ("" for Count).
std::string_view face_channel_name(FaceChannel c);
const std::vector<std::string>& face_channel_names();
// The channel called `name`, ignoring case. Nothing for any other text.
std::optional<FaceChannel> parse_face_channel(std::string_view name);
// True for the channels that shape the mouth (jawOpen, smile, frown, mouthRound, mouthWide, cheekPuff): the ones a voice takes over
// while it speaks. The eyes, the brows, sneer and the looks are not.
bool face_channel_is_mouth(FaceChannel c);

// ------------------------------------------------------------------------------------------------------- viseme -> shapes --

// What a viseme does to the mouth channels: a face that has only channel targets (jawOpen, mouthRound...) still speaks by
// blending these (weight per viseme x this table, summed and clamped to 0..1). Only mouth channels are non-zero.
const FaceWeights& viseme_channel_weights(Viseme v);

// What a viseme does to the mouth of a Puppet2D (mouthOpen 0..1, mouthSmile -1..1, mouthRound 0..1).
struct VisemePuppet {
    float mouthOpen = 0.0f;
    float mouthSmile = 0.0f;
    float mouthRound = 0.0f;
};
VisemePuppet viseme_puppet_params(Viseme v);

// A sprite that has frames for only some visemes (bit `int(Viseme)` of `presentMask` set = it has one). Returns `v` when it is
// present, else the nearest present one along a fixed chain per viseme (docs/animation/ANIMATION_FACES.md, "Sprite faces"):
//   PP: sil nn DD | FF: TH SS DD | TH: DD SS nn | DD: nn TH kk SS | kk: DD nn CH aa | CH: SS DD kk nn | SS: CH DD I | nn: DD kk TH
//   RR: O U DD | aa: E O I | E: I aa | I: E aa | O: U aa | U: O aa | sil: (none)
// and `sil` when nothing on the chain is present (even if `sil` itself is not: the mouth rests closed).
Viseme viseme_fallback(Viseme v, std::uint32_t presentMask);

// The viseme with the most weight (the lowest enum value wins a tie; sil when every weight is 0).
Viseme viseme_dominant(const VisemeWeights& w);
// How much of the weight is a sound: the sum of every non-sil weight, 0..1.
float viseme_activity(const VisemeWeights& w);

// ------------------------------------------------------------------------------------------------- imported-face aliases --

// Which targets of a face drive each viseme and channel (`resolve_face_morphs`). Indices into the target list that was given, each
// list ascending without repeats.
struct FaceMorphMap {
    std::array<std::vector<int>, kVisemeCount> viseme;
    std::array<std::vector<int>, kFaceChannelCount> channel;
    // lookX and lookY: the targets that turn the eyes the NEGATIVE way (lookLeft, lookDown); `channel[lookX]` holds the positive
    // ones (lookRight, lookUp). Empty for every other channel.
    std::array<std::vector<int>, kFaceChannelCount> channelNegative;

    // True when some target drives a viseme / a channel.
    bool has_visemes() const;
    bool has_channels() const;
};

// Finds the targets of an imported or generated face by name, ignoring case. Accepted names:
//   visemes   viseme_<name> (the engine's and the Oculus set), the bare name ("aa", "PP") and the VRM vowels aa ih ou ee oh
//   channels  blink_l blink_r blinkLeft blinkRight eyeBlinkLeft eyeBlinkRight (and "blink" for both), eyeSquintLeft/Right,
//             browUp (both) browOuterUpLeft/Right browUp_l browUp_r, browDown browDownLeft browDownRight, browInnerUp,
//             lookLeft lookRight lookUp lookDown, jawOpen, smile mouthSmile mouthSmileLeft/Right, frown mouthFrownLeft/Right,
//             mouthRound mouthFunnel mouthPucker, mouthWide mouthStretchLeft/Right, sneer noseSneerLeft/Right, cheekPuff
// The full table is `face_alias_table()` in viseme.cpp and docs/animation/ANIMATION_FACES.md, "Names of the targets". Deterministic: the same
// names give the same map.
FaceMorphMap resolve_face_morphs(const std::vector<std::string>& targetNames);

// -------------------------------------------------------------------------------------------------------- visemes document --

inline constexpr std::string_view kVisemesFormat = "factoria.visemes/1";
// The most cues a document may hold (an hour of fast speech is about 40 000); more is an error before anything is allocated.
inline constexpr std::size_t kMaxVisemeCues = 100000;
// The longest `seconds` a document may declare (24 hours).
inline constexpr double kMaxVisemeSeconds = 86400.0;
// Cues are at least this far apart (one millisecond, the precision files are written with), so a window of the blend only ever
// holds a handful of them.
inline constexpr double kVisemeMinGap = 0.001;
// The width of the cross-fade between two neighbouring cues, seconds: the change into a cue is centred on its `t` (a smoothstep
// that starts half of this before `t`, is half way at `t` and is complete half of it after). A first cue at t = 0 is therefore
// only half in at t = 0: start a hand-written track with a `sil` cue, or put the first shape 40 ms in.
inline constexpr double kVisemeBlendSeconds = 0.08;

struct VisemeCue {
    double t = 0.0;  // seconds from the start of the audio
    Viseme viseme = Viseme::sil;
    float weight = 1.0f;  // 0..1: how far the mouth goes into the shape
};

struct VisemeTrack {
    std::string audio;            // the project path of the voice clip it was made from ("" = none)
    double seconds = 0.0;         // the length of the clip; the cues are within 0..seconds
    std::string language;         // "en", "es"... ("" = unknown)
    std::vector<VisemeCue> cues;  // ascending in t, at least kVisemeMinGap apart
};

// True when the JSON is a visemes document (its `format` is "factoria.visemes/1").
bool is_visemes_json(const Json& json);
// Reads a document. `path` names the file in errors. An Error names the file and the JSON pointer of the first problem, what is
// wrong and how to fix it (a misspelt viseme gets a did-you-mean list); a cue that is not after the previous one, a time outside
// 0..seconds (1 ms of slack), NaN or infinity, a weight outside 0..1, an unknown key and more than kMaxVisemeCues cues are errors.
Result<VisemeTrack> parse_visemes(const Json& json, std::string_view path);
// The document as JSON, the way parse_visemes reads it back: times, `seconds` and weights rounded to a millisecond (0.001), a
// weight of 1 left out. It never writes a document parse_visemes refuses: a cue that is not finite, is out of order (before the cue
// kept before it), rounds to the same millisecond as that one, is past 86400 seconds or is the 100001st is left out, and `seconds`
// is raised to the last cue's time when the cues go beyond it.
Json write_visemes(const VisemeTrack& track);

// The blend of visemes at time `t` (seconds; NaN counts as 0). Before the first cue and after `seconds` the mouth is
// `sil` (the last cue holds until `seconds`). Each cue is the shape around its `t` until the next cue, and neighbours
// cross-fade over kVisemeBlendSeconds, centred on each `t` (coarticulation; the shape is half in at `t`, complete
// kVisemeBlendSeconds / 2 later): at most 3 visemes are non-zero, the weights are never negative and their sum is at
// most 1 (less when a cue's `weight` is under 1: the mouth is partly relaxed). Deterministic; the same track and time
// give the same numbers.
void sample_visemes(const VisemeTrack& track, double t, VisemeWeights& out);

}  // namespace fa
