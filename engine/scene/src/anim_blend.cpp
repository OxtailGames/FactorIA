#include "fa/scene/anim_blend.h"

#include <algorithm>
#include <cmath>
#include <format>

#include "fa/core/det_math.h"
#include "fa/core/math.h"
#include "fa/core/strings.h"

namespace fa {
namespace {

constexpr float kBig = 1.0e6f;      // the largest position of a point
constexpr float kSame = 1.0e-4f;    // positions closer than this are the same point
constexpr float kOrigin = 1.0e-4f;  // a point this close to (0, 0) is at the origin

bool read_position(const Json& j, float& out) {
    if (!j.is_number()) return false;
    const double v = j.get<double>();
    if (!(std::fabs(v) <= double(kBig))) return false;
    out = float(v);
    return true;
}

// ------------------------------------------------------------------------------------------------------------- weights --

struct Polar {
    float mag = 0.0f;
    float x = 0.0f, y = 0.0f;
};

float angle_between(const Polar& a, const Polar& b) { return det::atan2(a.x * b.y - a.y * b.x, a.x * b.x + a.y * b.y); }

// The smallest gradient band of point i among the others, in (magnitude, angle * 2) space.
float polar_band(const Polar* points, std::size_t n, std::size_t i, const Polar& p, float angle) {
    constexpr float kTurn = 2.0f;  // how much an angle (radians) counts next to a relative change of magnitude
    const Polar& a = points[i];
    float h = 1.0f;
    for (std::size_t j = 0; j < n; ++j) {
        if (j == i) continue;
        const Polar& b = points[j];
        const float avg = 0.5f * (a.mag + b.mag);
        if (avg <= kOrigin) continue;
        const float mij = (b.mag - a.mag) / avg;
        float aij = 0.0f;
        if (a.mag > kOrigin && b.mag > kOrigin) {
            aij = angle_between(a, b);
            // Two opposite points: the other one is to whichever side the position is on.
            if (std::fabs(aij) > kPi - 1.0e-3f) aij = angle < 0.0f ? -kPi : kPi;
        }
        const float tij = aij * kTurn;
        const float len2 = mij * mij + tij * tij;
        if (len2 <= 1.0e-10f) continue;
        const float mip = (p.mag - a.mag) / avg;
        h = std::min(h, 1.0f - (mip * mij + angle * kTurn * tij) / len2);
    }
    return std::max(0.0f, h);
}

void cartesian_bands(const AnimBlendDef& def, float x, float y, float* out) {
    const std::size_t n = def.points.size();
    for (std::size_t i = 0; i < n; ++i) {
        const AnimBlendPoint& a = def.points[i];
        float h = 1.0f;
        for (std::size_t j = 0; j < n; ++j) {
            if (j == i) continue;
            const float dx = def.points[j].x - a.x, dy = def.points[j].y - a.y;
            const float len2 = dx * dx + dy * dy;
            if (len2 <= kSame * kSame) continue;
            h = std::min(h, 1.0f - ((x - a.x) * dx + (y - a.y) * dy) / len2);
        }
        out[i] = std::max(0.0f, h);
    }
}

// The two columns (or rows) of a grid around `v` and how far `v` is from the first towards the second, clamped to the
// outer ones.
struct GridSpan {
    float low = 0.0f, high = 0.0f, t = 0.0f;
    float weight(float at) const {
        if (std::fabs(at - low) <= kSame) return 1.0f - t;
        return std::fabs(at - high) <= kSame ? t : 0.0f;
    }
};

GridSpan grid_span(const AnimBlendDef& def, float AnimBlendPoint::* axis, float v) {
    float first = def.points[0].*axis, last = first;
    for (const AnimBlendPoint& p : def.points) {
        first = std::min(first, p.*axis);
        last = std::max(last, p.*axis);
    }
    v = std::clamp(v, first, last);
    GridSpan out{first, last, 0.0f};
    for (const AnimBlendPoint& p : def.points) {
        const float at = p.*axis;
        if (at <= v) out.low = std::max(out.low, at);
        if (at > v) out.high = std::min(out.high, at);
    }
    if (out.high - out.low > kSame)
        out.t = std::clamp((v - out.low) / (out.high - out.low), 0.0f, 1.0f);
    else
        out.high = out.low;
    return out;
}

void grid_cells(const AnimBlendDef& def, float x, float y, float* out) {
    const GridSpan column = grid_span(def, &AnimBlendPoint::x, x), row = grid_span(def, &AnimBlendPoint::y, y);
    for (std::size_t i = 0; i < std::min(def.points.size(), kMaxBlendPoints); ++i)
        out[i] = column.weight(def.points[i].x) * row.weight(def.points[i].y);
}

void directional_bands(const AnimBlendDef& def, float x, float y, float* out) {
    const std::size_t n = std::min(def.points.size(), kMaxBlendPoints);
    Polar points[kMaxBlendPoints];
    float inner = 0.0f;  // the smallest radius of the points away from the origin
    bool origin = false;
    for (std::size_t i = 0; i < n; ++i) {
        const float px = def.points[i].x, py = def.points[i].y;
        points[i] = {std::sqrt(px * px + py * py), px, py};
        if (points[i].mag <= kOrigin)
            origin = true;
        else if (inner == 0.0f || points[i].mag < inner)
            inner = points[i].mag;
    }
    const Polar p{std::sqrt(x * x + y * y), x, y};
    // With no point at the origin the angle counts less the nearer the position is to it, so crossing it does not jump.
    const float damp = !origin && inner > 0.0f ? std::min(1.0f, p.mag / inner) : 1.0f;
    constexpr float kSeam = 0.5f;  // radians before the opposite direction where the two ways round start to mix
    for (std::size_t i = 0; i < n; ++i) {
        const float raw = points[i].mag > kOrigin && p.mag > kOrigin ? angle_between(points[i], p) : 0.0f;
        float h = polar_band(points, n, i, p, raw * damp);
        const float over = std::fabs(raw) - (kPi - kSeam);
        if (over > 0.0f) {
            const float other = (raw > 0.0f ? raw - kTau : raw + kTau) * damp;
            const float o = polar_band(points, n, i, p, other);
            h = std::min(h, h + std::min(1.0f, over / kSeam) * (o - h));
        }
        out[i] = h;
    }
}

float param_value(const Json& values, const std::string& name) {
    if (name.empty() || !values.is_object()) return 0.0f;
    const auto it = values.find(name);
    if (it == values.end()) return 0.0f;
    if (it->is_boolean()) return it->get<bool>() ? 1.0f : 0.0f;
    if (!it->is_number()) return 0.0f;
    const double v = it->get<double>();
    return std::fabs(v) <= double(kBig) ? float(v) : std::isfinite(v) ? float(v > 0 ? kBig : -kBig) : 0.0f;
}

float frac(float v) {
    v -= std::floor(v);
    return v >= 1.0f ? 0.0f : v;
}

std::size_t segments_of(const AnimBlendLayer& layer) { return std::max<std::size_t>(1, layer.marks.size()); }

// The time of a voice at the shared phase of a synced blend.
float synced_time(const AnimBlendLayer& layer, std::size_t i, bool loop) {
    const float duration = layer.voices[i].duration;
    return duration > 0.0f ? anim_blend_clip_phase(layer, i, layer.phase, loop) * duration : 0.0f;
}

float folded(float time, float duration, bool loop) {
    if (duration <= 0.0f || !(time > 0.0f)) return 0.0f;
    if (!loop) return std::min(time, duration);
    const float t = std::fmod(time, duration);
    return std::isfinite(t) ? t : 0.0f;
}

}  // namespace

std::vector<AnimGraphIssue> read_anim_blend(const Json& blend, const std::string& pointer, AnimBlendDef& out) {
    std::vector<AnimGraphIssue> issues;
    out = {};
    auto say = [&](const std::string& p, std::string message, std::string hint) {
        issues.push_back({false, p, std::move(message), std::move(hint), false, 0, false});
    };
    const std::string example =
        "{\"type\": \"1d\", \"x\": \"speed\", \"sync\": true, \"points\": [{\"clip\": \"Idle\", \"at\": 0}, "
        "{\"clip\": \"Run\", \"at\": 4}]}";
    if (!blend.is_object()) {
        say(pointer, "`blend` must be an object, got " + describe_json_value(blend), "Write " + example + ".");
        return issues;
    }
    auto unknown = [&](const Json& object, const std::string& at, const std::vector<std::string>& keys) {
        for (auto it = object.begin(); it != object.end(); ++it)
            if (std::find(keys.begin(), keys.end(), it.key()) == keys.end())
                say(at + "/" + it.key(), "unknown key '" + it.key() + "'", did_you_mean(it.key(), keys));
    };
    unknown(blend, pointer, {"type", "x", "y", "space", "sync", "points"});
    auto text = [&](const char* key) {
        const auto it = blend.find(key);
        return it != blend.end() && it->is_string() ? it->get<std::string>() : std::string();
    };
    const std::string type = text("type");
    if (type != "1d" && type != "2d")
        say(pointer + "/type", "`type` must be \"1d\" or \"2d\"",
            "1d blends along one parameter, 2d over two (x and y).");
    out.twoD = type == "2d" || (type != "1d" && blend.contains("y"));
    out.x = text("x");
    out.y = out.twoD ? text("y") : std::string();
    if (out.x.empty()) say(pointer + "/x", "`x` must name a parameter", "e.g. \"x\": \"speed\".");
    if (out.twoD && out.y.empty())
        say(pointer + "/y", "a 2d blend needs `y`, a parameter name", "e.g. \"y\": \"side\".");
    if (!out.twoD && blend.contains("y"))
        say(pointer + "/y", "a 1d blend has no `y`", "Set \"type\": \"2d\", or remove `y`.");
    if (const auto it = blend.find("space"); it != blend.end()) {
        const std::string space = it->is_string() ? it->get<std::string>() : std::string();
        if (!out.twoD)
            say(pointer + "/space", "`space` is for 2d blends", "Remove it.");
        else if (space != "cartesian" && space != "directional" && space != "grid")
            say(pointer + "/space", "`space` must be \"cartesian\", \"directional\" or \"grid\"",
                did_you_mean(space, std::vector<std::string>{"cartesian", "directional", "grid"}));
        out.directional = space == "directional";
        out.grid = space == "grid";
    }
    if (const auto it = blend.find("sync"); it != blend.end()) {
        if (it->is_boolean())
            out.sync = it->get<bool>();
        else
            say(pointer + "/sync", "`sync` must be true or false, got " + describe_json_value(*it), "");
    }
    const auto points = blend.find("points");
    if (points == blend.end() || !points->is_array() || points->empty()) {
        say(pointer + "/points", "a blend needs `points`, an array of at least one clip", "e.g. " + example + ".");
        return issues;
    }
    if (points->size() > kMaxBlendPoints)
        say(pointer + "/points", std::format("{} points; a blend takes {} at most", points->size(), kMaxBlendPoints),
            "Split it into more states.");
    std::vector<std::size_t> written;  // the index in the file of each point kept
    for (std::size_t i = 0; i < points->size() && i < kMaxBlendPoints; ++i) {
        const Json& j = (*points)[i];
        const std::string at = pointer + "/points/" + std::to_string(i);
        const std::string shape =
            out.twoD ? "{\"clip\": \"Walk\", \"at\": [0, 1.4]}" : "{\"clip\": \"Walk\", \"at\": 1.4}";
        if (!j.is_object()) {
            say(at, "a point is an object, got " + describe_json_value(j), "Write " + shape + ".");
            continue;
        }
        unknown(j, at, {"clip", "at", "speed"});
        AnimBlendPoint point;
        const auto clip = j.find("clip");
        if (clip == j.end() || !clip->is_string() || clip->get<std::string>().empty()) {
            say(at + "/clip", "a point needs `clip`, the name of a clip", "Write " + shape + ".");
            continue;
        }
        point.clip = clip->get<std::string>();
        const auto pos = j.find("at");
        const bool ok =
            pos != j.end() && (out.twoD ? pos->is_array() && pos->size() == 2 && read_position((*pos)[0], point.x) &&
                                              read_position((*pos)[1], point.y)
                                        : read_position(*pos, point.x));
        if (!ok) {
            say(at + "/at",
                out.twoD ? "`at` of a 2d point must be [x, y], two numbers" : "`at` of a 1d point must be a number",
                "Write " + shape + ".");
            continue;
        }
        if (const auto s = j.find("speed"); s != j.end()) {
            const double v = s->is_number() ? s->get<double>() : -1.0;
            if (v >= 0.01 && v <= 100.0)
                point.speed = float(v);
            else
                say(at + "/speed", "`speed` must be a number from 0.01 to 100", "1 plays the clip as authored.");
        }
        out.points.push_back(std::move(point));
        written.push_back(i);
    }
    auto at_of = [&](std::size_t i) { return pointer + "/points/" + std::to_string(written[i]) + "/at"; };
    if (!out.twoD) {
        for (std::size_t i = 1; i < out.points.size(); ++i) {
            if (std::fabs(out.points[i].x - out.points[i - 1].x) <= kSame)
                say(at_of(i), "two points are at the same position", "Each point needs its own `at`.");
            else if (out.points[i].x < out.points[i - 1].x)
                say(at_of(i), "the points are out of order", "Write the points of a 1d blend by ascending `at`.");
        }
        std::stable_sort(out.points.begin(), out.points.end(),
                         [](const AnimBlendPoint& a, const AnimBlendPoint& b) { return a.x < b.x; });
        return issues;
    }
    bool duplicated = false;
    for (std::size_t i = 1; i < out.points.size(); ++i)
        for (std::size_t j = 0; j < i; ++j)
            if (std::fabs(out.points[i].x - out.points[j].x) <= kSame &&
                std::fabs(out.points[i].y - out.points[j].y) <= kSame) {
                say(at_of(i), "two points are at the same position", "Each point needs its own `at`.");
                duplicated = true;
                break;
            }
    if (!duplicated && out.points.size() > 1) {
        const float dx = out.points[1].x - out.points[0].x, dy = out.points[1].y - out.points[0].y;
        const float len = std::sqrt(dx * dx + dy * dy);
        bool line = true;
        for (std::size_t i = 2; line && i < out.points.size(); ++i) {
            const float ex = out.points[i].x - out.points[0].x, ey = out.points[i].y - out.points[0].y;
            line = std::fabs(dx * ey - dy * ex) <= 1.0e-4f * len * std::sqrt(ex * ex + ey * ey);
        }
        if (line)
            say(pointer + "/points", "all the points of this 2d blend are on one line",
                "Use \"type\": \"1d\", or place a point off the line.");
    }
    if (out.grid && !duplicated) {
        const auto missing = [&]() -> std::pair<const AnimBlendPoint*, const AnimBlendPoint*> {
            for (const AnimBlendPoint& column : out.points)
                for (const AnimBlendPoint& row : out.points)
                    if (std::none_of(out.points.begin(), out.points.end(), [&](const AnimBlendPoint& p) {
                            return std::fabs(p.x - column.x) <= kSame && std::fabs(p.y - row.y) <= kSame;
                        }))
                        return {&column, &row};
            return {nullptr, nullptr};
        }();
        if (missing.first)
            say(pointer + "/points",
                std::format("`space`: \"grid\" needs a point at every crossing of its columns and rows: there is none "
                            "at [{:g}, {:g}]",
                            missing.first->x, missing.second->y),
                "Add it, or use \"space\": \"cartesian\", which takes points anywhere.");
    }
    return issues;
}

void anim_blend_weights(const AnimBlendDef& def, float x, float y, float* out) {
    const std::size_t n = std::min(def.points.size(), kMaxBlendPoints);
    if (n == 0) return;
    if (!std::isfinite(x)) x = 0.0f;
    if (!std::isfinite(y)) y = 0.0f;
    for (std::size_t i = 0; i < n; ++i) out[i] = 0.0f;
    if (n == 1) {
        out[0] = 1.0f;
        return;
    }
    if (!def.twoD) {
        if (x <= def.points[0].x) {
            out[0] = 1.0f;
            return;
        }
        for (std::size_t i = 0; i + 1 < n; ++i) {
            const float a = def.points[i].x, b = def.points[i + 1].x;
            if (x >= b) continue;
            const float t = b - a > 0.0f ? (x - a) / (b - a) : 1.0f;
            out[i] = 1.0f - t;
            out[i + 1] = t;
            return;
        }
        out[n - 1] = 1.0f;
        return;
    }
    if (def.grid) {
        grid_cells(def, x, y, out);  // sums to 1 on a full grid; a broken one falls to the floor below
    } else if (def.directional)
        directional_bands(def, x, y, out);
    else
        cartesian_bands(def, x, y, out);
    float sum = 0.0f;
    for (std::size_t i = 0; i < n; ++i) sum += out[i];
    // Directional points that leave a side of the circle empty give bands that all vanish there: the near points fill in.
    constexpr float kFloor = 0.1f;
    if (sum < kFloor) {
        float total = 0.0f;
        auto nearness = [&](std::size_t i) {
            const float dx = x - def.points[i].x, dy = y - def.points[i].y;
            return 1.0f / (dx * dx + dy * dy + 1.0e-6f);
        };
        for (std::size_t i = 0; i < n; ++i) total += nearness(i);
        for (std::size_t i = 0; total > 0.0f && i < n; ++i) out[i] += (kFloor - sum) * (nearness(i) / total);
        sum = 0.0f;
        for (std::size_t i = 0; i < n; ++i) sum += out[i];
    }
    if (sum > 0.0f)
        for (std::size_t i = 0; i < n; ++i) out[i] /= sum;
    else
        out[0] = 1.0f;
}

void anim_sync_track(const std::vector<std::vector<AnimPhaseMark>>& clips, std::vector<std::string>& names,
                     std::vector<float>& at, std::vector<float>& len) {
    names.clear();
    std::vector<std::string> common;
    bool first = true;
    for (const std::vector<AnimPhaseMark>& marks : clips) {
        if (marks.empty()) continue;
        auto has = [&](const std::string& name) {
            return std::any_of(marks.begin(), marks.end(), [&](const AnimPhaseMark& m) { return m.name == name; });
        };
        if (first) {
            for (const AnimPhaseMark& m : marks) common.push_back(m.name);
            first = false;
        } else {
            std::erase_if(common, [&](const std::string& name) { return !has(name); });
        }
    }
    auto shared = [&](const std::vector<AnimPhaseMark>& marks) {
        std::vector<AnimPhaseMark> kept;
        for (const AnimPhaseMark& m : marks)
            if (std::find(common.begin(), common.end(), m.name) != common.end()) kept.push_back(m);
        return kept;
    };
    for (const std::vector<AnimPhaseMark>& marks : clips)
        if (!marks.empty()) {
            for (const AnimPhaseMark& m : shared(marks)) names.push_back(m.name);
            break;
        }
    const std::size_t k = std::max<std::size_t>(1, names.size());
    at.assign(clips.size() * k, 0.0f);
    len.assign(clips.size() * k, 1.0f / float(k));
    for (std::size_t i = 0; i < clips.size(); ++i) {
        for (std::size_t s = 0; s < k; ++s) at[i * k + s] = float(s) / float(k);
        if (names.empty()) continue;
        const std::vector<AnimPhaseMark> mine = shared(clips[i]);
        if (mine.size() != k) continue;
        for (std::size_t turn = 0; turn < k; ++turn) {
            bool same = true;
            for (std::size_t s = 0; same && s < k; ++s) same = mine[(turn + s) % k].name == names[s];
            if (!same) continue;
            float total = 0.0f;
            bool apart = true;  // two marks at one moment make no segment: that clip keeps equal parts
            for (std::size_t s = 0; k > 1 && s < k; ++s) {
                const float part = frac(mine[(turn + s + 1) % k].phase - mine[(turn + s) % k].phase);
                apart = apart && part > 1.0e-4f;
                total += part;
            }
            if (k > 1 && (!apart || std::fabs(total - 1.0f) > 1.0e-3f)) break;
            for (std::size_t s = 0; s < k; ++s) {
                at[i * k + s] = mine[(turn + s) % k].phase;
                len[i * k + s] = k == 1 ? 1.0f : frac(mine[(turn + s + 1) % k].phase - mine[(turn + s) % k].phase);
            }
            break;
        }
    }
}

bool anim_blend_update(AnimBlendLayer& layer, const Json& values) {
    const AnimBlendDef& def = *layer.def;
    float weights[kMaxBlendPoints] = {};
    const std::size_t n = std::min({layer.voices.size(), def.points.size(), kMaxBlendPoints});
    anim_blend_weights(def, param_value(values, def.x), param_value(values, def.y), weights);
    bool changed = false;
    for (std::size_t i = 0; i < n; ++i) {
        changed = changed || layer.voices[i].weight != weights[i];
        layer.voices[i].weight = weights[i];
    }
    // The dominant clip is the one that weighs most over all its points, and it plays at its heaviest point. On a tie,
    // the first one written.
    std::size_t dominant = 0;
    float most = -1.0f;
    for (std::size_t i = 0; i < n; ++i) {
        const int clip = layer.voices[i].clip;
        float total = 0.0f;
        std::size_t heaviest = i;
        for (std::size_t j = 0; j < n; ++j) {
            if (layer.voices[j].clip != clip) continue;
            if (j < i) {  // counted at its first point
                total = -1.0f;
                break;
            }
            total += weights[j];
            if (weights[j] > weights[heaviest]) heaviest = j;
        }
        if (total > most) {
            most = total;
            dominant = heaviest;
        }
    }
    layer.dominant = int(dominant);
    return changed;
}

float anim_blend_clip_phase(const AnimBlendLayer& layer, std::size_t i, double phase, bool loop) {
    if (!loop) return float(std::clamp(phase, 0.0, 1.0));  // markers describe a cycle
    const std::size_t k = segments_of(layer);
    const double pos = std::clamp(phase, 0.0, 1.0) * double(k);
    const std::size_t s = std::min(k - 1, std::size_t(pos));
    const float f = float(pos - double(s));
    const float at = frac(layer.markAt[i * k + s] + f * layer.markLen[i * k + s]);
    return at > 1.0f - 1.0e-6f ? 0.0f : at;  // the end of a cycle is its start, not a rounding error before it
}

double anim_blend_shared_phase(const AnimBlendLayer& layer, std::size_t i, float clipPhase, bool loop) {
    if (!loop) return double(std::clamp(clipPhase, 0.0f, 1.0f));
    const std::size_t k = segments_of(layer);
    for (std::size_t s = 0; s < k; ++s) {
        const float len = layer.markLen[i * k + s];
        const float d = frac(clipPhase - layer.markAt[i * k + s]);
        if (d < len) return (double(s) + double(d / len)) / double(k);
    }
    return 0.0;
}

void anim_blend_place(AnimBlendLayer& layer, double phase, bool loop) {
    layer.phase = loop ? phase - std::floor(phase) : std::clamp(phase, 0.0, 1.0);
    for (std::size_t i = 0; i < layer.voices.size(); ++i) {
        AnimBlendVoice& v = layer.voices[i];
        v.time =
            layer.def->sync ? synced_time(layer, i, loop) : folded(float(layer.phase) * v.duration, v.duration, loop);
        v.from = v.time;
        v.moved = 0.0f;
    }
}

void anim_blend_seek(AnimBlendLayer& layer, float time, bool loop) {
    if (layer.voices.empty()) return;
    const std::size_t d = std::min(std::size_t(layer.dominant), layer.voices.size() - 1);
    const float duration = layer.voices[d].duration;
    const float clipPhase = duration > 0.0f ? folded(time, duration, loop) / duration : 0.0f;
    if (layer.def->sync) {
        anim_blend_place(layer, anim_blend_shared_phase(layer, d, clipPhase, loop), loop);
    } else {
        layer.phase = double(clipPhase);
        for (AnimBlendVoice& v : layer.voices) {
            v.time = v.from = folded(time, v.duration, loop);
            v.moved = 0.0f;
        }
    }
}

bool anim_blend_advance(AnimBlendLayer& layer, float step, bool loop, double* cycled) {
    if (cycled) *cycled = 0.0;
    if (layer.voices.empty()) return false;
    const std::size_t d = std::min(std::size_t(layer.dominant), layer.voices.size() - 1);
    const bool backwards = step < 0.0f && loop;
    if (!backwards) step = std::max(0.0f, step);
    for (AnimBlendVoice& v : layer.voices) v.from = v.time;
    if (!layer.def->sync) {
        for (std::size_t i = 0; i < layer.voices.size(); ++i) {
            AnimBlendVoice& v = layer.voices[i];
            const float moved = step * layer.def->points[i].speed;
            const float at = v.from + moved;
            v.time = backwards && at < 0.0f && v.duration > 0.0f
                         ? folded(v.duration + std::fmod(at, v.duration), v.duration, loop)
                         : folded(at, v.duration, loop);
            v.moved = loop ? (v.duration > 0.0f ? moved : 0.0f) : v.time - v.from;
        }
        const AnimBlendVoice& v = layer.voices[d];
        if (cycled && v.duration > 0.0f) *cycled = double(v.moved) / double(v.duration);
        layer.phase = v.duration > 0.0f ? double(v.time / v.duration) : 0.0;
        return !loop && v.time >= v.duration;
    }
    const std::size_t k = segments_of(layer);
    const double before = layer.phase;
    double pos = std::clamp(layer.phase, 0.0, 1.0) * double(k);
    std::size_t s = std::min(k - 1, std::size_t(pos));
    double f = pos - double(s);
    double left = std::fabs(double(step));
    int wraps = 0;
    // A segment lasts what its clips make of it at their weights, so the cycle lasts the weighted cycle and feet do not slide.
    for (std::size_t guard = 0; left > 0.0 && guard < 1000 * k; ++guard) {
        double lasts = 0.0;
        for (std::size_t i = 0; i < layer.voices.size(); ++i) {
            const AnimBlendVoice& v = layer.voices[i];
            const double part = loop ? double(layer.markLen[i * k + s]) : 1.0 / double(k);
            lasts += double(v.weight) * part * double(v.duration) / double(layer.def->points[i].speed);
        }
        const double rest = (backwards ? f : 1.0 - f) * lasts;
        if (left < rest) {
            f += (backwards ? -left : left) / lasts;
            break;
        }
        left -= rest;
        if (backwards) {
            f = 1.0;
            if (s > 0) {
                --s;
                continue;
            }
            s = k - 1;
            --wraps;
        } else {
            f = 0.0;
            if (++s < k) continue;
            if (!loop) {
                s = k - 1;
                f = 1.0;
                break;
            }
            s = 0;
            ++wraps;
        }
        if (lasts <= 0.0 && k == 1) break;  // no length at all: nothing moves
    }
    layer.phase = (double(s) + f) / double(k);
    if (loop && layer.phase >= 1.0) {
        layer.phase = 0.0;
        if (backwards) ++wraps;  // the end of one cycle is the start of the next
    }
    const double travelled = double(wraps) + layer.phase - before;
    if (cycled) *cycled = travelled;
    const double gone = std::max(0.0, backwards ? -travelled : travelled);
    const double cycles = std::floor(gone);
    for (std::size_t i = 0; i < layer.voices.size(); ++i) {
        AnimBlendVoice& v = layer.voices[i];
        v.time = synced_time(layer, i, loop);
        if (!loop || v.duration <= 0.0f) {
            v.moved = v.time - v.from;
            continue;
        }
        float part = backwards ? v.from - v.time : v.time - v.from;  // how far it went within its last cycle
        if (part < 0.0f) part += v.duration;
        // A rounding error around a whole number of cycles is not one more cycle.
        if (gone - cycles < 0.5 && part > v.duration * 0.999f) part = 0.0f;
        v.moved = float(cycles) * v.duration + part;
        if (backwards) v.moved = -v.moved;
    }
    return !loop && layer.phase >= 1.0;
}

}  // namespace fa
