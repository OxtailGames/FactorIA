// play.tune (fa/tooling/play_tune.h): validates the knobs, copies the project once into .factoria/tune/<run>/, and for each combination
// of knob values rewrites the knob files in the copy and runs play.auto for each seed in a child process.
#include "fa/tooling/play_tune.h"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <filesystem>
#include <format>
#include <map>
#include <set>
#include <thread>

#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/tooling/play_auto.h"
#include "fa/tooling/self_update.h"
#include "headless_run.h"
#include "util.h"

namespace fa {

namespace {

namespace stdfs = std::filesystem;

// A symbolic link or, on Windows, a junction (`mklink /J`, which needs no privilege and which std::filesystem reports as
// file_type::junction, not symlink): neither is followed or removed through.
bool is_link(const stdfs::file_status& st) {
    if (st.type() == stdfs::file_type::symlink) return true;
#if defined(_WIN32) && defined(_MSC_VER)  // file_type::junction is MSVC's; MinGW's libstdc++ has none
    if (st.type() == stdfs::file_type::junction) return true;
#endif
    return false;
}

constexpr int kMaxKnobs = 8;
constexpr int kMaxValuesPerKnob = 32;
constexpr int kMaxSeeds = 20;
constexpr std::uintmax_t kMaxCopyBytes =
    1024ULL * 1024 * 1024;  // the copy of the project is the part play needs, not a backup
constexpr std::size_t kMaxCopyFiles = 100000;

[[noreturn]] void bad(const std::string& pointer, const std::string& message, const std::string& hint) {
    throw CommandError("invalid_argument", pointer + ": " + message, hint);
}

double round3(double v) { return std::round(v * 1000.0) / 1000.0; }

std::string lower(std::string text) {
    for (char& ch : text)
        if (ch >= 'A' && ch <= 'Z') ch = char(ch - 'A' + 'a');
    return text;
}

// A project-relative file name: no root, no drive, no '..' (the spellings of both separators are checked as text, so the answer is the
// same on every platform: on Windows "/x.json" has a root directory and no root name, and root / "/x.json" is C:/x.json).
bool inside_project(const std::string& name) {
    if (name.empty() || name[0] == '/' || name[0] == '\\') return false;
    if (name.size() >= 2 && name[1] == ':') return false;
    const stdfs::path rel = fs::path_from_utf8(name);
    if (rel.is_absolute() || rel.has_root_name() || rel.has_root_directory()) return false;
    const stdfs::path norm = rel.lexically_normal();
    if (norm.empty() || norm == ".") return false;
    for (const auto& part : norm)
        if (part == "..") return false;
    // Each component between either separator. Win32 drops trailing dots and spaces from a name, so "... " or ".. " names the
    // parent folder there: a component that is nothing but dots and spaces, other than "." itself, is refused on every platform.
    for (std::size_t from = 0; from <= name.size();) {
        std::size_t to = name.find_first_of("/\\", from);
        if (to == std::string::npos) to = name.size();
        const std::string part = name.substr(from, to - from);
        if (!part.empty() && part != "." && part.find_first_not_of(". ") == std::string::npos) return false;
        from = to + 1;
    }
    return true;
}

struct Knob {
    std::string file;     // project-relative, forward slashes
    std::string pointer;  // JSON pointer inside the file
    std::vector<Json> values;
};

Knob parse_knob(const Json& k, const std::string& at, const stdfs::path& root,
                std::map<std::string, std::pair<std::string, Json>>& docs) {
    if (!k.is_object())
        bad(at, "must be an object {path, values} or {path, values: {min, max, steps}}.",
            "Example: "
            "{\"path\":\"scenes/level1.scene.json#/entities/0/components/Health/max\",\"values\":[50,100,150]}.");
    Knob knob;
    const Json* p = k.contains("path") ? &k["path"] : nullptr;
    if (!p || !p->is_string())
        bad(at + "/path", "is required and must be a string \"<file>#/json/pointer\".",
            "The file is project-relative, the pointer says which number inside it, e.g. "
            "prefabs/enemy.prefab.json#/components/Health/max.");
    const std::string path = p->get<std::string>();
    const std::size_t hash = path.find('#');
    if (hash == std::string::npos || hash == 0 || hash + 1 >= path.size() || path[hash + 1] != '/')
        bad(at + "/path", "'" + path + "' is not \"<file>#/json/pointer\".",
            "Write the project-relative file, a '#', and a JSON pointer that starts with '/', e.g. "
            "scenes/level1.scene.json#/entities/0/components/Health/max.");
    knob.file = path.substr(0, hash);
    knob.pointer = path.substr(hash + 1);
    const stdfs::path rel = fs::path_from_utf8(knob.file);
    if (!inside_project(knob.file))
        bad(at + "/path", "'" + knob.file + "' is not inside the project.",
            "Use a project-relative path without '..'; tuning only changes the copy of the project's own files.");
    knob.file = fs::path_to_utf8(rel.lexically_normal());
    const std::string lowerFile = lower(knob.file);
    auto docIt = docs.find(lowerFile);
    if (docIt != docs.end()) {
        knob.file =
            docIt->second.first;  // the same file written in another case: one spelling, one copy of the document
    } else {
        auto text = tooling_detail::read_file(fs::os_path(root / rel));
        if (!text)
            bad(at + "/path", "the file '" + knob.file + "' does not exist in the project.",
                "Pass a project-relative path of a scene, prefab or settings file, e.g. scenes/level1.scene.json.");
        auto parsed = parse_json(*text, knob.file);
        if (!parsed.ok())
            bad(at + "/path", "'" + knob.file + "' is not valid JSON: " + parsed.error().message,
                "A knob is a number inside a JSON file (scene, prefab, settings); fix the file or pick another.");
        docIt = docs.emplace(lowerFile, std::make_pair(knob.file, std::move(parsed.value()))).first;
    }
    const Json* current = nullptr;
    try {
        const Json::json_pointer jp(knob.pointer);
        if (docIt->second.second.contains(jp)) current = &docIt->second.second.at(jp);
    } catch (const std::exception&) {
        bad(at + "/path", "'" + knob.pointer + "' is not a valid JSON pointer.",
            "A pointer is '/' parts, e.g. /entities/0/components/Health/max ('~1' for a '/' inside a name).");
    }
    if (!current)
        bad(at + "/path", "'" + knob.file + "' has nothing at " + knob.pointer + ".",
            "Open the file and copy the pointer of the field; array items are numbers (/entities/0/...). A knob must "
            "already exist so its type is known.");

    auto vit = k.find("values");
    if (vit == k.end())
        bad(at + "/values", "is required.",
            "Give a list [50,100,150] or a range {\"min\":50,\"max\":150,\"steps\":3}.");
    if (vit->is_array()) {
        if (vit->empty() || vit->size() > std::size_t(kMaxValuesPerKnob))
            bad(at + "/values", std::format("has {} values; give from 1 to {}.", vit->size(), kMaxValuesPerKnob),
                "Fewer values per knob keep the number of runs small (values x seeds x seconds of play).");
        for (const Json& v : *vit) knob.values.push_back(v);
    } else if (vit->is_object()) {
        const Json& r = *vit;
        for (const char* key : {"min", "max"})
            if (!r.contains(key) || !r[key].is_number())
                bad(at + "/values/" + key, "is required and must be a number.",
                    "A range is {\"min\":50,\"max\":150,\"steps\":3}.");
        if (!r.contains("steps") || !r["steps"].is_number_integer() || r["steps"].get<long long>() < 2 ||
            r["steps"].get<long long>() > kMaxValuesPerKnob)
            bad(at + "/values/steps",
                std::format("is required and must be a whole number from 2 to {}.", kMaxValuesPerKnob),
                "steps counts the values from min to max, both included.");
        const double lo = r["min"].get<double>(), hi = r["max"].get<double>();
        if (!(lo < hi)) bad(at + "/values", "min must be less than max.", "Swap them, or give a list of values.");
        const int steps = int(r["steps"].get<long long>());
        const bool whole = current->is_number_integer() && lo == std::floor(lo) && hi == std::floor(hi);
        for (int i = 0; i < steps; ++i) {
            const double v = lo + (hi - lo) * double(i) / double(steps - 1);
            if (whole)
                knob.values.push_back(Json(static_cast<long long>(std::llround(v))));
            else
                knob.values.push_back(Json(std::round(v * 1e6) / 1e6));
        }
    } else {
        bad(at + "/values", "must be a list or a {min, max, steps} range.",
            "Example: [50,100,150] or {\"min\":50,\"max\":150,\"steps\":3}.");
    }
    for (std::size_t i = 0; i < knob.values.size(); ++i) {
        const Json& v = knob.values[i];
        const bool same = (v.is_number() && current->is_number()) || v.type() == current->type();
        if (!same)
            bad(at + "/values/" + std::to_string(i),
                std::string("is a ") + v.type_name() + " but the field at " + knob.pointer + " holds a " +
                    current->type_name() + ".",
                "A knob keeps the type of the field it replaces (numbers for numbers, strings for strings).");
    }
    return knob;
}

std::pair<double, double> parse_range(const Json& a, const char* key, const std::string& at, double lo, double hi) {
    const Json& r = a[key];
    if (!r.is_array() || r.size() != 2 || !r[0].is_number() || !r[1].is_number() || r[0].get<double>() < lo ||
        r[1].get<double>() > hi || r[0].get<double>() > r[1].get<double>())
        bad(at, std::format("must be [low, high] with {} <= low <= high <= {}.", lo, hi),
            "Example: winRate [0.6, 0.8] asks for a level the bot wins 60 to 80 percent of the time.");
    return {r[0].get<double>(), r[1].get<double>()};
}

// What play needs: the project without exports, builds, version control and the engine's records of runs.
bool skip_in_copy(const stdfs::path& rel) {
    auto it = rel.begin();
    if (it == rel.end()) return false;
    const std::string first = lower(fs::path_to_utf8(*it));
    static const std::set<std::string> top = {".git", "export", "exports", "build", "dist", "node_modules"};
    if (top.count(first)) return true;
    if (first == ".factoria") {
        ++it;
        if (it == rel.end()) return false;
        static const std::set<std::string> inner = {"sessions", "cache", "tune", "backups"};
        return inner.count(lower(fs::path_to_utf8(*it))) > 0;
    }
    return false;
}

void copy_project(const stdfs::path& root, const stdfs::path& dest) {
    const stdfs::path base = fs::os_path(root);
    std::error_code ec;
    stdfs::recursive_directory_iterator it(base, stdfs::directory_options::skip_permission_denied, ec), end;
    if (ec)
        throw CommandError("failed",
                           "could not read the project folder " + fs::path_to_utf8(root) +
                               " to copy it for tuning: " + ec.message(),
                           "Check that the folder exists and can be read.");
    std::uintmax_t bytes = 0;
    std::size_t files = 0;
    for (; it != end; it.increment(ec)) {
        if (command_cancelled())
            throw CommandError("cancelled", "play.tune was cancelled while it copied the project.",
                               "Nothing was changed in the project; the copy is removed.");
        std::error_code e2;
        const stdfs::path rel = it->path().lexically_relative(base);
        if (rel.empty() || rel == ".") continue;
        if (skip_in_copy(rel)) {
            if (it->is_directory(e2)) it.disable_recursion_pending();
            continue;
        }
        if (is_link(it->symlink_status(e2))) {
            if (it->is_directory(e2)) it.disable_recursion_pending();
            continue;
        }
        if (it->is_directory(e2)) {
            stdfs::create_directories(fs::os_path(dest / rel), e2);
            if (e2)
                throw CommandError(
                    "failed", "could not create " + fs::path_to_utf8(rel) + " in the copy for tuning: " + e2.message(),
                    "Check the disk space.");
            continue;
        }
        if (!it->is_regular_file(e2)) continue;
        const std::uintmax_t size = it->file_size(e2);
        if (e2 || size == std::uintmax_t(-1))
            throw CommandError("failed",
                               "could not read the size of " + fs::path_to_utf8(rel) +
                                   " to copy it for tuning: " + e2.message(),
                               "Check that the file can be read, or move it out of the project.");
        bytes = (size > kMaxCopyBytes - std::min(bytes, kMaxCopyBytes)) ? kMaxCopyBytes + 1 : bytes + size;
        if (bytes > kMaxCopyBytes || ++files > kMaxCopyFiles)
            throw CommandError(
                "failed",
                std::format("the project is too big to copy for tuning (more than {} MB or {} files without "
                            "exports, builds and .factoria/sessions).",
                            kMaxCopyBytes / (1024 * 1024), kMaxCopyFiles),
                "Tuning plays a temporary copy of the project; move big source files (raw audio, video, "
                "archives) out of it, or tune a smaller project.");
        stdfs::create_directories(fs::os_path((dest / rel).parent_path()), e2);
        stdfs::copy_file(it->path(), fs::os_path(dest / rel), stdfs::copy_options::overwrite_existing, e2);
        if (e2)
            throw CommandError("failed", "could not copy " + fs::path_to_utf8(rel) + " for tuning: " + e2.message(),
                               "Check the disk space and that the file is not locked.");
    }
    if (ec)
        throw CommandError(
            "failed",
            "could not read the project folder while copying it for tuning: " + ec.message() + " (after " +
                std::to_string(files) + " files)",
            "Check that no file or folder of the project is unreadable or changing, and run play.tune again.");
}

struct RunDir {
    stdfs::path dir, parent;
    // Removes the copy; a file that is still open (an antivirus scan, a child that was just killed) gets a few more tries.
    // False when something is left.
    bool remove() {
        if (dir.empty()) return true;
        std::error_code ec;
        for (int attempt = 0; attempt < 10; ++attempt) {
            ec.clear();
            fs::remove_tree(dir, ec);
            if (!ec && !stdfs::exists(fs::os_path(dir), ec)) {
                dir.clear();
                std::error_code e2;
                stdfs::remove(fs::os_path(parent), e2);  // only when empty
                return true;
            }
            std::this_thread::sleep_for(std::chrono::milliseconds(100));
        }
        return false;
    }
    ~RunDir() { remove(); }
};

// A copy older than this belongs to no run that is still going: the longest budget is 86400 s, plus an hour for the copy and the
// last seed. A fixed age, not the budget of the run that sweeps: another play.tune of the project with a longer budget keeps its copy.
constexpr double kSweepAgeSeconds = 86400.0 + 3600.0;

// Copies of earlier runs that could not be removed or whose process was killed: older than anything still running. A link is never
// followed or removed through: only real folders named run-* are.
void sweep_old_runs(const stdfs::path& parent, double olderThanSeconds) {
    std::error_code ec;
    stdfs::directory_iterator it(fs::os_path(parent), ec), end;
    const auto now = stdfs::file_time_type::clock::now();
    for (; !ec && it != end; it.increment(ec)) {
        std::error_code e2;
        const std::string name = fs::path_to_utf8(it->path().filename());
        if (name.rfind("run-", 0) != 0 || is_link(it->symlink_status(e2)) || !it->is_directory(e2)) continue;
        const auto when = stdfs::last_write_time(it->path(), e2);
        if (e2 || std::chrono::duration<double>(now - when).count() < olderThanSeconds) continue;
        fs::remove_tree(it->path(), e2);
    }
}

struct Combo {
    std::vector<std::size_t> pick;  // per knob, the index of its value
    Json runs = Json::array();
    int won = 0, lost = 0, timeout = 0, other = 0;
    double wonSeconds = 0, score = 0;
    int scored = 0;
    bool done = false;
};

}  // namespace

Json run_play_tune(const Json& a, const std::string& projectDir, const PlayTuneRunner& runner) {
    tooling_detail::require_project_dir(projectDir, "play.tune");
    const stdfs::path root = stdfs::path(projectDir);

    auto kit = a.find("knobs");
    if (kit == a.end() || !kit->is_array() || kit->empty() || kit->size() > std::size_t(kMaxKnobs))
        bad("/knobs", std::format("is required: a list of 1 to {} knobs.", kMaxKnobs),
            "Each knob is {\"path\":\"<file>#/json/pointer\",\"values\":[...]}: a number of the game's own files to "
            "try with several values.");
    std::map<std::string, std::pair<std::string, Json>> docs;  // lower-case file name -> {its spelling, the document}
    std::vector<Knob> knobs;
    std::set<std::string> seen;
    for (std::size_t i = 0; i < kit->size(); ++i) {
        knobs.push_back(parse_knob((*kit)[i], "/knobs/" + std::to_string(i), root, docs));
        if (!seen.insert(lower(knobs.back().file) + "#" + knobs.back().pointer).second)
            bad("/knobs/" + std::to_string(i) + "/path", "the same field appears twice.",
                "Give each field once, with all its values.");
        for (std::size_t j = 0; j < i; ++j) {
            if (lower(knobs[j].file) != lower(knobs.back().file)) continue;
            const std::string &p = knobs[j].pointer, &q = knobs.back().pointer;
            if (q.rfind(p + "/", 0) == 0 || p.rfind(q + "/", 0) == 0)
                bad("/knobs/" + std::to_string(i) + "/path",
                    "'" + q + "' and the pointer of /knobs/" + std::to_string(j) + " ('" + p +
                        "') are one inside the other in the same file.",
                    "A knob replaces its whole field, so one that contains another would undo it; tune the inner "
                    "fields, or the outer one alone.");
        }
    }
    std::size_t combos = 1;
    for (const Knob& k : knobs) {
        combos = std::min<std::size_t>(combos * k.values.size(), 1000000);
    }
    if (combos > std::size_t(kPlayTuneMaxCombinations))
        bad("/knobs",
            std::format("the values make {} combinations; the most is {}.", combos == 1000000 ? 1000000 : combos,
                        kPlayTuneMaxCombinations),
            "Tune two or three knobs at a time, with fewer values each (the combinations are the product of the value "
            "counts).");

    const long seeds = tooling_detail::arg_int(a, "seeds", 3);
    if (seeds < 1 || seeds > kMaxSeeds)
        bad("/seeds", std::format("must be a whole number from 1 to {}.", kMaxSeeds),
            "Each combination is played once per seed (1, 2, 3...); more seeds give a steadier win rate.");
    if (combos * std::size_t(seeds) > std::size_t(kPlayTuneMaxRuns))
        bad("/seeds",
            std::format("{} combinations x {} seeds are {} runs; the most is {}.", combos, seeds,
                        combos * std::size_t(seeds), kPlayTuneMaxRuns),
            "Lower the seeds or the values: every run plays up to `seconds` of game time.");
    double seconds = 60.0;
    if (auto it = a.find("seconds"); it != a.end() && !it->is_null()) {
        if (!it->is_number() || !(it->get<double>() >= 0.1) || !(it->get<double>() <= 3600.0))
            bad("/seconds", "must be a number from 0.1 to 3600.",
                "Game seconds one run plays at most; the level should be finishable in less.");
        seconds = it->get<double>();
    }
    double budget = 1800.0;
    if (auto it = a.find("budgetSeconds"); it != a.end() && !it->is_null()) {
        if (!it->is_number() || !(it->get<double>() >= 1.0) || !(it->get<double>() <= 86400.0))
            bad("/budgetSeconds", "must be a number from 1 to 86400.",
                "Real seconds the whole tuning may take; it counts the copy of the project, stops after the seed it is "
                "in, and reports the combinations it finished.");
        budget = it->get<double>();
    }
    if (auto it = a.find("target"); it == a.end() || !it->is_object() || !it->contains("winRate"))
        bad("/target", "is required and needs winRate [low, high].",
            "Example: {\"winRate\":[0.6,0.8]}: the level the bot wins 6 to 8 times in 10; add timeToWin [low, high] in "
            "game seconds if you want one.");
    const Json& target = a["target"];
    const auto winRange = parse_range(target, "winRate", "/target/winRate", 0.0, 1.0);
    bool hasTime = target.contains("timeToWin") && !target["timeToWin"].is_null();
    std::pair<double, double> timeRange{0, 0};
    if (hasTime) timeRange = parse_range(target, "timeToWin", "/target/timeToWin", 0.0, 3600.0);

    if (auto it = a.find("scene"); it != a.end() && !it->is_null()) {
        if (!it->is_string() || !inside_project(it->get<std::string>()))
            bad("/scene",
                "must be a project-relative scene path without '..' (play.tune plays the copy of the project, not the "
                "original).",
                "Use e.g. scenes/level1.scene.json, or leave scene out for the project's mainScene.");
    }
    Json runArgs = Json::object({{"seconds", seconds}, {"screenshots", false}});
    for (const char* key : {"scene", "speed", "bot", "stuckSeconds"})
        if (auto it = a.find(key); it != a.end() && !it->is_null()) runArgs[key] = *it;

    const auto started = std::chrono::steady_clock::now();  // the budget counts the copy too
    // The copy of the project: .factoria/tune/<run>/, removed at the end whatever happens.
    RunDir run;
    run.parent = root / ".factoria" / "tune";
    std::error_code ec;
    if (is_link(stdfs::symlink_status(fs::os_path(run.parent), ec)))
        throw CommandError(
            "failed",
            ".factoria/tune is a link: play.tune writes its copies of the project there and would sweep and fill "
            "whatever the link points to.",
            "Remove the link (or make .factoria/tune a real folder) and run play.tune again.");
    stdfs::create_directories(fs::os_path(run.parent), ec);
    sweep_old_runs(run.parent, kSweepAgeSeconds);
    for (int n = 1; n < 100000 && run.dir.empty(); ++n) {
        const stdfs::path candidate = run.parent / ("run-" + std::to_string(n));
        if (stdfs::create_directory(fs::os_path(candidate), ec)) run.dir = candidate;
    }
    if (run.dir.empty())
        throw CommandError("failed", "could not create a folder in .factoria/tune/ for the copy of the project.",
                           "Check that the project folder is writable and delete old .factoria/tune/run-* folders.");
    copy_project(root, run.dir);
    const std::string copyDir = fs::path_to_utf8(run.dir);
    for (const auto& d : docs)  // a copied file keeps a read-only attribute, and the knob files are rewritten
        stdfs::permissions(fs::os_path(run.dir / fs::path_from_utf8(d.second.first)), stdfs::perms::owner_write,
                           stdfs::perm_options::add, ec);

    std::vector<Combo> all(combos);
    for (std::size_t c = 0; c < combos; ++c) {  // the first knob changes slowest
        std::size_t rest = c;
        all[c].pick.assign(knobs.size(), 0);
        for (std::size_t k = knobs.size(); k-- > 0;) {
            all[c].pick[k] = rest % knobs[k].values.size();
            rest /= knobs[k].values.size();
        }
    }

    bool budgetReached = false;
    int sawEnd = 0;
    for (std::size_t c = 0; c < all.size() && !budgetReached; ++c) {
        std::map<std::string, Json> edited;
        for (const auto& d : docs) edited[d.second.first] = d.second.second;
        for (std::size_t k = 0; k < knobs.size(); ++k)
            edited[knobs[k].file][Json::json_pointer(knobs[k].pointer)] = knobs[k].values[all[c].pick[k]];
        for (const auto& [file, doc] : edited) {
            std::string err;
            if (!tooling_detail::write_file(fs::os_path(run.dir / fs::path_from_utf8(file)), doc.dump(2) + "\n", &err))
                throw CommandError("failed", "could not write " + file + " in the copy: " + err,
                                   "Check the disk space.");
        }
        Combo& combo = all[c];
        for (long seed = 1; seed <= seeds; ++seed) {
            if (is_cancelled(command_cancel_flag()))
                throw CommandError("cancelled", "play.tune was cancelled.",
                                   "Nothing was changed in the project; the copy in .factoria/tune/ is removed.");
            if (std::chrono::duration<double>(std::chrono::steady_clock::now() - started).count() > budget) {
                budgetReached = true;
                break;
            }
            Json args = runArgs;
            args["seed"] = seed;
            const Json r = (runner ? runner : PlayTuneRunner(play_auto_in_child))(copyDir, args, command_cancel_flag());
            const std::string ended = r.value("ended", std::string("unknown"));
            const double gs =
                r.contains("gameSeconds") && r["gameSeconds"].is_number() ? r["gameSeconds"].get<double>() : 0.0;
            Json one = Json::object({{"seed", seed}, {"ended", ended}, {"gameSeconds", round3(gs)}});
            if (r.contains("score") && r["score"].is_number()) {
                one["score"] = r["score"];
                combo.score += r["score"].get<double>();
                ++combo.scored;
            }
            if (ended == "won") {
                ++combo.won;
                combo.wonSeconds += gs;
                ++sawEnd;
            } else if (ended == "lost") {
                ++combo.lost;
                ++sawEnd;
            } else if (ended == "timeout") {
                ++combo.timeout;
            } else {
                ++combo.other;
            }
            combo.runs.push_back(std::move(one));
        }
        combo.done = !budgetReached;
    }

    if (sawEnd == 0 && !budgetReached)
        throw CommandError(
            "failed",
            std::format("none of the {} runs ended \"won\" or \"lost\", so there is no win rate to tune.",
                        combos * std::size_t(seeds)),
            "play.auto reports a result when the bot's hook returns { end: \"won\" | \"lost\" } (scripts/autoplay.js, "
            "docs/SCRIPTING.md \"The bot\") "
            "or the game calls game.phase(name, { ends: \"won\" | \"lost\" }). Add one, or give more `seconds` if the "
            "level is only too slow to finish.");

    Json out = Json::object();
    Json list = Json::array();
    int best = -1, closest = -1;
    double bestMid = 0, closestDist = 0;
    int skipped = 0;
    for (std::size_t c = 0; c < all.size(); ++c) {
        const Combo& combo = all[c];
        if (!combo.done) {
            ++skipped;
            continue;
        }
        const double rate = double(combo.won) / double(seeds);
        const bool haveTime = combo.won > 0;
        const double meanTime = haveTime ? combo.wonSeconds / combo.won : 0.0;
        bool fits = rate >= winRange.first - 1e-9 && rate <= winRange.second + 1e-9;
        if (fits && hasTime) fits = haveTime && meanTime >= timeRange.first && meanTime <= timeRange.second;
        double dist =
            rate < winRange.first ? winRange.first - rate : (rate > winRange.second ? rate - winRange.second : 0.0);
        if (hasTime) {
            if (!haveTime)
                dist += 1.0;
            else if (meanTime < timeRange.first)
                dist += (timeRange.first - meanTime) / std::max(1.0, timeRange.second);
            else if (meanTime > timeRange.second)
                dist += (meanTime - timeRange.second) / std::max(1.0, timeRange.second);
        }
        Json values = Json::array();
        for (std::size_t k = 0; k < knobs.size(); ++k)
            values.push_back(Json::object(
                {{"path", knobs[k].file + "#" + knobs[k].pointer}, {"value", knobs[k].values[combo.pick[k]]}}));
        Json item = Json::object({{"index", int(c)},
                                  {"values", values},
                                  {"runs", int(seeds)},
                                  {"won", combo.won},
                                  {"lost", combo.lost},
                                  {"timeouts", combo.timeout},
                                  {"other", combo.other},
                                  {"winRate", round3(rate)},
                                  {"timeToWin", haveTime ? Json(round3(meanTime)) : Json(nullptr)},
                                  {"score", combo.scored ? Json(round3(combo.score / combo.scored)) : Json(nullptr)},
                                  {"fits", fits},
                                  {"seeds", combo.runs}});
        list.push_back(std::move(item));
        const double mid = std::abs(rate - (winRange.first + winRange.second) / 2.0);
        if (fits && (best < 0 || mid < bestMid - 1e-9)) {
            best = int(c);
            bestMid = mid;
        }
        if (closest < 0 || dist < closestDist - 1e-9) {
            closest = int(c);
            closestDist = dist;
        }
    }
    out["combinations"] = list;
    out["knobs"] = int(knobs.size());
    out["seeds"] = int(seeds);
    out["seconds"] = seconds;
    out["fits"] = best >= 0;
    out["budgetReached"] = budgetReached;
    out["skippedCombinations"] = skipped;
    const int pick = best >= 0 ? best : closest;
    if (pick >= 0) {
        Json edits = Json::array();
        for (std::size_t k = 0; k < knobs.size(); ++k)
            edits.push_back(Json::object({{"file", knobs[k].file},
                                          {"pointer", knobs[k].pointer},
                                          {"value", knobs[k].values[all[std::size_t(pick)].pick[k]]}}));
        out["best"] = Json::object({{"index", pick}, {"fitsTarget", best >= 0}, {"edits", edits}});
    } else {
        out["best"] = nullptr;
    }
    std::string next;
    if (best >= 0)
        next = "Combination " + std::to_string(best) +
               " fits the target; apply `best.edits` (file, JSON pointer, value) to the project's files yourself: "
               "play.tune never changes them.";
    else if (pick >= 0)
        next = "No combination fits the target; `best` is the closest one (fitsTarget false). Widen the values around "
               "it and tune again.";
    else
        next = "The time budget ended before one combination was played; raise budgetSeconds or lower seeds, seconds "
               "or the number of values.";
    if (budgetReached && pick >= 0)
        next += " The budget ended the run: " + std::to_string(skipped) + " combination(s) were not played.";
    out["next"] = next;
    Json notes = Json::array();
    // Trust is per project folder (fa/tooling/project_trust.h): the copy is another folder, so its native plugins are not loaded.
    if (auto text = tooling_detail::read_file(fs::os_path(root / "factoria.json"))) {
        const Json project = parse_json_lenient(*text);
        if (project.is_object() && project.contains("plugins") && !project["plugins"].empty())
            notes.push_back("The project declares native plugins; the copy that was played is a different folder, "
                            "which has no project trust, so the plugins were not loaded in these runs.");
    }
    if (!notes.empty()) out["notes"] = notes;
    if (!run.remove()) out["leftover"] = ".factoria/tune/" + fs::path_to_utf8(run.dir.filename());
    return out;
}

void register_play_tune_commands(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo c;
    c.name = "play.tune";
    c.category = "play";
    c.readOnly = false;
    c.summary = "Let bots tune a level: try values of numbers in your scenes and prefabs, play each combination with "
                "several seeds "
                "(play.auto) and report the win rate and time to win, and the values that fit your target.";
    c.description =
        "Use it to find the enemy health, speed or timer that makes a level winnable about as often as you want. Each "
        "knob is "
        "{path: \"<file>#/json/pointer\", values: [..] or {min, max, steps}}: a field that already exists in a project "
        "file "
        "(a scene, prefab or settings JSON). Every combination of the values (at most 64, at most 300 runs: "
        "combinations x seeds) "
        "is played by play.auto with seeds 1..`seeds` for up to `seconds` GAME seconds, each in a child process. The "
        "knobs are "
        "changed in a temporary copy of the project in .factoria/tune/run-<n>/ (without exports, builds, .git and old "
        "sessions), "
        "which is removed at the end: the project is never modified. " FA_COMMAND_DETAILS
        "Returns {combinations: [{index, values, runs, "
        "won, lost, "
        "timeouts, other, winRate, timeToWin (mean game seconds of the won runs, null without a win), score, fits, "
        "seeds}], fits, "
        "best: {index, fitsTarget, edits: [{file, pointer, value}]}, budgetReached, skippedCombinations, next, notes?, "
        "leftover?}. `target` is "
        "{winRate: [low, high], timeToWin?: [low, high]}: `best` is the fitting combination with the win rate nearest "
        "the middle of "
        "the range (the first one on a tie), or the closest one when none fits (fitsTarget false). Apply `edits` "
        "yourself. The game "
        "needs an end play.auto can see (the bot hook returns { end }, or game.phase(name, { ends }), "
        "docs/SCRIPTING.md \"The bot\"): "
        "when no run ends won or lost the command fails and says so. The result depends on the game and the seeds, "
        "never on the "
        "speed of the machine; `budgetSeconds` (default 1800, real time) is a safety net (it counts the copy of the "
        "project) that stops after the current seed, drops the "
        "combination it was in (counted in skippedCombinations) and reports the finished ones; `leftover` names a copy "
        "that could "
        "not be removed. Example: {\"knobs\":[{\"path\":\"prefabs/boss.prefab.json#/components/Health/max\",\"values\":"
        "{\"min\":50,\"max\":200,\"steps\":4}}],\"seeds\":5,\"seconds\":120,\"target\":{\"winRate\":[0.6,0.8]}}"
        ". Details: docs/DEBUGGING.md, \"Tune a level with bots\".";
    c.inputSchema =
        Json::parse(R"({"type":"object","additionalProperties":false,"required":["knobs","target"],"properties":{
        "knobs":{"type":"array","minItems":1,"maxItems":8,"description":"The numbers to tune.","items":{"type":"object","additionalProperties":false,"required":["path","values"],"properties":{
            "path":{"type":"string","description":"\"<project-relative file>#/json/pointer\" of an existing field, e.g. scenes/level1.scene.json#/entities/0/components/Health/max."},
            "values":{"description":"A list of values (1 to 32, the type of the field) or a range {min, max, steps} of numbers (steps 2 to 32, both ends included).","oneOf":[{"type":"array","minItems":1,"maxItems":32},{"type":"object","required":["min","max","steps"],"properties":{"min":{"type":"number"},"max":{"type":"number"},"steps":{"type":"integer","minimum":2,"maximum":32}}}]}}}},
        "target":{"type":"object","required":["winRate"],"description":"What a good level looks like.","properties":{
            "winRate":{"type":"array","items":{"type":"number","minimum":0,"maximum":1},"minItems":2,"maxItems":2,"description":"[low, high] share of runs that end won, 0 to 1."},
            "timeToWin":{"type":"array","items":{"type":"number","minimum":0,"maximum":3600},"minItems":2,"maxItems":2,"description":"Optional [low, high] mean game seconds of the won runs."}}},
        "seeds":{"type":"integer","minimum":1,"maximum":20,"default":3,"description":"Each combination is played with seeds 1..seeds."},
        "seconds":{"type":"number","minimum":0.1,"maximum":3600,"default":60,"description":"Game seconds one run plays at most (play.auto's seconds)."},
        "scene":{"type":"string","description":"Project-relative scene to start in (play.auto's scene; default the mainScene)."},
        "speed":{"type":"integer","minimum":1,"maximum":8,"description":"play.auto's speed: fixed steps per frame."},
        "bot":{"type":"string","enum":["auto","hook","explorer"],"description":"play.auto's bot."},
        "stuckSeconds":{"type":"number","minimum":0.5,"maximum":3600,"description":"play.auto's stuckSeconds."},
        "budgetSeconds":{"type":"number","minimum":1,"maximum":86400,"default":1800,"description":"Real seconds the whole tuning may take; a safety net that counts the copy; it stops after the current seed and reports the finished combinations."}}})");
    registry.add(c, [projectDir](const Json& a) { return run_play_tune(a, projectDir, {}); });
    // It runs play.auto on a copy under .factoria/tune/ and never writes anywhere else.
    registry.declare_capabilities("play.tune", capability_sets::changes_state());
}

}  // namespace fa
