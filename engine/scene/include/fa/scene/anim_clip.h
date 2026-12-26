// Keyframed 2D clips: the `*.anim.json` files (format "factoria.anim/1", schemas/anim.schema.json) the Animator plays when
// it has no glTF model (docs/ANIMATION.md, "2D clips"). GPU-free on purpose: this header is the shared contract of the
// clip loader, the Animator (animation.h), the validation of a project and the editor's timeline.
//
// A clip is `duration`, `loop`, `tracks` and `events`. A track drives ONE reflected field of one entity under the entity
// that plays the clip: `path` names it by EntityInfo names ("body/arm_l/hand", "" = the entity itself), `component` and
// `field` say which field ("Transform" "rotation.z", "Sprite" "color.a", "Sprite" "region"). A key is {t, value, interp}.
// Numbers, vectors, colours and angles interpolate; bools, ints, enums, assets and rects only step.
#pragma once

#include <array>
#include <cstdint>
#include <memory>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/reflect.h"
#include "fa/core/types.h"

namespace fa {

class World;

// How a key reaches the next one: `linear`, `step` (holds its value until the next key), `bezier` (a cubic Hermite curve
// with the `out` tangent of this key and the `in` tangent of the next one) or `ease` (linear through one of the easing
// curves of tween(): "quadOut", "backInOut"...). A field that only steps ignores it.
enum class ClipInterp : std::uint8_t { Linear, Step, Bezier, Ease };

struct ClipKey {
    float t = 0.0f;  // seconds from the start of the clip
    ClipInterp interp = ClipInterp::Linear;
    int ease = -1;  // Ease: index into clip_ease_names()
    std::array<float, 4>
        value{};  // interpolating fields: the channels of the value (1 for a number, 2/3/4 for vectors)
    std::array<float, 4> inTan{};   // bezier: slope arriving at this key, field units per second per channel
    std::array<float, 4> outTan{};  // bezier: slope leaving this key
    Json raw;  // stepping fields: the value as written (bool, integer, enum name, asset path, rect)
};

struct ClipTrack {
    std::string path;       // as written: names of the entities from the player down, "" = the player itself
    int pathIndex = 0;      // index in ClipAsset::paths
    std::string component;  // reflected component name, "Transform" when the file leaves it out
    std::string field;      // reflected field name without the channel ("rotation")
    std::string spelled;    // field as written, with the channel ("rotation.z")
    int channel = -1;       // -1 = the whole field, 0..3 = one component (x y z w, or r g b a for a Color)
    int channels = 1;       // number of channels the value of a key has
    bool stepped = false;   // bool, int, enum, asset or rect: switches at the key, never interpolates
    bool angle = false;     // degrees: a cross-fade or a layer takes the short way round
    const TypeInfo* type = nullptr;
    const FieldInfo* info = nullptr;
    std::vector<ClipKey> keys;  // ascending in t, at least one
};

// A moment of a clip: it sends the game event `name` (when it has one) and runs the game feel actions of `feel` (when it has
// any, docs/GAME_FEEL.md, "Effects as data"). An event has a name, feel actions, or both.
struct ClipEvent {
    float t = 0.0f;
    std::string name;            // "" = the event only runs its `feel` actions
    Json data = Json::object();  // sent with the event next to {id, clip, time}
    std::vector<Json> feel;      // game feel actions in the JSON form of feel_apply_action, each already checked
    bool allBlend = false;       // 3D clips: "blend": "all", it fires in a blend state even if not the heaviest clip
};

struct ClipAsset {
    std::string path;         // project-relative file ("" for a clip parsed from memory)
    std::int64_t mtime = -1;  // modification time the file had when it was read
    float duration = 0.0f;    // seconds; no key or event is later
    bool loop = true;         // the default of the Animator: a state's `loop` overrides it
    std::string doc;
    Json generated =
        Json();  // what anim2d.generate made it from, kept verbatim and never read at runtime; null if hand-made
    std::vector<ClipTrack> tracks;
    std::vector<ClipEvent> events;                   // ascending in t
    std::vector<std::string> paths;                  // the distinct track paths, in order of first use
    std::vector<std::vector<std::string>> segments;  // paths split at '/'
};

// One problem of a clip file: where (a JSON pointer: "/tracks/2/keys/3/t"), what, and how to fix it.
struct ClipIssue {
    std::string pointer;
    std::string message;
    std::string hint;
};

// The names tween() accepts as an easing, in the order of ClipKey::ease: "linear", then "quadIn", "quadOut", "quadInOut"...
const std::vector<std::string>& clip_ease_names();
// Easing curve `index` of clip_ease_names() at t (0..1 in, 0..1 out; back / elastic overshoot): the curves of factoria.js.
float clip_ease(int index, float t);

// True when a clip track can drive `field`: a bool, int, float, vector, colour, rect, enum or asset field that is saved to the
// scene and is not read-only. The one rule behind the track checks of parse_anim_clip, and what the editor's timeline offers
// when it adds a track or records a change.
bool clip_field_animatable(const FieldInfo& field);

// Reads a clip from JSON. `file` is only used in messages. On failure the Error names the file and the JSON pointer of the
// first problem ("anim/walk.anim.json /tracks/1/keys/2/t: ...") and says how many more there are; `issues` (may be null)
// receives every problem, so a tool can list them all. The check of the track paths needs an entity: see
// check_clip_paths.
Result<std::shared_ptr<const ClipAsset>> parse_anim_clip(const Json& json, std::string_view file,
                                                         std::vector<ClipIssue>* issues = nullptr);
// Reads the file through fa::fs. Cached per path and modification time: every animator that plays the same file shares
// one ClipAsset, and a file that changed on disk is read again by the next call (hot reload). An unreadable or invalid
// file is an Error (the cache keeps the last good one).
Result<std::shared_ptr<const ClipAsset>> load_anim_clip(std::string_view path,
                                                        std::vector<ClipIssue>* issues = nullptr);
// Forgets every cached clip (tests).
void clear_anim_clip_cache();

// Reads the `feel` of an event object ("feel": one action object or an array of them) into `out`, checking every action with
// feel_check_action. A problem is added to `issues` as "<pointer>/feel" or "<pointer>/feel/<i>" with the action's own error;
// returns false when there is one. Absent `feel` = true with nothing in `out`. The one reader behind the clip files, the
// Animator's inline `events`, the SpriteAnimator's `events` and `validate`.
bool read_event_feel(const Json& event, const std::string& pointer, std::vector<Json>& out,
                     std::vector<ClipIssue>& issues);

// Problems of one inline event of `Animator.events` ({clip, time, name?, feel?}), or of the whole list, with the JSON pointer of
// each: not an object, no `clip`, a `clip` or `name` that is not a non-empty string, a `time` that is not a number from 0, a
// wrong action, an event with neither `name` nor `feel`. What `validate` reports and what the runtime guard below logs.
std::vector<ClipIssue> check_animator_event(const Json& event, const std::string& pointer);
std::vector<ClipIssue> check_animator_events(const Json& events, const std::string& pointer);

// The guard of the frame loop for the inline `events` lists of the Animator (`sprite` false) and the SpriteAnimator (`sprite`
// true): true when every field the player reads from `event` has the right JSON type. Otherwise it says so ONCE per scene in
// the log (the component, the pointer "events/<index>/<field>", the fix) and returns false: the caller skips that event, so a
// hand-edited scene never throws inside the frame loop. Cheap when the event is fine (type tests only).
bool inline_event_usable(World& w, Entity e, bool sprite, std::size_t index, const Json& event);

// Reads one event object of a clip file (`pointer` = "/events/3"): t, name, data and feel, with the same checks for the 2D and the
// 3D clip files. `duration` bounds t when `durationKnown`; `allowBlend` (3D files) takes `blend: "all"` too. Problems go to
// `issues`; returns false when there is one.
bool read_clip_event(const Json& event, const std::string& pointer, float duration, bool durationKnown, ClipEvent& out,
                     std::vector<ClipIssue>& issues, bool allowBlend = false);

// Reads ONE track object (the form of a clip file's "tracks": path, component, field, keys) the way parse_anim_clip does, for the
// files that embed clip tracks (the timeline documents, timeline.h). `pointer` is the track's JSON pointer for the issues,
// `duration` bounds the key times, `earlier` are the tracks already read (a second track on a channel an earlier one drives is an
// error, as in a clip; only their path, component, field and channel are read, so `earlier` may be key-less copies). Returns
// true and fills `out` when the track is fine; else false with its problems appended to `issues`.
bool parse_clip_track(const Json& track, const std::string& pointer, float duration,
                      const std::vector<ClipTrack>& earlier, ClipTrack& out, std::vector<ClipIssue>& issues);

// The entity at `path` below `root` ("" = root itself): the first child with each name, walking down. The Error lists the
// names at the level that failed with "did you mean", and where a name that exists deeper lives.
Result<Entity> resolve_clip_path(const World& world, Entity root, std::string_view path);
// Every track of `clip` whose path names no entity under `root`, as issues pointing at "/tracks/<i>/path". Empty = the
// clip fits the entity.
std::vector<ClipIssue> check_clip_paths(const World& world, Entity root, const ClipAsset& clip);

// The slope a bezier key that is given no tangent has, in value units per second of each of the first `channels` channels:
// the line through its neighbours, and flat at the first and the last key. `keys` are rising in t.
std::array<float, 4> clip_auto_slope(const std::vector<ClipKey>& keys, std::size_t i, std::size_t channels);

// The value of a track at `time` (clamped to [0, clip.duration] by the caller): `out` receives the channels of an
// interpolating field and `raw` the key's value for a stepping one (nullptr otherwise). Used by the Animator and tests.
void sample_clip_track(const ClipTrack& track, float time, std::array<float, 4>& out, const Json** raw);

}  // namespace fa
