// The classic methods of tilemap.generate: see level_gen_classic.h.
#include "level_gen_classic.h"

#include <algorithm>
#include <cmath>
#include <set>
#include <utility>

#include "fa/core/strings.h"
#include "fa/core/utf8.h"

namespace fa::level_gen_detail {

namespace {

using levelgen::LevelCell;
using levelgen::LevelMethod;

const std::vector<std::string>& method_names() {
    static const std::vector<std::string> names{"wfc", "rooms", "caves", "walk", "maze"};
    return names;
}

const char* const kKinds[4] = {"wall", "floor", "corridor", "door"};  // the order of levelgen::LevelCell

// Memory a classic level holds per cell besides the checks: the symbol grid (4 bytes), the layout (1), the generator's own arrays (up to
// about 40 with the vectors' spare capacity), the preview rows. Kept in step with the reachability and place estimates of wfc_commands.cpp.
constexpr std::uint64_t kClassicBytesPerCell = 96, kReachBytesPerCell = 64, kPlaceBytesPerCell = 160;

// ---- the options object of the method: {minRoomSize, ...}, every key camelCase, every error with its JSON pointer
class OptionReader {
public:
    OptionReader(const Json& a, const std::string& method, std::initializer_list<const char*> known)
        : base_("/" + method) {
        if (!a.contains(method)) return;
        const Json& o = a[method];
        if (!o.is_object())
            bad_arg("'" + base_ + "' must be an object with the options of the " + method + " method, got " +
                        describe_json_value(o),
                    "Example: \"" + method + "\": {}. Leave it out for the defaults.");
        std::vector<std::string> names;
        for (const char* k : known) names.push_back(k);
        for (auto it = o.begin(); it != o.end(); ++it)
            if (std::find(names.begin(), names.end(), it.key()) == names.end())
                bad_arg("Unknown option '" + base_ + "/" + it.key() + "'. " + did_you_mean(it.key(), names),
                        "The options of " + method + " are: " + join(names, ", ") + ".");
        obj_ = &o;
    }

    bool has(const char* key) const { return obj_ && obj_->contains(key); }

    long long integer(const char* key, long long fallback, const std::string& hint) const {
        if (!has(key)) return fallback;
        long long v = 0;
        if (!whole_number((*obj_)[key], v) || v < -1'000'000'000 || v > 1'000'000'000)
            bad_arg("'" + base_ + "/" + key + "' must be a whole number, got " + describe_json_value((*obj_)[key]),
                    hint);
        return v;
    }
    int small(const char* key, int fallback, const std::string& hint) const {
        return int(integer(key, fallback, hint));
    }
    double number(const char* key, double fallback, const std::string& hint) const {
        if (!has(key)) return fallback;
        const Json& v = (*obj_)[key];
        if (!v.is_number())
            bad_arg("'" + base_ + "/" + key + "' must be a number, got " + describe_json_value(v), hint);
        return v.get<double>();
    }
    bool boolean(const char* key, bool fallback, const std::string& hint) const {
        if (!has(key)) return fallback;
        const Json& v = (*obj_)[key];
        if (!v.is_boolean())
            bad_arg("'" + base_ + "/" + key + "' must be true or false, got " + describe_json_value(v), hint);
        return v.get<bool>();
    }
    std::string text(const char* key, const std::string& fallback, const std::string& hint) const {
        if (!has(key)) return fallback;
        const Json& v = (*obj_)[key];
        if (!v.is_string())
            bad_arg("'" + base_ + "/" + key + "' must be a string, got " + describe_json_value(v), hint);
        return v.get<std::string>();
    }

private:
    static std::string join(const std::vector<std::string>& v, const char* sep) {
        std::string out;
        for (std::size_t i = 0; i < v.size(); ++i) out += (i ? sep : "") + v[i];
        return out;
    }
    std::string base_;
    const Json* obj_ = nullptr;
};

// The pointer of the field a validate_level_options error names ("level generator 'rooms': minRoomSize is 99 ..."), or "".
std::string pointer_of(const std::string& message, const std::string& method, const std::vector<std::string>& options) {
    const std::size_t at = message.find("': ");
    if (at == std::string::npos) return {};
    const std::size_t begin = at + 3, end = message.find(' ', begin);
    const std::string field = message.substr(begin, end == std::string::npos ? std::string::npos : end - begin);
    if (field == "width" || field == "height") return "/size";
    if (std::find(options.begin(), options.end(), field) != options.end()) return "/" + method + "/" + field;
    return {};
}

levelgen::LevelOptions parse_options(const Json& a, LevelMethod method, Json& echo, std::vector<std::string>& names) {
    levelgen::LevelOptions o;
    o.method = method;
    const std::string m = levelgen::level_method_name(method);
    echo = Json::object();
    switch (method) {
        case LevelMethod::Rooms: {
            names = {"minRoomSize", "maxRoomSize", "padding", "corridorWidth", "loops", "doors"};
            OptionReader r(a, m, {"minRoomSize", "maxRoomSize", "padding", "corridorWidth", "loops", "doors"});
            o.rooms.minRoomSize =
                r.small("minRoomSize", o.rooms.minRoomSize, "Smallest side of a room in cells, 2..64 (default 4).");
            o.rooms.maxRoomSize = r.small("maxRoomSize", std::max(o.rooms.maxRoomSize, o.rooms.minRoomSize),
                                          "Largest side of a room, minRoomSize..128 (default 10).");
            o.rooms.padding = r.small("padding", o.rooms.padding,
                                      "Wall cells kept around a room inside its partition, 1..8 (default 1).");
            o.rooms.corridorWidth =
                r.small("corridorWidth", o.rooms.corridorWidth, "Corridor width in cells, 1..3 (default 1).");
            o.rooms.loops = r.number("loops", o.rooms.loops,
                                     "A number from 0 (a tree of rooms) to 1 (try an extra link in every partition).");
            o.rooms.doors = r.boolean("doors", o.rooms.doors,
                                      "true turns the corridor cell where a corridor enters a room into a door cell.");
            echo = Json::object({{"minRoomSize", o.rooms.minRoomSize},
                                 {"maxRoomSize", o.rooms.maxRoomSize},
                                 {"padding", o.rooms.padding},
                                 {"corridorWidth", o.rooms.corridorWidth},
                                 {"loops", o.rooms.loops},
                                 {"doors", o.rooms.doors}});
            break;
        }
        case LevelMethod::Caves: {
            names = {"fill", "steps", "birth", "survive", "minRegion", "connect"};
            OptionReader r(a, m, {"fill", "steps", "birth", "survive", "minRegion", "connect"});
            o.caves.fill =
                r.number("fill", o.caves.fill,
                         "A number from 0 to 1: the fraction of the inside that starts as wall (default 0.45).");
            o.caves.steps = r.small("steps", o.caves.steps, "Smoothing passes, 0..20 (default 4).");
            o.caves.birth =
                r.small("birth", o.caves.birth,
                        "0..8: a floor cell becomes wall with at least this many wall neighbours of 8 (default 5).");
            o.caves.survive =
                r.small("survive", o.caves.survive,
                        "0..8: a wall cell stays wall with at least this many wall neighbours of 8 (default 4).");
            o.caves.minRegion = r.small("minRegion", o.caves.minRegion,
                                        "Regions with fewer cells than this are filled with wall (default 16).");
            const std::string connect =
                r.text("connect", levelgen::cave_connect_name(o.caves.connect), "\"join\" (default) or \"largest\".");
            auto c = levelgen::parse_cave_connect(connect);
            if (!c.ok()) bad_arg("'/caves/connect': " + c.error().message, c.error().hint);
            o.caves.connect = *c;
            echo = Json::object({{"fill", o.caves.fill},
                                 {"steps", o.caves.steps},
                                 {"birth", o.caves.birth},
                                 {"survive", o.caves.survive},
                                 {"minRegion", o.caves.minRegion},
                                 {"connect", levelgen::cave_connect_name(o.caves.connect)}});
            break;
        }
        case LevelMethod::Walk: {
            names = {"walkers", "coverage", "turnChance", "maxSteps", "roomChance", "roomMin", "roomMax"};
            OptionReader r(a, m, {"walkers", "coverage", "turnChance", "maxSteps", "roomChance", "roomMin", "roomMax"});
            o.walk.walkers = r.small("walkers", o.walk.walkers, "Walkers that take turns, 1..64 (default 3).");
            o.walk.coverage =
                r.number("coverage", o.walk.coverage,
                         "A number from 0.01 to 0.9: the fraction of the inside that ends as floor (default 0.4).");
            o.walk.turnChance = r.number("turnChance", o.walk.turnChance,
                                         "A number from 0 to 1: the chance per step to turn (default 0.25).");
            o.walk.maxSteps = r.integer("maxSteps", o.walk.maxSteps,
                                        "0 (default: 20 times the cells inside) or the most steps the walk takes.");
            o.walk.roomChance =
                r.number("roomChance", o.walk.roomChance,
                         "A number from 0 to 1: the chance per step to drop a room (0 = none, try 0.01).");
            o.walk.roomMin = r.small("roomMin", o.walk.roomMin, "Smallest side of a dropped room, 2..15 (default 3).");
            o.walk.roomMax = r.small("roomMax", std::max(o.walk.roomMax, o.walk.roomMin),
                                     "Largest side of a dropped room, roomMin..15 (default 5).");
            echo = Json::object({{"walkers", o.walk.walkers},
                                 {"coverage", o.walk.coverage},
                                 {"turnChance", o.walk.turnChance},
                                 {"maxSteps", o.walk.maxSteps},
                                 {"roomChance", o.walk.roomChance},
                                 {"roomMin", o.walk.roomMin},
                                 {"roomMax", o.walk.roomMax}});
            break;
        }
        case LevelMethod::Maze: {
            names = {"algorithm", "corridorWidth", "wallWidth", "braid"};
            OptionReader r(a, m, {"algorithm", "corridorWidth", "wallWidth", "braid"});
            const std::string algorithm = r.text("algorithm", levelgen::maze_algorithm_name(o.maze.algorithm),
                                                 "\"backtracker\" (default) or \"growingTree\".");
            auto alg = levelgen::parse_maze_algorithm(algorithm);
            if (!alg.ok()) bad_arg("'/maze/algorithm': " + alg.error().message, alg.error().hint);
            o.maze.algorithm = *alg;
            o.maze.corridorWidth =
                r.small("corridorWidth", o.maze.corridorWidth, "Corridor width in cells, 1..3 (default 1).");
            o.maze.wallWidth = r.small("wallWidth", o.maze.wallWidth, "Wall thickness in cells, 1..3 (default 1).");
            o.maze.braid =
                r.number("braid", o.maze.braid, "A number from 0 (a perfect maze) to 1 (every dead end opened).");
            echo = Json::object({{"algorithm", levelgen::maze_algorithm_name(o.maze.algorithm)},
                                 {"corridorWidth", o.maze.corridorWidth},
                                 {"wallWidth", o.maze.wallWidth},
                                 {"braid", o.maze.braid}});
            break;
        }
    }
    return o;
}

// ---- the glyphs of the four kinds of cell
// Fills `sample` with the glyphs a classic level is made of and returns the symbol of each kind of cell (LevelCell order).
void build_glyphs(Engine::Impl& I, const Json& a, SampleData& sample, int symbolOf[4]) {
    const std::string example =
        "Example: \"legend\": {\"wall\": 0, \"floor\": 1}, or {\"wall\": {\"tile\": 0}, \"floor\": 1, "
        "\"corridor\": 2, \"door\": {\"tile\": 3, \"prefab\": \"prefabs/door.prefab.json\"}}.";
    if (!a.contains("legend") || !a["legend"].is_object())
        bad_arg("A classic method needs a `legend` that says which tile each kind of cell becomes",
                "Give {\"wall\": <tile>, \"floor\": <tile>} and optionally \"corridor\" and \"door\" (both default to "
                "floor). " +
                    example);
    const Json& legend = a["legend"];
    for (int k = 0; k < 2; ++k)
        if (!legend.contains(kKinds[k]))
            bad_arg(std::string("'/legend/") + kKinds[k] + "' is missing: a classic level has walls and floors",
                    "Give the tile of every kind of cell. " + example);
    // The other keys of the legend are glyphs, as in scene.place_ascii: markers for constraints.place, or names a kind may point at.
    Json extra = Json::object();
    for (auto it = legend.begin(); it != legend.end(); ++it) {
        bool kind = false;
        for (const char* k : kKinds) kind = kind || it.key() == k;
        if (!kind) extra[it.key()] = it.value();
    }
    if (a.contains("sample")) {
        Json sa = a;
        sa["legend"] = extra;
        sample = read_sample(I, sa);
        if (!sample.ascii)
            bad_arg("'/sample' of a classic method must be ASCII rows (or a file of them): a classic level is not "
                    "learned from a Tilemap",
                    "Leave `sample` out, or pass rows with a legend: its glyphs can then be named by the kinds in "
                    "`legend` and by `constraints`.");
    } else {
        Json mini = Json::object({{"rows", Json::array({"."})}, {"legend", extra}});
        if (a.contains("legendFrom")) mini["legendFrom"] = a["legendFrom"];
        sample.present = false;
        sample.ascii = true;
        sample.source = "the legend";
        sample.glyphs = read_ascii_sample(mini);
        // The one cell was only there to have rows: a '.' the legend does not define is not a glyph of this level.
        if (!sample.glyphs.glyphs.empty() && sample.glyphs.glyphs[0].legendEntry.is_null())
            sample.glyphs.glyphs.erase(sample.glyphs.glyphs.begin());
        sample.glyphs.cells.clear();
        sample.glyphs.width = 0;
        sample.glyphs.height = 0;
        sample.width = 0;
        sample.height = 0;
    }
    adopt_place_glyphs(sample, a);

    std::set<std::string> used;
    for (const AsciiSampleGlyph& g : sample.glyphs.glyphs) used.insert(g.glyph);
    for (const AsciiSampleGlyph& g : sample.glyphs.legendOnly) used.insert(g.glyph);
    auto free_glyph = [&]() {
        for (const char* c = "#.,+=*~^:;-_|!?%$&"; *c; ++c)
            if (!used.count(std::string(1, *c))) return std::string(1, *c);
        for (char32_t cp = 0x100;; ++cp)
            if (!used.count(utf8_encode(cp))) return utf8_encode(cp);
    };
    std::vector<std::pair<Json, int>> made;
    for (int k = 0; k < 4; ++k) {
        const std::string pointer = std::string("/legend/") + kKinds[k];
        if (!legend.contains(kKinds[k])) {  // corridor and door default to the floor
            symbolOf[k] = symbolOf[1];
            continue;
        }
        const Json& v = legend[kKinds[k]];
        if (v.is_string()) {  // the glyph of the sample or of the legend this kind is
            const std::string name = v.get<std::string>();
            int found = -1;
            for (std::size_t i = 0; i < sample.glyphs.glyphs.size() && found < 0; ++i)
                if (sample.glyphs.glyphs[i].glyph == name) found = int(i);
            if (found < 0) {
                for (const AsciiSampleGlyph& g : sample.glyphs.legendOnly)
                    if (g.glyph == name) {
                        sample.glyphs.glyphs.push_back(g);
                        found = int(sample.glyphs.glyphs.size()) - 1;
                        break;
                    }
            }
            if (found < 0) {
                std::vector<std::string> names(used.begin(), used.end());
                bad_arg("'" + pointer + "' names the glyph '" + name +
                            "', which neither `legend` nor `sample` defines. " + did_you_mean(name, names),
                        "Name a glyph defined next to the kinds in `legend` (e.g. \"legend\": {\"#\": 0, \"wall\": "
                        "\"#\"}), or give a tile number or an entry like {tile, prefab}.");
            }
            sample.glyphs.glyphs[std::size_t(found)].placeOnly = false;
            symbolOf[k] = found;
            continue;
        }
        if (!v.is_number_integer() && !v.is_object())
            bad_arg("'" + pointer +
                        "' must be a tile number, an entry like {\"tile\": 3, \"prefab\": "
                        "\"prefabs/door.prefab.json\"} or the name of a glyph, got " +
                        describe_json_value(v),
                    example);
        bool reuse = false;
        for (const auto& m : made)
            if (m.first == v) {
                symbolOf[k] = m.second;
                reuse = true;
                break;
            }
        if (reuse) continue;
        const std::string c = free_glyph();
        used.insert(c);
        AsciiSample one;
        try {
            one = read_ascii_sample(Json::object({{"rows", Json::array({c})}, {"legend", Json::object({{c, v}})}}));
        } catch (const CommandError& e) {
            bad_arg("'" + pointer + "': " + e.what(), e.hint);
        }
        sample.glyphs.glyphs.push_back(one.glyphs.at(0));
        symbolOf[k] = int(sample.glyphs.glyphs.size()) - 1;
        made.push_back({v, symbolOf[k]});
    }
}

}  // namespace

void classic_glyphs(Engine::Impl& I, const Json& a, SampleData& sample, int symbolOf[4]) {
    build_glyphs(I, a, sample, symbolOf);
}

std::string method_arg(const Json& a) {
    const std::string hint = "\"wfc\" (the default) learns a sample; \"rooms\", \"caves\", \"walk\" and \"maze\" are "
                             "the classic generators.";
    if (!a.contains("method")) return "wfc";
    if (!a["method"].is_string())
        bad_arg("'method' must be one of \"wfc\", \"rooms\", \"caves\", \"walk\", \"maze\", got " +
                    describe_json_value(a["method"]),
                hint);
    const std::string name = a["method"].get<std::string>();
    for (const std::string& n : method_names())
        if (n == name) return name;
    bad_arg("Unknown method '" + name + "'. " + did_you_mean(name, method_names()), hint);
}

bool is_classic_method(const std::string& method) { return method != "wfc"; }

void check_method_arguments(const Json& a, const std::string& method) {
    if (is_classic_method(method)) {
        // The command layer fills in the schema's defaults (model "overlapping", n 3, symmetry 1, periodic false) before this runs, so
        // a key still holding its default says nothing; only one the caller changed (or periodicInput, terrains: no default) is refused.
        auto given = [&](const char* key) {
            if (!a.contains(key)) return false;
            const Json& v = a[key];
            if (std::string(key) == "model") return !(v.is_string() && v.get<std::string>() == "overlapping");
            if (std::string(key) == "n") return !(v.is_number_integer() && v.get<long long>() == 3);
            if (std::string(key) == "symmetry") return !(v.is_number_integer() && v.get<long long>() == 1);
            if (std::string(key) == "periodic") return !(v.is_boolean() && !v.get<bool>());
            return true;
        };
        for (const char* key : {"model", "n", "symmetry", "periodic", "periodicInput", "terrains"})
            if (given(key))
                bad_arg(
                    std::string("'/") + key + "' belongs to the wfc method, but 'method' is \"" + method + "\"",
                    std::string("Remove '") + key +
                        "' (a classic method needs no sample model), or use \"method\": \"wfc\" to learn a sample.");
        for (const char* other : {"rooms", "caves", "walk", "maze"})
            if (method != other && a.contains(other))
                bad_arg(std::string("'/") + other + "' holds the options of the " + other +
                            " method, but 'method' is \"" + method + "\"",
                        "Give the options of \"" + method + "\" in '" + method +
                            "' (an object), or set \"method\": \"" + other + "\".");
        return;
    }
    for (const char* key : {"rooms", "caves", "walk", "maze"})
        if (a.contains(key))
            bad_arg(std::string("'/") + key +
                        "' holds the options of a classic method, but 'method' is \"wfc\" (the default)",
                    std::string("Add \"method\": \"") + key + "\", or remove '" + key + "'.");
    // The schema's default fills `preview` in as false: only a true one is a mistake.
    if (a.contains("preview") && a["preview"].is_boolean() && a["preview"].get<bool>())
        bad_arg("'/preview' belongs to the classic methods (rooms, caves, walk, maze): the wfc solver has no level to "
                "show until it is done",
                "Remove it, or use a classic `method`.");
}

std::unique_ptr<ClassicRun> ClassicRun::create(Engine::Impl& I, const Json& a, const std::string& method,
                                               const ClassicCommon& common, SampleData& sample, ModelView& view,
                                               Constraints& cons, ReachSpec& reach) {
    std::unique_ptr<ClassicRun> run(new ClassicRun());
    ClassicRun& r = *run;
    auto parsed = levelgen::parse_level_method(method);
    if (!parsed.ok()) bad_arg(parsed.error().message, parsed.error().hint);
    std::vector<std::string> optionNames;
    r.method_ = method;
    r.options_ = parse_options(a, *parsed, r.optionsJson_, optionNames);
    if (auto ok = levelgen::validate_level_options(r.options_, common.width, common.height); !ok.ok()) {
        const std::string pointer = pointer_of(ok.error().message, method, optionNames);
        bad_arg((pointer.empty() ? std::string() : "'" + pointer + "': ") + ok.error().message, ok.error().hint);
    }
    r.width_ = common.width;
    r.height_ = common.height;
    r.seed_ = common.seed;
    r.maxAttempts_ = common.maxAttempts;
    r.maxWork_ = common.maxWork;

    // Memory first: nothing below allocates per cell.
    const std::uint64_t cells = std::uint64_t(common.width) * std::uint64_t(common.height);
    const std::uint64_t checkBytes =
        (a.contains("reachability") ? cells * kReachBytesPerCell : 0u) +
        (a.contains("constraints") && a["constraints"].is_object() && a["constraints"].contains("place")
             ? cells * kPlaceBytesPerCell
             : 0u);
    const std::uint64_t mine = cells * kClassicBytesPerCell + checkBytes;
    if (mine + common.heldBytes > wfc::kWfcMemoryBudget) {
        const std::string held = common.heldBytes > 0 ? " (" + std::to_string(common.heldBytes / (1024 * 1024)) +
                                                            " MB are held by other generations still running)"
                                                      : "";
        bad_arg("Generating " + std::to_string(common.width) + " x " + std::to_string(common.height) +
                    " cells with the " + method + " method needs about " + std::to_string(mine / (1024 * 1024)) +
                    " MB, but the limit is " + std::to_string(wfc::kWfcMemoryBudget / (1024 * 1024)) + " MB" + held,
                "Make the level smaller (`size`), drop `reachability` or `constraints.place` (they hold grids of their "
                "own), or wait for a running generation to finish.");
    }
    r.memoryBytes_ = mine;

    build_glyphs(I, a, sample, r.symbolOf_);
    view = glyph_model_view(sample);
    cons = parse_constraints(a, view, common.width, common.height);
    // The outer ring of every classic level is wall: a rule that asks for anything else there (a `border` of floor, a `fixed` floor cell
    // in row 0) can never hold, so it is refused now and not after every attempt.
    const int wallSymbol = r.symbolOf_[int(levelgen::LevelCell::Wall)];
    for (const wfc::CellRule& rule : cons.cellRules) {
        const bool ring = rule.x == 0 || rule.y == 0 || rule.x == common.width - 1 || rule.y == common.height - 1;
        if (ring && std::find(rule.allowed.begin(), rule.allowed.end(), wallSymbol) == rule.allowed.end())
            bad_arg(rule.label + ": cell " + cell_text(rule.x, rule.y) +
                        " is on the outer ring of the level, which a classic method always makes wall, so it can never "
                        "hold what "
                        "this rule asks for",
                    "Ask for the wall tile on the outer ring (or drop this rule), or put the cell inside the level. A "
                    "`border` of "
                    "floor cannot be met: every classic level has a wall ring.");
    }
    reach = parse_reachability(a, view, sample, common.into, cons, common.width, common.height);
    r.sample_ = &sample;
    r.cons_ = &cons;
    r.reach_ = &reach;
    return run;
}

void ClassicRun::start_attempt() {
    auto g = levelgen::LevelGenerator::create(options_, width_, height_, wfc::derive_attempt_seed(seed_, attempt_));
    if (!g.ok())
        throw CommandError("invalid_argument", g.error().message,
                           g.error().hint);  // validated in create(): not expected
    gen_ = std::move(*g);
}

bool ClassicRun::step(std::int64_t work) {
    if (finished_) return true;
    work = std::max<std::int64_t>(work, 1);
    while (true) {
        if (!gen_) start_attempt();
        const std::int64_t before = gen_->work();
        const bool done = gen_->step(work);
        work -= std::max<std::int64_t>(gen_->work() - before, 1);
        if (!done) {
            if (work_total() > maxWork_) {
                overWork_ = true;
                return false;
            }
            if (work <= 0) return false;
            continue;
        }
        // The generator is finished: the constraints and the reachability check judge its grid, as they judge the solver's.
        const levelgen::LevelLayout& layout = gen_->layout();
        std::vector<int> grid(layout.cells.size());
        for (std::size_t i = 0; i < grid.size(); ++i) grid[i] = symbolOf_[int(layout.cells[i])];
        const SampleData& sample = *sample_;
        GridJudgement j = judge_filled_grid(
            grid, wfc::derive_attempt_seed(seed_, attempt_), *cons_, *reach_, width_, height_,
            int(sample.glyphs.glyphs.size()),
            [&sample](int symbol) { return sample.glyphs.glyphs[std::size_t(symbol)].tile; }, {},
            [&sample](int symbol) {
                const AsciiSampleGlyph& g = sample.glyphs.glyphs[std::size_t(symbol)];
                return "'" + g.glyph + "'" + (g.tile >= 0 ? " (tile " + std::to_string(g.tile) + ")" : "");
            });
        banked_ += gen_->work() + j.work + std::int64_t(grid.size());
        if (j.accepted) {
            layout_ = layout;
            cells_ = std::move(grid);
            judgement_ = std::move(j);
            gen_.reset();
            finished_ = true;
            return true;
        }
        ++rejected_;
        lastWhy_ = j.why;
        gen_.reset();
        ++attempt_;
        if (attempt_ >= maxAttempts_)
            throw CommandError(
                "generation_failed",
                "tilemap.generate (method " + method_ + ") gave up after " + std::to_string(maxAttempts_) +
                    " attempt(s): every level was refused. The last one: " + lastWhy_,
                "Loosen the rule that refused it (`constraints`, `reachability`), raise `maxAttempts` (now " +
                    std::to_string(maxAttempts_) + ", up to " + std::to_string(wfc::kMaxAttempts) +
                    "), or change the options or the size so the level can satisfy it.");
        if (banked_ > maxWork_) {
            overWork_ = true;
            return false;
        }
        work -= j.work;
        if (work <= 0) return false;
    }
}

double ClassicRun::progress() const {
    if (finished_) return 1.0;
    // Like the solver: the first attempt covers 0 to 0.8 of the bar, each retry a quarter of what is left, so it never goes down.
    double base = 0.0, span = 0.8;
    for (int k = 0; k < attempt_; ++k) {
        base += span;
        span = (1.0 - base) * 0.25;
    }
    const double p = base + span * (gen_ ? std::min(gen_->progress(), 1.0) : 0.0);
    lastProgress_ = std::min(std::max(p, lastProgress_), 0.999);
    return lastProgress_;
}

int ClassicRun::attempts() const { return attempt_ + (finished_ || gen_ ? 1 : 0); }

Json ClassicRun::rows_of(const std::vector<int>& symbols) const {
    Json rows = Json::array();
    for (int y = 0; y < height_; ++y) {
        std::string row;
        for (int x = 0; x < width_; ++x)
            row += sample_->glyphs.glyphs[std::size_t(symbols[std::size_t(y) * std::size_t(width_) + std::size_t(x)])]
                       .glyph;
        rows.push_back(row);
    }
    return rows;
}

Json ClassicRun::preview_rows() const {
    if (finished_) return rows_of(cells_);
    if (!gen_) return Json();
    const levelgen::LevelLayout& layout = gen_->layout();
    std::vector<int> symbols(layout.cells.size());
    for (std::size_t i = 0; i < symbols.size(); ++i) symbols[i] = symbolOf_[int(layout.cells[i])];
    return rows_of(symbols);
}

Json ClassicRun::layout_json() const {
    Json rooms = Json::array(), doors = Json::array(), links = Json::array(), deadEnds = Json::array();
    for (const levelgen::LevelRoom& room : layout_.rooms)
        rooms.push_back(Json::object(
            {{"id", room.id}, {"x", room.x}, {"y", room.y}, {"w", room.w}, {"h", room.h}, {"cells", room.cells}}));
    for (const levelgen::LevelDoor& d : layout_.doors)
        doors.push_back(Json::object({{"x", d.x}, {"y", d.y}, {"roomA", d.roomA}, {"roomB", d.roomB}}));
    for (const levelgen::LevelLink& l : layout_.links)
        links.push_back(Json::object({{"roomA", l.roomA}, {"roomB", l.roomB}, {"loop", l.loop}}));
    for (const levelgen::LevelPoint& p : layout_.deadEnds) deadEnds.push_back(Json::object({{"x", p.x}, {"y", p.y}}));
    return Json::object({{"method", method_},
                         {"options", optionsJson_},
                         {"attempt", attempt_ + 1},
                         {"rooms", rooms},
                         {"doors", doors},
                         {"links", links},
                         {"deadEnds", deadEnds}});
}

}  // namespace fa::level_gen_detail
