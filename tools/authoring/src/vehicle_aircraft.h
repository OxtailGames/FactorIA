// The flying presets of vehicle.create and where their parts go: from the box of a model (or of the preset) and the
// names of its parts to the wings, rotors, wheels, mass and settings of an aircraft. Pure: nothing here reads the world.
// Metres in the entity's frame, forward -Z, +X right, +Y up. docs/VEHICLES.md, "Aircraft".
#pragma once

#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"

namespace fa::vehicle_aircraft {

enum class Shape { Plane, Helicopter, Drone };

struct Preset {
    const char* name;
    Shape shape;
    Vec3 size;  // span or width, height, length
    float mass;
    // Plane: wing area m2, span^2 / area, stall angle, cruise m/s, engine N (0 = none) and the speed it stops pushing at.
    float wingArea, aspect, stall, cruise, thrust, zeroThrust;
    float wingHeight;  // share of the height
    float dragArea;
};

const std::vector<Preset>& presets();
const Preset* find(std::string_view name);
std::vector<std::string> names();

// What a part of a model is, by its name or the name of a part it hangs from.
enum class Kind { Body, Wing, Tailplane, Fin, Rotor, TailRotor, Propeller, Wheel, Gear };
Kind classify(const std::string& name);

struct Part {
    std::string name;
    Kind kind = Kind::Body;
    Vec3 lo{}, hi{};
    std::string entity;  // its id, when it is an entity of its own that may turn
};

// A child entity with one component.
struct Unit {
    std::string name, component;
    Vec3 position{}, rotation{};
    Json fields = Json::object();
    float blades = 0.0f;  // metres across of the stand-in blades it turns (shapes mode), 0 = none
};

// A box of the stand-in drawn when there is no model.
struct Stand {
    std::string name;
    Vec3 centre{}, size{}, color{};
    const char* mesh = "cube";
    Vec3 rotation{};  // degrees
};

struct Plan {
    double mass = 1.0;
    Vec3 colliderCentre{}, colliderSize{}, centerOfMass{}, inertiaScale{1, 1, 1};
    Json vehicle = Json::object(), aircraft = Json::object();
    std::vector<Unit> units;
    std::vector<Stand> stands;
    std::optional<Vec3> centerOfLift;  // planes: the neutral point of the level surfaces
    float staticMargin = 0.0f;         // metres it is behind the centre of mass
    std::vector<std::string> warnings;
};

// `lo`..`hi` is the box of the whole craft; `parts` the named ones of its model (none for a stand-in). `feel` is
// "arcade", "balanced" or "simulation".
Plan plan(const Preset& preset, std::string_view feel, Vec3 lo, Vec3 hi, const std::vector<Part>& parts,
          std::optional<double> mass);

}  // namespace fa::vehicle_aircraft
