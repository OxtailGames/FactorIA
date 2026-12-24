// The commands that look at clips and at the entities that play them: anim.list (clips, tracks, layers, current state),
// anim.pose (pose an entity as a clip is at a time), anim.filmstrip (a grid picture of a clip's poses, optionally with onion
// skin) and anim.check (what is wrong with a clip or with how it fits its character). The editing commands are in
// anim_commands.cpp.
//
// Posing changes the entity (the clip's fields, the bones, the IK); anim.pose keeps the pose on purpose, anim.filmstrip and
// anim.check put everything back where it was when they are done (PoseGuard).
#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <format>
#include <map>
#include <set>

#include "anim_view_internal.h"
#include "authoring_internal.h"
#include "fa/core/fs.h"
#include "fa/core/image_tools.h"
#include "fa/core/strings.h"
#include "fa/scene/anim3d.h"
#include "fa/scene/anim3d_clean.h"
#include "fa/scene/animation.h"
#include "fa/scene/rig_doc.h"
#include "fa/scene/anim_clip.h"
#include "fa/scene/bones2d.h"
#include "fa/scene/puppet2d.h"
#include "fa/scene/bounds.h"

namespace fa {

namespace anim_internal {

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

constexpr int kMaxFilmstripTiles = 64;
constexpr int kMaxSheetSide = 8192;
constexpr double kAutoSheetWidth = 1600;

std::string abs_path(const std::string& p) {
    if (fs::is_absolute(p)) return p;
    return fs::resolve(p).generic_string();
}

double round3(double v) { return std::round(v * 1000.0) / 1000.0; }

Animator& need_animator(Engine::Impl& I, Entity e, const char* command) {
    Animator* a = I.world.get<Animator>(e);
    if (!a)
        throw CommandError("invalid_argument", std::format("{}: '{}' has no Animator.", command, I.world.id_of(e)),
                           "Add one: scene.set_component {id, component: \"Animator\", fields: {clips: {\"walk\": "
                           "\"anim/walk.anim.json\"}}}.");
    return *a;
}

// The Animator clip NAME for `clip`: a key of Animator.clips, or the file one of them names.
std::string clip_name_of(Entity e, const Animator& a, const Json& clip, const World& w) {
    if (!clip.is_string() || clip.get<std::string>().empty())
        throw CommandError("invalid_argument", "Missing `clip`.",
                           "Pass a clip name of the Animator (anim.list shows them), e.g. \"walk\".");
    const std::string want = clip.get<std::string>();
    std::vector<std::string> names;
    if (a.clips.is_object())
        for (auto it = a.clips.begin(); it != a.clips.end(); ++it) {
            names.push_back(it.key());
            if (it.key() == want || (it.value().is_string() && it.value().get<std::string>() == want)) return it.key();
        }
    throw CommandError("not_found",
                       std::format("'{}' has no clip '{}'. {}", w.id_of(e), want, did_you_mean(want, names)),
                       names.empty() ? "Its Animator.clips is empty: add {\"walk\": \"anim/walk.anim.json\"}."
                                     : "Its clips: " + join(names, ", ") + ".");
}

void collect_subtree(const World& w, Entity e, std::vector<Entity>& out) {
    out.push_back(e);
    for (Entity c : w.children(e)) collect_subtree(w, c, out);
}

std::string part_path(const World& w, Entity root, Entity e) {
    std::vector<std::string> names;
    for (Entity c = e; c != root && c != kNullEntity; c = w.parent(c)) names.push_back(w.info(c).name);
    std::reverse(names.begin(), names.end());
    return join(names, "/");
}

// Everything a posing session changes: the Animator's clip, time and playing, the fields the clips drive and the bones'
// Transform (the IK writes them). Put back by the destructor, so a failed command leaves the entity as it was.
// (PoseGuard is declared in anim_view_internal.h.)
PoseGuard::PoseGuard(World& w, Entity root, const std::vector<const ClipAsset*>& clips) : w_(w), root_(root) {
    Animator* a = w.get<Animator>(root);
    if (a) {
        clip_ = a->clip;
        time_ = a->time;
        playing_ = a->playing;
        hasAnimator_ = true;
    }
    std::vector<Entity> sub;
    collect_subtree(w, root, sub);
    std::set<std::pair<u64, const FieldInfo*>> seen;
    auto remember = [&](Entity e, const TypeInfo& type, const FieldInfo& f) {
        if (!seen.insert({e.bits(), &f}).second) return;
        if (const void* obj = std::as_const(w_).get(e, type)) saved_.push_back({e, &type, &f, field_to_json(f, obj)});
    };
    for (const ClipAsset* clip : clips)
        for (const ClipTrack& tr : clip->tracks) {
            auto part = resolve_clip_path(w, root, tr.path);
            if (part.ok() && tr.type && tr.info) remember(*part, *tr.type, *tr.info);
        }
    if (const TypeInfo* tt = TypeRegistry::global().of<Transform>())
        if (const FieldInfo *p = tt->field("position"), *r = tt->field("rotation"), *s = tt->field("scale");
            p && r && s)
            for (Entity e : sub)
                if (w.has<Bone2D>(e)) {
                    remember(e, *tt, *p);
                    remember(e, *tt, *r);
                    remember(e, *tt, *s);  // a Puppet2D scales bones too
                }
    // The bones a Puppet2D of the subtree deforms, wherever they are (a puppet looks its bones up under its parents too).
    if (const TypeInfo* tt = TypeRegistry::global().of<Transform>())
        if (const FieldInfo *p = tt->field("position"), *r = tt->field("rotation"), *s = tt->field("scale");
            p && r && s)
            for (Entity b : puppet2d_bones(w, root)) {
                remember(b, *tt, *p);
                remember(b, *tt, *r);
                remember(b, *tt, *s);
            }
}

PoseGuard::~PoseGuard() {
    for (const Saved& s : saved_)
        if (w_.alive(s.e))
            if (void* obj = w_.get(s.e, *s.type)) (void)field_from_json(*s.field, obj, s.value);
    Animator* a = w_.alive(root_) ? w_.get<Animator>(root_) : nullptr;
    if (a && hasAnimator_) {
        if (!clip_.empty() && a->clips.is_object() && a->clips.contains(clip_))
            (void)animator_sample(w_, root_, clip_, time_);
        a->clip = clip_;
        a->time = time_;
        a->playing = playing_;
    }
}

void pose_entity(World& w, Entity e, const std::string& clip, float t) {
    auto r = animator_sample(w, e, clip, t);
    if (!r.ok()) throw CommandError("invalid_argument", r.error().message, r.error().hint);
    bind_pending_skins(w);
    update_puppets2d(w, 1.0f / 60.0f,
                     e);  // the order of the engine step: clips, puppets, IK (only this character's puppets)
    update_ik2d(w);
}

Json issues_to_json(const std::vector<ClipIssue>& issues) {
    Json arr = Json::array();
    for (const ClipIssue& i : issues)
        arr.push_back(Json::object({{"pointer", i.pointer}, {"message", i.message}, {"hint", i.hint}}));
    return arr;
}

std::shared_ptr<const ClipAsset> load_clip_or_throw(const std::string& file, const std::string& what) {
    std::vector<ClipIssue> issues;
    auto c = load_anim_clip(file, &issues);
    if (c.ok()) return *c;
    throw CommandError("invalid_argument", what + ": " + c.error().message, c.error().hint,
                       Json::object({{"issues", issues_to_json(issues)}}));
}

std::string track_label(const ClipTrack& tr) {
    return (tr.path.empty() ? std::string("(the entity itself)") : tr.path) + " " + tr.component + "." + tr.spelled;
}

// Largest spread of any channel over the keys of a track.
double track_spread(const ClipTrack& tr) {
    double spread = 0;
    for (int c = 0; c < tr.channels; ++c) {
        double lo = 1e30, hi = -1e30;
        for (const ClipKey& k : tr.keys) {
            lo = std::min<double>(lo, k.value[std::size_t(c)]);
            hi = std::max<double>(hi, k.value[std::size_t(c)]);
        }
        spread = std::max(spread, hi - lo);
    }
    return spread;
}

double wrap180(double d) {
    d = std::fmod(d, 360.0);
    if (d > 180) d -= 360;
    if (d < -180) d += 360;
    return d;
}

// True when the file is a 3D bone clip (format factoria.anim3d/1); a file that cannot be read or parsed is left to the 2D loader's error.
bool is_anim3d_file(const std::string& file) {
    auto text = fs::read_text(file);
    if (!text.ok()) return false;
    auto doc = parse_json(*text, file);
    return doc.ok() && is_anim3d_json(*doc);
}

Json clip_detail(const std::string& file, bool full) {
    Json j = Json::object({{"file", file}});
    std::vector<ClipIssue> issues;
    auto c = load_anim_clip(file, &issues);
    if (!c.ok()) {
        j["error"] = c.error().message;
        if (!c.error().hint.empty()) j["hint"] = c.error().hint;
        if (!issues.empty()) j["issues"] = issues_to_json(issues);
        return j;
    }
    const ClipAsset& clip = **c;
    j["duration"] = clip.duration;
    j["loop"] = clip.loop;
    if (!clip.doc.empty()) j["doc"] = clip.doc;
    Json tracks = Json::array();
    for (std::size_t i = 0; i < clip.tracks.size(); ++i) {
        const ClipTrack& tr = clip.tracks[i];
        tracks.push_back(Json::object({{"index", i},
                                       {"path", tr.path},
                                       {"component", tr.component},
                                       {"field", tr.spelled},
                                       {"keys", tr.keys.size()},
                                       {"first", tr.keys.front().t},
                                       {"last", tr.keys.back().t},
                                       {"stepped", tr.stepped}}));
    }
    j["tracks"] = tracks;
    Json events = Json::array();
    for (const ClipEvent& e : clip.events) events.push_back(Json::object({{"t", e.t}, {"name", e.name}}));
    j["events"] = events;
    if (full) {
        auto text = fs::read_text(file);
        if (text.ok())
            if (auto doc = parse_json(*text, file); doc.ok()) j["source"] = *doc;
    }
    return j;
}

struct Finding {
    std::string kind, severity, clip, track, part, message, hint;
    Json to_json() const {
        Json j = Json::object({{"kind", kind}, {"severity", severity}, {"clip", clip}});
        if (!track.empty()) j["track"] = track;
        if (!part.empty()) j["part"] = part;
        j["message"] = message;
        j["hint"] = hint;
        return j;
    }
};

// The checks that need only the clip.
void check_clip_alone(const std::string& label, const ClipAsset& clip, std::vector<Finding>& out) {
    const std::string file = clip.path.empty() ? label : clip.path;
    for (const ClipTrack& tr : clip.tracks) {
        const std::string name = track_label(tr);
        const std::string trackJson = std::format("{{\"path\":\"{}\",\"field\":\"{}\"}}", tr.path, tr.spelled);
        if (tr.keys.size() >= 2) {
            bool same = true;
            for (std::size_t i = 1; i < tr.keys.size() && same; ++i) {
                if (tr.stepped)
                    same = tr.keys[i].raw == tr.keys[0].raw;
                else
                    for (int c = 0; c < tr.channels; ++c)
                        if (std::fabs(tr.keys[i].value[std::size_t(c)] - tr.keys[0].value[std::size_t(c)]) > 1e-6f)
                            same = false;
            }
            if (same)
                out.push_back(
                    {"no_change", "warning", label, name, tr.path,
                     std::format("The track {} has {} keys but every key holds the same value, so it changes nothing.",
                                 name, tr.keys.size()),
                     "Give one of its keys the pose you want, or remove the track: anim.remove_track {\"path\":\"" +
                         file + "\",\"track\":" + trackJson + "}."});
        }
        if (clip.loop && !tr.stepped && tr.keys.size() >= 2 && clip.duration > 0) {
            std::array<float, 4> a{}, b{};
            const Json* raw = nullptr;
            sample_clip_track(tr, 0.0f, a, &raw);
            sample_clip_track(tr, clip.duration, b, &raw);
            double worst = 0;
            for (int c = 0; c < tr.channels; ++c) {
                const double d = tr.angle ? wrap180(double(b[std::size_t(c)]) - a[std::size_t(c)])
                                          : double(b[std::size_t(c)]) - a[std::size_t(c)];
                if (std::fabs(d) > std::fabs(worst)) worst = d;
            }
            const double tol = std::max(1e-4, 0.02 * track_spread(tr));
            if (std::fabs(worst) > tol)
                out.push_back({"loop_jump", "warning", label, name, tr.path,
                               std::format("The clip loops but the track {} ends {} away from where it starts (at "
                                           "t={}: {}, at t=0: {}), so the loop snaps back every cycle.",
                                           name, round3(std::fabs(worst)), clip.duration, round3(b[0]), round3(a[0])),
                               std::format("Key t={} with the same value as t=0: anim.set_keys "
                                           "{{\"path\":\"{}\",\"track\":{},\"keys\":[{{\"t\":{},\"value\":<the value "
                                           "at t=0>}}]}}, or set loop false.",
                                           clip.duration, file, trackJson, clip.duration)});
        }
    }
}

// ---------------------------------------------------------------------------------------------------- 3D bone clips --

// The length of the leg that ends in `bone` (the bone's head to its parent's, plus that one's to its parent's: foot - shin - thigh; a toe
// counts from the foot it hangs from), the yardstick a slide is judged by. Falls back to the foot's height above the floor, then to 1.
float leg_length(const Rig3D& rig, int node) {
    float len = 0.0f;
    int n = node;
    // A contact on a toe stands on the foot's leg: start at the foot bone the toe hangs from.
    if (rig.node(n).role == "toe" && rig.node(n).parent >= 0) n = rig.node(n).parent;
    for (int i = 0; i < 2 && n >= 0; ++i) {
        const int parent = rig.node(n).parent;
        if (parent < 0) break;
        const Vec3 d = rig.rest_head(n) - rig.rest_head(parent);
        len += std::sqrt(d.x * d.x + d.y * d.y + d.z * d.z);
        n = parent;
    }
    if (len < 1e-3f) len = std::fabs(rig.rest_head(node).y);
    return len < 1e-3f ? 1.0f : len;
}

// A foot that slides this much of its leg length while it is planted is a `warning`; this much, an `error` (the foot visibly skates).

std::string anim3d_track_label(const Anim3DTrack& tr) { return tr.bone + "." + anim3d_channel_name(tr.channel); }

// How far apart two keys of a track are: degrees for a rotation (an euler angle the short way round, so a track crossing +-180 is
// not far from itself; a quaternion by the angle between the two, so a flipped sign is the same rotation), model units otherwise.
double anim3d_key_distance(const Anim3DClip& clip, const Anim3DTrack& tr, const ClipKey& a, const ClipKey& b) {
    if (tr.channel == Anim3DChannel::Rotation && clip.quat) {
        double dot = 0;
        for (int c = 0; c < 4; ++c) dot += double(a.value[std::size_t(c)]) * double(b.value[std::size_t(c)]);
        return 2.0 * std::acos(std::min(1.0, std::fabs(dot))) * 57.29577951308232;
    }
    double worst = 0;
    for (int c = 0; c < 3; ++c) {
        const double d = double(b.value[std::size_t(c)]) - double(a.value[std::size_t(c)]);
        worst = std::max(worst, std::fabs(tr.channel == Anim3DChannel::Rotation ? wrap180(d) : d));
    }
    return worst;
}

// The checks of a 3D bone clip: no_change and loop_jump on its tracks, bones the rig lacks, and foot_skate (needs the rig).
void check_anim3d_clip(const std::string& label, const std::string& file, const Anim3DClip& clip, const Rig3D* rig,
                       std::string_view rigPath, std::vector<Finding>& out, std::vector<std::string>& notes) {
    for (const Anim3DTrack& tr : clip.tracks) {
        if (tr.keys.empty()) continue;
        const std::string name = anim3d_track_label(tr);
        const bool rotation = tr.channel == Anim3DChannel::Rotation;
        double spread = 0;
        for (const ClipKey& k : tr.keys) spread = std::max(spread, anim3d_key_distance(clip, tr, tr.keys.front(), k));
        const Json trackJson =
            Json::object({{"path", file}, {"bone", tr.bone}, {"channel", anim3d_channel_name(tr.channel)}});
        if (tr.keys.size() >= 2 && spread <= 1e-6)
            out.push_back({"no_change", "warning", label, name, tr.bone,
                           std::format("The track {} has {} keys but every key holds the same value, so it changes "
                                       "nothing.",
                                       name, tr.keys.size()),
                           "Give one of its keys the pose you want, or remove the track: anim3d.remove_track " +
                               trackJson.dump() + "."});
        if (clip.loop && tr.keys.size() >= 2) {
            const double worst = anim3d_key_distance(clip, tr, tr.keys.front(), tr.keys.back());
            if (worst > std::max(rotation ? 0.5 : 1e-4, 0.02 * spread))
                out.push_back(
                    {"loop_jump", "warning", label, name, tr.bone,
                     std::format("The clip loops but the track {} ends {} {} away from where it starts, so "
                                 "the loop snaps back every cycle.",
                                 name, round3(worst), rotation ? "degrees" : "units"),
                     std::format("Key the last pose the same as the first one at t={} (anim3d.set_keys {}, with "
                                 "`keys`), or set loop false (anim3d.set_clip).",
                                 clip.duration, trackJson.dump())});
        }
    }
    if (!rig) return;  // the caller said why in `notes`
    std::set<std::string> seenBones;
    for (const ClipIssue& issue : check_anim3d_rig(clip, *rig)) {
        if (issue.pointer.rfind("/tracks/", 0) != 0) continue;  // a contact on an unknown bone is a note, below
        const std::size_t index = std::min(std::size_t(std::atoi(issue.pointer.c_str() + 8)), clip.tracks.size() - 1);
        const Anim3DTrack& tr = clip.tracks[index];
        if (!seenBones.insert(tr.bone).second) continue;
        out.push_back({"unknown_part", "error", label, anim3d_track_label(tr), tr.bone,
                       file + " " + issue.pointer + ": " + issue.message, issue.hint});
    }
    const FootSkateReport skate = foot_skate(clip, *rig);
    std::string unknown;
    std::set<std::string> unknownSeen;
    for (const FootSkateReport::Foot& f : skate.feet) {
        if (!f.known) {
            if (unknownSeen.insert(f.bone).second) unknown += (unknown.empty() ? "'" : ", '") + f.bone + "'";
            continue;
        }
        const int node = rig->find(f.bone);
        const double ratio = node >= 0 ? double(f.worstSlide) / double(leg_length(*rig, node)) : 0.0;
        if (ratio < kSlideWarning) continue;
        const std::string cleaned = file.size() > 10 && file.ends_with(".anim.json")
                                        ? file.substr(0, file.size() - 10) + "_clean.anim.json"
                                        : file + "_clean.anim.json";
        Json call = Json::object({{"path", file}, {"out", cleaned}, {"lockFeet", true}});
        if (!rigPath.empty() && clip.rig != rigPath)
            call["rig"] = std::string(rigPath);  // clean the rig that was measured
        if (fs::exists(cleaned)) call["overwrite"] = true;
        out.push_back({"foot_skate", ratio >= kSlideError ? "error" : "warning", label, "", f.bone,
                       std::format("The foot '{}' slides up to {} units ({}% of its leg) while it is planted, between "
                                   "t={} and t={}{}, so it skates over the ground.",
                                   f.bone, round3(f.worstSlide), round3(ratio * 100.0), round3(f.from), round3(f.to),
                                   f.from > f.to ? " (the contact runs across the loop end)" : ""),
                       "Hold the foot where it lands: anim3d.clean " + call.dump() +
                           " (it writes a cleaned copy; the original stays)."});
    }
    if (!unknown.empty())
        notes.push_back("Clip '" + label + "' has contacts on " + unknown +
                        ", which the rig lacks: those contacts were not measured for foot_skate.");
}

// The .rig.glb a rig document bakes to: its `output.path`, else the .rig.glb next to it. A .glb is itself. The suffix is matched
// without regard to case.
std::string rig_model_path(const std::string& want) {
    if (!to_lower(want).ends_with(".rig.json")) return want;
    auto norm = fs::normalize_checked(want);
    if (norm.ok()) {
        auto doc = load_rig_doc(*norm);
        if (doc.ok() && !doc->outputPath.empty()) return doc->outputPath;
    }
    return want.substr(0, want.size() - 9) + ".rig.glb";
}

// The baked rig of a 3D clip, the first of these that loads: `rigArg` (an error when it does not), the clip's own `rig`, the
// Animator's `model`, the entity's MeshRenderer mesh when it is a model file, the model the Animator already loaded. Without one
// `notes` says so (the clip checks that need no rig still run).
std::shared_ptr<const SkeletonAsset> rig_for_anim3d_check(Engine::Impl& I, Entity root, const std::string& label,
                                                          const std::string& command, const std::string& rigArg,
                                                          const Anim3DClip& clip, const Animator* animator,
                                                          std::string& rigPath, std::vector<std::string>& notes) {
    std::vector<std::string> candidates;
    if (!rigArg.empty()) candidates.push_back(rigArg);
    if (!clip.rig.empty()) candidates.push_back(clip.rig);
    if (animator && !animator->model.empty()) candidates.push_back(animator->model);
    if (root != kNullEntity)
        if (const MeshRenderer* mr = I.world.get<MeshRenderer>(root)) {
            const std::string m = to_lower(mr->mesh);
            if (m.ends_with(".glb") || m.ends_with(".gltf")) candidates.push_back(mr->mesh);
        }
    if (animator && !animator->rt.skeletonPath.empty()) candidates.push_back(animator->rt.skeletonPath);
    std::string tried;
    for (std::size_t i = 0; i < candidates.size(); ++i) {
        const std::string want = rig_model_path(candidates[i]);
        auto norm = fs::normalize_checked(want);
        std::string problem = norm.ok() ? "" : norm.error().message;
        if (norm.ok()) {
            auto sk = load_skeleton(*norm, I.world.import_limits());
            if (sk.ok() && !(*sk)->skins.empty()) {
                rigPath = *norm;
                return *sk;
            }
            problem = sk.ok() ? "it has no skin" : sk.error().message;
        }
        if (i == 0 && !rigArg.empty())
            throw CommandError("invalid_argument", command + ": `rig` '" + rigArg + "' is not a baked rig: " + problem,
                               "Pass the .rig.glb that rig.bake wrote, e.g. \"assets/models/hero.rig.glb\".");
        tried += (tried.empty() ? "" : "; ") + want + ": " + problem;
    }
    notes.push_back(
        "Clip '" + label + "': no rig found" + (tried.empty() ? "" : " (" + tried + ")") +
        ", so the bones and foot_skate checks were skipped. Pass `rig` (the baked .rig.glb the clip is for).");
    return nullptr;
}

// The orthographic world rectangle of the camera that draws the game, or nullopt (no camera, or a perspective one).
Json marker_json(const std::vector<AnimMarker>& markers) {
    Json list = Json::array();
    for (const AnimMarker& m : markers) list.push_back(Json::object({{"name", m.name}, {"time", round3(m.time)}}));
    return list;
}

// The sync markers a 3D clip plays with and where they come from: its own (`clip`), else the ones its foot contacts
// stand for (`contacts`), else none.
Json clip3d_markers(const Anim3DClip& clip, const SkeletonAsset* skeleton, std::string& from) {
    if (!clip.markers.empty()) {
        from = "clip";
        return marker_json(clip.markers);
    }
    const std::vector<AnimMarker> derived = anim3d_contact_markers(clip, skeleton);
    from = derived.empty() ? "none" : "contacts";
    return marker_json(derived);
}

// What anim.list says of a clip file: a 2D clip's tracks and events, or a 3D clip's tracks, contacts and sync markers.
Json describe_clip(Engine::Impl& I, const std::string& file, bool full) {
    if (!is_anim3d_file(file)) return clip_detail(file, full);
    Json j = Json::object({{"file", file}, {"format", kAnim3DFormat}});
    std::vector<ClipIssue> issues;
    auto c = load_anim3d(file, &issues);
    if (!c.ok()) {
        j["error"] = c.error().message;
        if (!c.error().hint.empty()) j["hint"] = c.error().hint;
        if (!issues.empty()) j["issues"] = issues_to_json(issues);
        return j;
    }
    const Anim3DClip& clip = **c;
    j["duration"] = clip.duration;
    j["loop"] = clip.loop;
    if (!clip.doc.empty()) j["doc"] = clip.doc;
    Json tracks = Json::array();
    for (const Anim3DTrack& tr : clip.tracks)
        tracks.push_back(
            Json::object({{"bone", tr.bone}, {"channel", anim3d_channel_name(tr.channel)}, {"keys", tr.keys.size()}}));
    j["tracks"] = tracks;
    Json events = Json::array();
    for (const ClipEvent& e : clip.events) events.push_back(Json::object({{"t", e.t}, {"name", e.name}}));
    j["events"] = events;
    Json contacts = Json::array();
    for (const Anim3DContact& k : clip.contacts)
        contacts.push_back(Json::object({{"bone", k.bone}, {"from", round3(k.from)}, {"to", round3(k.to)}}));
    j["contacts"] = contacts;
    std::string rigPath, from;
    std::vector<std::string> ignored;  // without a rig the bone names say which foot is which
    const auto skeleton = rig_for_anim3d_check(I, kNullEntity, file, "anim.list", "", clip, nullptr, rigPath, ignored);
    j["markers"] = clip3d_markers(clip, skeleton.get(), from);
    j["markersFrom"] = from;
    if (full) {
        auto text = fs::read_text(file);
        if (text.ok())
            if (auto doc = parse_json(*text, file); doc.ok()) j["source"] = *doc;
    }
    return j;
}

// Sync markers a synced blend cannot use or that no longer fit the clip's foot plants.
void check_anim3d_markers(const std::string& label, const std::string& file, const Anim3DClip& clip,
                          const SkeletonAsset* skeleton, std::vector<Finding>& out) {
    const std::vector<AnimMarker> markers =
        clip.markers.empty() ? anim3d_contact_markers(clip, skeleton) : clip.markers;
    if (markers.empty()) return;
    const std::string fix = "Look at the plants with anim3d.sync_markers {\"path\":\"" + file +
                            "\",\"detect\":true,\"dryRun\":true} and write them without `dryRun`.";
    auto report = [&](const std::string& part, const std::string& message) {
        out.push_back({"sync_markers", "warning", label, "", part, message, fix});
    };
    const float eps = 1.0f / 30.0f;
    for (std::size_t i = 1; i < markers.size(); ++i)
        if (markers[i].name != markers[i - 1].name &&
            std::fabs(markers[i].time - markers[i - 1].time) <= 1e-4f * clip.duration) {
            report(markers[i].name, std::format("'{}' and '{}' are both at {} s, so a synced blend cannot measure its "
                                                "phase there and plays this clip by normalized time.",
                                                markers[i - 1].name, markers[i].name, round3(markers[i].time)));
            break;
        }
    // Feet only: one hand alone is a normal thing to mark.
    const auto has = [&](const char* name) {
        return std::any_of(markers.begin(), markers.end(), [&](const AnimMarker& m) { return m.name == name; });
    };
    if (clip.loop && has("footL") != has("footR")) {
        const char *there = has("footL") ? "footL" : "footR", *missing = has("footL") ? "footR" : "footL";
        report(missing, std::format("The clip loops and has {} markers but no {}: a walk or run needs both to stay in "
                                    "step with the other clips of a blend.",
                                    there, missing));
    }
    if (clip.markers.empty()) return;  // derived from the contacts: they fit by construction
    // A written mark of a limb that has plants falls inside one of them.
    for (const AnimMarker& m : clip.markers) {
        bool planted = false, inside = false;
        for (const Anim3DContact& k : clip.contacts) {
            Anim3DClip one;
            one.duration = clip.duration;
            one.loop = false;
            one.contacts = {Anim3DContact{k.bone, clip.duration * 0.25f, clip.duration * 0.5f}};
            const std::vector<AnimMarker> named = anim3d_contact_markers(one, skeleton, {"foot", "hand"});
            if (named.empty() || named.front().name != m.name) continue;
            planted = true;
            auto holds = [&](float t) {
                return k.from <= k.to ? t >= k.from - eps && t <= k.to + eps : t >= k.from - eps || t <= k.to + eps;
            };
            inside = inside || holds(m.time) ||
                     (clip.loop && (holds(m.time - clip.duration) || holds(m.time + clip.duration)));
        }
        if (planted && !inside) {
            report(m.name, std::format("The marker '{}' at {} s is not while that limb is planted (see `contacts`).",
                                       m.name, round3(m.time)));
            break;
        }
    }
}

std::optional<Rect> camera_view_rect(Engine::Impl& I) {
    Entity best = kNullEntity;
    int bestDepth = 0;
    I.world.each<Camera>([&](Entity e, Camera& c) {
        if (!c.primary || !c.renderTarget.empty() || !I.world.active_in_hierarchy(e)) return;
        if (best == kNullEntity || c.depth < bestDepth) {
            best = e;
            bestDepth = c.depth;
        }
    });
    if (best == kNullEntity) return std::nullopt;
    const Camera& c = *I.world.get<Camera>(best);
    if (c.projection != Projection::Orthographic) return std::nullopt;
    const Vec2 design = I.design_size();
    if (!(design.x > 0 && design.y > 0)) return std::nullopt;
    const float halfH = c.orthoSize > 0 ? c.orthoSize : design.y * 0.5f;
    const float halfW = halfH * design.x / design.y;
    const Vec3 p = I.world.world_position(best);
    return Rect{p.x - halfW, p.y - halfH, halfW * 2, halfH * 2};
}

bool rects_overlap(const Rect& a, const Rect& b) {
    return a.x < b.x + b.w && b.x < a.x + a.w && a.y < b.y + b.h && b.y < a.y + a.h;
}

// The checks that need the entity: parts, the camera and the IK.
void check_clip_on_entity(Engine::Impl& I, Entity root, const std::string& label, const std::string& animatorClip,
                          const ClipAsset& clip, int samples, std::vector<Finding>& out,
                          std::vector<std::string>& notes) {
    World& w = I.world;
    std::set<std::size_t> badTracks;
    for (const ClipIssue& issue : check_clip_paths(w, root, clip)) {
        std::size_t index = 0;
        if (issue.pointer.rfind("/tracks/", 0) == 0) index = std::size_t(std::atoi(issue.pointer.c_str() + 8));
        index = std::min(index, clip.tracks.size() - 1);
        badTracks.insert(index);
        const ClipTrack& tr = clip.tracks[index];
        out.push_back({"unknown_part", "error", label, track_label(tr), tr.path, issue.message, issue.hint});
    }
    for (std::size_t i = 0; i < clip.tracks.size(); ++i) {
        if (badTracks.count(i)) continue;
        const ClipTrack& tr = clip.tracks[i];
        auto part = resolve_clip_path(w, root, tr.path);
        if (part.ok() && tr.type && !std::as_const(w).get(*part, *tr.type))
            out.push_back({"unknown_part", "error", label, track_label(tr), tr.path,
                           std::format("The part '{}' has no {} component, so the track {} drives nothing.",
                                       tr.path.empty() ? w.id_of(root) : tr.path, tr.component, track_label(tr)),
                           "Add the component to the part (scene.set_component), or change the track's component."});
    }
    if (!badTracks.empty()) {
        notes.push_back("Clip '" + label +
                        "' has tracks that name no part, and the Animator refuses to pose it like that: the view and "
                        "IK checks were skipped until they are fixed.");
        return;
    }
    if (animatorClip.empty()) {
        notes.push_back("Clip '" + label +
                        "' is not one of the Animator's clips, so it was not posed: the view and IK checks were "
                        "skipped. Add it to Animator.clips.");
        return;
    }
    std::vector<Entity> sub;
    collect_subtree(w, root, sub);
    // The parts to watch: what the tracks drive and everything below it.
    std::set<u64> watched;
    for (std::size_t i = 0; i < clip.tracks.size(); ++i) {
        if (badTracks.count(i)) continue;
        auto part = resolve_clip_path(w, root, clip.tracks[i].path);
        if (!part.ok()) continue;
        std::vector<Entity> below;
        collect_subtree(w, *part, below);
        for (Entity b : below) watched.insert(b.bits());
    }
    std::vector<Entity> iks;
    for (Entity e : sub)
        if (w.has<IK2D>(e)) iks.push_back(e);
    const std::optional<Rect> view = camera_view_rect(I);
    if (!view) notes.push_back("No orthographic primary Camera: the 'leaves the view' check was skipped.");
    struct Seen {
        bool in = false, out = false;
        double firstOut = -1, firstIn = -1;
    };
    std::map<u64, Seen> seen;
    struct Reach {
        double worst = 0, from = -1, to = -1;
    };
    std::map<u64, Reach> reach;
    const VisualMeasure measure = I.measure();
    PoseGuard guard(w, root, {&clip});
    const int n = std::max(2, samples);
    for (int s = 0; s <= n; ++s) {
        const float t = float(clip.duration * s / n);
        pose_entity(w, root, animatorClip, t);
        if (view)
            for (u64 bits : watched) {
                const Entity e = Entity::from_bits(bits);
                auto r = entity_world_rect(w, e, measure);
                if (!r || r->w <= 0 || r->h <= 0) continue;
                Seen& sn = seen[bits];
                if (rects_overlap(*r, *view)) {
                    if (!sn.in) sn.firstIn = t;
                    sn.in = true;
                } else {
                    if (!sn.out) sn.firstOut = t;
                    sn.out = true;
                }
            }
        for (Entity e : iks) {
            auto d = solve_ik2d(w, e);
            if (!d.ok()) continue;
            Reach& rc = reach[e.bits()];
            if (*d > 0.5) {
                if (rc.from < 0) rc.from = t;
                rc.to = t;
                rc.worst = std::max<double>(rc.worst, *d);
            }
        }
    }
    for (const auto& [bits, sn] : seen)
        if (sn.in && sn.out) {
            const Entity e = Entity::from_bits(bits);
            const std::string name = part_path(w, root, e);
            out.push_back({"leaves_view", "warning", label, "", name,
                           std::format("The part '{}' is in the camera view at t={} but completely outside it at t={}.",
                                       name.empty() ? w.id_of(root) : name, round3(sn.firstIn), round3(sn.firstOut)),
                           "Check the position/scale keys that move it (anim.pose then game.screenshot shows it), or "
                           "move the camera. If it is meant to leave, ignore this."});
        }
    for (const auto& [bits, rc] : reach)
        if (rc.from >= 0) {
            const Entity e = Entity::from_bits(bits);
            const IK2D* ik = w.get<IK2D>(e);
            const std::string name = part_path(w, root, e);
            const std::string target = ik && w.alive(ik->target) ? w.info(ik->target).name : "target";
            out.push_back(
                {"ik_out_of_reach", "warning", label, "", name,
                 std::format("The IK2D on '{}' cannot reach '{}' between t={} and t={}: it stops up to {} units short.",
                             name, target, round3(rc.from), round3(rc.to), round3(rc.worst)),
                 "Move the target closer in the clip (animate its position), lengthen the bones (Bone2D.length) or "
                 "raise IK2D.chainLength."});
        }
}

void grow_rect(std::optional<Rect>& acc, const Rect& r) {
    if (!acc) {
        acc = r;
        return;
    }
    const float x0 = std::min(acc->x, r.x), y0 = std::min(acc->y, r.y);
    const float x1 = std::max(acc->x + acc->w, r.x + r.w), y1 = std::max(acc->y + acc->h, r.y + r.h);
    acc = Rect{x0, y0, x1 - x0, y1 - y0};
}

}  // namespace anim_internal

using namespace anim_internal;

void register_anim_view_commands(Engine& engine, Engine::Impl& I) {
    I.commands.add(
        {"anim.list",
         "List the 2D clips of an entity's Animator (or of a clip file): tracks, events, layers and the current state. "
         "CLI, editor, MCP only (not in the exported player).",
         "With `entity`: its Animator's state (`clip`, `time`, `playing`, `state`, `speed`, `loop`), its `layers`, its "
         "`graph` file when it names one, and every clip of "
         "Animator.clips as {name, file, duration, loop, tracks: [{index, path, component, field, keys, first, last, "
         "stepped}], "
         "events: [{t, name}], problems}; `problems` lists tracks that name no part of this entity, and a clip file "
         "that does not "
         "load has `error` and `issues` instead. A 3D bone clip is {name, file, format, duration, loop, tracks: "
         "[{bone, channel, keys}], events, contacts, markers: [{name, time}], markersFrom}: the sync markers it plays "
         "with, its own (`clip`), the ones its foot contacts stand for (`contacts`) or `none`. With `path`: the same "
         "description of one clip file (no entity). With neither: "
         "every Animator that plays clip files in the scene. `full: true` adds `source`, the whole file, for editors. "
         "The track "
         "`index` is what the anim.* editing commands accept as `track`. Example: anim.list {\"entity\":\"hero\"}",
         parse_schema(R"({"type":"object","properties":{
               "entity":{"type":"string","description":"Entity with the Animator (id or name)."},
               "path":{"type":"string","description":"A clip file to describe on its own."},
               "full":{"type":"boolean","default":false,"description":"Include `source`, the whole clip document."}}})"),
         true, "anim"},
        [&I](const Json& a) {
            const bool full = a.value("full", false);
            if (a.contains("path")) {
                auto norm = fs::normalize_checked(a["path"].is_string() ? a["path"].get<std::string>() : std::string());
                if (!norm.ok()) throw CommandError("invalid_argument", norm.error().message, norm.error().hint);
                if (!fs::exists(*norm))
                    throw CommandError("not_found", "Clip file '" + *norm + "' does not exist.",
                                       "anim.create_clip {path, duration} makes one.");
                return describe_clip(I, *norm, full);
            }
            auto describe = [&](Entity e) {
                Animator& an = *I.world.get<Animator>(e);
                Json j = Json::object({{"entity", I.world.id_of(e)},
                                       {"name", I.world.info(e).name},
                                       {"clip", an.clip},
                                       {"time", an.time},
                                       {"playing", an.playing},
                                       {"state", an.state},
                                       {"speed", an.speed},
                                       {"loop", an.loop}});
                Json clips = Json::array();
                if (an.clips.is_object())
                    for (auto it = an.clips.begin(); it != an.clips.end(); ++it) {
                        if (!it.value().is_string()) continue;
                        Json c = describe_clip(I, it.value().get<std::string>(), full);
                        c["name"] = it.key();
                        if (!c.contains("error") && !c.contains("format")) {  // not a 3D clip
                            auto asset = load_anim_clip(it.value().get<std::string>());
                            c["problems"] =
                                asset.ok() ? issues_to_json(check_clip_paths(I.world, e, **asset)) : Json::array();
                        }
                        clips.push_back(std::move(c));
                    }
                j["clips"] = clips;
                j["layers"] = an.layers;
                if (!an.graph.empty()) j["graph"] = an.graph;
                return j;
            };
            if (a.contains("entity")) {
                const Entity e = need_entity(I.world, a, "entity");
                need_animator(I, e, "anim.list");
                return describe(e);
            }
            Json all = Json::array();
            I.world.each<Animator>([&](Entity e, Animator& an) {
                if (an.clips.is_object() && !an.clips.empty()) all.push_back(describe(e));
            });
            return Json::object({{"animators", all}});
        });

    I.commands.add(
        {"anim.pose",
         "Pose an entity as one of its clips is at a time, and leave it there. CLI, editor, MCP only (not in the "
         "exported player).",
         "`clip` is a name of Animator.clips (or the file one of them names), `t` seconds into it (clamped to the "
         "clip). The "
         "entity's parts, bones, skins and IK take that pose and the Animator pauses there until play() or a new "
         "`clip`; save the "
         "scene only if you want the pose kept. Result: {entity, clip, t, duration, values: [{track, value}]} with the "
         "sampled value of "
         "every track. Use it with game.screenshot to look at one pose, or anim.filmstrip to look at many. Example: "
         "anim.pose {\"entity\":\"hero\",\"clip\":\"walk\",\"t\":0.2}",
         parse_schema(R"({"type":"object","required":["entity","clip"],"properties":{
               "entity":{"type":"string","description":"Entity with the Animator (id or name)."},
               "clip":{"type":"string","description":"Clip name from Animator.clips, or its file."},
               "t":{"type":"number","minimum":0,"default":0,"description":"Seconds into the clip."}}})"),
         false, "anim"},
        [&I](const Json& a) {
            const Entity e = need_entity(I.world, a, "entity");
            Animator& an = need_animator(I, e, "anim.pose");
            const std::string name = clip_name_of(e, an, a.contains("clip") ? a["clip"] : Json(), I.world);
            const double t = a.value("t", 0.0);
            if (!(t >= 0))
                throw CommandError("invalid_argument", "t must be 0 or more seconds.",
                                   "Seconds from the start of the clip.");
            auto asset = load_clip_or_throw(an.clips[name].get<std::string>(), "clip '" + name + "'");
            const float tc = float(std::min<double>(t, asset->duration));
            pose_entity(I.world, e, name, tc);
            Json values = Json::array();
            for (const ClipTrack& tr : asset->tracks) {
                std::array<float, 4> v{};
                const Json* raw = nullptr;
                sample_clip_track(tr, tc, v, &raw);
                Json value;
                if (raw)
                    value = *raw;
                else if (tr.channels == 1)
                    value = round3(v[0]);
                else {
                    value = Json::array();
                    for (int c = 0; c < tr.channels; ++c) value.push_back(round3(v[std::size_t(c)]));
                }
                values.push_back(Json::object({{"track", track_label(tr)}, {"value", value}}));
            }
            return Json::object({{"entity", I.world.id_of(e)},
                                 {"clip", name},
                                 {"t", tc},
                                 {"duration", asset->duration},
                                 {"values", values}});
        });

    I.commands.add(
        {"anim.filmstrip",
         "One picture with a grid of a clip's poses, to see the whole motion at once. CLI, editor, MCP only (not in "
         "the exported player).",
         "Poses the entity as `clip` at `frames` evenly spaced times (a looping clip: 0, d/n, ... never the duplicate "
         "end pose; "
         "otherwise 0 .. duration) and captures each, into one labelled grid PNG (label \"f3 +250\" = pose 3, 250 ms "
         "into the clip). "
         "The game is not stepped: only the pose changes, and the entity is put back as it was afterwards. By default "
         "the view is the "
         "box around the entity's visuals over all poses (plus a margin), magnified so the sheet is about 1600 px "
         "wide; `region` "
         "[x, y, width, height] (design pixels) and `zoom` override it. `onionSkin: true` draws each pose over faint "
         "copies of the "
         "previous and next ones, so a stride or a swing shows its arc and a jump between two poses shows as a double "
         "image. At "
         "most 64 poses, a sheet at most 8192 px a side. Needs graphics. Without `path` the picture is temporary (the "
         "MCP server "
         "shows it then deletes the file); with `path` it is kept. Result: {width, height, frames: [{index, t}], "
         "columns, rows, "
         "tileWidth, tileHeight, zoom, region, $image}. Example: anim.filmstrip "
         "{\"entity\":\"hero\",\"clip\":\"walk\",\"frames\":8,\"onionSkin\":true}",
         parse_schema(R"({"type":"object","required":["entity","clip"],"properties":{
               "entity":{"type":"string","description":"Entity with the Animator (id or name)."},
               "clip":{"type":"string","description":"Clip name from Animator.clips, or its file."},
               "frames":{"type":"integer","minimum":1,"maximum":64,"default":8,"description":"Number of poses."},
               "columns":{"type":"integer","minimum":1,"maximum":64,"description":"Tiles per row (default: nearly square)."},
               "onionSkin":{"type":"boolean","default":false,"description":"Draw faint copies of the neighbouring poses under each pose."},
               "region":{"type":"array","items":{"type":"number"},"minItems":4,"maxItems":4,"description":"[x, y, width, height] in design pixels; default: around the character."},
               "zoom":{"type":"number","minimum":0.25,"maximum":32,"description":"Magnification of the region (default: a sheet about 1600 px wide)."},
               "path":{"type":"string","x-fa-path":"write","description":"Keep the PNG here, inside the project (needs the writeProject capability; absolute paths need writeAnywhere, and the managed folders are refused)."}}})"),
         false, "anim"},
        [&engine, &I](const Json& a) {
            // The caller's `path` is judged first, before the game steps and the strip is drawn: a path it may not write fails
            // without having changed anything.
            const bool temporary =
                !(a.contains("path") && a["path"].is_string() && !a["path"].get<std::string>().empty());
            const std::string requested =
                temporary ? std::string() : resolve_caller_write_path(a["path"].get<std::string>(), "anim.filmstrip");
            const Entity e = need_entity(I.world, a, "entity");
            Animator& an = need_animator(I, e, "anim.filmstrip");
            const std::string name = clip_name_of(e, an, a.contains("clip") ? a["clip"] : Json(), I.world);
            if (!I.renderer || !I.renderer->initialized())
                throw CommandError(
                    "unavailable", "No renderer: the engine runs with graphics=false.",
                    "anim.filmstrip needs graphics (headless needs Mesa/EGL). anim.pose + anim.check work without.");
            auto asset = load_clip_or_throw(an.clips[name].get<std::string>(), "clip '" + name + "'");
            const int count = a.value("frames", 8);
            if (count < 1 || count > kMaxFilmstripTiles)
                throw CommandError("invalid_argument",
                                   std::format("frames {} is out of range (1 to {}).", count, kMaxFilmstripTiles),
                                   "A sheet holds at most 64 poses: use 8 to 16 for a cycle.");
            const bool onion = a.value("onionSkin", false);
            std::vector<float> times;
            for (int i = 0; i < count; ++i) {
                const double d = asset->duration;
                times.push_back(float(asset->loop ? d * i / count : (count > 1 ? d * i / (count - 1) : 0.0)));
            }
            PoseGuard guard(I.world, e, {asset.get()});
            const Vec2 view{float(I.renderer->target_width()), float(I.renderer->target_height())};
            Rect region{};
            if (a.contains("region")) {
                std::string err;
                if (!json_to(a["region"], region, &err))
                    throw CommandError("invalid_argument", "region: " + err,
                                       "Use [x, y, width, height] in design pixels.");
                if (!(region.w > 0 && region.h > 0))
                    throw CommandError("invalid_argument", "region has no area.", "Width and height must be above 0.");
            } else {
                std::vector<Entity> sub;
                collect_subtree(I.world, e, sub);
                std::optional<Rect> box;
                const VisualMeasure measure = I.measure();
                for (float t : times) {
                    pose_entity(I.world, e, name, t);
                    for (Entity p : sub)
                        if (auto r = entity_world_rect(I.world, p, measure))
                            for (const Vec2 c : {Vec2{r->x, r->y}, Vec2{r->x + r->w, r->y + r->h},
                                                 Vec2{r->x, r->y + r->h}, Vec2{r->x + r->w, r->y}}) {
                                const Vec2 s = I.renderer->world_to_screen(Vec3{c.x, c.y, 0});
                                grow_rect(box, Rect{s.x, s.y, 0, 0});
                            }
                }
                if (box) {
                    const float m = 8;
                    const float x0 = std::max(0.0f, box->x - m), y0 = std::max(0.0f, box->y - m);
                    const float x1 = std::min(view.x, box->x + box->w + m), y1 = std::min(view.y, box->y + box->h + m);
                    if (x1 - x0 >= 1 && y1 - y0 >= 1) region = Rect{x0, y0, x1 - x0, y1 - y0};
                }
            }
            const int wanted = a.value("columns", 0);
            const auto at1 = Engine::plan_region(view, region, 1.0);
            if (!at1.error.empty())
                throw CommandError("invalid_argument", at1.error, "See the `region` argument of game.screenshot.");
            double zoom = 1.0;
            if (a.contains("zoom"))
                zoom = a.value("zoom", 1.0);
            else
                zoom = std::clamp(
                    kAutoSheetWidth / std::max(1, sheet_layout(count, wanted, at1.width, at1.height).width), 0.25, 4.0);
            const auto plan = Engine::plan_region(view, region, zoom);
            if (!plan.error.empty())
                throw CommandError("invalid_argument", plan.error, "See the `region` and `zoom` arguments.");
            const SheetLayout predicted = sheet_layout(count, wanted, plan.width, plan.height);
            if (predicted.width > kMaxSheetSide || predicted.height > kMaxSheetSide)
                throw CommandError("invalid_argument",
                                   std::format("The sheet would be {}x{} px, over the 8192 px limit per side.",
                                               predicted.width, predicted.height),
                                   "Use a smaller zoom or region, more columns, or fewer frames.");
            std::vector<Image> shots;
            std::vector<std::string> labels;
            Json frames = Json::array();
            std::string err;
            for (int i = 0; i < count; ++i) {
                pose_entity(I.world, e, name, times[std::size_t(i)]);
                Image tile;
                if (!engine.capture_region(tile, region, zoom, &err))
                    throw CommandError("unavailable", err, "Screenshots need graphics (headless needs Mesa/EGL).");
                shots.push_back(std::move(tile));
                const int ms = int(std::lround(times[std::size_t(i)] * 1000.0));
                labels.push_back("f" + std::to_string(i) + " +" + std::to_string(ms));
                frames.push_back(Json::object({{"index", i}, {"t", round3(times[std::size_t(i)])}}));
            }
            if (onion && count > 1) {
                std::vector<Image> blended = shots;
                for (int i = 0; i < count; ++i) {
                    Image& out = blended[std::size_t(i)];
                    for (int off : {-1, 1}) {
                        int j = i + off;
                        if (asset->loop) j = (j + count) % count;
                        if (j < 0 || j >= count) continue;
                        const Image& other = shots[std::size_t(j)];
                        if (other.width != out.width || other.height != out.height) continue;
                        for (std::size_t p = 0; p + 3 < out.rgba.size(); p += 4)
                            for (std::size_t c = 0; c < 3; ++c)
                                out.rgba[p + c] =
                                    std::uint8_t(std::lround(out.rgba[p + c] * 0.75 + other.rgba[p + c] * 0.25));
                    }
                }
                shots = std::move(blended);
            }
            SheetLayout l;
            Image img = contact_sheet(shots, labels, wanted, -1, &l);
            const std::string path =
                temporary ? ".factoria/screenshots/frame_" + std::to_string(I.frame) + "_anim.png" : requested;
            auto saved = save_png(img, path);
            if (!saved.ok())
                throw CommandError("unavailable", saved.error().message,
                                   saved.error().hint.empty() ? "Check the path is inside a writable folder."
                                                              : saved.error().hint);
            const std::string abs = abs_path(path);
            Json j = Json::object();
            if (!temporary) j["path"] = abs;
            j["width"] = img.width;
            j["height"] = img.height;
            j["frames"] = frames;
            j["columns"] = l.columns;
            j["rows"] = l.rows;
            j["tileWidth"] = l.tileWidth;
            j["tileHeight"] = l.tileHeight;
            j["zoom"] = zoom;
            j["region"] = Json::array({plan.x0, plan.y0, plan.x1 - plan.x0, plan.y1 - plan.y0});
            Json image = Json::object({{"path", abs}, {"mimeType", "image/png"}});
            if (temporary) {
                j["temporary"] = true;
                j["note"] = "Temporary picture: whoever shows it deletes the file. Pass `path` to keep it.";
                image["temporary"] = true;
            }
            j["$image"] = image;
            return j;
        });

    I.commands.add(
        {"anim.check", "Find what is wrong with a clip, and with how it fits its character.",
         "Checks clips and returns {checked, findings, ok, samples, notes}. Each finding is {kind, severity, clip, "
         "track?, part?, "
         "message, hint}: it names the track or part and says how to fix it. Kinds: `no_change` (a track whose keys "
         "all hold one "
         "value), `loop_jump` (a looping clip whose last pose differs from its first), `unknown_part` (a track that "
         "names no part of the entity, or a part without the "
         "component), "
         "`leaves_view` (a part that is in the camera view in some poses and completely outside it in others), "
         "`ik_out_of_reach` (an IK2D whose target cannot be reached in some poses), `foot_skate` (3D clips: a planted "
         "foot "
         "slides; a warning from 5% of the leg's length, an error from 25%; the hint is an anim3d.clean call), "
         "`sync_markers` (3D clips: two markers at one moment, a looping clip with one foot marked and not the other, "
         "a mark "
         "outside its limb's plants) and "
         "`invalid_clip` (the file does not load). `syncMarkers` lists what each 3D clip plays with: {from: clip, "
         "contacts or none, markers}. A 3D bone clip is checked for no_change, loop_jump, bones the rig lacks "
         "(unknown_part), foot_skate and sync_markers; the rig is `rig`, else the clip's own, else the entity's "
         "Animator `model` or "
         "mesh "
         "(without "
         "one a note says so); it is never posed." FA_COMMAND_DETAILS
         " A 2D clip with `path` alone gets only the first two; with `entity` "
         "it is "
         "also posed `samples` times (the entity is put back) and all of the Animator's clips are checked unless "
         "`clip` "
         "names one. With `graph` (a .animgraph.json), or `entity` alone and a state machine or graph file, the graph "
         "is checked too: graph_error and graph_warning (what `validate` says), unreachable_state, param_never_set (a "
         "text search of the project's files), foreign_clip (a clip of another skeleton), blend_hole, blend_speed (a "
         "point far from its clip's ground speed), mask_empty and sync_no_markers; `fix` {command, args} is a call "
         "that mends it. Example: anim.check {\"entity\":\"hero\"} or anim.check "
         "{\"path\":\"anim/hero_walk.anim.json\"}",
         parse_schema(R"({"type":"object","properties":{
               "entity":{"type":"string","description":"Entity with the Animator whose clips to check (id or name)."},
               "graph":{"type":"string","x-fa-path":"read","description":"A .animgraph.json to check."},
               "path":{"type":"string","description":"One clip file to check (with `entity`: checked against that entity)."},
               "clip":{"type":"string","description":"With `entity`: check only this clip of Animator.clips."},
               "rig":{"type":"string","description":"For a 3D clip: the baked rig (.rig.glb) it is for; default the clip's own `rig`, then the entity's Animator model or mesh."},
               "samples":{"type":"integer","minimum":2,"maximum":240,"default":24,"description":"Poses to check along the clip."}}})"),
         false, "anim"},
        [&I](const Json& a) {
            if (!a.contains("entity") && !a.contains("path") && !a.contains("graph"))
                throw CommandError("invalid_argument",
                                   "Pass `entity` (its Animator's clips), `path` (a clip file) or `graph`.",
                                   "Example: anim.check {\"entity\":\"hero\"}.");
            const std::string rigArg = a.contains("rig") && a["rig"].is_string() ? a["rig"].get<std::string>() : "";
            const int samples = a.value("samples", 24);
            if (samples < 2 || samples > 240)
                throw CommandError("invalid_argument", "samples must be between 2 and 240.",
                                   "24 is enough for a walk cycle.");
            std::vector<Finding> findings;
            std::vector<std::string> notes;
            Json checked = Json::array();
            Json markers = Json::object();  // of the 3D clips: what each plays with
            Entity root = kNullEntity;
            Animator* an = nullptr;
            if (a.contains("entity")) {
                root = need_entity(I.world, a, "entity");
                an = &need_animator(I, root, "anim.check");
            }
            struct Item {
                std::string label, file, animatorClip;
            };
            std::vector<Item> items;
            if (a.contains("path")) {
                auto norm = fs::normalize_checked(a["path"].is_string() ? a["path"].get<std::string>() : std::string());
                if (!norm.ok()) throw CommandError("invalid_argument", norm.error().message, norm.error().hint);
                if (!fs::exists(*norm))
                    throw CommandError("not_found", "Clip file '" + *norm + "' does not exist.",
                                       "anim.create_clip {path, duration} makes one.");
                Item it{*norm, *norm, ""};
                if (an && an->clips.is_object())
                    for (auto c = an->clips.begin(); c != an->clips.end(); ++c)
                        if (c.value().is_string() && c.value().get<std::string>() == *norm) it.animatorClip = c.key();
                items.push_back(it);
            } else if (an) {
                if (a.contains("clip")) {
                    const std::string n = clip_name_of(root, *an, a["clip"], I.world);
                    items.push_back({n, an->clips[n].get<std::string>(), n});
                } else if (an->clips.is_object()) {
                    for (auto c = an->clips.begin(); c != an->clips.end(); ++c)
                        if (c.value().is_string()) items.push_back({c.key(), c.value().get<std::string>(), c.key()});
                }
                if (items.empty()) notes.push_back("The Animator has no 2D clips in `clips`: nothing to check.");
            }
            for (const Item& item : items) {
                checked.push_back(item.label);
                std::vector<ClipIssue> issues;
                if (is_anim3d_file(item.file)) {
                    auto clip3 = load_anim3d(item.file, &issues);
                    if (!clip3.ok()) {
                        std::string detail = clip3.error().message;
                        for (const ClipIssue& i : issues) detail += "\n  " + i.pointer + ": " + i.message;
                        findings.push_back({"invalid_clip", "error", item.label, "", "", detail,
                                            clip3.error().hint.empty()
                                                ? "Fix the file; anim3d.info {path} shows what loads."
                                                : clip3.error().hint});
                        continue;
                    }
                    std::string rigPath;
                    std::shared_ptr<const SkeletonAsset> skeleton =
                        rig_for_anim3d_check(I, root, item.label, "anim.check", rigArg, **clip3, an, rigPath, notes);
                    const Rig3D rig3 = skeleton ? make_rig3d(*skeleton) : Rig3D{};
                    check_anim3d_clip(item.label, item.file, **clip3, skeleton ? &rig3 : nullptr, rigPath, findings,
                                      notes);
                    check_anim3d_markers(item.label, item.file, **clip3, skeleton.get(), findings);
                    std::string from;
                    Json list = clip3d_markers(**clip3, skeleton.get(), from);
                    markers[item.label] = Json::object({{"from", from}, {"markers", std::move(list)}});
                    continue;
                }
                auto clip = load_anim_clip(item.file, &issues);
                if (!clip.ok()) {
                    std::string detail = clip.error().message;
                    for (const ClipIssue& i : issues) detail += "\n  " + i.pointer + ": " + i.message;
                    findings.push_back({"invalid_clip", "error", item.label, "", "", detail,
                                        clip.error().hint.empty() ? "Fix the file; anim.list {path} shows what loads."
                                                                  : clip.error().hint});
                    continue;
                }
                check_clip_alone(item.label, **clip, findings);
                if (root != kNullEntity)
                    check_clip_on_entity(I, root, item.label, item.animatorClip, **clip, samples, findings, notes);
            }
            Json list = Json::array();
            for (const Finding& f : findings) list.push_back(f.to_json());
            // The state machine: asked for by `graph`, or all there is to say of an entity (not of one of its clips).
            Json graphArgs = Json::object();
            if (a.contains("graph"))
                graphArgs["graph"] = a["graph"];
            else if (an && !a.contains("path") && !a.contains("clip") &&
                     (!an->graph.empty() || (an->states.is_object() && !an->states.empty()) ||
                      (an->layers.is_array() && !an->layers.empty())))
                graphArgs["entity"] = a["entity"];
            if (!graphArgs.empty()) {
                checked.push_back(graphArgs.contains("graph") ? graphArgs["graph"] : Json("state machine"));
                for (const Json& f : check_animation_graph(I, graphArgs)) list.push_back(f);
            }
            Json result = Json::object({{"checked", checked},
                                        {"findings", list},
                                        {"ok", list.empty()},
                                        {"samples", root != kNullEntity ? samples : 0},
                                        {"notes", notes}});
            if (!markers.empty()) result["syncMarkers"] = std::move(markers);
            return result;
        });

    register_anim_exposure_commands(engine, I);

    // Capabilities (capability.h): what each command does outside the engine's memory.
    declare_command_capabilities(I.commands, {
                                                 {"anim.list", capability_sets::reads()},
                                                 {"anim.pose", capability_sets::changes_state()},
                                                 {"anim.check", capability_sets::changes_state()},
                                                 {"anim.filmstrip", capability_sets::changes_state()},
                                             });
}

}  // namespace fa
