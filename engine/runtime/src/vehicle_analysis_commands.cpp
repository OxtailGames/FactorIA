// vehicle.telemetry and vehicle.tune_report: what a vehicle did over time and what is wrong with how it is set up
// (docs/VEHICLES.md).
#include <algorithm>
#include <cctype>
#include <cmath>
#include <format>
#include <string>
#include <utility>
#include <vector>

#include "engine_impl.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/runtime/vehicle_tune.h"
#include "fa/scene/vehicle.h"
#include "vehicle_command_helpers.h"

namespace fa {
namespace {

constexpr std::size_t kMaxReplyCells = 20000;  // of the rows of one reply: a file takes them all
constexpr std::size_t kMaxChannelNames = 64;
constexpr double kDefaultBuffer = 60.0;

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

bool has(const Json& a, const char* key) { return a.contains(key) && !a[key].is_null(); }

double read_number(const Json& a, const char* key, double lo, double hi) {
    const Json& n = a.at(key);
    if (!n.is_number() || !std::isfinite(n.get<double>()))
        throw CommandError("invalid_argument", std::format("/{}: expected a number", key),
                           std::format("A number from {} to {}.", lo, hi));
    return std::clamp(n.get<double>(), lo, hi);
}

std::string read_string(const Json& a, const char* key) {
    if (!a.at(key).is_string()) throw CommandError("invalid_argument", std::format("/{}: expected a string", key), "");
    return a[key].get<std::string>();
}

double rounded(double v, int decimals) {
    double scale = 1.0;  // no std::pow: a reported value is the same on every platform
    for (int i = 0; i < decimals; ++i) scale *= 10.0;
    const double r = std::round(v * scale) / scale;
    return r == 0.0 || !std::isfinite(r) ? 0.0 : r;
}

// One column of the rows.
struct Column {
    enum class Kind { Time, SpeedKmh, Vehicle, Wheel };
    std::string name;
    Kind kind = Kind::Time;
    int wheel = 0;
    int channel = 0;
};

std::vector<std::string> channel_names() {
    std::vector<std::string> names{"all", "time", "speedKmh"};
    for (const TelemetryChannelInfo& c : kTelemetryChannels) names.emplace_back(c.name);
    for (const TelemetryChannelInfo& c : kTelemetryWheelChannels) names.emplace_back(c.name);
    return names;
}

// The columns of the channel names asked for: a wheel channel is one column per wheel, "<wheel>.<channel>" (the wheel's
// id or name) one of them.
std::vector<Column> columns_of(const VehicleRecording& recording, const std::vector<std::string>& wanted) {
    std::vector<Column> out;
    const auto add = [&](Column column) {
        for (const Column& c : out)
            if (c.name == column.name) return;
        out.push_back(std::move(column));
    };
    const auto& wheels = recording.wheels();
    add({"time", Column::Kind::Time, 0, 0});
    for (std::size_t i = 0; i < wanted.size(); ++i) {
        const std::string& word = wanted[i];
        const std::size_t dot = word.rfind('.');
        const std::string channel = dot == std::string::npos ? word : word.substr(dot + 1);
        const std::string wheelId = dot == std::string::npos ? std::string() : word.substr(0, dot);
        bool found = false;
        if (dot == std::string::npos) {
            const bool all = word == "all";
            if (word == "time") found = true;
            if (all || word == "speedKmh") add({"speedKmh", Column::Kind::SpeedKmh, 0, 0}), found = true;
            for (int c = 0; c < static_cast<int>(TelemetryChannel::Count); ++c)
                if (all || word == kTelemetryChannels[c].name)
                    add({kTelemetryChannels[c].name, Column::Kind::Vehicle, 0, c}), found = true;
        }
        int matched = -1;
        for (std::size_t w = 0; w < wheels.size(); ++w)
            if (wheels[w].id == wheelId) matched = static_cast<int>(w);
        for (std::size_t w = 0; matched < 0 && w < wheels.size(); ++w)
            if (!wheels[w].name.empty() && wheels[w].name == wheelId) matched = static_cast<int>(w);
        if (dot != std::string::npos && matched < 0) {
            std::vector<std::string> ids;
            for (const auto& w : wheels) {
                ids.push_back(w.id);
                if (!w.name.empty() && w.name != w.id) ids.push_back(w.name);
            }
            throw CommandError("invalid_argument",
                               std::format("/channels/{}: '{}' is not a recorded wheel", i, wheelId),
                               did_you_mean(wheelId, ids));
        }
        for (std::size_t w = 0; w < wheels.size(); ++w) {
            if (matched >= 0 && static_cast<int>(w) != matched) continue;
            for (int c = 0; c < static_cast<int>(TelemetryWheelChannel::Count); ++c)
                if (word == "all" || channel == kTelemetryWheelChannels[c].name)
                    add({(matched >= 0 ? wheelId : wheels[w].id) + "." + kTelemetryWheelChannels[c].name,
                         Column::Kind::Wheel, static_cast<int>(w), c}),
                        found = true;
        }
        if (!found)
            throw CommandError("invalid_argument", std::format("/channels/{}: there is no channel '{}'", i, word),
                               did_you_mean(channel, channel_names()));
    }
    return out;
}

Json cell(const VehicleRecording& r, int i, const Column& c) {
    const auto number = [](double v, int decimals) -> Json {
        if (decimals == 0) return static_cast<long long>(std::llround(std::isfinite(v) ? v : 0.0));
        return rounded(v, decimals);
    };
    switch (c.kind) {
        case Column::Kind::Time: return number(r.time(i), 4);
        case Column::Kind::SpeedKmh: return number(r.value(i, TelemetryChannel::Speed) * 3.6, 2);
        case Column::Kind::Vehicle:
            return number(r.value(i, static_cast<TelemetryChannel>(c.channel)), kTelemetryChannels[c.channel].decimals);
        case Column::Kind::Wheel: break;
    }
    const auto channel = static_cast<TelemetryWheelChannel>(c.channel);
    const float value = r.wheel_value(i, c.wheel, channel);
    if (channel == TelemetryWheelChannel::Surface) return r.surface_name(value);
    return number(value, kTelemetryWheelChannels[c.channel].decimals);
}

std::string csv_text(const std::string& text) {
    if (text.find_first_of(",\"\r\n") == std::string::npos) return text;
    std::string out = "\"";
    for (const char c : text) {
        if (c == '"') out += '"';
        out += c;
    }
    return out + '"';
}

// The rows as CSV. std::format writes numbers with a point whatever the machine's locale is.
std::string csv_of(const VehicleRecording& r, int first, int every, const std::vector<Column>& columns) {
    std::string out;
    for (std::size_t c = 0; c < columns.size(); ++c) out += (c ? "," : "") + csv_text(columns[c].name);
    out += '\n';
    for (int i = first; i < r.size(); i += every) {
        for (std::size_t c = 0; c < columns.size(); ++c) {
            if (c) out += ',';
            const Json value = cell(r, i, columns[c]);
            if (value.is_string())
                out += csv_text(value.get<std::string>());
            else if (value.is_number_integer())
                out += std::format("{}", value.get<long long>());
            else
                out += std::format("{}", value.get<double>());
        }
        out += '\n';
    }
    return out;
}

Json rows_of(const VehicleRecording& r, int first, int every, const std::vector<Column>& columns) {
    Json rows = Json::array();
    for (int i = first; i < r.size(); i += every) {
        Json row = Json::array();
        for (const Column& c : columns) row.push_back(cell(r, i, c));
        rows.push_back(std::move(row));
    }
    return rows;
}

Json names_of(const std::vector<Column>& columns) {
    Json out = Json::array();
    for (const Column& c : columns) out.push_back(c.name);
    return out;
}

Json wheels_of(const VehicleRecording& r) {
    Json out = Json::array();
    for (const auto& w : r.wheels())
        out.push_back(Json::object({{"id", w.id},
                                    {"name", w.name},
                                    {"axle", w.layout.slot.axle},
                                    {"side", w.layout.slot.side},
                                    {"steered", w.layout.slot.steered},
                                    {"driven", w.layout.slot.driven}}));
    return out;
}

Json telemetry(Engine::Impl& I, const Json& a) {
    // Read and check everything before anything changes.
    int record = -1;  // -1: not said
    if (has(a, "record")) {
        if (!a["record"].is_boolean()) throw CommandError("invalid_argument", "/record: expected true or false", "");
        record = a["record"].get<bool>() ? 1 : 0;
    }
    const double buffer = has(a, "buffer") ? read_number(a, "buffer", 1.0, 600.0) : kDefaultBuffer;
    const double seconds = has(a, "seconds") ? read_number(a, "seconds", 0.0, 1e9) : 1e9;
    int every = has(a, "every") ? static_cast<int>(read_number(a, "every", 1.0, kTelemetryMaxSamples)) : 1;
    const float lapRadius = has(a, "lapRadius") ? static_cast<float>(read_number(a, "lapRadius", 1.0, 1000.0)) : 10.0f;
    std::vector<std::string> wanted;
    if (has(a, "channels")) {
        const Json& list = a["channels"];
        if (!list.is_array() || list.empty() || list.size() > kMaxChannelNames)
            throw CommandError("invalid_argument",
                               std::format("/channels: expected 1 to {} channel names", kMaxChannelNames),
                               "For example [\"speedKmh\", \"rpm\", \"load\"].");
        for (std::size_t i = 0; i < list.size(); ++i) {
            if (!list[i].is_string())
                throw CommandError("invalid_argument", std::format("/channels/{}: expected a string", i), "");
            wanted.push_back(list[i].get<std::string>());
        }
    }
    std::string format = has(a, "format") ? read_string(a, "format") : std::string();
    if (!format.empty() && format != "json" && format != "csv")
        throw CommandError("invalid_argument", "/format: expected \"json\" or \"csv\"", "");
    const std::string path = has(a, "path") ? read_string(a, "path") : std::string();
    // A path outside the project is refused before anything else is looked at (resolve_caller_project_path throws).
    const std::string full = path.empty() ? std::string() : resolve_caller_project_path(path, "vehicle.telemetry");
    if (!path.empty()) {
        std::string lower = path;
        for (char& c : lower) c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
        const bool csv = lower.ends_with(".csv"), json = lower.ends_with(".json");
        if (!csv && !json)
            throw CommandError("invalid_argument", "/path: must end in .csv or .json",
                               "For example \"telemetry/lap1.csv\".");
        if (!format.empty() && format != (csv ? "csv" : "json"))
            throw CommandError("invalid_argument", "/format: does not match the extension of /path",
                               "Leave `format` out or make them agree.");
        format = csv ? "csv" : "json";
    }

    const Entity e = need_vehicle(I.world, a);
    VehicleTelemetry& recorder = I.vehicles.telemetry();
    std::shared_ptr<VehicleRecording> recording = recorder.find(e);
    // The editor's Vehicle window records what it shows. The first call here starts a recording of its own; one that only
    // reads (`path`, `record` false) takes what the window has.
    if (recording && !recording->requested && record != 0 && path.empty()) recording.reset();
    if (!path.empty()) {
        if (!recording || record == 1)
            throw CommandError(
                "invalid_argument", "/path: nothing is recorded yet to write",
                "Call vehicle.telemetry {\"entity\": ...} to start recording, step the game (game.step), "
                "then call it again with `path`.");
    }

    Json out = Json::object({{"entity", I.world.id_of(e)}});
    if (record == 0 && !recording) {
        out["recording"] = false;
        return out;
    }
    if (record == 1 || !recording) {
        recording = recorder.start(I.world, e, buffer, static_cast<float>(I.fixedDt));
        if (!recording)
            throw CommandError(
                "invalid_argument", std::format("/entity: '{}' cannot be recorded", I.world.id_of(e)),
                recorder.count() >= kTelemetryMaxRecordings
                    ? std::format("{} vehicles are recorded already: stop one with record:false.",
                                  kTelemetryMaxRecordings)
                    : std::string("It has no Wheel children: each wheel is a child entity with a Wheel."));
        recording->requested = true;
        out["recording"] = true;
        out["started"] = true;
        out["samples"] = 0;
        out["bufferSeconds"] = rounded(recording->capacity() * static_cast<double>(recording->step()), 1);
        out["next"] = "Drive and step the game (vehicle.set, game.step), then call vehicle.telemetry again.";
        return out;
    }

    // The window: the last `seconds` of what is kept.
    int first = 0;
    if (recording->size() > 0) {
        const double from = recording->time(recording->size() - 1) - seconds + 1e-6;
        while (first < recording->size() - 1 && recording->time(first) < from) ++first;
    }
    const bool wantsRows = !wanted.empty() || !format.empty();
    if (wantsRows && wanted.empty())
        wanted = path.empty() ? std::vector<std::string>{"speedKmh", "rpm",  "gear",      "throttle", "brake",
                                                         "steer",    "load", "slipRatio", "slipAngle"}
                              : std::vector<std::string>{"all"};
    std::vector<Column> columns;
    if (wantsRows) columns = columns_of(*recording, wanted);

    out["recording"] = record != 0;
    out["step"] = rounded(recording->step(), 6);
    out["bufferSeconds"] = rounded(recording->capacity() * static_cast<double>(recording->step()), 1);
    if (has(a, "buffer"))
        out["note"] = "`buffer` counts when a recording starts and this one was running: record:true starts afresh.";
    out["samples"] = recording->size() - first;
    out["dropped"] = recording->total() - static_cast<std::uint64_t>(recording->size());
    out["wheels"] = wheels_of(*recording);
    out["summary"] = vehicle_telemetry_summary(*recording, first, lapRadius);

    if (!path.empty()) {
        std::string text;
        if (format == "csv") {
            text = csv_of(*recording, first, every, columns);
        } else {
            Json file = Json::object({{"entity", I.world.id_of(e)},
                                      {"step", out["step"]},
                                      {"wheels", out["wheels"]},
                                      {"summary", out["summary"]},
                                      {"columns", names_of(columns)},
                                      {"rows", rows_of(*recording, first, every, columns)}});
            text = file.dump(-1, ' ', false, Json::error_handler_t::replace) + "\n";
        }
        if (const Result<void> written = fs::write_text(full, text); !written.ok())
            throw CommandError("io_error", written.error().message, written.error().hint);
        out["path"] = path;
        out["rows"] = (recording->size() - first + every - 1) / every;
        out["every"] = every;
    } else if (wantsRows) {
        const std::size_t most = std::max<std::size_t>(kMaxReplyCells / columns.size(), 1);
        const std::size_t samples = static_cast<std::size_t>(recording->size() - first);
        every = std::max(every, static_cast<int>((samples + most - 1) / most));
        out["every"] = every;
        if (format == "csv") {
            out["csv"] = csv_of(*recording, first, every, columns);
        } else {
            out["columns"] = names_of(columns);
            out["rows"] = rows_of(*recording, first, every, columns);
        }
    }
    if (record == 0 && recording->requested) recorder.stop(e);
    return out;
}

}  // namespace

void register_vehicle_analysis_commands(Engine&, Engine::Impl& I) {
    I.commands.add(
        {"vehicle.telemetry", "Record what a vehicle does, step by step, and summarise it.",
         "The first call on `entity` starts recording (one sample per fixed step, the last `buffer` seconds kept); "
         "drive "
         "and step the game, then call it again. The reply's `summary` has top and mean speed, distance, rpm, gear "
         "changes, g, the best 0-100 km/h, braking distance, laps and per wheel load, travel, time on the bump stop or "
         "in the air and slip, so rows are rarely needed. `channels` and `format` (\"json\" or \"csv\") add them; "
         "`every` keeps one in n; `path` writes them to a project file (.csv or .json). `record`: true starts afresh, "
         "false reads and stops. Channels: speed (m/s), speedKmh, rpm, gear, throttle, brake, handbrake, clutch, "
         "steer, steeringAngle, accelLong, accelLat, x, y, z, all; per wheel: load, slipRatio, slipAngle, "
         "compression, grounded, surface, angularSpeed, wheelAngle, longitudinal, lateral (or \"wheel_fl.load\"). "
         "Example: vehicle.telemetry {\"entity\": \"car\", \"seconds\": 10, \"channels\": [\"speedKmh\", \"load\"]}",
         parse_schema(R"({"type":"object","required":["entity"],"properties":{
               "entity":{"type":"string","description":"Entity (id or name) with a Vehicle."},
               "record":{"type":"boolean","description":"true starts a new recording, false reads what there is and stops."},
               "buffer":{"type":"number","description":"Seconds kept, when a recording starts (1..600, default 60; at time.scale 1)."},
               "seconds":{"type":"number","description":"Only the last seconds of what is kept."},
               "channels":{"type":"array","items":{"type":"string"},"description":"Values to return as rows (time is always one)."},
               "every":{"type":"integer","description":"One row in this many (a long reply raises it by itself)."},
               "format":{"type":"string","enum":["json","csv"],"description":"Return rows as columns + rows, or as CSV text."},
               "path":{"type":"string","x-fa-path":"write","description":"Project file to write the rows to (.csv or .json)."},
               "lapRadius":{"type":"number","description":"m: a lap is a return this close to where the window starts (default 10)."}}})"),
         false, "physics"},
        [&I](const Json& a) { return telemetry(I, a); });

    I.commands.add(
        {"vehicle.tune_report", "Check how a vehicle is set up and say what to change.",
         "Checks the Vehicle and Wheel values of `entity` and test-drives a copy of it on a flat road in a world of "
         "its "
         "own (yours is not touched): standing, full throttle, braking and a tightening circle. `findings` say in "
         "words "
         "what is wrong (bottoming out, top speed limited by gearing, a wheel lifting, under or oversteer, springs too "
         "stiff for the step...) with the `field` to change; `measured` has 0-100 km/h, top speed, braking distance, "
         "cornering g and balance. The road is dry asphalt and the collider of a mesh is its box. Example: "
         "vehicle.tune_report {\"entity\": \"car\"}",
         parse_schema(R"({"type":"object","required":["entity"],"properties":{
               "entity":{"type":"string","description":"Entity (id or name) with a Vehicle."}}})"),
         true, "physics"},
        [&I](const Json& a) {
            const Entity e = need_vehicle(I.world, a);
            const VehicleTuneSettings settings{static_cast<float>(I.fixedDt), I.project.pixelsPerMeter};
            return vehicle_tune_report(I.world, e, I.project.surfaces, settings);
        });
    declare_command_capabilities(I.commands, {{"vehicle.telemetry", capability_sets::changes_state()},
                                              {"vehicle.tune_report", capability_sets::reads()}});
}

}  // namespace fa
