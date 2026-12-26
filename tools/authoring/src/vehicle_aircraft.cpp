#include "vehicle_aircraft.h"

#include <algorithm>
#include <cmath>
#include <initializer_list>

#include "fa/scene/aircraft.h"
#include "fa/scene/thrust.h"

namespace fa::vehicle_aircraft {

namespace {

constexpr float kGravity = 9.81f;
constexpr float kTailEffect =
    0.65f;  // the share of its lift a tailplane in the wash of the wing adds, as aircraft_balance

float round3(float x) { return std::round(x * 1000.0f) / 1000.0f; }

// The box of the parts of one kind, or nothing.
struct Found {
    Vec3 lo{}, hi{};
    bool any = false;
    Vec3 centre() const { return (lo + hi) * 0.5f; }
    Vec3 size() const { return hi - lo; }
    // A quarter of the chord behind the leading edge.
    float lift_at() const { return lo.z + 0.25f * (hi.z - lo.z); }
    void add(Vec3 a, Vec3 b) {
        lo = any ? Vec3{std::min(lo.x, a.x), std::min(lo.y, a.y), std::min(lo.z, a.z)} : a;
        hi = any ? Vec3{std::max(hi.x, b.x), std::max(hi.y, b.y), std::max(hi.z, b.z)} : b;
        any = true;
    }
};

Found found(const std::vector<Part>& parts, std::initializer_list<Kind> kinds) {
    Found out;
    for (const Part& p : parts)
        if (std::find(kinds.begin(), kinds.end(), p.kind) != kinds.end()) out.add(p.lo, p.hi);
    return out;
}

// The parts of one kind, those that share a place (side and end, about `centre`) as one.
std::vector<Found> places(const std::vector<Part>& parts, Kind kind, Vec3 centre, float near_) {
    std::vector<Found> out;
    for (const Part& p : parts) {
        if (p.kind != kind) continue;
        const Vec3 at = (p.lo + p.hi) * 0.5f;
        auto same = std::find_if(out.begin(), out.end(), [&](const Found& f) {
            const Vec3 c = f.centre();
            return std::fabs(c.x - at.x) <= near_ && std::fabs(c.z - at.z) <= near_;
        });
        if (same == out.end()) same = out.insert(out.end(), Found{});
        same->add(p.lo, p.hi);
    }
    // Front to back, then left to right: the order of the names they get.
    std::stable_sort(out.begin(), out.end(), [&](const Found& a, const Found& b) {
        const Vec3 x = a.centre() - centre, y = b.centre() - centre;
        if (std::fabs(x.z - y.z) > near_) return x.z < y.z;
        return x.x < y.x;
    });
    return out;
}

Json wheel_fields(float radius, float mass) {
    const float torque = round3(mass * 0.5f * radius / 0.3f);
    // A spring sags g / (2 pi f)^2 standing still: small wheels, with little travel, need a quicker one,
    // short of the 6.75 Hz that is too stiff for a 60 Hz physics step.
    const float frequency = clamp(std::sqrt(kGravity / (0.22f * std::max(radius, 1e-3f))) / (2.0f * kPi), 2.0f, 6.5f);
    return Json{{"radius", round3(radius)},
                {"width", round3(radius * 0.6f)},
                {"inertia", round3(std::max(0.02f, mass * 0.0008f))},
                {"suspensionFrequency", round3(frequency)},
                {"suspensionTravel", round3(radius * 0.6f)},
                {"bumpStop", round3(radius * 0.12f)},
                {"antiRoll", 0},
                {"brakeTorque", torque},
                {"handbrakeTorque", round3(torque * 2.0f)}};
}

// inertiaScale that gives a box of `size` the radii of gyration `radius` (about right, up and forward).
Vec3 scale_for(Vec3 size, Vec3 radius) {
    const auto one = [](float r, float a, float b) {
        return round3(clamp(12.0f * r * r / std::max(a * a + b * b, 1e-6f), 0.05f, 100.0f));
    };
    return {one(radius.x, size.y, size.z), one(radius.y, size.x, size.z), one(radius.z, size.x, size.y)};
}

void plane(Plan& out, const Preset& preset, Vec3 lo, Vec3 hi, const std::vector<Part>& parts,
           std::optional<double> mass) {
    const Vec3 dims = hi - lo, middle = (lo + hi) * 0.5f;
    const Found wing = found(parts, {Kind::Wing}), tail = found(parts, {Kind::Tailplane}),
                fin = found(parts, {Kind::Fin});
    const float span = wing.any && wing.size().x > 0.3f * dims.x ? wing.size().x : dims.x;
    const float k = span / preset.size.x;
    const float m = static_cast<float>(mass ? *mass : std::clamp(preset.mass * double(k) * k * k, 0.05, 1e6));
    out.mass = round3(m);
    const float area = preset.wingArea * k * k, chord = area / span;
    const float cruise = preset.cruise * clamp(std::sqrt(m / preset.mass) / k, 0.3f, 3.0f);
    const float zWing = wing.any ? wing.lift_at() : middle.z - 0.05f * dims.z;
    const float zCom = zWing - 0.1f * chord;
    const Vec3 com{middle.x, lo.y + 0.45f * dims.y, zCom};
    out.centerOfMass = com;

    // The tailplane and the fin.
    const float tailArea = tail.any ? std::max(0.05f * area, 0.8f * tail.size().x * tail.size().z) : 0.19f * area;
    const float zTail = tail.any ? tail.lift_at() : middle.z + 0.42f * dims.z;
    const float arm = std::max(zTail - zCom, 0.5f * chord);
    const float finArea = 0.11f * area;

    // Incidences: the wing carries the weight at cruise with the body a degree nose up, the tail then trims it.
    const float q = 0.5f * kAirDensity * cruise * cruise;
    const float wingSlope = surface_lift_slope(preset.aspect), tailSlope = surface_lift_slope(4.0f);
    const float angle = m * kGravity / (q * area) / wingSlope * kRadToDeg;
    const float wingIncidence = clamp(angle - 1.0f, 0.0f, 6.0f);
    const float tailPush = m * kGravity * (zWing - zCom) / arm;
    const float tailAngle = -tailPush / (q * tailArea) / tailSlope * kRadToDeg;
    const float tailIncidence = clamp(tailAngle - (angle - wingIncidence), -6.0f, 4.0f);

    const auto surface = [&](float a, float c, float aspect, const char* control, float effect, float deflection,
                             float stall) {
        return Json{{"area", round3(a)},          {"chord", round3(c)}, {"aspectRatio", round3(aspect)},
                    {"control", control},         {"effect", effect},   {"deflection", deflection},
                    {"stallAngle", round3(stall)}};
    };
    const float wingY = wing.any ? wing.centre().y : lo.y + preset.wingHeight * dims.y;
    const float wingZ = zWing;
    for (const int side : {1, -1}) {
        const float x = static_cast<float>(side);
        const char* end = side > 0 ? "R" : "L";
        out.units.push_back({std::string("flap") + end,
                             "AeroSurface",
                             {middle.x + x * 0.18f * span, wingY, wingZ},
                             {round3(wingIncidence), 0, 3.0f * x},
                             surface(area / 4, chord, preset.aspect, "flaps", 0.3f, 30, preset.stall)});
        out.units.push_back({std::string("aileron") + end,
                             "AeroSurface",
                             {middle.x + x * 0.36f * span, wingY, wingZ},
                             {round3(wingIncidence), 0, 3.0f * x},
                             surface(area / 4, chord, preset.aspect, "roll", 0.25f, 20, preset.stall)});
    }
    const float tailY = tail.any ? tail.centre().y : lo.y + 0.55f * dims.y;
    out.units.push_back({"tail",
                         "AeroSurface",
                         {middle.x, tailY, zTail},
                         {round3(tailIncidence), 0, 0},
                         surface(tailArea, 0.65f * chord, 4, "pitch", 0.5f, 25, preset.stall + 3)});
    const Vec3 finAt =
        fin.any ? Vec3{middle.x, fin.centre().y, fin.lift_at()} : Vec3{middle.x, lo.y + 0.75f * dims.y, zTail};
    out.units.push_back({"fin",
                         "AeroSurface",
                         finAt,
                         {0, 0, 90},
                         surface(finArea, 0.7f * chord, 1.8f, "yaw", 0.35f, 25, preset.stall + 5)});

    // Where the lift acts, as aircraft_balance counts it.
    const float wings = wingSlope * area, tails = kTailEffect * tailSlope * tailArea;
    const float neutral = (wings * wingZ + tails * zTail) / (wings + tails);
    out.centerOfLift = Vec3{middle.x, (wings * wingY + tails * tailY) / (wings + tails), neutral};
    out.staticMargin = neutral - zCom;
    if (out.staticMargin <= 0.0f)
        out.warnings.push_back("the centre of lift is ahead of the centre of mass, so it pitches up and flips: move "
                               "RigidBody3D.centerOfMass forward or the tail back");

    // Gear: a nose wheel and two main wheels behind the centre of mass.
    std::vector<Found> gear = places(parts, Kind::Wheel, middle, 0.08f * dims.z);
    float radius = 0.04f * dims.z;
    if (gear.size() >= 3) {
        int i = 0;
        for (const Found& w : gear) {
            const float r = std::max(0.02f, 0.5f * w.size().y);
            out.units.push_back({"wheel" + std::to_string(++i), "Wheel", w.centre(), {}, wheel_fields(r, m)});
        }
        radius = std::max(0.02f, 0.5f * gear.front().size().y);
    } else {
        const float track = 0.22f * span, y = lo.y + radius;
        const float zMain = zCom + 0.05f * dims.z, zNose = std::max(zCom - 0.24f * dims.z, lo.z + radius);
        out.units.push_back({"noseWheel", "Wheel", {middle.x, y, zNose}, {}, wheel_fields(radius, m)});
        out.units.push_back({"mainWheelR", "Wheel", {middle.x + 0.5f * track, y, zMain}, {}, wheel_fields(radius, m)});
        out.units.push_back({"mainWheelL", "Wheel", {middle.x - 0.5f * track, y, zMain}, {}, wheel_fields(radius, m)});
    }

    // Engines.
    if (preset.thrust > 0.0f) {
        std::vector<Found> engines = places(parts, Kind::Propeller, middle, 0.1f * span);
        std::vector<Vec3> at;
        for (const Found& e : engines) at.push_back(e.centre());
        if (at.empty()) at.push_back({middle.x, com.y, preset.cruise > 100.0f ? hi.z : lo.z + 0.02f * dims.z});
        const float all = preset.thrust * m / preset.mass;
        int i = 0;
        for (const Vec3 p : at)
            out.units.push_back({at.size() == 1 ? "engine" : "engine" + std::to_string(++i),
                                 "Propeller",
                                 {p.x, p.y, p.z},
                                 {},
                                 Json{{"medium", "air"},
                                      {"control", "throttle"},
                                      {"maxThrust", round3(all / static_cast<float>(at.size()))},
                                      {"zeroThrustSpeed", round3(preset.zeroThrust * cruise / preset.cruise)},
                                      {"reverse", 0},
                                      {"radius", round3(0.08f * dims.y)},
                                      {"spoolTime", preset.cruise > 100.0f ? 3.0 : 1.0}}});
    }

    // The fuselage is what collides: the parts that are not wings, tail or gear, or a share of the box.
    const Found body = found(parts, {Kind::Body});
    Vec3 cLo{middle.x - 0.07f * dims.z, lo.y + 0.25f * dims.y, middle.z - 0.45f * dims.z};
    Vec3 cHi{middle.x + 0.07f * dims.z, lo.y + 0.65f * dims.y, middle.z + 0.45f * dims.z};
    if (body.any && body.size().z > 0.4f * dims.z && body.size().x < 0.6f * dims.x) cLo = body.lo, cHi = body.hi;
    cLo.y = std::max(cLo.y, lo.y + 1.2f * radius);  // the wheels reach under it
    cHi.y = std::max(cHi.y, cLo.y + 0.1f * dims.y);
    out.colliderCentre = (cLo + cHi) * 0.5f;
    out.colliderSize = cHi - cLo;
    out.inertiaScale = scale_for(out.colliderSize, {0.22f * dims.z, 0.24f * dims.z, 0.11f * span});

    out.vehicle = Json{{"maxSteerAngle", 35}, {"highSpeedSteerAngle", 4}, {"steerFadeSpeed", 20}};
    out.aircraft = Json{{"cruiseSpeed", round3(cruise)}, {"dragArea", round3(preset.dragArea * k * k)}};

    if (parts.empty()) {
        const Vec3 paint{0.82f, 0.84f, 0.87f}, trim{0.75f, 0.16f, 0.12f};
        out.stands = {
            {"fuselage", out.colliderCentre, out.colliderSize, paint},
            {"wing", {middle.x, wingY, zWing + 0.25f * chord}, {span, 0.08f * chord, chord}, paint},
            {"tailplane", {middle.x, tailY, zTail}, {std::sqrt(4 * tailArea), 0.05f * chord, 0.6f * chord}, paint},
            {"fin", finAt, {0.05f * chord, std::sqrt(1.8f * finArea), 0.7f * chord}, trim}};
        for (const Unit& u : out.units) {
            if (u.component != "Wheel") continue;
            const float r = u.fields.value("radius", radius);
            out.stands.push_back(
                {u.name + "Tyre", u.position, {2 * r, 0.6f * r, 2 * r}, {0.08f, 0.08f, 0.09f}, "cylinder", {0, 0, 90}});
            // A leg from the hub to the underside of the fuselage, so that the wheel does not float under it.
            const float dx = clamp(u.position.x, cLo.x, cHi.x) - u.position.x, dy = cLo.y - u.position.y;
            if (dy <= 0.0f) continue;
            const Vec3 leg{u.position.x + 0.5f * dx, u.position.y + 0.5f * dy, u.position.z};
            out.stands.push_back({u.name + "Leg",
                                  leg,
                                  {0.25f * r, std::sqrt(dx * dx + dy * dy), 0.25f * r},
                                  trim,
                                  "cube",
                                  {0, 0, round3(std::atan2(-dx, dy) * kRadToDeg)}});
        }
    }
}

Json rotor_fields(float radius, float thrust, const char* spin, float torqueRatio, float spool, float inflow) {
    return Json{{"radius", round3(radius)},           {"maxThrust", round3(thrust)}, {"spin", spin},
                {"torqueRatio", round3(torqueRatio)}, {"spoolTime", round3(spool)},  {"inflowSpeed", round3(inflow)}};
}

void helicopter(Plan& out, const Preset& preset, Vec3 lo, Vec3 hi, const std::vector<Part>& parts,
                std::optional<double> mass) {
    const Vec3 dims = hi - lo, middle = (lo + hi) * 0.5f;
    const float k = dims.z / preset.size.z;
    const float m = static_cast<float>(mass ? *mass : std::clamp(preset.mass * double(k) * k * k, 0.05, 1e6));
    out.mass = round3(m);
    const float heavy = m / preset.mass;
    const Found main = found(parts, {Kind::Rotor}), tail = found(parts, {Kind::TailRotor}),
                body = found(parts, {Kind::Body});

    Vec3 cLo{middle.x - 0.09f * dims.z, lo.y, middle.z - 0.35f * dims.z};
    Vec3 cHi{middle.x + 0.09f * dims.z, lo.y + 0.6f * dims.y, middle.z + 0.15f * dims.z};
    if (body.any && body.size().z > 0.3f * dims.z) {
        cLo = body.lo, cHi = body.hi;
        cLo.y = std::min(cLo.y, lo.y);  // the skids stand on the ground
    }
    out.colliderCentre = (cLo + cHi) * 0.5f;
    out.colliderSize = cHi - cLo;

    const float radius = main.any ? 0.5f * std::max(main.size().x, main.size().z) : 0.45f * dims.z;
    const float zCom = main.any ? main.centre().z : out.colliderCentre.z;
    const Vec3 com{middle.x, lo.y + 0.35f * dims.y, zCom};
    out.centerOfMass = com;
    const Vec3 hub{middle.x, main.any ? main.centre().y : lo.y + 0.95f * dims.y, zCom};
    const Vec3 rear =
        tail.any ? tail.centre() : Vec3{middle.x + 0.03f * dims.z, lo.y + 0.55f * dims.y, hi.z - 0.04f * dims.z};
    const float arm = std::max(rear.z - zCom, 0.3f * radius);
    Json lifting = rotor_fields(radius, 1.6f * m * kGravity, "ccw", 0.08f * k, 3, 40);
    lifting["hubMoment"] = round3(5000.0f * heavy * k);
    lifting["damping"] = round3(2500.0f * heavy * k * k);
    out.units.push_back({"rotor", "Rotor", hub, {}, lifting, 2 * radius});
    Json small = rotor_fields(0.2f * radius, 2500.0f * heavy * k * 5.0f / arm, "ccw", 0, 3, 40);
    small["role"] = "tail";
    out.units.push_back({"tailRotor", "Rotor", rear, {0, 0, -90}, small, 0.4f * radius});
    out.inertiaScale = scale_for(out.colliderSize, {0.17f * dims.z, 0.17f * dims.z, 0.1f * dims.z});
    out.aircraft = Json{{"dragArea", round3(preset.dragArea * k * k)}};

    if (parts.empty()) {
        const Vec3 paint{0.93f, 0.62f, 0.08f}, dark{0.12f, 0.13f, 0.15f};
        const float boom = rear.z - cHi.z;
        out.stands = {{"cabin",
                       {middle.x, lo.y + 0.38f * dims.y, out.colliderCentre.z},
                       {out.colliderSize.x, 0.44f * dims.y, out.colliderSize.z},
                       paint},
                      {"tailBoom", {middle.x, rear.y, cHi.z + 0.5f * boom}, {0.12f * k, 0.18f * k, boom}, paint},
                      {"mast", {hub.x, 0.5f * (hub.y + cHi.y), hub.z}, {0.12f * k, hub.y - cHi.y, 0.12f * k}, dark}};
        for (const int side : {1, -1})
            out.stands.push_back({side > 0 ? "skidR" : "skidL",
                                  {middle.x + 0.5f * static_cast<float>(side) * out.colliderSize.x, lo.y + 0.04f * k,
                                   out.colliderCentre.z},
                                  {0.08f * k, 0.08f * k, out.colliderSize.z},
                                  dark});
    }
}

void drone(Plan& out, const Preset& preset, Vec3 lo, Vec3 hi, const std::vector<Part>& parts,
           std::optional<double> mass) {
    const Vec3 dims = hi - lo, middle = (lo + hi) * 0.5f;
    const float k = dims.x / preset.size.x;
    const float m = static_cast<float>(mass ? *mass : std::clamp(preset.mass * double(k) * k * k, 0.05, 1e6));
    out.mass = round3(m);
    out.colliderCentre = middle;
    out.colliderSize = dims;
    out.centerOfMass = middle;
    std::vector<Found> rotors = places(parts, Kind::Rotor, middle, 0.12f * dims.x);
    // Many drone models call them propellers.
    if (rotors.size() < 3) rotors = places(parts, Kind::Propeller, middle, 0.12f * dims.x);
    std::vector<Vec3> at;
    std::vector<float> radius;
    for (const Found& r : rotors) {
        at.push_back(r.centre());
        radius.push_back(0.5f * std::max(r.size().x, r.size().z));
    }
    if (at.size() < 3) {
        at.clear(), radius.clear();
        for (const float z : {-0.4f, 0.4f})
            for (const float x : {-0.4f, 0.4f}) {
                at.push_back({middle.x + x * dims.x, lo.y + 0.8f * dims.y, middle.z + z * dims.z});
                radius.push_back(0.27f * dims.x);
            }
    }
    const float each = 2.2f * m * kGravity / static_cast<float>(at.size());
    // Four in a "+" have one on each axis: the pairs across turn alike, so that pitch and roll leave the yaw alone.
    const float onAxis = 0.12f * dims.x;
    const bool plus = at.size() == 4 && std::all_of(at.begin(), at.end(), [&](Vec3 p) {
                          return std::fabs(p.x - middle.x) <= onAxis || std::fabs(p.z - middle.z) <= onAxis;
                      });
    for (std::size_t i = 0; i < at.size(); ++i) {
        const bool right = at[i].x > middle.x, back = at[i].z > middle.z;
        const bool lengthwise = std::fabs(at[i].x - middle.x) <= onAxis;
        const std::string name = plus ? std::string("rotor") + (lengthwise ? (back ? "B" : "F") : (right ? "R" : "L"))
                                      : std::string("rotor") + (back ? "B" : "F") + (right ? "R" : "L");
        const bool clockwise = plus ? lengthwise : right == back;
        out.units.push_back({at.size() == 4 ? name : "rotor" + std::to_string(i + 1),
                             "Rotor",
                             at[i],
                             {},
                             rotor_fields(radius[i], each, clockwise ? "cw" : "ccw", 0.02f * k, 0.1f, 25),
                             2 * radius[i]});
    }
    out.inertiaScale = {2, 2, 2};
    out.aircraft =
        Json{{"dragArea", round3(preset.dragArea * k * k)}, {"climbRate", 3}, {"yawRate", 120}, {"maxTilt", 25}};
    if (parts.empty()) {
        const Vec3 dark{0.14f, 0.15f, 0.17f}, lamp{0.85f, 0.2f, 0.15f};
        out.stands = {{"frame", middle, {0.45f * dims.x, 0.6f * dims.y, 0.45f * dims.z}, dark}};
        for (std::size_t i = 0; i < at.size(); ++i)
            out.stands.push_back({"motor" + std::to_string(i + 1),
                                  {at[i].x, at[i].y - 0.2f * dims.y, at[i].z},
                                  {0.08f * dims.x, 0.4f * dims.y, 0.08f * dims.z},
                                  at[i].z < middle.z ? lamp : dark});
    }
}

}  // namespace

const std::vector<Preset>& presets() {
    static const std::vector<Preset> table = {
        // name, shape, size, mass, wing area, aspect, stall, cruise, thrust, zero thrust at, wing height, drag area
        {"lightPlane", Shape::Plane, {11, 2.7f, 8}, 1100, 16, 7.5f, 15, 50, 3500, 120, 0.65f, 0.5f},
        {"jet", Shape::Plane, {10, 4.2f, 14}, 9000, 28, 3.5f, 22, 150, 60000, 0, 0.45f, 1.2f},
        {"glider", Shape::Plane, {15, 1.6f, 7}, 350, 11, 20, 14, 28, 0, 0, 0.6f, 0.08f},
        {"helicopter", Shape::Helicopter, {2, 3, 10}, 1200, 0, 0, 0, 0, 0, 0, 0, 1.2f},
        {"drone", Shape::Drone, {0.45f, 0.14f, 0.45f}, 1.5f, 0, 0, 0, 0, 0, 0, 0, 0.03f},
    };
    return table;
}

const Preset* find(std::string_view name) {
    for (const Preset& p : presets())
        if (name == p.name) return &p;
    return nullptr;
}

std::vector<std::string> names() {
    std::vector<std::string> out;
    for (const Preset& p : presets()) out.emplace_back(p.name);
    return out;
}

Kind classify(const std::string& name) {
    std::vector<std::string> words(1);
    char before = 0;
    for (const char c : name) {
        const bool upper = c >= 'A' && c <= 'Z', small = c >= 'a' && c <= 'z';
        const bool wasSmall = before >= 'a' && before <= 'z';
        if ((!upper && !small) || (upper && wasSmall)) words.emplace_back();
        if (upper || small) words.back() += upper ? static_cast<char>(c - 'A' + 'a') : c;
        before = c;
    }
    for (std::string& word : words)
        if (word.size() > 3 && word.back() == 's') word.pop_back();
    const auto has = [&](std::initializer_list<const char*> any) {
        return std::any_of(any.begin(), any.end(),
                           [&](const char* a) { return std::find(words.begin(), words.end(), a) != words.end(); });
    };
    if (has({"tail"}) && has({"rotor", "blade", "propeller", "prop"})) return Kind::TailRotor;
    if (has({"tailrotor"})) return Kind::TailRotor;
    if (has({"propeller", "prop"})) return Kind::Propeller;
    if (has({"rotor", "blade", "mainrotor"})) return Kind::Rotor;
    if ((has({"tail"}) && has({"wing", "plane"})) || has({"tailwing"})) return Kind::Tailplane;
    if (has({"tailfin"})) return Kind::Fin;
    if (has({"wheel", "tyre", "tire"})) return Kind::Wheel;
    if (has({"gear", "skid", "strut"})) return Kind::Gear;
    if (has({"stabilizer", "stabiliser", "stab", "tailplane", "elevator", "horizontal"}))
        return has({"vertical"}) ? Kind::Fin : Kind::Tailplane;
    if (has({"fin", "rudder", "vertical"})) return Kind::Fin;
    if (has({"wing", "aileron", "flap"})) return Kind::Wing;
    return Kind::Body;
}

Plan plan(const Preset& preset, std::string_view feel, Vec3 lo, Vec3 hi, const std::vector<Part>& parts,
          std::optional<double> mass) {
    Plan out;
    if (preset.shape == Shape::Plane)
        plane(out, preset, lo, hi, parts, mass);
    else if (preset.shape == Shape::Helicopter)
        helicopter(out, preset, lo, hi, parts, mass);
    else
        drone(out, preset, lo, hi, parts, mass);
    if (feel == "simulation")
        out.aircraft.update(Json{{"aid", 0}, {"coordination", 0}, {"stallGuard", 0}});
    else if (feel == "arcade")
        out.aircraft.update(Json{{"maxBank", 65}, {"maxClimbAngle", 30}, {"maxTilt", 30}});
    return out;
}

}  // namespace fa::vehicle_aircraft
