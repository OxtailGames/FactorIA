// Private to the clip generators (anim3d_gen*.cpp): the parameter reader, the clip builder, the helpers every kind
// uses, and the table of kinds. Each group of kinds lives in its own file and appends itself to the table.
#pragma once

#include <algorithm>
#include <cmath>
#include <format>
#include <functional>
#include <string>
#include <vector>

#include "fa/core/det_math.h"
#include "fa/core/json.h"
#include "fa/core/strings.h"
#include "fa/core/types.h"
#include "fa/scene/anim3d_gen.h"
#include "fa/scene/ik3d.h"

namespace fa::anim3d_gen_detail {

constexpr float kPi = 3.14159265358979f;

inline float frac(float x) { return x - std::floor(x); }
inline float sin_t(float turns) { return det::sin(2.0f * kPi * frac(turns)); }
inline float cos_t(float turns) { return det::cos(2.0f * kPi * frac(turns)); }
inline float smoother(float x) {
    x = clamp(x, 0.0f, 1.0f);
    return x * x * x * (x * (x * 6.0f - 15.0f) + 10.0f);
}
inline float smooth(float x) {
    x = clamp(x, 0.0f, 1.0f);
    return x * x * (3.0f - 2.0f * x);
}

// ----------------------------------------------------------------------------------------------------- parameters --
struct Params {
    const Json& in;
    Json resolved = Json::object();
    std::vector<std::string> names;
    std::string error, hint;
    explicit Params(const Json& j) : in(j) {}
    void fail(std::string msg, std::string h) {
        if (error.empty()) {
            error = std::move(msg);
            hint = std::move(h);
        }
    }
    float num(const std::string& name, float def, float lo, float hi) {
        names.push_back(name);
        float v = def;
        auto it = in.find(name);
        if (it != in.end()) {
            if (!it->is_number() || !std::isfinite(it->get<double>())) {
                fail(std::format("parameter '{}' must be a number, got {}", name, describe_json_value(*it)),
                     std::format("Write a number from {} to {}.", lo, hi));
            } else {
                v = it->get<float>();
                if (v < lo || v > hi) {
                    fail(std::format("parameter '{}' is {} but must be from {} to {}", name, v, lo, hi),
                         "Use a value inside that range.");
                    v = def;
                }
            }
        }
        resolved[name] = double(std::stod(std::format("{:.7g}", v)));
        return v;
    }
    bool flag(const std::string& name, bool def) {
        names.push_back(name);
        bool v = def;
        auto it = in.find(name);
        if (it != in.end()) {
            if (!it->is_boolean())
                fail(std::format("parameter '{}' must be true or false, got {}", name, describe_json_value(*it)),
                     "Write true or false.");
            else
                v = it->get<bool>();
        }
        resolved[name] = v;
        return v;
    }
    std::string str(const std::string& name, const std::string& def, const std::vector<std::string>& allowed = {}) {
        names.push_back(name);
        std::string v = def;
        auto it = in.find(name);
        if (it != in.end()) {
            if (!it->is_string())
                fail(std::format("parameter '{}' must be a string, got {}", name, describe_json_value(*it)),
                     "Write a string.");
            else {
                v = it->get<std::string>();
                if (!allowed.empty() && std::find(allowed.begin(), allowed.end(), v) == allowed.end()) {
                    fail(std::format("parameter '{}' is \"{}\", which is not one of its values", name, v),
                         did_you_mean(v, allowed));
                    v = def;
                }
            }
        }
        resolved[name] = v;
        return v;
    }
    std::vector<std::string> list(const std::string& name, const std::vector<std::string>& def) {
        names.push_back(name);
        std::vector<std::string> v = def;
        auto it = in.find(name);
        if (it != in.end()) {
            bool ok = it->is_array();
            std::vector<std::string> got;
            if (ok)
                for (const Json& e : *it) {
                    if (!e.is_string()) {
                        ok = false;
                        break;
                    }
                    got.push_back(e.get<std::string>());
                }
            if (ok)
                v = got;
            else
                fail(std::format("parameter '{}' must be an array of strings, got {}", name, describe_json_value(*it)),
                     "Write role names or bone names: [\"tail\"].");
        }
        resolved[name] = v;
        return v;
    }
    Result<void> finish() {
        for (auto it = in.begin(); it != in.end(); ++it)
            if (std::find(names.begin(), names.end(), it.key()) == names.end())
                fail(std::format("unknown parameter '{}'", it.key()), did_you_mean(it.key(), names));
        if (!error.empty()) return make_error(error, hint);
        return {};
    }
};

// ------------------------------------------------------------------------------------------------------ clip builder --
// Poses the rig at `u` (0..1 of the clip) and time `t`; `pose` starts as the rest pose.
using PoseFn = std::function<void(float u, float t, Pose& pose)>;

// Samples `posing` at `fps` over `duration` and keys every bone that moved (rotations relative to rest, as Euler degrees,
// or with `quat` as quaternions, for a clip whose bones pass near 90 degrees of pitch).
Anim3DClip build_clip(const Rig3D& rig, float duration, float fps, bool loop, const PoseFn& posing, bool quat = false);

void set_euler(Pose& pose, int node, Vec3 e);
// Points `node` along `dir` (model space) by turning it from its rest direction.
void aim(const Rig3D& rig, Pose& pose, PoseFrame& frame, int node, Vec3 dir);
// The first joint of `role` on `side`, -1 when the rig has none.
int first_of(const Rig3D& rig, const char* role, const std::string& side);
std::string generator_name(const std::string& kind);

// ----------------------------------------------------------------------------------------------------- the table --
// One generator kind. The table is the single source of the kind list, the dispatch and the catalog.
struct GenKind {
    std::string name;
    std::string doc;
    // Templates that can make the kind (humanoid, bird, quadruped, ...); empty = any rig that has the bones it names.
    std::vector<std::string> templates;
    // The catalog's text for `templates` (e.g. "humanoid, bird, quadruped"; "any rig with those bones").
    std::string templatesText;
    // The kind's own parameters for the catalog, [{name, doc, default, min?, max?}]; fps and doc are appended to every kind.
    Json params = Json::array();
    // Reads its own parameters from `params` (an object), so it reports unknown ones with "did you mean".
    std::function<Result<Anim3DClip>(const Rig3D& rig, const Json& params)> make;
};

// A catalog parameter entry: {name, doc, default, min?, max?} (null min or max = absent).
Json catalog_param(const char* name, const char* doc, Json def, Json lo = Json(), Json hi = Json());

// The groups, in the order their kinds are listed. Each is defined in its own file.
void append_kinds_core(std::vector<GenKind>& out);       // walk, run, trot, gallop, idle, swing, hit
void append_kinds_actions_a(std::vector<GenKind>& out);  // anim3d_gen_actions_a.cpp
void append_kinds_actions_b(std::vector<GenKind>& out);  // anim3d_gen_actions_b.cpp
void append_kinds_getup(std::vector<GenKind>& out);      // anim3d_gen_getup.cpp
void append_kinds_additive(std::vector<GenKind>& out);   // anim3d_gen_additive.cpp: breathe, flinch, recoil, lean

// Every kind, built once.
const std::vector<GenKind>& gen_kinds();

}  // namespace fa::anim3d_gen_detail
