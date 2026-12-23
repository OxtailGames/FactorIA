#include "fa/scene/anim3d.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <map>
#include <mutex>

#include "fa/core/det_math.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/scene/animation.h"

namespace fa {

const char* anim3d_channel_name(Anim3DChannel c) {
    switch (c) {
        case Anim3DChannel::Rotation: return "rotation";
        case Anim3DChannel::Translation: return "translation";
        case Anim3DChannel::Scale: return "scale";
        case Anim3DChannel::Weights: return "weights";
    }
    return "rotation";
}

bool is_anim3d_json(const Json& json) {
    if (!json.is_object()) return false;
    auto it = json.find("format");
    return it != json.end() && it->is_string() && it->get<std::string>() == kAnim3DFormat;
}

// ===================================================================================================== parsing ======

namespace {

struct Parser {
    std::string file;
    std::vector<ClipIssue> issues;
    void err(std::string pointer, std::string message, std::string hint = {}) {
        issues.push_back({std::move(pointer), std::move(message), std::move(hint)});
    }
    void unknown_keys(const Json& obj, const std::string& pointer, const std::vector<std::string>& allowed) {
        for (auto it = obj.begin(); it != obj.end(); ++it) {
            if (std::find(allowed.begin(), allowed.end(), it.key()) != allowed.end()) continue;
            err(pointer + "/" + it.key(), "unknown key '" + it.key() + "'", did_you_mean(it.key(), allowed));
        }
    }
};

bool read_number(const Json& j, float& out) {
    if (!j.is_number()) return false;
    out = j.get<float>();
    return std::isfinite(out);
}

bool read_floats(const Json& j, int n, std::array<float, 4>& out, std::string* why) {
    if (!j.is_array() || int(j.size()) != n) {
        *why = std::format("expected an array of {} numbers, got {}", n, describe_json_value(j));
        return false;
    }
    for (int i = 0; i < n; ++i)
        if (!read_number(j[std::size_t(i)], out[std::size_t(i)])) {
            *why = std::format("element {} is {}, expected a number", i, describe_json_value(j[std::size_t(i)]));
            return false;
        }
    return true;
}

// A key's value or tangent: `n` numbers in an array, or (n == 1, a weights track) one bare number.
bool read_key_floats(const Json& j, int n, std::array<float, 4>& out, std::string* why) {
    if (n != 1) return read_floats(j, n, out, why);
    if (read_number(j, out[0])) return true;
    *why = "expected a number, got " + describe_json_value(j);
    return false;
}

const char* kInterpHelp =
    "linear, step, bezier (not for quaternions), or an easing of tween() such as quadOut or backInOut";

double num(float v) {
    // 7 significant digits: floats print without the noise of their double expansion, and read back to the same float.
    if (!std::isfinite(v)) return 0.0;
    return std::stod(std::format("{:.7g}", v));
}

Json floats_json(const std::array<float, 4>& v, int n) {
    Json a = Json::array();
    for (int i = 0; i < n; ++i) a.push_back(num(v[std::size_t(i)]));
    return a;
}

// `additive`: {"reference": "first" | "rest" | {"clip": path, "time": seconds}, "source": path}; `out` is it normalized.
void parse_additive(Parser& p, const Json& j, Json& out) {
    const char* example = "Write {\"reference\": \"rest\"} (anim3d.make_additive writes it).";
    if (!j.is_object()) {
        p.err("/additive", "additive must be an object, got " + describe_json_value(j), example);
        return;
    }
    p.unknown_keys(j, "/additive", {"reference", "source"});
    Json made = Json::object();
    auto it = j.find("reference");
    if (it == j.end()) {
        p.err("/additive/reference", "missing `reference`, the pose the differences were taken from", example);
        return;
    }
    if (it->is_string()) {
        const std::string v = it->get<std::string>();
        if (v != "first" && v != "rest") {
            const std::string meant = did_you_mean(v, std::vector<std::string>{"first", "rest"});
            p.err("/additive/reference",
                  "reference is " + describe_json_value(*it) + ", not \"first\", \"rest\" or {clip, time}",
                  meant.empty() ? example : meant);
            return;
        }
        made["reference"] = v;
    } else if (it->is_object()) {
        p.unknown_keys(*it, "/additive/reference", {"clip", "time"});
        const auto clip = it->find("clip");
        if (clip == it->end() || !clip->is_string() || clip->get<std::string>().empty()) {
            p.err("/additive/reference/clip", "a reference pose needs `clip`, the clip file it is taken from",
                  "Write {\"clip\": \"anim/hero_idle.anim.json\", \"time\": 0}.");
            return;
        }
        float time = 0.0f;
        if (const auto t = it->find("time"); t != it->end() && (!read_number(*t, time) || time < 0.0f)) {
            p.err("/additive/reference/time",
                  "time must be a number of seconds, 0 or more, got " + describe_json_value(*t),
                  "The second of `clip` the pose is taken at.");
            return;
        }
        made["reference"] = Json::object({{"clip", *clip}, {"time", num(time)}});
    } else {
        p.err("/additive/reference",
              "reference must be \"first\", \"rest\" or {clip, time}, got " + describe_json_value(*it), example);
        return;
    }
    if (const auto source = j.find("source"); source != j.end()) {
        if (!source->is_string() || source->get<std::string>().empty()) {
            p.err("/additive/source", "source must be the path of a clip file, got " + describe_json_value(*source),
                  "The clip the differences were taken of; leave it out when there is none.");
            return;
        }
        made["source"] = *source;
    }
    out = std::move(made);
}

}  // namespace

Result<std::shared_ptr<const Anim3DClip>> parse_anim3d(const Json& json, std::string_view fileView,
                                                       std::vector<ClipIssue>* issuesOut) {
    Parser p;
    p.file = std::string(fileView);
    auto clip = std::make_shared<Anim3DClip>();
    clip->path = p.file;
    auto fail = [&]() -> Result<std::shared_ptr<const Anim3DClip>> {
        if (issuesOut) *issuesOut = p.issues;
        const ClipIssue& first = p.issues.front();
        std::string msg = (p.file.empty() ? "<anim3d clip>" : p.file) + " " +
                          (first.pointer.empty() ? "/" : first.pointer) + ": " + first.message;
        if (p.issues.size() > 1)
            msg += std::format(" (and {} more problem{})", p.issues.size() - 1, p.issues.size() == 2 ? "" : "s");
        return make_error(msg, first.hint);
    };
    if (!json.is_object()) {
        p.err("", "a clip file must be a JSON object, got " + describe_json_value(json),
              "Start from {\"format\": \"factoria.anim3d/1\", \"duration\": 1, \"loop\": true, \"tracks\": []} "
              "(schemas/anim3d.schema.json).");
        return fail();
    }
    p.unknown_keys(json, "",
                   {"$schema", "format", "doc", "rig", "template", "duration", "loop", "rotation", "groundSpeed",
                    "groundHeading", "tracks", "events", "contacts", "markers", "generated", "additive"});
    if (auto it = json.find("format"); it == json.end() || !it->is_string() || it->get<std::string>() != kAnim3DFormat)
        p.err("/format",
              it == json.end() ? "missing `format`"
                               : "format is " + describe_json_value(*it) + ", expected \"factoria.anim3d/1\"",
              "Add \"format\": \"factoria.anim3d/1\" at the top of the file.");
    if (auto it = json.find("doc"); it != json.end() && it->is_string()) clip->doc = it->get<std::string>();
    if (auto it = json.find("rig"); it != json.end()) {
        if (!it->is_string())
            p.err("/rig", "rig must be a path, got " + describe_json_value(*it),
                  "Write the rig document or model the clip is for: \"models/hero.rig.json\".");
        else
            clip->rig = it->get<std::string>();
    }
    if (auto it = json.find("template"); it != json.end()) {
        if (!it->is_string())
            p.err("/template", "template must be a string, got " + describe_json_value(*it),
                  "Write a rig template name: humanoid, quadruped, bird, tail, chain or generic.");
        else
            clip->templateName = it->get<std::string>();
    }
    float duration = 0;
    bool durationOk = true;
    if (auto it = json.find("duration"); it == json.end() || !read_number(*it, duration) || duration < 0) {
        p.err("/duration",
              it == json.end() ? "missing `duration`"
                               : "duration must be a number of seconds, 0 or more, got " + describe_json_value(*it),
              "Add \"duration\": 1.2, the length of the clip in seconds (the time of its last key or later).");
        durationOk = false;
    }
    clip->duration = duration;
    if (auto it = json.find("loop"); it != json.end()) {
        if (!it->is_boolean())
            p.err("/loop", "loop must be true or false, got " + describe_json_value(*it),
                  "true repeats the clip, false stops on its last pose.");
        else
            clip->loop = it->get<bool>();
    }
    if (auto it = json.find("rotation"); it != json.end()) {
        if (!it->is_string() || (it->get<std::string>() != "euler" && it->get<std::string>() != "quat"))
            p.err("/rotation", "rotation must be \"euler\" or \"quat\", got " + describe_json_value(*it),
                  "\"euler\" (default): rotation keys are [x, y, z] degrees. \"quat\": they are [x, y, z, w].");
        else
            clip->quat = it->get<std::string>() == "quat";
    }
    if (auto it = json.find("groundSpeed"); it != json.end()) {
        if (!read_number(*it, clip->groundSpeed) || clip->groundSpeed < 0)
            p.err("/groundSpeed", "groundSpeed must be a number, 0 or more, got " + describe_json_value(*it),
                  "Model units per second the ground moves under a planted foot.");
    }
    if (auto it = json.find("groundHeading"); it != json.end()) {
        if (!read_number(*it, clip->groundHeading) || clip->groundHeading < -360 || clip->groundHeading > 360)
            p.err("/groundHeading", "groundHeading must be a number from -360 to 360, got " + describe_json_value(*it),
                  "Degrees: 0 the character travels forward, 90 to its left, 180 backward, -90 to its right.");
    }
    if (auto it = json.find("generated"); it != json.end()) {
        if (!it->is_object())
            p.err("/generated", "generated must be an object, got " + describe_json_value(*it),
                  "It holds the kind and parameters anim3d.generate used.");
        else
            clip->generated = *it;
    }
    if (auto it = json.find("additive"); it != json.end()) parse_additive(p, *it, clip->additive);

    // ---- tracks
    auto tit = json.find("tracks");
    if (tit == json.end() || !tit->is_array()) {
        p.err("/tracks",
              tit == json.end() ? "missing `tracks`" : "tracks must be an array, got " + describe_json_value(*tit),
              "Write [{\"bone\": \"head\", \"channel\": \"rotation\", \"keys\": [{\"t\": 0, \"value\": [0, 0, 0]}]}].");
    } else {
        for (std::size_t ti = 0; ti < tit->size(); ++ti) {
            const Json& tj = (*tit)[ti];
            const std::string tp = "/tracks/" + std::to_string(ti);
            if (!tj.is_object()) {
                p.err(tp, "a track is an object, got " + describe_json_value(tj),
                      "Write {\"bone\": \"head\", \"channel\": \"rotation\", \"keys\": [...]}.");
                continue;
            }
            p.unknown_keys(tj, tp, {"bone", "channel", "target", "keys"});
            Anim3DTrack tr;
            bool ok = true;
            if (auto it = tj.find("bone"); it == tj.end() || !it->is_string() || it->get<std::string>().empty()) {
                p.err(tp + "/bone",
                      it == tj.end() ? "a track needs `bone`"
                                     : "bone must be a bone name, got " + describe_json_value(*it),
                      "Name the bone as the rig does: thigh_l, spine_2, root (rig.info lists them).");
                ok = false;
            } else {
                tr.bone = it->get<std::string>();
            }
            if (auto it = tj.find("channel"); it != tj.end()) {
                const std::string c = it->is_string() ? it->get<std::string>() : std::string();
                if (c == "rotation")
                    tr.channel = Anim3DChannel::Rotation;
                else if (c == "translation")
                    tr.channel = Anim3DChannel::Translation;
                else if (c == "scale")
                    tr.channel = Anim3DChannel::Scale;
                else if (c == "weights")
                    tr.channel = Anim3DChannel::Weights;
                else {
                    p.err(tp + "/channel", "unknown channel " + describe_json_value(*it),
                          did_you_mean(c, std::vector<std::string>{"rotation", "translation", "scale", "weights"}) +
                              " Valid: rotation, translation, scale, weights.");
                    ok = false;
                }
            }
            if (auto it = tj.find("target"); tr.channel == Anim3DChannel::Weights) {
                if (it == tj.end() || !it->is_string() || it->get<std::string>().empty()) {
                    p.err(tp + "/target",
                          it == tj.end() ? "a weights track needs `target`"
                                         : "target must be a morph target name, got " + describe_json_value(*it),
                          "Name the morph target of the model, as MorphWeights.names does: \"smile\" (one track per "
                          "target).");
                    ok = false;
                } else {
                    tr.target = it->get<std::string>();
                }
            } else if (it != tj.end()) {
                p.err(tp + "/target", "`target` only applies to the weights channel",
                      "Remove it, or set \"channel\": \"weights\".");
                ok = false;
            }
            if (ok) {
                for (const Anim3DTrack& o : clip->tracks)
                    if (o.bone == tr.bone && o.channel == tr.channel && o.target == tr.target) {
                        p.err(tp + "/bone",
                              std::format("the {} of '{}' is already driven by an earlier track",
                                          anim3d_channel_name(tr.channel) +
                                              (tr.target.empty() ? "" : " '" + tr.target + "'"),
                                          tr.bone),
                              "Two tracks on the same bone and channel would fight: merge their keys into one track.");
                        ok = false;
                        break;
                    }
            }
            const int comps = tr.channel == Anim3DChannel::Weights                  ? 1
                              : tr.channel == Anim3DChannel::Rotation && clip->quat ? 4
                                                                                    : 3;
            auto kit = tj.find("keys");
            if (kit == tj.end() || !kit->is_array() || kit->empty()) {
                p.err(
                    tp + "/keys",
                    kit == tj.end()   ? "a track needs `keys`"
                    : kit->is_array() ? "a track needs at least one key"
                                      : "keys must be an array, got " + describe_json_value(*kit),
                    comps == 1 ? "Write [{\"t\": 0, \"value\": 0}, {\"t\": 1, \"value\": 1}]: t in seconds, value the "
                                 "weight of the target (0 to 1)."
                    : comps == 4 ? "Write [{\"t\": 0, \"value\": [0, 0, 0, 1]}, {\"t\": 1, \"value\": [0, 0.38, 0, "
                                   "0.92]}]: t in seconds, value a quaternion."
                                 : "Write [{\"t\": 0, \"value\": [0, 0, 0]}, {\"t\": 1, \"value\": [20, 0, 0]}]: t in "
                                   "seconds, value three numbers.");
                continue;
            }
            std::vector<bool> hasIn, hasOut;
            for (std::size_t k = 0; k < kit->size(); ++k) {
                const Json& kj = (*kit)[k];
                const std::string kp = tp + "/keys/" + std::to_string(k);
                if (!kj.is_object()) {
                    p.err(kp, "a key is an object, got " + describe_json_value(kj),
                          "Write {\"t\": 0.5, \"value\": [10, 0, 0], \"interp\": \"linear\"}.");
                    ok = false;
                    continue;
                }
                p.unknown_keys(kj, kp, {"t", "value", "interp", "in", "out"});
                ClipKey key;
                bool keyOk = true;
                float t = 0;
                if (auto it = kj.find("t"); it == kj.end() || !read_number(*it, t)) {
                    p.err(kp + "/t",
                          it == kj.end() ? "a key needs `t`"
                                         : "t must be a number of seconds, got " + describe_json_value(*it),
                          "Write t in seconds from the start of the clip: 0.25.");
                    keyOk = false;
                } else if (t < 0) {
                    p.err(kp + "/t", std::format("t is {}: a key cannot be before the start of the clip", t),
                          "Keys are at 0 or later.");
                    keyOk = false;
                } else if (durationOk && t > duration + 1e-6f) {
                    p.err(kp + "/t", std::format("t is {}, past the clip's duration {}", t, duration),
                          std::format("Raise `duration` to at least {} or move the key earlier.", t));
                    keyOk = false;
                } else if (!tr.keys.empty() && t <= tr.keys.back().t) {
                    p.err(
                        kp + "/t",
                        std::format("t is {}, not after the previous key (t {}): keys must be in ascending order of t",
                                    t, tr.keys.back().t),
                        "Sort the keys by t, one key per time.");
                    keyOk = false;
                }
                key.t = t;
                if (auto it = kj.find("value"); it == kj.end()) {
                    p.err(kp + "/value", "a key needs `value`",
                          comps == 1                              ? "A number, the weight of the target."
                          : comps == 4                            ? "A quaternion [x, y, z, w]."
                          : tr.channel == Anim3DChannel::Rotation ? "Euler degrees [x, y, z]."
                                                                  : "Three numbers [x, y, z].");
                    keyOk = false;
                } else {
                    std::string why;
                    if (!read_key_floats(*it, comps, key.value, &why)) {
                        p.err(kp + "/value", "value " + why,
                              comps == 1   ? "Write the weight as one number: 0.5."
                              : comps == 4 ? "Write the quaternion as [x, y, z, w] (the clip says rotation: quat)."
                              : tr.channel == Anim3DChannel::Rotation
                                  ? "Write euler degrees [x, y, z] (pitch, yaw, roll), or set \"rotation\": \"quat\" "
                                    "on the clip to use quaternions."
                                  : "Write three numbers [x, y, z].");
                        keyOk = false;
                    } else if (comps == 4 && key.value[0] * key.value[0] + key.value[1] * key.value[1] +
                                                     key.value[2] * key.value[2] + key.value[3] * key.value[3] <
                                                 1e-8f) {
                        p.err(kp + "/value", "the quaternion is all zeros", "The identity rotation is [0, 0, 0, 1].");
                        keyOk = false;
                    }
                }
                if (auto it = kj.find("interp"); it != kj.end()) {
                    std::string name = it->is_string() ? it->get<std::string>() : std::string();
                    if (name == "linear")
                        key.interp = ClipInterp::Linear;
                    else if (name == "step")
                        key.interp = ClipInterp::Step;
                    else if (name == "bezier") {
                        key.interp = ClipInterp::Bezier;
                        if (comps == 4) {
                            p.err(kp + "/interp", "bezier does not apply to quaternion keys",
                                  "Use euler rotation for a bezier curve, or linear / an easing here.");
                            keyOk = false;
                        }
                    } else if (auto pos = std::find(clip_ease_names().begin(), clip_ease_names().end(), name);
                               pos != clip_ease_names().end()) {
                        key.interp = ClipInterp::Ease;
                        key.ease = int(pos - clip_ease_names().begin());
                    } else {
                        std::vector<std::string> all{"linear", "step", "bezier"};
                        all.insert(all.end(), clip_ease_names().begin() + 1, clip_ease_names().end());
                        p.err(kp + "/interp",
                              it->is_string() ? "unknown interp '" + name + "'"
                                              : "interp must be a string, got " + describe_json_value(*it),
                              (it->is_string() ? did_you_mean(name, all, 6) + " " : std::string()) +
                                  "Valid: " + kInterpHelp + ".");
                        keyOk = false;
                    }
                }
                bool in = false, out = false;
                for (const char* tan : {"in", "out"}) {
                    auto it = kj.find(tan);
                    if (it == kj.end()) continue;
                    std::array<float, 4>& dst = tan[0] == 'i' ? key.inTan : key.outTan;
                    std::string why;
                    if (comps == 4) {
                        p.err(kp + "/" + tan, "tangents do not apply to quaternion keys", "Leave `in` and `out` out.");
                        keyOk = false;
                    } else if (!read_key_floats(*it, comps == 1 ? 1 : 3, dst, &why)) {
                        p.err(kp + "/" + tan, "tangent " + why,
                              comps == 1
                                  ? "A tangent is the slope of the curve in weight units per second: one number."
                                  : "A tangent is the slope of the curve in value units per second: three numbers.");
                        keyOk = false;
                    } else {
                        (tan[0] == 'i' ? in : out) = true;
                    }
                }
                if (!keyOk) {
                    ok = false;
                    continue;
                }
                tr.keys.push_back(std::move(key));
                hasIn.push_back(in);
                hasOut.push_back(out);
            }
            if (!ok || tr.keys.empty()) continue;
            if (comps != 4) {
                for (std::size_t i = 0; i < tr.keys.size(); ++i) {
                    if (hasIn[i] && hasOut[i]) continue;
                    std::array<float, 4> slope{};
                    if (i > 0 && i + 1 < tr.keys.size()) {
                        const float dt = tr.keys[i + 1].t - tr.keys[i - 1].t;
                        for (std::size_t c = 0; c < 3; ++c)
                            slope[c] = dt > 1e-9f ? (tr.keys[i + 1].value[c] - tr.keys[i - 1].value[c]) / dt : 0.0f;
                    }
                    if (!hasIn[i]) tr.keys[i].inTan = slope;
                    if (!hasOut[i]) tr.keys[i].outTan = slope;
                }
            }
            clip->tracks.push_back(std::move(tr));
        }
    }

    // ---- events
    if (auto eit = json.find("events"); eit != json.end()) {
        if (!eit->is_array()) {
            p.err("/events", "events must be an array, got " + describe_json_value(*eit),
                  "Write [{\"t\": 0.25, \"name\": \"footstep\"}].");
        } else {
            for (std::size_t i = 0; i < eit->size(); ++i) {
                const Json& ej = (*eit)[i];
                const std::string ep = "/events/" + std::to_string(i);
                ClipEvent ev;
                if (read_clip_event(ej, ep, duration, durationOk, ev, p.issues, true))
                    clip->events.push_back(std::move(ev));
            }
            std::stable_sort(clip->events.begin(), clip->events.end(),
                             [](const ClipEvent& a, const ClipEvent& b) { return a.t < b.t; });
        }
    }

    // ---- contacts
    if (auto cit = json.find("contacts"); cit != json.end()) {
        if (!cit->is_array()) {
            p.err("/contacts", "contacts must be an array, got " + describe_json_value(*cit),
                  "Write [{\"bone\": \"foot_l\", \"from\": 0, \"to\": 0.5}].");
        } else {
            for (std::size_t i = 0; i < cit->size(); ++i) {
                const Json& cj = (*cit)[i];
                const std::string cp = "/contacts/" + std::to_string(i);
                if (!cj.is_object()) {
                    p.err(cp, "a contact is an object, got " + describe_json_value(cj),
                          "Write {\"bone\": \"foot_l\", \"from\": 0, \"to\": 0.5}.");
                    continue;
                }
                p.unknown_keys(cj, cp, {"bone", "from", "to"});
                Anim3DContact c;
                bool cOk = true;
                if (auto it = cj.find("bone"); it == cj.end() || !it->is_string() || it->get<std::string>().empty()) {
                    p.err(cp + "/bone", "a contact needs the `bone` that rests on the ground",
                          "Write the foot: \"foot_l\".");
                    cOk = false;
                } else {
                    c.bone = it->get<std::string>();
                }
                for (const char* k : {"from", "to"}) {
                    float v = 0;
                    auto it = cj.find(k);
                    float& dst = k[0] == 'f' ? c.from : c.to;
                    if (it == cj.end() || !read_number(*it, v) || v < 0 || (durationOk && v > duration + 1e-6f)) {
                        p.err(cp + "/" + k,
                              std::string("`") + k + "` must be a time inside the clip (0 to " +
                                  std::to_string(duration) + "), got " +
                                  (it == cj.end() ? "nothing" : describe_json_value(*it)),
                              "Seconds from the start of the clip.");
                        cOk = false;
                    } else {
                        dst = v;
                    }
                }
                if (cOk) clip->contacts.push_back(std::move(c));
            }
        }
    }
    // ---- sync markers
    if (auto mit = json.find("markers"); mit != json.end()) {
        if (!mit->is_array()) {
            p.err("/markers", "markers must be an array, got " + describe_json_value(*mit),
                  "Write [{\"name\": \"footL\", \"time\": 0}, {\"name\": \"footR\", \"time\": 0.5}].");
        } else {
            for (std::size_t i = 0; i < mit->size(); ++i) {
                const Json& mj = (*mit)[i];
                const std::string mp = "/markers/" + std::to_string(i);
                if (!mj.is_object()) {
                    p.err(mp, "a marker is an object, got " + describe_json_value(mj),
                          "Write {\"name\": \"footL\", \"time\": 0.12}.");
                    continue;
                }
                p.unknown_keys(mj, mp, {"name", "time"});
                AnimMarker m;
                const auto name = mj.find("name");
                if (name == mj.end() || !name->is_string() || name->get<std::string>().empty()) {
                    p.err(mp + "/name", "a marker needs a `name`", "Write the moment it marks: \"footL\".");
                    continue;
                }
                m.name = name->get<std::string>();
                const auto time = mj.find("time");
                if (time == mj.end() || !read_number(*time, m.time) || m.time < 0 ||
                    (durationOk && m.time > duration + 1e-6f)) {
                    p.err(mp + "/time",
                          "`time` must be a time inside the clip (0 to " + std::to_string(duration) + "), got " +
                              (time == mj.end() ? "nothing" : describe_json_value(*time)),
                          "Seconds from the start of the clip.");
                    continue;
                }
                clip->markers.push_back(std::move(m));
            }
            std::stable_sort(clip->markers.begin(), clip->markers.end(),
                             [](const AnimMarker& a, const AnimMarker& b) { return a.time < b.time; });
        }
    }

    if (!p.issues.empty()) return fail();
    return std::shared_ptr<const Anim3DClip>(clip);
}

Json anim3d_to_json(const Anim3DClip& c) {
    Json j = Json::object();
    j["format"] = kAnim3DFormat;
    if (!c.doc.empty()) j["doc"] = c.doc;
    if (!c.rig.empty()) j["rig"] = c.rig;
    if (!c.templateName.empty()) j["template"] = c.templateName;
    j["duration"] = num(c.duration);
    j["loop"] = c.loop;
    if (c.quat) j["rotation"] = "quat";
    if (c.groundSpeed > 0) j["groundSpeed"] = num(c.groundSpeed);
    if (c.groundHeading != 0) j["groundHeading"] = num(c.groundHeading);
    Json tracks = Json::array();
    for (const Anim3DTrack& t : c.tracks) {
        const int comps = t.channel == Anim3DChannel::Weights              ? 1
                          : t.channel == Anim3DChannel::Rotation && c.quat ? 4
                                                                           : 3;
        // A weights key is one bare number, the others an array of `comps` numbers.
        auto value_json = [&](const std::array<float, 4>& v, int n) {
            return comps == 1 ? Json(num(v[0])) : floats_json(v, n);
        };
        Json keys = Json::array();
        for (const ClipKey& k : t.keys) {
            Json kj = Json::object();
            kj["t"] = num(k.t);
            kj["value"] = value_json(k.value, comps);
            if (k.interp == ClipInterp::Step)
                kj["interp"] = "step";
            else if (k.interp == ClipInterp::Bezier) {
                kj["interp"] = "bezier";
                kj["in"] = value_json(k.inTan, 3);
                kj["out"] = value_json(k.outTan, 3);
            } else if (k.interp == ClipInterp::Ease && k.ease >= 0 && std::size_t(k.ease) < clip_ease_names().size()) {
                kj["interp"] = clip_ease_names()[std::size_t(k.ease)];
            }
            keys.push_back(kj);
        }
        Json track = {{"bone", t.bone}, {"channel", anim3d_channel_name(t.channel)}};
        if (t.channel == Anim3DChannel::Weights) track["target"] = t.target;
        track["keys"] = keys;
        tracks.push_back(std::move(track));
    }
    j["tracks"] = tracks;
    if (!c.events.empty()) {
        Json ev = Json::array();
        for (const ClipEvent& e : c.events) {
            Json o = {{"t", num(e.t)}};
            if (!e.name.empty()) o["name"] = e.name;
            if (e.allBlend) o["blend"] = "all";
            if (e.data.is_object() && !e.data.empty()) o["data"] = e.data;
            if (e.feel.size() == 1)
                o["feel"] = e.feel.front();
            else if (!e.feel.empty())
                o["feel"] = Json(e.feel);
            ev.push_back(o);
        }
        j["events"] = ev;
    }
    if (!c.contacts.empty()) {
        Json cs = Json::array();
        for (const Anim3DContact& k : c.contacts)
            cs.push_back({{"bone", k.bone}, {"from", num(k.from)}, {"to", num(k.to)}});
        j["contacts"] = cs;
    }
    if (!c.markers.empty()) {
        Json ms = Json::array();
        for (const AnimMarker& m : c.markers) ms.push_back({{"name", m.name}, {"time", num(m.time)}});
        j["markers"] = ms;
    }
    if (c.additive.is_object()) j["additive"] = c.additive;
    if (c.generated.is_object()) j["generated"] = c.generated;
    return j;
}

// ===================================================================================================== loading ======

namespace {
struct CacheEntry {
    std::int64_t mtime = -1, size = -1;
    std::shared_ptr<const Anim3DClip> clip;
};
std::mutex g_mutex;
std::map<std::string, CacheEntry>& cache() {
    static std::map<std::string, CacheEntry> c;
    return c;
}
}  // namespace

Result<std::shared_ptr<const Anim3DClip>> load_anim3d(std::string_view pathView, std::vector<ClipIssue>* issues) {
    const std::string path(pathView);
    const std::int64_t mtime = fs::modified_time(path), size = fs::file_size(path);
    {
        std::lock_guard lock(g_mutex);
        auto it = cache().find(path);
        if (it != cache().end() && it->second.mtime == mtime && it->second.size == size) return it->second.clip;
    }
    auto text = fs::read_text(path);
    if (!text)
        return make_error(path + ": cannot read the clip: " + text.error().message,
                          text.error().hint.empty()
                              ? "3D clips are *.anim.json files; check the path in Animator.clips."
                              : text.error().hint);
    auto json = parse_json(*text, path);
    if (!json) return json.error();
    if (!is_anim3d_json(*json))
        return make_error(path + " /format: this is not a 3D bone clip",
                          "A 3D clip starts with {\"format\": \"factoria.anim3d/1\", ...}; 2D clips "
                          "(\"factoria.anim/1\") are played by an Animator with no glTF model.");
    auto parsed = parse_anim3d(*json, path, issues);
    if (!parsed) return parsed.error();
    auto clip = std::make_shared<Anim3DClip>(**parsed);
    clip->mtime = mtime;
    std::shared_ptr<const Anim3DClip> shared = clip;
    std::lock_guard lock(g_mutex);
    cache()[path] = CacheEntry{mtime, size, shared};
    return shared;
}

void clear_anim3d_cache() {
    std::lock_guard lock(g_mutex);
    cache().clear();
}

// ==================================================================================================== sampling ======

std::array<float, 4> sample_anim3d_track(const Anim3DTrack& tr, bool quat, float time) {
    const std::vector<ClipKey>& K = tr.keys;
    std::array<float, 4> out{};
    if (K.empty()) return out;
    const bool isQuat = quat && tr.channel == Anim3DChannel::Rotation;
    std::size_t i = 0;
    bool hold = true;
    if (K.size() > 1 && time > K.front().t) {
        if (time >= K.back().t) {
            i = K.size() - 1;
        } else {
            const auto it =
                std::upper_bound(K.begin(), K.end(), time, [](float t, const ClipKey& k) { return t < k.t; });
            i = std::size_t(it - K.begin()) - 1;
            hold = false;
        }
    }
    const ClipKey& a = K[i];
    if (hold || a.interp == ClipInterp::Step) {
        out = a.value;
        return out;
    }
    const ClipKey& b = K[i + 1];
    const float span = b.t - a.t;
    const float f = span > 1e-9f ? (time - a.t) / span : 1.0f;
    if (isQuat) {
        const float u = a.interp == ClipInterp::Ease ? clip_ease(a.ease, f) : f;
        const Quat q = slerp(normalize(Quat{a.value[0], a.value[1], a.value[2], a.value[3]}),
                             normalize(Quat{b.value[0], b.value[1], b.value[2], b.value[3]}), u);
        return {q.x, q.y, q.z, q.w};
    }
    if (a.interp == ClipInterp::Bezier) {
        const float t2 = f * f, t3 = t2 * f;
        const float h00 = 2 * t3 - 3 * t2 + 1, h10 = t3 - 2 * t2 + f, h01 = -2 * t3 + 3 * t2, h11 = t3 - t2;
        for (std::size_t c = 0; c < 3; ++c)
            out[c] = h00 * a.value[c] + h10 * span * a.outTan[c] + h01 * b.value[c] + h11 * span * b.inTan[c];
        return out;
    }
    const float u = a.interp == ClipInterp::Ease ? clip_ease(a.ease, f) : f;
    for (std::size_t c = 0; c < 3; ++c) out[c] = a.value[c] + (b.value[c] - a.value[c]) * u;
    return out;
}

Anim3DRootMotion anim3d_root_motion(const Anim3DClip& clip) {
    Anim3DRootMotion out;
    for (const char* bone : {"root", "hips", "pelvis"}) {
        for (const Anim3DTrack& t : clip.tracks) {
            if (t.channel != Anim3DChannel::Translation || t.bone != bone || t.keys.empty()) continue;
            const std::array<float, 4> a = sample_anim3d_track(t, clip.quat, 0.0f);
            const std::array<float, 4> b = sample_anim3d_track(t, clip.quat, clip.duration);
            out.found = true;
            out.bone = bone;
            out.displacement = Vec3{b[0] - a[0], b[1] - a[1], b[2] - a[2]};
            out.groundSpeed =
                clip.duration > 0.0f
                    ? std::sqrt(out.displacement.x * out.displacement.x + out.displacement.z * out.displacement.z) /
                          clip.duration
                    : 0.0f;
            return out;
        }
    }
    return out;
}

Anim3DBinding bind_anim3d(const Anim3DClip& clip, const SkeletonAsset& sk) {
    Anim3DBinding b;
    for (const Anim3DTrack& t : clip.tracks) {
        const int n = sk.find_node(t.bone);
        b.node.push_back(n);
        if (n < 0 && std::find(b.missing.begin(), b.missing.end(), t.bone) == b.missing.end())
            b.missing.push_back(t.bone);
    }
    return b;
}

namespace {
void apply_value(const Anim3DClip& clip, const Anim3DTrack& tr, const std::array<float, 4>& v, const SkelNode& rest,
                 std::size_t n, Pose& pose) {
    switch (tr.channel) {
        case Anim3DChannel::Rotation: {
            const Quat delta =
                clip.quat ? normalize(Quat{v[0], v[1], v[2], v[3]}) : Quat::from_euler_deg({v[0], v[1], v[2]});
            pose.rotation[n] = normalize(rest.rotation * delta);
            break;
        }
        case Anim3DChannel::Translation: pose.translation[n] = rest.translation + Vec3{v[0], v[1], v[2]}; break;
        case Anim3DChannel::Scale:
            pose.scale[n] = Vec3{rest.scale.x * v[0], rest.scale.y * v[1], rest.scale.z * v[2]};
            break;
        case Anim3DChannel::Weights: pose.set_weight(tr.target, v[0]); break;
    }
}
}  // namespace

void sample_anim3d(const Anim3DClip& clip, const Anim3DBinding& binding, const SkeletonAsset& sk, float time,
                   Pose& pose) {
    time = std::clamp(time, 0.0f, clip.duration);
    for (std::size_t i = 0; i < clip.tracks.size() && i < binding.node.size(); ++i) {
        const int n = binding.node[i];
        if (n < 0) continue;
        apply_value(clip, clip.tracks[i], sample_anim3d_track(clip.tracks[i], clip.quat, time),
                    sk.nodes[std::size_t(n)], std::size_t(n), pose);
    }
}

Vec3 anim3d_ground_direction(const Anim3DClip& clip) {
    if (clip.groundHeading == 0.0f) return {0.0f, 0.0f, 1.0f};
    const float a = radians(clip.groundHeading);
    return {det::sin(a), 0.0f, det::cos(a)};
}

namespace {
// What the hips do between the two ends of a clip: where they stand over the ground at time 0, how far they go and how
// much they turn about the up axis.
struct Travel {
    int hips = -1;
    Vec3 start{0, 0, 0}, distance{0, 0, 0};  // x, z only
    float turn = 0.0f;                       // degrees about +Y
};

Pose clip_pose(const Anim3DClip& clip, const Anim3DBinding& binding, const Rig3D& rig, float time) {
    Pose pose = rig.rest;
    sample_anim3d(clip, binding, *rig.skeleton, time, pose);
    return pose;
}

Quat about_up(float deg) { return Quat::axis_angle_deg({0, 1, 0}, deg); }

Travel hips_travel(const Rig3D& rig, const PoseFrame& first, const PoseFrame& last) {
    Travel out;
    // A rig with a bone of its own for the hips moves them ("Hips", "rig:Pelvis"); in a rig.bake skeleton the root is the
    // hips. Only bones count: a mesh node may be called "pelvis" too.
    for (const int n : rig.bones) {
        const std::string name = to_lower(rig.node(n).name);
        if (out.hips < 0 && (name.ends_with("hips") || name.ends_with("pelvis"))) out.hips = n;
    }
    if (out.hips < 0) out.hips = rig.find_role("root", 0, "");
    if (out.hips < 0) out.hips = rig.find("root");
    if (out.hips < 0) return out;
    const std::size_t h = std::size_t(out.hips);
    out.start = {first.pos[h].x, 0.0f, first.pos[h].z};
    out.distance = Vec3{last.pos[h].x, 0.0f, last.pos[h].z} - out.start;
    Quat d = last.rot[h] * first.rot[h].conjugate();
    if (d.w < 0.0f) d = {-d.x, -d.y, -d.z, -d.w};
    out.turn = degrees(2.0f * det::atan2(d.y, d.w));
    return out;
}
}  // namespace

bool anim3d_is_cycle(const Anim3DClip& clip, const SkeletonAsset* sk) {
    if (clip.loop) return true;
    if (!sk) return false;
    const Rig3D rig = make_rig3d(*sk, 0);
    const Anim3DBinding binding = bind_anim3d(clip, *sk);
    const PoseFrame first = pose_frame(*sk, clip_pose(clip, binding, rig, 0.0f));
    const PoseFrame last = pose_frame(*sk, clip_pose(clip, binding, rig, clip.duration));
    const Travel travel = hips_travel(rig, first, last);
    if (travel.hips < 0) return false;
    // A turn on the spot ends in the pose it began with, but its feet do not repeat: they stay where the turn put them.
    if (std::fabs(travel.turn) > 20.0f && length(travel.distance) < 0.05f) return false;
    // The hips and everything they carry end as they began, seen from where the hips have got to.
    const Quat back = about_up(-travel.turn);
    for (int n = 0; n < rig.node_count(); ++n) {
        int up = n;
        for (int i = 0; up >= 0 && up != travel.hips && i < rig.node_count(); ++i) up = rig.node(up).parent;
        if (up != travel.hips) continue;
        const std::size_t k = std::size_t(n);
        const Vec3 at = back.rotate(last.pos[k] - travel.start - travel.distance) + travel.start;
        if (length(at - first.pos[k]) > 0.02f) return false;
        if (rotation_angle_deg((back * last.rot[k]) * first.rot[k].conjugate()) > 3.0f) return false;
    }
    return true;
}

std::optional<Anim3DClip> anim3d_in_place(const Anim3DClip& clip, const SkeletonAsset& sk, float fps) {
    if (!(clip.duration > 0.0f) || !(fps > 0.0f) || !anim3d_is_cycle(clip, &sk)) return std::nullopt;
    const Rig3D rig = make_rig3d(sk, 0);
    const Anim3DBinding binding = bind_anim3d(clip, sk);
    const Travel travel = hips_travel(rig, pose_frame(sk, clip_pose(clip, binding, rig, 0.0f)),
                                      pose_frame(sk, clip_pose(clip, binding, rig, clip.duration)));
    const float distance = length(travel.distance);
    if (travel.hips < 0 || (clip.loop && distance <= 1e-3f && std::fabs(travel.turn) <= 0.1f)) return std::nullopt;
    const int frames = std::max(2, int(std::ceil(clip.duration * fps - 1e-4f)));
    const float step = clip.duration / float(frames);
    const std::size_t hips = std::size_t(travel.hips);
    const SkelNode& node = sk.nodes[hips];

    Anim3DClip out = clip;
    out.quat = true;
    out.loop = true;
    out.tracks.clear();
    // Every bone track, sampled at the frames (the last track of a bone and channel wins, as when the clip plays).
    std::map<std::pair<std::string, int>, const Anim3DTrack*> wanted;
    for (const Anim3DTrack& tr : clip.tracks)
        if (tr.channel != Anim3DChannel::Weights) wanted[{tr.bone, int(tr.channel)}] = &tr;
    wanted.try_emplace({node.name, int(Anim3DChannel::Rotation)}, nullptr);
    wanted.try_emplace({node.name, int(Anim3DChannel::Translation)}, nullptr);
    for (const auto& [key, tr] : wanted) {
        Anim3DTrack dense;
        dense.bone = key.first;
        dense.channel = Anim3DChannel(key.second);
        for (int i = 0; i <= frames; ++i) {
            ClipKey k;
            k.t = i == frames ? clip.duration : step * float(i);
            k.interp = ClipInterp::Linear;
            const bool turns = dense.channel == Anim3DChannel::Rotation;
            if (tr) {
                k.value = sample_anim3d_track(*tr, clip.quat, k.t);
                if (turns && !clip.quat) {
                    const Quat q = Quat::from_euler_deg({k.value[0], k.value[1], k.value[2]});
                    k.value = {q.x, q.y, q.z, q.w};
                }
            } else if (turns) {
                k.value = {0, 0, 0, 1};
            }
            if (dense.bone == node.name && dense.channel != Anim3DChannel::Scale) {
                const PoseFrame frame = pose_frame(sk, clip_pose(clip, binding, rig, k.t));
                const float f = float(i) / float(frames);
                const Quat back = about_up(-travel.turn * f);
                const Vec3 parentPos = node.parent >= 0 ? frame.pos[std::size_t(node.parent)] : Vec3{0, 0, 0};
                const Quat parentRot = node.parent >= 0 ? frame.rot[std::size_t(node.parent)] : Quat{0, 0, 0, 1};
                if (turns) {
                    const Quat q =
                        rig.rest.rotation[hips].conjugate() * (parentRot.conjugate() * (back * frame.rot[hips]));
                    k.value = {q.x, q.y, q.z, q.w};
                } else {
                    const Vec3 at = back.rotate(frame.pos[hips] - travel.start - travel.distance * f) + travel.start;
                    const Vec3 v = parentRot.conjugate().rotate(at - parentPos) - rig.rest.translation[hips];
                    k.value = {v.x, v.y, v.z, 0};
                }
            }
            if (turns && i > 0) {
                const std::array<float, 4>& p = dense.keys.back().value;
                if (p[0] * k.value[0] + p[1] * k.value[1] + p[2] * k.value[2] + p[3] * k.value[3] < 0.0f)
                    for (float& v : k.value) v = -v;
            }
            dense.keys.push_back(k);
        }
        dense.keys.back().value = dense.keys.front().value;
        out.tracks.push_back(std::move(dense));
    }
    if (distance > 0.05f) {
        out.groundSpeed = distance / clip.duration;
        out.groundHeading = degrees(det::atan2(travel.distance.x, travel.distance.z));
        if (out.groundHeading < 0.0f) out.groundHeading += 360.0f;
    }
    return out;
}

std::vector<AnimMarker> anim3d_contact_markers(const Anim3DClip& clip, const SkeletonAsset* sk,
                                               const std::vector<std::string>& limbs) {
    std::vector<AnimMarker> out;
    if (clip.contacts.empty()) return out;
    const Rig3D rig = sk ? make_rig3d(*sk, 0) : Rig3D{};
    // The marker a contact's bone gives: the limb's role and its side ("" when it is not one of `limbs`).
    auto mark_of = [&](const std::string& bone) -> std::string {
        for (const std::string& limb : limbs) {
            const int left = sk ? rig.find_role(limb, 0, "l") : -1, right = sk ? rig.find_role(limb, 0, "r") : -1;
            if (left >= 0 || right >= 0) {
                const int node = rig.find(bone);
                if (node >= 0 && node == left) return limb + "L";
                if (node >= 0 && node == right) return limb + "R";
                continue;
            }
            const std::string name = to_lower(bone);
            if (name.find(limb) == std::string::npos) continue;
            if (name.ends_with("_l") || name.ends_with(".l") || name.find("left") != std::string::npos)
                return limb + "L";
            if (name.ends_with("_r") || name.ends_with(".r") || name.find("right") != std::string::npos)
                return limb + "R";
        }
        return {};
    };
    const float eps = std::max(1.0e-3f, clip.duration * 1.0e-3f);
    std::optional<bool> cycle;  // asked only when a plant begins at time 0
    for (const Anim3DContact& c : clip.contacts) {
        const std::string name = mark_of(c.bone);
        if (name.empty() || (c.from <= eps && c.to >= clip.duration - eps)) continue;
        if (c.from <= eps) {
            // Planted at time 0: in a clip that is no cycle the foot did not land there.
            if (!cycle) cycle = anim3d_is_cycle(clip, sk);
            if (!*cycle) continue;
            // A stance written in two pieces across the loop starts where the later piece does.
            if (std::any_of(clip.contacts.begin(), clip.contacts.end(), [&](const Anim3DContact& o) {
                    return o.bone == c.bone && o.from > eps && o.to >= clip.duration - eps;
                }))
                continue;
        }
        out.push_back({c.from, name});
    }
    std::stable_sort(out.begin(), out.end(), [](const AnimMarker& a, const AnimMarker& b) { return a.time < b.time; });
    return out;
}

AnimClip anim3d_to_anim_clip(const Anim3DClip& clip, const Anim3DBinding& binding, const SkeletonAsset& sk,
                             const std::string& name) {
    AnimClip out;
    out.name = name;
    out.duration = clip.duration;
    out.loop = clip.loop ? 1 : 0;
    out.additive = clip.is_additive();
    for (const ClipEvent& e : clip.events) out.events.push_back({e.t, e.name, e.data, e.feel, e.allBlend});
    out.markers = clip.markers.empty() ? anim3d_contact_markers(clip, &sk) : clip.markers;
    for (std::size_t ti = 0; ti < clip.tracks.size() && ti < binding.node.size(); ++ti) {
        const int node = binding.node[ti];
        if (node < 0) continue;
        const Anim3DTrack& tr = clip.tracks[ti];
        const SkelNode& rest = sk.nodes[std::size_t(node)];
        // Times: every key, plus sub-keys inside segments that are not straight lines in the value the glTF channel holds.
        std::vector<float> times;
        for (std::size_t k = 0; k < tr.keys.size(); ++k) {
            const ClipKey& a = tr.keys[k];
            times.push_back(a.t);
            if (k + 1 >= tr.keys.size()) break;
            const ClipKey& b = tr.keys[k + 1];
            if (a.interp == ClipInterp::Step) {
                if (b.t - a.t > 2e-4f) times.push_back(b.t - 1e-4f);
                continue;
            }
            int parts = 1;
            if (a.interp == ClipInterp::Ease || a.interp == ClipInterp::Bezier) parts = 8;
            if (tr.channel == Anim3DChannel::Rotation) {
                float span = 0.0f;
                if (clip.quat) {
                    const Quat qa = normalize(Quat{a.value[0], a.value[1], a.value[2], a.value[3]}),
                               qb = normalize(Quat{b.value[0], b.value[1], b.value[2], b.value[3]});
                    span = rotation_angle_deg(qb * qa.conjugate());
                } else {
                    for (int c = 0; c < 3; ++c)
                        span = std::max(span, std::fabs(b.value[std::size_t(c)] - a.value[std::size_t(c)]));
                }
                parts = std::max(parts, int(std::ceil(span / 8.0f)));
            }
            parts = std::clamp(parts, 1, 64);
            for (int s = 1; s < parts; ++s) times.push_back(a.t + (b.t - a.t) * float(s) / float(parts));
        }
        AnimChannel ch;
        ch.node = node;
        ch.path = tr.channel == Anim3DChannel::Rotation      ? AnimPath::Rotation
                  : tr.channel == Anim3DChannel::Translation ? AnimPath::Translation
                  : tr.channel == Anim3DChannel::Weights     ? AnimPath::Weights
                                                             : AnimPath::Scale;
        if (ch.path == AnimPath::Weights) ch.targetNames = {tr.target};
        ch.interp = AnimInterp::Linear;
        Pose scratch = rest_pose(sk);
        for (float t : times) {
            ch.times.push_back(t);
            apply_value(clip, tr, sample_anim3d_track(tr, clip.quat, t), rest, std::size_t(node), scratch);
            const std::size_t n = std::size_t(node);
            if (ch.path == AnimPath::Rotation) {
                Quat q = scratch.rotation[n];
                if (!ch.values.empty()) {  // stay in one hemisphere so the glTF slerp takes the short way
                    const std::size_t o = ch.values.size() - 4;
                    if (ch.values[o] * q.x + ch.values[o + 1] * q.y + ch.values[o + 2] * q.z + ch.values[o + 3] * q.w <
                        0.0f)
                        q = {-q.x, -q.y, -q.z, -q.w};
                }
                ch.values.insert(ch.values.end(), {q.x, q.y, q.z, q.w});
            } else if (ch.path == AnimPath::Weights) {
                ch.values.push_back(*scratch.find_weight(tr.target));
            } else {
                const Vec3 v = ch.path == AnimPath::Translation ? scratch.translation[n] : scratch.scale[n];
                ch.values.insert(ch.values.end(), {v.x, v.y, v.z});
            }
        }
        out.channels.push_back(std::move(ch));
    }
    return out;
}

std::vector<ClipIssue> check_anim3d_rig(const Anim3DClip& clip, const Rig3D& rig) {
    std::vector<ClipIssue> out;
    const std::vector<std::string> names = rig.bone_names();
    for (std::size_t i = 0; i < clip.tracks.size(); ++i) {
        if (clip.tracks[i].channel == Anim3DChannel::Weights) {
            // A weights track sits on the node that carries the mesh, which is usually not a skin bone: any node of the model will do.
            if (rig.skeleton && rig.skeleton->find_node(clip.tracks[i].bone) >= 0) continue;
            std::vector<std::string> nodes;
            if (rig.skeleton)
                for (const SkelNode& n : rig.skeleton->nodes) nodes.push_back(n.name);
            out.push_back({"/tracks/" + std::to_string(i) + "/bone",
                           "this model has no node '" + clip.tracks[i].bone + "' for the morph weights of '" +
                               clip.tracks[i].target + "'",
                           did_you_mean(clip.tracks[i].bone, nodes) +
                               " A weights track names the glTF node that carries the mesh (not a bone)."});
            continue;
        }
        if (rig.find(clip.tracks[i].bone) < 0)
            out.push_back({"/tracks/" + std::to_string(i) + "/bone",
                           "this model has no bone '" + clip.tracks[i].bone + "'" +
                               (rig.templateName.empty() ? std::string() : " (its rig is a " + rig.templateName + ")"),
                           (names.empty() ? std::string("The model has no skin. ")
                                          : did_you_mean(clip.tracks[i].bone, names) + " ") +
                               "A clip made for another skeleton is carried over with anim3d.retarget."});
    }
    for (std::size_t i = 0; i < clip.contacts.size(); ++i)
        if (rig.find(clip.contacts[i].bone) < 0)
            out.push_back({"/contacts/" + std::to_string(i) + "/bone",
                           "this model has no bone '" + clip.contacts[i].bone + "'",
                           did_you_mean(clip.contacts[i].bone, names)});
    return out;
}

}  // namespace fa
