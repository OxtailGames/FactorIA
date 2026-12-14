// Private to fa_tooling: the 2D clip generators (anim2d.generate, docs/animation/ANIMATION_2D.md). A kind is a table entry with its
// parameter documentation and a make function; the kinds live in two files (anim2d_cycles.cpp: idle, breath, blink, walk, run;
// anim2d_actions.cpp: jump, attack, hit, death) that append themselves to the table, so the two sets are written side by side.
#pragma once

#include <functional>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "rig2d_internal.h"

namespace fa::assets_detail {

// One parameter of a kind: the catalog (anim2d.generators) is built from these and resolve_anim2d_params validates against them,
// so the documentation and the reader cannot disagree.
struct Anim2DParamDoc {
    std::string name;
    std::string type;                 // "number", "boolean" or "string"
    Json def;                         // the default
    double min = 0, max = 0;          // numbers
    std::vector<std::string> values;  // strings: the allowed values (empty = any)
    std::string doc;
};
Anim2DParamDoc anim2d_number(std::string name, double def, double lo, double hi, std::string doc);
Anim2DParamDoc anim2d_flag(std::string name, bool def, std::string doc);
Anim2DParamDoc anim2d_choice(std::string name, std::string def, std::vector<std::string> values, std::string doc);
// The `duration` (seconds) every kind has.
Anim2DParamDoc anim2d_duration(double def);

// What a make function gets: the rig, its template and the RESOLVED params (every parameter present, range checked).
struct Anim2DRequest {
    const Rig2D& rig;
    const Rig2DTemplate& tmpl;
    const Json& params;
    double duration = 1.0;  // params["duration"]
    bool loop = true;       // the kind's `loop`
};
// Returns the whole clip (make_clip2d), or an error that says what the rig lacks.
using Anim2DMakeFn = std::function<Result<Json>(const Anim2DRequest&)>;

struct Anim2DKind {
    std::string id;
    std::string summary;
    bool loop = true;
    double defaultDuration = 1.0;
    std::vector<Anim2DParamDoc> params;  // includes `duration`
    Anim2DMakeFn make;
};

// Both are appended by the two files named above; anim2d_kinds() builds the table once, cycles first.
void add_anim2d_cycle_kinds(std::vector<Anim2DKind>& kinds);
void add_anim2d_action_kinds(std::vector<Anim2DKind>& kinds);
const std::vector<Anim2DKind>& anim2d_kinds();
const Anim2DKind* find_anim2d_kind(std::string_view id);
std::vector<std::string> anim2d_kind_ids();

// `in` (null or an object) against the kind's parameters: unknown names (with "did you mean"), wrong types and values out of range
// are errors that name the JSON pointer (/params/<name>); the result has every parameter, numbers rounded to 7 digits.
Result<Json> resolve_anim2d_params(const Anim2DKind& kind, const Json& in);
// Resolves `params`, makes the clip and adds `generated` ({kind, params, rig, template}) when the clip has none.
Result<Json> generate_anim2d(const std::string& kindId, const Rig2D& rig, const Rig2DTemplate& tmpl,
                             const Json& params);
// The anim2d.generators result: {generators: [{kind, doc, loop, defaultDuration, params: [...]}]}.
Json anim2d_catalog();

// ---- the clip builder ----
struct Anim2DKey {
    double t = 0;
    Json value;          // a number (rounded to 4 decimals), a bool...
    std::string interp;  // "" = linear; step, quadIn, quadOut, ease... (docs/animation/ANIMATION_2D.md)
};
struct Anim2DTrack {
    std::string path;  // the entity under the Animator's, by names: "hips/spine/chest" ("" = the Animator's entity)
    std::string component;  // "Transform"
    std::string field;      // "rotation.z", "position.x"
    std::vector<Anim2DKey> keys;
};
// The 2D clip file (`factoria.anim/1`, tracks keyed by entity path, component and field): duration, times and numeric values rounded
// to 4 decimals so the same call writes the same bytes on every machine, `interp` left out when linear, `generated` left out when
// null. Tracks keep the order given; the caller sorts them.
Json make_clip2d(double duration, bool loop, const std::vector<Anim2DTrack>& tracks, const Json& generated);

}  // namespace fa::assets_detail
