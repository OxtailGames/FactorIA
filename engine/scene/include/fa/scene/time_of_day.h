// Time of day (M109, docs/OUTDOORS.md): a `TimeOfDay` component keeps a clock of the game day and a system turns it into a sun, a
// moon, stars, ambient light, fog and (with a `*.daycycle.json`) any value an author draws as a curve over the 24 hours.
//
// Three layers, each usable without the next:
//   1. evaluate_sky_bodies(): a PURE function of latitude, day of the year, hour and the heading of north. It gives the direction of
//      the sun and of the moon, the moon's phase and how many stars are out. It uses det::f64 math, so every platform gets the same
//      bits. No world, no clock, no random numbers.
//   2. evaluate_time_of_day(): the colours and intensities of a day, from the built-in curves (a sun that fades below the horizon,
//      a warm light near it, a dark blue night ambient) or from the curves of a DayCycleDoc, which replace the built-in ones.
//   3. update_time_of_day(): the system. It advances `TimeOfDay.time` with the game clock (the fixed step the engine passes in, never
//      the wall clock), writes the result into the sun and moon entities (rotation, Light colour and intensity) and into
//      SceneSettings (ambientLight, fogColor, skyStars, skyMoonDirection, skyMoonPhase and the fields a cycle curve names), and
//      sends the hour events.
//
// ---- The `*.daycycle.json` document ----
//   {"version": 1,
//    "curves": {"sunIntensity": [[0, 0], [6, 0], [8, 1], [18, 1], [20, 0], [24, 0]], "ambientLight": [[0, "#101830"], [12, "#8090b0"], [24, "#101830"]]},
//    "events": [{"hour": 6, "name": "dawn"}, {"hour": 18.5, "name": "closingTime"}]}
// The x axis of every curve is the HOUR, 0..24 (the first and last key hold outside them: make the key at 0 and at 24 equal so the
// day joins up). Scalar curves are fa::Curve (any form Curve::parse reads), colour curves are fa::Gradient. A curve in the file gives
// the ABSOLUTE value of that hour: it replaces the built-in curve of the same name; a name that is not in the file keeps its
// built-in curve (or, for fields that have none, the authored value). Curve names: see daycycle_curve_names().
// `events` are named game events sent when the hour is crossed (world.on("closingTime", ...)).
//
// ---- Game events (world.events().game, data is {hour}) ----
//   "timeOfDay.hour"      every whole hour crossed (hour 0..23)
//   "timeOfDay.sunrise"   the sun's elevation crosses 0 going up (not at a latitude where it never does on that day)
//   "timeOfDay.sunset"    the sun's elevation crosses 0 going down
//   <name>                every event of the cycle, with data {hour} (the hour it is written at)
// A step that jumps several hours (a large time step, a short dayLength) sends every crossed event, in time order.
#pragma once

#include <cstdint>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/curve.h"
#include "fa/scene/outdoor.h"
#include "fa/scene/world.h"

namespace fa {

// ---------------------------------------------------------------------------------------------------------------- limits --
constexpr int kDayCycleMaxEvents = 256;
constexpr double kMoonMonthDays = 29.53;  // days between two new moons
constexpr int kTimeOfDayMaxDaysPerStep =
    30;  // events of at most this many days are sent by one step (a jump of more days sends those of the last ones)

// ------------------------------------------------------------------------------------------------------- the document --
struct DayCycleEvent {
    double hour = 0.0;  // 0..24 (24 excluded)
    std::string name;
};

// The curves of a day. A curve that is empty is not in the file.
struct DayCycleDoc {
    Curve sunIntensity;     // Light.intensity of the sun entity
    Gradient sunColor;      // Light.color of the sun entity
    Curve moonIntensity;    // Light.intensity of the moon entity
    Gradient moonColor;     // Light.color of the moon entity
    Gradient ambientLight;  // SceneSettings.ambientLight
    Gradient fogColor;      // SceneSettings.fogColor
    Gradient tint2D;        // SceneSettings.tint2D (the colour every world-space 2D visual is multiplied by)
    Curve fogDensity;       // SceneSettings.fogDensity
    Curve skyExposure;      // SceneSettings.skyExposure
    Curve cloudCoverage;    // SceneSettings.cloudCoverage
    Curve skyStars;         // SceneSettings.skyStars
    std::vector<DayCycleEvent> events;  // sorted by hour
    std::int64_t mtime = 0;
};

// The names of the curves a document may hold, in the order the header lists them.
const std::vector<std::string>& daycycle_curve_names();

// Parses a document. `source` names it in errors (the file path); every error carries the JSON pointer of the problem, what is
// wrong, how to fix it and a "did you mean" for an unknown curve name.
Result<std::shared_ptr<const DayCycleDoc>> parse_daycycle(const Json& json, std::string_view source);
// Reads and parses `path`, cached by path, modification time and size (a file that changed is read again).
Result<std::shared_ptr<const DayCycleDoc>> load_daycycle(std::string_view path);
void clear_daycycle_cache();  // forgets every cached document (tests)

// ---------------------------------------------------------------------------------------------------------- evaluator --
struct SkyInput {
    double hour = 12.0;       // 0..24 (any value is wrapped)
    double latitude = 40.0;   // degrees, -90 (south pole) .. 90 (north pole)
    double dayOfYear = 80.0;  // 1..365 (fractions allowed)
    double northDeg = 0.0;    // world heading of north, degrees about +Y; 0 = north is -Z, east is +X
};

struct SkyBodies {
    Vec3 sunDir{0, 1, 0};        // unit vector from the ground towards the sun (world space)
    float sunElevation = 90.0f;  // degrees above the horizon (negative = below)
    Vec3 moonDir{0, -1, 0};
    float moonElevation = -90.0f;
    float moonPhase = 0.5f;  // 0 = new moon .. 1 = full moon (the lit fraction of the disc)
    float moonAge = 0.0f;    // days since the new moon, 0 .. 29.53
    float stars = 0.0f;      // 0 = none (day) .. 1 = all (night)
};
SkyBodies evaluate_sky_bodies(const SkyInput& in);

// The Transform.rotation (degrees, local, no parent rotation) of a directional Light that lights the ground from `towardBody` (a
// unit vector from the ground to the sun or moon): a directional light points along its forward, -Z rotated.
Vec3 light_rotation_toward(Vec3 towardBody);

// The hours (0..24) at which the sun's elevation crosses 0 on that day at that latitude. False at a latitude and day where the sun
// stays above or below the horizon all day.
bool sun_rise_set_hours(double latitude, double dayOfYear, double& sunrise, double& sunset);

// The authored values the evaluator starts from (the "base" of outdoor.h).
struct OutdoorBase {
    Color sunColor{1, 1, 1, 1};
    float sunIntensity = 1.0f;  // the sun's intensity at full day
    Color moonColor{1, 1, 1, 1};
    float moonIntensity = 1.0f;                    // the moon's intensity at full moon
    Color ambientLight{0.25f, 0.25f, 0.3f, 1.0f};  // the ambient light of a day
    Color fogColor{0.5f, 0.6f, 0.7f, 1.0f};        // the fog colour of a day
    Color tint2D{1.0f, 1.0f, 1.0f, 1.0f};          // the 2D scene tint of a day
};

struct TimeOfDayValues {
    SkyBodies sky;
    Color sunColor;
    float sunIntensity = 0;
    Color moonColor;
    float moonIntensity = 0;
    Color ambientLight;
    Color fogColor;
    Color tint2D;  // SceneSettings.tint2D (written only with TimeOfDay.tint2D on)
    float skyStars = 0;
    // Only a cycle curve gives these (without one the authored value stays).
    std::optional<float> fogDensity, skyExposure, cloudCoverage;
};
// `skyTintsSun`: the renderer already makes the sun warm near the horizon (SceneSettings.skyTintsSun with the physical sky), so the
// built-in colour does not.
TimeOfDayValues evaluate_time_of_day(const SkyInput& in, const DayCycleDoc* cycle, const OutdoorBase& base,
                                     bool skyTintsSun);

// ------------------------------------------------------------------------------------------------------------ events --
enum class TimeOfDayEventKind { Hour, Sunrise, Sunset, Named };
struct TimeOfDayEvent {
    TimeOfDayEventKind kind = TimeOfDayEventKind::Hour;
    double at = 0.0;    // hours from the start of the step's first day (may pass 24)
    double hour = 0.0;  // hour of the day it is written at, 0..24
    std::string name;   // Named: the cycle's name
};
// The events crossed when the clock goes from `fromHour` (0..24) to `toHour` (> fromHour, may pass 24 several times), in time order. A
// moment exactly at `fromHour` is not sent again, one exactly at `toHour` is. `dayOfYear` is the day of `fromHour`.
std::vector<TimeOfDayEvent> time_of_day_events_between(double fromHour, double toHour, double dayOfYear,
                                                       double latitude, const DayCycleDoc* cycle);

// -------------------------------------------------------------------------------------------------------------- system --
// What the system keeps for a TimeOfDay (not saved, not reflected).
struct TimeOfDayRuntime {
    bool seen = false;
    double hour =
        12.0;  // the clock in double precision; `time` is adopted from the component when a script or the editor changes it
    float lastTime = 0.0f;  // what the system wrote into `time` last
    int lastDay = 0;        // what it wrote into `dayOfYear`
    std::string loadedCycle;
    std::shared_ptr<const DayCycleDoc> cycle;
    int sinceCycleCheck = 0;
    std::int64_t cycleMtime = -1,
                 cycleSize = -1;  // of the file last read (or that failed to read): a change reads it again
    bool cycleFailed =
        false;           // the file at cycleMtime / cycleSize failed to read or parse: only a change reads it again
    int cycleLoads = 0;  // how many times the system asked load_daycycle for the file (tests read it)
    bool warnedSecond = false, warnedSun = false, warnedMoon = false;
    OutdoorState outdoor;
    std::uint64_t outdoorSig = 0;  // of the slots as last stored in TimeOfDay.outdoorBase
    bool outdoorSigSet = false;
};

// The component. One per world: the first active one drives, a second one is ignored with a warning.
struct TimeOfDay {
    float time = 12.0f;
    float dayLength = 600.0f;
    float latitude = 40.0f;
    std::int32_t dayOfYear = 80;
    float north = 0.0f;
    Entity sun = kNullEntity;
    Entity moon = kNullEntity;
    std::string cycle;
    bool tint2D = true;  // also drive SceneSettings.tint2D, the colour 2D visuals are multiplied by
    // INTERNAL, written by the system: the authored base and the last written value of each driven field (float bits), so a saved
    // game keeps the base and the sun does not stay at the night value after a load. Do not edit it.
    Json outdoorBase = Json::object();
    TimeOfDayRuntime rt;
};

// Advances the clock by `dt` game seconds and writes the result. Call once per fixed step, after the systems that animate the
// fields it writes and before the game events are dispatched.
void update_time_of_day(World& world, float dt);

// What the day of the world's driving TimeOfDay shows at `hour` (0 to 24), without changing the world or its clock: the values
// the system would write and where the light of the sun and of the moon would travel (world space). The bake uses it to light
// other hours than the present one. Nothing when the world has no active TimeOfDay.
struct TimeOfDayPreview {
    TimeOfDayValues values;
    Entity sun = kNullEntity, moon = kNullEntity;  // TimeOfDay.sun / .moon
    Vec3 sunTravel{0, -1, 0}, moonTravel{0, -1, 0};
};
std::optional<TimeOfDayPreview> preview_time_of_day(World& world, double hour);

// The hour the world's driving TimeOfDay is at; nothing when there is none.
std::optional<float> present_time_of_day(World& world);

}  // namespace fa
