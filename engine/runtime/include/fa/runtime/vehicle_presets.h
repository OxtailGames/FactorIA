// Vehicle presets: the numbers of a kind of vehicle (engine, gearbox, suspension, brakes, tyres, and the size of a
// plain stand-in) and three feels that retune any of them. They are data (engine/runtime/data/vehicle_presets.json),
// embedded in the binary; vehicle.create and vehicle.apply_preset (tools/authoring) write them into the Vehicle and
// Wheel components. docs/VEHICLES.md.
#pragma once

#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"

namespace fa {

// One box of the stand-in vehicle.create builds when there is no model.
struct VehicleBox {
    std::string name;
    Vec3 size{};
    Vec3 centre{};  // from the middle of the vehicle on the ground
};

struct VehiclePreset {
    std::string name, doc;
    Vec3 size{};  // width, height from the ground, length of the vehicle the numbers were written for
    float clearance = 0, wheelRadius = 0, wheelWidth = 0, rearWheelWidth = 0;
    float track = 0;           // between the wheel centres of an axle; 0 = one wheel on the centre line
    std::vector<float> axles;  // position of each axle along the vehicle, front (negative) first
    float mass = 0, comHeight = 0, frontWeight = 0.5f;
    float hitchHeight = 0;  // height of the `hitch` entity at the back; 0 = none
    std::vector<VehicleBox> boxes;
    Json fields;  // {"Vehicle": {...}, "Wheel": {...}, "frontWheel": {...}, "rearWheel": {...}}
    Json tracks;  // the Tracks fields of a tracked one; null for a wheeled one
};

struct VehicleFeel {
    std::string name, doc;
    Json scale;  // {"Vehicle": {field: factor}, "Wheel": {field: factor}}
    Json set;    // {"Vehicle": {field: value}}: the driving aids, written as they are
};

// One Propeller or Sail of a boat preset: where it goes, as shares of the hull's box (x of its width about the middle,
// y of its height from the bottom, z of its length about the middle), and the fields of the component.
struct BoatUnit {
    std::string name;
    Vec3 at{};
    Json fields;
};

// A hull (the "boats" of vehicle_presets.json). The numbers are for a hull of `size` and `mass`; vehicle.create scales
// them to another one.
struct BoatPreset {
    std::string name, doc;
    Vec3 size{};  // width, height, length
    float mass = 0;
    float draft = 0.3f;        // the share of the height under water at rest
    float comHeight = 0;       // of the centre of mass above the bottom, as a share of the height (below it: a keel)
    std::vector<Vec3> points;  // Buoyancy.points, as shares like BoatUnit::at
    Json buoyancy;             // Buoyancy fields
    std::vector<BoatUnit> propellers;
    std::vector<BoatUnit> sails;
    std::vector<VehicleBox> parts;  // the stand-in, sizes and centres as shares
    Json cushion;                   // the HoverCushion fields of a hovercraft; null for a boat
};

const std::vector<BoatPreset>& boat_presets();  // the boats that float
const std::vector<BoatPreset>& hover_presets();
const BoatPreset* find_boat_preset(std::string_view name);  // a boat or a hovercraft
std::vector<std::string> boat_preset_names();               // boats, then hovercraft

const std::vector<VehiclePreset>& vehicle_presets();  // the wheeled ones
const std::vector<VehiclePreset>& tracked_presets();
const std::vector<VehicleFeel>& vehicle_feels();
const VehiclePreset* find_vehicle_preset(std::string_view name);  // wheeled or tracked
const VehicleFeel* find_vehicle_feel(std::string_view name);
std::vector<std::string> vehicle_preset_names();  // wheeled, then tracked
std::vector<std::string> vehicle_feel_names();

// The values a preset and a feel give a vehicle whose body weighs `massRatio` times the preset's and whose wheels are
// `radiusRatio` times as big: every Vehicle field and every Wheel field that some preset or feel sets (a preset that
// does not name one gives the component's default), so applying one preset after another leaves nothing behind.
// Torques follow mass x radius, stiffness of the anti-roll bar follows mass, travel follows the radius (but never
// less than the spring sags). Values are clamped to each field's range and rounded to five digits.
struct VehicleTuning {
    Json vehicle;  // Vehicle fields
    Json front;    // Wheel fields of the front axle
    Json rear;     // Wheel fields of every other axle
};
VehicleTuning vehicle_tuning(const VehiclePreset& preset, const VehicleFeel& feel, double massRatio,
                             double radiusRatio);

// `v` to five significant digits, the same on every CPU: what a mass, a torque or a length of a vehicle is worth.
double vehicle_tidy(double v);

}  // namespace fa
