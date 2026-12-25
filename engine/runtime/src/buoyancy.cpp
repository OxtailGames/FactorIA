#include "fa/runtime/buoyancy.h"

#include <algorithm>
#include <cmath>
#include <cctype>
#include <vector>

#include "fa/core/det_math.h"
#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/scene/components.h"
#include "fa/scene/gltf_mesh.h"

namespace fa {

namespace {

struct FloatBody {
    std::vector<Vec3> points;  // world points
    float volume = 0.0f;       // m^3 for the whole body
    float draft = 1.0f;        // m: the depth at which a point counts as fully submerged
    Vec3 center{};             // world, the collider's centre (or the origin)
    Vec3 extent{1, 1, 1};      // world metres along the body's own axes (for the spin's inertia)
};

bool finite3(Vec3 v) { return std::isfinite(v.x) && std::isfinite(v.y) && std::isfinite(v.z); }

float square(float v) { return v * v; }

Vec3 column(const Mat4& m, int c) { return {m.at(c, 0), m.at(c, 1), m.at(c, 2)}; }

}  // namespace

BuoyancySystem::BuoyancySystem() {
    cache_.meshBounds = [this](const std::string& path, Vec3& lo, Vec3& hi) { return bounds_of(path, lo, hi); };
}

void BuoyancySystem::clear() {
    cache_.clear();
    bounds_.clear();
    floating_ = 0;
}

WaterCache& BuoyancySystem::cache(const World& world) {
    world_ = &world;
    return cache_;
}

// The local bounds of a model: a "mesh:N" a script made, or a .glb/.gltf of the project. A file is read once from the min/max of its
// POSITION accessors (no mesh is built; the file is read whole once, as fa::fs has no ranged read and a file may live in a pack, so the first
// step that meets a big model pays that one read) and kept until clear(). A file that cannot be read
// warns ONCE and is not remembered as lost: it is looked at again (a stat, at most every kRetryTicks updates) and read again when its
// modification time changes, as the spline meshes do. The scene module cannot read files, so the host does it here.
bool BuoyancySystem::bounds_of(const std::string& path, Vec3& lo, Vec3& hi) {
    if (path.empty()) return false;
    if (MeshStore::is_id(path)) {
        const MeshStore::Entry* en = world_ ? world_->meshes().find(path) : nullptr;
        if (!en || en->data.positions.empty()) return false;
        lo = en->data.bmin;
        hi = en->data.bmax;
        return true;
    }
    auto it = bounds_.find(path);
    if (it != bounds_.end()) {
        Bounds& b = it->second;
        if (b.found) {
            lo = b.lo;
            hi = b.hi;
            return true;
        }
        if (tick_ - b.checked < kRetryTicks) return false;
        b.checked = tick_;
        if (fs::modified_time(path) == b.mtime) return false;  // still the file that failed
    }
    Bounds b;
    b.checked = tick_;
    b.mtime = fs::modified_time(path);
    b.warned = it != bounds_.end() && it->second.warned;
    std::string lower = path;
    std::transform(lower.begin(), lower.end(), lower.begin(), [](unsigned char c) { return char(std::tolower(c)); });
    if (lower.ends_with(".glb") || lower.ends_with(".gltf")) {
        const ImportLimits limits = world_ ? world_->import_limits() : ImportLimits{};
        auto g = read_gltf_bounds(path, limits);
        if (g.ok()) {
            b.found = true;
            b.lo = g.value().lo;
            b.hi = g.value().hi;
        } else {
            auto full = read_gltf_mesh(path, limits);  // a file whose accessors have no min/max
            if (full.ok() && !full.value().data.positions.empty()) {
                b.found = true;
                b.lo = full.value().data.bmin;
                b.hi = full.value().data.bmax;
            } else {
                if (!b.warned)
                    FA_WARN("physics",
                            "Buoyancy: the model '{}' cannot be used to float: {}. {} (it is read again when the file "
                            "changes)",
                            path, full.ok() ? "it has no triangles" : full.error().message,
                            full.ok() ? "Give a .glb/.gltf with a triangle mesh." : full.error().hint);
                b.warned = true;
            }
        }
    } else {
        if (!b.warned)
            FA_WARN("physics",
                    "Buoyancy: '{}' is not a model the buoyancy can measure. Use a .glb/.gltf of the project or a "
                    "\"mesh:N\".",
                    path);
        b.warned = true;
    }
    it = bounds_.insert_or_assign(path, b).first;
    if (!it->second.found) return false;
    lo = it->second.lo;
    hi = it->second.hi;
    return true;
}

void BuoyancySystem::update(World& world, Physics& physics, double dt) {
    floating_ = 0;
    ++tick_;
    if (!(dt > 0.0) || !std::isfinite(dt)) return;
    std::vector<Entity> bodies;
    world.each<Buoyancy>([&](Entity e, Buoyancy&) { bodies.push_back(e); });
    if (bodies.empty()) return;
    std::sort(bodies.begin(), bodies.end(), [](Entity a, Entity b) { return a.bits() < b.bits(); });  // a stable order
    cache(world);
    const World& cw = world;
    if (!cw.any<Water>()) return;  // water_sample_many lists the waters once per body: not at all with none
    const float fdt = float(dt);
    const float g = length(cw.settings().gravity3D);
    if (!(g > 0.0f) || !std::isfinite(g)) return;  // no gravity, nothing to hold up

    std::vector<std::optional<WaterSample>> samples;
    for (const Entity e : bodies) {
        if (!cw.alive(e) || cw.pending_destroy(e) || !cw.active_in_hierarchy(e)) continue;
        const Buoyancy* bu = cw.get<Buoyancy>(e);
        const RigidBody3D* rb = cw.get<RigidBody3D>(e);
        if (!bu || !rb || rb->type != BodyType::Dynamic) continue;
        if (!(rb->mass > 0.0f) || !std::isfinite(rb->mass) || !(bu->waterDensity > 0.0f) || !(bu->buoyancyScale > 0.0f))
            continue;
        const Collider3D* col = cw.get<Collider3D>(e);
        if (col && !col->enabled) col = nullptr;
        const Mat4 m = cw.world_matrix(e);
        const Vec3 ax = column(m, 0), ay = column(m, 1), az = column(m, 2);
        const float sx = length(ax), sy = length(ay), sz = length(az);
        if (!(sx > 1e-6f && sy > 1e-6f && sz > 1e-6f) || !std::isfinite(sx + sy + sz)) continue;

        // ---- the body: its float points, volume, draft and centre
        FloatBody fb;
        fb.center = col ? m.transform_point(col->offset) : m.translation();
        Vec3 boxSize{0, 0, 0}, boxCenter{0, 0, 0};  // local, the bounding box of the collider (when it has one)
        float colVolume = 0.0f;                     // local m^3
        bool sphere = false;
        if (col) {
            switch (col->shape) {
                case ColliderShape3D::Box:
                    boxSize = col->size;
                    boxCenter = col->offset;
                    colVolume = std::fabs(col->size.x * col->size.y * col->size.z);
                    break;
                case ColliderShape3D::Sphere: {
                    sphere = true;
                    const float r = std::fabs(col->radius);
                    boxSize = {2 * r, 2 * r, 2 * r};
                    boxCenter = col->offset;
                    colVolume = 4.0f / 3.0f * kPi * r * r * r;
                    break;
                }
                case ColliderShape3D::Capsule: {
                    const float r = std::fabs(col->radius), h = std::max(std::fabs(col->height), 2 * r);
                    boxSize = {2 * r, h, 2 * r};
                    boxCenter = col->offset;
                    colVolume = kPi * r * r * (h - 2 * r) + 4.0f / 3.0f * kPi * r * r * r;
                    break;
                }
                case ColliderShape3D::Convex:
                case ColliderShape3D::Mesh: {
                    Vec3 lo{}, hi{};
                    if (cache_.meshBounds && cache_.meshBounds(col->mesh, lo, hi) && finite3(lo) && finite3(hi)) {
                        boxSize = hi - lo;
                        boxCenter = col->offset + (lo + hi) * 0.5f;
                        colVolume = std::fabs(boxSize.x * boxSize.y * boxSize.z);
                    }
                    break;
                }
                case ColliderShape3D::Heightfield: break;
            }
        }
        const float worldScale = sx * sy * sz;
        float volume = bu->volume > 0.0f ? bu->volume : colVolume * worldScale;
        float draft = boxSize.y * sy;
        fb.extent = {std::fabs(boxSize.x) * sx, std::fabs(boxSize.y) * sy, std::fabs(boxSize.z) * sz};
        if (sphere) draft = boxSize.y * std::max({sx, sy, sz});
        if (!(draft > 1e-4f)) draft = det::cbrt(std::max(volume, 0.0f));
        if (!(volume > 0.0f) || !std::isfinite(volume) || !(draft > 1e-4f)) continue;
        if (volume > 1.0e7f) volume = 1.0e7f;

        if (!bu->points.empty() && bu->points.is_array()) {
            for (std::size_t i = 0; i < bu->points.size() && fb.points.size() < std::size_t(kBuoyancyMaxPoints); ++i) {
                const Json& p = bu->points[i];
                if (!p.is_array() || p.size() != 3 || !p[0].is_number() || !p[1].is_number() || !p[2].is_number())
                    continue;
                const Vec3 local{float(p[0].get<double>()), float(p[1].get<double>()), float(p[2].get<double>())};
                if (finite3(local)) fb.points.push_back(m.transform_point(local));
            }
        } else if (col && sphere) {
            fb.points.push_back(fb.center -
                                Vec3{0, 0.5f * draft, 0});  // the bottom pole, in world axes: a rolling sphere keeps it
        } else if (col && boxSize.y > 0.0f) {
            const Vec3 h = boxSize * 0.5f;
            for (const float dx : {-1.0f, 1.0f})
                for (const float dz : {-1.0f, 1.0f})
                    fb.points.push_back(m.transform_point(boxCenter + Vec3{dx * h.x, -h.y, dz * h.z}));
        }
        if (fb.points.empty()) continue;
        fb.volume = volume;
        fb.draft = draft;

        // ---- the water under each point
        const float share = fb.volume / float(fb.points.size());
        const float lift = bu->waterDensity * g * share * bu->buoyancyScale;
        const Entity only = bu->water;
        const bool restrict_to = !only.is_null();
        struct Wet {
            Vec3 point;
            float fraction;
        };
        std::vector<Wet> wet;
        Vec3 flow{};
        float fractionSum = 0.0f;
        // One query for all the points of the body: the waters, the clock and the wind are found once, not once per point.
        samples.assign(fb.points.size(), std::nullopt);
        water_sample_many(cw, fb.points, samples, &cache_);
        for (std::size_t pi = 0; pi < fb.points.size(); ++pi) {
            const Vec3& p = fb.points[pi];
            const std::optional<WaterSample>& s = samples[pi];  // empty for a non-finite point
            if (!s || (restrict_to && s->water != only)) continue;
            const float depth = s->height - p.y;
            if (!(depth > 0.0f)) continue;
            const float f = std::min(depth / fb.draft, 1.0f);
            wet.push_back({p, f});
            fractionSum += f;
            flow += Vec3{s->flow.x, 0.0f, s->flow.y} * f;
        }
        if (wet.empty()) continue;

        // The lift of every point; the total is clamped to kBuoyancyMaxLift times the weight.
        float total = 0.0f;
        for (const Wet& w : wet) total += lift * w.fraction;
        const float cap = kBuoyancyMaxLift * rb->mass * g;
        const float k = total > cap ? cap / total : 1.0f;
        for (const Wet& w : wet) physics.apply_force_at_point(world, e, Vec3{0, lift * w.fraction * k, 0}, w.point);
        ++floating_;

        // ---- drag against the water: the current (times flowForce) and rest, only for the submerged share of the points
        const float submerged = fractionSum / float(fb.points.size());
        const Vec3 water = flow * (bu->flowForce / fractionSum);  // the mean current of the wet points
        const float maxK = kBuoyancyMaxDragStep / fdt;
        const Vec3 hull = bu->hullDrag;
        if (hull.x == 1.0f && hull.y == 1.0f && hull.z == 1.0f) {
            const float kLin = std::min(bu->linearDrag * submerged, maxK);
            if (kLin > 0.0f) {
                const Vec3 rel = rb->velocity - water;
                physics.apply_force(world, e, rel * (-rb->mass * kLin));
            }
        } else {
            // Each of the body's own axes has its own drag, each capped like the isotropic one.
            const Vec3 rel = rb->velocity - water;
            const Vec3 axes[3] = {ax / sx, ay / sy, az / sz};
            const auto coefficient = [&](float times) {
                const float t = times > 0.0f && std::isfinite(times) ? std::min(times, 100.0f) : 0.0f;
                return std::max(bu->linearDrag * t, 0.0f);
            };
            Vec3 force{};
            const float kSide = std::min(coefficient(hull.x) * submerged, maxK);
            if (kSide > 0.0f) force += axes[0] * (dot(rel, axes[0]) * (-rb->mass * kSide));
            const float kLong = std::min(coefficient(hull.z) * submerged, maxK);
            if (kLong > 0.0f) force += axes[2] * (dot(rel, axes[2]) * (-rb->mass * kLong));
            if (force != Vec3{}) physics.apply_force(world, e, force);
            // Along the hull's up axis it acts where the hull touches the water, so it damps pitching and rolling too,
            // which a planing hull needs in waves. Capped by how far out the points are: it never reverses a spin.
            const float mass = rb->mass;
            const Vec3 ex = fb.extent;
            const float pitch = mass * std::max(ex.y * ex.y + ex.z * ex.z, 1e-6f) / 12.0f;
            const float roll = mass * std::max(ex.x * ex.x + ex.y * ex.y, 1e-6f) / 12.0f;
            float along = 0.0f, across = 0.0f;
            for (const Wet& w : wet) {
                along = std::max(along, square(dot(w.point - fb.center, axes[2])));
                across = std::max(across, square(dot(w.point - fb.center, axes[0])));
            }
            const float upDrag =
                std::min(coefficient(hull.y), maxK / (1.0f + mass * along / pitch + mass * across / roll));
            if (upDrag > 0.0f) {
                const Vec3 spin = rb->angularVelocity * kDegToRad;
                const float each = mass * upDrag / float(fb.points.size());
                for (const Wet& w : wet) {
                    const Vec3 v = rel + cross(spin, w.point - fb.center);
                    const Vec3 drag = axes[1] * (dot(v, axes[1]) * (-each * w.fraction));
                    if (finite3(drag)) physics.apply_force_at_point(world, e, drag, w.point);
                }
            }
        }
        // Planing: the faster the hull goes ahead, the more the water lifts its bow.
        if (bu->planingLift > 0.0f && ay.y > 0.5f * sy) {
            const Vec3 forward = az / -sz;
            const float speed = dot(rb->velocity - water, forward);
            if (speed > kPlaningMinSpeed) {
                const float raw = 0.5f * bu->waterDensity * std::min(bu->planingLift, 10000.0f) * speed * speed;
                const float most = kPlaningMaxShare * rb->mass * g;
                const float wetness = std::min(submerged / kPlaningFullWet, 1.0f);
                const float up = std::min(raw, most) * wetness;
                if (std::isfinite(up) && up > 0.0f)
                    physics.apply_force_at_point(
                        world, e, Vec3{0, up, 0},
                        fb.center + forward * (kPlaningArm * fb.extent.z *
                                               clamp((kPlaningTrim - forward.y) / kPlaningTrim, 0.0f, 1.0f)));
            }
        }
        const float kAng = std::min(bu->angularDrag * submerged, maxK);
        if (kAng > 0.0f && rb->angularVelocity != Vec3{}) {
            // Spin in the body's own axes, against the inertia of a solid box of the body's bounding box (a stand-in: the solver's
            // own inertia is not exposed, and a box is within a factor of two of a capsule or sphere): the torque removes
            // about kAng * dt of the spin whatever the shape, so a long thin boat is as stable as a cube. The step that drags is
            // capped by kBuoyancyMaxDragStep, so a wrong inertia can slow the spin down, never reverse it.
            const Vec3 a0 = ax / sx, a1 = ay / sy, a2 = az / sz;
            const Vec3 w = rb->angularVelocity * kDegToRad;
            const Vec3 wl{dot(w, a0), dot(w, a1), dot(w, a2)};
            const float mass = rb->mass;
            const Vec3 ex = fb.extent;
            const Vec3 inertia{mass * (ex.y * ex.y + ex.z * ex.z) / 12.0f, mass * (ex.x * ex.x + ex.z * ex.z) / 12.0f,
                               mass * (ex.x * ex.x + ex.y * ex.y) / 12.0f};
            const Vec3 tl{-kAng * inertia.x * wl.x, -kAng * inertia.y * wl.y, -kAng * inertia.z * wl.z};
            physics.apply_torque(world, e, a0 * tl.x + a1 * tl.y + a2 * tl.z);
        }
    }
}

}  // namespace fa
