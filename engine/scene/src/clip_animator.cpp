#include "clip_animator.h"
#include "fa/scene/anim_clip.h"
#include "fa/scene/anim_graph.h"
#include "fa/scene/feel.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <limits>
#include <utility>

#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"

namespace fa {

// ================================================================================================ the runtime box ===

ClipRuntimeBox::ClipRuntimeBox() = default;
ClipRuntimeBox::~ClipRuntimeBox() = default;
// A copy starts empty: what the runtime holds (entities of the tree it animates, the fields it drove) belongs to the
// original. The copy binds to its own tree on its first update.
ClipRuntimeBox::ClipRuntimeBox(const ClipRuntimeBox&) {}
ClipRuntimeBox& ClipRuntimeBox::operator=(const ClipRuntimeBox& other) {
    if (this != &other) p_.reset();
    return *this;
}
ClipRuntimeBox::ClipRuntimeBox(ClipRuntimeBox&&) noexcept = default;
ClipRuntimeBox& ClipRuntimeBox::operator=(ClipRuntimeBox&&) noexcept = default;
ClipRuntime& ClipRuntimeBox::ensure() {
    if (!p_) p_ = std::make_unique<ClipRuntime>();
    return *p_;
}

namespace {

constexpr int kPollUpdates =
    15;  // fixed steps between two checks of the clip files and of the entities the tracks name

// ----------------------------------------------------------------------------------------------------- small helpers --

std::string jstr(const Json& o, const char* key, const std::string& def = {}) {
    auto it = o.find(key);
    return it != o.end() && it->is_string() ? it->get<std::string>() : def;
}
float jnum(const Json& o, const char* key, float def) {
    auto it = o.find(key);
    return it != o.end() && it->is_number() ? it->get<float>() : def;
}
bool jbool(const Json& o, const char* key, bool def) {
    auto it = o.find(key);
    return it != o.end() && it->is_boolean() ? it->get<bool>() : def;
}

int field_floats(FieldKind k) {
    switch (k) {
        case FieldKind::Float: return 1;
        case FieldKind::Vec2: return 2;
        case FieldKind::Vec3: return 3;
        case FieldKind::Vec4:
        case FieldKind::Color: return 4;
        default: return 0;
    }
}

// The channels (bits) of its field a track drives.
unsigned track_mask(const ClipTrack& tr) {
    if (tr.stepped) return 1u;
    return tr.channel >= 0 ? 1u << tr.channel : (1u << tr.channels) - 1u;
}

float short_lerp(float a, float b, float f) {
    float d = std::fmod(b - a, 360.0f);
    if (d > 180.0f)
        d -= 360.0f;
    else if (d < -180.0f)
        d += 360.0f;
    return a + d * f;
}

void warn(World& w, Entity e, ClipRuntime& rt, const std::string& message) {
    if (!rt.warned.insert(message).second) return;
    FA_WARN("animation", "entity '{}' Animator: {}", w.id_of(e), message);
}

std::string entity_label(const World& w, Entity e) {
    const EntityInfo& inf = w.info(e);
    return inf.name.empty() ? inf.id : inf.name;
}

ClipBinding* find_binding(ClipRuntime& rt, const std::string& name) {
    if (name.empty()) return nullptr;
    auto it = rt.bindings.find(name);
    return it == rt.bindings.end() ? nullptr : &it->second;
}
const ClipBinding* find_binding(const ClipRuntime& rt, const std::string& name) {
    if (name.empty()) return nullptr;
    auto it = rt.bindings.find(name);
    return it == rt.bindings.end() ? nullptr : &it->second;
}

Error issue_error(const ClipBinding& b) {
    const ClipIssue& first = b.issues.front();
    std::string msg = std::format("{} {}: {}", b.file, first.pointer, first.message);
    if (b.issues.size() > 1)
        msg += std::format(" (and {} more problem{})", b.issues.size() - 1, b.issues.size() > 2 ? "s" : "");
    return make_error(msg, first.hint);
}

void warn_issues(World& w, Entity e, ClipRuntime& rt, const ClipBinding& b) {
    for (const ClipIssue& is : b.issues)
        warn(w, e, rt,
             std::format("{} {}: {}{}", b.file, is.pointer, is.message, is.hint.empty() ? "" : " " + is.hint));
}

// ----------------------------------------------------------------------------------------------------------- slots ---

void restore_channels(World& w, ClipSlot& s, unsigned channels) {
    if (s.dead || !w.alive(s.entity)) return;
    void* obj = w.get(s.entity, *s.type);
    if (!obj) return;
    if (s.stepped) {
        (void)field_from_json(*s.field, obj, s.restJson);
    } else {
        float* p = static_cast<float*>(s.field->ptr(obj));
        for (unsigned c = 0; c < 4; ++c)
            if (channels & (1u << c)) p[c] = s.rest[c];
    }
    s.hasWritten = false;
}

// The slot of the field `tr` drives on `ent`, created when it is the first clip to drive it. The channels `tr` adds to a
// slot take their rest value now, from the field as it is.
int slot_for(ClipRuntime& rt, World& w, Entity ent, const ClipTrack& tr) {
    int found = -1;
    for (std::size_t i = 0; i < rt.slots.size(); ++i) {
        const ClipSlot& s = rt.slots[i];
        if (!s.dead && s.entity == ent && s.type == tr.type && s.field == tr.info) {
            found = int(i);
            break;
        }
    }
    if (found < 0) {
        ClipSlot s;
        s.entity = ent;
        s.type = tr.type;
        s.field = tr.info;
        s.stepped = tr.stepped;
        rt.slots.push_back(std::move(s));
        found = int(rt.slots.size()) - 1;
    }
    ClipSlot& s = rt.slots[std::size_t(found)];
    s.angle = s.angle || tr.angle;
    const unsigned mask = track_mask(tr);
    const unsigned fresh = mask & ~s.channels;
    if (fresh) {
        const void* obj = w.get(ent, *tr.type);
        if (s.stepped) {
            s.restJson = field_to_json(*tr.info, obj);
        } else {
            const float* p = static_cast<const float*>(tr.info->ptr(obj));
            for (unsigned c = 0; c < 4; ++c)
                if (fresh & (1u << c)) s.rest[c] = p[c];
        }
        s.channels |= fresh;
    }
    return found;
}

// Hands back to rest every field channel no bound track drives any more (after a clip file lost a track, or a rebind).
void release_unused_slots(World& w, ClipRuntime& rt) {
    std::vector<unsigned> used(rt.slots.size(), 0u);
    for (const auto& [name, b] : rt.bindings)
        for (std::size_t ti = 0; ti < b.slot.size(); ++ti)
            if (b.slot[ti] >= 0 && std::size_t(b.slot[ti]) < used.size())
                used[std::size_t(b.slot[ti])] |= track_mask(b.asset->tracks[ti]);
    for (std::size_t i = 0; i < rt.slots.size(); ++i) {
        ClipSlot& s = rt.slots[i];
        if (s.dead) continue;
        const unsigned drop = s.channels & ~used[i];
        if (!drop) continue;
        restore_channels(w, s, drop);
        s.channels &= ~drop;
        if (!s.channels) s.dead = true;
    }
}

// ---------------------------------------------------------------------------------------------------------- binding ---

// Finds the entities the tracks name and the slots they drive. Tracks whose path or component is missing are listed in
// `issues` and skipped; they are tried again at the next poll.
void resolve_binding(World& w, Entity e, ClipRuntime& rt, ClipBinding& b) {
    const ClipAsset& c = *b.asset;
    b.issues.clear();
    b.targets.assign(c.paths.size(), kNullEntity);
    for (std::size_t i = 0; i < c.paths.size(); ++i) {
        auto r = resolve_clip_path(w, e, c.paths[i]);
        if (r) b.targets[i] = *r;
    }
    b.issues = check_clip_paths(w, e, c);
    b.slot.assign(c.tracks.size(), -1);
    for (std::size_t ti = 0; ti < c.tracks.size(); ++ti) {
        const ClipTrack& tr = c.tracks[ti];
        const Entity target = b.targets[std::size_t(tr.pathIndex)];
        if (target.is_null()) continue;
        if (!w.get(target, *tr.type)) {
            b.issues.push_back(
                {"/tracks/" + std::to_string(ti) + "/component",
                 std::format("the entity '{}' has no {} component", entity_label(w, target), tr.component),
                 std::format("Add a {} to it, or point the track at the entity that has one.", tr.component)});
            continue;
        }
        b.slot[ti] = slot_for(rt, w, target, tr);
    }
    std::stable_sort(b.issues.begin(), b.issues.end(), [](const ClipIssue& x, const ClipIssue& y) {
        return std::stoul(x.pointer.substr(8)) < std::stoul(y.pointer.substr(8));  // "/tracks/<n>/..."
    });
    release_unused_slots(w, rt);
}

// The binding of clip `name` (a key of Animator.clips), loaded and resolved on first use.
Result<ClipBinding*> bind_clip(World& w, Entity e, Animator& a, ClipRuntime& rt, const std::string& name) {
    if (!a.clips.is_object() || !a.clips.contains(name)) {
        std::vector<std::string> names;
        if (a.clips.is_object())
            for (auto it = a.clips.begin(); it != a.clips.end(); ++it) names.push_back(it.key());
        return make_error(std::format("the Animator has no 2D clip '{}'", name),
                          names.empty() ? "Declare it: \"clips\": {\"" + name + "\": \"anim/" + name + ".anim.json\"}."
                                        : did_you_mean(name, names) + " Clips: " + join(names, ", ") + ".");
    }
    const Json& entry = a.clips.at(name);
    if (!entry.is_string())
        return make_error(std::format("Animator.clips['{}'] must be a path, got {}", name, describe_json_value(entry)),
                          "Write {\"" + name + "\": \"anim/" + name + ".anim.json\"}.");
    const std::string file = entry.get<std::string>();
    auto asset = load_anim_clip(file);
    if (!asset) return asset.error();
    if (ClipBinding* have = find_binding(rt, name); have && have->file == file && have->asset.get() == asset->get())
        return have;
    ClipBinding b;
    b.name = name;
    b.file = file;
    b.asset = *asset;
    ClipBinding& ref = rt.bindings[name];
    ref = std::move(b);
    resolve_binding(w, e, rt, ref);
    return &ref;
}

// Loads every clip of the Animator once and warns about the ones that do not load or do not fit the entity's tree.
void validate_clips(World& w, Entity e, Animator& a, ClipRuntime& rt) {
    if (!a.clips.is_object()) return;
    for (auto it = a.clips.begin(); it != a.clips.end(); ++it) {
        if (!it->is_string()) {
            warn(w, e, rt, std::format("clips['{}'] must be a path, got {}", it.key(), describe_json_value(*it)));
            continue;
        }
        const std::string file = it->get<std::string>();
        auto r = load_anim_clip(file);
        if (!r) {
            warn(w, e, rt, std::format("clip '{}': {}", it.key(), r.error().to_string()));
            continue;
        }
        for (const ClipIssue& is : check_clip_paths(w, e, **r))
            warn(w, e, rt,
                 std::format("{} {}: {}{}", file, is.pointer, is.message, is.hint.empty() ? "" : " " + is.hint));
    }
}

bool binding_in_use(const ClipRuntime& rt, const std::string& name) {
    auto uses = [&](const ClipPlayer& p) { return p.name == name || p.from == name; };
    if (uses(rt.main)) return true;
    for (const ClipLayer& l : rt.layers)
        if (uses(l.player)) return true;
    return false;
}

// A clip file that changed, a clip that moved to another file, or entities that were renamed, added or removed: bind again.
void poll(World& w, Entity e, Animator& a, ClipRuntime& rt) {
    for (auto& [name, b] : rt.bindings) {
        auto entry = a.clips.is_object() ? a.clips.find(name) : a.clips.end();
        if (entry == a.clips.end() || !entry->is_string()) continue;
        const std::string file = entry->get<std::string>();
        bool rebind = false;
        auto r = load_anim_clip(file);
        if (!r) {
            warn(w, e, rt,
                 std::format("clip '{}': {}", name, r.error().to_string()));  // the last good clip keeps playing
        } else if (file != b.file || r->get() != b.asset.get()) {
            b.file = file;
            b.asset = *r;
            rebind = true;
        }
        for (std::size_t i = 0; i < b.asset->paths.size() && !rebind; ++i) {
            auto t = resolve_clip_path(w, e, b.asset->paths[i]);
            rebind = (t ? *t : kNullEntity) != b.targets[i];
        }
        for (std::size_t ti = 0; ti < b.asset->tracks.size() && !rebind;
             ++ti) {  // a component that appeared or went away
            const ClipTrack& tr = b.asset->tracks[ti];
            const Entity t = b.targets[std::size_t(tr.pathIndex)];
            rebind = (b.slot[ti] >= 0) != (!t.is_null() && w.get(t, *tr.type) != nullptr);
        }
        if (!rebind) continue;
        resolve_binding(w, e, rt, b);
        for (ClipSlot& s : rt.slots) s.hasWritten = false;
        warn_issues(w, e, rt, b);
    }
}

// --------------------------------------------------------------------------------------------------- evaluating ----

struct Val {
    std::array<float, 4> v{};
    unsigned mask = 0;  // channels with a value (a stepping field: bit 0 and `raw`)
    const Json* raw = nullptr;
};

bool under_mask(const std::string& path, const std::vector<std::string>& mask) {
    if (mask.empty()) return true;
    for (const std::string& m : mask) {
        if (m.empty()) return true;
        if (path.size() >= m.size() && path.compare(0, m.size(), m) == 0 &&
            (path.size() == m.size() || path[m.size()] == '/'))
            return true;
    }
    return false;
}

// What the tracks of `b` give at `time`, per slot. `additive`: the change from the clip's first pose (interpolating
// fields only). `layer`: only the tracks under its mask.
void eval_clip(const ClipRuntime& rt, const ClipBinding& b, float time, bool additive, const ClipLayer* layer,
               std::vector<Val>& out) {
    out.assign(rt.slots.size(), Val{});
    const ClipAsset& c = *b.asset;
    const float t = std::clamp(time, 0.0f, c.duration);
    for (std::size_t ti = 0; ti < c.tracks.size(); ++ti) {
        const int si = b.slot[ti];
        if (si < 0 || std::size_t(si) >= out.size() || rt.slots[std::size_t(si)].dead) continue;
        const ClipTrack& tr = c.tracks[ti];
        if (layer && !under_mask(tr.path, layer->mask)) continue;
        Val& o = out[std::size_t(si)];
        if (tr.stepped) {
            if (additive) continue;
            const Json* raw = nullptr;
            std::array<float, 4> unused{};
            sample_clip_track(tr, t, unused, &raw);
            o.raw = raw;
            o.mask |= 1u;
            continue;
        }
        std::array<float, 4> v{};
        sample_clip_track(tr, t, v, nullptr);
        if (additive) {
            std::array<float, 4> v0{};
            sample_clip_track(tr, 0.0f, v0, nullptr);
            for (std::size_t k = 0; k < 4; ++k) v[k] -= v0[k];
        }
        if (tr.channel >= 0) {
            o.v[std::size_t(tr.channel)] = v[0];
        } else {
            for (std::size_t k = 0; k < std::size_t(tr.channels); ++k) o.v[k] = v[k];
        }
        o.mask |= track_mask(tr);
    }
}

// The pose a player gives: its clip, cross-faded from the clip it replaces. A channel one of the two clips does not drive
// is taken from `base`. Angles take the short way, fields that only step switch at half the fade.
void blend_player(const ClipRuntime& rt, const ClipPlayer& p, bool additive, const ClipLayer* layer,
                  const std::vector<Val>& base, std::vector<Val>& res) {
    const ClipBinding* to = find_binding(rt, p.name);
    std::vector<Val> B;
    if (to)
        eval_clip(rt, *to, p.time, additive, layer, B);
    else
        B.assign(rt.slots.size(), Val{});
    const ClipBinding* from = p.from.empty() || p.fadeDuration <= 0.0f ? nullptr : find_binding(rt, p.from);
    if (!from) {
        res = std::move(B);
        return;
    }
    std::vector<Val> A;
    if (p.held.empty()) {
        eval_clip(rt, *from, p.fromTime, additive, layer, A);
    } else {
        A.assign(rt.slots.size(), Val{});
        for (std::size_t s = 0; s < rt.slots.size() && s < p.held.size(); ++s)
            A[s] = {p.held[s].v, p.held[s].mask, p.held[s].raw.is_null() ? nullptr : &p.held[s].raw};
    }
    float f = std::clamp(p.fadeElapsed / p.fadeDuration, 0.0f, 1.0f);
    if (p.fadeCurve != 0) f = std::clamp(clip_ease(p.fadeCurve, f), 0.0f, 1.0f);
    res.assign(rt.slots.size(), Val{});
    for (std::size_t s = 0; s < rt.slots.size(); ++s) {
        const ClipSlot& slot = rt.slots[s];
        if (slot.dead) continue;
        Val& r = res[s];
        if (slot.stepped) {
            if (!A[s].raw && !B[s].raw) continue;
            const Json* a = A[s].raw ? A[s].raw : base[s].raw;
            const Json* b = B[s].raw ? B[s].raw : base[s].raw;
            r.raw = f < 0.5f ? a : b;
            if (r.raw) r.mask = 1u;
            continue;
        }
        for (unsigned ch = 0; ch < 4; ++ch) {
            const unsigned bit = 1u << ch;
            const bool aHas = A[s].mask & bit, bHas = B[s].mask & bit;
            if (!aHas && !bHas) continue;
            const float av = aHas ? A[s].v[ch] : base[s].v[ch];
            const float bv = bHas ? B[s].v[ch] : base[s].v[ch];
            r.v[ch] = slot.angle && !additive ? short_lerp(av, bv, f) : av + (bv - av) * f;
            r.mask |= bit;
        }
    }
}

// The pose of the Animator: rest, then the main clip, then every layer in order.
void compose_and_write(World& w, Animator& a, ClipRuntime& rt) {
    const std::size_t n = rt.slots.size();
    if (n == 0) return;
    std::vector<Val> cur(n);
    for (std::size_t s = 0; s < n; ++s) {
        const ClipSlot& slot = rt.slots[s];
        cur[s].v = slot.rest;
        cur[s].mask = slot.channels;
        cur[s].raw = slot.stepped ? &slot.restJson : nullptr;
    }
    std::vector<Val> res;
    auto apply_main = [&] {
        rt.main.time = a.time;
        if (rt.main.name.empty()) return;
        blend_player(rt, rt.main, false, nullptr, cur, res);
        for (std::size_t s = 0; s < n; ++s) {
            if (rt.slots[s].stepped) {
                if (res[s].raw) cur[s].raw = res[s].raw;
                continue;
            }
            for (unsigned ch = 0; ch < 4; ++ch)
                if (res[s].mask & (1u << ch)) cur[s].v[ch] = res[s].v[ch];
        }
    };
    apply_main();
    for (const ClipLayer& L : rt.layers) {
        if (L.weight <= 0.0f || L.player.name.empty()) continue;
        std::vector<Val> zero;
        if (L.additive) zero.assign(n, Val{});
        blend_player(rt, L.player, L.additive, &L, L.additive ? zero : cur, res);
        for (std::size_t s = 0; s < n; ++s) {
            if (rt.slots[s].dead) continue;
            if (rt.slots[s].stepped) {
                if (!L.additive && res[s].raw && L.weight >= 0.5f) cur[s].raw = res[s].raw;
                continue;
            }
            for (unsigned ch = 0; ch < 4; ++ch) {
                if (!(res[s].mask & (1u << ch))) continue;
                float& c = cur[s].v[ch];
                if (L.additive)
                    c += res[s].v[ch] * L.weight;
                else
                    c = rt.slots[s].angle ? short_lerp(c, res[s].v[ch], L.weight) : c + (res[s].v[ch] - c) * L.weight;
            }
        }
    }
    for (std::size_t s = 0; s < n; ++s) {
        ClipSlot& slot = rt.slots[s];
        if (slot.dead) continue;
        if (!w.alive(slot.entity)) {
            slot.dead = true;
            continue;
        }
        void* obj = w.get(slot.entity, *slot.type);
        if (!obj) continue;
        if (slot.stepped) {
            const Json* raw = cur[s].raw;
            if (!raw) continue;
            if (!slot.hasWritten || slot.written != *raw) {
                (void)field_from_json(*slot.field, obj, *raw);
                slot.written = *raw;
                slot.hasWritten = true;
            }
        } else {
            float* p = static_cast<float*>(slot.field->ptr(obj));
            for (unsigned ch = 0; ch < 4; ++ch)
                if (slot.channels & (1u << ch)) p[ch] = cur[s].v[ch];
        }
    }
}

// ---------------------------------------------------------------------------------------------------------- players ---

bool main_loop(const Animator& a, const ClipRuntime& rt) {
    const ClipBinding* b = find_binding(rt, rt.main.name);
    const bool assetLoop = b ? b->asset->loop : true;
    return rt.loopForced ? a.loop : a.loop && assetLoop;
}

bool layer_loop(const ClipLayer& L, const ClipRuntime& rt) {
    const ClipBinding* b = find_binding(rt, L.player.name);
    const bool assetLoop = b ? b->asset->loop : true;
    return L.stateLoopSet ? L.stateLoop : L.cfgLoopSet ? L.cfgLoop : assetLoop;
}

// How the next clip comes in over what plays.
struct Fade {
    Fade(float seconds = 0.0f) : time(seconds) {}  // NOLINT: a plain number of seconds is a fade
    float time = 0.0f;
    int curve = 0;        // an index of clip_ease_names()
    bool frozen = false;  // from the pose as it is now, stopped
};

// Keeps the mix a player shows now, in the middle of a fade, for a frozen fade to start from.
void hold_pose(const ClipRuntime& rt, ClipPlayer& p, bool additive, const ClipLayer* layer) {
    std::vector<Val> base(rt.slots.size()), mix;
    for (std::size_t s = 0; s < rt.slots.size(); ++s) {
        if (additive) continue;
        const ClipSlot& slot = rt.slots[s];
        base[s] = {slot.rest, slot.channels, slot.stepped ? &slot.restJson : nullptr};
    }
    blend_player(rt, p, additive, layer, base, mix);
    std::vector<ClipHeld> held(mix.size());
    for (std::size_t s = 0; s < mix.size(); ++s) {
        held[s].v = mix[s].v;
        held[s].mask = mix[s].mask;
        if (mix[s].raw) held[s].raw = *mix[s].raw;
    }
    p.held = std::move(held);
}

// Points a player at clip `name`, fading from what it plays now; `reverse`: that plays backwards.
void switch_player(const ClipRuntime& rt, ClipPlayer& p, const std::string& name, const Fade& fade, bool curLoop,
                   bool reverse, bool additive, const ClipLayer* layer) {
    if (fade.time > 0.0f && !p.name.empty() && p.name != name) {
        if (fade.frozen && !p.from.empty() && p.fadeDuration > 0.0f)
            hold_pose(rt, p, additive, layer);
        else
            p.held.clear();
        p.from = p.name;
        p.fromTime = p.time;
        p.fromLoop = curLoop;
        p.fromReverse = reverse;
        p.fadeElapsed = 0.0f;
        p.fadeDuration = fade.time;
        p.fadeCurve = fade.curve;
        p.frozen = fade.frozen;
    } else {
        p.from.clear();
        p.held.clear();
        p.fadeElapsed = p.fadeDuration = 0.0f;
        p.fadeCurve = 0;
        p.frozen = false;
    }
    p.name = name;
    p.time = p.lastTime = 0.0f;
    p.prevTime = -1.0f;
    p.finished = false;
}

// What a script or the machine starts plays forwards, with no transition that could be locked.
void reset_fade_rules(AnimMachineRuntime& m) {
    m.reverse = false;
    m.fadeTail = false;
    m.interrupt = AnimInterrupt::Destination;
    m.fadeFrom.clear();
}

// The next number above `t`: the end of a window that has to include `t`.
float just_after(float t) { return std::nextafter(t, std::numeric_limits<float>::infinity()); }

void fire_clip_events(World& w, Entity e, const Animator& a, const ClipAsset& asset, const std::string& clip,
                      const std::string* layer, float from, float to, bool backwards = false) {
    // Forwards the events in (from, to]; backwards those in [from, to), the later ones first.
    auto within = [&](float t) { return backwards ? t >= from && t < to : t > from && t <= to; };
    struct Hit {
        float t;
        const ClipEvent* own;
        const Json* inlined;
    };
    std::vector<Hit> hits;
    for (const ClipEvent& ev : asset.events)
        if (within(ev.t)) hits.push_back({ev.t, &ev, nullptr});
    if (a.events.is_array()) {
        for (std::size_t index = 0; index < a.events.size(); ++index) {
            const Json& ev = a.events[index];
            if (!inline_event_usable(w, e, false, index, ev)) continue;  // a wrong JSON type: said once, skipped
            if (jstr(ev, "clip") != clip) continue;
            const float t = jnum(ev, "time", 0.0f);
            if (within(t)) hits.push_back({t, nullptr, &ev});
        }
    }
    std::stable_sort(hits.begin(), hits.end(),
                     [&](const Hit& x, const Hit& y) { return backwards ? x.t > y.t : x.t < y.t; });
    for (const Hit& h : hits) {
        std::string name;
        Json data = Json::object();
        std::vector<Json> feel;
        if (h.own) {
            name = h.own->name;
            if (h.own->data.is_object()) data = h.own->data;
            feel = h.own->feel;
        } else {
            name = jstr(*h.inlined, "name");
            feel = feel_event_actions(*h.inlined);
        }
        if (!name.empty()) {
            data["clip"] = clip;
            data["time"] = h.t;
            if (layer) data["layer"] = *layer;
            animdetail::emit_game_event(w, name, e, std::move(data));
        }
        if (!feel.empty())
            feel_run_clip_actions(w, e, feel,
                                  std::format("Animator '{}' clip '{}' at {:.2f} s", w.id_of(e), clip, h.t));
    }
}

// Moves a player `step` seconds of clip time (`dt` real seconds for the fade), in reverse for `m.reverse`, and counts the
// cycles of its state. True when a clip that does not loop reached its end during this call.
bool advance_player(World& w, Entity e, const Animator& a, ClipRuntime& rt, ClipPlayer& p, AnimMachineRuntime& m,
                    float dt, float step, bool loop, const std::string* layer) {
    bool ended = false;
    if (const ClipBinding* b = find_binding(rt, p.name)) {
        const ClipAsset& c = *b->asset;
        const float dur = c.duration;
        float t = std::max(0.0f, p.time + step);
        if (dur <= 0.0f) {
            if (!p.finished && step > 0.0f) fire_clip_events(w, e, a, c, p.name, layer, p.prevTime, 0.0f);
            t = 0.0f;
            p.prevTime = 0.0f;
        } else if (loop && m.reverse) {
            m.cycles += double(step) / double(dur);
            float to = p.prevTime < 0.0f ? just_after(p.time) : p.prevTime;  // where it starts counts once
            t = p.time - step;
            int guard = 0;
            while (t < 0.0f && step > 0.0f && ++guard < 1000) {
                fire_clip_events(w, e, a, c, p.name, layer, 0.0f, to, true);
                to = just_after(dur);
                t += dur;
            }
            t = std::clamp(t, 0.0f, dur);
            if (step > 0.0f) {
                fire_clip_events(w, e, a, c, p.name, layer, t, to, true);
                p.prevTime = t;
            }
        } else if (loop) {
            m.cycles += double(step) / double(dur);
            int guard = 0;
            while (t >= dur && step > 0.0f && ++guard < 1000) {
                fire_clip_events(w, e, a, c, p.name, layer, p.prevTime, dur);
                p.prevTime = -1.0f;
                t -= dur;
            }
            if (t >= dur) t = std::fmod(t, dur);
            if (step > 0.0f) fire_clip_events(w, e, a, c, p.name, layer, p.prevTime, t);
            p.prevTime = t;
        } else if (!p.finished) {
            m.cycles = std::min(1.0, double(t) / double(dur));
            if (t >= dur) {
                fire_clip_events(w, e, a, c, p.name, layer, p.prevTime, dur);
                t = dur;
                p.prevTime = dur;
                p.finished = true;
                ended = true;
            } else {
                if (step > 0.0f) fire_clip_events(w, e, a, c, p.name, layer, p.prevTime, t);
                p.prevTime = t;
            }
        } else {
            t = p.time;
        }
        p.time = p.lastTime = t;
    }
    if (!p.from.empty()) {
        const ClipBinding* fb = find_binding(rt, p.from);
        const float fd = fb ? fb->asset->duration : 0.0f;
        if (!p.frozen) {
            p.fromTime += p.fromReverse ? -step : step;
            if (fd > 0.0f) p.fromTime = p.fromLoop ? std::fmod(p.fromTime, fd) : std::min(p.fromTime, fd);
            if (p.fromTime < 0.0f) p.fromTime += fd > 0.0f ? fd : -p.fromTime;
        }
        p.fadeElapsed += dt;
        if (p.fadeElapsed >= p.fadeDuration) {
            p.from.clear();
            p.held.clear();
            p.fadeElapsed = p.fadeDuration = 0.0f;
            p.fadeCurve = 0;
            p.frozen = false;
            m.fadeTail = false;
        }
    }
    return ended;
}

void emit_finished(World& w, Entity e, const std::string& clip, const std::string* layer) {
    Json data = Json::object({{"clip", clip}});
    if (layer) data["layer"] = *layer;
    animdetail::emit_game_event(w, "anim.finished", e, std::move(data));
}

// ------------------------------------------------------------------------------------------------------ state machine --

// Starts `name` on the main player. `strict`: a track that finds no entity or component is an error (play from a script);
// otherwise it is a warning and the other tracks play.
Result<void> start_main(World& w, Entity e, Animator& a, ClipRuntime& rt, const std::string& name, const Fade& fade,
                        bool strict) {
    auto bound = bind_clip(w, e, a, rt, name);
    if (!bound) return bound.error();
    ClipBinding& b = **bound;
    if (!b.issues.empty()) {
        if (strict) {
            Error err = issue_error(b);
            if (!binding_in_use(rt, name)) {
                rt.bindings.erase(name);
                release_unused_slots(w, rt);
            }
            return err;
        }
        warn_issues(w, e, rt, b);
    }
    ClipPlayer& p = rt.main;
    p.time = a.time;
    if (p.name == name && a.playing && !p.finished) {
        a.clip = name;
        return {};
    }
    switch_player(rt, p, name, fade, main_loop(a, rt), a.rt.machine.reverse, false, nullptr);
    reset_fade_rules(a.rt.machine);
    rt.loopForced = false;
    a.clip = name;
    a.time = 0.0f;
    a.playing = true;
    return {};
}

// A state that mixes clips by parameters is for glTF skeletons: here it plays nothing, and says so once.
void warn_blend(World& w, Entity e, ClipRuntime& rt, const std::string& state) {
    warn(w, e, rt,
         std::format("state '{}' has a `blend`, which only a 3D (glTF) Animator plays: give the state a `clip` (blend "
                     "spaces of 2D clips are not supported)",
                     state));
}

// Animator.speed keeps the size of a state's speed; its direction is the runtime's.
void apply_speed(Animator& a, const ClipRuntime& rt, const AnimStateDef& def) {
    const bool content = def.clip && *def.clip == rt.main.name;
    a.speed =
        anim_directed_speed(def, anim_state_speed(def, a.values), main_loop(a, rt), content, a.rt.machine.reverse);
}

// Sets the Animator's loop and speed from the state `name` and plays its clip; `restart` false leaves a clip that is
// already the main player's where it is.
void apply_state(World& w, Entity e, Animator& a, ClipRuntime& rt, const std::string& name, const AnimStateDef& def,
                 const Fade& fade, bool restart) {
    a.loop = def.loop;
    a.speed = def.speed;
    if (def.blend) warn_blend(w, e, rt, name);
    if (def.clip && !def.clip->empty() && (restart || *def.clip != rt.main.name)) {
        auto r = start_main(w, e, a, rt, *def.clip, fade, false);
        if (!r) warn(w, e, rt, std::format("state '{}': {}", name, r.error().to_string()));
    }
    rt.loopForced = def.hasLoop;
    apply_speed(a, rt, def);
}

float clip_length(const ClipRuntime& rt, const std::string& name) {
    const ClipBinding* b = find_binding(rt, name);
    return b ? b->asset->duration : 0.0f;
}

// Starts a player `offset` cycles in.
void place_at_offset(const ClipRuntime& rt, ClipPlayer& p, double offset, bool loop) {
    const float dur = clip_length(rt, p.name);
    const double at = loop ? offset - std::floor(offset) : std::min(offset, 1.0);
    p.time = p.lastTime = float(at * double(dur));
    p.prevTime = p.time > 0.0f ? p.time : -1.0f;
}

// Goes to the state `how.to` names (a machine is entered on the way down). False when it names none. `how.kept` below 0:
// the machine starts, so nothing is left and no history is kept.
bool enter_state(World& w, Entity e, Animator& a, ClipRuntime& rt, const AnimPick& how) {
    const Json& states = *anim_machine(a).states;
    if (!anim_find_state(states, how.to)) {
        warn(w, e, rt, std::format("state '{}' is not in `states`", how.to));
        return false;
    }
    AnimMachineRuntime& mr = a.rt.machine;
    const std::string prev = a.state;
    if (how.kept >= 0) anim_record_history(states, prev, mr);
    const std::string name = anim_enter_path(w, e, a, mr, states, how.to);
    const Json* state = anim_find_state(states, name);
    if (!state) {
        warn(w, e, rt, std::format("state '{}' is not in `states`", name));
        return false;
    }
    if (how.kept >= 0) anim_emit_exits(w, e, states, prev, name, how.kept, nullptr);
    a.state = mr.active = name;
    const AnimStateDef def = anim_state_def(*state, false);
    Fade fade(how.fade);
    fade.curve = how.curve;
    fade.frozen = how.frozen;
    apply_state(w, e, a, rt, name, def, fade, true);
    if (how.offset > 0.0f && def.clip && *def.clip == rt.main.name) {
        place_at_offset(rt, rt.main, double(how.offset), main_loop(a, rt));
        a.time = rt.main.time;
    }
    mr.cycles = double(how.offset);
    mr.fadeTail = false;
    mr.interrupt = how.interrupt;
    mr.fadeFrom = how.from;
    if (how.kept >= 0) anim_log_transition(w, a, std::string(), prev, name, how);
    anim_emit_enters(w, e, states, prev, name, how.kept, nullptr);
    return true;
}

// Goes to `state` without a transition.
bool jump_to_state(World& w, Entity e, Animator& a, ClipRuntime& rt, const std::string& state, float fade,
                   int kept = kAnimMaxDepth) {
    AnimPick how;
    how.to = state;
    how.from = a.state;
    how.fade = fade;
    how.kept = kept;
    return enter_state(w, e, a, rt, how);
}

// Whether `path` is the state that plays, or a machine around it, and its clip has not ended: like the clip that already
// plays, `play` leaves it alone.
bool still_plays(const Animator& a, const ClipRuntime& rt, std::string_view path) {
    const Json& states = *anim_machine(a).states;
    const Json* state = anim_path_inside(states, a.state, path) ? anim_find_state(states, a.state) : nullptr;
    if (!state) return false;
    const AnimStateDef def = anim_state_def(*state, false);
    if (!def.clip || def.clip->empty()) return true;
    return a.playing && !rt.main.finished && *def.clip == rt.main.name;
}

// Whether a state takes no time: it has no clip, or one without length.
bool state_without_length(const ClipRuntime& rt, const Json& states, const std::string& path) {
    const Json* state = anim_find_state(states, path);
    if (!state) return false;
    const AnimStateDef def = anim_state_def(*state, false);
    return !def.clip || !(clip_length(rt, *def.clip) > 0.0f);
}

bool is_fading(const ClipPlayer& p) { return !p.from.empty() && p.fadeDuration > 0.0f; }

void run_main_machine(World& w, Entity e, Animator& a, ClipRuntime& rt) {
    const AnimMachine m = anim_machine(a);
    AnimMachineRuntime& mr = a.rt.machine;
    const AnimStep step{*m.states, *m.transitions, a.state, rt.main.finished, is_fading(rt.main), false};
    AnimPick pick;
    if (!anim_pick_transition(w, e, a, mr, step, pick)) {
        mr.shortStates = 0;
        return;
    }
    const bool shortState = state_without_length(rt, *m.states, a.state);
    if (enter_state(w, e, a, rt, pick)) anim_count_short(w, e, mr, shortState);
}

// A `speed` that follows a parameter, and the direction of one that is negative.
void refresh_speed(Animator& a, const ClipRuntime& rt) {
    const Json* state = anim_find_state(*anim_machine(a).states, a.state);
    if (!state) {
        a.rt.machine.reverse = false;
        return;
    }
    const AnimStateDef def = anim_state_def(*state, false);
    const bool content = def.clip && *def.clip == rt.main.name;
    if (def.speedParam && content)
        apply_speed(a, rt, def);
    else
        a.rt.machine.reverse = content && def.speed < 0.0f && main_loop(a, rt);
}

// The graph file changed under a playing machine: a state that is gone gives way to the start state, and the one that
// plays takes its new clip, loop and speed.
void apply_graph_change(World& w, Entity e, Animator& a, ClipRuntime& rt, const AnimGraphChange& change) {
    const AnimResume resume = anim_graph_resume(w, e, a, change);
    if (resume.enter) jump_to_state(w, e, a, rt, resume.state, 0.2f);
    if (resume.apply)
        if (const Json* state = anim_find_state(*anim_machine(a).states, resume.state))
            apply_state(w, e, a, rt, resume.state, anim_state_def(*state, false), 0.2f, false);
}

// A script wrote another path into Animator.state: the machine goes there, without a fade.
void follow_written_state(World& w, Entity e, Animator& a, ClipRuntime& rt) {
    AnimMachineRuntime& mr = a.rt.machine;
    if (a.state == mr.active) return;
    const Json& states = *anim_machine(a).states;
    if (a.state.empty() || !states.is_object() || states.empty()) {
        mr.active = a.state;
        return;
    }
    const std::string written = std::exchange(a.state, mr.active);
    if (!anim_find_state(states, written)) {
        warn(
            w, e, rt,
            std::format("state '{}' is not in `states`. {}", written, did_you_mean(written, anim_state_paths(states))));
        return;
    }
    jump_to_state(w, e, a, rt, written, 0.0f);
}

// ---------------------------------------------------------------------------------------------------------- layers ----

Result<void> start_layer_clip(World& w, Entity e, Animator& a, ClipRuntime& rt, ClipLayer& L, const std::string& clip,
                              const Fade& fade, bool strict) {
    auto bound = bind_clip(w, e, a, rt, clip);
    if (!bound) return bound.error();
    ClipBinding& b = **bound;
    if (!b.issues.empty()) {
        if (strict) {
            Error err = issue_error(b);
            if (!binding_in_use(rt, clip)) {
                rt.bindings.erase(clip);
                release_unused_slots(w, rt);
            }
            return err;
        }
        warn_issues(w, e, rt, b);
    }
    if (L.player.name == clip && !L.player.finished) return {};
    switch_player(rt, L.player, clip, fade, layer_loop(L, rt), L.machine.reverse, L.additive, &L);
    reset_fade_rules(L.machine);
    return {};
}

const Json& layer_states(const ClipLayer& L) {
    static const Json none = Json::object();
    const auto it = L.config.find("states");
    return it != L.config.end() && it->is_object() ? *it : none;
}

void apply_layer_speed(const Animator& a, const ClipRuntime& rt, ClipLayer& L, const AnimStateDef& def) {
    const bool content = def.clip && *def.clip == L.player.name;
    L.stateSpeed =
        anim_directed_speed(def, anim_state_speed(def, a.values), layer_loop(L, rt), content, L.machine.reverse);
}

bool enter_layer_state(World& w, Entity e, Animator& a, ClipRuntime& rt, ClipLayer& L, const AnimPick& how) {
    const Json& states = layer_states(L);
    if (!anim_find_state(states, how.to)) {
        warn(w, e, rt, std::format("layer '{}': state '{}' is not in its `states`", L.name, how.to));
        return false;
    }
    const std::string prev = L.state;
    if (how.kept >= 0) anim_record_history(states, prev, L.machine);
    const std::string name = anim_enter_path(w, e, a, L.machine, states, how.to);
    const Json* state = anim_find_state(states, name);
    if (!state) {
        warn(w, e, rt, std::format("layer '{}': state '{}' is not in its `states`", L.name, name));
        return false;
    }
    if (how.kept >= 0) anim_emit_exits(w, e, states, prev, name, how.kept, &L.name);
    L.state = L.machine.active = name;
    const AnimStateDef def = anim_state_def(*state, false);
    L.stateLoopSet = def.loopIsBool;
    L.stateLoop = def.loop;
    L.stateSpeed = def.speed;
    if (def.blend) warn_blend(w, e, rt, name);
    Fade fade(how.fade);
    fade.curve = how.curve;
    fade.frozen = how.frozen;
    if (def.clip && !def.clip->empty()) {
        auto r = start_layer_clip(w, e, a, rt, L, *def.clip, fade, false);
        if (!r) warn(w, e, rt, std::format("layer '{}' state '{}': {}", L.name, name, r.error().to_string()));
    }
    apply_layer_speed(a, rt, L, def);
    if (how.offset > 0.0f && def.clip && *def.clip == L.player.name)
        place_at_offset(rt, L.player, double(how.offset), layer_loop(L, rt));
    L.machine.cycles = double(how.offset);
    L.machine.fadeTail = false;
    L.machine.interrupt = how.interrupt;
    L.machine.fadeFrom = how.from;
    if (how.kept >= 0) anim_log_transition(w, a, L.name, prev, name, how);
    anim_emit_enters(w, e, states, prev, name, how.kept, &L.name);
    return true;
}

// One step of a layer's machine: the direction of its speed, then at most one transition.
void run_layer_machine(World& w, Entity e, Animator& a, ClipRuntime& rt, ClipLayer& L) {
    static const Json none = Json::array();
    const Json& states = layer_states(L);
    const auto t = L.config.find("transitions");
    const AnimStep step{states, t != L.config.end() ? *t : none, L.state, L.player.finished, is_fading(L.player),
                        false};
    AnimPick pick;
    if (anim_pick_transition(w, e, a, L.machine, step, pick)) {
        const bool shortState = state_without_length(rt, states, L.state);
        if (enter_layer_state(w, e, a, rt, L, pick)) anim_count_short(w, e, L.machine, shortState);
    } else {
        L.machine.shortStates = 0;
    }
    if (const Json* state = anim_find_state(states, L.state)) {
        const AnimStateDef def = anim_state_def(*state, false);
        if (def.speedParam || def.speed < 0.0f) apply_layer_speed(a, rt, L, def);
    }
}

// Rebuilds the layer list when Animator.layers changed (a script assigned it, or the editor did): players of layers that are
// still there (same name) keep playing, unless their `clip` changed.
void sync_layers(World& w, Entity e, Animator& a, ClipRuntime& rt) {
    if (a.layers == rt.layersSeen) return;
    rt.layersSeen = a.layers;
    std::vector<ClipLayer> next;
    if (a.layers.is_array()) {
        for (std::size_t i = 0; i < a.layers.size(); ++i) {
            const Json& cfg = a.layers[i];
            if (!cfg.is_object()) {
                warn(
                    w, e, rt,
                    std::format("layers[{}] must be an object like {{\"name\": \"arms\", \"clip\": \"shoot\"}}, got {}",
                                i, describe_json_value(cfg)));
                continue;
            }
            const std::string name = jstr(cfg, "name", "layer" + std::to_string(i));
            ClipLayer L;
            for (ClipLayer& old : rt.layers)
                if (old.name == name) {
                    L = old;
                    break;
                }
            L.name = name;
            L.config = cfg;
            L.weight = std::clamp(jnum(cfg, "weight", 1.0f), 0.0f, 1.0f);
            const std::string mode = jstr(cfg, "mode", "override");
            if (mode != "override" && mode != "additive")
                warn(w, e, rt,
                     std::format("layers[{}] ('{}'): unknown mode '{}'. {} Valid: override, additive.", i, name, mode,
                                 did_you_mean(mode, std::vector<std::string>{"override", "additive"})));
            L.additive = mode == "additive";
            L.speed = jnum(cfg, "speed", 1.0f);
            L.cfgLoopSet = cfg.contains("loop") && cfg["loop"].is_boolean();
            L.cfgLoop = jbool(cfg, "loop", true);
            L.mask.clear();
            if (auto m = cfg.find("mask"); m != cfg.end()) {
                if (m->is_array()) {
                    for (const Json& p : *m) {
                        if (!p.is_string()) {
                            warn(w, e, rt,
                                 std::format("layer '{}': mask entries are paths (strings), got {}", name,
                                             describe_json_value(p)));
                            continue;
                        }
                        L.mask.push_back(p.get<std::string>());
                    }
                } else if (m->is_string()) {
                    L.mask.push_back(m->get<std::string>());
                } else {
                    warn(w, e, rt,
                         std::format("layer '{}': mask must be an array of paths like [\"body/arm_l\"], got {}", name,
                                     describe_json_value(*m)));
                }
            }
            for (const std::string& path : L.mask) {
                auto r = resolve_clip_path(w, e, path);
                if (!r)
                    warn(w, e, rt,
                         std::format("layer '{}' mask '{}': {}{}", name, path, r.error().message,
                                     r.error().hint.empty() ? "" : " " + r.error().hint));
            }
            const bool hasStates = cfg.contains("states") && cfg["states"].is_object() && !cfg["states"].empty();
            const std::string clip = jstr(cfg, "clip");
            if (hasStates && !clip.empty())
                warn(w, e, rt, std::format("layer '{}' has both `clip` and `states`: `states` wins", name));
            if (!hasStates && clip.empty())
                warn(w, e, rt, std::format("layer '{}' has no `clip` and no `states`, so it plays nothing", name));
            const std::string key = hasStates ? "states" : "clip:" + clip;
            if (key != L.clipSeen) {
                L.clipSeen = key;
                L.player = ClipPlayer{};
                L.machine = {};
                L.started = false;
                L.state = jstr(cfg, "state");
            }
            next.push_back(std::move(L));
        }
    }
    rt.layers = std::move(next);
}

// ------------------------------------------------------------------------------------------------------- saved state --

const Json& saved_object(const Json& o, const char* key) {
    static const Json none;
    const auto it = o.find(key);
    return o.is_object() && it != o.end() && it->is_object() ? *it : none;
}

// A time from a save (hostile until checked), in [0, max].
float saved_seconds(const Json& o, const char* key, float max) {
    const auto it = o.find(key);
    if (it == o.end() || !it->is_number()) return 0.0f;
    const double v = it->get<double>();
    return std::isfinite(v) ? float(std::clamp(v, 0.0, double(max))) : 0.0f;
}

// The fade of a player in a.blendState. The pose a frozen one kept is not saved: the clip it came from is held instead.
Json save_fade(const ClipPlayer& p) {
    Json out = Json::object({{"clip", p.from},
                             {"time", double(p.fromTime)},
                             {"loop", p.fromLoop},
                             {"elapsed", double(p.fadeElapsed)},
                             {"duration", double(p.fadeDuration)}});
    if (p.fadeCurve != 0) out["curve"] = clip_ease_names()[std::size_t(p.fadeCurve)];
    if (p.frozen) out["frozen"] = true;
    if (p.fromReverse) out["reverse"] = true;
    return out;
}

void load_fade(World& w, Entity e, Animator& a, ClipRuntime& rt, ClipPlayer& p, const Json& saved) {
    const std::string clip = saved.is_object() ? jstr(saved, "clip") : std::string();
    if (clip.empty() || !bind_clip(w, e, a, rt, clip)) return;
    constexpr float kLong = 1.0e6f;
    p.from = clip;
    p.fromTime = saved_seconds(saved, "time", kLong);
    p.fromLoop = jbool(saved, "loop", true);
    p.fadeElapsed = saved_seconds(saved, "elapsed", kLong);
    p.fadeDuration = saved_seconds(saved, "duration", kLong);
    p.fadeCurve = 0;
    const std::string curve = jstr(saved, "curve");
    const std::vector<std::string>& names = clip_ease_names();
    for (std::size_t i = 0; i < names.size(); ++i)
        if (names[i] == curve) p.fadeCurve = int(i);
    p.frozen = jbool(saved, "frozen", false);
    p.fromReverse = jbool(saved, "reverse", false);
}

// The main machine a save left in a.blendState: where it was, with no onEnter. False when there is none that fits.
bool restore_main(World& w, Entity e, Animator& a, ClipRuntime& rt, const Json& saved) {
    const Json& machine = saved_object(saved, "machine");
    if (!machine.is_object()) return false;
    const Json* state = anim_find_state(*anim_machine(a).states, a.state);
    if (!state || anim_sub_states(*state) || a.clip.empty() || !bind_clip(w, e, a, rt, a.clip)) return false;
    anim_machine_load(machine, a.rt.machine);
    a.rt.machine.active = a.state;
    const AnimStateDef def = anim_state_def(*state, false);
    rt.loopForced = def.hasLoop;
    ClipPlayer& p = rt.main;
    p = ClipPlayer{};
    p.name = a.clip;
    p.time = p.lastTime = p.prevTime = a.time;
    p.finished = jbool(saved, "finished", false);
    load_fade(w, e, a, rt, p, saved_object(saved, "fade"));
    refresh_speed(a, rt);  // which way the state plays, before a transition fades it out
    return true;
}

// The same for a layer's machine, kept under its layer's name.
bool restore_layer(World& w, Entity e, Animator& a, ClipRuntime& rt, ClipLayer& L, const Json& saved) {
    const Json& layer = saved_object(saved_object(saved, "layerMachines"), L.name.c_str());
    if (!layer.is_object()) return false;
    const std::string path = jstr(layer, "state");
    const Json* state = anim_find_state(layer_states(L), path);
    if (!state || anim_sub_states(*state)) return false;
    const AnimStateDef def = anim_state_def(*state, false);
    if (!def.clip || !bind_clip(w, e, a, rt, *def.clip)) return false;
    anim_machine_load(saved_object(layer, "machine"), L.machine);
    L.state = L.machine.active = path;
    L.stateLoopSet = def.loopIsBool;
    L.stateLoop = def.loop;
    ClipPlayer& p = L.player;
    p = ClipPlayer{};
    p.name = *def.clip;
    p.time = p.lastTime = p.prevTime = saved_seconds(layer, "time", 1.0e6f);
    p.finished = jbool(layer, "finished", false);
    load_fade(w, e, a, rt, p, saved_object(layer, "fade"));
    apply_layer_speed(a, rt, L, def);
    return true;
}

// What a save needs of the machines: written only when one of them uses something a fresh start does not give back
// (exit times, history, a locked or frozen fade, a curve), so a graph that uses none saves what it always did.
void publish_machines(Animator& a, const ClipRuntime& rt) {
    auto needed = [](const AnimMachineRuntime& m, const ClipPlayer& p, const Json& states, const Json& transitions,
                     const std::string& state, bool& exitTime) {
        exitTime = states.is_object() && !states.empty() && anim_uses_exit_time(states, transitions, state);
        const bool special = is_fading(p) && (p.fadeCurve != 0 || p.frozen || p.fromReverse);
        return anim_machine_saved(m, exitTime, is_fading(p)) || special;
    };
    Json out;  // null until something needs it: most animators save nothing here
    const AnimMachine main = anim_machine(a);
    bool exitTime = false;
    if (needed(a.rt.machine, rt.main, *main.states, *main.transitions, a.state, exitTime)) {
        Json machine = Json::object();
        anim_machine_save(a.rt.machine, exitTime, is_fading(rt.main), machine);
        out["machine"] = std::move(machine);
        out["finished"] = rt.main.finished;
        if (is_fading(rt.main)) out["fade"] = save_fade(rt.main);
    }
    static const Json none = Json::array();
    for (const ClipLayer& L : rt.layers) {
        if (!L.started || L.clipSeen != "states") continue;
        const auto t = L.config.find("transitions");
        if (!needed(L.machine, L.player, layer_states(L), t != L.config.end() ? *t : none, L.state, exitTime)) continue;
        Json machine = Json::object();
        anim_machine_save(L.machine, exitTime, is_fading(L.player), machine);
        Json layer = Json::object({{"state", L.state},
                                   {"time", double(L.player.time)},
                                   {"finished", L.player.finished},
                                   {"machine", std::move(machine)}});
        if (is_fading(L.player)) layer["fade"] = save_fade(L.player);
        out["layerMachines"][L.name] = std::move(layer);
    }
    const bool had =
        a.blendState.is_object() && (a.blendState.contains("machine") || a.blendState.contains("layerMachines"));
    if (!out.empty() || had) {
        if (out.is_null()) out = Json::object();
        if (a.blendState != out) a.blendState = std::move(out);
    }
}

// `saved`: what a save left, in the first step after a load; null otherwise.
void update_layers(World& w, Entity e, Animator& a, ClipRuntime& rt, float dt, const Json& saved) {
    for (std::size_t i = 0; i < rt.layers.size(); ++i) {
        ClipLayer& L = rt.layers[i];
        const bool hasStates = L.clipSeen == "states";
        if (L.weight <= 0.0f) {
            if (L.started) {
                L.player = ClipPlayer{};
                L.machine = {};
                L.started = false;
                L.state = jstr(L.config, "state");
            }
            continue;
        }
        if (!L.started) {
            L.started = true;
            if (hasStates) {
                if (!restore_layer(w, e, a, rt, L, saved)) {
                    AnimPick how;
                    how.to = anim_start_state(layer_states(L), L.state);
                    how.fade = 0.0f;
                    how.kept = -1;
                    enter_layer_state(w, e, a, rt, L, how);
                }
            } else {
                const std::string clip = jstr(L.config, "clip");
                if (!clip.empty()) {
                    auto r = start_layer_clip(w, e, a, rt, L, clip, 0.0f, false);
                    if (!r) warn(w, e, rt, std::format("layer '{}': {}", L.name, r.error().to_string()));
                }
            }
        }
        if (hasStates) run_layer_machine(w, e, a, rt, L);
        if (L.player.name.empty() || dt <= 0.0f) continue;
        const float step = dt * std::max(0.0f, L.speed * L.stateSpeed);
        if (advance_player(w, e, a, rt, L.player, L.machine, dt, step, layer_loop(L, rt), &L.name))
            emit_finished(w, e, L.player.name, &L.name);
    }
}

}  // namespace

// ============================================================================================================ the API ===

namespace clipanim {

bool uses_clip_files(const World& w, Entity e, const Animator& a) {
    if (!a.model.empty() || !a.clips.is_object() || a.clips.empty()) return false;
    if (const MeshRenderer* mr = w.get<MeshRenderer>(e))
        if (ends_with(mr->mesh, ".gltf") || ends_with(mr->mesh, ".glb")) return false;
    return true;
}

void update(World& w, Entity e, Animator& a, float dt) {
    AnimatorRuntime& art = a.rt;
    ClipRuntime& rt = art.clip.ensure();
    const AnimGraphChange change = anim_graph_sync(w, e, a, true);
    Json saved;  // what a save left of the machines, read in the first step
    if (!art.started) {
        art.started = true;
        const AnimMachine m = anim_machine(a);
        if (a.values.empty() && m.params->is_object()) a.values = *m.params;
        validate_clips(w, e, a, rt);
        saved = a.blendState;
        if (m.states->is_object() && !m.states->empty()) {
            if (!restore_main(w, e, a, rt, saved))
                jump_to_state(w, e, a, rt, anim_start_state(*m.states, a.state), 0.0f, -1);
        } else if (!a.clip.empty()) {
            auto r = start_main(w, e, a, rt, a.clip, 0.0f, false);
            if (!r) warn(w, e, rt, r.error().to_string());
        }
    } else {
        if (++rt.sincePoll >= kPollUpdates) {
            rt.sincePoll = 0;
            poll(w, e, a, rt);
        }
        if (change.reloaded) apply_graph_change(w, e, a, rt, change);
        follow_written_state(w, e, a, rt);
        if (a.clip != rt.main.name) {
            if (a.clip.empty()) {
                rt.main = ClipPlayer{};
                a.time = 0.0f;
            } else {
                auto r = start_main(w, e, a, rt, a.clip, a.fade, false);
                if (!r) {
                    warn(w, e, rt, r.error().to_string());
                    a.clip = rt.main.name;
                }
            }
        }
        if (a.time != rt.main.lastTime) {  // a script seeked: no events for the jump
            rt.main.prevTime = a.time;
            rt.main.lastTime = a.time;
            if (const float dur = clip_length(rt, rt.main.name); dur > 0.0f)
                art.machine.cycles = std::floor(art.machine.cycles) + std::clamp(double(a.time / dur), 0.0, 1.0);
        }
    }
    run_main_machine(w, e, a, rt);
    refresh_speed(a, rt);
    sync_layers(w, e, a, rt);
    // A fade goes on to its end when what comes in has already ended (a clip that does not loop, shorter than the fade).
    if ((a.playing || (art.machine.fadeTail && !rt.main.from.empty())) && !rt.main.name.empty() && dt > 0.0f) {
        rt.main.time = a.time;
        const float step = dt * std::max(0.0f, a.speed);
        const bool ended = advance_player(w, e, a, rt, rt.main, art.machine, dt, step, main_loop(a, rt), nullptr);
        a.time = rt.main.time;
        if (ended) {
            a.playing = false;
            art.machine.fadeTail = !rt.main.from.empty();
            emit_finished(w, e, rt.main.name, nullptr);
        }
    }
    update_layers(w, e, a, rt, dt, saved);
    publish_machines(a, rt);
    art.triggers.clear();
    compose_and_write(w, a, rt);
}

Result<void> play(World& w, Entity e, Animator& a, std::string_view clip, float fade) {
    ClipRuntime& rt = a.rt.clip.ensure();
    anim_graph_ensure(w, e, a);
    const Json& states = *anim_machine(a).states;
    const std::string name(clip);
    const bool isClip = a.clips.is_object() && a.clips.contains(name);
    // A name that is no clip may be the path of a state.
    if (!isClip && states.is_object() && anim_find_state(states, name)) {
        if (!a.rt.started)
            a.state = name;  // the first step starts there
        else if (!still_plays(a, rt, name))
            jump_to_state(w, e, a, rt, name, fade);
        return {};
    }
    auto r = start_main(w, e, a, rt, name, fade, true);
    if (r || isClip || !states.is_object() || states.empty()) return r;
    Error err = r.error();
    err.hint += " Or name a state: " + did_you_mean(name, anim_state_paths(states));
    return err;
}

Result<void> stop(World& w, Entity e, Animator& a) {
    (void)e;
    ClipRuntime& rt = a.rt.clip.ensure();
    for (ClipSlot& s : rt.slots) {
        if (s.dead) continue;
        restore_channels(w, s, s.channels);
        s.dead = true;
    }
    rt.slots.clear();
    rt.bindings.clear();
    rt.main = ClipPlayer{};
    rt.loopForced = false;
    reset_fade_rules(a.rt.machine);
    for (ClipLayer& L : rt.layers) {
        L.machine = {};
        L.player = ClipPlayer{};
        L.started = false;
        L.state = jstr(L.config, "state");
    }
    a.clip.clear();
    a.time = 0.0f;
    a.playing = false;
    return {};
}

Result<Json> clips(World& w, Entity e, Animator& a) {
    (void)w;
    (void)e;
    Json out = Json::array();
    if (!a.clips.is_object()) return out;
    for (auto it = a.clips.begin(); it != a.clips.end(); ++it) {
        Json entry = Json::object({{"name", it.key()}});
        if (!it->is_string()) {
            entry["error"] = "must be a path, got " + describe_json_value(*it);
            out.push_back(std::move(entry));
            continue;
        }
        const std::string file = it->get<std::string>();
        entry["file"] = file;
        auto r = load_anim_clip(file);
        if (!r) {
            entry["error"] = r.error().to_string();
        } else {
            entry["duration"] = (*r)->duration;
            entry["loop"] = (*r)->loop;
        }
        out.push_back(std::move(entry));
    }
    return out;
}

Result<void> sample(World& w, Entity e, Animator& a, std::string_view clip, float time) {
    ClipRuntime& rt = a.rt.clip.ensure();
    const std::string name(clip);
    auto bound = bind_clip(w, e, a, rt, name);
    if (!bound) return bound.error();
    ClipBinding& b = **bound;
    if (!b.issues.empty()) {
        Error err = issue_error(b);
        if (!binding_in_use(rt, name)) {
            rt.bindings.erase(name);
            release_unused_slots(w, rt);
        }
        return err;
    }
    if (!a.rt.started) {
        anim_graph_ensure(w, e, a);  // before `started`: this first build is not a switch of graph
        a.rt.started = true;
        a.rt.machine.active = a.state;  // sampling is not a change of state
        const Json& params = *anim_machine(a).params;
        if (a.values.empty() && params.is_object()) a.values = params;
    }
    const float t = std::clamp(time, 0.0f, b.asset->duration);
    ClipPlayer& p = rt.main;
    p = ClipPlayer{};
    reset_fade_rules(a.rt.machine);
    p.name = name;
    p.time = p.lastTime = p.prevTime = t;
    rt.loopForced = false;
    a.clip = name;
    a.time = t;
    a.playing = false;
    compose_and_write(w, a, rt);
    return {};
}

Result<void> set_layer_weight(World& w, Entity e, Animator& a, std::string_view layer, float weight) {
    ClipRuntime& rt = a.rt.clip.ensure();
    sync_layers(w, e, a, rt);
    std::vector<std::string> names;
    for (ClipLayer& L : rt.layers) {
        names.push_back(L.name);
        if (L.name != layer) continue;
        L.weight = std::clamp(weight, 0.0f, 1.0f);
        for (Json& cfg : a.layers)
            if (cfg.is_object() && jstr(cfg, "name") == L.name) cfg["weight"] = L.weight;
        L.config["weight"] = L.weight;
        rt.layersSeen = a.layers;
        return {};
    }
    return make_error(std::format("the Animator has no layer '{}'", layer),
                      names.empty()
                          ? "Declare it in `layers`: [{\"name\": \"" + std::string(layer) + "\", \"clip\": \"shoot\"}]."
                          : did_you_mean(std::string(layer), names) + " Layers: " + join(names, ", ") + ".");
}

Result<void> play_layer(World& w, Entity e, Animator& a, std::string_view layer, std::string_view clip, float fade) {
    ClipRuntime& rt = a.rt.clip.ensure();
    sync_layers(w, e, a, rt);
    std::vector<std::string> names;
    for (ClipLayer& L : rt.layers) {
        names.push_back(L.name);
        if (L.name != layer) continue;
        if (L.clipSeen == "states")
            return make_error(std::format("layer '{}' is driven by `states`", layer),
                              "Change its state with a transition, or give the layer a plain `clip`.");
        if (clip.empty()) {
            L.player = ClipPlayer{};
            L.started = false;
        } else {
            auto bound = bind_clip(w, e, a, rt, std::string(clip));
            if (!bound) return bound.error();
            if (L.weight > 0.0f) {
                if (auto r = start_layer_clip(w, e, a, rt, L, std::string(clip), std::max(0.0f, fade), true); !r)
                    return r.error();
                L.started = true;
            }
        }
        for (Json& cfg : a.layers)
            if (cfg.is_object() && jstr(cfg, "name") == L.name) cfg["clip"] = std::string(clip);
        L.config["clip"] = std::string(clip);
        L.clipSeen = "clip:" + std::string(clip);
        rt.layersSeen = a.layers;
        return {};
    }
    return make_error(std::format("the Animator has no layer '{}'", layer),
                      names.empty()
                          ? "Declare it in `layers`: [{\"name\": \"" + std::string(layer) + "\", \"clip\": \"shoot\"}]."
                          : did_you_mean(std::string(layer), names) + " Layers: " + join(names, ", ") + ".");
}

}  // namespace clipanim

// ======================================================================================================= the scene ====

PoseRest collect_pose_rest(const World& world) {
    PoseRest out;
    const TypeInfo* animType = TypeRegistry::global().of<Animator>();
    if (!animType) return out;
    for (Entity animEntity : world.entities_with(animType)) {
        const Animator* a = world.get<Animator>(animEntity);
        const ClipRuntime* rt = a ? a->rt.clip.get() : nullptr;
        if (!rt) continue;
        for (const ClipSlot& s : rt->slots) {
            if (s.dead || !world.alive(s.entity)) continue;
            const void* obj = world.get(s.entity, *s.type);
            if (!obj) continue;
            Json value;
            if (s.stepped) {
                value = s.restJson;
            } else {
                // The live field with the driven channels put back at rest, as the field's own JSON.
                DefaultObject scratch(*s.type);
                const float* live = static_cast<const float*>(s.field->ptr(obj));
                float* dst = static_cast<float*>(s.field->ptr(scratch.get()));
                for (unsigned c = 0; c < 4; ++c) {
                    if (c >= unsigned(field_floats(s.field->kind))) break;
                    dst[c] = (s.channels & (1u << c)) ? s.rest[c] : live[c];
                }
                value = field_to_json(*s.field, scratch.get());
            }
            out.entries.push_back({s.entity, s.type, s.field, std::move(value)});
        }
    }
    std::stable_sort(out.entries.begin(), out.entries.end(),
                     [](const PoseRestEntry& x, const PoseRestEntry& y) { return x.entity.bits() < y.entity.bits(); });
    return out;
}

}  // namespace fa
