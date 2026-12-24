// Skid marks, dust, sound and rumble of the vehicles (fa/runtime/vehicle_feel.h).
#include "fa/runtime/vehicle_feel.h"

#include <algorithm>
#include <cmath>
#include <optional>
#include <utility>
#include <vector>

#include "fa/audio/audio.h"
#include "fa/core/det_math.h"
#include "fa/core/strings.h"
#include "fa/physics/physics.h"
#include "fa/platform/input.h"
#include "fa/scene/components.h"
#include "fa/scene/ground_fx.h"
#include "fa/scene/vehicle.h"
#include "fa/scene/weather.h"
#include "fa/scene/wind.h"

#include "static_surface.h"

namespace fa {

namespace {

constexpr float kPointSpacing = 0.15f;     // m between two points of a mark
constexpr float kBreakDistance = 2.5f;     // m: a longer jump starts another strip
constexpr std::size_t kStripPoints = 64;   // points of one strip, then the next one
constexpr std::size_t kBatchPoints = 256;  // points of a batch of finished strips
constexpr float kBatchReach = 40.0f;       // m between the strips of a batch
// Meshes at once: each takes GPU buffers from a pool the whole game shares.
constexpr std::size_t kMaxMarks = 256;
constexpr std::size_t kMaxOpen = 96;      // strips being drawn at once
constexpr float kMarkRange = 200.0f;      // m from the camera: no new marks
constexpr std::size_t kMaxSprays = 64;    // wheel sprays alive at once
constexpr std::size_t kMaxSoundCars = 8;  // vehicles that sound: the nearest
constexpr float kMarkLift = 0.02f;        // m over the ground, against z-fighting
constexpr float kDustNear = 60.0f;        // m from the camera: all the dust
constexpr float kDustFar = 150.0f;        // none
constexpr float kSoundRange = 150.0f;     // m
constexpr double kSilentSeconds = 1.5;    // a loop nobody hears gives its voice back after this
constexpr int kNearPriority = 190;        // voices of the nearest vehicle: over a sound of the game (128)
constexpr int kFarPriority = 110;         // of the others: under it
constexpr float kDegrees = 57.29577951308232f;

float unit(float v) { return std::isfinite(v) ? std::clamp(v, 0.0f, 1.0f) : 0.0f; }

// How much a tyre slides, 0..1: spinning or locked past 15 %, or going sideways past 7 degrees.
float slide_of(float slipRatio, float slipAngle) {
    return unit(std::max((std::fabs(slipRatio) - 0.15f) / 0.45f, (std::fabs(slipAngle) - 7.0f) / 15.0f));
}

// Where the scene is seen from: every camera of a split screen, and the one that draws first.
struct Cameras {
    std::vector<Vec3> all;
    std::optional<Vec3> first;
    // Metres from `p` to the nearest camera; 0 without one.
    float distance(Vec3 p) const {
        float best = all.empty() ? 0.0f : length(all.front() - p);
        for (const Vec3 at : all) best = std::min(best, length(at - p));
        return best;
    }
};

Cameras cameras_of(World& world) {
    Cameras out;
    int depth = 0;
    world.each<Camera>([&](Entity e, Camera& c) {
        if (!c.primary || !c.renderTarget.empty() || !world.active_in_hierarchy(e)) return;
        const Vec3 at = world.world_matrix(e).translation();
        out.all.push_back(at);
        if (out.first && c.depth >= depth) return;
        out.first = at;
        depth = c.depth;
    });
    return out;
}

// One wheel this step.
struct Contact {
    const Wheel* wheel = nullptr;
    const WheelState* state = nullptr;
    const VehicleEffects* effects = nullptr;
    Surface surface;
    Vec3 velocity;       // of the vehicle
    float speed = 0.0f;  // of the vehicle, m/s
    float roll = 0.0f;   // of the tyre's surface, m/s
    float slide = 0.0f;
};

// ---- marks ----------------------------------------------------------------------------------------------------------------

void destroy_mesh(World& world, GroundMark& mark) {
    if (!mark.mesh.empty()) (void)world.meshes().destroy(mark.mesh);
    mark.mesh.clear();
}

float age_alpha(const GroundMark& mark, const GroundMarkPoint& p, double now) {
    if (!(mark.fadeSeconds > 0.0f)) return 1.0f;
    return unit((mark.fadeSeconds - float(now - p.born)) / (mark.fadeSeconds / 3.0f));
}

void build_mesh(World& world, GroundMark& mark, double now) {
    mark.dirty = false;
    const std::size_t n = mark.points.size();
    if (n < 2) return;
    MeshInput in;
    in.positions.reserve(n * 6);
    for (const GroundMarkPoint& p : mark.points) {
        const float alpha = p.color.a * age_alpha(mark, p, now);
        for (const Vec3 v : {p.left, p.right}) {
            in.positions.insert(in.positions.end(), {v.x, v.y, v.z});
            in.normals.insert(in.normals.end(), {p.normal.x, p.normal.y, p.normal.z});
            in.colors.insert(in.colors.end(), {p.color.r, p.color.g, p.color.b, alpha});
            in.tangents.insert(in.tangents.end(), {1.0f, 0.0f, 0.0f, 1.0f});
        }
    }
    for (std::uint32_t i = 0; i + 1 < n; ++i) {
        if (mark.points[i + 1].first) continue;
        const std::uint32_t a = i * 2;
        in.indices.insert(in.indices.end(), {a, a + 1, a + 3, a, a + 3, a + 2});
    }
    in.hasIndices = true;
    MeshSubmesh sm;
    sm.material.blend = true;
    sm.material.doubleSided = true;
    sm.material.metallic = 0.0f;
    sm.material.roughness = 0.9f;
    sm.count = kSubmeshToEnd;
    in.submeshes.push_back(std::move(sm));
    if (mark.mesh.empty()) {
        if (auto id = world.meshes().create_hidden(in)) mark.mesh = *id;
    } else {
        (void)world.meshes().update(mark.mesh, in);
    }
}

void add_point(GroundMark& mark, const GroundMarkPoint& p) {
    mark.oldest = mark.points.empty() ? p.born : std::min(mark.oldest, p.born);
    mark.newest = mark.points.empty() ? p.born : std::max(mark.newest, p.born);
    mark.points.push_back(p);
    mark.dirty = true;
}

GroundMark* open_mark(GroundFx& fx, Entity wheel) {
    for (auto it = fx.marks.rbegin(); it != fx.marks.rend(); ++it)
        if ((*it)->open && (*it)->wheel == wheel) return it->get();
    return nullptr;
}

// Adds what this wheel drew, or ends its strip.
void mark_wheel(World& world, GroundFx& fx, const Contact& t, const Cameras& cameras, double now) {
    const WheelState& s = *t.state;
    GroundMark* mark = open_mark(fx, s.wheel);
    const float loose = t.surface.loose > 0.0f ? std::min(t.surface.loose, 1.0f) * 0.45f : 0.0f;
    const float hard = std::max(t.slide, loose);
    const bool moving = t.speed > 0.6f || std::fabs(t.roll) > 1.5f;
    if (!t.effects->skidMarks || !s.grounded || !moving || hard <= 0.0f || world.settings().skidMarkPoints <= 0 ||
        cameras.distance(s.point) > kMarkRange || !is_static_surface(world, s.ground)) {
        if (mark) mark->open = false;
        return;
    }
    if (mark && !mark->points.empty()) {
        const GroundMarkPoint& last = mark->points.back();
        const Vec3 end = mark->origin + (last.left + last.right) * 0.5f;
        const float gone = length(s.point - end);
        if (mark->surface != t.surface.name || gone > kBreakDistance) {
            mark->open = false;
            mark = nullptr;
        } else if (gone < kPointSpacing) {
            return;
        }
    }
    const Vec3 normal = length_sq(s.normal) > 0.5f ? normalize(s.normal) : Vec3{0, 1, 0};
    Vec3 along = t.velocity;
    if (mark && !mark->points.empty())
        along = s.point - (mark->origin + (mark->points.back().left + mark->points.back().right) * 0.5f);
    Vec3 side = cross(normal, along);
    side = length_sq(side) > 1e-8f ? normalize(side) : Vec3{1, 0, 0};
    const float half = t.wheel->width * (t.surface.loose > 0.0f ? 0.5f : 0.42f);
    GroundMarkPoint p;
    p.normal = normal;
    p.color = t.surface.markColor;
    p.color.a = unit(p.color.a * hard);
    p.born = now;
    if (!mark && std::ranges::count_if(fx.marks, [](const auto& m) { return m->open; }) >= std::ptrdiff_t(kMaxOpen))
        return;
    auto start = [&](Vec3 origin) {
        auto fresh = std::make_unique<GroundMark>();
        fresh->owner = s.chassis;
        fresh->wheel = s.wheel;
        fresh->surface = t.surface.name;
        fresh->origin = origin;
        fresh->fadeSeconds = std::max(t.effects->markSeconds, 0.0f);
        fx.marks.push_back(std::move(fresh));
        return fx.marks.back().get();
    };
    // A small cap makes short strips, so that dropping the oldest never drops everything.
    const std::size_t full = std::clamp<std::size_t>(std::size_t(world.settings().skidMarkPoints) / 4, 4, kStripPoints);
    if (mark && mark->points.size() >= full) {  // full: the next strip starts where this one ends
        GroundMarkPoint joint = mark->points.back();
        const Vec3 moved = mark->origin - s.point;
        joint.left += moved;
        joint.right += moved;
        joint.first = true;
        mark->open = false;
        mark = start(s.point);
        add_point(*mark, joint);
    }
    if (!mark) mark = start(s.point);
    const Vec3 at = s.point - mark->origin + normal * kMarkLift;
    p.left = at - side * half;
    p.right = at + side * half;
    p.first = mark->points.empty();
    add_point(*mark, p);
}

// Moves the strips that ended into the newest batch of their vehicle; one that does not fit starts the next batch.
void batch_strips(World& world, GroundFx& fx) {
    const std::size_t most = std::min(std::size_t(std::max(world.settings().skidMarkPoints, 0)) / 4, kBatchPoints);
    for (std::size_t i = 0; i < fx.marks.size(); ++i) {
        GroundMark& m = *fx.marks[i];
        if (m.open || m.batch || m.points.size() < 2) continue;
        GroundMark* batch = nullptr;
        for (auto it = fx.marks.rbegin(); it != fx.marks.rend() && !batch; ++it)
            if ((*it)->batch && (*it)->owner == m.owner && (*it)->fadeSeconds == m.fadeSeconds) batch = it->get();
        if (!batch || batch->points.size() + m.points.size() > most || length(batch->origin - m.origin) > kBatchReach) {
            m.batch = true;
            continue;
        }
        const Vec3 moved = m.origin - batch->origin;
        for (GroundMarkPoint p : m.points) {
            p.left += moved;
            p.right += moved;
            add_point(*batch, p);
        }
        m.points.clear();  // keep_marks drops it
    }
}

void keep_marks(World& world, GroundFx& fx, double now) {
    batch_strips(world, fx);
    const bool refade = now - fx.fadedAt >= 0.5 || now < fx.fadedAt;
    if (refade) fx.fadedAt = now;
    std::size_t total = 0;
    for (const auto& m : fx.marks) total += m->points.size();
    const std::size_t cap = std::size_t(std::max(world.settings().skidMarkPoints, 0));
    std::size_t strips = fx.marks.size();
    std::erase_if(fx.marks, [&](std::unique_ptr<GroundMark>& m) {
        const bool expired = m->fadeSeconds > 0.0f && (m->points.empty() || now - m->newest >= double(m->fadeSeconds));
        const bool stub = !m->open && m->points.size() < 2;
        const bool over = total > cap || strips > kMaxMarks;  // the oldest first
        if (!expired && !stub && !over) return false;
        total -= m->points.size();
        --strips;
        destroy_mesh(world, *m);
        return true;
    });
    for (auto& m : fx.marks) {
        const bool fading = refade && m->fadeSeconds > 0.0f && !m->points.empty() &&
                            now - m->oldest >= double(m->fadeSeconds) * 2.0 / 3.0;
        if (m->dirty || fading) build_mesh(world, *m, now);
    }
}

// ---- dust and spray -------------------------------------------------------------------------------------------------------

ParticleEmitter spray_emitter(bool water, const Color& color) {
    ParticleEmitter em;
    em.is3D = true;
    em.worldSpace = true;
    em.maxParticles = 160;
    em.lifetime = water ? 0.6f : 1.5f;
    em.lifetimeVariance = water ? 0.2f : 0.6f;
    em.speed = water ? 3.0f : 1.2f;
    em.speedVariance = water ? 1.2f : 0.8f;
    em.spread = water ? 40.0f : 70.0f;
    em.gravity = water ? Vec3{0.0f, -9.8f, 0.0f} : Vec3{0.0f, -0.4f, 0.0f};
    em.drag = water ? 0.3f : 1.4f;
    em.startSize = water ? 0.14f : 0.35f;
    em.endSize = water ? 0.4f : 1.7f;
    em.startColor = color;
    em.endColor = color;
    em.endColor.a = 0.0f;
    return em;
}

// Sets what the wheel's spray of one kind emits this step.
void feed_spray(GroundFx& fx, const Contact& t, bool water, const Color& color, float rate) {
    const WheelState& s = *t.state;
    const std::string surface = water ? std::string("water") : t.surface.name;
    GroundSpray* spray = nullptr;
    for (auto& have : fx.sprays)
        if (have->wheel == s.wheel && have->surface == surface) spray = have.get();
    if (!spray) {
        if (fx.sprays.size() >= kMaxSprays) return;
        auto fresh = std::make_unique<GroundSpray>();
        fresh->owner = s.chassis;
        fresh->wheel = s.wheel;
        fresh->surface = surface;
        fresh->state.sim.seed(s.wheel.bits() * 2u + (water ? 1u : 0u));
        fx.sprays.push_back(std::move(fresh));
        spray = fx.sprays.back().get();
    }
    spray->emitter = spray_emitter(water, color);
    spray->emitter.rate = rate;
    // Thrown back and up.
    Vec3 back = t.speed > 0.5f ? normalize(t.velocity) * -1.0f : Vec3{};
    back.y += 0.8f;
    spray->aim = normalize(back);
    spray->at = s.point + Vec3{0.0f, 0.1f, 0.0f};
    spray->state.seen = true;
}

void spray_wheel(GroundFx& fx, const Contact& t, float wetness, const Cameras& cameras) {
    if (!t.effects->dust || !t.state->grounded) return;
    const float pace = std::max(t.speed, std::fabs(t.roll - t.speed));
    if (pace < 1.0f) return;
    const float closeness = unit((kDustFar - cameras.distance(t.state->point)) / (kDustFar - kDustNear));
    const float amount = std::clamp(t.effects->dustAmount, 0.0f, 4.0f) * closeness;
    const float rate = 30.0f * amount * std::min(pace / 12.0f, 2.0f) * (1.0f + 2.0f * t.slide);
    if (!(rate > 0.5f)) return;
    float water = 0.0f;
    if (t.wheel->waterDepth > 0.003f)
        water = 1.0f;
    else if (wetness > 0.5f && t.surface.loose < 0.5f)
        water = wetness * 0.35f;
    if (water > 0.0f) feed_spray(fx, t, true, Color{0.82f, 0.86f, 0.9f, 0.55f}, rate * water * 1.5f);
    if (t.surface.dust > 0.01f && t.wheel->waterDepth <= 0.003f) {
        Color c = t.surface.dustColor;
        c.a = unit(c.a * 0.5f);
        feed_spray(fx, t, false, c, rate * unit(t.surface.dust) * (1.0f - wetness * 0.8f));
    }
}

void step_sprays(World& world, GroundFx& fx, float dt) {
    ParticleEnv env;
    env.is3D = true;
    env.wind = scene_wind_field(world.settings(), world.time());
    for (auto& s : fx.sprays) {
        s->emitter.emitting = s->state.seen;
        s->state.seen = false;
        // The emitter throws along its +Y (direction 90): tilt and turn it that way.
        const Vec3 a = s->aim;
        const float tilt = det::atan2(std::sqrt(a.x * a.x + a.z * a.z), a.y) * kDegrees;
        env.emitter = Mat4::trs(s->at, {tilt, det::atan2(a.x, a.z) * kDegrees, 0.0f}, {1.0f, 1.0f, 1.0f});
        s->state.sim.step(s->emitter, env, dt);
    }
    std::erase_if(fx.sprays,
                  [](const std::unique_ptr<GroundSpray>& s) { return !s->emitter.emitting && s->state.sim.empty(); });
}

// ---- sound ----------------------------------------------------------------------------------------------------------------

struct EngineLoop {
    std::string clip;
    float rpm = 0.0f;
};

std::vector<EngineLoop> engine_loops(const Json& list) {
    std::vector<EngineLoop> out;
    if (!list.is_array()) return out;
    for (const Json& item : list) {
        if (out.size() >= kVehicleMaxEngineLoops) break;
        if (!item.is_object()) continue;
        const auto clip = item.find("clip");
        const auto rpm = item.find("rpm");
        if (clip == item.end() || !clip->is_string() || rpm == item.end() || !rpm->is_number()) continue;
        out.push_back({clip->get<std::string>(), float(std::clamp(rpm->get<double>(), 100.0, 100000.0))});
    }
    std::stable_sort(out.begin(), out.end(), [](const EngineLoop& a, const EngineLoop& b) { return a.rpm < b.rpm; });
    return out;
}

bool has_sound(const VehicleEffects& e) {
    return (e.engineLoops.is_array() && !e.engineLoops.empty()) || !e.squealSound.empty() || !e.gravelSound.empty() ||
           !e.windSound.empty() || !e.gearSound.empty() || !e.impactSound.empty();
}

}  // namespace

void VehiclePresentation::step(World& world, Physics& physics, Input& input, Audio* audio, const SurfaceTable& surfaces,
                               std::size_t firstEvent, float dt) {
    if (!(dt > 0.0f)) return;  // a frozen step changes nothing; frame() silences the loops
    GroundFx& fx = world.ground_fx();
    const bool vehicles = world.count<Vehicle>() > 0;
    if (!vehicles && fx.marks.empty() && fx.sprays.empty() && cars_.empty()) return;
    const double now = world.time();
    const WeatherOutput& weather = weather_output(world);
    const Cameras cameras = cameras_of(world);
    const std::optional<Vec3>& camera = cameras.first;
    static const VehicleEffects kDefaults;

    // What each vehicle's wheels are doing, for its sounds and its rumble.
    struct Drive {
        float squeal = 0.0f, gravel = 0.0f, kerb = 0.0f, slide = 0.0f;
    };
    std::map<std::uint64_t, Drive> drives;
    std::vector<std::uint64_t> wheels;
    for (const WheelState& s : physics.wheel_states()) {
        const Wheel* wheel = world.get<Wheel>(s.wheel);
        const Vehicle* vehicle = world.get<Vehicle>(s.chassis);
        if (!wheel || !vehicle) continue;
        wheels.push_back(s.wheel.bits());
        Contact t;
        t.wheel = wheel;
        t.state = &s;
        const VehicleEffects* effects = world.get<VehicleEffects>(s.chassis);
        t.effects = effects ? effects : &kDefaults;
        if (const RigidBody3D* body = world.get<RigidBody3D>(s.chassis)) t.velocity = body->velocity;
        t.speed = length(t.velocity);
        t.roll = s.angularSpeed * wheel->radius;
        if (s.grounded) {
            t.surface = surface_under_weather(surfaces, wheel->surface.empty() ? kDefaultSurface : wheel->surface,
                                              weather.wetness, weather.snowCover);
            if (t.speed > 1.0f || std::fabs(t.roll) > 1.5f) t.slide = slide_of(s.slipRatio, s.slipAngle);
        }
        mark_wheel(world, fx, t, cameras, now);
        spray_wheel(fx, t, unit(weather.wetness), cameras);

        Drive& d = drives[s.chassis.bits()];
        auto [previous, first] = compression_.try_emplace(s.wheel.bits(), s.compression);
        if (!first && s.grounded && dt > 0.0f)
            d.kerb = std::max(d.kerb, unit((std::fabs(s.compression - previous->second) / dt - 0.5f) / 1.5f));
        previous->second = s.compression;
        d.slide = std::max(d.slide, t.slide);
        if (s.grounded && t.surface.loose < 0.3f) d.squeal = std::max(d.squeal, t.slide);
        if (s.grounded && t.surface.loose >= 0.3f)
            d.gravel = std::max(d.gravel, unit(std::max(t.speed, std::fabs(t.roll)) / 20.0f));
    }
    // A wheel that is gone ends its strip.
    std::sort(wheels.begin(), wheels.end());
    const auto present = [&](std::uint64_t bits) { return std::binary_search(wheels.begin(), wheels.end(), bits); };
    for (auto& m : fx.marks)
        if (m->open && !present(m->wheel.bits())) m->open = false;
    std::erase_if(compression_, [&](const auto& kv) { return !present(kv.first); });
    keep_marks(world, fx, now);
    step_sprays(world, fx, dt);

    // Which vehicles sound: the nearest ones with sounds.
    std::vector<std::pair<float, Entity>> loud;
    if (audio)
        world.each<Vehicle, VehicleEffects>([&](Entity e, Vehicle&, VehicleEffects& fxs) {
            if (!world.active_in_hierarchy(e) || !has_sound(fxs)) return;
            const float d = camera ? length(*camera - world.world_matrix(e).translation()) : 0.0f;
            if (d < kSoundRange) loud.emplace_back(d, e);
        });
    std::stable_sort(loud.begin(), loud.end(), [](const auto& a, const auto& b) { return a.first < b.first; });
    if (loud.size() > kMaxSoundCars) loud.resize(kMaxSoundCars);
    for (auto& [bits, car] : cars_) car.seen = false;

    int priority = kNearPriority;
    const auto keep_loop = [&](Loop& loop, const std::string& clip, float volume, float pitch, Vec3 at) {
        if (loop.voice != 0 && (loop.clip != clip || !audio->is_playing(loop.voice))) {
            audio->stop(loop.voice);
            loop.voice = 0;
        }
        if (clip.empty()) return;
        if (loop.clip != clip) loop.retryAt = 0.0;
        loop.clip = clip;
        if (volume > 0.001f) {
            loop.silentSince = -1.0;
        } else {
            if (loop.voice == 0) return;
            if (loop.silentSince < 0.0) loop.silentSince = now;
            if (now - loop.silentSince >= kSilentSeconds) {
                audio->stop(loop.voice);
                loop.voice = 0;
                return;
            }
        }
        if (loop.voice == 0) {
            if (now < loop.retryAt) return;
            PlayParams p;
            p.volume = 0.0f;
            p.loop = true;
            p.priority = priority;
            loop.voice = audio->play(clip, p);
            if (loop.voice == 0) {
                loop.retryAt = now + 5.0;
                return;
            }
        }
        audio->set_voice_at(world, loop.voice, at, volume, pitch, kSoundRange);
    };
    const auto one_shot = [&](const std::string& clip, float volume, Vec3 at) {
        if (clip.empty() || !(volume > 0.0f)) return;
        PlayParams p;
        p.volume = unit(volume);
        audio->play_at(world, clip, p, at, kSoundRange);
    };

    for (const auto& [distance, e] : loud) {
        const Vehicle& v = *world.get<Vehicle>(e);
        const VehicleEffects& s = *world.get<VehicleEffects>(e);
        Car& car = cars_[e.bits()];
        car.seen = true;
        const Drive d = drives[e.bits()];
        const Vec3 at = world.world_matrix(e).translation();
        const float volume = unit(s.volume);
        const RigidBody3D* body = world.get<RigidBody3D>(e);
        const float speed = body ? length(body->velocity) : std::fabs(v.speed);

        const std::vector<EngineLoop> loops = engine_loops(s.engineLoops);
        const float rpm = std::max(v.rpm, 0.0f);
        const float load = (0.55f + 0.45f * unit(v.throttle)) * 0.7f * volume;
        for (std::size_t i = 0; i < 4; ++i) {
            float weight = 0.0f, pitch = 1.0f;
            if (i < loops.size()) {
                // Equal power between the loop under this speed and the one over it.
                const float r = loops[i].rpm;
                if (rpm <= r)
                    weight = i == 0 ? 1.0f : unit((rpm - loops[i - 1].rpm) / std::max(r - loops[i - 1].rpm, 1.0f));
                else
                    weight = i + 1 == loops.size()
                                 ? 1.0f
                                 : unit((loops[i + 1].rpm - rpm) / std::max(loops[i + 1].rpm - r, 1.0f));
                weight = std::sqrt(weight);
                pitch = std::clamp(rpm / r, 0.5f, 2.5f);
            }
            keep_loop(car.loops[i], i < loops.size() ? loops[i].clip : std::string(), weight * load, pitch, at);
        }
        keep_loop(car.loops[4], s.squealSound, d.squeal * unit(speed / 8.0f + 0.3f) * volume * 0.8f,
                  0.9f + 0.25f * d.squeal, at);
        keep_loop(car.loops[5], s.gravelSound, d.gravel * volume * 0.8f, 0.8f + 0.5f * d.gravel, at);
        const float wind = unit((speed - 15.0f) / 35.0f);
        keep_loop(car.loops[6], s.windSound, wind * volume * 0.7f, 0.9f + 0.3f * wind, at);
        priority = kFarPriority;
    }
    for (auto it = cars_.begin(); it != cars_.end();) {
        const Entity e = Entity::from_bits(it->first);
        if (!it->second.seen && audio)
            for (Loop& loop : it->second.loops) {
                if (loop.voice != 0) audio->stop(loop.voice);
                loop = Loop{};
            }
        const bool keep = world.alive(e) && world.get<Vehicle>(e);
        it = keep ? std::next(it) : cars_.erase(it);
    }

    // Gear changes and landings of this step.
    std::map<std::uint64_t, float> landed;
    for (std::size_t i = firstEvent; i < world.events().game.size(); ++i) {
        const GameEvent& ev = world.events().game[i];
        const bool gear = ev.name == "vehicle.gear";
        if (!gear && ev.name != "vehicle.landed") continue;
        if (!world.alive(ev.source)) continue;
        const float impact = gear ? 0.0f : ev.data.value("impact", 0.0f);
        if (!gear) landed[ev.source.bits()] = unit(impact / 6.0f);
        const VehicleEffects* s = world.get<VehicleEffects>(ev.source);
        if (!audio || !s || !cars_.count(ev.source.bits())) continue;
        const Vec3 at = world.world_matrix(ev.source).translation();
        if (gear && ev.data.value("gear", 0) != 0)
            one_shot(s->gearSound, unit(s->volume) * 0.5f, at);
        else if (!gear && impact > 1.0f)
            one_shot(s->impactSound, unit(s->volume) * unit(impact / 6.0f), at);
    }

    // The gamepad of whoever drives.
    for (const auto& [bits, d] : drives) {
        const Entity e = Entity::from_bits(bits);
        const Vehicle* v = world.get<Vehicle>(e);
        const VehicleEffects* own = world.get<VehicleEffects>(e);
        const VehicleEffects& s = own ? *own : kDefaults;
        if (!v || !s.rumble || !v->inputActions.is_object() || v->inputActions.empty()) continue;
        int pad = 0;
        if (const auto it = v->inputActions.find("player"); it != v->inputActions.end() && it->is_number())
            pad = input.player_pad(int(std::clamp(it->get<double>(), 0.0, 16.0)));
        if (pad < 0) continue;
        const auto landing = landed.find(bits);
        const float hit = landing != landed.end() ? landing->second : 0.0f;
        const float strength = unit(s.rumbleStrength);
        const float low = unit(hit + d.kerb * 0.6f) * strength;
        const float high = unit(d.slide * 0.45f + d.kerb * 0.4f) * strength;
        Car& car = cars_[bits];
        if (std::max(low, high) < 0.06f) continue;  // it runs out by itself: a game's own rumble is not cut
        const bool changed = std::fabs(low - car.low) > 0.15f || std::fabs(high - car.high) > 0.15f;
        if (!changed && hit <= 0.0f && now - car.rumbledAt < 0.08 && now >= car.rumbledAt) continue;
        car.low = low;
        car.high = high;
        car.rumbledAt = now;
        input.rumble(RumbleRequest{pad, low, high, hit > 0.0f ? 0.25f : 0.12f});
    }
}

void VehiclePresentation::frame(Audio* audio, bool paused) {
    if (!audio || !paused) return;
    for (auto& [bits, car] : cars_)
        for (Loop& loop : car.loops)
            if (loop.voice != 0) audio->set_voice_volume(loop.voice, 0.0f, 0.05f, false);
}

void VehiclePresentation::clear(Audio* audio) {
    if (audio)
        for (auto& [bits, car] : cars_)
            for (Loop& loop : car.loops)
                if (loop.voice != 0) audio->stop(loop.voice);
    cars_.clear();
    compression_.clear();
}

}  // namespace fa
