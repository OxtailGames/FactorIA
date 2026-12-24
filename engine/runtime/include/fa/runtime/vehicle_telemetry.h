// What vehicles do over time: a ring of samples per vehicle that was asked for (vehicle.telemetry, the editor's Vehicle
// panel), one per fixed step, with the summaries an AI or a person reads instead of thousands of rows. Nothing is recorded
// until a vehicle is asked for, and nothing of it decides the simulation. docs/VEHICLES.md, "Telemetry".
#pragma once

#include <cstddef>
#include <cstdint>
#include <memory>
#include <string>
#include <unordered_map>
#include <utility>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/vehicle_math.h"
#include "fa/scene/world.h"

namespace fa {

class Physics;
struct WheelState;

// What the solver did with each wheel in the last step, by Entity::bits().
using VehicleWheelStates = std::unordered_map<std::uint64_t, const WheelState*>;

// ---- where the wheels of a vehicle are, as the solver mounts them (vehicle_wheeled.cpp) ------------------------------------

struct VehicleWheelLayout {
    Entity wheel = kNullEntity;
    Vec3 centre;  // its centre with the vehicle standing still, in the chassis' axes, m (the scale applied)
    WheelSlot slot;
    float radius = 0.0f;
    float width = 0.0f;
    float travel = 0.0f;
    float bumpStop = 0.0f;
    float sag = 0.0f;         // m the spring is compressed standing still
    float cornerMass = 0.0f;  // kg it carries standing still
    float angle = 0.0f;       // Wheel.steeringAngle now, degrees
    bool active = false;
};

struct VehicleLayout {
    Vec3 origin, x, y, z;  // the chassis in the world: position and unit axes
    Vec3 com;              // centre of mass in the chassis' axes, m
    float mass = 0.0f;
    float turnZ = 0.0f;  // the line the vehicle turns about, in the chassis' axes (fa/scene/vehicle_math.h)
    float wheelbase = 0.0f;
    std::vector<VehicleWheelLayout> wheels;  // in id order

    Vec3 to_world(Vec3 p) const { return origin + x * p.x + y * p.y + z * p.z; }
};

// The layout of the vehicle on `chassis`; false without a Vehicle or without wheels. `dt` is the fixed step (it limits how
// stiff a spring can be).
bool wheeled_vehicle_layout(const World& world, Entity chassis, float dt, VehicleLayout& out);

// ---- the recorder ----------------------------------------------------------------------------------------------------------

// The values of a sample. kTelemetryChannels and kTelemetryWheelChannels name them.
enum class TelemetryChannel : std::uint8_t {
    Speed,
    Rpm,
    Gear,
    Throttle,
    Brake,
    Handbrake,
    Clutch,
    Steer,
    SteeringAngle,
    AccelLong,
    AccelLat,
    X,
    Y,
    Z,
    Count
};
enum class TelemetryWheelChannel : std::uint8_t {
    Load,
    SlipRatio,
    SlipAngle,
    Compression,
    Grounded,
    Surface,  // an index into VehicleRecording::surface_name, -1 in the air
    AngularSpeed,
    WheelAngle,
    Longitudinal,  // N the tyre pushes along the wheel
    Lateral,       // N along the wheel's right
    Count
};

struct TelemetryChannelInfo {
    const char* name;
    int decimals;  // what a reported value is rounded to
};
extern const TelemetryChannelInfo kTelemetryChannels[static_cast<int>(TelemetryChannel::Count)];
extern const TelemetryChannelInfo kTelemetryWheelChannels[static_cast<int>(TelemetryWheelChannel::Count)];

inline constexpr int kTelemetryMaxRecordings = 8;
inline constexpr int kTelemetryMaxSamples = 36000;                   // ten minutes at 60 steps a second
inline constexpr std::size_t kTelemetryMaxBytes = 8u * 1024 * 1024;  // of one ring: many wheels, fewer samples

class VehicleRecording {
public:
    struct WheelInfo {
        Entity wheel = kNullEntity;
        std::string id;
        VehicleWheelLayout layout;
        std::string name;  // the entity's, "" without one
    };

    // `capacity` samples at most (at least 1); `step` is the fixed step it is recorded at.
    VehicleRecording(std::vector<WheelInfo> wheels, int capacity, float step);

    const std::vector<WheelInfo>& wheels() const { return wheels_; }
    float step() const { return step_; }  // the fixed step at time.scale 1; duration() is what each sample lasted
    int capacity() const { return capacity_; }
    int size() const { return size_; }
    std::uint64_t total() const { return total_; }  // samples taken, those the ring dropped included

    // Sample `i`, 0 the oldest kept.
    double time(int i) const { return times_[slot(i)]; }         // s since the recording started
    float duration(int i) const { return durations_[slot(i)]; }  // s of game time since the sample before
    float value(int i, TelemetryChannel c) const { return data_[slot(i) * stride_ + static_cast<std::size_t>(c)]; }
    float wheel_value(int i, int wheel, TelemetryWheelChannel c) const;
    // The surface a value of TelemetryWheelChannel::Surface stands for ("" in the air).
    const std::string& surface_name(float index) const;

    // One sample more, taken `dt` seconds after the one before.
    void sample(const World& world, const VehicleWheelStates& states, Entity vehicle, float dt);
    // The vehicle was put somewhere else or stopped by hand (vehicle.set): the next sample has no acceleration.
    void note_reset() { reset_ = true; }

    // vehicle.telemetry was asked for it. The editor's panel records on its own too, and what the command started is
    // never replaced nor stopped by the panel, nor the other way round.
    bool requested = false;

private:
    std::size_t slot(int i) const { return static_cast<std::size_t>((first_ + i) % capacity_); }
    float surface_index(const std::string& name);

    std::vector<WheelInfo> wheels_;
    std::vector<float> data_;       // capacity_ * stride_
    std::vector<double> times_;     // capacity_
    std::vector<float> durations_;  // capacity_
    std::vector<std::string> surfaces_;
    std::size_t stride_ = 0;
    int capacity_ = 1;
    int first_ = 0;
    int size_ = 0;
    std::uint64_t total_ = 0;
    float step_ = 0.0f;
    double clock_ = 0.0;
    Vec3 velocity_, position_;  // of the sample before, for the accelerations
    bool reset_ = true;
};

class VehicleTelemetry {
public:
    bool empty() const { return rings_.empty(); }
    int count() const { return static_cast<int>(rings_.size()); }

    // Records the vehicle on `e` from the next step, keeping `seconds` of it (within kTelemetryMaxSamples and
    // kTelemetryMaxBytes). A recording of it already there is replaced. Null without wheels, or when
    // kTelemetryMaxRecordings other vehicles are recorded.
    std::shared_ptr<VehicleRecording> start(const World& world, Entity e, double seconds, float step);
    void stop(Entity e);
    std::shared_ptr<VehicleRecording> find(Entity e) const;
    void note_reset(Entity e) const;  // VehicleRecording::note_reset of the one of `e`, if it is recorded

    // Called after each fixed step. A recording whose vehicle is gone is dropped.
    void sample(const World& world, const Physics& physics, float dt);
    // A scene load: every recording is dropped (whoever holds one keeps reading it).
    void clear() { rings_.clear(); }

private:
    std::vector<std::pair<Entity, std::shared_ptr<VehicleRecording>>> rings_;
};

// ---- the summaries ---------------------------------------------------------------------------------------------------------

// What happened from sample `first` on: speeds, distance, rpm, gear changes, accelerations in g, the best 0 to 100 km/h,
// the braking with the highest entry speed, laps (returns within `lapRadius` m of where the window starts) and, per wheel,
// load, travel, time in the bump stop or in the air and slip.
Json vehicle_telemetry_summary(const VehicleRecording& recording, int first, float lapRadius);

}  // namespace fa
