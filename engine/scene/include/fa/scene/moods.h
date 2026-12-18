// Moods (M108): a named face expression as weights on FaceChannels (fa/scene/viseme.h), the built-in presets and the
// `*.moods.json` document (`factoria.moods/1`) a game uses to add its own. Face (components.h) blends to the mood it names.
// GPU-free and deterministic. docs/animation/ANIMATION_FACES.md, "Moods".
#pragma once

#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/scene/viseme.h"

namespace fa {

inline constexpr std::string_view kMoodsFormat = "factoria.moods/1";
inline constexpr std::size_t kMaxMoods = 256;          // moods in one document
inline constexpr std::size_t kMaxMoodNameLength = 64;  // characters of a mood name

struct Mood {
    std::string name;
    FaceWeights channels{};  // weight of every channel at full mood, -1..1 for any channel (a negative one pulls it the
                             // other way); channels the document does not name are 0
};

struct MoodsDoc {
    std::vector<Mood> moods;  // in file order
};

// True when the JSON is a moods document (its `format` is "factoria.moods/1").
bool is_moods_json(const Json& json);
// Reads a document `{format, moods: {name: {channels: {channel: weight}}}}`. `path` names the file in errors. An Error names the
// file and the JSON pointer of the first problem, what is wrong and how to fix it (a misspelt channel gets a did-you-mean list);
// unknown keys, an empty or over-long mood name, two names that differ only in case, a weight that is not a number from -1 to 1,
// and more than kMaxMoods moods are errors.
Result<MoodsDoc> parse_moods(const Json& json, std::string_view path);
// The document as JSON, the way parse_moods reads it back: weights rounded to 0.001, channels that are 0 left out. It never writes
// a document parse_moods refuses: a mood with an empty or over-long name, one whose name repeats an earlier one in any case and
// the moods after the kMaxMoods-th are left out.
Json write_moods(const MoodsDoc& doc);

// The eight presets every face has without a file: neutral (all 0), happy, sad, angry, surprised, afraid, disgusted, thinking.
// The channel weights are in docs/animation/ANIMATION_FACES.md, "Moods".
const MoodsDoc& builtin_moods();

// The mood called `name` (ignoring case): the one of `doc` when it has it (so a game can redefine "happy"), else a built-in. An
// unknown name is an Error with a did-you-mean list of every name that can be used. The pointer is valid while `doc` and the
// program live.
Result<const Mood*> mood_lookup(const MoodsDoc* doc, std::string_view name);

}  // namespace fa
