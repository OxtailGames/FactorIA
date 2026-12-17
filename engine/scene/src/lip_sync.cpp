#include "fa/scene/lip_sync.h"

#include <algorithm>
#include <cctype>
#include <cmath>
#include <format>

#include "fa/core/det_math.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/scene/puppet2d.h"
#include "fa/scene/sprite_animator.h"
#include "fa/scene/world.h"

namespace fa {

namespace {

static_assert(kVisemeCount == 15, "LipSyncRuntime::smooth and frameOf hold one entry per viseme");

constexpr int kMaxActiveVisemes = 3;  // coarticulation: at most this many visemes weigh in the mouth at once
// The mouth channels a voice writes, in the order of LipSyncRuntime::channelTargets. `frown` is left to the mood.
constexpr FaceChannel kMouthChannels[] = {FaceChannel::jawOpen, FaceChannel::smile, FaceChannel::mouthRound,
                                          FaceChannel::mouthWide, FaceChannel::cheekPuff};
constexpr int kMouthChannelCount = int(std::size(kMouthChannels));
enum Kind : std::int32_t { kNone = 0, kMorph = 1, kPuppet = 2, kSprite = 3 };

float clamp01(float v, float fallback) { return std::isfinite(v) ? std::clamp(v, 0.0f, 1.0f) : fallback; }

// Drives one float: the first step takes the value it had as the base, a value that is no longer what was written is the new base,
// and the field becomes lerp(base, lip, k).
void drive(LipSyncRuntime::Slot& s, float& field, float lip, float k) {
    if (!s.active) {
        s.base = std::isfinite(field) ? field : 0.0f;
        s.active = true;
    } else if (field != s.written) {
        s.base = std::isfinite(field) ? field : 0.0f;
    }
    const float v = s.base + (lip - s.base) * k;
    field = v;
    s.written = v;
}
// Gives the field back its base, unless somebody wrote it since.
void release(LipSyncRuntime::Slot& s, float& field) {
    if (!s.active) return;
    if (field == s.written) field = s.base;
    s.active = false;
}

void release_morph(LipSyncRuntime& rt, MorphWeights* m) {
    for (std::size_t i = 0; i < rt.slots.size(); ++i) {
        LipSyncRuntime::Slot& s = rt.slots[i];
        if (!s.active) continue;
        if (m && i < m->weights.size() && std::as_const(m->weights)[i] == s.written) m->weights.set(i, s.base);
        s.active = false;
    }
}

void release_puppet(LipSyncRuntime& rt, Puppet2D* p) {
    if (rt.slots.size() < 3) return;
    float dummy = 0.0f;
    release(rt.slots[0], p ? p->mouthOpen : dummy);
    release(rt.slots[1], p ? p->mouthSmile : dummy);
    release(rt.slots[2], p ? p->mouthRound : dummy);
}

void release_sprite(LipSyncRuntime& rt, SpriteAnimator* a) {
    if (!rt.taken) return;
    rt.taken = false;
    if (!a) return;
    a->clip = rt.savedClip;
    a->columns = rt.savedColumns;
    a->rows = rt.savedRows;
    a->firstFrame = rt.savedFirst;
    a->lastFrame = rt.savedLast;
    a->playing = rt.savedPlaying;
    a->ended = rt.savedEnded;
    a->time = rt.savedTime;
    a->frame = rt.savedFrame;
    a->playedClip.clear();  // a clip starts over; a numeric animator keeps the frame it had
    rt.sheetSeen = false;
}

void release_all(World& world, Entity e, LipSyncRuntime& rt) {
    switch (rt.kind) {
        case kMorph: release_morph(rt, world.get<MorphWeights>(e)); break;
        case kPuppet: release_puppet(rt, world.get<Puppet2D>(e)); break;
        case kSprite: release_sprite(rt, world.get<SpriteAnimator>(e)); break;
        default: break;
    }
    rt.slots.clear();
    rt.kind = kNone;
}

// A hash of the names (what the morph map was built from): a changed list rebuilds the map, and a step compares one number.
std::uint64_t names_hash(const Json& names) {
    std::uint64_t h = 1469598103934665603ull;
    auto mix = [&](unsigned char c) { h = (h ^ c) * 1099511628211ull; };
    if (!names.is_array()) return h;
    for (const Json& n : names) {
        if (n.is_string())
            for (unsigned char c : n.get_ref<const std::string&>()) mix(c);
        mix(0);  // the end of a name (also an entry that is not a string)
    }
    return h ^ std::uint64_t(names.size());
}

std::vector<std::string> names_of(const Json& names) {
    std::vector<std::string> out;
    if (!names.is_array()) return out;
    for (const Json& n : names) out.push_back(n.is_string() ? n.get<std::string>() : std::string());
    return out;
}

void build_morph_map(LipSyncRuntime& rt, MorphWeights& m) {
    FaceMorphMap map = resolve_face_morphs(names_of(m.names));
    rt.visemeTargets.assign(kVisemeCount, {});
    rt.channelTargets.assign(kMouthChannelCount, {});
    for (int v = 0; v < kVisemeCount; ++v) rt.visemeTargets[std::size_t(v)] = map.viseme[std::size_t(v)];
    for (int c = 0; c < kMouthChannelCount; ++c)
        rt.channelTargets[std::size_t(c)] = map.channel[std::size_t(kMouthChannels[c])];
    rt.mode = map.has_visemes() ? 1 : 0;
    if (rt.mode == 0)
        for (const auto& l : rt.channelTargets)
            if (!l.empty()) rt.mode = 2;
    rt.namesHash = names_hash(m.names);
    rt.mapped = true;
}

// The weights of the morph targets that the smoothed visemes `w` ask for; `touched` marks the ones that are driven.
void morph_values(const LipSyncRuntime& rt, const VisemeWeights& w, std::size_t count, std::vector<float>& value,
                  std::vector<char>& touched) {
    value.assign(count, 0.0f);
    touched.assign(count, 0);
    auto add = [&](int idx, float x) {
        if (idx < 0 || std::size_t(idx) >= count) return;
        value[std::size_t(idx)] = std::min(1.0f, value[std::size_t(idx)] + x);
        touched[std::size_t(idx)] = 1;
    };
    if (rt.mode == 1) {
        for (int v = 0; v < kVisemeCount; ++v)
            for (int idx : rt.visemeTargets[std::size_t(v)]) add(idx, w[std::size_t(v)]);
    } else if (rt.mode == 2) {
        for (int c = 0; c < kMouthChannelCount; ++c) {
            float x = 0.0f;
            for (int v = 0; v < kVisemeCount; ++v)
                x += w[std::size_t(v)] * viseme_channel_weights(Viseme(v))[std::size_t(kMouthChannels[c])];
            for (int idx : rt.channelTargets[std::size_t(c)]) add(idx, std::min(1.0f, x));
        }
    }
}

bool ci_starts_with(const std::string& s, const char* prefix) {
    const std::size_t n = std::char_traits<char>::length(prefix);
    if (s.size() < n) return false;
    for (std::size_t i = 0; i < n; ++i)
        if (std::tolower(static_cast<unsigned char>(s[i])) != prefix[i]) return false;
    return true;
}

// Reads the frames of each viseme: the `frames` map when it has entries, else the sheet's clips named viseme_<x>. Problems are
// logged once per text of the map.
void build_frames(World& world, Entity e, LipSync& lip, LipSyncRuntime& rt,
                  const std::shared_ptr<const assets::Sheet>& sheet, int cells) {
    rt.frameOf.fill(0);
    rt.frameMask = 0;
    rt.cells = std::max(1, cells);
    auto complain = [&](const std::string& text) {
        if (rt.warnedFrames != text) {
            rt.warnedFrames = text;
            FA_WARN("scene", "entity '{}': LipSync.frames: {}", world.id_of(e), text);
        }
    };
    if (lip.frames.is_object() && !lip.frames.empty()) {
        for (auto it = lip.frames.begin(); it != lip.frames.end(); ++it) {
            const auto v = parse_viseme(it.key());
            if (!v) {
                complain(std::format("'{}' is not a viseme. {}", it.key(), did_you_mean(it.key(), viseme_names())));
                continue;
            }
            const Json& f = it.value();
            if (!f.is_number_integer() || f.get<long long>() < 0 || f.get<long long>() >= rt.cells) {
                complain(
                    std::format("frame of '{}' must be a whole number from 0 to {} (the sheet has {} frames); got {}",
                                it.key(), rt.cells - 1, rt.cells, f.dump()));
                continue;
            }
            rt.frameOf[std::size_t(*v)] = int(f.get<long long>());
            rt.frameMask |= 1u << int(*v);
        }
    } else if (sheet) {
        for (const assets::SheetClip& c : sheet->clips) {
            if (!ci_starts_with(c.name, "viseme_")) continue;
            const auto v = parse_viseme(std::string_view(c.name).substr(7));
            if (!v || c.firstFrame < 0 || c.firstFrame >= rt.cells) continue;
            rt.frameOf[std::size_t(*v)] = c.firstFrame;
            rt.frameMask |= 1u << int(*v);
        }
    }
    if (rt.frameMask == 0)
        complain("no viseme has a frame: fill `frames` ({\"sil\": 0, \"aa\": 1, ...}) or name clips of the sheet "
                 "viseme_<name>");
    rt.framesSeen = lip.frames;
}

}  // namespace

void update_lip_sync(World& world, float dt, const LipSyncHooks& hooks) {
    const float step = std::isfinite(dt) && dt > 0.0f ? dt : 0.0f;
    world.each<LipSync>([&](Entity e, LipSync& lip) {
        if (!world.active_in_hierarchy(e) || world.pending_destroy(e)) return;
        LipSyncRuntime& rt = lip.rt;
        auto id = [&] { return world.id_of(e); };  // only the warnings need it
        const float weight = clamp01(lip.weight, 0.0f);
        const float smoothing = clamp01(lip.smoothing, 0.04f);
        const float alpha = smoothing <= 0.0f ? 1.0f : (step <= 0.0f ? 0.0f : 1.0f - det::exp(-step / smoothing));

        // ---- What the entity can show.
        Kind kind = kNone;
        const bool hasMorph = world.has<MorphWeights>(e), hasPuppet = world.has<Puppet2D>(e),
                   hasSprite = world.has<SpriteAnimator>(e);
        switch (lip.target) {
            case LipSyncTarget::Auto:
                kind = hasMorph ? kMorph : hasPuppet ? kPuppet : hasSprite ? kSprite : kNone;
                break;
            case LipSyncTarget::Morph: kind = hasMorph ? kMorph : kNone; break;
            case LipSyncTarget::Puppet2D: kind = hasPuppet ? kPuppet : kNone; break;
            case LipSyncTarget::Sprite: kind = hasSprite ? kSprite : kNone; break;
        }
        if (kind == kNone && !rt.warnedNoTarget) {
            rt.warnedNoTarget = true;
            FA_WARN("scene",
                    "entity '{}': LipSync has nothing to write: it needs {} (target {}). Add the component, or set "
                    "`target`.",
                    id(),
                    lip.target == LipSyncTarget::Auto       ? "MorphWeights, Puppet2D or SpriteAnimator"
                    : lip.target == LipSyncTarget::Morph    ? "MorphWeights"
                    : lip.target == LipSyncTarget::Puppet2D ? "Puppet2D"
                                                            : "SpriteAnimator",
                    lip.target == LipSyncTarget::Auto       ? "auto"
                    : lip.target == LipSyncTarget::Morph    ? "morph"
                    : lip.target == LipSyncTarget::Puppet2D ? "puppet2d"
                                                            : "sprite");
        } else if (kind != kNone) {
            rt.warnedNoTarget = false;
        }
        if (rt.kind != kNone && rt.kind != kind) release_all(world, e, rt);

        // ---- The clock: starts, seeks and the end.
        std::shared_ptr<const VisemeTrack> track;
        VisemeWeights want{};
        bool voice = false;  // the mouth is held by a voice this step
        if (lip.mode == LipSyncMode::Track) {
            const AudioSource* src =
                lip.source.is_null() || !world.alive(lip.source) ? nullptr : world.get<AudioSource>(lip.source);
            if (!lip.source.is_null() && !src && !rt.warnedSource) {
                rt.warnedSource = true;
                FA_WARN("scene", "entity '{}': LipSync.source '{}' is {}; the track starts with `playing` instead.",
                        id(), world.alive(lip.source) ? world.id_of(lip.source) : std::string("(destroyed)"),
                        world.alive(lip.source) ? "an entity with no AudioSource" : "not in the scene");
            }
            const bool srcPlaying = src && src->playing;
            bool started = false;
            if (srcPlaying && !rt.prevSource) {
                lip.playing = true;
                rt.t = 0.0;
                started = true;
            } else if (src && !srcPlaying && rt.prevSource) {
                lip.playing = false;  // the voice ended (or was stopped): so does the track
            } else if (lip.playing && !rt.prevPlaying) {
                rt.t = std::isfinite(lip.time) && lip.time != rt.lastTime ? std::max(0.0, double(lip.time)) : 0.0;
                started = true;
            }
            rt.prevSource = srcPlaying;
            if (lip.playing) {
                if (!lip.visemes.empty() && hooks.track) {
                    std::string error;
                    track = hooks.track(lip.visemes, error);
                    if (track) rt.warnedTrack.clear();  // it reads now: a later failure is said again
                    if (!track && rt.warnedTrack != lip.visemes + "|" + error) {
                        rt.warnedTrack = lip.visemes + "|" + error;
                        FA_WARN("scene", "entity '{}': LipSync cannot read '{}': {}", id(), lip.visemes,
                                error.empty() ? "no such track" : error);
                    }
                } else if (lip.visemes.empty() && rt.warnedTrack != "|none") {
                    rt.warnedTrack = "|none";
                    FA_WARN("scene",
                            "entity '{}': LipSync has no `visemes` track to play. Set it to a *.visemes.json "
                            "(audio.visemes makes one from a voice clip).",
                            id());
                } else if (!hooks.track && rt.warnedTrack != "|nohook") {
                    rt.warnedTrack = "|nohook";
                    FA_WARN("scene", "entity '{}': LipSync tracks cannot be loaded in this host.", id());
                }
                if (!started && std::isfinite(lip.time) && lip.time != rt.lastTime)
                    rt.t = std::max(0.0, double(lip.time));
                else if (!started)
                    rt.t += step;
                if (!std::isfinite(rt.t)) rt.t = 0.0;
                if (!track) {
                    lip.playing = false;
                } else if (rt.t >= track->seconds) {
                    rt.t = track->seconds;
                    lip.playing = false;  // the end: the mouth relaxes through the smoothing
                }
                lip.time = float(rt.t);
                rt.lastTime = lip.time;
            }
            voice = lip.playing;
            if (voice && track)
                sample_visemes(*track, rt.t, want);
            else
                want[std::size_t(Viseme::sil)] = 1.0f;
        } else {
            VisemeWeights heard{};
            voice = hooks.live && hooks.live(world, e, lip, heard);
            lip.playing = voice;
            if (voice)
                want = heard;
            else
                want[std::size_t(Viseme::sil)] = 1.0f;
        }
        rt.prevPlaying = lip.playing;

        // ---- Smoothing, per viseme and for the hold on the mouth.
        if (!rt.engaged) {
            if (!voice) {  // nothing to do for an idle face
                lip.viseme = "sil";
                lip.activity = 0.0f;
                return;
            }
            rt.engaged = true;
            rt.smooth.fill(0.0f);
            rt.smooth[std::size_t(Viseme::sil)] = 1.0f;
            rt.presence = 0.0f;
        }
        VisemeWeights sm{};
        for (int v = 0; v < kVisemeCount; ++v) {
            float& s = rt.smooth[std::size_t(v)];
            const float target =
                std::isfinite(want[std::size_t(v)]) ? std::clamp(want[std::size_t(v)], 0.0f, 1.0f) : 0.0f;
            s += (target - s) * alpha;
            if (target == 0.0f && s < 1e-4f) s = 0.0f;
            sm[std::size_t(v)] = s;
        }
        // At most kMaxActiveVisemes weigh in the mouth: the lightest of the rest are dropped (a tail of the smoothing).
        for (int pass = 0; pass < kVisemeCount; ++pass) {
            int count = 0, lightest = -1;
            for (int v = 0; v < kVisemeCount; ++v) {
                if (sm[std::size_t(v)] <= 0.0f) continue;
                ++count;
                if (lightest < 0 || sm[std::size_t(v)] < sm[std::size_t(lightest)]) lightest = v;
            }
            if (count <= kMaxActiveVisemes) break;
            sm[std::size_t(lightest)] = 0.0f;
            rt.smooth[std::size_t(lightest)] = 0.0f;
        }
        rt.presence += ((voice ? 1.0f : 0.0f) - rt.presence) * alpha;
        if (!voice && rt.presence < 1e-3f) rt.presence = 0.0f;
        lip.viseme = std::string(viseme_name(viseme_dominant(sm)));
        lip.activity = std::clamp(viseme_activity(sm), 0.0f, 1.0f);

        if (!voice && rt.presence == 0.0f) {  // the voice is over: everything goes back
            release_all(world, e, rt);
            rt.engaged = false;
            lip.activity = 0.0f;
            lip.viseme = "sil";
            return;
        }
        if (kind == kNone) return;
        const float k = weight * rt.presence;

        // ---- Write.
        if (kind == kMorph) {
            MorphWeights& m = *world.get<MorphWeights>(e);
            if (rt.kind != kMorph || !rt.mapped || rt.namesHash != names_hash(m.names)) {
                release_morph(rt, rt.kind == kMorph ? &m : nullptr);
                build_morph_map(rt, m);
                if (rt.mode == 0) {
                    const bool unnamed = m.names.is_array() && m.names.empty() && m.weights.size() > 0;
                    if (unnamed) {  // weights by index and no names: adding names would turn weights[0] into viseme_sil
                        if (!rt.warnedNames) {
                            rt.warnedNames = true;
                            FA_WARN("scene",
                                    "entity '{}': LipSync cannot find the mouth targets: MorphWeights has weights but "
                                    "no names. List the "
                                    "mouth targets of the model in MorphWeights.names (viseme_aa..., or jawOpen, "
                                    "mouthSmile...).",
                                    id());
                        }
                    } else {  // a face that lists no mouth targets: the engine's own viseme_<x> names are added (and saved with the scene)
                        for (int v = 0; v < kVisemeCount; ++v) {
                            const std::string name(viseme_morph_name(Viseme(v)));
                            if (morph_index(m, name) < 0) morph_set_weight(m, name, 0.0f);
                        }
                        build_morph_map(rt, m);
                    }
                }
                rt.slots.assign(m.names.is_array() ? m.names.size() : 0, {});
            }
            rt.kind = kMorph;
            morph_values(rt, sm, rt.slots.size(), rt.scratchValue, rt.scratchTouched);
            if (m.weights.size() < rt.slots.size()) m.weights.resize(rt.slots.size(), 0.0f);
            for (std::size_t i = 0; i < rt.slots.size(); ++i) {
                if (!rt.scratchTouched[i]) continue;
                float field = std::as_const(m.weights)[i];
                drive(rt.slots[i], field, rt.scratchValue[i], k);
                m.weights.set(i, field);
            }
        } else if (kind == kPuppet) {
            Puppet2D& p = *world.get<Puppet2D>(e);
            if (rt.kind != kPuppet) rt.slots.assign(3, {});
            rt.kind = kPuppet;
            float open = 0.0f, smile = 0.0f, round = 0.0f;
            for (int v = 0; v < kVisemeCount; ++v) {
                const VisemePuppet pp = viseme_puppet_params(Viseme(v));
                open += sm[std::size_t(v)] * pp.mouthOpen;
                smile += sm[std::size_t(v)] * pp.mouthSmile;
                round += sm[std::size_t(v)] * pp.mouthRound;
            }
            drive(rt.slots[0], p.mouthOpen, std::clamp(open, 0.0f, 1.0f), k);
            drive(rt.slots[1], p.mouthSmile, std::clamp(smile, -1.0f, 1.0f), k);
            drive(rt.slots[2], p.mouthRound, std::clamp(round, 0.0f, 1.0f), k);
        } else {
            SpriteAnimator& a = *world.get<SpriteAnimator>(e);
            const Sprite* sprite = world.get<Sprite>(e);
            if (!sprite) {
                if (!rt.warnedSprite) {
                    rt.warnedSprite = true;
                    FA_WARN("scene", "entity '{}': LipSync target sprite needs a Sprite next to the SpriteAnimator.",
                            id());
                }
                release_sprite(rt, &a);  // a Sprite removed in mid-voice: the animator is given back
                return;
            }
            if (weight <= 0.0f) {
                release_sprite(rt, &a);
                rt.kind = kSprite;
                return;
            }
            const auto sheet = hooks.sheet ? hooks.sheet(sprite->texture)
                                           : (sprite->texture.empty() ? nullptr : assets::sheet(sprite->texture));
            // The grid and the frames are read again when the texture or its sheet changed (a hot reload), and while nothing is taken
            // when the frames map changed.
            const bool sameSheet =
                rt.sheetSeen && rt.sheetTexture == sprite->texture && rt.sheetKey.get() == sheet.get();
            if (!rt.taken ? !(sameSheet && rt.framesSeen == lip.frames) : !sameSheet) {
                SpriteAnimator orig = a;
                if (rt.taken) {  // the animator as it was before the voice took it
                    orig.clip = rt.savedClip;
                    orig.columns = rt.savedColumns;
                    orig.rows = rt.savedRows;
                    orig.firstFrame = rt.savedFirst;
                    orig.lastFrame = rt.savedLast;
                }
                const SpriteAnimPlan plan = resolve_sprite_animator(orig, sprite->texture, sheet);
                const int cells = std::max(1, plan.columns) * std::max(1, plan.rows);
                build_frames(world, e, lip, rt, sheet, cells);
                rt.sheetTexture = sprite->texture;
                rt.sheetKey = sheet;
                rt.sheetSeen = true;
                if (!rt.taken) {
                    if (rt.frameMask == 0) return;  // no frame to show: the animator is left as it is
                    rt.savedClip = a.clip;
                    rt.savedColumns = a.columns;
                    rt.savedRows = a.rows;
                    rt.savedFirst = a.firstFrame;
                    rt.savedLast = a.lastFrame;
                    rt.savedPlaying = a.playing;
                    rt.savedEnded = a.ended;
                    rt.savedTime = a.time;
                    rt.savedFrame = a.frame;
                    rt.taken = true;
                    rt.kind = kSprite;
                }
                a.clip.clear();
                a.columns = std::max(1, plan.columns);
                a.rows = std::max(1, plan.rows);
                a.firstFrame = 0;
                a.lastFrame = cells - 1;
            } else if (rt.framesSeen != lip.frames && lip.frames.is_object() && !lip.frames.empty()) {
                build_frames(world, e, lip, rt, nullptr, rt.cells);
            }
            if (rt.frameMask == 0) return;
            const Viseme shown = viseme_fallback(viseme_dominant(sm), rt.frameMask);
            const bool has = (rt.frameMask >> int(shown)) & 1u;
            a.playing = false;
            a.time = 0.0f;
            a.ended = false;
            a.playedClip.clear();
            a.frame = has ? rt.frameOf[std::size_t(shown)] : std::clamp(rt.savedFrame, 0, rt.cells - 1);
        }
    });
}

}  // namespace fa
