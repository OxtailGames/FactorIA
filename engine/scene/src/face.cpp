#include "fa/scene/face.h"

#include <algorithm>
#include <cmath>

#include "fa/core/det_math.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/scene/animation.h"
#include "fa/scene/ik3d.h"
#include "fa/scene/puppet2d.h"
#include "fa/scene/viseme.h"
#include "fa/scene/world.h"

namespace fa {

namespace {

static_assert(FaceRuntime::kChannels == kFaceChannelCount, "FaceRuntime holds one entry per face channel");

using Slot = FaceRuntime::Slot;
constexpr int kCh = kFaceChannelCount;
constexpr float kLookTau = 0.05f;        // seconds the morph and puppet look takes to follow (exponential)
constexpr float kHeadShare = 0.25f;      // the share of the look that turns Puppet2D.headTurn
constexpr float kWideShare = 0.25f;      // the share of mouthWide that widens Puppet2D.mouthSmile
constexpr float kInnerBrowShare = 0.5f;  // the share of browInnerUp that raises Puppet2D.browRaise
constexpr float kEyeTurnSpeed = 720.0f;  // degrees per second an eye bone may turn
constexpr float kDefaultYaw = 40.0f, kDefaultPitch = 25.0f, kDefaultBlink = 0.15f;

float finite_or(float v, float fallback) { return std::isfinite(v) ? v : fallback; }
float clamp01(float v, float fallback) { return std::isfinite(v) ? std::clamp(v, 0.0f, 1.0f) : fallback; }
constexpr int idx(FaceChannel c) { return int(c); }

// The Puppet2D fields Face writes, in the order of FaceRuntime::puppetSlots.
constexpr int kPuppetFields = 8;
float& puppet_field(Puppet2D& p, int i) {
    switch (i) {
        case 0: return p.eyeOpen;
        case 1: return p.browRaise;
        case 2: return p.mouthOpen;
        case 3: return p.mouthSmile;
        case 4: return p.mouthRound;
        case 5: return p.lookX;
        case 6: return p.lookY;
        default: return p.headTurn;
    }
}

// Gives the field back what it had before Face, unless somebody wrote it since.
void give_back(Slot& s, float& field) {
    if (!s.active) return;
    if (field == s.written) field = s.pre;
    s.active = false;
}
// Writes `value` over a field, remembering what it had.
void put(Slot& s, float& field, float value) {
    s.pre = finite_or(field, 0.0f);
    s.active = true;
    field = value;
    s.written = value;
}

std::vector<std::string> names_of(const Json& names) {
    std::vector<std::string> out;
    if (!names.is_array()) return out;
    for (const Json& n : names) out.push_back(n.is_string() ? n.get<std::string>() : std::string());
    return out;
}

void build_morph_map(FaceRuntime& rt, const MorphWeights& m) {
    const std::vector<std::string> names = names_of(m.names);
    const FaceMorphMap map = resolve_face_morphs(names);
    std::vector<char> taken(names.size(), 0);
    auto take = [&](const std::vector<int>& targets) {
        for (int i : targets)
            if (i >= 0 && std::size_t(i) < taken.size()) taken[std::size_t(i)] = 1;
    };
    for (const std::vector<int>& targets : map.viseme) take(targets);
    for (const std::vector<int>& targets : map.channel) take(targets);
    for (const std::vector<int>& targets : map.channelNegative) take(targets);
    rt.moodTargets.clear();
    for (std::size_t i = 0; i < names.size(); ++i) {
        if (taken[i] || names[i].empty()) continue;
        const std::string name = to_lower(names[i]);
        const bool mood = name != "neutral" && (name == "relaxed" || mood_lookup(nullptr, name).ok());
        rt.moodTargets.push_back({int(i), name, 0.0f, mood});
    }
    for (int c = 0; c < kCh; ++c) {
        rt.pos[std::size_t(c)] = map.channel[std::size_t(c)];
        rt.neg[std::size_t(c)] = map.channelNegative[std::size_t(c)];
    }
    rt.morphSlots.assign(m.names.is_array() ? m.names.size() : 0, {});
    rt.namesHash = morph_names_hash(m);
    rt.mapped = true;
}

bool morph_has_targets(const FaceRuntime& rt, bool withLook) {
    for (int c = 0; c < kCh; ++c) {
        if (!withLook && (c == idx(FaceChannel::lookX) || c == idx(FaceChannel::lookY))) continue;
        if (!rt.pos[std::size_t(c)].empty() || !rt.neg[std::size_t(c)].empty()) return true;
    }
    return false;
}

// Finds the eye bones of the entity's skeleton (cached per skeleton).
// The eyes are the nodes of role `eye` with side `l` and `r` (a rig.bake model), else the nodes named `eye_l` and `eye_r`.
void find_eyes(FaceRuntime& rt, const Animator* an) {
    const std::shared_ptr<const SkeletonAsset> sk = an ? an->rt.skeleton : nullptr;
    if (sk == rt.eyeSkeleton) return;  // the skeleton is held, so a reloaded one is never taken for this one
    rt.eyeSkeleton = sk;
    rt.eyeNode = {-1, -1};
    rt.eyeApplied = {Quat{}, Quat{}};
    rt.eyeTurn = {Quat{}, Quat{}};
    rt.eyeSerial = 0;
    if (!sk) return;
    std::array<std::int32_t, 2> byName{-1, -1};
    for (std::size_t i = 0; i < sk->nodes.size(); ++i) {
        const SkelNode& n = sk->nodes[i];
        if (n.role == "eye" && n.roleIndex <= 1) {
            if (n.side == "l" && rt.eyeNode[0] < 0)
                rt.eyeNode[0] = std::int32_t(i);
            else if (n.side == "r" && rt.eyeNode[1] < 0)
                rt.eyeNode[1] = std::int32_t(i);
        }
        if (n.name == "eye_l" && byName[0] < 0)
            byName[0] = std::int32_t(i);
        else if (n.name == "eye_r" && byName[1] < 0)
            byName[1] = std::int32_t(i);
    }
    for (std::size_t i = 0; i < 2; ++i)
        if (rt.eyeNode[i] < 0) rt.eyeNode[i] = byName[i];
}

struct Limits {
    float yaw, pitch;
};
Limits limits_of(const Face& f) {
    return {std::clamp(finite_or(f.lookYawLimit, kDefaultYaw), 0.0f, 180.0f),
            std::clamp(finite_or(f.lookPitchLimit, kDefaultPitch), 0.0f, 90.0f)};
}

// Where the face looks: the target in world space, or false (straight ahead). A destroyed `lookAt` is no target.
bool look_target(const World& world, const Face& f, Vec3& out) {
    if (f.lookAt != kNullEntity) {
        if (!world.alive(f.lookAt) || world.pending_destroy(f.lookAt)) return false;
        out = world.world_position(f.lookAt);
    } else if (f.lookAtPoint) {
        out = f.lookPoint;
    } else {
        return false;
    }
    return std::isfinite(out.x) && std::isfinite(out.y) && std::isfinite(out.z);
}

float blink_duration(const Face& f) { return std::clamp(finite_or(f.blinkDuration, kDefaultBlink), 0.02f, 2.0f); }

// The next blink time draws and the curve of the running one.
void step_blink(World& world, const Face& f, FaceRuntime& rt) {
    if (!f.blink) {
        rt.blinking = false;
        rt.nextBlink = -1.0;
        rt.blinkCurve = 0.0f;
        return;
    }
    const Vec2 range = face_blink_range(f);
    if (rt.nextBlink < 0.0) rt.nextBlink = rt.time + double(world.rng().range(range.x, range.y));
    if (!rt.blinking && rt.time >= rt.nextBlink) {
        rt.blinking = true;
        rt.blinkStart = rt.time;
        rt.nextBlink = rt.time + double(world.rng().range(range.x, range.y));  // spaced from the start of this blink
    }
    rt.blinkCurve = 0.0f;
    if (!rt.blinking) return;
    const float p = float((rt.time - rt.blinkStart) / double(blink_duration(f)));
    if (p >= 1.0f) {
        rt.blinking = false;
        return;
    }
    const float tri = 1.0f - std::abs(2.0f * p - 1.0f);  // 0 -> 1 -> 0
    rt.blinkCurve = tri * tri * (3.0f - 2.0f * tri);     // smoothstep
}

// The mood blends to what the named mood asks.
void step_mood(const World& world, Entity e, Face& f, FaceRuntime& rt, float dt, const FaceHooks& hooks) {
    std::shared_ptr<const MoodsDoc> doc;
    if (!f.moods.empty()) {
        std::string error;
        const bool said = rt.moodPath == f.moods;  // this path's problem was logged: no text is needed again
        if (hooks.moods)
            doc = hooks.moods(f.moods, said ? nullptr : &error);
        else
            error = "the engine has no way to read moods documents here";
        if (!doc && !said) {
            rt.moodPath = f.moods;
            FA_WARN(
                "scene",
                "entity '{}': Face cannot read the moods '{}' ({}); the built-in moods still work. Fix `Face.moods`.",
                world.id_of(e), f.moods, error);
        }
        if (doc) rt.moodPath.clear();
    }
    const std::string wanted = rt.moodTargets.empty() ? std::string() : to_lower(f.mood);
    // A morph target of the mood's name shows it (a model brings its own "happy"), unless the project's moods document
    // says what that mood is.
    const bool inDocument = doc && std::any_of(doc->moods.begin(), doc->moods.end(),
                                               [&](const Mood& m) { return to_lower(m.name) == wanted; });
    const bool byTarget =
        !wanted.empty() && wanted != "neutral" && !inDocument &&
        std::any_of(rt.moodTargets.begin(), rt.moodTargets.end(), [&](const auto& t) { return t.name == wanted; });
    if (!rt.started || f.mood != rt.moodSeen || doc != rt.docSeen || byTarget != rt.moodByTarget) {
        rt.moodSeen = f.mood;
        rt.docSeen = doc;
        rt.moodByTarget = byTarget;
        const Result<const Mood*> found = mood_lookup(doc.get(), f.mood);
        if (byTarget) {
            rt.moodRaw = {};  // the target shows the mood, not the channels
        } else if (found) {
            rt.moodRaw = (*found)->channels;
        } else {
            FA_WARN("scene", "entity '{}': Face.mood: {} {}", world.id_of(e), found.error().message,
                    found.error().hint);
        }
    }
    const float w = clamp01(f.moodWeight, 1.0f);
    std::array<float, FaceRuntime::kChannels> to{};
    for (int c = 0; c < kCh; ++c) to[std::size_t(c)] = rt.moodRaw[std::size_t(c)] * w;
    const float blend = std::clamp(finite_or(f.moodBlend, 0.25f), 0.0f, 10.0f);
    for (FaceRuntime::MoodTarget& t : rt.moodTargets) {
        const float goal = byTarget && t.name == wanted ? w : 0.0f;
        if (!rt.started || blend <= 0.0f) {
            t.level = goal;
        } else {
            const float most = dt / blend;
            t.level += std::clamp(goal - t.level, -most, most);
        }
    }
    if (!rt.started || blend <= 0.0f) {
        rt.mood = to;
        rt.moodTo = to;
        rt.moodLeft = 0.0f;
        return;
    }
    if (to != rt.moodTo) {
        rt.moodTo = to;
        rt.moodLeft = blend;
    }
    if (rt.moodLeft <= 0.0f || dt >= rt.moodLeft) {
        rt.mood = to;
        rt.moodLeft = 0.0f;
        return;
    }
    const float k = dt / rt.moodLeft;
    for (int c = 0; c < kCh; ++c) rt.mood[std::size_t(c)] += (to[std::size_t(c)] - rt.mood[std::size_t(c)]) * k;
    rt.moodLeft -= dt;
}

// The look as -1..1 on both axes, lookX on the character's side like Puppet2D.headTurn: -1 = the character's left, +1 its right.
// 3D (MorphWeights or a skinned model): the target in the frame of the entity, +Z ahead and +X to the character's left.
// 2D (Puppet2D): the same sign, the character facing the viewer: a target on the entity's +X (the viewer's right, the character's
// left) is a negative lookX.
void step_look(const World& world, Entity e, const Face& f, FaceRuntime& rt, float dt, bool threeD) {
    Vec3 target{};
    float tx = 0.0f, ty = 0.0f;
    const bool has = look_target(world, f, target);
    rt.hasTarget = has;
    rt.eyeTarget = target;
    if (has) {
        const Limits lim = limits_of(f);
        Entity origin = e;  // the look is measured from the head when the Face names one
        if (f.lookOrigin != kNullEntity && world.alive(f.lookOrigin) && !world.pending_destroy(f.lookOrigin))
            origin = f.lookOrigin;
        const Vec3 d = world.world_matrix(origin).inverse().transform_point(target);
        float yaw = 0.0f, pitch = 0.0f;
        bool ok = std::isfinite(d.x) && std::isfinite(d.y) && std::isfinite(d.z);
        if (ok && threeD) {
            const float flat = det::hypot(d.x, d.z);
            ok = flat * flat + d.y * d.y > 1e-10f;
            if (ok) {
                yaw = degrees(det::atan2(d.x, d.z));
                pitch = degrees(det::atan2(d.y, flat));
                if (d.z < 0.0f && std::abs(d.x) <= 1e-5f * std::max(1.0f, std::abs(d.z)))
                    yaw = 180.0f * rt.yawSign;  // straight behind: keep the side it was on, never flip
                else if (std::abs(yaw) > 1e-3f)
                    rt.yawSign = yaw < 0.0f ? -1.0f : 1.0f;
            }
        } else if (ok) {
            const float len = det::hypot(d.x, d.y);
            ok = len > 1e-5f;
            if (ok) {
                yaw = degrees(det::asin(std::clamp(d.x / len, -1.0f, 1.0f)));
                pitch = degrees(det::asin(std::clamp(d.y / len, -1.0f, 1.0f)));
            }
        }
        if (ok) {
            const float yc = std::clamp(yaw, -lim.yaw, lim.yaw), pc = std::clamp(pitch, -lim.pitch, lim.pitch);
            const float lw = clamp01(f.lookWeight, 1.0f);
            tx = (lim.yaw > 0.0f ? yc / lim.yaw : 0.0f) * -1.0f * lw;
            ty = (lim.pitch > 0.0f ? pc / lim.pitch : 0.0f) * lw;
        }
    }
    if (!rt.started) {
        rt.lookX = tx;
        rt.lookY = ty;
    } else {
        const float a = 1.0f - det::exp(-dt / kLookTau);
        rt.lookX += (tx - rt.lookX) * a;
        rt.lookY += (ty - rt.lookY) * a;
    }
}

void describe_nothing(World& world, Entity e, FaceRuntime& rt, bool hasMorph, bool hasPuppet, bool hasAnimator) {
    rt.warned = true;
    FA_WARN(
        "scene",
        "entity '{}': Face has nothing to drive: {}. Add a MorphWeights whose targets are named like the face channels "
        "(blinkLeft, browDownLeft, lookLeft, jawOpen, smile...), a Puppet2D, or a skeleton with eye_l and eye_r bones.",
        world.id_of(e),
        hasMorph      ? "its MorphWeights has no target the face channels know"
        : hasAnimator ? "its skeleton has no eye_l or eye_r bone and the entity has no MorphWeights or Puppet2D"
        : hasPuppet   ? "no Puppet2D"
                      : "the entity has no MorphWeights, Puppet2D or skeleton");
}

}  // namespace

namespace {
void give_back_all(World& world, Entity e, FaceRuntime& rt) {
    if (MorphWeights* m = world.get<MorphWeights>(e)) {
        for (std::size_t i = 0; i < rt.morphSlots.size(); ++i) {
            Slot& s = rt.morphSlots[i];
            if (!s.active) continue;
            if (i < m->weights.size() && std::as_const(m->weights)[i] == s.written) m->weights.set(i, s.pre);
            s.active = false;
        }
    } else {
        for (Slot& s : rt.morphSlots) s.active = false;
    }
    Puppet2D* p = world.get<Puppet2D>(e);
    float dummy = 0.0f;
    for (int i = 0; i < kPuppetFields; ++i) give_back(rt.puppetSlots[std::size_t(i)], p ? puppet_field(*p, i) : dummy);
}
}  // namespace

void face_begin_step(World& world) {
    world.each<Face>([&](Entity e, Face& f) { give_back_all(world, e, f.rt); });
}

void release_face(World& world, Entity e) {
    if (Face* f = world.get<Face>(e)) give_back_all(world, e, f->rt);
}

void update_face(World& world, float dt, const FaceHooks& hooks) {
    const float step = std::isfinite(dt) && dt > 0.0f ? dt : 0.0f;
    world.each<Face>([&](Entity e, Face& f) {
        if (!world.active_in_hierarchy(e) || world.pending_destroy(e)) return;
        FaceRuntime& rt = f.rt;
        rt.time += double(step);
        MorphWeights* morph = world.get<MorphWeights>(e);
        Puppet2D* puppet = world.get<Puppet2D>(e);
        Animator* animator = world.get<Animator>(e);
        const LipSync* lip = world.get<LipSync>(e);
        find_eyes(rt, animator);
        rt.eyesDriven = rt.eyeNode[0] >= 0 || rt.eyeNode[1] >= 0;
        if (!morph) {
            rt.mapped = false;
            rt.morphSlots.clear();
            rt.moodTargets.clear();
        } else if (!rt.mapped || rt.namesHash != morph_names_hash(*morph)) {
            build_morph_map(rt, *morph);
        }

        step_mood(world, e, f, rt, step, hooks);
        step_blink(world, f, rt);
        // 3D = a morphed mesh or a skinned model; an Animator of 2D clips (no `model`, no skeleton) is on the puppet's root
        // (an Animator with a glTF `model`, or with a MeshRenderer to take it from, is 3D before its skeleton has loaded: the look
        // does not jump when the skeleton arrives)
        const bool threeD =
            morph != nullptr || (animator != nullptr && (animator->rt.skeleton != nullptr || !animator->model.empty() ||
                                                         world.get<MeshRenderer>(e) != nullptr));
        step_look(world, e, f, rt, step, threeD);
        rt.started = true;

        // ---- The channels this step asks for, each in its own range.
        const float mouthScale = lip ? 1.0f - clamp01(lip->activity, 0.0f) : 1.0f;
        std::array<float, kCh> ch{};
        for (int c = 0; c < kCh; ++c) ch[std::size_t(c)] = finite_or(rt.mood[std::size_t(c)], 0.0f);
        {
            const float sm = ch[std::size_t(idx(FaceChannel::smile))], fr = ch[std::size_t(idx(FaceChannel::frown))];
            ch[std::size_t(idx(FaceChannel::smile))] = std::max(sm, 0.0f) + std::max(-fr, 0.0f);
            ch[std::size_t(idx(FaceChannel::frown))] = std::max(fr, 0.0f) + std::max(-sm, 0.0f);
        }
        for (int c = 0; c < kCh; ++c) {
            if (c == idx(FaceChannel::lookX) || c == idx(FaceChannel::lookY)) continue;
            float v = std::clamp(ch[std::size_t(c)], 0.0f, 1.0f);
            if (face_channel_is_mouth(FaceChannel(c))) v *= mouthScale;
            ch[std::size_t(c)] = v;
        }
        // the blink closes the lids on top of the mood (the two shut together: 1 - (1 - a)(1 - b))
        for (FaceChannel lid : {FaceChannel::blinkL, FaceChannel::blinkR}) {
            float& v = ch[std::size_t(idx(lid))];
            v = 1.0f - (1.0f - v) * (1.0f - rt.blinkCurve);
        }
        const float lookX =
            std::clamp(rt.lookX + finite_or(rt.mood[std::size_t(idx(FaceChannel::lookX))], 0.0f), -1.0f, 1.0f);
        const float lookY =
            std::clamp(rt.lookY + finite_or(rt.mood[std::size_t(idx(FaceChannel::lookY))], 0.0f), -1.0f, 1.0f);
        ch[std::size_t(idx(FaceChannel::lookX))] = lookX;
        ch[std::size_t(idx(FaceChannel::lookY))] = lookY;

        bool drives = rt.eyesDriven;
        // ---- Morph targets.
        if (morph) {
            const std::size_t n = rt.morphSlots.size();
            drives = drives || morph_has_targets(rt, !rt.eyesDriven) || rt.moodByTarget ||
                     std::any_of(rt.moodTargets.begin(), rt.moodTargets.end(),
                                 [](const auto& t) { return t.mood || t.level > 0.0f; });
            if (n > 0) {
                rt.morphValue.assign(n, 0.0f);
                rt.morphTouched.assign(n, 0);
                auto add = [&](const std::vector<int>& targets, float v) {
                    for (int i : targets) {
                        if (i < 0 || std::size_t(i) >= n) continue;
                        rt.morphValue[std::size_t(i)] = std::max(rt.morphValue[std::size_t(i)], v);
                        rt.morphTouched[std::size_t(i)] = 1;
                    }
                };
                for (int c = 0; c < kCh; ++c) {
                    const float v = ch[std::size_t(c)];
                    if (c == idx(FaceChannel::lookX) || c == idx(FaceChannel::lookY)) {
                        if (rt.eyesDriven) continue;  // the eye bones turn instead
                        add(rt.pos[std::size_t(c)], std::max(v, 0.0f));
                        add(rt.neg[std::size_t(c)], std::max(-v, 0.0f));
                    } else {
                        add(rt.pos[std::size_t(c)], v);
                    }
                }
                for (const FaceRuntime::MoodTarget& t : rt.moodTargets) {
                    if (t.level <= 0.0f || std::size_t(t.index) >= n) continue;
                    rt.morphValue[std::size_t(t.index)] = std::max(rt.morphValue[std::size_t(t.index)], t.level);
                    rt.morphTouched[std::size_t(t.index)] = 1;
                }
                if (morph->weights.size() < n) morph->weights.resize(n, 0.0f);
                for (std::size_t i = 0; i < n; ++i) {
                    if (!rt.morphTouched[i]) continue;
                    const float had = std::as_const(morph->weights)[i];
                    const float pre = finite_or(had, 0.0f);
                    // the face's value is added on top of what is there, never past 1: out = pre + v (1 - pre)
                    const float out = pre + rt.morphValue[i] * (1.0f - std::clamp(pre, 0.0f, 1.0f));
                    Slot& s = rt.morphSlots[i];
                    s.pre = had;
                    s.written = out;
                    s.active = true;
                    morph->weights.set(i, out);
                }
            }
        }

        // ---- Puppet2D.
        if (puppet) {
            drives = true;
            auto field = [&](int i) -> float& { return puppet_field(*puppet, i); };
            auto pre = [&](int i, float fallback) { return finite_or(field(i), fallback); };
            auto write = [&](int i, float value) { put(rt.puppetSlots[std::size_t(i)], field(i), value); };
            const float lids =
                0.5f * (ch[std::size_t(idx(FaceChannel::blinkL))] + ch[std::size_t(idx(FaceChannel::blinkR))]);
            write(0, std::clamp(pre(0, 1.0f) * (1.0f - lids), 0.0f, 1.0f));
            const float brows =
                0.5f * (ch[std::size_t(idx(FaceChannel::browUpL))] + ch[std::size_t(idx(FaceChannel::browUpR))]) +
                kInnerBrowShare * ch[std::size_t(idx(FaceChannel::browInnerUp))] -
                ch[std::size_t(idx(FaceChannel::browDown))];
            write(1, std::clamp(pre(1, 0.0f) + brows, -1.0f, 1.0f));
            write(2, std::clamp(pre(2, 0.0f) + ch[std::size_t(idx(FaceChannel::jawOpen))], 0.0f, 1.0f));
            const float smile = ch[std::size_t(idx(FaceChannel::smile))] - ch[std::size_t(idx(FaceChannel::frown))] +
                                kWideShare * ch[std::size_t(idx(FaceChannel::mouthWide))];
            write(3, std::clamp(pre(3, 0.0f) + smile, -1.0f, 1.0f));
            write(4, std::clamp(pre(4, 0.0f) + ch[std::size_t(idx(FaceChannel::mouthRound))], 0.0f, 1.0f));
            write(5, std::clamp(pre(5, 0.0f) + lookX, -1.0f, 1.0f));
            write(6, std::clamp(pre(6, 0.0f) + lookY, -1.0f, 1.0f));
            write(7, std::clamp(pre(7, 0.0f) + kHeadShare * lookX, -1.0f, 1.0f));
        }

        // ---- Nothing to drive: said once, once the Animator has its skeleton (before that the model is not known yet).
        if (drives) {
            rt.warned = false;
        } else if (!rt.warned && (!animator || animator->rt.skeleton)) {
            describe_nothing(world, e, rt, morph != nullptr, puppet != nullptr, animator != nullptr);
        }
    });
}

void update_face_eyes(World& world, float dt) {
    const float step = std::isfinite(dt) && dt > 0.0f ? dt : 0.0f;
    world.each<Face>([&](Entity e, Face& f) {
        if (!world.active_in_hierarchy(e) || world.pending_destroy(e)) return;
        FaceRuntime& rt = f.rt;
        Animator* an = world.get<Animator>(e);
        if (!an || !an->rt.skeleton || !rt.started) return;
        if (rt.eyeSkeleton != an->rt.skeleton || !rt.eyesDriven) return;
        const SkeletonAsset& sk = *an->rt.skeleton;
        const Pose& animated = an->rt.pose;
        const std::size_t count = sk.nodes.size();
        if (animated.rotation.size() != count) return;
        Pose& solved = an->rt.solvedPose;
        if (solved.rotation.size() != count || solved.translation.size() != count || solved.scale.size() != count)
            solved = animated;  // nobody kept the solved pose (no IK3D this step): the animated one is the start

        const Limits lim = limits_of(f);
        const bool has = rt.hasTarget;
        const Mat4 toModel = world.world_matrix(e).inverse();
        const Vec3 aim = has ? toModel.transform_point(rt.eyeTarget) : Vec3{0.0f, 0.0f, 1.0f};
        LookAtParams params;
        params.forward = {0.0f, 0.0f, 1.0f};
        params.yawLimit = lim.yaw;
        params.pitchLimit = lim.pitch;
        params.weight = has ? clamp01(f.lookWeight, 1.0f) : 0.0f;
        params.maxTurn = radians(kEyeTurnSpeed) * step;
        bool changed = an->rt.poseSerial != rt.eyeSerial;  // somebody rewrote the palettes since: they lost the eyes
        for (int i = 0; i < 2; ++i) {
            const std::int32_t node = rt.eyeNode[std::size_t(i)];
            if (node < 0 || std::size_t(node) >= count) continue;
            solved.rotation[std::size_t(node)] =
                animated.rotation[std::size_t(node)];  // the eye starts from its animated aim
            if (std::isfinite(aim.x) && std::isfinite(aim.y) && std::isfinite(aim.z))
                solve_look_at(sk, solved, node, aim, params, rt.eyeTurn[std::size_t(i)]);
            const Quat& r = solved.rotation[std::size_t(node)];
            const Quat& was = rt.eyeApplied[std::size_t(i)];
            if (r.x != was.x || r.y != was.y || r.z != was.z || r.w != was.w) changed = true;
            rt.eyeApplied[std::size_t(i)] = r;
        }
        if (!changed) return;
        animator_apply_pose(*an, solved);
        rt.eyeSerial = an->rt.poseSerial;
    });
}

}  // namespace fa
