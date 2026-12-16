// Weather (M109, docs/OUTDOORS.md, "Weather"): a `Weather` component blends WEATHER STATES (clear, cloudy, rain, storm, snow, fog,
// sandstorm, or your own `*.weather.json`) on top of the TimeOfDay, and turns the blend into cloud cover, fog, wind, dimmed light and
// the values the rain, the wet surfaces and the ambience read.
//
// ---- Order of one fixed step ----
//   the authored values -> update_time_of_day() -> update_weather() -> what the renderer reads.
// TimeOfDay writes the sun, the ambient light, the fog colour and the fields of its cycle; Weather then takes THOSE values as its input
// (a field no TimeOfDay drives is the value the author set) and multiplies or overrides them. Both systems own a field without fighting:
// update_time_of_day() calls weather_undo_frame() first, which puts back the values Weather wrote last step (only where nobody else
// changed them since), so TimeOfDay never mistakes Weather's output for an authored edit, and an edit made by a script or the editor
// is adopted as the new input like it always is (outdoor.h).
//
// ---- The states ----
// A state is a set of targets. Every field of a state is optional; an absent one leaves the value of the input alone:
//   cloudCoverage, cloudDensity   0..1, replace SceneSettings.cloudCoverage / cloudDensity
//   fogDensity                    0..10, ADDED to SceneSettings.fogDensity (rain adds a mist to the fog the scene has; it never
//                                 thins it). fogColor [r,g,b] replaces SceneSettings.fogColor (alpha stays).
//   wind [x,y,z] m/s              replaces SceneSettings.wind; windSpeed m/s (>= 0) keeps the direction of the wind and sets its
//                                 speed (+X when it is calm); windGust 0..1 replaces SceneSettings.windGust
//   sunDim 0..1                   0 = no change, 1 = the sun and the moon are out. Multiplies their Light.intensity by (1 - sunDim)
//                                 and the ambient light by (1 - kWeatherAmbientDim * sunDim)
//   exposure                      stops added to SceneSettings.skyExposure (-4..4)
//   precipitation 0..1 and precipitationKind none|rain|snow|dust: what falls (read by the particles of P6)
//   wetness, snowCover, puddles   0..1 TARGETS the surfaces move toward, at the rates of the component (see Weather)
//   lightning                     flashes per minute (0..120)
//   ambience, ambienceVolume      the looping bed of the state (a clip path, 0..1 volume), thunder: the clips of a flash (see
//                                 "Ambience" below). No built-in state names a clip: they ship no audio.
// The seven built-in states are named: "clear", "cloudy", "rain", "storm", "snow", "fog" and "sandstorm". They need no file.
//
// ---- What others read ----
// weather_output(world) is the whole contract of the packages that draw the rain, play the ambience and shade the wet ground: a plain
// struct, valid after update_weather() of the step. It is all zero when no Weather drives.
//
// ---- Ambience ----
// weather_output().beds is the list of looping beds the weather asks for, folded like the rest (a later Weather over an earlier one by
// its strength; during a blend the bed of the old state fades out as the bed of the new one fades in). The bridge of the runtime
// (fa/runtime/weather_audio.h) plays them on `bus`. A Weather picks the bed of a state in this order: its `ambienceClips` entry for
// the state name, else the `ambience` of the state document. A Weather with `ambience` off, or a state with no clip, has no bed.
// The level of a bed is the document's ambienceVolume * Weather.ambienceVolume * (0.35 + 0.65 * how hard it falls or blows, when the
// state has a precipitation or a windSpeed) * the strength of the blend.
//
// ---- Precipitation ----
// What falls is drawn with the particle system and kept off roofs by a cover map: fa/scene/precipitation.h,
// docs/outdoors/OUTDOORS_WEATHER.md, "Precipitation". The settings are those of the first Weather by priority (the base).
//
// ---- Game events (world.events().game; the source entity is the Weather's) ----
//   "weather.changed"    a new state starts blending. data {state, previous, transition (seconds), region (the Weather has a shape)}
//   "weather.settled"    the blend reached its state. data {state}
//   "weather.lightning"  a flash. data {strength 0.6..1, distance 0..1 (0 = overhead, 1 = far), pick 0..1 (which thunder clip), state}. Only sent while the Weather has a strength > 0 at the camera.
#pragma once

#include <array>
#include <cstdint>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/outdoor.h"
#include "fa/scene/postprocess.h"
#include "fa/scene/precipitation.h"
#include "fa/scene/world.h"

namespace fa {

// ---------------------------------------------------------------------------------------------------------------- limits --
constexpr float kWeatherFlashSeconds = 0.25f;  // a flash falls from its strength to 0 in this many seconds
constexpr float kWeatherAmbientDim = 0.4f;     // the ambient light follows sunDim by this fraction
// The renderer brightens the ambient light, the environment the meshes reflect and the visible sky by 1 + kWeatherFlashGain * lightningFlash
// (the shaders hold the same 3: mesh_common.glsl fa_flash_gain, sky_common.glsl; a test keeps them equal).
constexpr float kWeatherFlashGain = 3.0f;
constexpr int kWeatherMaxScheduleEntries = 256;
constexpr int kWeatherMaxPoolEntries = 64;
constexpr int kWeatherMaxBeds = 8;               // beds at once in the output (more are dropped, the quietest first)
constexpr int kWeatherMaxThunder = 16;           // clips in a thunder list
constexpr float kWeatherThunderMaxDelay = 6.0f;  // seconds between a flash and its thunder when it is the farthest

enum class WeatherMode : std::int32_t { Manual, Schedule, Seeded };
enum class PrecipitationKind : std::int32_t { None, Rain, Snow, Dust };

// ------------------------------------------------------------------------------------------------------------- the output --
// One looping bed the weather asks for: a project clip path, how loud (0..1, before the bus) and the bus it plays on.
struct WeatherBed {
    std::string clip;
    float volume = 0.0f;
    std::string bus = "sfx";
};

// What a Weather leaves for the systems that draw and sound it (the fold of every Weather at the camera, see weather_output()).
struct WeatherOutput {
    bool active = false;  // a Weather drives this world
    std::string
        state;  // the state the strongest Weather is in (the target while it blends); equal ones: the later by priority
    float precipitation = 0.0f;  // 0..1: how much falls
    PrecipitationKind kind = PrecipitationKind::None;
    float wetness = 0.0f;         // 0..1: how wet the surfaces are (rises in rain, dries after it)
    float snowCover = 0.0f;       // 0..1: how much snow lies (builds in snow, melts slowly)
    float puddles = 0.0f;         // 0..1: how many puddles stand
    float lightningFlash = 0.0f;  // 0..1: the envelope of the flash now (0 between flashes)
    Vec3 wind{0, 0, 0};           // the steady wind written to SceneSettings.wind (m/s), without gusts
    float cloudCoverage = 0.0f;   // what was written to SceneSettings.cloudCoverage
    float fogDensity = 0.0f;      // what was written to SceneSettings.fogDensity
    float sunDim = 0.0f;          // 0..1 applied to the sun and the moon
    std::array<WeatherBed, kWeatherMaxBeds>
        beds;  // the looping beds, loudest first; only the first `bedCount` are valid
    int bedCount = 0;
};

// The output of this step. A world with no Weather gives a default (all zero) one.
const WeatherOutput& weather_output(const World& world);

// ------------------------------------------------------------------------------------------------------------- the document --
// A state document (`*.weather.json`), parsed. Absent optionals leave the input alone (see the top of this file).
struct WeatherState {
    std::string name;  // the built-in name, or the path
    std::optional<float> cloudCoverage, cloudDensity, windSpeed, windGust;
    std::optional<Color> fogColor;
    std::optional<Vec3> wind;
    float fogDensity = 0.0f;
    float precipitation = 0.0f;
    PrecipitationKind precipitationKind = PrecipitationKind::None;
    float wetness = 0.0f, snowCover = 0.0f, puddles = 0.0f;
    float lightning = 0.0f;
    float sunDim = 0.0f;
    float exposure = 0.0f;
    std::string ambience;              // the clip of the looping bed ("" = none)
    float ambienceVolume = 1.0f;       // 0..1
    std::vector<std::string> thunder;  // clips for a flash (at most kWeatherMaxThunder)
    std::int64_t mtime = 0;
};

// The names of the built-in states, in the order the header lists them.
const std::vector<std::string>& builtin_weather_state_names();
// A built-in state, or null for a name that is not one.
std::shared_ptr<const WeatherState> builtin_weather_state(std::string_view name);
// Parses a document `{"cloudCoverage": 0.9, "precipitation": 0.5, "precipitationKind": "rain", ...}`. `source` names it in errors; every
// error carries the JSON pointer, what is wrong, how to fix it and a "did you mean" for an unknown key.
Result<std::shared_ptr<const WeatherState>> parse_weather_state(const Json& json, std::string_view source);
// Reads and parses `path`, cached by path, modification time and size (a file that changed is read again).
Result<std::shared_ptr<const WeatherState>> load_weather_state(std::string_view path);
// A built-in name, else (a text with a '/' or a '\\' or ending in ".json") a file. Anything else is an error that suggests the names.
Result<std::shared_ptr<const WeatherState>> resolve_weather_state(std::string_view nameOrPath);
void clear_weather_cache();  // forgets every cached document (tests)

// --------------------------------------------------------------------------------------------------------- the blendable form --
// An override: the value `av` and how much of it replaces the input (`a`, 0..1). The result is input * (1 - a) + av, which is LINEAR in
// (av, a): blending two overrides is a lerp of both, whatever the input is (so a blend can be snapshotted before the input is known).
struct WeatherOv {
    float av[4] = {0, 0, 0, 0};
    float a = 0.0f;
};
// A state in the form the blend works on.
struct WeatherValues {
    WeatherOv cloudCoverage, cloudDensity, fogColor, wind, windSpeed, windGust;
    float fogDensity = 0, exposure = 0, sunDim = 0, precipitation = 0, wetness = 0, snowCover = 0, puddles = 0,
          lightning = 0;
    PrecipitationKind kind = PrecipitationKind::None;
};
// The values of a state document.
WeatherValues weather_values_of(const WeatherState& state);
// The blend of two sets of values (t 0..1: 0 gives `a`, 1 gives `b`): everything lerps; the kind of precipitation is the one with the
// larger share of the precipitation (b on a tie).
WeatherValues lerp_weather_values(const WeatherValues& a, const WeatherValues& b, float t);

// ------------------------------------------------------------------------------------------------------------------ system --
// What the system keeps for a Weather. The part that decides the future (the blend, the levels, the random streams, the timers) is
// copied into Weather.weatherState every step, so a saved game continues identically; the rest is rebuilt.
struct WeatherRuntime {
    bool seen = false;         // the saved state was read
    bool initialized = false;  // the first target was chosen
    WeatherValues from, to;
    std::string fromName, toName;
    bool blending = false;
    float elapsed = 0.0f, duration = 0.0f;                   // seconds into the blend, and its length
    float wetness = 0.0f, snowCover = 0.0f, puddles = 0.0f;  // the levels now
    float flash = 0.0f;                                      // the lightning envelope now
    float lightAcc = 0.0f, lightThreshold = 1.0f;            // flashes owed: a flash when acc reaches the threshold
    std::uint64_t rngPick = 0, rngLight = 0;                 // the two random streams (states, lightning)
    std::int32_t seedUsed = 0;
    float seededRemaining = 0.0f;  // seeded mode: seconds until the next pick
    std::int32_t scheduleIndex = -1;
    double clock = 0.0;       // game seconds this Weather ran (the schedule reads it without a TimeOfDay)
    std::string lastWritten;  // what the system wrote into `state`: a different value there is a request from outside
    // Rebuilt, never saved.
    std::shared_ptr<const WeatherState> doc;  // the document of `toName`
    std::shared_ptr<const WeatherState>
        fromDoc;  // the document of `fromName` while blending (for the bed that fades out)
    bool fromDocTried = false;
    bool docTried =
        false;  // the document of `toName` was looked for on disk (a missing file is looked for again only when it changes)
    std::int64_t docMtime = -1, docSize = -1;
    int sinceDocCheck = 0;
    bool warnedPool = false, warnedSchedule = false;
    WeatherValues current;  // the blend now (with the levels), what the region fold reads
    float strength = 0.0f;  // weight * influence at the camera, this step
};

// The component. Many may exist: the first by priority is the base and the others blend over it by region, like post volumes.
struct Weather {
    bool enabled = true;
    std::string state = "clear";
    float transition = 10.0f;
    WeatherMode mode = WeatherMode::Manual;
    Json schedule = Json::array();
    std::int32_t seed = 1;
    Json pool = Json::array();
    float minDuration = 120.0f, maxDuration = 600.0f;
    float dayLength = 600.0f;
    PostShape shape = PostShape::Global;
    Vec3 size{10, 10, 10};
    float blendDistance = 0.0f;
    std::int32_t priority = 0;
    float weight = 1.0f;
    bool ambience = true;
    float ambienceVolume = 1.0f;
    std::string ambienceBus = "sfx";
    Json ambienceClips = Json::object();
    Json thunder = Json::array();
    bool precipitationParticles = true;
    Json precipitationLooks = Json::object();
    float wetnessRise = 0.1f, wetnessFall = 0.01f;
    float snowRise = 0.02f, snowFall = 0.004f;
    float puddleRise = 0.05f, puddleFall = 0.005f;
    Entity sun = kNullEntity, moon = kNullEntity;
    // INTERNAL, written by the system: the blend, the levels, the random streams and the timers (see WeatherRuntime), and the authored
    // input and the last written value of each driven field (the first Weather only: the fields belong to the world, not to one).
    Json weatherState = Json::object();
    Json outdoorBase = Json::object();
    WeatherRuntime rt;
};

// The runtime state of one World's weather: the slots of the fields it drives and what it published. World::clear() empties it. Only
// update_weather and weather_undo_frame use it.
class WeatherStore {
public:
    WeatherOutput output;
    OutdoorState outdoor;  // per field: base = the input of the last step, written = what Weather wrote
    bool seen = false;     // the saved slots were read
    bool applied = false;  // the world holds Weather's values (weather_undo_frame puts them back)
    bool justLoaded = false;
    Entity sun = kNullEntity, moon = kNullEntity;  // the lights it dimmed
    Entity base = kNullEntity;  // the Weather the precipitation reads its settings from (the first by priority)
    PrecipitationState precip;  // the emitter of the falling drops and the cover map (fa/scene/precipitation.h)
    void clear() { *this = WeatherStore{}; }
};
WeatherStore& weather_store(World& world);
const WeatherStore& weather_store(const World& world);

// How strongly the region of `w` (shape, size, blendDistance, placed by the matrix `world`) covers `point`, 0..1, without `weight`: 1
// inside (or always for the global shape), falling linearly to 0 over blendDistance outside it. The same rules as a post volume. A point
// of a camera that is not `perspective` is tested in x and y only.
float weather_region_influence(const Weather& w, const Mat4& world, Vec3 point, bool perspective);

// Advances every Weather by `dt` game seconds and writes the result. Call once per fixed step, right after update_time_of_day() and before
// the game events are dispatched. Costs one count while the world has no Weather.
void update_weather(World& world, float dt);

// Puts back the values update_weather() wrote last step, where nobody changed them since. update_time_of_day() calls it first; it does
// nothing when no Weather is applied. Calling it again is harmless.
void weather_undo_frame(World& world);

}  // namespace fa
