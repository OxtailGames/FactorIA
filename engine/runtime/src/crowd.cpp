#include "fa/runtime/crowd.h"

#include <algorithm>
#include <bit>
#include <cmath>
#include <cstdlib>
#include <format>
#include <map>
#include <string>

#include "fa/core/det_math.h"
#include "fa/core/log.h"
#include "fa/physics/avoidance.h"
#include "fa/physics/nav.h"
#include "fa/scene/camera_query.h"
#include "fa/scene/skeleton.h"

namespace fa {

namespace {

constexpr std::int64_t kMaxRasterCells = std::int64_t(64)
                                         << 20;  // cells visited by one rebuild of one grid, all blockers together
constexpr float kAgentCentre = 0.9f;             // metres above the floor: where the camera distance is measured
constexpr float kCullMargin = 2.0f;              // metres: an agent's own size around its position in the view test

std::uint64_t mix64(std::uint64_t z) {
    z += 0x9e3779b97f4a7c15ull;
    z = (z ^ (z >> 30)) * 0xbf58476d1ce4e5b9ull;
    z = (z ^ (z >> 27)) * 0x94d049bb133111ebull;
    return z ^ (z >> 31);
}

struct Hash {
    std::uint64_t h = 1469598103934665603ull;
    void u32(std::uint32_t v) {
        h ^= v;
        h *= 1099511628211ull;
    }
    void f(float v) { u32(std::bit_cast<std::uint32_t>(v)); }
};

bool finite2(Vec2 v) { return std::isfinite(v.x) && std::isfinite(v.y); }
float len2(Vec2 v) { return std::sqrt(v.x * v.x + v.y * v.y); }
float dot2(Vec2 a, Vec2 b) { return a.x * b.x + a.y * b.y; }
Vec3 column(const Mat4& m, int c) { return {m.at(c, 0), m.at(c, 1), m.at(c, 2)}; }

// A finite number of at most 1e6 in a JSON array of three: a point of a box or a goal.
bool read_point(const Json& j, Vec3& out) {
    if (!j.is_array() || j.size() != 3) return false;
    float v[3];
    for (std::size_t i = 0; i < 3; ++i) {
        if (!j[i].is_number()) return false;
        const double d = j[i].get<double>();
        if (!std::isfinite(d) || std::fabs(d) > 1.0e6) return false;
        v[i] = float(d);
    }
    out = {v[0], v[1], v[2]};
    return true;
}

// {"min": [x, y, z], "max": [x, y, z]} -> lo <= hi per axis; false when the object does not hold a box.
bool read_box(const Json& j, Vec3& lo, Vec3& hi) {
    if (!j.is_object()) return false;
    const auto a = j.find("min");
    const auto b = j.find("max");
    if (a == j.end() || b == j.end()) return false;
    Vec3 p, q;
    if (!read_point(*a, p) || !read_point(*b, q)) return false;
    lo = {std::min(p.x, q.x), std::min(p.y, q.y), std::min(p.z, q.z)};
    hi = {std::max(p.x, q.x), std::max(p.y, q.y), std::max(p.z, q.z)};
    return true;
}

// Every per-agent array of the runtime as long as `position` (what an agent that appeared gets: the defaults; its previous place is its place).
void resize_agents(CrowdRuntime& rt) {
    const std::size_t n = rt.position.size();
    rt.velocity.resize(n, Vec3{0, 0, 0});
    rt.facing.resize(n, 0.0f);
    rt.phase.resize(n, 0.0f);
    rt.clipIndex.resize(n, 0u);
    rt.tint.resize(n, 0xFFFFFFu);
    rt.tier.resize(n, CrowdTier::Full);
    rt.alive.resize(n, std::uint8_t(1));
    rt.speedFactor.resize(n, 1.0f);
    rt.stuckTime.resize(n, 0.0f);
    rt.arrived.resize(n, std::uint8_t(0));
    const std::size_t hadPos = std::min(rt.prevPosition.size(), n), hadYaw = std::min(rt.prevFacing.size(), n);
    rt.prevPosition.resize(n);
    rt.prevFacing.resize(n);
    for (std::size_t i = hadPos; i < n; ++i) rt.prevPosition[i] = rt.position[i];
    for (std::size_t i = hadYaw; i < n; ++i) rt.prevFacing[i] = rt.facing[i];
}

void remove_all_agents(CrowdRuntime& rt) {
    rt.position.clear();
    rt.velocity.clear();
    rt.facing.clear();
    rt.phase.clear();
    rt.clipIndex.clear();
    rt.tint.clear();
    rt.tier.clear();
    rt.alive.clear();
    rt.speedFactor.clear();
    rt.stuckTime.clear();
    rt.arrived.clear();
    rt.prevPosition.clear();
    rt.prevFacing.clear();
}

std::string entity_name(const World& w, Entity e) {
    const EntityInfo* info = w.get<EntityInfo>(e);
    return info ? info->id : std::string("?");
}

// The part of a static collider that matters to walkers: its footprint on the ground plane (x, z) and the heights it spans.
struct Footprint {
    bool obb =
        true;  // true: a rectangle (centre, two unit axes, half sizes); false: a segment a-b widened by r (a sphere has a == b)
    Vec2 c{}, ax{1, 0}, az{0, 1}, half{};
    Vec2 a{}, b{};
    float r = 0.0f;
    float minY = 0.0f, maxY = 0.0f;
    Vec2 lo{}, hi{};  // the box around the footprint (before an agent's radius)
};

// Distance from the point p to the footprint (0 inside).
float footprint_distance(const Footprint& f, Vec2 p) {
    if (f.obb) {
        const Vec2 d = p - f.c;
        const float lx = std::fabs(dot2(d, f.ax)) - f.half.x;
        const float lz = std::fabs(dot2(d, f.az)) - f.half.y;
        const float ox = std::max(lx, 0.0f), oz = std::max(lz, 0.0f);
        return std::sqrt(ox * ox + oz * oz);
    }
    const Vec2 ab = f.b - f.a;
    const float l2 = dot2(ab, ab);
    const float t = l2 > 1.0e-12f ? std::clamp(dot2(p - f.a, ab) / l2, 0.0f, 1.0f) : 0.0f;
    const Vec2 q = f.a + ab * t;
    return std::max(len2(p - q) - f.r, 0.0f);
}

}  // namespace

// ------------------------------------------------------------------------------------------------------------ state ---

struct CrowdSystem::Impl {
    struct CameraView {
        bool valid = false;
        Vec3 origin{};
        Vec3 forward{0, 0, 1};
        float cosHalf = 1.0f, sinHalf = 0.0f;
        float farPlane = 1.0e30f;
    };

    // Everything the system keeps for one Crowd between steps (never saved: it is rebuilt from the component and the static colliders).
    struct State {
        // geometry
        std::uint64_t gridSig = 0, goalSig = 0;
        std::shared_ptr<NavCostGrid> grid;
        std::vector<std::uint8_t> solid;  // 1 = blocked, per cell, row-major
        int cols = 0, rows = 0, blockedCells = 0;
        float cs = 0.5f, minX = 0, maxX = 0, minZ = 0, maxZ = 0, floorY = 0;
        Vec3 spawnLo{}, spawnHi{};
        std::vector<std::unique_ptr<NavFlowField>> fields;
        std::vector<Vec2> goals;  // x, z of each flow field
        // lifetime
        int lastCount = -1;  // Crowd.count the agents were spawned for (-1: not known yet)
        std::uint32_t spawnCounter = 0;
        bool hurry = false;
        bool warnedCap = false, warnedGrid = false, warnedField = false, warnedClips = false, warnedRaster = false;
        bool warnedSpawnArea = false, warnedBounds = false, warnedGoals = false, warnedGoal = false;
        // clips: the model and `clips` the durations below were read for
        bool clipsKnown = false;
        std::string clipModel;
        Json clipNames;
        float clipDuration[3] = {1.0f, 1.0f, 1.0f};
        // per agent, parallel to the CrowdRuntime vectors (what changes an agent's motion is in CrowdRuntime itself)
        std::vector<float> dist;
        // scratch
        std::vector<std::int32_t> live;
        std::vector<Vec2> goalScratch;
        std::vector<Vec2> pos, vel, pref, out, before;
        std::vector<float> rad;
        AvoidanceSolver solver;
        // what the last update saw
        int stuckCount = 0;
        int visible = 0;
        double meanSpeed = 0.0;
        std::uint64_t order = 0;
    };

    // update()'s lists, kept between steps so a step allocates nothing once they are big enough.
    struct Cand {
        float d;
        std::uint64_t crowd;
        std::uint32_t idx;
    };
    std::vector<Entity> owners;
    std::vector<std::pair<Crowd*, State*>> drawn;
    std::vector<Cand> cands;
    std::vector<Crowd*> byOrder;

    std::map<std::uint64_t, std::unique_ptr<State>> states;
    std::vector<Footprint> blockers;
    std::uint64_t blockerSig = 0;
    bool collected = false;
    bool warnedMesh = false;
    std::uint64_t lastCandidates = 0, lastAgents = 0, gridBuilds = 0;

    State& state_of(Entity e) {
        auto& slot = states[e.bits()];
        if (!slot) slot = std::make_unique<State>();
        return *slot;
    }
    const State* find_state(Entity e) const {
        const auto it = states.find(e.bits());
        return it == states.end() ? nullptr : it->second.get();
    }

    void collect_blockers(World& world);
    void prepare(World& world, Entity e, Crowd& c, State& st);
    void sync_arrays(Crowd& c, State& st);
    void refresh_clips(Crowd& c, State& st, const World& world, Entity e);
    void start(World& world, Entity e, Crowd& c, State& st, const CrowdLimits& limits);
    int spawn_agents(World& world, Entity e, Crowd& c, State& st, int n, Vec3 lo, Vec3 hi, const CrowdLimits& limits,
                     bool& capped, int& cap);
    void simulate(Crowd& c, State& st, float dt);
    void assign_tiers(Crowd& c, State& st, const CameraView& cam, const CrowdLimits& limits);
    CameraView camera_view(World& world) const;
    bool solid_at(const State& st, Vec2 p) const;
};

CrowdSystem::CrowdSystem() : impl_(std::make_unique<Impl>()) {}

void CrowdSystem::save(Saved& out) const {
    out.crowds.resize(impl_->states.size());
    std::size_t i = 0;
    for (const auto& [bits, st] : impl_->states) {
        Saved::Crowd& c = out.crowds[i++];
        c.entity = bits;
        c.order = st->order;
        c.lastCount = st->lastCount;
        c.spawnCounter = st->spawnCounter;
        c.hurry = st->hurry;
        c.dist = st->dist;
    }
}

void CrowdSystem::load(const Saved& from) {
    // Both are in entity order: what is not in the image goes, the rest takes its values (and keeps its grid, which is
    // built again only if the World's colliders differ).
    std::size_t i = 0;
    for (auto it = impl_->states.begin(); it != impl_->states.end();) {
        while (i < from.crowds.size() && from.crowds[i].entity < it->first) ++i;
        if (i < from.crowds.size() && from.crowds[i].entity == it->first)
            ++it;
        else
            it = impl_->states.erase(it);
    }
    for (const Saved::Crowd& c : from.crowds) {
        auto& slot = impl_->states[c.entity];
        if (!slot) slot = std::make_unique<Impl::State>();
        slot->order = c.order;
        slot->lastCount = c.lastCount;
        slot->spawnCounter = c.spawnCounter;
        slot->hurry = c.hurry;
        slot->dist = c.dist;
    }
}
CrowdSystem::~CrowdSystem() = default;

void CrowdSystem::clear() {
    impl_->states.clear();
    impl_->blockers.clear();
    impl_->blockerSig = 0;
    impl_->collected = false;
    impl_->warnedMesh = false;
    impl_->owners.clear();
    impl_->drawn.clear();
    impl_->cands.clear();
    impl_->byOrder.clear();
    impl_->gridBuilds = 0;
    impl_->lastCandidates = impl_->lastAgents = 0;
}

std::uint64_t CrowdSystem::last_candidates() const { return impl_->lastCandidates; }
std::uint64_t CrowdSystem::last_agents() const { return impl_->lastAgents; }
std::uint64_t CrowdSystem::grid_builds() const { return impl_->gridBuilds; }

// ------------------------------------------------------------------------------------------------------- colliders ---

// The static colliders as footprints. Static = no body, or a Static one, and no character controller; a trigger, a disabled collider, a
// navWalkable one (a floor) and an inactive entity do not count. Convex and mesh colliders and heightfields are not rasterized: a mesh is
// as often a floor as a wall, and the engine cannot tell which from here (one WARN the first time one is met).
void CrowdSystem::Impl::collect_blockers(World& world) {
    if (collected) return;
    collected = true;
    blockers.clear();
    Hash sig;
    world.each<Collider3D>([&](Entity e, Collider3D& col) {
        if (!col.enabled || col.isTrigger || col.navWalkable) return;
        if (const RigidBody3D* rb = world.get<RigidBody3D>(e); rb && rb->type != BodyType::Static) return;
        if (world.has<CharacterController3D>(e)) return;
        if (world.pending_destroy(e) || !world.active_in_hierarchy(e)) return;
        if (col.shape == ColliderShape3D::Convex || col.shape == ColliderShape3D::Mesh) {
            if (!warnedMesh) {
                warnedMesh = true;
                FA_WARN(
                    "crowd",
                    "the {} collider of entity '{}' is not an obstacle for a Crowd (only box, sphere and capsule "
                    "colliders are); "
                    "put a box collider with navObstacle on it, or a box around it, to make the agents walk around it",
                    col.shape == ColliderShape3D::Mesh ? "mesh" : "convex", entity_name(world, e));
            }
            return;
        }
        if (col.shape == ColliderShape3D::Heightfield) return;
        const Mat4 m = world.world_matrix(e);
        const Vec3 centre = m.transform_point(col.offset);
        const Vec3 ex = column(m, 0), ey = column(m, 1), ez = column(m, 2);
        Footprint f;
        if (col.shape == ColliderShape3D::Box) {
            const Vec3 hx = ex * (std::fabs(col.size.x) * 0.5f), hy = ey * (std::fabs(col.size.y) * 0.5f),
                       hz = ez * (std::fabs(col.size.z) * 0.5f);
            const float ext = std::fabs(hx.y) + std::fabs(hy.y) + std::fabs(hz.y);
            f.minY = centre.y - ext;
            f.maxY = centre.y + ext;
            f.c = {centre.x, centre.z};
            const float tilt = std::fabs(hx.y) + std::fabs(hz.y);
            const float lx = std::sqrt(hx.x * hx.x + hx.z * hx.z), lz = std::sqrt(hz.x * hz.x + hz.z * hz.z);
            if (tilt <= 1.0e-4f * (1.0f + lx + lz) && lx > 1.0e-6f && lz > 1.0e-6f) {
                f.obb = true;
                f.ax = {hx.x / lx, hx.z / lx};
                f.az = {hz.x / lz, hz.z / lz};
                f.half = {lx, lz};
            } else {
                f.obb = true;
                f.ax = {1, 0};
                f.az = {0, 1};
                f.half = {std::fabs(hx.x) + std::fabs(hy.x) + std::fabs(hz.x),
                          std::fabs(hx.z) + std::fabs(hy.z) + std::fabs(hz.z)};
            }
            f.lo = {f.c.x - (std::fabs(f.ax.x) * f.half.x + std::fabs(f.az.x) * f.half.y),
                    f.c.y - (std::fabs(f.ax.y) * f.half.x + std::fabs(f.az.y) * f.half.y)};
            f.hi = {f.c.x + (std::fabs(f.ax.x) * f.half.x + std::fabs(f.az.x) * f.half.y),
                    f.c.y + (std::fabs(f.ax.y) * f.half.x + std::fabs(f.az.y) * f.half.y)};
        } else {
            const float sx = length(ex), sy = length(ey), sz = length(ez);
            f.obb = false;
            if (col.shape == ColliderShape3D::Sphere) {
                f.r = std::fabs(col.radius) * std::max({sx, sy, sz});
                f.a = f.b = {centre.x, centre.z};
                f.minY = centre.y - f.r;
                f.maxY = centre.y + f.r;
            } else {
                f.r = std::fabs(col.radius) * std::max(sx, sz);
                const float halfH = std::max(std::fabs(col.height) * sy * 0.5f, f.r);
                const Vec3 axis = sy > 1.0e-9f ? ey * (1.0f / sy) : Vec3{0, 1, 0};
                const Vec3 pa = centre + axis * (halfH - f.r), pb = centre - axis * (halfH - f.r);
                f.a = {pa.x, pa.z};
                f.b = {pb.x, pb.z};
                f.minY = std::min(pa.y, pb.y) - f.r;
                f.maxY = std::max(pa.y, pb.y) + f.r;
            }
            f.lo = {std::min(f.a.x, f.b.x) - f.r, std::min(f.a.y, f.b.y) - f.r};
            f.hi = {std::max(f.a.x, f.b.x) + f.r, std::max(f.a.y, f.b.y) + f.r};
        }
        if (!(std::isfinite(f.minY) && std::isfinite(f.maxY) && finite2(f.lo) && finite2(f.hi))) return;
        blockers.push_back(f);
        sig.u32(f.obb ? 1u : 2u);
        for (const float v : {f.c.x, f.c.y, f.ax.x, f.ax.y, f.az.x, f.az.y, f.half.x, f.half.y, f.a.x, f.a.y, f.b.x,
                              f.b.y, f.r, f.minY, f.maxY})
            sig.f(v);
    });
    blockerSig = sig.h;
}

// ------------------------------------------------------------------------------------------------------------ grid ---

// The navigation grid of the Crowd (rebuilt when its geometry or a static collider changed) and its flow fields (rebuilt when the goals
// or the grid changed).
void CrowdSystem::Impl::prepare(World& world, Entity e, Crowd& c, State& st) {
    collect_blockers(world);
    const Vec3 at = world.world_position(e);
    const bool atFinite = std::isfinite(at.x) && std::isfinite(at.y) && std::isfinite(at.z);
    const Vec3 origin = atFinite ? at : Vec3{0, 0, 0};
    // An empty box is the documented default; a box that is there and cannot be read is a mistake: one warning says which field, what is
    // wrong and what the field looks like (the default is used meanwhile).
    auto warn_box = [&](bool& warned, const char* field, const Json& j, const char* fallback) {
        if (warned) return;
        warned = true;
        const std::string text = j.dump();
        FA_WARN("crowd",
                "Crowd '{}': `{}` is {} but must be {{\"min\": [x, y, z], \"max\": [x, y, z]}} (finite numbers of at "
                "most 1000000, "
                "metres); {} is used instead.",
                entity_name(world, e), field, text.size() > 80 ? text.substr(0, 80) + "..." : text, fallback);
    };
    auto box_is_empty = [](const Json& j) { return j.is_null() || (j.is_object() && j.empty()); };
    Vec3 lo{}, hi{};
    if (!read_box(c.spawnArea, lo, hi)) {
        if (!box_is_empty(c.spawnArea))
            warn_box(st.warnedSpawnArea, "spawnArea", c.spawnArea, "a box of 10 m around the entity");
        lo = {origin.x - 5.0f, origin.y, origin.z - 5.0f};
        hi = {origin.x + 5.0f, origin.y, origin.z + 5.0f};
    }
    Vec3 blo{}, bhi{};
    if (!read_box(c.bounds, blo, bhi)) {
        if (!box_is_empty(c.bounds))
            warn_box(st.warnedBounds, "bounds", c.bounds, "the spawn area grown by 20 m on x and z");
        blo = {lo.x - 20.0f, lo.y, lo.z - 20.0f};
        bhi = {hi.x + 20.0f, hi.y, hi.z + 20.0f};
    }
    const float radius = std::isfinite(c.radius) ? std::clamp(c.radius, 0.01f, 50.0f) : 0.3f;
    float cs = std::isfinite(c.cellSize) ? std::clamp(c.cellSize, 0.05f, 1000.0f) : 0.5f;
    const float w = std::max(bhi.x - blo.x, cs), d = std::max(bhi.z - blo.z, cs);
    auto cells_for = [&](float size, float cell) {
        return std::max<std::int64_t>(1, std::int64_t(std::ceil(size / cell)));
    };
    std::int64_t cols = cells_for(w, cs), rows = cells_for(d, cs);
    if (cols * rows > kCrowdMaxGridCells) {
        const float grow = std::sqrt(float(cols * rows) / float(kCrowdMaxGridCells)) * 1.01f;
        const float want = cs * grow;
        if (!st.warnedGrid) {
            st.warnedGrid = true;
            FA_WARN("crowd",
                    "Crowd '{}': the area {} x {} m at cellSize {} would need {} grid cells (the most is {}); the "
                    "cells are {} m wide "
                    "instead. Make `bounds` smaller or `cellSize` larger.",
                    entity_name(world, e), w, d, cs, cols * rows, kCrowdMaxGridCells, want);
        }
        cs = want;
        cols = cells_for(w, cs);
        rows = cells_for(d, cs);
        while (cols * rows > kCrowdMaxGridCells) {
            cs *= 1.05f;
            cols = cells_for(w, cs);
            rows = cells_for(d, cs);
        }
    }
    const float floorY = lo.y;
    Hash sig;
    for (const float v : {blo.x, bhi.x, blo.z, bhi.z, cs, radius, floorY}) sig.f(v);
    sig.u32(std::uint32_t(blockers.size()));
    sig.u32(std::uint32_t(blockerSig));
    sig.u32(std::uint32_t(blockerSig >> 32));
    st.spawnLo = lo;
    st.spawnHi = hi;
    st.floorY = floorY;
    const bool gridChanged = !st.grid || sig.h != st.gridSig;
    if (gridChanged) {
        st.gridSig = sig.h;
        st.cols = int(cols);
        st.rows = int(rows);
        st.cs = cs;
        st.minX = blo.x;
        st.maxX = blo.x + float(cols) * cs;
        st.maxZ = bhi.z;
        st.minZ = bhi.z - float(rows) * cs;
        std::vector<float> costs(std::size_t(cols * rows), 1.0f);
        st.solid.assign(costs.size(), 0);
        std::int64_t work = 0;
        for (const Footprint& f : blockers) {
            if (!(f.maxY > floorY + kCrowdStepHeight) || !(f.minY < floorY + kCrowdAgentHeight)) continue;
            const double c0d = std::floor((double(f.lo.x) - radius - st.minX) / cs),
                         c1d = std::floor((double(f.hi.x) + radius - st.minX) / cs);
            const double r0d = std::floor((double(st.maxZ) - (double(f.hi.y) + radius)) / cs),
                         r1d = std::floor((double(st.maxZ) - (double(f.lo.y) - radius)) / cs);
            const int c0 = int(std::clamp(c0d, 0.0, double(cols - 1))),
                      c1 = int(std::clamp(c1d, 0.0, double(cols - 1)));
            const int r0 = int(std::clamp(r0d, 0.0, double(rows - 1))),
                      r1 = int(std::clamp(r1d, 0.0, double(rows - 1)));
            if (c1d < 0 || c0d > double(cols - 1) || r1d < 0 || r0d > double(rows - 1)) continue;
            for (int r = r0; r <= r1; ++r) {
                for (int cc = c0; cc <= c1; ++cc) {
                    if (++work > kMaxRasterCells) break;
                    const Vec2 centre{st.minX + (float(cc) + 0.5f) * cs, st.maxZ - (float(r) + 0.5f) * cs};
                    if (footprint_distance(f, centre) <= radius) {
                        const std::size_t i = std::size_t(r) * std::size_t(cols) + std::size_t(cc);
                        costs[i] = -1.0f;
                        st.solid[i] = 1;
                    }
                }
                if (work > kMaxRasterCells) break;
            }
            if (work > kMaxRasterCells) {
                if (!st.warnedRaster) {
                    st.warnedRaster = true;
                    FA_WARN("crowd",
                            "Crowd '{}': the static colliders cover more than {} grid cells in all; the rest are "
                            "ignored. Use a larger "
                            "cellSize or a smaller `bounds`.",
                            entity_name(world, e), kMaxRasterCells);
                }
                break;
            }
        }
        st.blockedCells = 0;
        for (const std::uint8_t s : st.solid) st.blockedCells += s;
        st.grid = std::make_shared<NavCostGrid>(int(cols), int(rows), Vec2{st.minX, st.maxZ}, Vec2{cs, cs}, 1.0f);
        st.grid->assign(costs);
        st.fields.clear();
        st.goalSig = 0;
        ++gridBuilds;
    }

    // The goals: `goals` (valid points, at most kCrowdMaxGoals) or `goal`.
    std::vector<Vec2>& goals = st.goalScratch;
    goals.clear();
    if (c.goals.is_array()) {
        for (std::size_t i = 0; i < c.goals.size() && goals.size() < std::size_t(kCrowdMaxGoals); ++i) {
            Vec3 g;
            if (read_point(c.goals[i], g)) {
                goals.push_back({g.x, g.z});
            } else if (!st.warnedGoals) {
                st.warnedGoals = true;
                const std::string text = c.goals[i].dump();
                FA_WARN("crowd",
                        "Crowd '{}': `goals`/{} is {} but must be [x, y, z] (finite numbers of at most 1000000, "
                        "metres); that goal is "
                        "left out.",
                        entity_name(world, e), i, text.size() > 80 ? text.substr(0, 80) + "..." : text);
            }
        }
    } else if (!c.goals.is_null() && !st.warnedGoals) {
        st.warnedGoals = true;
        FA_WARN("crowd", "Crowd '{}': `goals` must be a list of [x, y, z] points, not {}; `goal` is used instead.",
                entity_name(world, e), c.goals.dump().substr(0, 80));
    }
    if (goals.empty()) {
        const Vec3 g = c.goal;
        const bool ok =
            std::isfinite(g.x) && std::isfinite(g.z) && std::fabs(g.x) <= 1.0e6f && std::fabs(g.z) <= 1.0e6f;
        if (!ok && !st.warnedGoal) {
            st.warnedGoal = true;
            FA_WARN("crowd",
                    "Crowd '{}': `goal` [{}, {}, {}] is not a finite point of at most 1000000 metres; the agents walk "
                    "to [0, 0, 0] "
                    "instead. Set `goal` to a point [x, y, z].",
                    entity_name(world, e), g.x, g.y, g.z);
        }
        goals.push_back(ok ? Vec2{g.x, g.z} : Vec2{0, 0});
    }
    const std::int64_t cellsTotal = std::int64_t(cols) * rows;
    const std::size_t maxGoals =
        std::size_t(std::max<std::int64_t>(1, kCrowdMaxFieldCells / std::max<std::int64_t>(cellsTotal, 1)));
    if (goals.size() > maxGoals) {
        if (!st.warnedField) {
            st.warnedField = true;
            FA_WARN("crowd",
                    "Crowd '{}': {} goals on a grid of {} cells is more than the {} cells of flow fields one Crowd "
                    "keeps; the first {} goals count.",
                    entity_name(world, e), goals.size(), cellsTotal, kCrowdMaxFieldCells, maxGoals);
        }
        goals.resize(maxGoals);
    }
    Hash gsig;
    gsig.u32(std::uint32_t(goals.size()));
    for (const Vec2 g : goals) {
        gsig.f(g.x);
        gsig.f(g.y);
    }
    if (gsig.h != st.goalSig || st.fields.size() != goals.size()) {
        st.goalSig = gsig.h;
        st.goals = goals;  // (a copy only when the goals changed)
        st.fields.clear();
        for (const Vec2 g : goals) {
            const int col = int(std::clamp(std::floor(double(g.x - st.minX) / double(cs)), 0.0, double(cols - 1)));
            const int row = int(std::clamp(std::floor(double(st.maxZ - g.y) / double(cs)), 0.0, double(rows - 1)));
            st.fields.push_back(
                std::make_unique<NavFlowField>(st.grid, std::vector<std::pair<int, int>>{{col, row}}, true));
        }
        std::fill(c.rt.arrived.begin(), c.rt.arrived.end(), std::uint8_t(0));
    }
}

bool CrowdSystem::Impl::solid_at(const State& st, Vec2 p) const {
    const int col = int(std::clamp(std::floor(double(p.x - st.minX) / double(st.cs)), 0.0, double(st.cols - 1)));
    const int row = int(std::clamp(std::floor(double(st.maxZ - p.y) / double(st.cs)), 0.0, double(st.rows - 1)));
    return st.solid[std::size_t(row) * std::size_t(st.cols) + std::size_t(col)] != 0;
}

// Every per-agent array as long as the agents (a copied Crowd brings its agents, not this state).
void CrowdSystem::Impl::sync_arrays(Crowd& c, State& st) {
    resize_agents(c.rt);
    st.dist.resize(c.rt.position.size(), 0.0f);
}

// The clip lengths the phase needs: read from the model's clips once (the skeleton is cached by the loader). 1 s when the model or a clip is
// not there: the agents still move, their phase advances at that rate.
void CrowdSystem::Impl::refresh_clips(Crowd& c, State& st, const World& world, Entity e) {
    if (st.clipsKnown && c.model == st.clipModel && c.clips == st.clipNames)
        return;  // nothing to build, nothing to allocate
    st.clipsKnown = true;
    st.clipModel = c.model;
    st.clipNames = c.clips;
    st.clipDuration[0] = st.clipDuration[1] = st.clipDuration[2] = 1.0f;
    if (c.model.empty() || !c.clips.is_object()) return;
    auto sk = load_skeleton(c.model, world.import_limits());
    if (!sk.ok()) {
        if (!st.warnedClips) {
            st.warnedClips = true;
            FA_WARN(
                "crowd",
                "Crowd '{}': cannot read the clips of '{}' ({}); the agents' clips advance at one cycle per second.",
                entity_name(world, e), c.model, sk.error().message);
        }
        return;
    }
    static const char* const kNames[3] = {"idle", "walk", "run"};
    for (int k = 0; k < 3; ++k) {
        const auto it = c.clips.find(kNames[k]);
        if (it == c.clips.end() || !it->is_string()) continue;
        const int idx = sk.value()->find_clip(it->get<std::string>());
        if (idx >= 0) {
            const float d = sk.value()->clips[std::size_t(idx)].duration;
            if (std::isfinite(d) && d > 0.0f) st.clipDuration[k] = std::max(d, 0.1f);
        }
    }
}

// ----------------------------------------------------------------------------------------------------------- spawn ---

int CrowdSystem::Impl::spawn_agents(World& world, Entity e, Crowd& c, State& st, int n, Vec3 lo, Vec3 hi,
                                    const CrowdLimits& limits, bool& capped, int& cap) {
    CrowdRuntime& rt = c.rt;
    cap = std::clamp(std::min(kMaxCrowdAgents, limits.maxAgents), 0, kMaxCrowdAgents);
    const int have = int(rt.position.size());
    const int room = std::max(cap - have, 0);
    capped = n > room;
    if (capped && !st.warnedCap) {
        st.warnedCap = true;
        FA_WARN("crowd",
                "Crowd '{}': {} agents were asked for but at most {} fit (the graphics preset's maxCrowdAgents is {}, "
                "the engine's {}); "
                "the rest are not spawned.",
                entity_name(world, e), have + n, cap, limits.maxAgents, kMaxCrowdAgents);
    }
    n = std::min(n, room);
    if (n <= 0) return 0;
    const std::size_t first = std::size_t(have), total = first + std::size_t(n);
    rt.position.resize(total);
    resize_agents(rt);
    st.dist.resize(total, 0.0f);
    // One draw of the world's generator per spawn call, mixed with the Crowd's seed and its spawn counter: the agents of a scene started
    // twice from the same state are the same, and two crowds (or two calls) do not repeat each other.
    const std::uint32_t draw = world.rng().next_u32();
    const std::uint64_t base = mix64((std::uint64_t(draw) << 32) ^ std::uint64_t(std::uint32_t(c.seed)) ^
                                     (std::uint64_t(st.spawnCounter) << 48));
    ++st.spawnCounter;
    const float tint = std::isfinite(c.tint) ? std::clamp(c.tint, 0.0f, 1.0f) : 0.0f;
    for (std::size_t i = first; i < total; ++i) {
        Rng r(mix64(base + (std::uint64_t(i) + 1) * 0x9e3779b97f4a7c15ull));
        Vec2 p{lo.x, lo.z};
        for (int tries = 0; tries < 8; ++tries) {
            p = {r.range(lo.x, hi.x), r.range(lo.z, hi.z)};
            p.x = std::clamp(p.x, st.minX, st.maxX);
            p.y = std::clamp(p.y, st.minZ, st.maxZ);
            if (!solid_at(st, p)) break;
        }
        rt.position[i] = {p.x, st.floorY, p.y};
        rt.phase[i] = r.next_float();
        rt.speedFactor[i] = r.range(0.9f, 1.1f);
        rt.facing[i] = r.range(-kPi, kPi);
        rt.prevPosition[i] = rt.position[i];  // a new agent has no motion of its own yet
        rt.prevFacing[i] = rt.facing[i];
        std::uint32_t rgb = 0;
        for (int k = 0; k < 3; ++k) {
            const float u = r.next_float();
            const float ch = tint > 0.0f ? 255.0f * (1.0f - 0.6f * tint * u) : 255.0f;
            rgb = (rgb << 8) | std::uint32_t(std::clamp(int(ch + 0.5f), 0, 255));
        }
        rt.tint[i] = rgb;
    }
    ++rt.version;
    return n;
}

void CrowdSystem::Impl::start(World& world, Entity e, Crowd& c, State& st, const CrowdLimits& limits) {
    CrowdRuntime& rt = c.rt;
    const int want = std::clamp(c.count, 0, kMaxCrowdAgents);
    if (!rt.started) {
        rt.started = true;
        st.lastCount = c.count;
        if (want > 0) {
            bool capped = false;
            int cap = 0;
            spawn_agents(world, e, c, st, want, st.spawnLo, st.spawnHi, limits, capped, cap);
        }
        return;
    }
    if (st.lastCount < 0) {
        st.lastCount = c.count;  // agents that were here before this state: adopted, not respawned
        return;
    }
    if (st.lastCount != c.count) {  // `count` was edited: the crowd starts again with the new number
        st.lastCount = c.count;
        remove_all_agents(rt);
        st.dist.clear();
        ++rt.version;
        if (want > 0) {
            bool capped = false;
            int cap = 0;
            spawn_agents(world, e, c, st, want, st.spawnLo, st.spawnHi, limits, capped, cap);
        }
    }
}

// -------------------------------------------------------------------------------------------------------- simulate ---

void CrowdSystem::Impl::simulate(Crowd& c, State& st, float dt) {
    CrowdRuntime& rt = c.rt;
    st.live.clear();
    for (std::size_t i = 0; i < rt.position.size(); ++i) {
        if (!rt.alive[i]) continue;
        st.live.push_back(std::int32_t(i));
        // Where the agent was one step ago, for the renderer's motion vectors: the place this step starts from (a position written from
        // outside since the last step is a teleport, and so has no motion).
        rt.prevPosition[i] = rt.position[i];
        rt.prevFacing[i] = rt.facing[i];
    }
    const std::size_t K = st.live.size();
    st.stuckCount = 0;
    st.meanSpeed = 0.0;
    if (K == 0) return;

    const float walk = std::isfinite(c.speed) ? std::clamp(c.speed, 0.0f, 100.0f) : 1.4f;
    const float run = std::max(std::isfinite(c.maxSpeed) ? std::clamp(c.maxSpeed, 0.0f, 100.0f) : 3.0f, walk);
    const float radius = std::isfinite(c.radius) ? std::clamp(c.radius, 0.01f, 50.0f) : 0.3f;
    const float avoid = std::isfinite(c.avoidance) ? std::clamp(c.avoidance, 0.0f, 1.0f) : 0.5f;
    const float arrive = std::max(st.cs, 2.0f * radius);
    const std::size_t ngoals = st.fields.size();

    st.pos.resize(K);
    st.vel.resize(K);
    st.pref.assign(K, Vec2{0, 0});
    st.out.assign(K, Vec2{0, 0});
    st.rad.assign(K, radius);

    auto cell_of = [&](Vec2 p, int& col, int& row) {
        col = int(std::clamp(std::floor(double(p.x - st.minX) / double(st.cs)), 0.0, double(st.cols - 1)));
        row = int(std::clamp(std::floor(double(st.maxZ - p.y) / double(st.cs)), 0.0, double(st.rows - 1)));
    };
    auto centre_of = [&](int col, int row) {
        return Vec2{st.minX + (float(col) + 0.5f) * st.cs, st.maxZ - (float(row) + 0.5f) * st.cs};
    };
    auto cell_solid = [&](int col, int row) {
        return col < 0 || row < 0 || col >= st.cols || row >= st.rows ||
               st.solid[std::size_t(row) * std::size_t(st.cols) + std::size_t(col)] != 0;
    };

    // ---- preferred velocities: along the flow field to the goal
    for (std::size_t k = 0; k < K; ++k) {
        const std::size_t i = std::size_t(st.live[k]);
        Vec2 p{rt.position[i].x, rt.position[i].z};
        if (!finite2(p)) p = {(st.minX + st.maxX) * 0.5f, (st.minZ + st.maxZ) * 0.5f};
        p.x = std::clamp(p.x, st.minX, st.maxX);
        p.y = std::clamp(p.y, st.minZ, st.maxZ);
        Vec2 v{rt.velocity[i].x, rt.velocity[i].z};
        if (!finite2(v)) v = {0, 0};
        st.pos[k] = p;
        st.vel[k] = v;
        if (ngoals == 0) continue;
        const std::size_t g = i % ngoals;
        const Vec2 goal = st.goals[g];
        NavFlowField& field = *st.fields[g];
        const float dist = len2(goal - p);
        std::uint8_t& arrived = rt.arrived[i];
        if (arrived) {
            if (dist > 3.0f * arrive)
                arrived = 0;
            else
                continue;
        } else if (dist < 0.5f * arrive || (rt.stuckTime[i] >= kCrowdStuckSeconds && dist < 4.0f * arrive)) {
            arrived = 1;
            continue;
        }
        int col, row;
        cell_of(p, col, row);
        Vec2 target = p;
        if (field.is_goal(col, row)) {
            target = goal;
        } else {
            int c1, r1;
            if (field.step_toward(col, row, c1, r1)) {
                if (field.is_goal(c1, r1)) {
                    target = goal;
                } else {
                    int c2 = c1, r2 = r1;
                    field.step_toward(c1, r1, c2, r2);
                    const Vec2 a = centre_of(c1, r1);
                    const Vec2 b = field.is_goal(c2, r2) ? goal : centre_of(c2, r2);
                    target = (a + b) * 0.5f;
                }
            } else if (cell_solid(col, row)) {
                // Inside a blocked cell (pushed in, or spawned there with nowhere open): walk to the nearest open cell around.
                float best = 1.0e30f;
                for (int rr = 1; rr <= 4 && best > 1.0e29f; ++rr)
                    for (int dr = -rr; dr <= rr; ++dr)
                        for (int dc = -rr; dc <= rr; ++dc) {
                            if (std::max(std::abs(dr), std::abs(dc)) != rr || cell_solid(col + dc, row + dr)) continue;
                            const Vec2 q = centre_of(col + dc, row + dr);
                            const float d2 = dot2(q - p, q - p);
                            if (d2 < best) {
                                best = d2;
                                target = q;
                            }
                        }
            }  // else: the goal cannot be reached from here: the agent waits where it is
        }
        const Vec2 to = target - p;
        const float l = len2(to);
        if (!(l > 1.0e-4f)) continue;
        float speed = st.hurry ? run : walk * rt.speedFactor[i];
        if (dist < 2.0f * arrive) speed *= std::max(dist / (2.0f * arrive), 0.25f);
        st.pref[k] = to * (speed / l);
    }

    // ---- steering around the others
    AvoidanceParams params;
    params.neighbourRadius =
        std::isfinite(c.neighbourRadius) ? std::clamp(c.neighbourRadius, radius * 2.0f, 1000.0f) : 3.0f;
    params.maxNeighbours = std::clamp(c.maxNeighbours, 1, kAvoidanceMaxNeighbours);
    params.strength = avoid;
    params.timeHorizon = 2.0f;
    params.maxSpeed = run;
    if (avoid > 0.0f && K > 1)
        st.solver.solve(st.pos, st.vel, st.pref, st.rad, params, st.out);
    else
        st.out = st.pref;

    // ---- velocity, position, walls
    const float maxDv = kCrowdAcceleration * dt;
    for (std::size_t k = 0; k < K; ++k) {
        Vec2 v = st.vel[k];
        Vec2 dv = st.out[k] - v;
        const float dl = len2(dv);
        if (dl > maxDv && dl > 0.0f) dv = dv * (maxDv / dl);
        v = v + dv;
        const Vec2 p = st.pos[k];
        Vec2 np = p + v * dt;
        const bool wasSolid = solid_at(st, p);
        if (!wasSolid && solid_at(st, np)) {
            const Vec2 tx{np.x, p.y}, tz{p.x, np.y};
            if (!solid_at(st, tx)) {
                np = tx;
                v.y = 0.0f;
            } else if (!solid_at(st, tz)) {
                np = tz;
                v.x = 0.0f;
            } else {
                np = p;
                v = {0, 0};
            }
        }
        if (np.x < st.minX || np.x > st.maxX) v.x = 0.0f;
        if (np.y < st.minZ || np.y > st.maxZ) v.y = 0.0f;
        np.x = std::clamp(np.x, st.minX, st.maxX);
        np.y = std::clamp(np.y, st.minZ, st.maxZ);
        st.pos[k] = np;
        st.vel[k] = v;
    }
    // Overlapping agents are pushed apart (once per step; the next step continues), never into a wall.
    if (avoid > 0.0f && K > 1) {
        st.before = st.pos;
        st.solver.separate(st.pos, st.rad, params);
        for (std::size_t k = 0; k < K; ++k) {
            Vec2& np = st.pos[k];
            np.x = std::clamp(np.x, st.minX, st.maxX);
            np.y = std::clamp(np.y, st.minZ, st.maxZ);
            if (solid_at(st, np) && !solid_at(st, st.before[k])) np = st.before[k];
        }
    }

    // ---- write back: pose, clip, phase
    const float idleBelow = kCrowdIdleSpeed * std::max(walk, 0.01f);
    const float runAbove = 0.5f * (walk + run);
    double speedSum = 0.0;
    for (std::size_t k = 0; k < K; ++k) {
        const std::size_t i = std::size_t(st.live[k]);
        const Vec2 v = st.vel[k];
        const float speed = len2(v);
        rt.position[i] = {st.pos[k].x, st.floorY, st.pos[k].y};
        rt.velocity[i] = {v.x, 0.0f, v.y};
        speedSum += double(speed);
        if (speed > 0.05f) {
            const float want = det::atan2(v.x, v.y);
            float diff = want - rt.facing[i];
            if (!std::isfinite(diff)) diff = 0.0f;
            while (diff > kPi) diff -= 2.0f * kPi;
            while (diff < -kPi) diff += 2.0f * kPi;
            const float step = kCrowdTurnRate * dt;
            float f = rt.facing[i] + std::clamp(diff, -step, step);
            while (f > kPi) f -= 2.0f * kPi;
            while (f < -kPi) f += 2.0f * kPi;
            rt.facing[i] = f;
        }
        const std::uint32_t clip = speed < idleBelow ? 0u : (speed > runAbove && run > walk ? 2u : 1u);
        rt.clipIndex[i] = clip;
        const float dur = std::max(st.clipDuration[clip], 0.1f);
        float rate = 1.0f / dur;
        if (clip == 1)
            rate = (speed / std::max(walk, 0.01f)) / dur;
        else if (clip == 2)
            rate = (speed / std::max(run, 0.01f)) / dur;
        float ph = rt.phase[i] + rate * dt;
        ph -= std::floor(ph);
        rt.phase[i] = std::isfinite(ph) ? ph : 0.0f;
        // stuck: it wants to go and does not
        const float want = len2(st.pref[k]);
        if (want > idleBelow && speed < idleBelow)
            rt.stuckTime[i] += dt;
        else
            rt.stuckTime[i] = 0.0f;
        if (rt.stuckTime[i] >= kCrowdStuckSeconds && !rt.arrived[i]) ++st.stuckCount;
    }
    st.meanSpeed = speedSum / double(K);
}

// ------------------------------------------------------------------------------------------------------------ tiers ---

CrowdSystem::Impl::CameraView CrowdSystem::Impl::camera_view(World& world) const {
    CameraView v;
    const Entity cam = first_rendering_camera(world);
    const Camera* camera = cam.is_null() ? nullptr : world.get<Camera>(cam);
    if (!camera || camera->projection != Projection::Perspective) return v;
    const Mat4 m = world.world_matrix(cam);
    v.origin = Vec3{m.at(3, 0), m.at(3, 1), m.at(3, 2)};
    v.forward = normalize(Vec3{-m.at(2, 0), -m.at(2, 1), -m.at(2, 2)});
    if (!std::isfinite(v.origin.x + v.origin.y + v.origin.z + v.forward.x + v.forward.y + v.forward.z)) return v;
    // The cone that holds the whole picture of any aspect up to 4:1 (as the animation rate does).
    const float fov = std::clamp(camera->fov, 1.0f, 170.0f) * kPi / 180.0f;
    const float half = det::atan(det::tan(fov * 0.5f) * std::sqrt(17.0f));
    v.cosHalf = det::cos(half);
    v.sinHalf = det::sin(half);
    v.farPlane = std::isfinite(camera->farPlane) && camera->farPlane > 0.0f ? camera->farPlane : 1.0e30f;
    v.valid = true;
    return v;
}

void CrowdSystem::Impl::assign_tiers(Crowd& c, State& st, const CameraView& cam, const CrowdLimits& limits) {
    CrowdRuntime& rt = c.rt;
    const bool hasImpostor = !c.impostor.empty();
    st.visible = 0;
    for (std::size_t i = 0; i < rt.position.size(); ++i) {
        if (!rt.alive[i]) {
            rt.tier[i] = CrowdTier::Culled;
            st.dist[i] = 1.0e30f;
            continue;
        }
        if (!cam.valid) {
            rt.tier[i] = CrowdTier::Full;
            st.dist[i] = 0.0f;
            ++st.visible;
            continue;
        }
        const Vec3 p = rt.position[i] + Vec3{0, kAgentCentre, 0};
        const Vec3 d = p - cam.origin;
        const float dist = std::sqrt(dot(d, d));
        st.dist[i] = std::isfinite(dist) ? dist : 1.0e30f;
        bool seen = std::isfinite(dist) && dist <= cam.farPlane;
        if (seen && dist > kCullMargin) {
            // Inside the cone widened by the angle the agent's own size covers: cos(h + s) = cos h cos s - sin h sin s.
            const float sinS = kCullMargin / dist;
            const float cosS = std::sqrt(std::max(1.0f - sinS * sinS, 0.0f));
            const float cosLimit = cam.cosHalf * cosS - cam.sinHalf * sinS;
            if (dot(d, cam.forward) / dist < cosLimit) seen = false;
        }
        if (!seen) {
            rt.tier[i] = CrowdTier::Culled;
            continue;
        }
        ++st.visible;
        if (dist < limits.fullDistance)
            rt.tier[i] = CrowdTier::Full;
        else if (dist < limits.impostorDistance || !hasImpostor)
            rt.tier[i] = CrowdTier::Baked;
        else
            rt.tier[i] = CrowdTier::Impostor;
    }
}

// ---------------------------------------------------------------------------------------------------------- update ---

void CrowdSystem::update(World& world, double dt, const CrowdLimits& limits) {
    Impl& I = *impl_;
    I.lastCandidates = I.lastAgents = 0;
    I.collected = false;
    if (!(dt > 0.0) || !std::isfinite(dt)) return;
    std::vector<Entity>& owners = I.owners;
    owners.clear();
    world.each<Crowd>([&](Entity e, Crowd&) { owners.push_back(e); });
    // States of Crowds that are gone.
    for (auto it = I.states.begin(); it != I.states.end();) {
        const Entity e = Entity::from_bits(it->first);
        if (!world.alive(e) || !world.has<Crowd>(e))
            it = I.states.erase(it);
        else
            ++it;
    }
    if (owners.empty()) return;
    std::sort(owners.begin(), owners.end(),
              [](Entity a, Entity b) { return a.index != b.index ? a.index < b.index : a.generation < b.generation; });
    const float fdt = std::min(float(dt), kCrowdMaxStep);
    const Impl::CameraView cam = I.camera_view(world);
    auto& drawn = I.drawn;
    drawn.clear();
    std::uint64_t order = 0;
    for (const Entity e : owners) {
        if (!world.alive(e) || world.pending_destroy(e) || !world.active_in_hierarchy(e)) continue;
        Crowd* c = world.get<Crowd>(e);
        if (!c) continue;
        Impl::State& st = I.state_of(e);
        st.order = order++;
        I.prepare(world, e, *c, st);
        I.sync_arrays(*c, st);
        I.refresh_clips(*c, st, world, e);
        I.start(world, e, *c, st, limits);
        st.solver.reset_counters();
        I.simulate(*c, st, fdt);
        I.lastCandidates += st.solver.candidates();
        I.lastAgents += st.solver.agents();
        I.assign_tiers(*c, st, cam, limits);
        drawn.emplace_back(c, &st);
    }
    // The most agents a frame draws: past it the farthest are culled (ties: the later crowd, the later agent).
    const int cap = std::clamp(limits.maxAgents, 0, kMaxCrowdAgents);
    std::int64_t visible = 0;
    for (const auto& d : drawn) visible += d.second->visible;
    if (visible > cap) {  // cap < visible: the nth_element below has cap < size
        using Cand = Impl::Cand;
        std::vector<Cand>& cands = I.cands;
        cands.clear();
        cands.reserve(std::size_t(visible));
        for (const auto& d : drawn)
            for (std::size_t i = 0; i < d.first->rt.position.size(); ++i)
                if (d.first->rt.tier[i] != CrowdTier::Culled)
                    cands.push_back({d.second->dist[i], d.second->order, std::uint32_t(i)});
        auto less = [](const Cand& a, const Cand& b) {
            if (a.d != b.d) return a.d < b.d;
            if (a.crowd != b.crowd) return a.crowd < b.crowd;
            return a.idx < b.idx;
        };
        std::nth_element(cands.begin(), cands.begin() + cap, cands.end(), less);
        std::vector<Crowd*>& byOrder = I.byOrder;
        byOrder.assign(drawn.size(), nullptr);
        for (std::size_t k = 0; k < drawn.size(); ++k) byOrder[std::size_t(drawn[k].second->order)] = drawn[k].first;
        for (auto it = cands.begin() + cap; it != cands.end(); ++it)
            byOrder[std::size_t(it->crowd)]->rt.tier[it->idx] = CrowdTier::Culled;
    }
}

// --------------------------------------------------------------------------------------------------------- commands ---

namespace {

Result<Crowd*> crowd_of(World& world, Entity e) {
    Crowd* c = world.alive(e) ? world.get<Crowd>(e) : nullptr;
    if (!c)
        return Error{"entity has no Crowd component", "Add a Crowd component first: scene.set_component with component "
                                                      "\"Crowd\" (docs/NAVIGATION.md, \"Crowds\")."};
    return c;
}

}  // namespace

Result<CrowdSystem::SpawnResult> CrowdSystem::spawn(World& world, Entity crowd, int count, bool hasArea, Vec3 lo,
                                                    Vec3 hi, const CrowdLimits& limits) {
    auto cr = crowd_of(world, crowd);
    if (!cr.ok()) return cr.error();
    if (count < 0)
        return Error{std::format("`count` is {}: it cannot be negative", count),
                     "Pass how many agents to add, 0 or more."};
    Impl& I = *impl_;
    Crowd& c = *cr.value();
    Impl::State& st = I.state_of(crowd);
    I.collected = false;
    I.prepare(world, crowd, c, st);
    I.sync_arrays(c, st);
    I.refresh_clips(c, st, world, crowd);
    I.start(world, crowd, c, st, limits);
    if (hasArea) {
        lo = {std::min(lo.x, hi.x), std::min(lo.y, hi.y), std::min(lo.z, hi.z)};
        hi = {std::max(lo.x, hi.x), std::max(lo.y, hi.y), std::max(lo.z, hi.z)};
    } else {
        lo = st.spawnLo;
        hi = st.spawnHi;
    }
    SpawnResult r;
    bool capped = false;
    int cap = 0;
    r.spawned = I.spawn_agents(world, crowd, c, st, count, lo, hi, limits, capped, cap);
    r.total = int(c.rt.position.size());
    r.capped = capped;
    r.cap = cap;
    I.collected = false;
    return r;
}

Result<int> CrowdSystem::clear_agents(World& world, Entity crowd, const CrowdLimits& limits) {
    auto cr = crowd_of(world, crowd);
    if (!cr.ok()) return cr.error();
    (void)limits;
    Impl& I = *impl_;
    Crowd& c = *cr.value();
    Impl::State& st = I.state_of(crowd);
    CrowdRuntime& rt = c.rt;
    int had = 0;
    for (const std::uint8_t a : rt.alive) had += a ? 1 : 0;
    remove_all_agents(rt);
    st.dist.clear();
    rt.started = true;  // it does not spawn `count` again
    st.lastCount = c.count;
    ++rt.version;
    return had;
}

Result<bool> CrowdSystem::set_goal(World& world, Entity crowd, const std::vector<Vec3>& goals, int run) {
    auto cr = crowd_of(world, crowd);
    if (!cr.ok()) return cr.error();
    if (goals.empty()) return Error{"no goal given", "Pass `goal` [x, y, z] or `goals` [[x, y, z], ...]."};
    Crowd& c = *cr.value();
    c.goal = goals.front();
    c.goals = Json::array();
    if (goals.size() > 1)
        for (const Vec3& g : goals) c.goals.push_back(Json::array({g.x, g.y, g.z}));
    if (run >= 0) impl_->state_of(crowd).hurry = run > 0;
    return true;
}

Result<Json> CrowdSystem::info(World& world, Entity crowd) const {
    auto cr = crowd_of(world, crowd);
    if (!cr.ok()) return cr.error();
    const Crowd& c = *cr.value();
    const Impl::State* st = impl_->find_state(crowd);
    int tiers[4] = {0, 0, 0, 0};
    int agents = 0;
    double speed = 0.0;
    for (std::size_t i = 0; i < c.rt.position.size(); ++i) {
        if (i >= c.rt.alive.size() || !c.rt.alive[i]) continue;
        ++agents;
        if (i < c.rt.tier.size()) ++tiers[std::min<int>(int(c.rt.tier[i]), 3)];
        if (i < c.rt.velocity.size())
            speed +=
                double(std::sqrt(c.rt.velocity[i].x * c.rt.velocity[i].x + c.rt.velocity[i].z * c.rt.velocity[i].z));
    }
    auto round3 = [](double v) { return std::round(v * 1000.0) / 1000.0; };
    Json grid = Json::object({{"columns", st ? st->cols : 0},
                              {"rows", st ? st->rows : 0},
                              {"cellSize", st ? round3(double(st->cs)) : 0.0},
                              {"blocked", st ? st->blockedCells : 0}});
    return Json::object({{"agents", agents},
                         {"full", tiers[0]},
                         {"baked", tiers[1]},
                         {"impostor", tiers[2]},
                         {"culled", tiers[3]},
                         {"meanSpeed", agents > 0 ? round3(speed / double(agents)) : 0.0},
                         {"stuck", st ? st->stuckCount : 0},
                         {"goals", st ? int(st->fields.size()) : 0},
                         {"running", st ? st->hurry : false},
                         {"started", c.rt.started},
                         {"grid", grid}});
}

}  // namespace fa
