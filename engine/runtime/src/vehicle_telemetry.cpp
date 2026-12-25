// The recorder of fa/runtime/vehicle_telemetry.h: rings of samples and their summaries.
#include "fa/runtime/vehicle_telemetry.h"

#include <algorithm>
#include <cmath>

#include "fa/physics/physics.h"
#include "fa/physics/wheels.h"
#include "fa/scene/components.h"
#include "fa/scene/vehicle.h"

namespace fa {

const TelemetryChannelInfo kTelemetryChannels[static_cast<int>(TelemetryChannel::Count)] = {
    {"speed", 3},  {"rpm", 0},   {"gear", 0},          {"throttle", 3},  {"brake", 3},    {"handbrake", 3},
    {"clutch", 3}, {"steer", 3}, {"steeringAngle", 2}, {"accelLong", 2}, {"accelLat", 2}, {"x", 3},
    {"y", 3},      {"z", 3},
};

const TelemetryChannelInfo kTelemetryWheelChannels[static_cast<int>(TelemetryWheelChannel::Count)] = {
    {"load", 0},    {"slipRatio", 4},    {"slipAngle", 3},  {"compression", 4},  {"grounded", 0},
    {"surface", 0}, {"angularSpeed", 2}, {"wheelAngle", 2}, {"longitudinal", 0}, {"lateral", 0},
};

namespace {

constexpr std::size_t kVehicleValues = static_cast<std::size_t>(TelemetryChannel::Count);
constexpr std::size_t kWheelValues = static_cast<std::size_t>(TelemetryWheelChannel::Count);
constexpr std::size_t kMaxSurfaceNames = 256;
constexpr float kStandingSpeed = 0.5f;     // m/s: a vehicle this slow stands
constexpr float kHundred = 100.0f / 3.6f;  // m/s
constexpr float kBrakingSpeed = 5.0f;      // m/s over which pressing the brake hard is a braking
constexpr float kAverageSeconds = 0.25f;   // the accelerations of a summary are means over this, not spikes
constexpr int kMaxLapsReported = 100;

// Further than a vehicle this fast drives in `dt`: a teleport.
bool jumped(float moved, float speed, float dt) { return moved > 1.0f + 2.0f * std::fabs(speed) * dt; }

float finite(float v) { return std::isfinite(v) ? v : 0.0f; }

double rounded(double v, int decimals) {
    if (!std::isfinite(v)) return 0.0;
    double scale = 1.0;  // no std::pow: a reported value is the same on every platform
    for (int i = 0; i < decimals; ++i) scale *= 10.0;
    const double r = std::round(v * scale) / scale;
    return r == 0.0 ? 0.0 : r;  // never -0
}

}  // namespace

VehicleRecording::VehicleRecording(std::vector<WheelInfo> wheels, int capacity, float step)
    : wheels_(std::move(wheels)), capacity_(std::max(capacity, 1)), step_(step) {
    stride_ = kVehicleValues + wheels_.size() * kWheelValues;
    data_.assign(static_cast<std::size_t>(capacity_) * stride_, 0.0f);
    times_.assign(static_cast<std::size_t>(capacity_), 0.0);
    durations_.assign(static_cast<std::size_t>(capacity_), 0.0f);
}

float VehicleRecording::wheel_value(int i, int wheel, TelemetryWheelChannel c) const {
    return data_[slot(i) * stride_ + kVehicleValues + static_cast<std::size_t>(wheel) * kWheelValues +
                 static_cast<std::size_t>(c)];
}

const std::string& VehicleRecording::surface_name(float index) const {
    static const std::string kNone;
    if (!(index >= 0.0f) || index >= static_cast<float>(surfaces_.size())) return kNone;
    return surfaces_[static_cast<std::size_t>(index)];
}

float VehicleRecording::surface_index(const std::string& name) {
    if (name.empty()) return -1.0f;
    const auto found = std::find(surfaces_.begin(), surfaces_.end(), name);
    if (found != surfaces_.end()) return static_cast<float>(found - surfaces_.begin());
    if (surfaces_.size() >= kMaxSurfaceNames) return -1.0f;
    surfaces_.push_back(name);
    return static_cast<float>(surfaces_.size() - 1);
}

void VehicleRecording::sample(const World& world, const VehicleWheelStates& states, Entity vehicle, float dt) {
    const Vehicle* v = world.get<Vehicle>(vehicle);
    if (!v || !(dt > 0.0f)) return;
    const Mat4 m = world.world_matrix(vehicle);
    const Vec3 origin = m.transform_point({0, 0, 0});
    const Vec3 right = normalize(m.transform_point({1, 0, 0}) - origin);
    const Vec3 forward = normalize(origin - m.transform_point({0, 0, 1}));
    const RigidBody3D* body = world.get<RigidBody3D>(vehicle);
    const Vec3 velocity = body ? body->velocity : Vec3{};
    const bool broken = reset_ || jumped(length(origin - position_), v->speed, dt);
    const Vec3 accel = broken ? Vec3{} : (velocity - velocity_) * (1.0f / dt);
    velocity_ = velocity;
    position_ = origin;
    reset_ = false;
    clock_ += static_cast<double>(dt);
    ++total_;

    int at = 0;
    if (size_ < capacity_) {
        at = (first_ + size_) % capacity_;
        ++size_;
    } else {
        at = first_;
        first_ = (first_ + 1) % capacity_;
    }
    times_[static_cast<std::size_t>(at)] = clock_;
    durations_[static_cast<std::size_t>(at)] = dt;
    float* out = data_.data() + static_cast<std::size_t>(at) * stride_;
    const auto put = [&](TelemetryChannel c, float value) { out[static_cast<std::size_t>(c)] = finite(value); };
    put(TelemetryChannel::Speed, v->speed);
    put(TelemetryChannel::Rpm, v->rpm);
    put(TelemetryChannel::Gear, static_cast<float>(v->currentGear));
    put(TelemetryChannel::Throttle, v->throttle);
    put(TelemetryChannel::Brake, v->brake);
    put(TelemetryChannel::Handbrake, v->handbrake);
    put(TelemetryChannel::Clutch, v->clutch);
    put(TelemetryChannel::Steer, v->steer);
    put(TelemetryChannel::SteeringAngle, v->steeringAngle);
    put(TelemetryChannel::AccelLong, dot(accel, forward));
    put(TelemetryChannel::AccelLat, dot(accel, right));
    put(TelemetryChannel::X, origin.x);
    put(TelemetryChannel::Y, origin.y);
    put(TelemetryChannel::Z, origin.z);

    float* wheel = out + kVehicleValues;
    for (const WheelInfo& info : wheels_) {
        std::fill(wheel, wheel + kWheelValues, 0.0f);
        const auto set = [&](TelemetryWheelChannel c, float value) {
            wheel[static_cast<std::size_t>(c)] = finite(value);
        };
        const Wheel* w = world.alive(info.wheel) ? world.get<Wheel>(info.wheel) : nullptr;
        set(TelemetryWheelChannel::Surface, -1.0f);
        if (w) {
            set(TelemetryWheelChannel::Load, w->load);
            set(TelemetryWheelChannel::SlipRatio, w->slipRatio);
            set(TelemetryWheelChannel::SlipAngle, w->slipAngle);
            set(TelemetryWheelChannel::Compression, w->compression);
            set(TelemetryWheelChannel::Grounded, w->grounded ? 1.0f : 0.0f);
            set(TelemetryWheelChannel::Surface, surface_index(w->surface));
            set(TelemetryWheelChannel::AngularSpeed, w->angularSpeed);
            set(TelemetryWheelChannel::WheelAngle, w->steeringAngle);
            const auto found = states.find(info.wheel.bits());
            if (found != states.end()) {
                set(TelemetryWheelChannel::Longitudinal, found->second->longitudinal);
                set(TelemetryWheelChannel::Lateral, found->second->lateral);
            }
        }
        wheel += kWheelValues;
    }
}

std::shared_ptr<VehicleRecording> VehicleTelemetry::start(const World& world, Entity e, double seconds, float step) {
    VehicleLayout layout;
    if (!(step > 0.0f) || !wheeled_vehicle_layout(world, e, step, layout)) return nullptr;
    const auto found = std::find_if(rings_.begin(), rings_.end(), [&](const auto& r) { return r.first == e; });
    if (found == rings_.end() && count() >= kTelemetryMaxRecordings) return nullptr;
    std::vector<VehicleRecording::WheelInfo> wheels;
    wheels.reserve(layout.wheels.size());
    for (const VehicleWheelLayout& w : layout.wheels)
        wheels.push_back({w.wheel, world.id_of(w.wheel), w, world.info(w.wheel).name});
    const std::size_t bytes =
        (kVehicleValues + wheels.size() * kWheelValues + 1) * sizeof(float) + sizeof(double);  // of one sample
    const double wanted = std::isfinite(seconds) ? std::ceil(std::max(seconds, 0.0) / step - 1e-3) : 0.0;
    const int most = static_cast<int>(std::min<std::size_t>(kTelemetryMaxSamples, kTelemetryMaxBytes / bytes));
    const int capacity = static_cast<int>(std::clamp(wanted, 1.0, static_cast<double>(most)));
    auto recording = std::make_shared<VehicleRecording>(std::move(wheels), capacity, step);
    if (found == rings_.end())
        rings_.emplace_back(e, recording);
    else
        found->second = recording;
    return recording;
}

void VehicleTelemetry::stop(Entity e) {
    std::erase_if(rings_, [&](const auto& r) { return r.first == e; });
}

std::shared_ptr<VehicleRecording> VehicleTelemetry::find(Entity e) const {
    for (const auto& [vehicle, recording] : rings_)
        if (vehicle == e) return recording;
    return nullptr;
}

void VehicleTelemetry::note_reset(Entity e) const {
    if (const std::shared_ptr<VehicleRecording> recording = find(e)) recording->note_reset();
}

void VehicleTelemetry::sample(const World& world, const Physics& physics, float dt) {
    if (rings_.empty()) return;
    std::erase_if(rings_, [&](const auto& r) { return !world.alive(r.first) || !world.get<Vehicle>(r.first); });
    VehicleWheelStates states;
    for (const WheelState& s : physics.wheel_states()) states.emplace(s.wheel.bits(), &s);
    for (const auto& [vehicle, recording] : rings_) recording->sample(world, states, vehicle, dt);
}

Json vehicle_telemetry_summary(const VehicleRecording& r, int first, float lapRadius) {
    first = std::clamp(first, 0, r.size());
    const int n = r.size() - first;
    Json out = Json::object({{"samples", n}});
    if (n == 0) return out;
    const auto at = [&](int i, TelemetryChannel c) { return r.value(first + i, c); };
    const auto time = [&](int i) { return r.time(first + i); };

    std::vector<double> distance(static_cast<std::size_t>(n), 0.0);
    float maxSpeed = 0.0f, maxRpm = 0.0f;
    double speedSum = 0.0, rpmSum = 0.0;
    int shifts = 0;
    for (int i = 0; i < n; ++i) {
        const float speed = std::fabs(at(i, TelemetryChannel::Speed));
        maxSpeed = std::max(maxSpeed, speed);
        speedSum += speed;
        maxRpm = std::max(maxRpm, at(i, TelemetryChannel::Rpm));
        rpmSum += at(i, TelemetryChannel::Rpm);
        if (i == 0) continue;
        if (at(i, TelemetryChannel::Gear) != at(i - 1, TelemetryChannel::Gear)) ++shifts;
        const Vec3 step{at(i, TelemetryChannel::X) - at(i - 1, TelemetryChannel::X),
                        at(i, TelemetryChannel::Y) - at(i - 1, TelemetryChannel::Y),
                        at(i, TelemetryChannel::Z) - at(i - 1, TelemetryChannel::Z)};
        const float moved = length(step);
        // A teleport (vehicle.set position, a reset) is not distance driven.
        const bool driven = !jumped(moved, speed, r.duration(first + i));
        distance[static_cast<std::size_t>(i)] = distance[static_cast<std::size_t>(i - 1)] + (driven ? moved : 0.0f);
    }
    out["seconds"] = rounded(time(n - 1) - time(0), 3);
    out["maxSpeedKmh"] = rounded(maxSpeed * 3.6, 1);
    out["meanSpeedKmh"] = rounded(speedSum / n * 3.6, 1);
    out["distance"] = rounded(distance.back(), 1);
    out["maxRpm"] = rounded(maxRpm, 0);
    out["meanRpm"] = rounded(rpmSum / n, 0);
    out["shifts"] = shifts;

    // Accelerations, as means over a quarter of a second.
    double along = 0.0, across = 0.0, covered = 0.0, gain = 0.0, loss = 0.0, side = 0.0;
    int oldest = 0;
    const auto add = [&](int i, double sign) {
        const double dt = sign * r.duration(first + i);
        along += dt * at(i, TelemetryChannel::AccelLong);
        across += dt * at(i, TelemetryChannel::AccelLat);
        covered += dt;
    };
    for (int i = 0; i < n; ++i) {
        add(i, 1.0);
        while (oldest < i && covered - r.duration(first + oldest) >= kAverageSeconds - 1e-4) add(oldest++, -1.0);
        // A window shorter than the average is one mean of all of it.
        if (covered < kAverageSeconds - 1e-4 && !(i == n - 1 && oldest == 0)) continue;
        gain = std::max(gain, along / covered);
        loss = std::max(loss, -along / covered);
        side = std::max(side, std::fabs(across / covered));
    }
    out["maxAccelG"] = rounded(gain / kVehicleGravity, 2);
    out["maxBrakeG"] = rounded(loss / kVehicleGravity, 2);
    out["maxLateralG"] = rounded(side / kVehicleGravity, 2);

    // 0 to 100 km/h: from the last sample standing to the first at 100, the best of the window.
    int still = -1;
    double best = -1.0;
    for (int i = 0; i < n; ++i) {
        const float speed = at(i, TelemetryChannel::Speed);
        if (std::fabs(speed) <= kStandingSpeed) {
            still = i;
        } else if (speed >= kHundred && still >= 0) {
            const double took = time(i) - time(still);
            if (best < 0.0 || took < best) best = took;
            still = -1;
        }
    }
    if (best >= 0.0)
        out["zeroTo100"] = Json::object({{"seconds", rounded(best, 2)}});
    else
        out["zeroTo100"] =
            Json::object({{"seconds", nullptr},
                          {"why", maxSpeed < kHundred ? "100 km/h was never reached"
                                                      : "no sample stands still before the vehicle reaches 100 km/h"}});

    // Braking: the brake held from a speed down to a stop; the one that started fastest.
    int from = -1, bestFrom = -1, bestTo = -1;
    for (int i = 0; i < n; ++i) {
        const float speed = at(i, TelemetryChannel::Speed);
        const float brake = at(i, TelemetryChannel::Brake);
        if (from < 0) {
            if (brake >= 0.5f && speed > kBrakingSpeed) from = i;
        } else if (speed <= kStandingSpeed) {
            if (bestFrom < 0 || at(from, TelemetryChannel::Speed) > at(bestFrom, TelemetryChannel::Speed)) {
                bestFrom = from;
                bestTo = i;
            }
            from = -1;
        } else if (brake < 0.1f) {
            from = -1;
        }
    }
    if (bestFrom >= 0) {
        const double speed = at(bestFrom, TelemetryChannel::Speed);
        const double took = time(bestTo) - time(bestFrom);
        out["braking"] = Json::object(
            {{"fromKmh", rounded(speed * 3.6, 1)},
             {"distance",
              rounded(distance[static_cast<std::size_t>(bestTo)] - distance[static_cast<std::size_t>(bestFrom)], 1)},
             {"seconds", rounded(took, 2)},
             {"meanG", rounded(took > 0.0 ? speed / took / kVehicleGravity : 0.0, 2)}});
    } else {
        out["braking"] =
            Json::object({{"distance", nullptr}, {"why", "the brake was never held from over 18 km/h down to a stop"}});
    }

    // Laps: each return to where the window starts, timed at the closest the vehicle comes.
    Json laps = Json::array();
    double lapStart = time(0), closestAt = 0.0, bestLap = 0.0;
    float closest = -1.0f;  // < 0: not back yet
    bool away = false;
    int count = 0;
    const auto finish = [&] {
        const double took = closestAt - lapStart;
        if (count == 0 || took < bestLap) bestLap = took;
        if (count < kMaxLapsReported) laps.push_back(rounded(took, 3));
        ++count;
        lapStart = closestAt;
        closest = -1.0f;
        away = false;
    };
    for (int i = 0; i < n; ++i) {
        const float dx = at(i, TelemetryChannel::X) - at(0, TelemetryChannel::X);
        const float dz = at(i, TelemetryChannel::Z) - at(0, TelemetryChannel::Z);
        const float gone = std::sqrt(dx * dx + dz * dz);
        if (!away) {
            away = gone > 3.0f * lapRadius;
        } else if (gone <= lapRadius) {
            if (closest < 0.0f || gone < closest) {
                closest = gone;
                closestAt = time(i);
            }
        } else if (closest >= 0.0f) {
            finish();
        }
    }
    if (closest >= 0.0f) finish();
    out["laps"] = Json::object({{"count", count}, {"seconds", std::move(laps)}});
    if (count > 0) out["laps"]["bestSeconds"] = rounded(bestLap, 3);

    Json wheels = Json::array();
    for (std::size_t w = 0; w < r.wheels().size(); ++w) {
        const VehicleWheelLayout& layout = r.wheels()[w].layout;
        const float stop = layout.bumpStop > 0.0f ? layout.travel - layout.bumpStop : layout.travel * 0.98f;
        double loadSum = 0.0, bottomed = 0.0, air = 0.0, spinning = 0.0, locked = 0.0;
        float maxLoad = 0.0f, maxCompression = 0.0f, maxAngle = 0.0f, maxRatio = 0.0f;
        for (int i = 0; i < n; ++i) {
            const auto value = [&](TelemetryWheelChannel c) {
                return r.wheel_value(first + i, static_cast<int>(w), c);
            };
            const float load = value(TelemetryWheelChannel::Load);
            const float compression = value(TelemetryWheelChannel::Compression);
            const float ratio = value(TelemetryWheelChannel::SlipRatio);
            const bool grounded = value(TelemetryWheelChannel::Grounded) > 0.5f;
            const float speed = at(i, TelemetryChannel::Speed);
            const double lasted = r.duration(first + i);
            loadSum += load;
            maxLoad = std::max(maxLoad, load);
            maxCompression = std::max(maxCompression, compression);
            if (!grounded) {
                air += lasted;
                continue;
            }
            if (layout.travel > 0.0f && compression >= stop) bottomed += lasted;
            if (std::fabs(speed) < 2.0f) continue;  // slip means little on a standing vehicle
            maxAngle = std::max(maxAngle, std::fabs(value(TelemetryWheelChannel::SlipAngle)));
            maxRatio = std::max(maxRatio, std::fabs(ratio));
            if (speed * ratio < 0.0f && std::fabs(ratio) > 0.9f)
                locked += lasted;
            else if (speed * ratio > 0.0f && std::fabs(ratio) > 0.2f)
                spinning += lasted;
        }
        wheels.push_back(Json::object({{"id", r.wheels()[w].id},
                                       {"meanLoad", rounded(loadSum / n, 0)},
                                       {"maxLoad", rounded(maxLoad, 0)},
                                       {"maxCompression", rounded(maxCompression, 3)},
                                       {"bottomedSeconds", rounded(bottomed, 2)},
                                       {"airborneSeconds", rounded(air, 2)},
                                       {"maxSlipAngle", rounded(maxAngle, 1)},
                                       {"maxSlipRatio", rounded(maxRatio, 2)},
                                       {"spinningSeconds", rounded(spinning, 2)},
                                       {"lockedSeconds", rounded(locked, 2)}}));
    }
    out["wheels"] = std::move(wheels);
    return out;
}

}  // namespace fa
