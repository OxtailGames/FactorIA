#include "fa/runtime/spline_follower.h"

#include <algorithm>
#include <cmath>
#include <string>
#include <vector>

#include "fa/core/det_math.h"
#include "fa/core/log.h"
#include "fa/scene/components.h"

namespace fa {

namespace {

// The rotation matrix with X, Y and Z as its columns, as a unit quaternion (Shepperd's method).
Quat quat_from_basis(Vec3 X, Vec3 Y, Vec3 Z) {
    const float m00 = X.x, m10 = X.y, m20 = X.z, m01 = Y.x, m11 = Y.y, m21 = Y.z, m02 = Z.x, m12 = Z.y, m22 = Z.z;
    const float tr = m00 + m11 + m22;
    Quat q;
    if (tr > 0.0f) {
        const float s = std::sqrt(tr + 1.0f) * 2.0f;
        q = {(m21 - m12) / s, (m02 - m20) / s, (m10 - m01) / s, 0.25f * s};
    } else if (m00 > m11 && m00 > m22) {
        const float s = std::sqrt(1.0f + m00 - m11 - m22) * 2.0f;
        q = {0.25f * s, (m01 + m10) / s, (m02 + m20) / s, (m21 - m12) / s};
    } else if (m11 > m22) {
        const float s = std::sqrt(1.0f + m11 - m00 - m22) * 2.0f;
        q = {(m01 + m10) / s, 0.25f * s, (m12 + m21) / s, (m02 - m20) / s};
    } else {
        const float s = std::sqrt(1.0f + m22 - m00 - m11) * 2.0f;
        q = {(m02 + m20) / s, (m12 + m21) / s, 0.25f * s, (m10 - m01) / s};
    }
    return normalize(q);
}

// The rotation of a world matrix (its columns normalised; a scale or shear is dropped).
Quat rotation_of(const Mat4& m) {
    auto col = [&](int c) {
        const Vec3 v{m.at(c, 0), m.at(c, 1), m.at(c, 2)};
        return length(v) > 1e-12f ? normalize(v) : Vec3{};
    };
    Vec3 x = col(0), y = col(1);
    if (length_sq(x) < 0.5f || length_sq(y) < 0.5f) return Quat{};
    y = normalize(y - x * dot(x, y));
    return quat_from_basis(x, y, cross(x, y));
}

float wrap_degrees(float a) {  // into (-180, 180]
    a = std::fmod(a, 360.0f);
    if (a > 180.0f) a -= 360.0f;
    if (a <= -180.0f) a += 360.0f;
    return a;
}

float angle_of_x_axis(const Mat4& m) {  // the 2D rotation (degrees) of a world matrix
    return degrees(det::atan2(m.at(0, 1), m.at(0, 0)));
}

// Where the distance goes after `dist` + a step, by mode. Returns the new distance; `direction` is flipped by a ping-pong
// reflection and `playing` cleared by the end of a `once`.
double advance(const SplineFollower& f, const SplineCurve& c, double dist, double step, std::int32_t& direction,
               bool& playing) {
    const double len = c.length;
    if (!(len > 0.0)) return 0.0;
    double d = dist + step;
    switch (f.mode) {
        case SplineFollowMode::Once:
            // Stops only when it moves into an end: a follower that stands (speed 0) keeps `playing`, so a script
            // that raises `speed` later still starts it.
            if (d >= len) {
                d = len;
                if (step > 0.0) playing = false;
            } else if (d <= 0.0) {
                d = 0.0;
                if (step < 0.0) playing = false;
            }
            return d;
        case SplineFollowMode::Loop: return d - std::floor(d / len) * len;
        case SplineFollowMode::PingPong: {
            const double k = std::floor(d / len);
            const double x = d - k * len;
            const bool odd = std::fmod(std::fabs(k), 2.0) == 1.0;
            if (odd) direction = -direction;
            return odd ? len - x : x;
        }
    }
    return d;
}

}  // namespace

const SplineCurve* SplineRuntime::curve(const World& world, Entity spline) {
    if (spline.is_null() || !world.alive(spline) || world.pending_destroy(spline)) return nullptr;
    const Spline* s = world.get<Spline>(spline);
    if (!s) return nullptr;
    const std::uint64_t key = spline.bits();
    auto it = curves_.find(key);
    if (it == curves_.end()) it = curves_.emplace(key, Entry{}).first;
    Entry& e = it->second;
    const std::uint64_t rev = world.entity_revision(spline);
    if (!e.curve || e.revision != rev) {
        bytes_ -= e.bytes;
        e.curve = std::make_unique<SplineCurve>(build_spline_curve(*s));
        e.revision = rev;
        e.bytes = curve_bytes(*e.curve);
        bytes_ += e.bytes;
        ++builds_;
    }
    e.used = step_;
    // Over a limit: drop the ones asked for longest ago, never one asked for in this step or the one before (the smaller key on a tie).
    while (curves_.size() > kMaxCurves || bytes_ > kMaxBytes) {
        auto oldest = curves_.end();
        for (auto i = curves_.begin(); i != curves_.end(); ++i) {
            if (i->second.used + 1 >= step_) continue;  // asked for in this step or the one before: still in use
            if (oldest == curves_.end() || i->second.used < oldest->second.used ||
                (i->second.used == oldest->second.used && i->first < oldest->first))
                oldest = i;
        }
        if (oldest == curves_.end()) break;
        bytes_ -= oldest->second.bytes;
        curves_.erase(oldest);
    }
    return curves_.find(key)->second.curve.get();  // asked for in this step: never one of those dropped above
}

std::size_t SplineRuntime::curve_bytes(const SplineCurve& c) {
    return sizeof(SplineCurve) + c.points.capacity() * sizeof(SplinePoint) + c.spans.capacity() * sizeof(SplineSpan) +
           c.table.capacity() * sizeof(SplineTableEntry) + c.boxes.capacity() * sizeof(SplineBox);
}

void SplineRuntime::clear() {
    curves_.clear();
    followers_.clear();
    bytes_ = 0;
}

void update_spline_followers(World& world, SplineRuntime& rt, double dt) {
    ++rt.step_;
    // what is gone: followers not seen in the last step, curves of dead entities or idle for long
    for (auto it = rt.followers_.begin(); it != rt.followers_.end();)
        it = it->second.seen + 1 < rt.step_ ? rt.followers_.erase(it) : std::next(it);
    for (auto it = rt.curves_.begin(); it != rt.curves_.end();) {
        const Entity e = Entity::from_bits(it->first);
        const bool dead = !world.alive(e) || world.pending_destroy(e);
        if (dead || it->second.used + SplineRuntime::kIdleSteps < rt.step_) {
            rt.bytes_ -= it->second.bytes;
            it = rt.curves_.erase(it);
        } else {
            ++it;
        }
    }
    if (!(dt > 0.0) || !std::isfinite(dt)) return;

    const World& cw = world;
    std::vector<Entity> followers;
    world.each<SplineFollower>([&](Entity e, SplineFollower&) { followers.push_back(e); });
    for (const Entity e : followers) {
        SplineFollower* f = world.get<SplineFollower>(e);
        if (!f) continue;
        auto& seen = rt.followers_[e.bits()];
        seen.seen = rt.step_;
        if (!cw.active_in_hierarchy(e) || cw.pending_destroy(e)) continue;

        const SplineCurve* curve = f->spline == e ? nullptr : rt.curve(cw, f->spline);
        if (!curve) {
            if (!seen.warned && rt.warnings_ < SplineRuntime::kMaxWarnings) {
                ++rt.warnings_;
                seen.warned = true;
                const std::string id = cw.id_of(e);
                if (f->spline == e)
                    FA_WARN("spline",
                            "SplineFollower on '{}' names itself as its spline; give it the entity that has the Spline",
                            id);
                else
                    FA_WARN("spline",
                            "SplineFollower on '{}': its `spline` is {}, so it does not move; set "
                            "SplineFollower.spline to the id "
                            "of an entity that has a Spline component",
                            id, f->spline.is_null() ? std::string("not set") : "not an alive entity with a Spline");
            }
            continue;
        }
        seen.warned = false;
        const bool first = !seen.started;
        seen.started = true;

        // the distance
        const double len = curve->length;
        auto fit = [&](double d) {
            if (!std::isfinite(d)) return 0.0;
            if (!(len > 0.0)) return 0.0;
            if (curve->closed) return d - std::floor(d / len) * len;
            return std::clamp(d, 0.0, len);
        };
        double dist;
        if (first) {
            dist = fit(double(f->startDistance));
            f->direction = 1;
        } else {
            dist = fit(double(f->distance));
            if (f->direction != -1) f->direction = 1;
            if (f->playing) {
                const double speed = std::isfinite(f->speed) ? double(f->speed) : 0.0;
                dist = advance(*f, *curve, dist, speed * double(f->direction) * dt, f->direction, f->playing);
            }
        }
        f->distance = float(dist);

        // the place
        const Mat4 splineMatrix = cw.world_matrix(f->spline);
        const SplineSample local = spline_sample(*curve, dist);
        const SplineSample w = transform_spline_sample(local, splineMatrix);
        const Mat4 selfMatrix = cw.world_matrix(e);
        const Vec3 current = selfMatrix.translation();
        Vec3 target;
        if (curve->twoD) {
            target = w.position + w.right * f->offset.x + w.tangent * f->offset.z;
            target.z = current.z;  // the sprite keeps its own layer
        } else {
            target = w.position + w.right * f->offset.x + w.up * f->offset.y + w.tangent * f->offset.z;
        }

        bool turn = f->orient != SplineOrient::None;
        float targetAngle2D = 0.0f;
        Quat targetRot;
        if (turn) {
            if (curve->twoD) {
                targetAngle2D = degrees(det::atan2(w.tangent.y, w.tangent.x));
            } else {
                SplineSample basis = w;
                if (f->orient == SplineOrient::Tangent && local.roll != 0.0f) {  // the frame without its roll
                    SplineSample level = local;
                    level.up = Quat::axis_angle_deg(local.tangent, -local.roll).rotate(local.up);
                    basis = transform_spline_sample(level, splineMatrix);
                }
                const Vec3 z = -basis.tangent;
                Vec3 x = cross(basis.up, z);
                if (length_sq(x) < 1e-12f) {
                    turn = false;  // a vertical line with the up along it: no heading to face
                } else {
                    x = normalize(x);
                    targetRot = quat_from_basis(x, cross(z, x), z);
                }
            }
        }

        const Entity parent = cw.parent(e);
        RigidBody3D* rb3 = world.get<RigidBody3D>(e);
        RigidBody2D* rb2 = rb3 ? nullptr : world.get<RigidBody2D>(e);
        const bool kin3 = !first && rb3 && rb3->type == BodyType::Kinematic;
        const bool kin2 = !first && rb2 && rb2->type == BodyType::Kinematic;
        const float inv = float(1.0 / dt);
        if (kin3) {
            rb3->velocity = (target - current) * inv;
            if (turn) {
                Quat dq = targetRot * rotation_of(selfMatrix).conjugate();
                if (dq.w < 0.0f) dq = {-dq.x, -dq.y, -dq.z, -dq.w};
                const Vec3 axis{dq.x, dq.y, dq.z};
                const float s = length(axis);
                rb3->angularVelocity = s > 1e-7f ? axis / s * (degrees(2.0f * det::atan2(s, dq.w)) * inv) : Vec3{};
            }
        } else if (kin2) {
            rb2->velocity = Vec2{target.x - current.x, target.y - current.y} * inv;
            if (turn && curve->twoD)
                rb2->angularVelocity = wrap_degrees(targetAngle2D - angle_of_x_axis(selfMatrix)) * inv;
        } else {
            // the rotation first (it needs the parent's matrix as it is now), then the position
            Vec3 rotation;
            bool writeRotation = false;
            if (turn) {
                if (curve->twoD) {
                    const float parentAngle = parent.is_null() ? 0.0f : angle_of_x_axis(cw.world_matrix(parent));
                    rotation = {0.0f, 0.0f, wrap_degrees(targetAngle2D - parentAngle)};
                    writeRotation = true;
                } else {
                    const Quat local3 =
                        parent.is_null() ? targetRot : rotation_of(cw.world_matrix(parent)).conjugate() * targetRot;
                    rotation = normalize(local3).to_euler_deg();
                    writeRotation = true;
                }
            }
            if (Transform* t = world.get<Transform>(e)) {
                if (writeRotation) {
                    if (curve->twoD)
                        t->rotation.z = rotation.z;
                    else
                        t->rotation = rotation;
                }
            }
            world.set_world_position(e, target);
        }
    }
}

}  // namespace fa
