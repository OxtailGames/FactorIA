#include "fa/runtime/footprints.h"

#include <algorithm>
#include <cmath>
#include <optional>
#include <utility>

#include "fa/core/log.h"
#include "fa/scene/camera_query.h"
#include "fa/scene/components.h"
#include "fa/scene/weather.h"
#include "static_surface.h"

namespace fa {

namespace {

constexpr float kRayLift = 0.6f;      // metres above the entity's position the ground ray starts
constexpr float kRayLength = 2.0f;    // so the ground is found up to 1.4 m below the position
constexpr float kMinNormalY = 0.35f;  // steeper than this (a wall) takes no mark
constexpr float kTeleport = 20.0f;    // metres in one step: a teleport, not a walk
constexpr float kSnowOpacity = 0.9f;
constexpr float kMudOpacity = 0.85f;
constexpr float kDecalDepth = 0.4f;  // metres: the thickness of the projection box

Quat quat_from_basis(Vec3 X, Vec3 Y, Vec3 Z) {
    // The rotation matrix with X, Y and Z as its columns, as a unit quaternion (Shepperd's method).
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

bool alive(const World& world, Entity e) { return !e.is_null() && world.alive(e) && !world.pending_destroy(e); }

}  // namespace

FootprintCache::~FootprintCache() {
    if (host_)
        for (const std::string& t : textures_)
            if (!t.empty()) host_->destroy_texture(t);
}

const FootprintCache::State* FootprintCache::find(Entity owner) const {
    for (const State& s : states_)
        if (s.owner == owner) return &s;
    return nullptr;
}

int FootprintCache::total_marks() const {
    std::size_t n = 0;
    for (const State& s : states_) n += s.marks.size();
    return int(n);
}

struct FootprintSystem {
    struct Env {
        World& world;
        Physics& physics;
        FootprintCache& cache;
        const WeatherOutput& weather;
        bool is3D = true;
        float pixelsPerMeter = 100.0f;
    };

    static void kill(World& world, const FootprintCache::Mark& m) {
        if (alive(world, m.entity)) world.destroy(m.entity);
    }

    static void clear_state(World& world, FootprintCache::State& s) {
        for (const FootprintCache::Mark& m : s.marks) kill(world, m);
        s.marks.clear();
    }

    static void remove_oldest_global(Env& env) {
        FootprintCache::State* from = nullptr;
        for (FootprintCache::State& s : env.cache.states_)
            if (!s.marks.empty() && (!from || s.marks.front().seq < from->marks.front().seq)) from = &s;
        if (!from) return;
        kill(env.world, from->marks.front());
        from->marks.erase(from->marks.begin());
    }

    // The picture of a mark: the component's own, else the built-in one (made once, through the host; "" without a renderer).
    static std::string texture_for(Env& env, const Footprints& fp) {
        if (!fp.texture.empty()) return fp.texture;
        const int shape = fp.mode == FootprintMode::Tracks ? 1 : 0;
        std::string& t = env.cache.textures_[shape];
        if (t.empty() && env.cache.host_ && !env.cache.textureTried_[shape]) {
            env.cache.textureTried_[shape] = true;
            std::string error;
            t = env.cache.host_->create_decal_texture(footprint_image(shape), &error);
        }
        return t;
    }

    static float fade_of(const Footprints& fp, const FootprintCache::Mark& m) {
        const float byTime = fp.lifetime > 0.0f ? m.age / fp.lifetime : 0.0f;
        return std::max(byTime, m.buried);
    }

    static void apply_look(World& world, const Footprints& fp, const FootprintCache::Mark& m) {
        const float fade = std::clamp(fade_of(fp, m), 0.0f, 1.0f);
        const float k =
            m.opacity * std::min(1.0f, 2.0f * (1.0f - fade));  // solid for the first half, then it fades out
        if (Decal* d = world.get<Decal>(m.entity)) d->opacity = k;
        if (Sprite* s = world.get<Sprite>(m.entity)) s->color.a = k * (m.snow ? fp.colorSnow.a : fp.colorMud.a);
    }

    // One new mark: the entity, made and put in the ring (the oldest of the component, then of the world, is reused first).
    static void push_mark(Env& env, FootprintCache::State& st, const Footprints& fp, Entity e, bool snow) {
        World& world = env.world;
        FootprintCache::Mark m;
        m.entity = e;
        m.seq = env.cache.nextSeq_++;
        m.opacity = snow ? kSnowOpacity : kMudOpacity;
        m.snow = snow;
        const int cap = std::clamp(int(fp.maxMarks), 1, kFootprintMaxMarksPerComponent);
        while (int(st.marks.size()) >= cap) {
            kill(world, st.marks.front());
            st.marks.erase(st.marks.begin());
        }
        while (env.cache.total_marks() >= kFootprintMaxMarksTotal) remove_oldest_global(env);
        st.marks.push_back(m);
        apply_look(world, fp, st.marks.back());
    }

    static Entity new_entity(World& world) {
        const Entity e = world.create("Footprint");
        world.info(e).streamedProxy = true;
        return e;
    }

    // 3D: a Decal on the ground at the horizontal point `p` (the height comes from the ray). False: no ground, so no mark.
    static bool place_3d(Env& env, FootprintCache::State& st, const Footprints& fp, float y, Vec2 p, Vec2 dir,
                         float length, bool snow) {
        if (!World::type_of_or_null<Decal>()) return false;
        World& world = env.world;
        const Vec3 origin{p.x, y + kRayLift, p.y};
        RaycastOptions ro;
        ro.ignore = st.owner;
        ro.maxHits =
            32;  // the ground is the first STATIC hit: other characters and crates on the way are looked through
        const World& cw = world;
        std::optional<RaycastHit> found;
        for (const RaycastHit& h : env.physics.raycast3d_all(world, origin, Vec3{0, -1, 0}, kRayLength, ro)) {
            if (is_static_surface(cw, h.entity)) {
                found = h;
                break;
            }
        }
        if (!found) return false;
        Vec3 n = found->normal;
        const float nl = length_or_zero(n);
        if (!(nl > 1e-4f)) return false;
        n = n * (1.0f / nl);
        if (n.y < kMinNormalY) return false;
        // The decal looks along -Z and its picture is upright seen from +Z with the top on +Y: Z is the normal, Y the way on.
        Vec3 fwd{dir.x, 0.0f, dir.y};
        fwd = fwd - n * dot(fwd, n);
        const float fl = length_or_zero(fwd);
        if (!(fl > 1e-4f)) return false;
        fwd = fwd * (1.0f / fl);
        const Vec3 X = cross(fwd, n);
        const Quat q = quat_from_basis(X, fwd, n);

        const Entity e = new_entity(world);
        Decal& d = world.add<Decal>(e);
        d.albedo = texture_for(env, fp);
        d.color = snow ? fp.colorSnow : fp.colorMud;
        d.angleFade = 80.0f;
        world.set_world_position(e, found->point);
        Transform* t = world.get<Transform>(e);
        t->rotation = q.to_euler_deg();
        t->scale = Vec3{fp.size, length, kDecalDepth};
        push_mark(env, st, fp, e, snow);
        return true;
    }

    // 2D: a Sprite at the point, one layer under the entity's own Sprite.
    static void place_2d(Env& env, FootprintCache::State& st, const Footprints& fp, float z, Vec2 p, Vec2 dir,
                         float length, bool snow) {
        World& world = env.world;
        const float u = env.pixelsPerMeter;
        const Entity e = new_entity(world);
        Sprite& s = world.add<Sprite>(e);
        s.texture = texture_for(env, fp);
        s.size = Vec2{fp.size * u, length * u};
        s.color = snow ? fp.colorSnow : fp.colorMud;
        s.pixelArt = false;
        const Sprite* own = std::as_const(world).get<Sprite>(st.owner);
        s.layer = (own ? own->layer : 0) - 1;
        world.set_world_position(e, Vec3{p.x, p.y, z});
        Transform* t = world.get<Transform>(e);
        t->rotation = Vec3{0.0f, 0.0f, degrees(det::atan2(dir.y, dir.x)) - 90.0f};
        push_mark(env, st, fp, e, snow);
    }

    static float length_or_zero(Vec3 v) { return std::sqrt(dot(v, v)); }

    // One stride of travel ended at `p` (metres in 3D, world units in 2D, already converted to the plane): the marks of the mode.
    static void place(Env& env, FootprintCache::State& st, const Footprints& fp, float height, Vec2 p, Vec2 dir,
                      bool snow) {
        const float u = env.is3D ? 1.0f : env.pixelsPerMeter;  // metres to the units of the plane
        const float half = 0.5f * fp.spacing * u;
        // To the right of the way on, in the plane of the marks: (x, z) seen from above in 3D (cross(forward, up)), (x, y) in 2D.
        const Vec2 side = env.is3D ? Vec2{-dir.y, dir.x} : Vec2{dir.y, -dir.x};
        auto put = [&](Vec2 at, float lengthMetres) {
            if (env.is3D)
                st.skip = place_3d(env, st, fp, height, at, dir, lengthMetres, snow) ? nullptr : "no ground";
            else
                place_2d(env, st, fp, height, at, dir, lengthMetres, snow);
        };
        if (fp.mode == FootprintMode::Tracks) {
            const float len = fp.stride * 1.1f;
            const Vec2 mid = p - dir * (0.5f * fp.stride * u);  // the segment just travelled
            put(mid + side * half, len);
            put(mid - side * half, len);
        } else {
            const float sign = st.left ? -1.0f : 1.0f;
            st.left = !st.left;
            put(p + side * (half * sign), fp.size * 2.0f);
        }
    }

    static void step_travel(Env& env, FootprintCache::State& st, const Footprints& fp, Vec2 cur, float height) {
        const float u = env.is3D ? 1.0f : env.pixelsPerMeter;
        const WeatherOutput& o = env.weather;
        const bool snow = o.snowCover >= fp.minSnow && o.snowCover > 0.0f;
        const bool mud = !snow && o.wetness >= fp.minWetness && o.wetness > 0.0f;
        if (!st.hasLast) {
            st.last = cur;
            st.hasLast = true;
            return;
        }
        const Vec2 d = cur - st.last;
        const float len = length(d) / u;  // metres
        if (!std::isfinite(len) || len > kTeleport) {
            st.last = cur;
            st.acc = 0.0f;
            return;
        }
        if (len > 1e-5f) {
            const Vec2 dir = d * (1.0f / (len * u));
            st.dir = dir;
            const float stride = std::max(fp.stride, 0.05f);
            float remaining = len;
            Vec2 p = st.last;
            int made = 0;
            while (st.acc + remaining >= stride) {
                const float need = stride - st.acc;
                p = p + dir * (need * u);
                remaining -= need;
                st.acc = 0.0f;
                if (snow || mud) {
                    place(env, st, fp, height, p, dir, snow);
                }
                if (++made >= kFootprintMaxPerStep) {
                    remaining = 0.0f;
                    break;
                }
            }
            st.acc += remaining;
        }
        st.last = cur;
    }
};

void update_footprints(World& world, Physics& physics, FootprintCache& cache, float dt) {
    const std::vector<Entity> owners = world.entities_with<Footprints>();
    if (owners.empty() && cache.states_.empty()) return;
    const WeatherOutput& weather = weather_output(world);
    FootprintSystem::Env env{world, physics, cache, weather};

    // Whoever lost the component, is disabled or has no Weather over it gives its marks back; the states of the dead go with them.
    for (std::size_t i = 0; i < cache.states_.size();) {
        FootprintCache::State& st = cache.states_[i];
        const Footprints* fp = alive(world, st.owner) ? std::as_const(world).get<Footprints>(st.owner) : nullptr;
        if (!fp || !fp->enabled || !weather.active) {
            FootprintSystem::clear_state(world, st);
            cache.states_.erase(cache.states_.begin() + std::ptrdiff_t(i));
        } else {
            ++i;
        }
    }
    if (!weather.active) return;

    const std::vector<Entity> cams = rendering_cameras(world);
    const Camera* cam = cams.empty() ? nullptr : std::as_const(world).get<Camera>(cams.front());
    env.is3D = !cam || cam->projection == Projection::Perspective;
    env.pixelsPerMeter = std::max(world.feel().pixelsPerMeter, 1e-3f);

    for (const Entity owner : owners) {
        if (!alive(world, owner)) continue;
        const Footprints* fp = std::as_const(world).get<Footprints>(owner);
        if (!fp || !fp->enabled) continue;
        FootprintCache::State* st = nullptr;
        for (FootprintCache::State& s : cache.states_)
            if (s.owner == owner) st = &s;
        if (!st) {
            cache.states_.push_back(FootprintCache::State{});
            st = &cache.states_.back();
            st->owner = owner;
        }
        // Age, bury (snowfall) and remove what has faded.
        const bool snowing = weather.kind == PrecipitationKind::Snow && weather.precipitation > 0.0f;
        for (std::size_t i = 0; i < st->marks.size();) {
            FootprintCache::Mark& m = st->marks[i];
            if (!alive(world, m.entity)) {
                st->marks.erase(st->marks.begin() + std::ptrdiff_t(i));
                continue;
            }
            m.age += dt;
            if (snowing) m.buried += std::clamp(weather.precipitation, 0.0f, 1.0f) * dt / kFootprintSnowBurySeconds;
            if (FootprintSystem::fade_of(*fp, m) >= 1.0f) {
                FootprintSystem::kill(world, m);
                st->marks.erase(st->marks.begin() + std::ptrdiff_t(i));
                continue;
            }
            FootprintSystem::apply_look(world, *fp, m);
            ++i;
        }
        while (int(st->marks.size()) > std::clamp(int(fp->maxMarks), 1, kFootprintMaxMarksPerComponent)) {
            FootprintSystem::kill(world, st->marks.front());
            st->marks.erase(st->marks.begin());
        }
        // Travel.
        if (!world.active_in_hierarchy(owner)) {
            st->hasLast = false;
            continue;
        }
        if (st->is3D != env.is3D) {  // the camera changed form: the path of the other plane is not this one
            st->is3D = env.is3D;
            st->hasLast = false;
            st->acc = 0.0f;
        }
        if (st->rebase != world.rebase_count()) {
            st->rebase = world.rebase_count();
            st->hasLast = false;
            st->acc = 0.0f;
        }
        const Vec3 pos = world.world_matrix(owner).translation();
        if (!std::isfinite(pos.x) || !std::isfinite(pos.y) || !std::isfinite(pos.z)) continue;
        if (env.is3D)
            FootprintSystem::step_travel(env, *st, *fp, Vec2{pos.x, pos.z}, pos.y);
        else
            FootprintSystem::step_travel(env, *st, *fp, Vec2{pos.x, pos.y}, pos.z);
    }
}

}  // namespace fa
