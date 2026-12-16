#include "water_ripples.h"

#include <algorithm>
#include <cmath>
#include <cstdlib>

#include "fa/scene/components.h"
#include "fa/scene/world.h"

namespace fa::render {

namespace {

constexpr float kWaveSpeed = 3.0f;  // m/s: how fast a ripple travels
constexpr float kDamping = 0.992f;  // the velocity kept per step: a ripple loses about half its height in 1.5 s
constexpr int kSpongeCells =
    10;  // the cells near the border that soak the waves up (no echo from the edge of the region)
constexpr float kSpongeLoss = 0.35f;  // of the velocity taken in the outermost cell of the sponge
constexpr float kSleep = 1.0e-4f;     // m: under this the field is flat again
// (c * step / cell)^2, the Courant number of the scheme: well under the 0.5 it needs.
constexpr float kCourant2 =
    (kWaveSpeed * float(kRippleStep) / kRippleCellSize) * (kWaveSpeed * float(kRippleStep) / kRippleCellSize);

constexpr int N = kRippleCells;

bool finite_f(float v) { return std::isfinite(v); }

Vec3 column(const Mat4& m, int c) { return {m.at(c, 0), m.at(c, 1), m.at(c, 2)}; }

}  // namespace

// ---- the field ----------------------------------------------------------------------------------------------------------------------

void WaterRippleField::clear() {
    h_.assign(std::size_t(N) * N, 0.0f);
    v_.assign(std::size_t(N) * N, 0.0f);
    energy_ = 0.0f;
}

void WaterRippleField::follow(double x, double z) {
    if (!std::isfinite(x) || !std::isfinite(z)) return;
    if (h_.empty()) clear();
    const double cx = x / double(kRippleCellSize),
                 cz = z / double(kRippleCellSize);  // the camera, in cells of the absolute grid
    auto corner = [&](double c) {
        return (long long)std::floor((c - 0.5 * N) / double(kRippleSnapCells) + 0.5) * kRippleSnapCells;
    };
    long long nx = corner(cx), nz = corner(cz);
    if (placed_) {
        // A little hysteresis: the region stays while the camera is still in the middle three quarters of it, so a camera standing on the
        // boundary between two snaps does not scroll the data back and forth.
        const double mid = 0.5 * double(N);
        const double keep = 0.75 * double(kRippleSnapCells);
        if (std::fabs(cx - (double(cellX_) + mid)) < keep) nx = cellX_;
        if (std::fabs(cz - (double(cellZ_) + mid)) < keep) nz = cellZ_;
    }
    if (!placed_) {
        cellX_ = nx;
        cellZ_ = nz;
        placed_ = true;
        return;
    }
    const long long dx = nx - cellX_, dz = nz - cellZ_;
    if (dx == 0 && dz == 0) return;
    if (std::llabs(dx) >= N || std::llabs(dz) >= N) {
        clear();
    } else if (active()) {
        std::vector<float> nh(h_.size(), 0.0f), nv(v_.size(), 0.0f);
        for (int z0 = 0; z0 < N; ++z0) {
            const long long sz = z0 + dz;
            if (sz < 0 || sz >= N) continue;
            for (int x0 = 0; x0 < N; ++x0) {
                const long long sx = x0 + dx;
                if (sx < 0 || sx >= N) continue;
                nh[std::size_t(z0) * N + std::size_t(x0)] = h_[std::size_t(sz) * N + std::size_t(sx)];
                nv[std::size_t(z0) * N + std::size_t(x0)] = v_[std::size_t(sz) * N + std::size_t(sx)];
            }
        }
        h_.swap(nh);
        v_.swap(nv);
    }
    cellX_ = nx;
    cellZ_ = nz;
}

bool WaterRippleField::splash(double x, double z, float radius, float amount) {
    if (!placed_ || !std::isfinite(x) || !std::isfinite(z) || !finite_f(radius) || !finite_f(amount)) return false;
    if (h_.empty()) clear();
    radius = std::clamp(radius, 0.1f, 6.0f);
    const double fx = (x - origin_x()) / double(kRippleCellSize), fz = (z - origin_z()) / double(kRippleCellSize);
    if (fx < 0.0 || fz < 0.0 || fx >= double(N) || fz >= double(N)) return false;
    const double rc = double(radius) / double(kRippleCellSize);
    const int x0 = std::max(1, int(std::floor(fx - rc - 0.5))), x1 = std::min(N - 2, int(std::ceil(fx + rc + 0.5)));
    const int z0 = std::max(1, int(std::floor(fz - rc - 0.5))), z1 = std::min(N - 2, int(std::ceil(fz + rc + 0.5)));
    const double r2 = double(radius) * double(radius);
    for (int zi = z0; zi <= z1; ++zi)
        for (int xi = x0; xi <= x1; ++xi) {
            const double dx = (double(xi) + 0.5 - fx) * double(kRippleCellSize),
                         dz = (double(zi) + 0.5 - fz) * double(kRippleCellSize);
            const double q = (dx * dx + dz * dz) / r2;
            if (q >= 1.0) continue;
            const float w = float((1.0 - q) * (1.0 - q));
            v_[std::size_t(zi) * N + std::size_t(xi)] += amount * w;
        }
    energy_ = std::max(energy_, 1.0f);
    return true;
}

void WaterRippleField::step() {
    if (h_.empty()) return;
    // v += k * laplacian(h) (the interior; the border is held at 0), then h += v: a leapfrog scheme of the wave equation
    for (int z = 1; z < N - 1; ++z)
        for (int x = 1; x < N - 1; ++x) {
            const std::size_t i = std::size_t(z) * N + std::size_t(x);
            const float lap = h_[i - 1] + h_[i + 1] + h_[i - N] + h_[i + N] - 4.0f * h_[i];
            const int edge = std::min({x, z, N - 1 - x, N - 1 - z});
            float damp = kDamping;
            if (edge < kSpongeCells) {
                const float t = 1.0f - float(edge) / float(kSpongeCells);
                damp *= 1.0f - kSpongeLoss * t * t;
            }
            v_[i] = (v_[i] + kCourant2 * lap) * damp;
        }
    float e = 0.0f;
    for (int z = 1; z < N - 1; ++z)
        for (int x = 1; x < N - 1; ++x) {
            const std::size_t i = std::size_t(z) * N + std::size_t(x);
            float h = h_[i] + v_[i];
            h = std::clamp(h, -kRippleMaxHeight, kRippleMaxHeight);
            h_[i] = h;
            e = std::max({e, std::fabs(h), 20.0f * std::fabs(v_[i])});
        }
    if (e < kSleep) {
        clear();  // flat again: the renderer stops uploading and binding it
        return;
    }
    energy_ = e;
}

int WaterRippleField::run_to(double time) {
    if (!std::isfinite(time)) return 0;
    if (clock_ < 0.0) {  // the first frame: the clock starts here
        clock_ = time;
        return 0;
    }
    if (time < clock_ - 1e-9) {  // the clock went back (a scene was loaded)
        clear();
        clock_ = time;
        return 0;
    }
    if (!active()) {
        clock_ = time;
        return 0;
    }
    const double steps = std::floor((time - clock_) / kRippleStep + 1e-9);
    int n = int(std::min(steps, double(kRippleMaxSteps)));
    if (steps > double(kRippleMaxSteps))
        clock_ = time;  // a long gap (a pause, a breakpoint): the ripples of a moment ago are gone
    else
        clock_ += double(n) * kRippleStep;
    int done = 0;
    for (; done < n && active(); ++done) step();
    return done;
}

void WaterRippleField::pack(std::vector<float>& texels) const {
    texels.assign(std::size_t(N) * N * 4, 0.0f);
    if (h_.empty()) return;
    const float inv = 1.0f / (2.0f * kRippleCellSize);
    for (int z = 0; z < N; ++z)
        for (int x = 0; x < N; ++x) {
            const std::size_t i = std::size_t(z) * N + std::size_t(x);
            const float hl = h_[i - (x > 0 ? 1 : 0)], hr = h_[i + (x < N - 1 ? 1 : 0)];
            const float hd = h_[i - (z > 0 ? std::size_t(N) : 0)], hu = h_[i + (z < N - 1 ? std::size_t(N) : 0)];
            float* t = &texels[i * 4];
            t[0] = h_[i];
            t[1] = (hr - hl) * inv;
            t[2] = (hu - hd) * inv;
            t[3] = 0.0f;
        }
}

float WaterRippleField::height_at(double x, double z) const {
    if (!placed_ || h_.empty()) return 0.0f;
    const int cx = int(std::floor((x - origin_x()) / double(kRippleCellSize)));
    const int cz = int(std::floor((z - origin_z()) / double(kRippleCellSize)));
    if (cx < 0 || cz < 0 || cx >= N || cz >= N) return 0.0f;
    return h_[std::size_t(cz) * N + std::size_t(cx)];
}

float WaterRippleField::max_height() const {
    float m = 0.0f;
    for (float h : h_) m = std::max(m, std::fabs(h));
    return m;
}

// ---- the sources --------------------------------------------------------------------------------------------------------------------

float ripple_splash_amount(float vertical, float horizontal, bool leaving) {
    if (!finite_f(vertical) || !finite_f(horizontal)) return 0.0f;
    const float a = 0.003f * (std::fabs(vertical) + 0.3f * std::fabs(horizontal));
    return std::clamp(leaving ? 0.6f * a : a, 0.0f, kRippleMaxSplash);
}

float ripple_wake_amount(float speed, float vertical, double dt) {
    if (!finite_f(speed) || !finite_f(vertical) || !(dt > 0.0)) return 0.0f;
    const float a = (0.06f * std::min(std::fabs(speed), 12.0f) + 0.03f * std::min(std::fabs(vertical), 10.0f)) *
                    float(std::min(dt, 0.1));
    return std::clamp(a, 0.0f, kRippleMaxSplash);
}

namespace {

// What a body is for the surface: where its middle is (absolute), how far it reaches up and down from it and sideways.
struct BodyShape {
    Vec3 center{};  // local world coordinates
    float halfY = 0.5f;
    float halfXZ = 0.5f;
    bool ok = false;
};

BodyShape body_shape(const World& cw, Entity e) {
    BodyShape s;
    const Mat4 m = cw.world_matrix(e);
    const Vec3 ax = column(m, 0), ay = column(m, 1), az = column(m, 2);
    const float sx = length(ax), sy = length(ay), sz = length(az);
    if (!(sx > 1e-6f && sy > 1e-6f && sz > 1e-6f) || !std::isfinite(sx + sy + sz)) return s;
    s.center = m.translation();
    s.halfY = 0.5f * sy;
    s.halfXZ = 0.5f * std::max(sx, sz);
    if (const CharacterController3D* cc = cw.get<CharacterController3D>(e)) {
        s.center = m.transform_point(cc->center);
        s.halfXZ = std::fabs(cc->radius) * std::max(sx, sz);
        s.halfY = 0.5f * std::max(std::fabs(cc->height), 2.0f * std::fabs(cc->radius)) * sy;
        s.ok = true;
        return s;
    }
    if (const Collider3D* col = cw.get<Collider3D>(e)) {
        if (col->enabled && col->isTrigger) return s;  // a trigger volume is not a body
        if (col->enabled) {
            s.center = m.transform_point(col->offset);
            switch (col->shape) {
                case ColliderShape3D::Box:
                    s.halfY = 0.5f * std::fabs(col->size.y) * sy;
                    s.halfXZ = 0.5f * std::max(std::fabs(col->size.x) * sx, std::fabs(col->size.z) * sz);
                    break;
                case ColliderShape3D::Sphere: {
                    const float r = std::fabs(col->radius) * std::max({sx, sy, sz});
                    s.halfY = r;
                    s.halfXZ = r;
                    break;
                }
                case ColliderShape3D::Capsule: {
                    const float r = std::fabs(col->radius);
                    s.halfY = 0.5f * std::max(std::fabs(col->height), 2.0f * r) * sy;
                    s.halfXZ = r * std::max(sx, sz);
                    break;
                }
                case ColliderShape3D::Heightfield: return s;  // terrain: it never moves through the water
                case ColliderShape3D::Convex:
                case ColliderShape3D::Mesh:
                    break;  // the size of the model is not known here: the entity's scale stands for it
            }
        }
    }
    s.ok = std::isfinite(s.center.x + s.center.y + s.center.z) && std::isfinite(s.halfY + s.halfXZ);
    s.halfY = std::max(s.halfY, 0.02f);
    s.halfXZ = std::max(s.halfXZ, 0.02f);
    return s;
}

}  // namespace

int WaterRippleSources::emit(World& world, WaterCache& cache, WaterRippleField& field, double time) {
    ++tick_;
    if (!field.placed() || !std::isfinite(time)) return 0;
    const World& cw = world;
    const DVec3 origin = world.origin();
    std::vector<Entity> list;
    world.each<RigidBody3D>([&](Entity e, RigidBody3D& rb) {
        if (rb.type != BodyType::Static) list.push_back(e);
    });
    world.each<CharacterController3D>([&](Entity e, CharacterController3D&) { list.push_back(e); });
    std::sort(list.begin(), list.end(), [](Entity a, Entity b) { return a.bits() < b.bits(); });
    list.erase(std::unique(list.begin(), list.end(), [](Entity a, Entity b) { return a.bits() == b.bits(); }),
               list.end());

    const double half = 0.5 * double(kRippleCells) * double(kRippleCellSize);
    const double cx = field.origin_x() + half, cz = field.origin_z() + half;
    int made = 0, looked = 0;
    for (const Entity e : list) {
        if (looked >= kRippleMaxBodies) break;
        if (!cw.alive(e) || cw.pending_destroy(e) || !cw.active_in_hierarchy(e)) continue;
        {  // the cheap test first (a position, no matrix of the body): far from the region, nothing else of it is looked at
            const Vec3 at = cw.world_position(e);
            if (!std::isfinite(at.x + at.y + at.z)) continue;
            if (std::fabs(origin.x + double(at.x) - cx) > half + kRippleBodyMargin ||
                std::fabs(origin.z + double(at.z) - cz) > half + kRippleBodyMargin)
                continue;
        }
        const BodyShape s = body_shape(cw, e);
        if (!s.ok) continue;
        const double ax = origin.x + double(s.center.x), ay = origin.y + double(s.center.y),
                     az = origin.z + double(s.center.z);
        const double reach = double(s.halfXZ) + 2.0;
        if (std::fabs(ax - cx) > half + reach || std::fabs(az - cz) > half + reach) continue;
        ++looked;
        const std::optional<WaterSample> ws = water_sample_at(cw, s.center, &cache);
        if (!ws) continue;
        const Water* water = cw.get<Water>(ws->water);
        if (!water || !water->ripples) continue;
        // Which side of the surface the body is on: above it, in it (it reaches the surface), below it.
        const float rel = s.center.y - ws->height;
        const int side = rel > s.halfY ? 1 : (rel < -s.halfY ? -1 : 0);
        Seen& prev = seen_[e.bits()];
        const Seen before = prev;
        const bool known = before.tick + 1 == tick_ && before.time < time;  // seen in the frame before this one
        const double dt = time - before.time;
        prev.time = time;
        prev.x = ax;
        prev.y = ay;
        prev.z = az;
        prev.side = side;
        prev.tick = tick_;
        if (!known || dt > 0.5) continue;  // the first sight of a body, or a long pause: no speed to speak of
        const double vx = (ax - before.x) / dt, vy = (ay - before.y) / dt, vz = (az - before.z) / dt;
        const float hs = float(std::sqrt(vx * vx + vz * vz));
        const float radius = std::clamp(0.9f * s.halfXZ, 0.25f, 3.0f);
        if (side != before.side) {  // it entered, left or went through the surface in this frame
            const float amount = ripple_splash_amount(float(vy), hs, before.side == 0);
            if (amount > 1e-5f && field.splash(ax, az, radius, amount)) ++made;
        } else if (side == 0) {  // it moves through the surface: a wake along the way it made
            const float amount = ripple_wake_amount(hs, float(std::fabs(vy)), dt);
            if (amount <= 1e-5f) continue;
            const double len = std::sqrt((ax - before.x) * (ax - before.x) + (az - before.z) * (az - before.z));
            const int pieces = int(std::clamp(std::ceil(len / (0.5 * double(radius))), 1.0, 16.0));
            for (int p = 0; p < pieces; ++p) {
                const double f = (double(p) + 0.5) / double(pieces);
                if (field.splash(before.x + (ax - before.x) * f, before.z + (az - before.z) * f, radius,
                                 amount / float(pieces)))
                    ++made;
            }
        }
    }
    // The bodies not seen this frame are forgotten (a body that left the region, was disabled or destroyed starts again when it comes back).
    for (auto it = seen_.begin(); it != seen_.end();) {
        if (it->second.tick != tick_)
            it = seen_.erase(it);
        else
            ++it;
    }
    return made;
}

float ripple_request_amount(float strength) {
    if (!finite_f(strength)) return 0.0f;
    return std::clamp(strength, 0.0f, 1.0f) * kRippleMaxSplash;
}

int apply_ripple_requests(World& world, WaterRippleField& field, double time) {
    std::vector<WaterRippleRequest> requests = water_ripple_queue(world).take();
    if (requests.empty() || !field.placed() || !std::isfinite(time)) return 0;
    const World& cw = world;
    int made = 0;
    for (const WaterRippleRequest& r : requests) {
        if (time - r.time > kWaterRippleMaxAge) continue;  // asked while nothing drew (a headless run): nobody saw it
        if (!cw.alive(r.water) || cw.pending_destroy(r.water) || !cw.active_in_hierarchy(r.water)) continue;
        const Water* water = cw.get<Water>(r.water);
        if (!water || !water->ripples) continue;
        const float amount = ripple_request_amount(r.strength);
        if (amount > 0.0f && field.splash(r.x, r.z, r.radius, amount)) ++made;
    }
    return made;
}

}  // namespace fa::render
