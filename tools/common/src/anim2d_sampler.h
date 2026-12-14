// Private to fa_tooling: what the 2D clip generators share (anim2d_cycles.cpp, anim2d_actions.cpp): the Sampler that keys a bone's
// rotation or position (rest value + an offset, clamped to the bone's limits), the clip finisher and the small helpers.
// Every key is an ABSOLUTE value: the bone's rest value (Rig2DBoneInfo) plus the offset of the clip.
#pragma once

#include <algorithm>
#include <cmath>

#include "anim2d_internal.h"
#include "fa/core/det_math.h"

namespace fa::assets_detail::a2d {

inline constexpr double kPi = 3.14159265358979323846;
inline double sn(double x) { return det::f64::sin(x); }
inline double cs(double x) { return det::f64::cos(x); }
inline double deg_of(double radians) { return radians * 180.0 / kPi; }
inline double rad_of(double degrees) { return degrees * kPi / 180.0; }
inline double round4(double v) {
    const double r = std::round(v * 1e4) / 1e4;
    return r == 0.0 ? 0.0 : r;
}

struct Range {
    double lo = -180, hi = 180;
};

// Samples a clip: the keys sit at whole steps `idx` / n of the duration. A cycle (`wrap`) repeats the first key's sample in the
// last one (a loop closes); a one-shot action samples the end of its curve there.
class Sampler {
public:
    Sampler(const Anim2DRequest& q, int n, bool wrap = true) : q_(q), rig_(q.rig), n_(n), wrap_(wrap) {}

    const Rig2DBoneInfo* bone(const std::string& name) const {
        const int i = rig_.find_bone(name);
        return i < 0 ? nullptr : &rig_.bones[std::size_t(i)];
    }
    int n() const { return n_; }

    // The offsets the bone's rotation may take from its rest (the Bone2D limits are absolute values of rotation.z; a rest
    // outside them, like a root bone that stands at 90 degrees under +-45 limits, reads them as offsets).
    Range delta_range(const Rig2DBoneInfo& b) const {
        double lo = -180, hi = 180;
        if (b.hasLimits) {
            lo = b.minAngle;
            hi = b.maxAngle;
        } else if (const Rig2DBoneDef* def = q_.tmpl.find(b.name)) {
            lo = def->minAngle;
            hi = def->maxAngle;
        }
        if (b.rotation >= lo - 1e-6 && b.rotation <= hi + 1e-6) return {lo - b.rotation, hi - b.rotation};
        return {lo, hi};
    }
    // +1 when the bone folds counter-clockwise (an elbow: limits 0..150), -1 when clockwise (a knee: -150..0).
    int bend_dir(const Rig2DBoneInfo& b, int fallback) const {
        const Range r = delta_range(b);
        if (r.hi <= 1e-6) return -1;
        if (r.lo >= -1e-6) return 1;
        return fallback;
    }

    // rotation.z track of `name` (nothing when the rig has no such bone): rest + f(idx), clamped to the limits.
    template <class F>
    bool rot(const std::string& name, F f) {
        const Rig2DBoneInfo* b = bone(name);
        if (!b) return false;
        Range r = delta_range(*b);
        if (r.lo > r.hi) std::swap(r.lo, r.hi);  // a rig with minAngle above maxAngle: std::clamp needs lo <= hi
        Anim2DTrack t = track(b->path, "Transform", "rotation.z");
        for (int i = 0; i <= n_; ++i)
            t.keys.push_back({time(i), Json(b->rotation + std::clamp(f(at(i)), r.lo, r.hi)), ""});
        tracks.push_back(std::move(t));
        return true;
    }
    // A position channel of the bone: rest + f(idx).
    template <class F>
    bool pos(const std::string& name, char axis, F f) {
        const Rig2DBoneInfo* b = bone(name);
        if (!b) return false;
        Anim2DTrack t = track(b->path, "Transform", axis == 'x' ? "position.x" : "position.y");
        const double rest = axis == 'x' ? b->x : b->y;
        for (int i = 0; i <= n_; ++i) t.keys.push_back({time(i), Json(rest + f(at(i))), ""});
        tracks.push_back(std::move(t));
        return true;
    }
    // A position channel of an IK2D target: rest + f(idx).
    template <class F>
    void target(const Rig2DIkChain& ik, char axis, F f) {
        Anim2DTrack t = track(ik.targetPath, "Transform", axis == 'x' ? "position.x" : "position.y");
        const double rest = axis == 'x' ? ik.targetX : ik.targetY;
        for (int i = 0; i <= n_; ++i) t.keys.push_back({time(i), Json(rest + f(at(i))), ""});
        tracks.push_back(std::move(t));
    }

    // Where the joint of `b` is (prefab-root space) and its world angle (degrees) at step `idx`, from the rest pose and the
    // position and rotation tracks keyed so far: key the bones above an arm BEFORE asking for its pose.
    struct Pose {
        double x = 0, y = 0, angle = 0;
    };
    Pose pose_at(const Rig2DBoneInfo& b, int idx) const {
        std::vector<const Rig2DBoneInfo*> chain;
        for (const Rig2DBoneInfo* c = &b; c;) {
            chain.push_back(c);
            c = c->parentIndex >= 0 ? &rig_.bones[std::size_t(c->parentIndex)] : nullptr;
        }
        Pose p;
        for (auto it = chain.rbegin(); it != chain.rend(); ++it) {
            const Rig2DBoneInfo& c = **it;
            const double lx = keyed(c.path, "position.x", idx, c.x), ly = keyed(c.path, "position.y", idx, c.y);
            const double ca = cs(rad_of(p.angle)), sa = sn(rad_of(p.angle));
            p.x += ca * lx - sa * ly;
            p.y += sa * lx + ca * ly;
            p.angle += keyed(c.path, "rotation.z", idx, c.rotation);
        }
        return p;
    }
    // How far the shoulder of the arm `up` has moved from rest at step `idx` and how much the bones above it have turned it (degrees):
    // an IK2D hand target is a child of the prefab root, so it has to follow the hips and the spine by itself.
    Pose carried(const Rig2DBoneInfo& up, int idx) const {
        const Pose rest = pose_at(up, -1), now = pose_at(up, idx);
        return {now.x - rest.x, now.y - rest.y, now.angle - rest.angle};
    }
    // Where the IK2D hand target of the straight arm `up` (reach `R`) goes, from its rest, when the arm is swung `swingDeg` degrees
    // (counter-clockwise) beyond what the torso carries it: the hand turns about the shoulder from the rest direction of the arm.
    Pose hand_shift(const Rig2DBoneInfo& up, double R, int idx, double swingDeg) const {
        const Pose c = carried(up, idx);
        const double a0 = rad_of(up.worldAngle), a1 = rad_of(up.worldAngle + c.angle + swingDeg);
        return {c.x + R * (cs(a1) - cs(a0)), c.y + R * (sn(a1) - sn(a0)), 0};
    }

    std::vector<Anim2DTrack> tracks;

private:
    double keyed(const std::string& path, const char* field, int idx, double rest) const {
        if (idx < 0) return rest;
        for (const Anim2DTrack& t : tracks)
            if (t.path == path && t.field == field && std::size_t(idx) < t.keys.size() &&
                t.keys[std::size_t(idx)].value.is_number())
                return t.keys[std::size_t(idx)].value.get<double>();
        return rest;
    }
    int at(int i) const { return wrap_ ? i % n_ : i; }
    double time(int i) const { return q_.duration * double(i) / double(n_); }
    static Anim2DTrack track(const std::string& path, const char* component, const char* field) {
        Anim2DTrack t;
        t.path = path;
        t.component = component;
        t.field = field;
        return t;
    }
    const Anim2DRequest& q_;
    const Rig2D& rig_;
    int n_;
    bool wrap_;
};

inline std::string bone_list(const Rig2D& rig) {
    std::string out;
    for (const Rig2DBoneInfo& b : rig.bones) out += (out.empty() ? "" : ", ") + b.name;
    return out;
}

inline Result<Json> finish(const Anim2DRequest& q, const char* kindId, Sampler& s,
                           Json extraGenerated = Json::object()) {
    Json generated =
        Json::object({{"kind", kindId}, {"params", q.params}, {"rig", q.rig.prefab}, {"template", q.tmpl.id}});
    for (auto it = extraGenerated.begin(); it != extraGenerated.end(); ++it) generated[it.key()] = *it;
    return make_clip2d(q.duration, q.loop, s.tracks, generated);
}

inline double num(const Anim2DRequest& q, const char* name) { return q.params.value(name, 0.0); }

}  // namespace fa::assets_detail::a2d
