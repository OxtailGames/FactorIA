// What vehicle.create reads from a model before it writes anything: which parts are wheels (by name and by shape),
// their size, and which way the vehicle faces. Pure geometry on named parts, so the nodes of a glTF file and the
// child entities of a scene are read by the same rules. Y is up; everything else is in the model's own units.
#pragma once

#include <string>
#include <string_view>
#include <vector>

#include "fa/core/math.h"

namespace fa::vehicle_fit {

struct Part {
    std::string name;
    int parent = -1;           // index in the list, -1 = none
    std::vector<Vec3> points;  // the positions of its own triangles
};

struct Box {
    Vec3 lo{}, hi{};
    bool empty = true;
    void add(Vec3 p);
    void add(const Box& b);
    Vec3 size() const { return empty ? Vec3{0, 0, 0} : hi - lo; }
    Vec3 centre() const { return empty ? Vec3{0, 0, 0} : (lo + hi) * 0.5f; }
};

struct Wheel {
    std::vector<int> parts;  // every part that turns with it (brake calipers are left to the body)
    std::vector<int> tops;   // of those, the ones whose parent is not one of them
    Vec3 centre{};
    float radius = 0, width = 0;
    bool byName = false;
};

struct Ignored {
    std::string name, reason;
};

struct Detection {
    std::vector<Wheel> wheels;  // empty when fewer than two were found
    int axleAxis = 0;           // 0: the axles run along x, 2: along z
    std::vector<Ignored> ignored;
};

// Wheels by name and shape: round in the plane of length and height, narrower than they are tall, near the bottom, and
// in pairs across the middle (or on the centre line).
Detection detect_wheels(const std::vector<Part>& parts);
// The same numbers for wheels the caller names: each index with everything below it is one wheel (parts that share a
// hub are one).
Detection chosen_wheels(const std::vector<Part>& parts, const std::vector<int>& chosen);

struct Facing {
    Vec3 forward{0, 0, -1};  // the model's front, a unit vector along x or z
    std::string reason;      // how it was told
    bool guessed = false;    // nothing in the model says: `fallback` was taken
};
Facing facing(const std::vector<Part>& parts, const Detection& found, Vec3 fallback);

// Words of a part's name, in several languages: a wheel or tyre; something round that is never a road wheel (a
// steering wheel, a spare, a wheel arch, a flywheel); a brake caliper, which stays with the body.
bool says_wheel(std::string_view name);
bool says_not_a_wheel(std::string_view name);
bool says_caliper(std::string_view name);
int says_front_or_rear(std::string_view name);  // 1 front, -1 rear, 0 neither or both

}  // namespace fa::vehicle_fit
