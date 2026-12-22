// What a linked device says is data, never an instruction to this computer: its answers name no file for this side to
// open, and its session.json is rebuilt from the fields play.report and the rest know, each with the type they expect.
#include <algorithm>
#include <cmath>

#include "fa/core/command.h"
#include "live_internal.h"

namespace fa {
namespace {

// Far above any frame count or time of a run, and low enough that a reader can cast it to any integer type.
constexpr double kMostNumber = 1e12;

CommandError broken_session() {
    return CommandError("failed", "The device answered with a session that is not one.", "Run it again.");
}

void clamp_numbers(Json& value) {
    if (value.is_number_float()) {
        const double d = value.get<double>();
        value = std::isfinite(d) ? std::clamp(d, -kMostNumber, kMostNumber) : 0.0;
    } else if (value.is_number_unsigned()) {
        value = std::min<std::uint64_t>(value.get<std::uint64_t>(), std::uint64_t(kMostNumber));
    } else if (value.is_number_integer()) {
        value =
            std::clamp<std::int64_t>(value.get<std::int64_t>(), -std::int64_t(kMostNumber), std::int64_t(kMostNumber));
    } else if (value.is_structured()) {
        for (Json& child : value) clamp_numbers(child);  // the parser bounds the nesting (kMaxJsonDepth)
    }
}

// A path inside the project as the game writes it: relative, with no `..` and no drive or scheme.
bool inside_project(const std::string& path) {
    return !path.empty() && path.front() != '/' && path.front() != '\\' && path.find(':') == std::string::npos &&
           path.find("..") == std::string::npos;
}

enum class Kind { Text, Number, Object, Picture };

// Copies `key` when it has the type a reader expects. A picture is a name inside the session folder, and nothing else.
void take(Json& out, const Json& from, const char* key, Kind kind) {
    const auto it = from.find(key);
    if (it == from.end()) return;
    if (kind == Kind::Picture) {
        if (!it->is_string()) throw broken_session();
        const std::string name = it->get<std::string>();
        if (!name.empty() && !device_picture_name(name)) throw broken_session();
    } else if (kind == Kind::Text ? !it->is_string() : kind == Kind::Number ? !it->is_number() : !it->is_object()) {
        return;
    }
    out[key] = *it;
}

// The objects of the array `key`, each rebuilt by `each`; anything else in it is left out.
template <class Each>
void take_list(Json& out, const Json& from, const char* key, const Each& each) {
    const auto it = from.find(key);
    if (it == from.end() || !it->is_array()) return;
    Json list = Json::array();
    for (const Json& element : *it) {
        if (!element.is_object()) continue;
        Json rebuilt = Json::object();
        each(rebuilt, element);
        list.push_back(std::move(rebuilt));
    }
    out[key] = std::move(list);
}

void take_close_ups(Json& out, const Json& from, const char* key) {
    take_list(out, from, key, [](Json& to, const Json& c) {
        take(to, c, "entity", Kind::Text);
        take(to, c, "name", Kind::Text);
        Json tags = Json::array(), rect = Json::array();
        if (const auto it = c.find("tags"); it != c.end() && it->is_array())
            for (const Json& t : *it)
                if (t.is_string()) tags.push_back(t);
        if (const auto it = c.find("rect"); it != c.end() && it->is_array())
            for (const Json& n : *it)
                if (n.is_number()) rect.push_back(n);
        to["tags"] = std::move(tags);
        to["rect"] = std::move(rect);
        take(to, c, "picture", Kind::Picture);
    });
}

void take_strings(Json& out, const Json& from, const char* key) {
    const auto it = from.find(key);
    if (it == from.end() || !it->is_array()) return;
    Json list = Json::array();
    for (const Json& element : *it)
        if (element.is_string()) list.push_back(element);
    out[key] = std::move(list);
}

void take_as_is(Json& out, const Json& from, const char* key) {
    take_list(out, from, key, [](Json& to, const Json& element) { to = element; });
}

}  // namespace

bool device_picture_name(const std::string& name) {
    if (name.size() < 5 || name.size() > 64 || !name.ends_with(".png") || name.front() == '-') return false;
    return std::all_of(name.begin(), name.end() - 4,
                       [](char c) { return (c >= 'a' && c <= 'z') || (c >= '0' && c <= '9') || c == '-'; });
}

void scrub_device_answer(Json& answer) {
    if (!answer.is_object()) return;
    // "$image" and "image" make the MCP server and the editor's AI read a file and attach it; "estimatedCostUsd" is
    // added to what a run of the AI has spent. Only this computer says any of them.
    for (const char* key : {"$image", "image", "estimatedCostUsd"}) answer.erase(key);
}

Json session_from_device(const Json& sent) {
    if (!sent.is_object()) throw broken_session();
    Json s = Json::object();
    s["format"] = "factoria.playsession/1";
    s["name"] = "";  // the computer names it
    const auto scene = sent.find("scene");
    s["scene"] = scene != sent.end() && scene->is_string() && inside_project(scene->get<std::string>())
                     ? scene->get<std::string>()
                     : std::string();
    for (const char* key : {"durationSec", "frames", "fixedHz"}) take(s, sent, key, Kind::Number);
    if (const auto perf = sent.find("perf"); perf != sent.end() && perf->is_object()) {
        Json p = Json::object();
        for (const char* key : {"frames", "avgMs", "p95Ms", "maxMs", "over16ms", "over33ms"})
            take(p, *perf, key, Kind::Number);
        s["perf"] = std::move(p);
    }
    take_list(s, sent, "spikes", [](Json& to, const Json& k) {
        for (const char* key : {"frame", "ms", "entities"}) take(to, k, key, Kind::Number);
        take(to, k, "renderStats", Kind::Object);
    });
    take_as_is(s, sent, "logs");
    take_list(s, sent, "marks", [](Json& to, const Json& m) {
        for (const char* key : {"n", "frame", "time", "step"}) take(to, m, key, Kind::Number);
        for (const char* key : {"note", "kind"}) take(to, m, key, Kind::Text);
        take(to, m, "screenshot", Kind::Picture);
        take_close_ups(to, m, "closeUps");
    });
    s["source"] = "auto";
    take_list(s, sent, "phases", [](Json& to, const Json& p) {
        for (const char* key : {"name", "kind", "scene"}) take(to, p, key, Kind::Text);
        for (const char* key : {"frame", "time"}) take(to, p, key, Kind::Number);
        take(to, p, "screenshot", Kind::Picture);
        take_close_ups(to, p, "closeUps");
    });
    take(s, sent, "score", Kind::Number);
    for (const char* key : {"ended", "endedWhy"}) take(s, sent, key, Kind::Text);
    take(s, sent, "endScreenshot", Kind::Picture);
    take_close_ups(s, sent, "endCloseUps");
    take_strings(s, sent, "notes");
    take_strings(s, sent, "scriptErrors");
    // `replay` is a command line the editor offers to copy and play.report repeats: a device run has none.
    Json run = Json::object();
    if (const auto it = sent.find("auto"); it != sent.end() && it->is_object())
        for (auto field = it->begin(); field != it->end(); ++field)
            if (field.key() != "replay" && field->is_primitive()) run[field.key()] = *field;
    run["device"] = true;
    s["auto"] = std::move(run);
    if (const auto it = sent.find("dialogueSeen"); it != sent.end() && it->is_object()) {
        Json seen = Json::object();
        for (auto d = it->begin(); d != it->end(); ++d)
            if (inside_project(d.key())) seen[d.key()] = *d;
        s["dialogueSeen"] = std::move(seen);
    }
    for (const char* key : {"profile", "loading"}) take(s, sent, key, Kind::Object);
    s["inputFile"] = "input.json";
    take(s, sent, "inputFrames", Kind::Number);
    clamp_numbers(s);
    return s;
}

}  // namespace fa
