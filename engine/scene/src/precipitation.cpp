#include "fa/scene/precipitation.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <limits>
#include <utility>
#include <vector>

#include "fa/core/det_math.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/scene/camera_query.h"
#include "fa/scene/particles.h"
#include "fa/scene/weather.h"
#include "fa/scene/wind.h"
#include "fa/scene/world.h"

namespace fa {

// -------------------------------------------------------------------------------------------------------- cover map --
int PrecipitationCover::slot_of(int ix, int iz) {
    const int n = kPrecipGridSide;
    const int a = ((ix % n) + n) % n, b = ((iz % n) + n) % n;
    return a * n + b;
}

void PrecipitationCover::deactivate() {
    if (!active_) return;
    active_ = false;
    for (Cell& c : cells_) c = Cell{};
    cursor_ = 0;
}

void PrecipitationCover::begin(Vec3 camera, std::uint64_t rebaseCount) {
    if (!std::isfinite(camera.x) || !std::isfinite(camera.y) || !std::isfinite(camera.z)) {
        deactivate();
        return;
    }
    if (!active_ || rebase_ != rebaseCount) {
        for (Cell& c : cells_) c = Cell{};  // the cells are absolute positions of the old origin
        cursor_ = 0;
    }
    active_ = true;
    rebase_ = rebaseCount;
    // Clamp before the cast to int: a camera a million kilometres out is not a cell of ours.
    const float cx = std::clamp(std::floor(camera.x / kPrecipCellSize), -1.0e9f, 1.0e9f);
    const float cz = std::clamp(std::floor(camera.z / kPrecipCellSize), -1.0e9f, 1.0e9f);
    ox_ = std::int32_t(cx) - kPrecipGridSide / 2;
    oz_ = std::int32_t(cz) - kPrecipGridSide / 2;
    refY_ = camera.y;
}

Vec3 PrecipitationCover::next_origin(int& ix, int& iz) {
    const std::uint32_t n = std::uint32_t(kPrecipGridSide) * std::uint32_t(kPrecipGridSide);
    const std::uint32_t idx = cursor_ % n;
    cursor_ = (cursor_ + 1) % n;
    ix = ox_ + int(idx % std::uint32_t(kPrecipGridSide));
    iz = oz_ + int(idx / std::uint32_t(kPrecipGridSide));
    return Vec3{(float(ix) + 0.5f) * kPrecipCellSize, refY_, (float(iz) + 0.5f) * kPrecipCellSize};
}

void PrecipitationCover::record(int ix, int iz, float roofY) {
    record(ix, iz, roofY, std::numeric_limits<float>::quiet_NaN());
}

void PrecipitationCover::record(int ix, int iz, float roofY, float groundY) {
    if (!active_ || !in_window(ix, iz)) return;
    Cell& c = cells_[std::size_t(slot_of(ix, iz))];
    c.ix = ix;
    c.iz = iz;
    c.roof = roofY;
    c.ground = groundY;
    c.state = std::isnan(roofY) ? CoverState::Open : CoverState::Covered;
}

CoverState PrecipitationCover::state_at(Vec3 p, float* roofY) const {
    if (!active_ || !std::isfinite(p.x) || !std::isfinite(p.z)) return CoverState::Unknown;
    const float fx = std::floor(p.x / kPrecipCellSize), fz = std::floor(p.z / kPrecipCellSize);
    if (!(fx >= float(ox_) && fx < float(ox_ + kPrecipGridSide) && fz >= float(oz_) &&
          fz < float(oz_ + kPrecipGridSide)))
        return CoverState::Unknown;
    const int ix = int(fx), iz = int(fz);
    const Cell& c = cells_[std::size_t(slot_of(ix, iz))];
    if (c.state == CoverState::Unknown || c.ix != ix || c.iz != iz) return CoverState::Unknown;
    if (roofY && c.state == CoverState::Covered) *roofY = c.roof;
    return c.state;
}

bool PrecipitationCover::covered_at(Vec3 p) const {
    float roof = 0.0f;
    return state_at(p, &roof) == CoverState::Covered && p.y < roof;
}

// The height exported for a cell that is not covered: below every point, so no point is under it.
static constexpr float kOpenRoof = -1.0e30f;

bool PrecipitationCover::export_window(float out[kPrecipGridSide * kPrecipGridSide], int& ox, int& oz) const {
    if (!active_) return false;
    for (std::size_t i = 0; i < cells_.size(); ++i) out[i] = kOpenRoof;
    for (const Cell& c : cells_)
        if (c.state == CoverState::Covered && std::isfinite(c.roof) && in_window(c.ix, c.iz))
            out[std::size_t(slot_of(c.ix, c.iz))] = c.roof;
    ox = ox_;
    oz = oz_;
    return true;
}

const PrecipitationCover::Cell* PrecipitationCover::known_cell(Vec3 p) const {
    if (!active_ || !std::isfinite(p.x) || !std::isfinite(p.z)) return nullptr;
    const float fx = std::floor(p.x / kPrecipCellSize), fz = std::floor(p.z / kPrecipCellSize);
    if (!(fx >= float(ox_) && fx < float(ox_ + kPrecipGridSide) && fz >= float(oz_) &&
          fz < float(oz_ + kPrecipGridSide)))
        return nullptr;
    const int ix = int(fx), iz = int(fz);
    const Cell& c = cells_[std::size_t(slot_of(ix, iz))];
    return c.state == CoverState::Unknown || c.ix != ix || c.iz != iz ? nullptr : &c;
}

bool PrecipitationCover::ground_at(Vec3 p, float* groundY) const {
    const Cell* c = known_cell(p);
    if (!c || !std::isfinite(c->ground)) return false;
    if (groundY) *groundY = c->ground;
    return true;
}

bool PrecipitationCover::below_ground_at(Vec3 p) const {
    float ground = 0.0f;
    return ground_at(p, &ground) && p.y <= ground;
}

bool PrecipitationCover::stops_at(Vec3 p, float* surfaceY) const {
    const Cell* c = known_cell(p);
    if (!c) return false;
    if (c->state == CoverState::Covered && p.y < c->roof) {
        if (surfaceY) *surfaceY = c->roof;
        return true;
    }
    if (std::isfinite(c->ground) && p.y <= c->ground) {
        if (surfaceY) *surfaceY = c->ground;
        return true;
    }
    return false;
}

int PrecipitationCover::known_cells() const {
    int n = 0;
    for (const Cell& c : cells_)
        if (c.state != CoverState::Unknown && in_window(c.ix, c.iz)) ++n;
    return n;
}

// ------------------------------------------------------------------------------------------------------ the emitter --
namespace {

constexpr float kViewMetres =
    14.0f;  // a 2D view is as tall as this many metres of the 3D look: the look scales by height / this

int kind_index(PrecipitationKind k) {
    switch (k) {
        case PrecipitationKind::Rain: return 0;
        case PrecipitationKind::Snow: return 1;
        case PrecipitationKind::Dust: return 2;
        default: return -1;
    }
}
const char* kind_key(int i) {
    static const char* const names[3] = {"rain", "snow", "dust"};
    return names[i];
}

// The built-in look of a kind, in the units of a 3D scene (metres). `u` scales lengths and speeds for a 2D view (a view
// as tall as kViewMetres metres is `height` units tall: u = height / kViewMetres); `fullRate` is the particles a second
// at precipitation 1 for the whole spawn area of the 3D look.
ParticleEmitter builtin_look(int kind, bool is3D, float u, float& fullRate) {
    ParticleEmitter em;
    em.emitting = true;
    em.burst = 0;
    em.speed = 0.0f;
    em.speedVariance = 0.0f;
    em.spread = 0.0f;
    em.worldSpace = true;
    em.is3D = is3D;
    em.layer = 80;
    em.blend = BlendMode::Alpha;
    em.sceneWind = 1.0f;
    em.maxParticles = kPrecipMaxParticles;
    em.lifetimeVariance = 0.1f;
    const float lenScale = is3D ? 1.0f : u;
    const float sizeScale = is3D ? 1.0f : u * 2.5f;  // a 2D drop is a few pixels, not a few centimetres of a metre view
    switch (kind) {
        case 0:                                // rain: falls at about 10 m/s (gravity over drag), thin and bluish
            em.lifetime = is3D ? 1.6f : 1.9f;  // a 2D drop crosses the whole view
            em.gravity = Vec3{0, -30.0f * lenScale, 0};
            em.drag = 3.0f;
            em.startSize = em.endSize = 0.035f * sizeScale;
            em.sizeVariance = 0.3f;
            em.startColor = em.endColor = Color{0.75f, 0.82f, 0.95f, 0.5f};
            em.velocityStretch = 0.04f;  // a streak of 0.4 m at 10 m/s: a drop lit for 1/25 s
            em.prewarm = em.lifetime;    // the first frame of the rain is a full sky
            fullRate = 1800.0f;
            if (is3D) {
                // A drop that reaches the ground (or a roof) splashes: a few tiny drops thrown up, from the cover map's
                // "collision".
                const Json splash = Json{{"is3D", true},
                                         {"lifetime", 0.3},
                                         {"lifetimeVariance", 0.3},
                                         {"speed", 1.6},
                                         {"speedVariance", 0.5},
                                         {"spread", 65},
                                         {"gravity", Json::array({0, -14, 0})},
                                         {"startSize", 0.035},
                                         {"endSize", 0.012},
                                         {"startColor", Json::array({0.85, 0.9, 1.0, 0.55})},
                                         {"endColor", Json::array({0.85, 0.9, 1.0, 0.0})},
                                         {"layer", 80},
                                         {"maxParticles", 1500}};
                em.subEmitters = Json{{"collision", Json{{"count", 2}, {"chance", 0.7}, {"emitter", splash}}}};
            }
            break;
        case 1:  // snow: falls at about 1.5 m/s and wanders
            em.lifetime = 11.0f;
            em.lifetimeVariance = 0.2f;
            em.gravity = Vec3{0, -3.0f * lenScale, 0};
            em.drag = 2.0f;
            em.noiseStrength = 1.2f * lenScale;
            em.noiseScale = 4.0f * lenScale;
            em.noiseSpeed = 0.3f;
            em.startSize = em.endSize = 0.06f * sizeScale;
            em.sizeVariance = 0.5f;
            em.startColor = em.endColor = Color{1.0f, 1.0f, 1.0f, 0.9f};
            em.prewarm = em.lifetime;  // no stretch: a flake is a dot
            fullRate = 350.0f;
            break;
        default:  // dust: hardly falls, the wind carries it
            em.lifetime = 3.0f;
            em.lifetimeVariance = 0.3f;
            em.gravity = Vec3{0, -0.6f * lenScale, 0};
            em.drag = 1.2f;
            em.noiseStrength = 3.0f * lenScale;
            em.noiseScale = 5.0f * lenScale;
            em.noiseSpeed = 0.5f;
            em.startSize = em.endSize = 0.08f * sizeScale;
            em.sizeVariance = 0.5f;
            em.startColor = em.endColor = Color{0.82f, 0.68f, 0.45f, 0.35f};
            fullRate = 1200.0f;
            break;
    }
    return em;
}

// What the system decides about any emitter it drives, built in or from a prefab: where it is born, in world space, as
// many as the cap.
void force_driven(ParticleEmitter& em, bool is3D) {
    em.emitting = true;
    em.burst = 0;
    em.worldSpace = true;
    em.is3D = is3D;
    em.space = RenderSpace::World;
    em.shape = ParticleShape::Box;
    em.shapeFrom = ParticleShapeFrom::Volume;
    em.shapeDirection = ParticleShapeDirection::Direction;
    em.autoDestroy = true;
    em.maxParticles = std::clamp(em.maxParticles, 1, kPrecipMaxParticles);
}

bool emitter_usable(World& world, Entity e) {
    return !e.is_null() && world.alive(e) && !world.pending_destroy(e) && world.get<ParticleEmitter>(e) != nullptr;
}

void stop_emitter(World& world, PrecipitationState& ps) {
    if (!emitter_usable(world, ps.emitter)) {
        ps.emitter = kNullEntity;
        return;
    }
    world.get<ParticleEmitter>(ps.emitter)->emitting = false;  // autoDestroy ends it when its last drop is gone
}

// One warning per distinct text: Weather.precipitationLooks is read every fixed step.
void warn_look_once(PrecipitationState& ps, const std::string& key, const std::string& text) {
    for (const std::string& w : ps.warnedLooks)
        if (w == key) return;
    ps.warnedLooks.push_back(key);
    FA_WARN("weather", "{}", text);
}

// Warns (once per key) about what Weather.precipitationLooks holds that does nothing: not an object, a key that is not
// a kind, a value that is not a path text. A change of the entry is a new warning (the key of the memory includes the
// value's type).
void check_looks(PrecipitationState& ps, const Weather& w) {
    static const std::vector<std::string> kinds = {"rain", "snow", "dust"};
    const Json& looks = w.precipitationLooks;
    if (looks.is_null() || (looks.is_object() && looks.empty())) return;
    if (!looks.is_object()) {
        warn_look_once(
            ps, std::string("/") + looks.type_name(),
            std::format("Weather.precipitationLooks must be an object like {{\"rain\": \"prefabs/rain.prefab.json\"}}, "
                        "not {}; the built-in looks are used",
                        looks.type_name()));
        return;
    }
    for (auto it = looks.begin(); it != looks.end(); ++it) {
        const std::string& key = it.key();
        const bool known = key == "rain" || key == "snow" || key == "dust";
        if (!known) {
            warn_look_once(
                ps, "key:" + key,
                std::format("Weather.precipitationLooks.{} is not a kind of precipitation and is ignored. {}", key,
                            did_you_mean(key, kinds)));
        } else if (!it->is_string()) {
            warn_look_once(ps, "type:" + key + "/" + it->type_name(),
                           std::format("Weather.precipitationLooks.{} must be the path of a prefab, like "
                                       "\"prefabs/{}.prefab.json\", not {}; the built-in look is used",
                                       key, key, it->type_name()));
        }
    }
}

// The prefab look of a kind, read once per path; null when the Weather names none or it cannot be read (warned once).
const PrecipitationState::Look* prefab_look(PrecipitationState& ps, const Weather& w, int kind) {
    check_looks(ps, w);
    const std::string* path = nullptr;  // points into the Json: no copy per step
    if (w.precipitationLooks.is_object()) {
        const auto it = w.precipitationLooks.find(kind_key(kind));
        if (it != w.precipitationLooks.end() && it->is_string()) path = it->get_ptr<const std::string*>();
    }
    PrecipitationState::Look& look = ps.looks[kind];
    if (!path || path->empty()) {
        if (look.tried) look = PrecipitationState::Look{};
        return nullptr;
    }
    if (!look.tried || look.path != *path) {
        look = PrecipitationState::Look{};
        look.path = *path;
        look.tried = true;
        auto r = load_prefab_particle_emitter(*path);
        if (r) {
            look.emitter = std::move(*r);
            look.ok = true;
        } else {
            FA_WARN("weather", "Weather.precipitationLooks.{}: {}; the built-in look is used", kind_key(kind),
                    r.error().to_string());
        }
    }
    return look.ok ? &look : nullptr;
}

// The emitter of a look that is no longer wanted (another kind, 2D or 3D, another prefab) stops and keeps what it has
// dropped: those drops fall out with the look they were born with, and autoDestroy removes it after the last one. Its
// id is freed for the new one.
void retire_emitter(World& world, PrecipitationState& ps) {
    if (!emitter_usable(world, ps.emitter)) {
        ps.emitter = kNullEntity;
        return;
    }
    stop_emitter(world, ps);
    if (!world.set_id(ps.emitter, "weatherPrecipitationFading"))  // one is still fading out: this one goes at once
        world.destroy(ps.emitter);
    ps.emitter = kNullEntity;
}

}  // namespace

void update_precipitation(World& world, Vec2 design) {
    WeatherStore& store = weather_store(world);
    PrecipitationState& ps = store.precip;
    const WeatherOutput& o = store.output;
    const Weather* base = o.active && !store.base.is_null() && world.alive(store.base)
                              ? std::as_const(world).get<Weather>(store.base)
                              : nullptr;
    const bool on = base && base->precipitationParticles && World::type_of_or_null<ParticleEmitter>() != nullptr;
    const int kind = kind_index(o.kind);
    const bool falls = on && o.precipitation > 0.0f && kind >= 0;
    const bool wet = on && (o.precipitation > 0.0f || o.wetness > 0.0f || o.snowCover > 0.0f || o.puddles > 0.0f);
    if (!wet) {
        ps.cover.deactivate();
        stop_emitter(world, ps);
        return;
    }
    const Entity camEntity = first_rendering_camera(world);  // no allocation: this runs every fixed step
    const Camera* cam = camEntity.is_null() ? nullptr : std::as_const(world).get<Camera>(camEntity);
    if (!cam || !(design.x > 0.0f) || !(design.y > 0.0f)) {
        ps.cover.deactivate();
        stop_emitter(world, ps);
        return;
    }
    const bool is3D = cam->projection == Projection::Perspective;
    const Vec3 camPos = world.world_matrix(camEntity).translation();
    // The cover map is a 3D thing: a 2D scene has no "up" to cast along (a side view and a top-down view share the same
    // components).
    if (is3D)
        ps.cover.begin(camPos, world.rebase_count());
    else
        ps.cover.deactivate();
    if (!falls) {
        stop_emitter(world, ps);
        return;
    }

    // The area drops are born in, around the camera.
    float height = kViewMetres, width = float(kPrecipGridSide) * kPrecipCellSize;
    Vec3 centre = camPos;
    if (!is3D) {
        const OrthoView view = ortho_view(world, design, camEntity, nullptr);
        const float scale = std::max(view.scale, 1e-6f);
        height = design.y * view.viewport.h / scale;
        width = design.x * view.viewport.w / scale;
        centre = Vec3{view.position.x, view.position.y, 0.0f};
        if (!std::isfinite(height) || !std::isfinite(width) || !(height > 0.0f) || !(width > 0.0f)) {
            stop_emitter(world, ps);
            return;
        }
    }
    const float u = is3D ? 1.0f : height / kViewMetres;

    // The emitter: made when needed. Another kind, 2D or 3D, or prefab look starts a new one (the drops in the air keep
    // the look they were born with); a zoom of a 2D view rebuilds the same one in steps of about 19% of the view's
    // height, and the drops in the air take the new gravity and size at once (their lifetime is a few seconds).
    const PrecipitationState::Look* prefab = prefab_look(ps, *base, kind);
    static const std::string noPrefab;
    const std::string& prefabPath = prefab ? prefab->path : noPrefab;
    const std::int64_t heightQ = is3D ? 0 : std::lround(det::f64::log2(double(std::max(height, 1e-6f))) * 4.0);
    PrecipitationState::Built& built = ps.built;
    if (emitter_usable(world, ps.emitter) &&
        (!built.valid || built.kind != kind || built.is3D != is3D || built.prefab != prefabPath))
        retire_emitter(world, ps);
    if (!emitter_usable(world, ps.emitter)) {
        const Entity e = world.create("Precipitation", "weatherPrecipitation");
        world.info(e).streamedProxy = true;
        world.add<ParticleEmitter>(e);
        ps.emitter = e;
        built.valid = false;
    }
    ParticleEmitter* em = world.get<ParticleEmitter>(ps.emitter);
    if (!built.valid || built.height != heightQ) {
        if (prefab) {
            *em = prefab->emitter;
            ps.fullRate = std::max(0.0f, prefab->emitter.rate);
        } else {
            *em = builtin_look(kind, is3D, u, ps.fullRate);
            // The built-in rates are for the 3D spawn area; a 2D strip is as wide as the view.
            if (!is3D) ps.fullRate *= 0.35f * (width / u) / (float(kPrecipGridSide) * kPrecipCellSize);
        }
        force_driven(*em, is3D);
        built.valid = true;
        built.kind = kind;
        built.is3D = is3D;
        built.height = heightQ;
        built.prefab = prefabPath;
    }

    // Per step: how much, where, and the wind's drift made up for (a drop born above the camera falls downwind).
    em->emitting = true;
    em->rate = ps.fullRate * std::clamp(o.precipitation, 0.0f, 1.0f);
    const Vec3 wind = scene_wind_field(world.settings(), world.time()).steady();
    const float windScale = is3D ? 1.0f : kWind2DUnitsPerMetre;
    const float drift = 0.5f * em->lifetime;
    const float boxW = width * (is3D ? 1.0f : 1.35f);
    const float maxOff = 0.3f * boxW;
    const float offX = std::clamp(-wind.x * windScale * drift, -maxOff, maxOff);
    const float offZ = std::clamp(-wind.z * windScale * drift, -maxOff, maxOff);
    Vec3 pos{};
    if (is3D) {
        const bool dust = kind == 2;
        const float thick = dust ? 7.0f : 2.0f;
        em->shapeSize = Vec3{boxW, thick, boxW};
        pos = Vec3{centre.x + offX, centre.y + (dust ? 1.5f : kPrecipHeight - 1.0f), centre.z + offZ};
    } else if (kind == 2) {
        em->shapeSize = Vec3{boxW, height, 0.0f};  // the dust fills the whole view
        pos = Vec3{centre.x + offX, centre.y, centre.z};
    } else {
        em->shapeSize = Vec3{boxW, 0.01f * height, 0.0f};
        pos = Vec3{centre.x + offX, centre.y + 0.54f * height, centre.z};
    }
    world.set_world_position(ps.emitter, pos);
}

}  // namespace fa
