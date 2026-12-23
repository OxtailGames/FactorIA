// anim.exposure: ONE picture of a 2D or 3D clip over time, like a long-exposure photograph of the motion: ghosted poses that
// fade with age, joint trails coloured by time, the skeleton, and where each foot is planted and how far it slid. It also returns
// the numbers a picture hides: slides per planted foot, pops (a joint that jumps between two samples) and joints past their
// limits. The drawing is CPU only (no renderer, no window), so the same input gives the same PNG bytes and numbers.
#include <algorithm>
#include <array>
#include <cmath>
#include <format>
#include <map>
#include <set>

#include "anim_view_internal.h"
#include "authoring_internal.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/scene/anim3d.h"
#include "fa/scene/anim3d_clean.h"
#include "fa/scene/animation.h"
#include "fa/scene/bones2d.h"

namespace fa {

using namespace anim_internal;

namespace {

constexpr int kMaxSamples = 600;  // poses of one exposure
constexpr int kMaxGhosts = 12;    // ghosted poses drawn under the solid one
constexpr int kMaxExposureSide = 4096;
constexpr std::size_t kMaxNotes = 10;  // notes returned, then "and N more"
constexpr int kMaxListed = 50;         // pops and limit entries returned (the count of all is returned too)
constexpr double kPopFactor = 5.0;     // a step this many times the joint's typical (mean) step is a pop ...
constexpr double kPopFloor = 0.02;     // ... when it is also this fraction of the whole motion's extent

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

struct P {
    double x = 0, y = 0;
};
double dist(P a, P b) { return std::hypot(a.x - b.x, a.y - b.y); }

struct Rgb {
    std::uint8_t r, g, b;
};

// The colour of time u in 0..1: blue, cyan, green, yellow, red.
Rgb time_color(double u) {
    u = std::clamp(u, 0.0, 1.0);
    static const std::array<std::array<int, 3>, 5> stops{
        {{40, 80, 230}, {0, 190, 220}, {40, 190, 70}, {235, 200, 20}, {225, 40, 40}}};
    const double f = u * 4.0;
    const int i = std::min(3, int(f));
    const double k = f - i;
    auto mix = [&](int c) {
        return std::uint8_t(std::lround(stops[std::size_t(i)][std::size_t(c)] * (1 - k) +
                                        stops[std::size_t(i + 1)][std::size_t(c)] * k));
    };
    return {mix(0), mix(1), mix(2)};
}

// A 5x7 font: digits, '.', '-', 's', '#'. Rows top to bottom, 5 bits each (bit 4 = leftmost).
const std::uint8_t* glyph(char c) {
    static const std::map<char, std::array<std::uint8_t, 7>> font{
        {'0', {14, 17, 19, 21, 25, 17, 14}}, {'1', {4, 12, 4, 4, 4, 4, 14}},     {'2', {14, 17, 1, 2, 4, 8, 31}},
        {'3', {30, 1, 1, 14, 1, 1, 30}},     {'4', {2, 6, 10, 18, 31, 2, 2}},    {'5', {31, 16, 30, 1, 1, 17, 14}},
        {'6', {6, 8, 16, 30, 17, 17, 14}},   {'7', {31, 1, 2, 4, 8, 8, 8}},      {'8', {14, 17, 17, 14, 17, 17, 14}},
        {'9', {14, 17, 17, 15, 1, 2, 12}},   {'.', {0, 0, 0, 0, 0, 12, 12}},     {'-', {0, 0, 0, 31, 0, 0, 0}},
        {'s', {0, 0, 15, 16, 14, 1, 30}},    {'#', {10, 10, 31, 10, 31, 10, 10}}};
    auto it = font.find(c);
    return it == font.end() ? nullptr : it->second.data();
}

class Canvas {
public:
    Canvas(int w, int h, Rgb bg) : w_(w), h_(h), px_(std::size_t(w) * std::size_t(h) * 4) {
        for (std::size_t i = 0; i < px_.size(); i += 4) {
            px_[i] = bg.r;
            px_[i + 1] = bg.g;
            px_[i + 2] = bg.b;
            px_[i + 3] = 255;
        }
    }
    void blend(int x, int y, Rgb c, double alpha) {
        if (x < 0 || y < 0 || x >= w_ || y >= h_) return;
        const int a = int(std::lround(std::clamp(alpha, 0.0, 1.0) * 255.0));
        std::uint8_t* p = &px_[(std::size_t(y) * std::size_t(w_) + std::size_t(x)) * 4];
        p[0] = std::uint8_t((p[0] * (255 - a) + c.r * a + 127) / 255);
        p[1] = std::uint8_t((p[1] * (255 - a) + c.g * a + 127) / 255);
        p[2] = std::uint8_t((p[2] * (255 - a) + c.b * a + 127) / 255);
    }
    void disc(double cx, double cy, double r, Rgb c, double alpha) {
        const int x0 = int(std::floor(cx - r)), x1 = int(std::ceil(cx + r)), y0 = int(std::floor(cy - r)),
                  y1 = int(std::ceil(cy + r));
        for (int y = y0; y <= y1; ++y)
            for (int x = x0; x <= x1; ++x)
                if ((x - cx) * (x - cx) + (y - cy) * (y - cy) <= r * r + 0.25) blend(x, y, c, alpha);
    }
    void ring(double cx, double cy, double r, Rgb c, double alpha) {
        const int x0 = int(std::floor(cx - r - 1)), x1 = int(std::ceil(cx + r + 1)), y0 = int(std::floor(cy - r - 1)),
                  y1 = int(std::ceil(cy + r + 1));
        for (int y = y0; y <= y1; ++y)
            for (int x = x0; x <= x1; ++x) {
                const double d = std::hypot(x - cx, y - cy);
                if (std::fabs(d - r) <= 0.9) blend(x, y, c, alpha);
            }
    }
    // A line of width 2*radius+1, stamped along its length, in one colour (so overlapping stamps do not darken it).
    void line(double x0, double y0, double x1, double y1, double radius, Rgb c, double alpha) {
        const double len = std::hypot(x1 - x0, y1 - y0);
        const int n = std::max(1, int(std::ceil(len * 2.0)));
        std::set<std::pair<int, int>> done;
        const int r = int(std::ceil(radius));
        for (int i = 0; i <= n; ++i) {
            const double x = x0 + (x1 - x0) * i / n, y = y0 + (y1 - y0) * i / n;
            for (int dy = -r; dy <= r; ++dy)
                for (int dx = -r; dx <= r; ++dx) {
                    const int px = int(std::lround(x)) + dx, py = int(std::lround(y)) + dy;
                    if (dx * dx + dy * dy <= radius * radius + 0.5 && done.insert({px, py}).second)
                        blend(px, py, c, alpha);
                }
        }
    }
    void text(int x, int y, const std::string& s, int k, Rgb c) {
        for (char ch : s) {
            if (const std::uint8_t* g = glyph(ch))
                for (int row = 0; row < 7; ++row)
                    for (int col = 0; col < 5; ++col)
                        if (g[row] & (1 << (4 - col)))
                            for (int j = 0; j < k; ++j)
                                for (int i = 0; i < k; ++i) blend(x + col * k + i, y + row * k + j, c, 1.0);
            x += 6 * k;
        }
    }
    Image image() const {
        Image img;
        img.width = w_;
        img.height = h_;
        img.rgba = px_;
        return img;
    }
    int width() const { return w_; }
    int height() const { return h_; }

private:
    int w_, h_;
    std::vector<std::uint8_t> px_;
};

// The motion both kinds of clip are reduced to: points (joints) with a parent, sampled at times, projected to a plane (+Y up).
struct Motion {
    std::vector<std::string> names;
    std::vector<int> parent;  // index of the point this one hangs from, -1 = none
    std::vector<double> times;
    std::vector<std::vector<P>> pos;  // [sample][point]
};

// A stretch where a foot is planted, as drawn: where it started, where it ended and how far it slid.
struct DrawnContact {
    std::string bone;
    P from, to;
    double slide = 0, ratio = 0;
    bool known = true;
};

struct Layers {
    bool ghosts = false, trails = false, skeleton = false, contacts = false;
};

Layers parse_mode(const Json& a) {
    Layers l;
    const std::string text = a.contains("mode") && a["mode"].is_string() ? a["mode"].get<std::string>() : "all";
    const std::vector<std::string> valid{"all", "ghosts", "trails", "skeleton", "contacts"};
    bool any = false;
    for (const std::string& part : split(text, ',')) {
        const std::string m = to_lower(trim(part));
        if (m.empty()) continue;
        if (m == "all")
            l = {true, true, true, true};
        else if (m == "ghosts")
            l.ghosts = true;
        else if (m == "trails")
            l.trails = true;
        else if (m == "skeleton")
            l.skeleton = true;
        else if (m == "contacts")
            l.contacts = true;
        else
            throw CommandError(
                "invalid_argument", std::format("/mode: '{}' is not a layer. {}", m, did_you_mean(m, valid)),
                "Use \"all\" (the default) or a comma-separated list of: ghosts, trails, skeleton, contacts.");
        any = true;
    }
    if (!any) l = {true, true, true, true};
    return l;
}

struct Bounds {
    double x0 = 1e300, y0 = 1e300, x1 = -1e300, y1 = -1e300;
    void add(P p) {
        x0 = std::min(x0, p.x);
        y0 = std::min(y0, p.y);
        x1 = std::max(x1, p.x);
        y1 = std::max(y1, p.y);
    }
};

std::string seconds_text(double t) { return std::format("{:.2f}s", t); }

Image draw_exposure(const Motion& m, const std::vector<DrawnContact>& contacts, const Layers& layers, int width,
                    double from, double to) {
    Bounds b;
    for (const auto& frame : m.pos)
        for (P p : frame) b.add(p);
    for (const DrawnContact& c : contacts) {
        b.add(c.from);
        b.add(c.to);
    }
    const double bw = std::max(b.x1 - b.x0, 1e-3), bh = std::max(b.y1 - b.y0, 1e-3);
    constexpr int margin = 40, legendH = 34;
    const double scale = std::min((width - 2.0 * margin) / bw, (kMaxExposureSide - 2.0 * margin - legendH) / bh);
    const int height = std::clamp(int(std::ceil(bh * scale)) + 2 * margin + legendH, 160, kMaxExposureSide);
    Canvas cv(width, height, {245, 245, 245});
    auto sx = [&](P p) { return margin + (p.x - b.x0) * scale; };
    auto sy = [&](P p) { return margin + (b.y1 - p.y) * scale; };
    const std::size_t n = m.pos.size();
    const Rgb ink{30, 30, 40};
    auto skeleton_at = [&](std::size_t s, double alpha, double radius, double dot) {
        for (std::size_t j = 0; j < m.names.size(); ++j) {
            if (m.parent[j] >= 0) {
                const P a = m.pos[s][std::size_t(m.parent[j])], c = m.pos[s][j];
                cv.line(sx(a), sy(a), sx(c), sy(c), radius, ink, alpha);
            }
        }
        for (std::size_t j = 0; j < m.names.size(); ++j) cv.disc(sx(m.pos[s][j]), sy(m.pos[s][j]), dot, ink, alpha);
    };
    if (layers.ghosts && n > 1) {
        const std::size_t stride = (n - 1 + kMaxGhosts - 1) / kMaxGhosts;
        for (std::size_t s = 0; s + 1 < n; s += stride) {
            const double age = double(s) / double(n - 1);  // 0 = oldest
            skeleton_at(s, 0.10 + 0.40 * age, 0.5, 1.5);
        }
    }
    if (layers.trails)
        for (std::size_t j = 0; j < m.names.size(); ++j)
            for (std::size_t s = 1; s < n; ++s) {
                const double u = (double(s) - 0.5) / double(std::max<std::size_t>(1, n - 1));
                const P a = m.pos[s - 1][j], c = m.pos[s][j];
                cv.line(sx(a), sy(a), sx(c), sy(c), 1.0, time_color(u), 1.0);
            }
    if (layers.contacts)
        for (const DrawnContact& c : contacts) {
            if (!c.known) continue;
            const Rgb col = c.ratio >= kSlideWarning ? Rgb{210, 30, 120} : Rgb{20, 140, 90};
            cv.line(sx(c.from), sy(c.from), sx(c.to), sy(c.to), 0.5, col, 0.8);
            cv.ring(sx(c.from), sy(c.from), 7, col, 1.0);
            cv.disc(sx(c.to), sy(c.to), 3, col, 1.0);
            cv.text(int(sx(c.from)) + 10, int(sy(c.from)) + 6, std::format("{:.2f}", c.slide), 2, col);
        }
    if (layers.skeleton || layers.ghosts) {
        if (layers.skeleton) skeleton_at(n - 1, 1.0, 1.0, 3.0);
    }
    // The legend: time from `from` (blue) to `to` (red).
    const int lx0 = margin, lx1 = width - margin, ly = height - legendH + 6;
    for (int x = lx0; x < lx1; ++x) {
        const Rgb c = time_color(double(x - lx0) / std::max(1, lx1 - lx0 - 1));
        for (int y = ly; y < ly + 8; ++y) cv.blend(x, y, c, 1.0);
    }
    cv.text(lx0, ly + 12, seconds_text(from), 2, ink);
    const std::string end = seconds_text(to);
    cv.text(lx1 - int(end.size()) * 12 + 2, ly + 12, end, 2, ink);
    return cv.image();
}

struct Pop {
    std::string joint;
    double t = 0, distance = 0, typical = 0;
};

std::vector<Pop> find_pops(const Motion& m) {
    Bounds b;
    for (const auto& frame : m.pos)
        for (P p : frame) b.add(p);
    const double floorStep = kPopFloor * std::hypot(b.x1 - b.x0, b.y1 - b.y0);
    std::vector<Pop> out;
    for (std::size_t j = 0; j < m.names.size(); ++j) {
        std::vector<double> steps;
        for (std::size_t s = 1; s < m.pos.size(); ++s) steps.push_back(dist(m.pos[s - 1][j], m.pos[s][j]));
        if (steps.size() < 2) continue;
        double typical = 0;
        for (double d : steps) typical += d;
        typical /= double(steps.size());
        const double limit = std::max(kPopFactor * typical, floorStep);
        for (std::size_t s = 0; s < steps.size(); ++s)
            if (steps[s] > limit) out.push_back({m.names[j], m.times[s + 1], steps[s], typical});
    }
    std::sort(out.begin(), out.end(),
              [](const Pop& a, const Pop& c) { return a.t != c.t ? a.t < c.t : a.joint < c.joint; });
    return out;
}

struct LimitHit {
    std::string joint, axis;
    double t = 0, by = 0, value = 0, lo = 0, hi = 0;
};

// The sample times of from..to every `step`, plus `to` itself. Errors before any work.
std::vector<double> sample_times(const Json& a, double duration) {
    const double from = a.value("from", 0.0), to = a.value("to", duration);
    if (!(from >= 0))
        throw CommandError("invalid_argument", std::format("/from: {} is negative.", from),
                           "Seconds from the start of the clip.");
    if (!(to <= duration + 1e-9))
        throw CommandError("invalid_argument",
                           std::format("/to: {} is past the end of the clip ({} s).", to, round3(duration)),
                           std::format("Use a `to` of at most {}.", round3(duration)));
    if (!(from < to))
        throw CommandError("invalid_argument", std::format("/from {} must be below /to {}.", from, to),
                           "Pick a window inside the clip, e.g. from 0 to its duration.");
    const double step = a.contains("step") ? a.value("step", 0.0) : (to - from) / 24.0;
    if (!(step > 0))
        throw CommandError("invalid_argument", std::format("/step: {} must be above 0 seconds.", step),
                           "Time between two poses, e.g. 0.05. Omit it for 25 poses (24 equal steps) over the window.");
    // The poses on the step grid, plus `to` itself when the grid stops short of it (that last one counts toward the cap too).
    const double grid = std::floor((to - from) / step + 1e-9) + 1;
    const double count = grid + (to - (from + (grid - 1) * step) > 1e-6 ? 1 : 0);
    if (count > kMaxSamples)
        throw CommandError("invalid_argument",
                           std::format("step {} over {} s would take {} poses, over the cap of {}.", step,
                                       round3(to - from), count, kMaxSamples),
                           std::format("Raise `step` to at least {} or narrow from/to.",
                                       round3((to - from) / (kMaxSamples - 1) + 0.0005)));
    std::vector<double> t;
    for (int i = 0; i < int(grid); ++i) t.push_back(from + i * step);
    if (to - t.back() > 1e-6)
        t.push_back(to);
    else
        t.back() = to;
    return t;
}

Json pops_json(const std::vector<Pop>& pops) {
    Json arr = Json::array();
    for (const Pop& p : pops) {
        if (int(arr.size()) >= kMaxListed) break;
        arr.push_back(Json::object({{"joint", p.joint},
                                    {"t", round3(p.t)},
                                    {"distance", round3(p.distance)},
                                    {"typicalStep", round3(p.typical)}}));
    }
    return arr;
}

// The worst kMaxListed limit hits, the largest overshoot (`by`) first, then the earlier moment and the joint name.
Json limits_json(std::vector<LimitHit> hits) {
    std::sort(hits.begin(), hits.end(), [](const LimitHit& a, const LimitHit& b) {
        if (a.by != b.by) return a.by > b.by;
        return a.t != b.t ? a.t < b.t : a.joint < b.joint;
    });
    Json arr = Json::array();
    for (const LimitHit& h : hits) {
        if (int(arr.size()) >= kMaxListed) break;
        Json j = Json::object({{"joint", h.joint},
                               {"t", round3(h.t)},
                               {"by", round3(h.by)},
                               {"value", round3(h.value)},
                               {"min", round3(h.lo)},
                               {"max", round3(h.hi)}});
        if (!h.axis.empty()) j["axis"] = h.axis;
        arr.push_back(j);
    }
    return arr;
}

double wrap_deg(double d) {
    d = std::fmod(d, 360.0);
    if (d > 180) d -= 360;
    if (d < -180) d += 360;
    return d;
}

// ------------------------------------------------------------------------------------------------------------------ 2D --
struct Result2D {
    Motion motion;
    std::vector<LimitHit> limits;
};

Result2D expose_2d(Engine::Impl& I, Entity root, const std::string& name, const ClipAsset& clip,
                   const std::vector<double>& times) {
    World& w = I.world;
    std::vector<Entity> sub;
    collect_subtree(w, root, sub);
    std::vector<Entity> bones;
    for (Entity e : sub)
        if (w.has<Bone2D>(e)) bones.push_back(e);
    // Points: a Bone2D entity's origin (and the tip of a bone with no child bone), or else every part a track drives.
    struct Point {
        Entity e;
        bool tip;
        int parent;
        std::string name;
    };
    std::vector<Point> points;
    std::map<std::uint64_t, int> originOf;
    auto label = [&](Entity e) {
        const std::string p = part_path(w, root, e);
        return p.empty() ? w.id_of(root) : p;
    };
    if (!bones.empty()) {
        std::set<std::uint64_t> hasChildBone;
        auto bone_parent = [&](Entity e) {
            for (Entity c = w.parent(e); c != kNullEntity; c = w.parent(c))
                if (w.has<Bone2D>(c)) return c;
            return kNullEntity;
        };
        for (Entity e : bones)
            if (Entity pb = bone_parent(e); pb != kNullEntity) hasChildBone.insert(pb.bits());
        for (Entity e : bones) {
            Entity pb = bone_parent(e);
            const auto po = pb == kNullEntity ? originOf.end() : originOf.find(pb.bits());
            const int parent = po == originOf.end()
                                   ? -1
                                   : po->second;  // a parent bone outside the subtree is no point of this picture
            originOf[e.bits()] = int(points.size());
            points.push_back({e, false, parent, label(e)});
        }
        for (Entity e : bones)
            if (!hasChildBone.count(e.bits())) points.push_back({e, true, originOf[e.bits()], label(e) + "/tip"});
    } else {
        std::set<std::uint64_t> seen;
        std::vector<Entity> driven;
        for (const ClipTrack& tr : clip.tracks)
            if (auto part = resolve_clip_path(w, root, tr.path); part.ok() && seen.insert(part->bits()).second)
                driven.push_back(*part);
        // In the subtree's order (a parent before its children), so a part finds the point of the part above it.
        std::vector<Entity> ordered;
        for (Entity e : sub)
            if (seen.count(e.bits())) ordered.push_back(e);
        driven = std::move(ordered);
        for (Entity e : driven) {
            int parent = -1;
            for (Entity c = w.parent(e); c != kNullEntity && parent < 0; c = w.parent(c))
                if (auto it = originOf.find(c.bits()); it != originOf.end()) parent = it->second;
            originOf[e.bits()] = int(points.size());
            points.push_back({e, false, parent, label(e)});
        }
    }
    if (points.empty())
        throw CommandError(
            "invalid_argument",
            std::format("anim.exposure: '{}' has no Bone2D and the clip drives none of its parts.", w.id_of(root)),
            "Add bones (bones.create) or a clip track for the parts to follow (anim.add_track).");
    Result2D out;
    for (const Point& p : points) {
        out.motion.names.push_back(p.name);
        out.motion.parent.push_back(p.parent);
    }
    std::map<std::string, LimitHit> worst;
    for (double t : times) {
        pose_entity(w, root, name, float(t));
        out.motion.times.push_back(t);
        std::vector<P> frame;
        for (const Point& p : points) {
            if (p.tip) {
                const BoneSegment seg = bone_world_segment(w, p.e);
                frame.push_back({seg.tip.x, seg.tip.y});
            } else {
                const Vec3 v = w.world_position(p.e);
                frame.push_back({v.x, v.y});
            }
        }
        out.motion.pos.push_back(std::move(frame));
        for (Entity e : bones) {
            const Bone2D* bone = w.get<Bone2D>(e);
            const Transform* tf = w.get<Transform>(e);
            if (!bone || !tf || bone->maxAngle - bone->minAngle >= 360.0f) continue;
            const double z = tf->rotation.z, clamped = bone_clamp_angle(*bone, tf->rotation.z);
            const double by = std::fabs(wrap_deg(z - clamped));
            if (by <= 0.01) continue;
            LimitHit& h = worst[label(e)];
            if (by > h.by) h = {label(e), "z", t, by, z, bone->minAngle, bone->maxAngle};
        }
    }
    for (auto& [k, h] : worst) out.limits.push_back(h);
    std::sort(out.limits.begin(), out.limits.end(),
              [](const LimitHit& a, const LimitHit& b) { return a.t != b.t ? a.t < b.t : a.joint < b.joint; });
    return out;
}

// ------------------------------------------------------------------------------------------------------------------ 3D --
struct Result3D {
    Motion motion;
    std::vector<DrawnContact> contacts;
    Json feet = Json::array();
    std::vector<LimitHit> limits;
};

Result3D expose_3d(const Anim3DClip& clip, const Rig3D& rig, const std::vector<double>& times, bool front,
                   const Json& limitsArg, std::vector<std::string>& notes) {
    const SkeletonAsset& sk = *rig.skeleton;
    const Anim3DBinding bind = bind_anim3d(clip, sk);
    auto frame_at = [&](double t) {
        Pose pose = rig.rest;
        const float tc = t > clip.duration ? float(t - clip.duration) : float(t);
        sample_anim3d(clip, bind, sk, tc, pose);
        return pose_frame(sk, pose);
    };
    // The ground moves under a character that walks in place at `groundSpeed` (against its groundHeading), so a planted foot
    // stays put in the picture, which is how the clip's foot skate is measured too.
    const Vec3 travel = anim3d_ground_direction(clip);
    const double vx = double(travel.x) * double(clip.groundSpeed), vz = double(travel.z) * double(clip.groundSpeed);
    auto project = [&](Vec3 p, double t) {
        const double x = double(p.x) + vx * t, z = double(p.z) + vz * t;
        return P{front ? x : z, double(p.y)};
    };
    Result3D out;
    std::vector<int> nodes = rig.bones, pointOfNode(std::size_t(rig.node_count()), -1);
    for (std::size_t i = 0; i < nodes.size(); ++i) pointOfNode[std::size_t(nodes[i])] = int(i);
    for (int n : nodes) {
        out.motion.names.push_back(rig.node(n).name);
        int parent = -1;
        for (int p = rig.node(n).parent; p >= 0 && parent < 0; p = rig.node(p).parent)
            parent = pointOfNode[std::size_t(p)];
        out.motion.parent.push_back(parent);
    }
    for (double t : times) {
        const PoseFrame f = frame_at(t);
        std::vector<P> frame;
        for (int n : nodes) frame.push_back(project(f.pos[std::size_t(n)], t));
        out.motion.times.push_back(t);
        out.motion.pos.push_back(std::move(frame));
    }
    // Feet: the clip's contacts, measured like anim.check's foot_skate.
    const FootSkateReport skate = foot_skate(clip, rig);
    const double from = times.front(), to = times.back();
    for (std::size_t i = 0; i < skate.feet.size() && i < clip.contacts.size(); ++i) {
        const FootSkateReport::Foot& f = skate.feet[i];
        const Anim3DContact& c = clip.contacts[i];
        const bool wraps = c.from > c.to;
        if (!wraps && (c.to < from || c.from > to)) continue;
        Json j = Json::object({{"bone", f.bone}, {"from", round3(c.from)}, {"to", round3(c.to)}, {"known", f.known}});
        DrawnContact dc;
        dc.bone = f.bone;
        dc.known = f.known;
        const int node = f.known ? rig.find(f.bone) : -1;
        if (node >= 0) {
            const double len = wraps ? clip.duration - c.from + c.to : c.to - c.from;
            // The moment of the largest horizontal distance from where the contact began, at 60 samples a second.
            const int steps = int(std::clamp(std::ceil(len * 60.0), 1.0, 600.0));
            P first{};
            double worst = 0, atT = c.from;
            for (int k = 0; k <= steps; ++k) {
                const double u = c.from + len * k / steps;
                const Vec3 p = frame_at(u).pos[std::size_t(node)];
                const P h{double(p.x) + vx * u, double(p.z) + vz * u};
                if (k == 0) first = h;
                const double d = dist(h, first);
                if (d > worst) {
                    worst = d;
                    atT = u > clip.duration ? u - clip.duration : u;
                }
            }
            dc.from = project(frame_at(c.from).pos[std::size_t(node)], c.from);
            const double uTo = wraps ? c.to + clip.duration : c.to;
            dc.to = project(frame_at(uTo).pos[std::size_t(node)], uTo);
            dc.slide = f.worstSlide;
            dc.ratio = double(f.worstSlide) / double(leg_length(rig, node));
            j["slide"] = round3(f.worstSlide);
            j["slideRatio"] = round3(dc.ratio);
            j["atT"] = round3(atT);
            j["skates"] = dc.ratio >= kSlideWarning;
        } else
            notes.push_back(std::format("Contact {} on '{}': the rig has no such bone, so it is not drawn or measured.",
                                        i, f.bone));
        out.feet.push_back(j);
        out.contacts.push_back(dc);
    }
    // Limits: Rig3D carries none, so they are the caller's `limits` (degrees per axis of an euler rotation track).
    if (!limitsArg.is_null() && !limitsArg.is_object())
        throw CommandError("invalid_argument", "/limits: expected an object {bone: {x|y|z: [min, max]}}.",
                           "Example: {\"knee_l\":{\"x\":[-5,140]}}.");
    if (limitsArg.is_object() && !limitsArg.empty()) {
        // Validate every entry first, whether or not the clip animates that bone, so a typo never passes silently.
        for (auto it = limitsArg.begin(); it != limitsArg.end(); ++it) {
            if (rig.find(it.key()) < 0)
                throw CommandError("invalid_argument",
                                   std::format("/limits/{}: the rig has no bone '{}'. {}", it.key(), it.key(),
                                               did_you_mean(it.key(), rig.bone_names())),
                                   "Use the bone names of the rig (anim3d.info shows them).");
            if (!it.value().is_object())
                throw CommandError("invalid_argument",
                                   std::format("/limits/{}: expected an object {{x|y|z: [min, max]}}.", it.key()),
                                   "Example: {\"knee_l\":{\"x\":[-5,140]}}.");
            for (auto ax = it.value().begin(); ax != it.value().end(); ++ax) {
                if (ax.key() != "x" && ax.key() != "y" && ax.key() != "z")
                    throw CommandError("invalid_argument",
                                       std::format("/limits/{}/{}: '{}' is not an axis. {}", it.key(), ax.key(),
                                                   ax.key(),
                                                   did_you_mean(ax.key(), std::vector<std::string>{"x", "y", "z"})),
                                       "Use the axes \"x\", \"y\" and \"z\" (degrees of the euler rotation).");
                const Json& range = ax.value();
                if (!range.is_array() || range.size() != 2 || !range[0].is_number() || !range[1].is_number())
                    throw CommandError(
                        "invalid_argument",
                        std::format("/limits/{}/{}: expected [min, max] in degrees.", it.key(), ax.key()),
                        "Example: {\"knee_l\":{\"x\":[-5,140]}}.");
            }
        }
        if (clip.quat)
            notes.push_back(
                "`limits` were not checked: the clip stores quaternion rotations (limits are degrees per euler axis).");
        else {
            std::map<std::string, LimitHit> worst;
            for (auto it = limitsArg.begin(); it != limitsArg.end(); ++it) {
                bool hasTrack = false;
                for (const Anim3DTrack& tr : clip.tracks) {
                    if (tr.bone != it.key() || tr.channel != Anim3DChannel::Rotation) continue;
                    hasTrack = true;
                    for (std::size_t ax = 0; ax < 3; ++ax) {
                        const std::string axisName(1, "xyz"[ax]);
                        if (!it.value().contains(axisName)) continue;
                        const Json& range = it.value()[axisName];
                        const double lo = range[0].get<double>(), hi = range[1].get<double>();
                        for (double t : times) {
                            const double v = sample_anim3d_track(tr, false, float(t))[ax];
                            const double by = v < lo ? lo - v : (v > hi ? v - hi : 0.0);
                            LimitHit& h = worst[it.key() + "." + axisName];
                            if (by > 0.01 && by > h.by) h = {it.key(), axisName, t, by, v, lo, hi};
                        }
                    }
                }
                if (!hasTrack)
                    notes.push_back(
                        std::format("/limits/{}: the clip has no rotation track for '{}', so nothing was checked.",
                                    it.key(), it.key()));
            }
            for (auto& [k, h] : worst)
                if (h.by > 0) out.limits.push_back(h);
            std::sort(out.limits.begin(), out.limits.end(),
                      [](const LimitHit& a, const LimitHit& b) { return a.t != b.t ? a.t < b.t : a.joint < b.joint; });
        }
    } else {
        notes.push_back("3D joint limits were not checked: a rig carries none. Pass `limits` {bone: {x|y|z: [min, "
                        "max]}} in degrees.");
    }
    return out;
}

}  // namespace

void register_anim_exposure_commands(Engine& engine, Engine::Impl& I) {
    (void)engine;
    I.commands.add(
        {"anim.exposure",
         "One still picture of a 2D or 3D clip over time (ghost poses, joint trails, skeleton, foot contacts) plus the "
         "numbers: "
         "foot slides, pops and joints past their limits. CLI, editor, MCP only (not in the exported player).",
         "Like a long-exposure photograph of the motion, drawn without a renderer (no graphics needed), so an agent "
         "sees an "
         "animation bug in one picture. The clip is sampled every `step` seconds from `from` to `to` (default: the "
         "whole clip in 24 "
         "equal steps, so 25 poses; at most 600 poses). Layers (`mode`, default \"all\", or a comma list): `ghosts` "
         "(the skeleton at up to 12 earlier poses, "
         "fainter the older), `trails` (the path of every joint, coloured blue at `from` to red at `to`, with a legend "
         "bar), "
         "`skeleton` (the last pose solid: bones as lines, joints as dots), `contacts` (3D: a ring where each planted "
         "foot "
         "lands, a line to where it ends and its slide in model units; pink when it slides 5% of its leg or more). "
         "Give `entity` "
         "(a 2D clip needs it; the entity is put back as it was) and `clip` (an Animator clip name or file); a 3D clip "
         "may be a file "
         "`clip` alone, with the baked `rig` (else as anim.check finds it). Example: anim.exposure "
         "{\"entity\":\"hero\",\"clip\":\"walk\",\"mode\":\"trails,skeleton\"}. Details: docs.read animation-2d, "
         "\"Exposure: a still of a motion\"." FA_COMMAND_DETAILS
         "Result: {path?, width, height, samples, from, to, step, mode, "
         "joints, feet: [{bone, from, to, slide, slideRatio, atT, skates}], pops: [{joint, t, distance, typicalStep}] "
         "(a joint that "
         "moves over 5x its mean step and 2% of the motion's size between two samples; t is the later sample), limits: "
         "[{joint, "
         "t, by, value, min, max, axis?}] (2D: Bone2D minAngle/maxAngle vs the pose; 3D: the `limits` you pass, "
         "degrees per euler "
         "axis; t is the worst moment), counts popCount and limitCount, notes, $image}. Foot contacts are 3D only (a "
         "2D clip has "
         "none). Same input, same PNG bytes. Without `path` the picture is temporary; with `path` it is kept.",
         parse_schema(R"({"type":"object","properties":{
               "entity":{"type":"string","description":"Entity with the Animator (id or name). Required for a 2D clip."},
               "clip":{"type":"string","description":"Clip name from Animator.clips, or a clip file (a 3D clip file may be used without `entity`)."},
               "from":{"type":"number","minimum":0,"default":0,"description":"Window start, seconds into the clip."},
               "to":{"type":"number","minimum":0,"description":"Window end, seconds (default: the clip's duration)."},
               "step":{"type":"number","exclusiveMinimum":0,"description":"Seconds between two poses (default: the window / 24, so 25 poses). At most 600 poses."},
               "mode":{"type":"string","default":"all","description":"Layers: all, or a comma list of ghosts, trails, skeleton, contacts."},
               "view":{"type":"string","enum":["side","front"],"default":"side","description":"3D only: side (the character faces right) or front."},
               "width":{"type":"integer","minimum":256,"maximum":4096,"default":960,"description":"Picture width in pixels; the height follows the motion (at most 4096)."},
               "rig":{"type":"string","description":"3D: the baked rig (.rig.glb) the clip is for; default the clip's own, then the entity's model."},
               "limits":{"type":"object","description":"3D: joint limits to check, {bone: {x|y|z: [min, max]}} in degrees of the clip's euler rotation tracks."},
               "path":{"type":"string","x-fa-path":"write","description":"Keep the PNG here, inside the project (needs the writeProject capability; absolute paths need writeAnywhere, and the managed folders are refused)."}}})"),
         false, "anim"},
        [&I](const Json& a) {
            const bool temporary =
                !(a.contains("path") && a["path"].is_string() && !a["path"].get<std::string>().empty());
            const std::string requested =
                temporary ? std::string() : resolve_caller_write_path(a["path"].get<std::string>(), "anim.exposure");
            if (!a.contains("entity") && !a.contains("clip"))
                throw CommandError("invalid_argument",
                                   "Pass `entity` (with its Animator's `clip`) or a 3D clip file as `clip`.",
                                   "Example: anim.exposure {\"entity\":\"hero\",\"clip\":\"walk\"}.");
            const Layers layers = parse_mode(a);
            const int width = a.value("width", 960);
            if (width < 256 || width > kMaxExposureSide)
                throw CommandError("invalid_argument",
                                   std::format("/width: {} is out of range (256 to {}).", width, kMaxExposureSide),
                                   "Use 960 for an overview, up to 4096 for detail.");
            const std::string view = a.value("view", std::string("side"));
            if (view != "side" && view != "front")
                throw CommandError("invalid_argument",
                                   std::format("/view: '{}' is not a view. {}", view,
                                               did_you_mean(view, std::vector<std::string>{"side", "front"})),
                                   "Use \"side\" or \"front\".");
            Entity root = kNullEntity;
            Animator* an = nullptr;
            std::string name, file;
            if (a.contains("entity")) {
                root = need_entity(I.world, a, "entity");
                an = &need_animator(I, root, "anim.exposure");
                if (a.contains("clip")) {
                    name = clip_name_of(root, *an, a["clip"], I.world);
                } else if (an->clips.is_object() && an->clips.size() == 1) {
                    name = an->clips.begin().key();
                } else {
                    std::vector<std::string> names;
                    if (an->clips.is_object())
                        for (auto it = an->clips.begin(); it != an->clips.end(); ++it) names.push_back(it.key());
                    throw CommandError("invalid_argument", "Missing `clip`.",
                                       names.empty() ? "Its Animator.clips is empty."
                                                     : "Its clips: " + join(names, ", ") + ".");
                }
                file = an->clips[name].get<std::string>();
            } else {
                auto norm = fs::normalize_checked(a["clip"].is_string() ? a["clip"].get<std::string>() : std::string());
                if (!norm.ok()) throw CommandError("invalid_argument", norm.error().message, norm.error().hint);
                if (!fs::exists(*norm))
                    throw CommandError("not_found", "Clip file '" + *norm + "' does not exist.",
                                       "Pass a clip name with `entity`, or the path of a .anim.json file.");
                file = *norm;
                name = file;
            }
            std::vector<std::string> notes;
            Json j = Json::object();
            Image img;
            std::vector<double> times;
            Motion motion;
            if (is_anim3d_file(file)) {
                std::vector<ClipIssue> issues;
                auto clip = load_anim3d(file, &issues);
                if (!clip.ok()) {
                    std::string detail = clip.error().message;
                    for (const ClipIssue& i : issues) detail += "\n  " + i.pointer + ": " + i.message;
                    throw CommandError("invalid_argument", "clip '" + name + "': " + detail,
                                       clip.error().hint.empty() ? "Fix the file; anim3d.info {path} shows what loads."
                                                                 : clip.error().hint);
                }
                times = sample_times(a, (*clip)->duration);
                const std::string rigArg = a.contains("rig") && a["rig"].is_string() ? a["rig"].get<std::string>() : "";
                std::string rigPath;
                auto skeleton =
                    rig_for_anim3d_check(I, root, name, "anim.exposure", rigArg, **clip, an, rigPath, notes);
                if (!skeleton)
                    throw CommandError("invalid_argument",
                                       "anim.exposure: no baked rig found for the 3D clip '" + name + "'. " +
                                           join(notes, " "),
                                       "Pass `rig`: the .rig.glb the clip is for.");
                const Rig3D rig = make_rig3d(*skeleton);
                if (rig.bones.empty())
                    throw CommandError("invalid_argument", "The rig '" + rigPath + "' has no skin joints.",
                                       "Pass the skinned .rig.glb the clip is for.");
                for (const ClipIssue& issue : check_anim3d_rig(**clip, rig))
                    if (issue.pointer.rfind("/tracks/", 0) == 0)
                        notes.push_back(file + " " + issue.pointer + ": " + issue.message);
                Result3D r =
                    expose_3d(**clip, rig, times, view == "front", a.contains("limits") ? a["limits"] : Json(), notes);
                img = draw_exposure(r.motion, r.contacts, layers, width, times.front(), times.back());
                motion = std::move(r.motion);
                j["feet"] = r.feet;
                j["limits"] = limits_json(r.limits);
                j["limitCount"] = r.limits.size();
                j["view"] = view;
            } else {
                if (root == kNullEntity)
                    throw CommandError("invalid_argument", "A 2D clip is drawn on an entity: pass `entity`.",
                                       "Example: anim.exposure {\"entity\":\"hero\",\"clip\":\"walk\"}.");
                auto asset = load_clip_or_throw(file, "clip '" + name + "'");
                times = sample_times(a, asset->duration);
                PoseGuard guard(I.world, root, {asset.get()});
                Result2D r = expose_2d(I, root, name, *asset, times);
                img = draw_exposure(r.motion, {}, layers, width, times.front(), times.back());
                motion = std::move(r.motion);
                j["feet"] = Json::array();
                j["limits"] = limits_json(r.limits);
                j["limitCount"] = r.limits.size();
                if (layers.contacts) notes.push_back("A 2D clip has no foot contacts: the contacts layer is empty.");
            }
            const std::vector<Pop> pops = find_pops(motion);
            j["pops"] = pops_json(pops);
            j["popCount"] = pops.size();
            const std::string path =
                temporary ? ".factoria/screenshots/frame_" + std::to_string(I.frame) + "_exposure.png" : requested;
            auto saved = save_png(img, path);
            if (!saved.ok())
                throw CommandError("unavailable", saved.error().message,
                                   saved.error().hint.empty() ? "Check the path is inside a writable folder."
                                                              : saved.error().hint);
            const std::string abs = abs_path(path);
            if (!temporary) j["path"] = abs;
            j["width"] = img.width;
            j["height"] = img.height;
            j["samples"] = times.size();
            j["from"] = round3(times.front());
            j["to"] = round3(times.back());
            j["step"] = times.size() > 1 ? round3(times[1] - times[0]) : 0.0;
            j["mode"] = a.value("mode", std::string("all"));
            j["joints"] = motion.names.size();
            if (notes.size() > kMaxNotes) {
                const std::size_t more = notes.size() - kMaxNotes;
                notes.resize(kMaxNotes);
                notes.push_back(std::format("... and {} more.", more));
            }
            j["notes"] = notes;
            Json image = Json::object({{"path", abs}, {"mimeType", "image/png"}});
            if (temporary) {
                j["temporary"] = true;
                j["note"] = "Temporary picture: whoever shows it deletes the file. Pass `path` to keep it.";
                image["temporary"] = true;
            }
            j["$image"] = image;
            return j;
        });
    declare_command_capabilities(I.commands, {{"anim.exposure", capability_sets::changes_state()}});
}

}  // namespace fa
