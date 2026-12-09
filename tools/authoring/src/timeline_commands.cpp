// The commands that make, edit and check timeline documents (*.timeline.json, docs/animation/ANIMATION_TIMELINE.md, "Commands"):
// timeline.create, timeline.set, timeline.add_track, timeline.remove_track, timeline.set_track, timeline.set_keys,
// timeline.remove_keys, timeline.move_keys, timeline.add_item, timeline.set_item, timeline.remove_item, timeline.restore and
// timeline.check.
//
// Like the anim.* commands (anim_commands.cpp), every edit reads the file as JSON, changes the document, puts it in canonical order
// (items and keys sorted by time, keys of a track in the order the docs show), checks the result with the game's own parser
// (parse_timeline: the same errors a game would give, with the JSON pointer and the fix) and only then writes it, atomically
// (fs::write_text). A refused edit leaves the file byte for byte as it was. The result of each carries `undo`: the command and
// arguments (timeline.restore with the whole previous document, or null when the file did not exist) that put the file back;
// running it returns its own `undo`, which is the redo.
#include <algorithm>
#include <cmath>
#include <filesystem>
#include <format>
#include <mutex>

#include "authoring_internal.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "fa/scene/timeline.h"

namespace fa {

namespace {

constexpr double kTimeEps = 1e-4;  // two keys closer than this (seconds) are the same time

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

double round_time(double t) { return std::round(t * 1e6) / 1e6; }

// ------------------------------------------------------------------------------------------------------------- the file --

std::string timeline_files_hint() {
    return "Timeline files end in .timeline.json and live in the project, e.g. assets/timelines/trailer.timeline.json.";
}

std::vector<std::string> timeline_files() {
    std::vector<std::string> out;
    for (const std::string& f : fs::list(".", true, ".json"))
        if (ends_with(to_lower(f), ".timeline.json")) out.push_back(f);
    return out;
}

// The path argument, checked to be a timeline file inside the project that the caller may write (resolve_caller_project_path).
std::string need_timeline_path(const Json& a, const char* command) {
    if (!a.contains("path") || !a["path"].is_string() || a["path"].get<std::string>().empty())
        throw CommandError("invalid_argument", "Missing 'path'.",
                           "Pass the timeline file, e.g. \"assets/timelines/trailer.timeline.json\". " +
                               timeline_files_hint());
    const std::string path = resolve_caller_project_path(a["path"].get<std::string>(), command);
    if (!ends_with(to_lower(path), ".timeline.json"))
        throw CommandError("invalid_argument", "'" + path + "' is not a timeline file name.", timeline_files_hint());
    return path;
}

Json read_doc(const std::string& path, bool validate = true) {
    if (!fs::exists(path))
        throw CommandError("not_found",
                           "Timeline file '" + path + "' does not exist. " + did_you_mean(path, timeline_files()),
                           "timeline.create {path, duration} makes a new one.");
    auto text = fs::read_text(path);
    if (!text.ok()) throw CommandError("failed", path + ": " + text.error().message, text.error().hint);
    auto doc = parse_json(*text, path);
    if (!doc.ok())
        throw CommandError(
            "invalid_argument", doc.error().message,
            "Fix the JSON syntax of the file by hand, or rewrite it with timeline.create {overwrite: true}.");
    if (!doc->is_object())
        throw CommandError("invalid_argument", path + ": a timeline file must be a JSON object.",
                           "Rewrite it with timeline.create {overwrite: true}.");
    if (validate) {
        // A file that is not a valid timeline is refused before any edit reads a field of it (a hand-corrupted type would be an
        // exception), with the parser's pointer and fix. Nothing is written.
        std::vector<TimelineIssue> issues;
        auto parsed = parse_timeline(*doc, path, &issues);
        if (!parsed.ok()) {
            Json arr = Json::array();
            for (const TimelineIssue& i : issues)
                if (i.error)
                    arr.push_back(Json::object({{"pointer", i.pointer}, {"message", i.message}, {"fix", i.hint}}));
            throw CommandError("invalid_argument", parsed.error().message,
                               (parsed.error().hint.empty() ? std::string() : parsed.error().hint + " ") +
                                   "Fix the file first (by hand, or timeline.create {overwrite: true}); timeline.check "
                                   "lists every problem.",
                               Json::object({{"issues", arr}}));
        }
    }
    return std::move(*doc);
}

Json copy_known(const Json& src, std::initializer_list<const char*> order) {
    Json out = Json::object();
    for (const char* k : order)
        if (src.contains(k)) out[k] = src[k];
    for (auto it = src.begin(); it != src.end(); ++it)
        if (!out.contains(it.key())) out[it.key()] = *it;
    return out;
}

void sort_by_time(Json& list, const char* key) {
    const bool numeric = std::all_of(list.begin(), list.end(), [&](const Json& e) {
        return e.is_object() && e.contains(key) && e[key].is_number();
    });
    if (numeric)
        std::stable_sort(list.begin(), list.end(),
                         [&](const Json& x, const Json& y) { return x[key].get<double>() < y[key].get<double>(); });
}

// The document in the order the files are written, items and keys sorted by time. Anything unknown stays (at the end) for the
// parser to refuse.
Json canonical(const Json& in) {
    Json out = Json::object();
    for (const char* k : {"$schema", "format", "doc", "duration"})
        if (in.contains(k)) out[k] = in[k];
    if (!out.contains("format")) out["format"] = "factoria.timeline/1";
    Json tracks = Json::array();
    if (in.contains("tracks") && in["tracks"].is_array()) {
        for (const Json& tr : in["tracks"]) {
            if (!tr.is_object()) {
                tracks.push_back(tr);
                continue;
            }
            Json t = copy_known(tr, {"kind", "name", "muted", "entity", "component", "field", "keys", "items"});
            if (t.contains("keys") && t["keys"].is_array()) {
                Json keys = Json::array();
                for (const Json& k : t["keys"])
                    keys.push_back(k.is_object() ? copy_known(k, {"t", "value", "interp", "in", "out"}) : k);
                sort_by_time(keys, "t");
                t["keys"] = std::move(keys);
            }
            if (t.contains("items") && t["items"].is_array()) {
                Json items = Json::array();
                for (const Json& it : t["items"])
                    items.push_back(it.is_object()
                                        ? copy_known(it, {"at",     "duration", "text",  "words",   "style", "position",
                                                          "fadeIn", "fadeOut",  "color", "from",    "to",    "clip",
                                                          "entity", "speed",    "loop",  "sound",   "music", "volume",
                                                          "bus",    "name",     "data",  "command", "args"})
                                        : it);
                sort_by_time(items, "at");
                t["items"] = std::move(items);
            }
            tracks.push_back(std::move(t));
        }
    }
    // A `tracks` that is not an array stays as it is, for the parser to refuse (never replaced by an empty list).
    out["tracks"] = in.contains("tracks") && !in["tracks"].is_array() ? in["tracks"] : std::move(tracks);
    if (in.contains("markers") && in["markers"].is_array()) {
        Json markers = Json::array();
        for (const Json& m : in["markers"]) markers.push_back(m.is_object() ? copy_known(m, {"t", "name"}) : m);
        sort_by_time(markers, "t");
        out["markers"] = std::move(markers);
    }
    for (auto it = in.begin(); it != in.end(); ++it)
        if (!out.contains(it.key())) out[it.key()] = *it;
    return out;
}

Json issues_json(const std::vector<TimelineIssue>& issues, bool errors) {
    Json arr = Json::array();
    for (const TimelineIssue& i : issues)
        if (i.error == errors)
            arr.push_back(Json::object({{"pointer", i.pointer}, {"message", i.message}, {"fix", i.hint}}));
    return arr;
}

// Checks `doc` with the game's parser; throws with every problem when it is not a valid timeline.
void check_doc(const std::string& path, const Json& doc) {
    std::vector<TimelineIssue> issues;
    auto parsed = parse_timeline(doc, path, &issues);
    if (parsed.ok()) return;
    throw CommandError("invalid_argument", parsed.error().message, parsed.error().hint,
                       Json::object({{"issues", issues_json(issues, true)}}));
}

Json undo_of(const std::string& path, const Json& before) {
    return Json::object(
        {{"command", "timeline.restore"}, {"args", Json::object({{"path", path}, {"timeline", before}})}});
}

// Canonical order, validation, write; the result every editing command returns (plus `extra`).
Json commit(const std::string& path, const Json& edited, const Json& before, Json extra = Json::object()) {
    const Json doc = canonical(edited);
    check_doc(path, doc);
    if (auto w = fs::write_text(path, dump_json(doc, JsonFormat{})); !w.ok())
        throw CommandError("failed", path + ": " + w.error().message,
                           w.error().hint.empty() ? "Check that the folder is writable." : w.error().hint);
    clear_timeline_cache();
    Json out = Json::object({{"path", path}, {"duration", doc["duration"]}, {"tracks", doc["tracks"].size()}});
    for (auto it = extra.begin(); it != extra.end(); ++it) out[it.key()] = *it;
    out["undo"] = undo_of(path, before);
    return out;
}

// ------------------------------------------------------------------------------------------------------------- helpers --

double need_time(const Json& j, const char* what) {
    if (!j.is_number() || !std::isfinite(j.get<double>()) || j.get<double>() < 0)
        throw CommandError("invalid_argument",
                           std::string(what) + " must be a number of seconds, 0 or more, got " +
                               describe_json_value(j) + ".",
                           "Seconds from the start of the timeline: 2.5.");
    return j.get<double>();
}

// audio.beats for `music`, kept per (file, its size and time, the options): a dryRun and the snap after it, or two snaps of the
// same song, analyse it once. Only successful answers are kept; the newest few.
CommandResult beats_of(CommandRegistry& commands, const std::string& music, const Json& args, bool& cached) {
    cached = false;
    static std::mutex mutex;
    static std::vector<std::pair<std::string, CommandResult>> cache;
    const std::string file = fs::resolve(music).generic_string();
    // A file written a moment ago may be rewritten with the same size within the clock step of the file system (about 16 ms on
    // Windows): it is analysed again every time until it is a few seconds old.
    const std::int64_t mtime = fs::modified_time(music);
    const std::int64_t nowNs = fs::file_time_ns(std::filesystem::file_time_type::clock::now());
    const bool fresh = mtime < 0 || nowNs - mtime < 3'000'000'000;  // a time in the future counts as fresh too
    const std::string key =
        file + "|" + std::to_string(fs::file_size(music)) + "|" + std::to_string(mtime) + "|" + args.dump();
    {
        std::lock_guard<std::mutex> lock(mutex);
        for (const auto& e : cache)
            if (e.first == key) {
                cached = true;
                return e.second;
            }
    }
    CommandResult r = commands.call("audio.beats", args);
    if (r.ok && !fresh) {
        std::lock_guard<std::mutex> lock(mutex);
        if (cache.size() >= 4) cache.erase(cache.begin());
        cache.emplace_back(key, r);
    }
    return r;
}

// A boolean argument that may be absent or null (= false); anything else that is not a boolean is refused.
bool bool_arg(const Json& a, const char* key) {
    if (!a.contains(key) || a[key].is_null()) return false;
    if (!a[key].is_boolean())
        throw CommandError("invalid_argument",
                           std::string("`") + key + "` must be true or false, got " + describe_json_value(a[key]) + ".",
                           std::string("Pass ") + key + ": true, or leave it out.");
    return a[key].get<bool>();
}

// The time of the first two keys of `track` that are closer than kTimeEps, by sorting the times and comparing neighbours
// (n log n; a track holds up to kTimelineMaxKeys keys). false when every key has a time of its own.
bool first_key_collision(const Json& track, double& at) {
    std::vector<double> times;
    if (track.contains("keys") && track["keys"].is_array()) {
        times.reserve(track["keys"].size());
        for (const Json& k : track["keys"]) times.push_back(k.is_object() ? k.value("t", 0.0) : 0.0);
    }
    std::sort(times.begin(), times.end());
    for (std::size_t i = 1; i < times.size(); ++i)
        if (times[i] - times[i - 1] < kTimeEps) {
            at = times[i - 1];
            return true;
        }
    return false;
}

Json& tracks_of(Json& doc) {
    if (!doc.contains("tracks")) doc["tracks"] = Json::array();
    return doc["tracks"];
}

// The name the parser gives a track: its `name`, else its kind and index.
std::string track_name(const Json& tr, std::size_t index) {
    if (tr.is_object() && tr.contains("name") && tr["name"].is_string()) return tr["name"].get<std::string>();
    return (tr.is_object() ? tr.value("kind", std::string("track")) : std::string("track")) + std::to_string(index);
}

std::vector<std::string> track_names(const Json& doc) {
    std::vector<std::string> out;
    if (doc.contains("tracks") && doc["tracks"].is_array())
        for (std::size_t i = 0; i < doc["tracks"].size(); ++i) out.push_back(track_name(doc["tracks"][i], i));
    return out;
}

// A track without a `name` is called kind + its index, so a track put in front of it or removed before it would rename it and a
// caller that holds "card2" would lose the track. This writes the implicit name of every unnamed track from `from` on into the
// file first (call it BEFORE the insert or erase); returns the names it wrote.
Json pin_implicit_names(Json& tracks, std::size_t from) {
    Json pinned = Json::array();
    for (std::size_t i = from; i < tracks.size(); ++i) {
        Json& tr = tracks[i];
        if (!tr.is_object() || (tr.contains("name") && tr["name"].is_string())) continue;
        tr["name"] = track_name(tr, i);
        pinned.push_back(tr["name"]);
    }
    return pinned;
}

std::string track_list(const Json& doc) {
    std::string out;
    const std::vector<std::string> names = track_names(doc);
    for (std::size_t i = 0; i < names.size(); ++i)
        out += (out.empty() ? "" : "; ") +
               std::format("[{}] {} ({})", i, names[i], doc["tracks"][i].value("kind", std::string("?")));
    return out.empty() ? "The timeline has no tracks yet (timeline.add_track makes one)."
                       : "The timeline's tracks: " + out + ".";
}

// A track chosen by its name or its index in `tracks`.
std::size_t resolve_track(const Json& doc, const Json& a, const char* key = "track") {
    if (!a.contains(key) || a[key].is_null())
        throw CommandError("invalid_argument", std::string("Missing `") + key + "`.",
                           "Name the track (\"titles\") or give its index (0). " + track_list(doc));
    const Json& sel = a[key];
    const std::size_t count = doc.contains("tracks") && doc["tracks"].is_array() ? doc["tracks"].size() : 0;
    if (sel.is_number_integer()) {
        const std::int64_t i = sel.get<std::int64_t>();
        if (i < 0 || std::size_t(i) >= count)
            throw CommandError("not_found", std::format("The track index {} is out of range.", i), track_list(doc));
        return std::size_t(i);
    }
    if (!sel.is_string())
        throw CommandError("invalid_argument",
                           std::string("`") + key + "` must be a track name or index, got " + describe_json_value(sel) +
                               ".",
                           track_list(doc));
    const std::vector<std::string> names = track_names(doc);
    const std::string want = sel.get<std::string>();
    for (std::size_t i = 0; i < names.size(); ++i)
        if (names[i] == want) return i;
    throw CommandError("not_found", "The timeline has no track named '" + want + "'. " + did_you_mean(want, names),
                       track_list(doc));
}

Json& track_ref(Json& doc, std::size_t index) { return doc["tracks"][index]; }

bool is_property(const Json& tr) { return tr.value("kind", std::string()) == "property"; }

void need_property(const Json& tr, const std::string& name, const char* what) {
    if (!is_property(tr))
        throw CommandError(
            "invalid_argument",
            std::format("The track '{}' is a {} track, and {} only works on property tracks.", name,
                        tr.value("kind", std::string("?")), what),
            "Property tracks have keys. The other kinds have items: timeline.add_item, timeline.set_item, "
            "timeline.remove_item.");
}

void need_items(const Json& tr, const std::string& name, const char* what) {
    if (is_property(tr))
        throw CommandError(
            "invalid_argument",
            std::format("The track '{}' is a property track, and {} only works on tracks with items.", name, what),
            "A property track has keys: timeline.set_keys, timeline.remove_keys, timeline.move_keys.");
}

// Raises the duration to `needed` when `extend`, else refuses.
void fit_duration(Json& doc, double needed, bool extend, const char* what) {
    const double duration = doc.value("duration", 0.0);
    if (needed <= duration + 1e-6) return;
    if (!extend)
        throw CommandError(
            "invalid_argument",
            std::format("{} reaches {} s, past the timeline's duration {} s.", what, round_time(needed), duration),
            std::format("Pass extendDuration: true to raise the duration to {}, or timeline.set {{duration}} "
                        "first, or use an earlier time.",
                        round_time(needed)));
    doc["duration"] = round_time(needed);
}

int find_key(const Json& track, double t) {
    if (!track.contains("keys") || !track["keys"].is_array()) return -1;
    for (std::size_t i = 0; i < track["keys"].size(); ++i)
        if (std::fabs(track["keys"][i].value("t", -1.0) - t) < kTimeEps) return int(i);
    return -1;
}

std::string times_of(const Json& track) {
    std::string out;
    if (track.contains("keys") && track["keys"].is_array())
        for (const Json& k : track["keys"]) out += (out.empty() ? "" : ", ") + std::format("{}", k.value("t", 0.0));
    return out.empty() ? "(none)" : out;
}

// `keys` argument: [{t, value, interp?, in?, out?}], each checked for shape (the parser checks the values).
std::vector<Json> read_key_args(const Json& a, const char* key = "keys") {
    if (!a.contains(key) || !a[key].is_array() || a[key].empty())
        throw CommandError("invalid_argument", std::string("'") + key + "' must be a non-empty array of keys.",
                           "Example: [{\"t\": 0, \"value\": 0}, {\"t\": 4, \"value\": 30, \"interp\": \"quadOut\"}].");
    std::vector<Json> out;
    for (std::size_t i = 0; i < a[key].size(); ++i) {
        const Json& k = a[key][i];
        const std::string where = std::format("{}[{}]", key, i);
        if (!k.is_object())
            throw CommandError("invalid_argument",
                               where + " must be an object {t, value, interp?, in?, out?}, got " +
                                   describe_json_value(k) + ".",
                               "Example: {\"t\": 0.25, \"value\": 10}.");
        for (auto it = k.begin(); it != k.end(); ++it)
            if (it.key() != "t" && it.key() != "value" && it.key() != "interp" && it.key() != "in" && it.key() != "out")
                throw CommandError(
                    "invalid_argument",
                    where + ": unknown key '" + it.key() + "'. " +
                        did_you_mean(it.key(), std::vector<std::string>{"t", "value", "interp", "in", "out"}),
                    "A key is {t, value, interp?, in?, out?}.");
        if (!k.contains("t"))
            throw CommandError("invalid_argument", where + " needs `t` (seconds).",
                               "Example: {\"t\": 0.25, \"value\": 10}.");
        if (!k.contains("value"))
            throw CommandError(
                "invalid_argument", where + " needs `value`.",
                "The value has the type of the field: a number, [x, y, z], [r, g, b, a], a bool, an enum name "
                "or an asset path.");
        Json copy = k;
        copy["t"] = round_time(need_time(k["t"], (where + ".t").c_str()));
        out.push_back(std::move(copy));
    }
    return out;
}

// The end of an item that has a length, else its start (what must fit in the duration).
double item_end(const Json& item) {
    const double at = item.value("at", 0.0);
    const double d = item.contains("duration") && item["duration"].is_number() ? item["duration"].get<double>() : 0.0;
    return at + d;
}

// The index at which an item starting at `at` goes so the items stay sorted (after the ones that start at the same time).
std::size_t insert_position(const Json& items, double at) {
    std::size_t i = 0;
    while (i < items.size() && items[i].is_object() && items[i].value("at", 0.0) <= at) ++i;
    return i;
}

Json need_item_object(const Json& a, const char* key) {
    if (!a.contains(key) || !a[key].is_object())
        throw CommandError(
            "invalid_argument",
            std::string("`") + key + "` must be an object, got " +
                (a.contains(key) ? describe_json_value(a[key]) : std::string("nothing")) + ".",
            "Example: {\"at\": 2, \"duration\": 3, \"text\": \"Coming 2027\"} (the keys depend on the track's kind).");
    if (!a[key].contains("at"))
        throw CommandError("invalid_argument", std::string("`") + key + "` needs `at`, its time in seconds.",
                           "Example: {\"at\": 2, ...}.");
    need_time(a[key]["at"], "at");
    return a[key];
}

std::size_t need_item_index(const Json& track, const std::string& name, const Json& a) {
    const std::size_t count = track.contains("items") && track["items"].is_array() ? track["items"].size() : 0;
    if (!a.contains("item") || !a["item"].is_number_integer())
        throw CommandError(
            "invalid_argument", "`item` must be the index of the item in the track's `items`.",
            std::format("The track '{}' has {} item(s): indexes 0 to {}.", name, count, count ? count - 1 : 0));
    const std::int64_t i = a["item"].get<std::int64_t>();
    if (i < 0 || std::size_t(i) >= count)
        throw CommandError("not_found", std::format("The track '{}' has no item {}.", name, i),
                           count ? std::format("Its items are 0 to {} (sorted by `at`).", count - 1)
                                 : "It has no items yet: timeline.add_item adds one.");
    return std::size_t(i);
}

const char* kTrackArg =
    R"({"description":"The track: its name (\"titles\") or its index in `tracks` (0). timeline.check and the file show them."})";

}  // namespace

void register_timeline_authoring_commands(Engine& engine, Engine::Impl& I) {
    (void)engine;
    const char* kPathArg =
        R"({"type":"string","x-fa-path":"write","description":"The timeline file (.timeline.json), inside the project (absolute paths need writeAnywhere)."})";
    auto schema = [&](const std::string& props, const char* required) {
        Json s = parse_schema(
            (std::string(R"({"type":"object","required":[)") + required + R"(],"properties":{)" + props + "}}")
                .c_str());
        s["properties"]["path"] = parse_schema(kPathArg);
        return s;
    };
    auto with_track = [&](Json s) {
        s["properties"]["track"] = parse_schema(kTrackArg);
        return s;
    };

    I.commands.add(
        {"timeline.create", "Write a new timeline file (*.timeline.json).",
         "Creates the file with `duration` seconds and optionally its `tracks`, `markers` and `doc`, in the format of "
         "docs/animation/ANIMATION_TIMELINE.md (schemas/timeline.schema.json). Everything is checked with the game's "
         "own parser and nothing is written if it is wrong (errors name the JSON pointer and the fix). It refuses "
         "to replace a file unless `overwrite` is true. Result: {path, duration, tracks, undo} where `undo` is "
         "{command, args} that puts the file back (or deletes the new file); run it with timeline.restore. Then "
         "add tracks with timeline.add_track. Example: timeline.create "
         "{\"path\":\"assets/timelines/trailer.timeline.json\",\"duration\":30}",
         schema(
             R"("duration":{"type":"number","exclusiveMinimum":0,"maximum":3600,"description":"Length of the timeline in seconds."},
               "doc":{"type":"string","description":"What the timeline is and where the game plays it."},
               "tracks":{"type":"array","description":"Tracks as in the file format; none = an empty timeline to fill with timeline.add_track."},
               "markers":{"type":"array","description":"Named moments [{t, name}]."},
               "overwrite":{"type":"boolean","default":false,"description":"Replace the file if it exists."})",
             R"("path","duration")"),
         false, "anim"},
        [](const Json& a) {
            const std::string path = need_timeline_path(a, "timeline.create");
            Json before = nullptr;
            if (fs::exists(path)) {
                if (!a.value("overwrite", false))
                    throw CommandError("invalid_argument", "'" + path + "' already exists.",
                                       "Edit it with timeline.add_track and the other timeline.* commands, or pass "
                                       "overwrite: true to replace it.");
                // An unreadable or invalid old file is what overwrite is for: undo then deletes the new file.
                try {
                    before = read_doc(path, false);
                } catch (const CommandError&) {
                    before = nullptr;
                }
            }
            Json doc = Json::object({{"format", "factoria.timeline/1"}});
            if (a.contains("doc")) doc["doc"] = a["doc"];
            if (a.contains("duration"))
                doc["duration"] =
                    a["duration"].is_number() ? Json(round_time(a["duration"].get<double>())) : a["duration"];
            doc["tracks"] = a.contains("tracks") ? a["tracks"] : Json::array();
            if (a.contains("markers")) doc["markers"] = a["markers"];
            return commit(path, doc, before);
        });

    I.commands.add(
        {"timeline.set", "Set the duration, description or markers of a timeline.",
         "Give any of `duration` (seconds), `doc` and `markers` (the WHOLE list of {t, name}, replacing the old one). "
         "A duration shorter than the last key, item, card or fade is refused with the pointer of the one that no "
         "longer fits (move it with timeline.move_keys / timeline.set_item first). Result: {path, duration, tracks, "
         "undo}. Example: timeline.set {\"path\":\"assets/timelines/trailer.timeline.json\",\"duration\":45,"
         "\"markers\":[{\"t\":12,\"name\":\"drop\"}]}",
         schema(
             R"("duration":{"type":"number","exclusiveMinimum":0,"maximum":3600,"description":"Length of the timeline in seconds."},
               "doc":{"type":"string","description":"What the timeline is."},
               "markers":{"type":"array","description":"The whole list of markers [{t, name}]."})",
             R"("path")"),
         false, "anim"},
        [](const Json& a) {
            const std::string path = need_timeline_path(a, "timeline.set");
            Json before = read_doc(path);
            Json doc = before;
            if (!a.contains("duration") && !a.contains("doc") && !a.contains("markers"))
                throw CommandError("invalid_argument", "Nothing to change.",
                                   "Pass `duration`, `doc` and/or `markers`.");
            if (a.contains("duration")) {
                if (!a["duration"].is_number())
                    throw CommandError("invalid_argument",
                                       "duration must be a number of seconds, got " +
                                           describe_json_value(a["duration"]) + ".",
                                       "Example: \"duration\": 30.");
                doc["duration"] = round_time(a["duration"].get<double>());
            }
            if (a.contains("doc")) doc["doc"] = a["doc"];
            if (a.contains("markers")) doc["markers"] = a["markers"];
            return commit(path, doc, before);
        });

    I.commands.add(
        {"timeline.add_track",
         "Add a track to a timeline: a property track (keys) or a track of items (cards, fades, sounds...).",
         "`kind` is property, animation, card, fade, sound, music, event or command. A property track animates ONE "
         "field: "
         "give `entity` (an entity id, or names below the entity with the Timeline joined with '/'; \"\" or none = the "
         "Timeline's own "
         "entity), `component`, `field` (\"position\", \"rotation.z\", \"orthoSize\") and `keys` [{t, value, "
         "interp?}]; a camera move "
         "is a property track on the camera entity. The other kinds take `items` (see timeline.add_item for the keys "
         "of each kind) "
         "and an `entity` only for animation tracks. `name` must be unique (default: the kind and its index, "
         "\"card2\"). The track "
         "goes at the end, or at `index`; the unnamed tracks that move up keep the name they had (it is written into "
         "the file and listed in `pinnedNames`), and an unnamed new track whose kind + index is such a name gets the "
         "first free kind + number. Result: {path, track (index), name, pinnedNames, undo}. Example: "
         "timeline.add_track "
         "{\"path\":\"assets/timelines/"
         "trailer.timeline.json\",\"kind\":\"card\",\"name\":\"titles\",\"items\":[{\"at\":2,"
         "\"duration\":4,\"text\":\"Coming 2027\",\"fadeIn\":1,\"fadeOut\":1}]}",
         schema(
             R"("kind":{"type":"string","enum":["property","animation","card","fade","sound","music","event","command"],"description":"What the track holds."},
               "name":{"type":"string","minLength":1,"maxLength":64,"description":"Unique name; commands and the editor find the track by it."},
               "muted":{"type":"boolean","description":"A muted track does nothing and stays in the file."},
               "entity":{"type":"string","description":"property, animation: the entity (id, or names joined with '/' below the entity with the Timeline; \"\" = the Timeline's own)."},
               "component":{"type":"string","description":"property: the reflected component, e.g. Transform or Camera."},
               "field":{"type":"string","description":"property: the field with an optional channel: \"position\", \"rotation.z\", \"color.a\"."},
               "keys":{"type":"array","description":"property: [{t, value, interp?, in?, out?}]."},
               "items":{"type":"array","description":"every other kind: the items [{at, ...}]; see timeline.add_item."},
               "index":{"type":"integer","minimum":0,"description":"Where to put the track among the others (default: the end). Track order is the stacking order of fades."},
               "extendDuration":{"type":"boolean","default":false,"description":"Raise the duration to fit the keys and items."})",
             R"("path","kind")"),
         false, "anim"},
        [](const Json& a) {
            const std::string path = need_timeline_path(a, "timeline.add_track");
            Json before = read_doc(path);
            Json doc = before;
            TimelineTrackKind kind;
            const std::string kindName =
                a.contains("kind") && a["kind"].is_string() ? a["kind"].get<std::string>() : std::string();
            if (!timeline_track_kind_from_name(kindName, kind)) {
                std::vector<std::string> kinds;
                for (int k = 0; k <= int(TimelineTrackKind::Command); ++k)
                    kinds.push_back(timeline_track_kind_name(TimelineTrackKind(k)));
                throw CommandError("invalid_argument",
                                   "Unknown track kind '" + kindName + "'. " + did_you_mean(kindName, kinds),
                                   "kind is one of: " + join(kinds, ", ") + ".");
            }
            Json tr = Json::object({{"kind", kindName}});
            for (const char* k : {"name", "muted", "entity", "component", "field", "keys", "items"})
                if (a.contains(k)) tr[k] = a[k];
            const bool extend = a.value("extendDuration", false);
            if (tr.contains("keys") && tr["keys"].is_array()) {
                const std::vector<Json> keys = read_key_args(tr);
                Json list = Json::array();
                for (const Json& k : keys) {
                    fit_duration(doc, k["t"].get<double>(), extend, "A key");
                    list.push_back(k);
                }
                tr["keys"] = list;
            }
            if (tr.contains("items") && tr["items"].is_array())
                for (const Json& it : tr["items"])
                    if (it.is_object() && it.contains("at") && it["at"].is_number())
                        fit_duration(doc, item_end(it), extend, "An item");
            Json& tracks = tracks_of(doc);
            if (!tracks.is_array())
                throw CommandError("invalid_argument", "The file's `tracks` is not an array.",
                                   "Rewrite it with timeline.create {overwrite: true}.");
            std::size_t index = tracks.size();
            if (a.contains("index")) {
                if (!a["index"].is_number_integer() || a["index"].get<std::int64_t>() < 0 ||
                    std::size_t(a["index"].get<std::int64_t>()) > tracks.size())
                    throw CommandError(
                        "invalid_argument",
                        "`index` must be a whole number from 0 to " + std::to_string(tracks.size()) + ".",
                        "The track goes before the one now at that index; the number of tracks puts it last.");
                index = std::size_t(a["index"].get<std::int64_t>());
            }
            // The tracks that move up keep their names (written into the file); the new one takes the name of the index it
            // lands on, or, when a kept name is already that, the first free kind + number.
            Json pinned = pin_implicit_names(tracks, index);
            if (!tr.contains("name") || !tr["name"].is_string()) {
                const std::vector<std::string> used = track_names(doc);
                std::string name = track_name(tr, index);
                for (std::size_t n = tracks.size(); std::find(used.begin(), used.end(), name) != used.end(); ++n)
                    name = kindName + std::to_string(n);
                if (name != track_name(tr, index)) tr["name"] = name;
            }
            tracks.insert(tracks.begin() + std::ptrdiff_t(index), tr);
            return commit(path, doc, before,
                          Json::object({{"track", index}, {"name", track_name(tr, index)}, {"pinnedNames", pinned}}));
        });

    I.commands.add({"timeline.remove_track", "Remove a whole track (all its keys or items) from a timeline.",
                    "`track` is the track's name or index. The unnamed tracks after it keep the name they had (kind + "
                    "old index): it is "
                    "written into the file and listed in `pinnedNames`. Result: {path, removed (the track as it was), "
                    "pinnedNames, undo}. Example: "
                    "timeline.remove_track {\"path\":\"assets/timelines/trailer.timeline.json\",\"track\":\"titles\"}",
                    with_track(schema("", R"("path","track")")), false, "anim"},
                   [](const Json& a) {
                       const std::string path = need_timeline_path(a, "timeline.remove_track");
                       Json before = read_doc(path);
                       Json doc = before;
                       const std::size_t i = resolve_track(doc, a);
                       Json removed = doc["tracks"][i];
                       Json pinned =
                           pin_implicit_names(doc["tracks"], i + 1);  // the tracks after it keep the names they had
                       doc["tracks"].erase(doc["tracks"].begin() + std::ptrdiff_t(i));
                       return commit(path, doc, before, Json::object({{"removed", removed}, {"pinnedNames", pinned}}));
                   });

    I.commands.add(
        {"timeline.set_track", "Rename, mute, unmute or re-aim a track.",
         "Give any of `name` (must stay unique), `muted`, `entity` (property and animation tracks; \"\" = the "
         "Timeline's own entity), "
         "`component` and `field` (property tracks: the keys stay, so the new field must take their values). Result: "
         "{path, track, "
         "name, undo}. Example: timeline.set_track "
         "{\"path\":\"assets/timelines/trailer.timeline.json\",\"track\":\"titles\","
         "\"muted\":true}",
         with_track(schema(R"("name":{"type":"string","minLength":1,"maxLength":64,"description":"The new name."},
               "muted":{"type":"boolean","description":"true: the track does nothing but stays in the file."},
               "entity":{"type":"string","description":"property, animation: the entity; \"\" = the Timeline's own."},
               "component":{"type":"string","description":"property: the component."},
               "field":{"type":"string","description":"property: the field."})",
                           R"("path","track")")),
         false, "anim"},
        [](const Json& a) {
            const std::string path = need_timeline_path(a, "timeline.set_track");
            Json before = read_doc(path);
            Json doc = before;
            const std::size_t i = resolve_track(doc, a);
            Json& tr = track_ref(doc, i);
            bool any = false;
            for (const char* k : {"name", "muted", "entity", "component", "field"}) {
                if (!a.contains(k)) continue;
                any = true;
                if (std::string(k) == "entity" && a[k].is_string() && a[k].get<std::string>().empty())
                    tr.erase("entity");
                else
                    tr[k] = a[k];
            }
            if (!any)
                throw CommandError("invalid_argument", "Nothing to change.",
                                   "Pass `name`, `muted`, `entity`, `component` and/or `field`.");
            return commit(path, doc, before, Json::object({{"track", i}, {"name", track_name(doc["tracks"][i], i)}}));
        });

    I.commands.add(
        {"timeline.set_keys", "Add or replace keys of a property track.",
         "Each key is {t, value, interp?, in?, out?}: a key at an existing time REPLACES that key, any other time adds "
         "one; the keys "
         "stay sorted. Numbers, vectors, colours and angles interpolate (`interp`: linear, step, bezier with in/out "
         "tangents, or an "
         "easing such as quadOut); bool, int, enum, asset and rect fields only step. A key past the duration is "
         "refused unless "
         "`extendDuration` is true. The track must exist (timeline.add_track) and be a property track. Result: {path, "
         "track, added, "
         "replaced, undo}. Example: timeline.set_keys "
         "{\"path\":\"assets/timelines/trailer.timeline.json\",\"track\":\"camera\","
         "\"keys\":[{\"t\":0,\"value\":[0,0,10]},{\"t\":10,\"value\":[20,0,10],\"interp\":\"quadOut\"}]}",
         with_track(schema(
             R"("keys":{"type":"array","minItems":1,"items":{"type":"object","required":["t","value"],"properties":{
                   "t":{"type":"number","minimum":0,"description":"Seconds from the start of the timeline."},
                   "value":{"description":"The value at t, shaped like the field."},
                   "interp":{"type":"string","description":"linear (default), step, bezier, or an easing (quadOut, backInOut...)."},
                   "in":{"description":"bezier: slope arriving at this key, field units per second."},
                   "out":{"description":"bezier: slope leaving this key."}}}},
               "extendDuration":{"type":"boolean","default":false,"description":"Raise the timeline's duration when a key is later than it."})",
             R"("path","track","keys")")),
         false, "anim"},
        [](const Json& a) {
            const std::string path = need_timeline_path(a, "timeline.set_keys");
            Json before = read_doc(path);
            Json doc = before;
            const std::size_t i = resolve_track(doc, a);
            Json& tr = track_ref(doc, i);
            need_property(tr, track_name(tr, i), "keys");
            const std::vector<Json> keys = read_key_args(a);
            const bool extend = a.value("extendDuration", false);
            for (const Json& k : keys) fit_duration(doc, k["t"].get<double>(), extend, "A key");
            if (!tr.contains("keys") || !tr["keys"].is_array()) tr["keys"] = Json::array();
            int added = 0, replaced = 0;
            for (const Json& k : keys) {
                const int at = find_key(tr, k["t"].get<double>());
                if (at >= 0) {
                    tr["keys"][std::size_t(at)] = k;
                    ++replaced;
                } else {
                    tr["keys"].push_back(k);
                    ++added;
                }
            }
            return commit(path, doc, before, Json::object({{"track", i}, {"added", added}, {"replaced", replaced}}));
        });

    I.commands.add(
        {"timeline.remove_keys", "Remove keys of a property track by time.",
         "`times` lists the times of the keys to remove (a key within 0.0001 s counts); a time with no key is refused "
         "and the "
         "keys that exist are listed. A property track must keep at least one key: remove the track instead. Result: "
         "{path, track, "
         "removed, undo}. Example: timeline.remove_keys "
         "{\"path\":\"assets/timelines/trailer.timeline.json\",\"track\":\"camera\","
         "\"times\":[5]}",
         with_track(schema(
             R"("times":{"type":"array","minItems":1,"items":{"type":"number","minimum":0},"description":"Times (seconds) of the keys to remove."})",
             R"("path","track","times")")),
         false, "anim"},
        [](const Json& a) {
            const std::string path = need_timeline_path(a, "timeline.remove_keys");
            Json before = read_doc(path);
            Json doc = before;
            const std::size_t i = resolve_track(doc, a);
            Json& tr = track_ref(doc, i);
            const std::string name = track_name(tr, i);
            need_property(tr, name, "keys");
            if (!a.contains("times") || !a["times"].is_array() || a["times"].empty())
                throw CommandError("invalid_argument", "`times` must be a non-empty array of seconds.",
                                   "Example: \"times\": [2, 4.5]. The track's keys are at: " + times_of(tr) + ".");
            int removed = 0;
            for (const Json& t : a["times"]) {
                const double time = need_time(t, "times[]");
                const int at = find_key(tr, time);
                if (at < 0)
                    throw CommandError("not_found", std::format("The track '{}' has no key at t={}.", name, time),
                                       "Its keys are at: " + times_of(tr) + ".");
                tr["keys"].erase(tr["keys"].begin() + at);
                ++removed;
            }
            return commit(path, doc, before, Json::object({{"track", i}, {"removed", removed}}));
        });

    I.commands.add(
        {"timeline.move_keys", "Move and scale a selection of keys of a property track in time.",
         "`times` selects keys by their time (default: every key). Each selected key goes to `pivot + (t - pivot) * "
         "scale + offset` "
         "(scale first, about `pivot`; the default pivot is the earliest selected key, scale 1, offset 0). Keys that "
         "are not "
         "selected stay. Refused (nothing written) when a key would land on another key, before 0 or after the "
         "duration (unless "
         "`extendDuration`). Result: {path, track, moved, keys: [{from, to}], undo}. Example: timeline.move_keys "
         "{\"path\":\"assets/timelines/trailer.timeline.json\",\"track\":\"camera\",\"offset\":2}",
         with_track(schema(
             R"("times":{"type":"array","items":{"type":"number","minimum":0},"description":"Times of the keys to move (default: all of the track)."},
               "offset":{"type":"number","default":0,"description":"Seconds added after scaling (negative moves earlier)."},
               "scale":{"type":"number","exclusiveMinimum":0,"default":1,"description":"Time scale about the pivot: 2 doubles the spacing, 0.5 halves it."},
               "pivot":{"type":"number","minimum":0,"description":"Seconds the scale is about (default: the earliest selected key)."},
               "extendDuration":{"type":"boolean","default":false,"description":"Raise the duration when a key moves past it."})",
             R"("path","track")")),
         false, "anim"},
        [](const Json& a) {
            const std::string path = need_timeline_path(a, "timeline.move_keys");
            Json before = read_doc(path);
            Json doc = before;
            const std::size_t i = resolve_track(doc, a);
            Json& tr = track_ref(doc, i);
            const std::string name = track_name(tr, i);
            need_property(tr, name, "keys");
            const double offset = a.value("offset", 0.0), scale = a.value("scale", 1.0);
            if (!(scale > 0) || !std::isfinite(scale) || !std::isfinite(offset))
                throw CommandError("invalid_argument", "scale must be above 0 and offset a number.",
                                   "Use scale 2 to slow the selection down, 0.5 to speed it up.");
            if (offset == 0.0 && scale == 1.0)
                throw CommandError("invalid_argument", "Nothing to move.", "Pass `offset` (seconds) and/or `scale`.");
            std::vector<std::size_t> picked;
            if (a.contains("times")) {
                if (!a["times"].is_array() || a["times"].empty())
                    throw CommandError("invalid_argument", "`times` must be a non-empty array of seconds.",
                                       "Leave it out to move every key. The track's keys are at: " + times_of(tr) +
                                           ".");
                for (const Json& t : a["times"]) {
                    const double time = need_time(t, "times[]");
                    const int at = find_key(tr, time);
                    if (at < 0)
                        throw CommandError("not_found", std::format("The track '{}' has no key at t={}.", name, time),
                                           "Its keys are at: " + times_of(tr) + ".");
                    picked.push_back(std::size_t(at));
                }
            } else if (tr.contains("keys") && tr["keys"].is_array()) {
                for (std::size_t k = 0; k < tr["keys"].size(); ++k) picked.push_back(k);
            }
            if (picked.empty())
                throw CommandError("invalid_argument", "The track has no keys to move.",
                                   "Add some with timeline.set_keys.");
            double pivot = 1e300;
            for (std::size_t k : picked) pivot = std::min(pivot, tr["keys"][k].value("t", 0.0));
            if (a.contains("pivot")) pivot = need_time(a["pivot"], "pivot");
            Json moves = Json::array();
            std::vector<double> landed;
            for (std::size_t k : picked) {
                const double from = tr["keys"][k].value("t", 0.0);
                const double to = round_time(pivot + (from - pivot) * scale + offset);
                if (to < 0)
                    throw CommandError("invalid_argument",
                                       std::format("The key at t={} would move to {}, before the start.", from, to),
                                       "Use a smaller negative offset.");
                fit_duration(doc, to, a.value("extendDuration", false), "A moved key");
                landed.push_back(to);
                moves.push_back(Json::object({{"from", from}, {"to", to}}));
            }
            for (std::size_t n = 0; n < picked.size(); ++n) tr["keys"][picked[n]]["t"] = landed[n];
            if (double meet = 0; first_key_collision(tr, meet))
                throw CommandError("invalid_argument", std::format("Two keys would land on t={}.", meet),
                                   "Move by another offset, or move the keys they would meet first.");
            return commit(path, doc, before, Json::object({{"track", i}, {"moved", picked.size()}, {"keys", moves}}));
        });

    I.commands.add(
        {"timeline.add_item",
         "Add an item to a track that has items (card, fade, sound, music, event, command, animation).",
         "`item` is {at, ...} with the keys of the track's kind: card {at, duration, text | words, style?, position?, "
         "fadeIn?, fadeOut?}; "
         "fade {at, duration, color?, from?, to?}; sound {at, sound, volume?, bus?}; music {at, music, volume?, "
         "fadeIn?, fadeOut?, "
         "duration?}; event {at, name, data?}; command {at, command, args?} (a command from the allowed list: "
         "feel.shake, feel.fade, "
         "vfx.play, ui.caption, ...); animation {at, clip, entity?, speed?, loop?}. The items stay sorted by `at`; "
         "fades and music of "
         "one track may not overlap (use a second track). An item that ends after the duration is refused unless "
         "`extendDuration`. "
         "Result: {path, track, item (its index after sorting), undo}. Example: timeline.add_item "
         "{\"path\":\"assets/timelines/trailer.timeline.json\",\"track\":\"titles\",\"item\":{\"at\":8,\"duration\":3,"
         "\"text\":\"Find the light\"}}",
         with_track(
             schema(R"("item":{"type":"object","description":"The item: {at, ...} with the keys of the track's kind."},
               "extendDuration":{"type":"boolean","default":false,"description":"Raise the duration when the item ends after it."})",
                    R"("path","track","item")")),
         false, "anim"},
        [](const Json& a) {
            const std::string path = need_timeline_path(a, "timeline.add_item");
            Json before = read_doc(path);
            Json doc = before;
            const std::size_t i = resolve_track(doc, a);
            Json& tr = track_ref(doc, i);
            need_items(tr, track_name(tr, i), "items");
            Json item = need_item_object(a, "item");
            item["at"] = round_time(item["at"].get<double>());
            fit_duration(doc, item_end(item), a.value("extendDuration", false), "The item");
            if (!tr.contains("items") || !tr["items"].is_array()) tr["items"] = Json::array();
            const std::size_t at = insert_position(tr["items"], item["at"].get<double>());
            tr["items"].insert(tr["items"].begin() + std::ptrdiff_t(at), item);
            return commit(path, doc, before, Json::object({{"track", i}, {"item", at}}));
        });

    I.commands.add(
        {"timeline.set_item", "Change keys of an item (move it, change its text, volume, fade...).",
         "`item` is its index in the track's `items` (sorted by `at`), `set` the keys to change: a value replaces the "
         "key, null removes "
         "it (back to its default). Changing `at` moves the item and re-sorts the track, so the result says its new "
         "index. The "
         "result is checked like the whole file: refused with the pointer when it would be invalid. Result: {path, "
         "track, item (the "
         "new index), undo}. Example: timeline.set_item "
         "{\"path\":\"assets/timelines/trailer.timeline.json\",\"track\":\"titles\","
         "\"item\":0,\"set\":{\"at\":3,\"text\":\"Coming soon\"}}",
         with_track(
             schema(R"("item":{"type":"integer","minimum":0,"description":"Index of the item in the track's items."},
               "set":{"type":"object","description":"Keys to change; null removes a key."},
               "extendDuration":{"type":"boolean","default":false,"description":"Raise the duration when the item ends after it."})",
                    R"("path","track","item","set")")),
         false, "anim"},
        [](const Json& a) {
            const std::string path = need_timeline_path(a, "timeline.set_item");
            Json before = read_doc(path);
            Json doc = canonical(before);  // `item` indexes the SORTED items, whatever order a hand-written file has
            const std::size_t i = resolve_track(doc, a);
            Json& tr = track_ref(doc, i);
            const std::string name = track_name(tr, i);
            need_items(tr, name, "items");
            const std::size_t index = need_item_index(tr, name, a);
            if (!a.contains("set") || !a["set"].is_object() || a["set"].empty())
                throw CommandError("invalid_argument", "`set` must be an object with at least one key.",
                                   "Example: \"set\": {\"at\": 3, \"volume\": 0.5}; null removes a key.");
            Json item = tr["items"][index];
            for (auto it = a["set"].begin(); it != a["set"].end(); ++it) {
                if (it.value().is_null())
                    item.erase(it.key());
                else
                    item[it.key()] = *it;
            }
            if (!item.contains("at"))
                throw CommandError("invalid_argument", "An item needs `at`.", "Set a time instead of removing it.");
            need_time(item["at"], "at");
            item["at"] = round_time(item["at"].get<double>());
            fit_duration(doc, item_end(item), a.value("extendDuration", false), "The item");
            std::size_t at = index;
            if (std::fabs(item["at"].get<double>() - tr["items"][index].value("at", 0.0)) < kTimeEps) {
                // Same time: the item stays where it is, so items that start together keep their order (which is the order
                // they fire in) and the caller's index stays valid.
                item["at"] = tr["items"][index]["at"];
                tr["items"][index] = item;
            } else {
                tr["items"].erase(tr["items"].begin() + std::ptrdiff_t(index));
                at = insert_position(tr["items"], item["at"].get<double>());
                tr["items"].insert(tr["items"].begin() + std::ptrdiff_t(at), item);
            }
            return commit(path, doc, before, Json::object({{"track", i}, {"item", at}}));
        });

    I.commands.add(
        {"timeline.remove_item", "Remove an item from a track.",
         "`item` is its index in the track's `items` (sorted by `at`). Result: {path, track, removed (the item as it "
         "was), "
         "undo}. Example: timeline.remove_item "
         "{\"path\":\"assets/timelines/trailer.timeline.json\",\"track\":\"titles\","
         "\"item\":1}",
         with_track(
             schema(R"("item":{"type":"integer","minimum":0,"description":"Index of the item in the track's items."})",
                    R"("path","track","item")")),
         false, "anim"},
        [](const Json& a) {
            const std::string path = need_timeline_path(a, "timeline.remove_item");
            Json before = read_doc(path);
            Json doc = canonical(before);  // `item` indexes the SORTED items, whatever order a hand-written file has
            const std::size_t i = resolve_track(doc, a);
            Json& tr = track_ref(doc, i);
            const std::string name = track_name(tr, i);
            need_items(tr, name, "items");
            const std::size_t index = need_item_index(tr, name, a);
            Json removed = tr["items"][index];
            tr["items"].erase(tr["items"].begin() + std::ptrdiff_t(index));
            return commit(path, doc, before, Json::object({{"track", i}, {"removed", removed}}));
        });

    I.commands.add(
        {"timeline.restore",
         "Put a timeline file back to a whole document, or delete it: the undo and redo of the timeline.* edits.",
         "Every editing command returns `undo` = {command: \"timeline.restore\", args: {path, timeline}}; calling it "
         "writes "
         "`timeline` (the whole previous document, checked like any timeline) or, when `timeline` is null, deletes the "
         "file "
         "(the undo of timeline.create). Its own result carries the `undo` that goes forward again (redo). Example: "
         "timeline.restore {\"path\":\"assets/timelines/trailer.timeline.json\",\"timeline\":null}",
         schema(
             R"("timeline":{"type":["object","null"],"description":"The whole timeline document to write, or null to delete the file."})",
             R"("path","timeline")"),
         false, "anim"},
        [](const Json& a) {
            const std::string path = need_timeline_path(a, "timeline.restore");
            if (!a.contains("timeline"))
                throw CommandError("invalid_argument", "Missing `timeline`.",
                                   "Pass the document to write, or null to delete the file.");
            Json before = nullptr;
            if (fs::exists(path)) {
                auto text = fs::read_text(path);
                auto parsed = text.ok() ? parse_json(*text, path) : Result<Json>(text.error());
                before = parsed.ok() ? *parsed : Json(nullptr);
            }
            if (a["timeline"].is_null()) {
                if (!fs::exists(path))
                    throw CommandError("not_found", "'" + path + "' does not exist, so there is nothing to delete.",
                                       "Nothing to undo here.");
                std::error_code ec;
                fs::remove_file(fs::resolve(path), ec);
                if (ec)
                    throw CommandError("failed", path + ": " + ec.message(),
                                       "Check that the file is not open elsewhere.");
                clear_timeline_cache();
                return Json::object({{"path", path}, {"deleted", true}, {"undo", undo_of(path, before)}});
            }
            return commit(path, a["timeline"], before);
        });

    I.commands.add(
        {"timeline.snap", "Move cuts, keys and markers onto the beats, bars, half beats or markers of the music.",
         "Moves the start (`at`) of the items, the time of the property keys and the markers to the nearest point of a "
         "grid, keeping every duration. `to` is \"beat\", \"bar\" (the first beat of each bar), \"half\" (every beat "
         "and "
         "the middle between two) or \"marker\" (the timeline's own markers). The grid comes from `music` (a "
         ".song.json "
         "or a sound, through audio.beats), else from the timeline's first music item. `tracks`, `what` and "
         "`tolerance` "
         "limit what moves; `dryRun` writes nothing. Nothing is written when an item would end past the duration "
         "(unless `extendDuration`), two keys would meet, or the parser would refuse the result. Result: {path, to, "
         "dryRun, grid, moved, unchanged, farther, snapped: [{track, what, index, from, to}], undo}. Details: "
         "docs/animation/ANIMATION_TIMELINE.md, \"Cuts on the beat\". Example: timeline.snap "
         "{\"path\":\"assets/timelines/trailer.timeline.json\",\"to\":\"bar\",\"tolerance\":0.5}" FA_COMMAND_DETAILS
         "The music starts at `musicAt` seconds on the timeline (default: the `at` of the first music item that plays "
         "that file, else 0); `minBpm`, `maxBpm` and `meter` are audio.beats' for a sound. `tracks` names or indexes "
         "(default every track except music tracks); `what` is \"items\", \"keys\" and/or \"markers\" (markers move "
         "only when `tracks` is not given, and never with `to` \"marker\"); what is farther than `tolerance` seconds "
         "from the grid stays. A point halfway between two grid points goes to the earlier one. Refused (nothing "
         "written): an item or key ending past the duration (unless `extendDuration`), two keys of a track on the "
         "same time, overlapping fades or music. `undo` is timeline.restore (null on dryRun or when nothing moved). "
         "`grid` is {path, source, bpm, meter, beatCount, barCount, points, musicAt, cached} for beat, bar and half, "
         "and "
         "{markers, points} (the number of markers) for \"marker\". The beats of one music file are analysed once and "
         "kept while the file and the options stay the same, so a `dryRun` followed by the real snap decodes once.",
         schema(
             R"("to":{"type":"string","enum":["beat","bar","half","marker"],"description":"What to snap to."},
               "music":{"type":"string","description":"Project path of the music (.song.json or a sound). Default: the file of the timeline's first music item."},
               "musicAt":{"type":"number","minimum":0,"description":"Seconds on the timeline where the music starts (default: the `at` of the music item that plays it, else 0)."},
               "minBpm":{"type":"number","description":"Sounds only: the slowest tempo to look for (audio.beats)."},
               "maxBpm":{"type":"number","description":"Sounds only: the fastest tempo to look for (audio.beats)."},
               "meter":{"type":"integer","description":"Sounds only: beats per bar for `bar` (audio.beats; default 4, 0 guesses)."},
               "tracks":{"type":["array","null"],"items":{"type":["string","integer"]},"description":"Array or null. Tracks to snap, by name or index (default: every track except music tracks)."},
               "what":{"type":"array","items":{"type":"string","enum":["items","keys","markers"]},"description":"What to move (default: items, keys and markers)."},
               "tolerance":{"type":"number","minimum":0,"description":"Seconds: what is farther than this from the grid stays where it is."},
               "dryRun":{"type":["boolean","null"],"default":false,"description":"Boolean or null (false). Report what would move and write nothing."},
               "extendDuration":{"type":["boolean","null"],"default":false,"description":"Boolean or null (false). Raise the duration when something ends past it."})",
             R"("path","to")"),
         false, "anim"},
        [&I](const Json& a) {
            const std::string path = need_timeline_path(a, "timeline.snap");
            Json before = read_doc(path);
            Json doc = before;
            const std::string to = a.value("to", std::string());
            if (to != "beat" && to != "bar" && to != "half" && to != "marker")
                throw CommandError("invalid_argument", "`to` must be \"beat\", \"bar\", \"half\" or \"marker\".",
                                   "Example: {\"to\": \"bar\"} cuts on the first beat of each bar.");
            double tolerance = 1e300;
            if (a.contains("tolerance") && !a["tolerance"].is_null())
                tolerance = need_time(a["tolerance"], "tolerance");
            bool doItems = true, doKeys = true, doMarkers = true;
            if (a.contains("what") && !a["what"].is_null()) {
                if (!a["what"].is_array() || a["what"].empty())
                    throw CommandError("invalid_argument", "`what` must be a non-empty array.",
                                       "Use [\"items\", \"keys\", \"markers\"] or a part of it.");
                doItems = doKeys = doMarkers = false;
                for (const Json& w : a["what"]) {
                    const std::string s = w.is_string() ? w.get<std::string>() : std::string();
                    if (s == "items")
                        doItems = true;
                    else if (s == "keys")
                        doKeys = true;
                    else if (s == "markers")
                        doMarkers = true;
                    else
                        throw CommandError("invalid_argument",
                                           "`what` has " + describe_json_value(w) + ", not items, keys or markers.",
                                           "Use [\"items\", \"keys\", \"markers\"] or a part of it.");
                }
            }
            if (to == "marker") doMarkers = false;  // the markers are the grid

            // The grid, in seconds on the timeline.
            std::vector<double> points;
            Json gridInfo = Json::object({{"to", to}});
            if (to == "marker") {
                if (doc.contains("markers") && doc["markers"].is_array())
                    for (const Json& m : doc["markers"])
                        if (m.is_object() && m.contains("t") && m["t"].is_number())
                            points.push_back(m["t"].get<double>());
                if (points.empty())
                    throw CommandError("invalid_argument", "The timeline has no markers to snap to.",
                                       "Add some with timeline.set {markers: [{t, name}]}, or snap to \"beat\" or "
                                       "\"bar\" with `music`.");
                gridInfo = Json::object({{"markers", points.size()}, {"points", points.size()}});
            } else {
                std::string music = a.value("music", std::string());
                double musicAt = -1.0;
                if (a.contains("musicAt") && !a["musicAt"].is_null()) musicAt = need_time(a["musicAt"], "musicAt");
                std::string firstMusic;
                double firstAt = 0.0;
                bool haveMusicItem = false;
                for (const Json& tr : tracks_of(doc))
                    if (tr.value("kind", std::string()) == "music" && tr.contains("items") && tr["items"].is_array())
                        for (const Json& it : tr["items"]) {
                            if (!it.is_object() || !it.contains("music") || !it["music"].is_string()) continue;
                            const std::string f = it["music"].get<std::string>();
                            if (!haveMusicItem) {
                                firstMusic = f;
                                firstAt = it.value("at", 0.0);
                                haveMusicItem = true;
                            }
                            if (!music.empty() && f == music && musicAt < 0) musicAt = it.value("at", 0.0);
                        }
                if (music.empty()) {
                    if (!haveMusicItem)
                        throw CommandError("invalid_argument",
                                           "No music to take the beats from: `music` is missing and the timeline has "
                                           "no music item.",
                                           "Pass `music`: a .song.json or a sound file, e.g. {\"music\": "
                                           "\"assets/music/theme.song.json\"}. Or add a music track with "
                                           "timeline.add_track {kind: \"music\"}.");
                    music = firstMusic;
                    if (musicAt < 0) musicAt = firstAt;
                }
                if (musicAt < 0) musicAt = 0.0;
                Json args = Json::object({{"path", music}});
                for (const char* k : {"minBpm", "maxBpm", "meter"})
                    if (a.contains(k) && !a[k].is_null()) args[k] = a[k];
                if (!I.commands.has("audio.beats"))
                    throw CommandError("failed", "audio.beats is not available in this program.",
                                       "Snap from the factoria CLI, the editor or an MCP client (they have it).");
                bool cached = false;
                CommandResult beats = beats_of(I.commands, music, args, cached);
                if (!beats.ok)
                    throw CommandError(beats.error.value("code", std::string("failed")),
                                       "timeline.snap /music: " + beats.error.value("message", std::string()),
                                       beats.error.value("hint", std::string()));
                const Json& list = beats.result[to == "bar" ? "bars" : "beats"];
                std::vector<double> raw;
                for (const Json& t : list) raw.push_back(t.get<double>());
                if (to == "half") {
                    std::vector<double> halves;
                    for (std::size_t i = 0; i < raw.size(); ++i) {
                        halves.push_back(raw[i]);
                        if (i + 1 < raw.size()) halves.push_back((raw[i] + raw[i + 1]) * 0.5);
                    }
                    raw = std::move(halves);
                }
                if (raw.empty())
                    throw CommandError(
                        "invalid_argument",
                        "'" + music + "' has no " + std::string(to == "bar" ? "bars" : "beats") + " to snap to" +
                            (beats.result.contains("message") ? ": " + beats.result["message"].get<std::string>()
                                                              : std::string(".")),
                        "Check the file with audio.beats, or give minBpm/maxBpm that fit the music.");
                for (double t : raw) points.push_back(round_time(musicAt + t));
                gridInfo = Json::object({{"path", music},
                                         {"source", beats.result.value("source", std::string())},
                                         {"bpm", beats.result.value("bpm", 0.0)},
                                         {"meter", beats.result.value("meter", 0)},
                                         {"beatCount", beats.result.value("beatCount", 0)},
                                         {"barCount", beats.result.value("barCount", 0)},
                                         {"points", points.size()},
                                         {"musicAt", round_time(musicAt)}});
                gridInfo["cached"] = cached;  // true: the analysis of an earlier call, the file being the same
                if (beats.result.contains("message")) gridInfo["message"] = beats.result["message"];
            }
            std::sort(points.begin(), points.end());

            // The nearest grid point (the earlier one on a tie).
            enum class Near { Exact, Moves, Far };
            auto nearest = [&](double t, double& out) {
                auto hi = std::lower_bound(points.begin(), points.end(), t);
                double best;
                if (hi == points.begin())
                    best = *hi;
                else if (hi == points.end())
                    best = points.back();
                else
                    best = (t - *std::prev(hi) <= *hi - t) ? *std::prev(hi) : *hi;
                if (std::fabs(best - t) > tolerance + 1e-9) return Near::Far;
                out = round_time(best);
                return std::fabs(out - t) < 1e-9 ? Near::Exact : Near::Moves;
            };

            const bool extend = bool_arg(a, "extendDuration");
            Json snapped = Json::array();
            std::size_t unchanged = 0, farther = 0;
            double neededEnd = 0.0;
            auto visit = [&](Json& holder, const char* field, const std::string& trackLabel, const char* what,
                             std::size_t index, double length) {
                const double from = holder.value(field, 0.0);
                double target = from;
                const Near n = nearest(from, target);
                if (n == Near::Far) {
                    ++farther;
                } else if (n == Near::Exact) {
                    ++unchanged;
                } else {
                    holder[field] = target;
                    neededEnd = std::max(neededEnd, target + length);
                    snapped.push_back(Json::object({{"track", trackLabel},
                                                    {"what", what},
                                                    {"index", index},
                                                    {"from", round_time(from)},
                                                    {"to", target}}));
                }
            };

            std::vector<std::size_t> chosen;
            const bool tracksGiven = a.contains("tracks") && !a["tracks"].is_null();  // null = not given
            if (tracksGiven) {
                if (!a["tracks"].is_array() || a["tracks"].empty())
                    throw CommandError("invalid_argument", "`tracks` must be a non-empty array of names or indexes.",
                                       track_list(doc));
                for (const Json& sel : a["tracks"])
                    chosen.push_back(resolve_track(doc, Json::object({{"track", sel}})));
            } else {
                for (std::size_t i = 0; i < tracks_of(doc).size(); ++i)
                    if (tracks_of(doc)[i].value("kind", std::string()) != "music") chosen.push_back(i);
            }
            for (std::size_t i : chosen) {
                Json& tr = track_ref(doc, i);
                const std::string name = track_name(tr, i);
                if (is_property(tr)) {
                    if (!doKeys || !tr.contains("keys") || !tr["keys"].is_array()) continue;
                    for (std::size_t k = 0; k < tr["keys"].size(); ++k) visit(tr["keys"][k], "t", name, "key", k, 0.0);
                    if (double meet = 0; first_key_collision(tr, meet))
                        throw CommandError(
                            "invalid_argument",
                            std::format("/tracks/{}/keys: two keys of '{}' would land on t={}.", i, name, meet),
                            "Snap to a finer grid (\"half\"), or give a `tolerance` smaller than the gap "
                            "between those keys.");
                } else {
                    if (!doItems || !tr.contains("items") || !tr["items"].is_array()) continue;
                    for (std::size_t k = 0; k < tr["items"].size(); ++k) {
                        Json& item = tr["items"][k];
                        const double length = item.contains("duration") && item["duration"].is_number()
                                                  ? item["duration"].get<double>()
                                                  : 0.0;
                        visit(item, "at", name, "item", k, length);
                    }
                }
            }
            if (doMarkers && !tracksGiven && doc.contains("markers") && doc["markers"].is_array())
                for (std::size_t k = 0; k < doc["markers"].size(); ++k)
                    if (doc["markers"][k].is_object()) visit(doc["markers"][k], "t", "(markers)", "marker", k, 0.0);
            if (neededEnd > 0.0) fit_duration(doc, neededEnd, extend, "A snapped item or key");

            const bool dryRun = bool_arg(a, "dryRun");
            Json extra = Json::object({{"to", to},
                                       {"dryRun", dryRun},
                                       {"grid", gridInfo},
                                       {"moved", snapped.size()},
                                       {"unchanged", unchanged},
                                       {"farther", farther},
                                       {"snapped", snapped}});
            auto report = [&](const Json& shown) {
                Json out =
                    Json::object({{"path", path}, {"duration", shown["duration"]}, {"tracks", shown["tracks"].size()}});
                for (auto it = extra.begin(); it != extra.end(); ++it) out[it.key()] = *it;
                out["undo"] = nullptr;
                return out;
            };
            if (snapped.empty()) return report(doc);
            try {
                check_doc(path, canonical(doc));
            } catch (const CommandError& e) {
                throw CommandError(e.code,
                                   std::string("Snapping would make a timeline the parser refuses: ") + e.what(),
                                   "Snap fewer tracks (`tracks`), use a `tolerance`, or snap to \"half\"; items of one "
                                   "track that would overlap (fades, music) must stay apart.",
                                   e.data);
            }
            if (dryRun) return report(doc);
            return commit(path, doc, before, extra);
        });

    I.commands.add(
        {"timeline.check", "Read a timeline file and list every problem, with its JSON pointer and the fix.",
         "Returns {ok, path, duration, tracks: [{index, name, kind, count}], errors: [{pointer, message, fix}], "
         "warnings: [...], "
         "entities}. The errors are everything the game's parser refuses (a typo with its \"did you mean\", a command "
         "outside the "
         "allowed list, overlapping fades or music, an item that ends after the duration), a sound, music or font file "
         "that is not in "
         "the project, and an entity that does not resolve. Entities are checked in a scene: `scene` (a project path; "
         "default the "
         "scene that is loaded) and the entity that plays the file: `root` (an entity id), else the first entity whose "
         "Timeline.path "
         "is this file (compared as project paths, ./ and backslashes ignored, or as the same file on disk). A file "
         "that does "
         "not exist is refused with a did-you-mean. `ok` says whether the FILE is valid; "
         "`entities.checked` says whether "
         "the entities were checked at all: with no scene loaded and no `scene`, or no entity that plays the file, "
         "`entities` is "
         "`{checked:false, reason}` and only the file is checked, so ok:true then does not mean the entities resolve. "
         "Read-only. "
         "Example: timeline.check "
         "{\"path\":\"assets/timelines/trailer.timeline.json\",\"scene\":\"scenes/main.scene.json\"}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["path"],"properties":{
               "path":{"type":"string","x-fa-path":"read","description":"Project path of the timeline, e.g. \"assets/timelines/trailer.timeline.json\"."},
               "scene":{"type":"string","x-fa-path":"read","description":"Project path of the scene to check the entities against (default: the loaded scene)."},
               "root":{"type":"string","description":"Id of the entity that has the Timeline (default: the first Timeline whose path is this file)."}}})"),
         true, "anim"},
        [&I](const Json& a) {
            if (!a.contains("path") || !a["path"].is_string() || a["path"].get<std::string>().empty())
                throw CommandError("invalid_argument", "Missing 'path'.",
                                   "Pass the timeline file, e.g. \"assets/timelines/trailer.timeline.json\". " +
                                       timeline_files_hint());
            // The path as the project's file API spells it (backslashes and ./ gone); one that leaves the project is refused here
            // and the sandbox of the caller (x-fa-path read) judges absolute ones.
            std::string path = a["path"].get<std::string>();
            if (!fs::is_absolute(path)) {
                auto norm = fs::normalize_checked(path);
                if (!norm.ok() || norm->empty())
                    throw CommandError("invalid_argument", "'" + path + "' is outside the project.",
                                       "Use a project-relative path such as assets/timelines/trailer.timeline.json.");
                path = *norm;
            }
            if (!fs::exists(path))
                throw CommandError(
                    "not_found", "Timeline file '" + path + "' does not exist. " + did_you_mean(path, timeline_files()),
                    timeline_files_hint());
            std::vector<TimelineIssue> issues;
            auto doc = load_timeline(path, &issues);
            Json out = Json::object({{"path", path}});
            Json entities = Json::object({{"checked", false}});
            if (doc.ok()) {
                const TimelineDoc& d = **doc;
                const auto missing = timeline_missing_assets(d, [](const std::string& p) { return fs::exists(p); });
                issues.insert(issues.end(), missing.begin(), missing.end());
                Json tracks = Json::array();
                for (std::size_t i = 0; i < d.tracks.size(); ++i) {
                    const TimelineTrack& t = d.tracks[i];
                    tracks.push_back(Json::object(
                        {{"index", i},
                         {"name", t.name},
                         {"kind", timeline_track_kind_name(t.kind)},
                         {"count", t.kind == TimelineTrackKind::Property ? t.property.keys.size() : t.items.size()}}));
                }
                out["duration"] = d.duration;
                out["tracks"] = tracks;

                auto normal = [](std::string p) {
                    std::replace(p.begin(), p.end(), '\\', '/');
                    while (p.rfind("./", 0) == 0) p.erase(0, 2);
#ifdef _WIN32
                    p = to_lower(p);
#endif
                    return p;
                };
                // The same file: the same project path, or (both exist) the same file on disk, which also covers a case-insensitive
                // disk (Windows, the default macOS volume).
                auto same_file = [&](const std::string& other) {
                    if (normal(other) == normal(path)) return true;
                    std::error_code ec;
                    const std::string a1 = normal(other), b1 = normal(path);
                    if (a1.empty() || !fs::exists(a1) || !fs::exists(b1)) return false;
                    return std::filesystem::equivalent(fs::resolve(a1), fs::resolve(b1), ec) && !ec;
                };
                World scratch;
                World* world = &I.world;
                std::string sceneName = I.currentScene;
                if (a.contains("scene") && a["scene"].is_string() && !a["scene"].get<std::string>().empty()) {
                    sceneName = a["scene"].get<std::string>();
                    LoadReport report = load_scene_file(scratch, sceneName);
                    if (report.error_count() > 0)
                        throw CommandError("invalid_argument",
                                           "The scene '" + sceneName + "' has " + std::to_string(report.error_count()) +
                                               " load error(s).",
                                           "project.validate lists them with their JSON pointers; fix the scene, or "
                                           "check without `scene`.");
                    world = &scratch;
                }
                Entity root;
                // No scene: none was ever loaded, or the one that is named is not on disk (a project without its main scene).
                const bool noLoadedScene =
                    world == &I.world &&
                    (I.currentScene.empty() || (I.world.entity_count() == 0 && !fs::exists(I.currentScene)));
                const bool emptyScene = world == &I.world && !noLoadedScene && I.world.entity_count() == 0;
                const bool noScene = noLoadedScene || emptyScene;
                if (noScene) {
                    // nothing to look in
                } else if (a.contains("root") && a["root"].is_string()) {
                    root = world->find_by_id(a["root"].get<std::string>());
                    if (root.is_null() || !world->alive(root))
                        throw CommandError("not_found",
                                           "No entity with the id '" + a["root"].get<std::string>() + "' in the scene.",
                                           "`root` is the id of the entity that has the Timeline.");
                } else {
                    world->each<Timeline>([&](Entity e, Timeline& tl) {
                        if (root.is_null() && same_file(tl.path)) root = e;
                    });
                }
                if (!root.is_null()) {
                    const auto bad = timeline_check_entities(*world, root, d);
                    issues.insert(issues.end(), bad.begin(), bad.end());
                    entities = Json::object({{"checked", true}, {"root", world->id_of(root)}, {"scene", sceneName}});
                } else if (noLoadedScene) {
                    entities["reason"] = "No scene is loaded, so the entities were not checked. Pass `scene` (a "
                                         "project path) or load one.";
                } else if (emptyScene) {
                    entities["reason"] = "The loaded scene '" + I.currentScene +
                                         "' has no entities, so there is nothing to check them in. Pass `scene` (a "
                                         "project path) or add the entity that plays the file.";
                } else {
                    entities["reason"] = "No entity of the scene has a Timeline with path '" + path +
                                         "'. Add one, or pass `root` (the id of the entity that plays it).";
                }
            } else if (issues.empty()) {
                issues.push_back({true, "", doc.error().message, doc.error().hint});  // unreadable file, or not JSON
            }
            Json errors = issues_json(issues, true);
            out["ok"] = errors.empty();
            out["errors"] = errors;
            out["warnings"] = issues_json(issues, false);
            out["entities"] = entities;
            return out;
        });

    declare_command_capabilities(I.commands, {
                                                 {"timeline.create", capability_sets::writes_project()},
                                                 {"timeline.set", capability_sets::writes_project()},
                                                 {"timeline.add_track", capability_sets::writes_project()},
                                                 {"timeline.remove_track", capability_sets::writes_project()},
                                                 {"timeline.set_track", capability_sets::writes_project()},
                                                 {"timeline.set_keys", capability_sets::writes_project()},
                                                 {"timeline.remove_keys", capability_sets::writes_project()},
                                                 {"timeline.move_keys", capability_sets::writes_project()},
                                                 {"timeline.snap", capability_sets::writes_project()},
                                                 {"timeline.add_item", capability_sets::writes_project()},
                                                 {"timeline.set_item", capability_sets::writes_project()},
                                                 {"timeline.remove_item", capability_sets::writes_project()},
                                                 {"timeline.restore", capability_sets::writes_project()},
                                                 {"timeline.check", capability_sets::reads()},
                                             });
}

}  // namespace fa
