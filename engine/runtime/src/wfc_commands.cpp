// tilemap.generate: a level made from an example (Wave Function Collapse). The algorithm and its determinism rules live in
// fa/scene/wfc.h; this file reads the sample (a Tilemap entity or ASCII rows in the format of scene.place_ascii), checks the
// arguments with errors that teach, runs the generator and writes the result into a Tilemap and/or returns it as ASCII rows.
#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <functional>
#include <limits>
#include <map>
#include <memory>
#include <queue>
#include <set>
#include <string>
#include <vector>

#include "engine_impl.h"
#include "level_gen_classic.h"
#include "level_gen_common.h"
#include "fa/core/fs.h"
#include "fa/core/math.h"
#include "fa/core/perf.h"
#include "fa/core/strings.h"
#include "fa/core/utf8.h"
#include "fa/physics/nav.h"
#include "fa/scene/autotile.h"
#include "fa/scene/tilemap.h"
#include "fa/scene/wfc.h"

namespace fa {

using namespace level_gen_detail;

namespace {

constexpr int kDefaultMaxAttempts = 10;
constexpr int kDefaultConstraintAttempts =
    50;  // with constraints or reachability a refused grid is common: more attempts
constexpr long long kDefaultMaxWork =
    600'000'000;  // units of work (wfc::GenStats::work) over all attempts: the cap a result depends on (about 16 s of Debug CPU)
constexpr long long kMaxWorkLimit = 100'000'000'000;
constexpr double kDefaultMaxSeconds =
    1800.0;  // CPU seconds of the process: a pure safety net, about 100 times what kDefaultMaxWork takes (16 s of Debug CPU), so no slow machine reaches it first
constexpr double kMaxSecondsLimit = 86400.0;  // a day: kMaxWorkLimit at the rate of a slow machine fits well inside it
constexpr std::int64_t kFrameWork =
    500'000;  // default work of one tilemap.generate_step (the script API: per frame without a window)
constexpr std::int64_t kStepWork = 1 << 16;  // work per step() call: the caps are checked between calls

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}
void parse_size(const Json& a, int& w, int& h) {
    const std::string hint = "Give the output size in cells: [width, height], {\"width\": 64, \"height\": 40} or one "
                             "number for a square. Each side is 1.." +
                             std::to_string(wfc::kMaxOutputSide) + ".";
    if (!a.contains("size")) bad_arg("Missing 'size'", hint);
    const Json& s = a["size"];
    long long x = 0, y = 0;
    auto bad = [&] {
        bad_arg("'size' must be [width, height], {width, height} or one whole number, got " + describe_json_value(s),
                hint);
    };
    if (s.is_array()) {
        if (s.size() != 2 || !whole_number(s[0], x) || !whole_number(s[1], y)) bad();
    } else if (s.is_object()) {
        if (!s.contains("width") || !s.contains("height") || !whole_number(s["width"], x) ||
            !whole_number(s["height"], y))
            bad();
    } else if (whole_number(s, x)) {
        y = x;
    } else {
        bad();
    }
    if (x < 1 || y < 1 || x > wfc::kMaxOutputSide || y > wfc::kMaxOutputSide)
        bad_arg("'size' is " + std::to_string(x) + " x " + std::to_string(y) + " but each side must be between 1 and " +
                    std::to_string(wfc::kMaxOutputSide),
                hint);
    w = int(x);
    h = int(y);
}

std::string one_decimal(double v) {
    char buf[32];
    std::snprintf(buf, sizeof buf, "%.1f", v);
    return buf;
}

[[noreturn]] void throw_error(const Error& e) { throw CommandError("invalid_argument", e.message, e.hint); }

// ------------------------------------------------------------------------------------------------------------ one generation
// Everything a generation holds from the moment its arguments are checked to the moment its level is written. The command
// `tilemap.generate` creates one and runs it to the end; the script API (`tilemap.generate` in a Behaviour) keeps it in
// Engine::Impl::wfcJobs and advances it a little every frame through tilemap.generate_step. Not copyable or movable: `view`
// points at the members next to it and the reachability check at the object itself.
struct GenRun {
    // the arguments
    std::string model;
    bool tiled = false;
    int width = 0, height = 0, n = 3, symmetry = 1;
    long long maxWork = kDefaultMaxWork, seedValue = 0;
    double maxSeconds = kDefaultMaxSeconds;
    bool hasInto = false, wantRows = true;
    Entity intoEntity;
    // what was read and built from them
    SampleData sample;
    std::vector<std::string> warnings;
    std::shared_ptr<wfc::PatternModel> patternModel;
    std::vector<int> symbolTile;  // symbol id -> tile value (tile-valued symbols)
    std::vector<Terrain> terrains;
    ModelView view;
    Constraints cons;
    ReachSpec reach;
    std::shared_ptr<ReachCheck>
        reachCheck;  // the reachability check the generator runs on every finished grid (its report is the result's)
    std::shared_ptr<PlaceFinish>
        placeFinish;  // constraints.place: runs on every solved grid before the counts and the check (its report is the result's)
    std::unique_ptr<wfc::Generator> gen;  // the wfc method's solver (null for a classic method)
    std::string method = "wfc";
    bool preview = false;  // classic methods: every step result carries the rows as they are now
    std::unique_ptr<ClassicRun>
        classic;  // a classic method's run (declared after sample, cons and reach, which it points at)
    std::uint64_t memoryBytes =
        0;                    // what the solver may hold (wfc::estimate_generator_memory + the reachability check)
    double cpuSeconds = 0.0;  // CPU the process spent inside step_generation() calls of this generation
    std::uint64_t sceneGeneration =
        0;  // World::scene_generation() when it was created: a script generation belongs to that scene

    GenRun() = default;
    GenRun(const GenRun&) = delete;
    GenRun& operator=(const GenRun&) = delete;

    // The tiles a grid of symbols becomes: the sample's tiles, or the model's tile values re-tiled with the autotile rules.
    int tile_of_symbol(int symbol) const {
        return !tiled && sample.ascii ? sample.glyphs.glyphs[std::size_t(symbol)].tile
                                      : symbolTile[std::size_t(symbol)];
    }
    std::vector<int> tiles_of(const std::vector<int>& symbols) {
        std::vector<int> t(symbols.size(), -1);
        for (std::size_t i = 0; i < symbols.size(); ++i) t[i] = tile_of_symbol(symbols[i]);
        if (tiled) retile_terrain_grid(terrains, width, height, t);
        return t;
    }
};

constexpr std::size_t kMaxWfcJobs =
    8;  // generations a game may have running at once (their memory adds up: see held_bytes)

std::shared_ptr<GenRun> job_of(Engine::Impl& I, int id) {
    auto it = I.wfcJobs.find(id);
    return it == I.wfcJobs.end() ? nullptr : std::static_pointer_cast<GenRun>(it->second);
}

// A generation belongs to the scene that started it: after a load nobody can receive its level, so it is dropped (and its
// memory with it). Called by every command that starts or advances one.
void drop_stale_jobs(Engine::Impl& I) {
    const std::uint64_t now = I.world.scene_generation();
    for (auto it = I.wfcJobs.begin(); it != I.wfcJobs.end();) {
        if (std::static_pointer_cast<GenRun>(it->second)->sceneGeneration != now)
            it = I.wfcJobs.erase(it);
        else
            ++it;
    }
}

// The solver memory the running script generations hold: a new one has to fit beside them under wfc::kWfcMemoryBudget.
std::uint64_t held_bytes(Engine::Impl& I) {
    std::uint64_t sum = 0;
    for (const auto& kv : I.wfcJobs) sum += std::static_pointer_cast<GenRun>(kv.second)->memoryBytes;
    return sum;
}

// Checks the arguments of tilemap.generate, reads the sample, builds the model and the rules, and creates the generator, which
// has not taken a step yet. Throws CommandError for every mistake, before anything big is allocated.
std::shared_ptr<GenRun> prepare_generation(Engine::Impl& I, const Json& a) {
    auto run = std::make_shared<GenRun>();
    GenRun& r = *run;
    const std::uint64_t heldBytes = held_bytes(I);
    SampleData& sample = r.sample;
    std::vector<std::string>& warnings = r.warnings;
    std::shared_ptr<wfc::PatternModel>& patternModel = r.patternModel;
    std::vector<int>& symbolTile = r.symbolTile;
    std::vector<Terrain>& terrains = r.terrains;
    ModelView& view = r.view;
    Constraints& cons = r.cons;
    ReachSpec& reach = r.reach;
    // ---- arguments
    const std::string method = method_arg(a);
    check_method_arguments(a, method);
    const bool classic = is_classic_method(method);
    if (a.contains("model") && !a["model"].is_string())
        bad_arg(
            "'model' must be the text \"overlapping\" or \"tiled\", got " + describe_json_value(a["model"]),
            "`overlapping` learns the n x n patterns of a sample; `tiled` uses the adjacency of the autotile rules.");
    const std::string model = a.value("model", std::string("overlapping"));
    if (model != "overlapping" && model != "tiled")
        bad_arg(
            "Unknown model '" + model + "'. " + did_you_mean(model, std::vector<std::string>{"overlapping", "tiled"}),
            "`overlapping` learns the n x n patterns of a sample; `tiled` uses the adjacency of the autotile rules.");
    const bool tiled = model == "tiled";
    int width = 0, height = 0;
    parse_size(a, width, height);
    // n and symmetry belong to the overlapping model: the tiled one ignores them, so they are not even checked there.
    int n = 3, symmetry = 1;
    if (!tiled) {
        n = int_arg(a, "n", 3, wfc::kMinPatternSize, wfc::kMaxPatternSize,
                    "n is the side of the learned windows: 2..5, usually 3. A bigger n copies larger pieces of the "
                    "sample, a smaller n mixes more freely.");
        symmetry = int_arg(a, "symmetry", 1, 1, 8,
                           "symmetry is 1 (as drawn), 2 (+ mirror), 4 (+ turns) or 8 (turns and mirrors).");
        if (a.contains("symmetry") && symmetry != 1 && symmetry != 2 && symmetry != 4 && symmetry != 8)
            bad_arg("'symmetry' is " + std::to_string(symmetry) + " but it must be 1, 2, 4 or 8",
                    "1 = as drawn, 2 = also mirrored left-right, 4 = also turned, 8 = turned and mirrored.");
    }
    const bool strict = a.contains("constraints") || a.contains("reachability");
    const int maxAttempts =
        int_arg(a, "maxAttempts", strict ? kDefaultConstraintAttempts : kDefaultMaxAttempts, 1, wfc::kMaxAttempts,
                "Each attempt restarts from the next derived seed. 10 is the default (50 with `constraints` or "
                "`reachability`, which refuse many grids); a few hundred only helps a very strict sample.");
    long long maxWork = kDefaultMaxWork;
    if (a.contains("maxWork") && (!whole_number(a["maxWork"], maxWork) || maxWork < 1 || maxWork > kMaxWorkLimit))
        bad_arg("'maxWork' must be a whole number between 1 and " + std::to_string(kMaxWorkLimit) + ", got " +
                    describe_json_value(a["maxWork"]),
                "It caps the work over all attempts (units: about one step of the inner loops; `stats.work` of an "
                "earlier run shows what a level needs). Default " +
                    std::to_string(kDefaultMaxWork) + ".");
    double maxSeconds = kDefaultMaxSeconds;
    if (a.contains("maxSeconds") && (!a["maxSeconds"].is_number() || a["maxSeconds"].get<double>() <= 0.0 ||
                                     a["maxSeconds"].get<double>() > kMaxSecondsLimit))
        bad_arg("'maxSeconds' must be a number of CPU seconds above 0 and up to " +
                    std::to_string(int(kMaxSecondsLimit)) + ", got " + describe_json_value(a["maxSeconds"]),
                "It is a safety net on the CPU time of the process (all threads; wall clock on the web build). "
                "`maxWork` is the cap that decides. Default " +
                    std::to_string(int(kDefaultMaxSeconds)) + ".");
    if (a.contains("maxSeconds")) maxSeconds = a["maxSeconds"].get<double>();
    const bool periodic = bool_arg(a, "periodic", false);
    const bool periodicInput = bool_arg(a, "periodicInput", periodic);
    long long seedValue = 0;
    if (a.contains("seed") && !whole_number(a["seed"], seedValue))
        bad_arg("'seed' must be a whole number, got " + describe_json_value(a["seed"]), "Example: \"seed\": 12345.");
    const std::uint64_t seed = std::uint64_t(seedValue);
    const bool hasInto = a.contains("into");
    if (hasInto && !a["into"].is_string())
        bad_arg("'into' must be the id of an entity with a Tilemap, got " + describe_json_value(a["into"]));
    const bool wantRows = bool_arg(a, "rows", !hasInto);

    Entity intoEntity;
    const Tilemap* into = nullptr;
    if (hasInto) {
        const std::string id = a["into"].get<std::string>();
        intoEntity = need_entity(I.world, a, "into");
        into = I.world.get<Tilemap>(intoEntity);
        if (!into)
            bad_arg("Entity '" + id + "' has no Tilemap component, so the level cannot be written into it",
                    "Pass the id of the entity that holds the Tilemap (scene.place_ascii names it 'tilemap'), or "
                    "leave `into` out to get the rows back.");
    }

    r.model = model;
    r.tiled = tiled;
    r.width = width;
    r.height = height;
    r.n = n;
    r.symmetry = symmetry;
    r.maxWork = maxWork;
    r.maxSeconds = maxSeconds;
    r.seedValue = seedValue;
    r.hasInto = hasInto;
    r.wantRows = wantRows;
    r.intoEntity = intoEntity;
    r.sceneGeneration = I.world.scene_generation();

    if (classic) {
        r.method = method;
        r.preview = bool_arg(a, "preview", false);
        ClassicCommon common;
        common.width = width;
        common.height = height;
        common.seed = seed;
        common.maxAttempts = maxAttempts;
        common.maxWork = maxWork;
        common.into = into;
        common.heldBytes = heldBytes;
        r.classic = ClassicRun::create(I, a, method, common, r.sample, r.view, r.cons, r.reach);
        r.memoryBytes = r.classic->memory_bytes();
        return run;
    }
    sample = read_sample(I, a);
    adopt_place_glyphs(sample, a);
    if (!tiled && !sample.present)
        bad_arg("The overlapping model needs a `sample` to learn from",
                "Pass `sample`: the id of an entity with a Tilemap, or ASCII rows with a `legend`, e.g. \"sample\": "
                "[\"#####\",\"#...#\",\"#####\"], \"legend\": {\"#\": 0}. "
                "To generate from autotile rules alone use \"model\": \"tiled\".");
    if (sample.present && (sample.width <= 0 || sample.height <= 0))
        bad_arg("The sample is empty: it has no cells", "Give a sample with a few rows and columns.");

    // ---- the model
    if (!tiled) {
        wfc::Sample s;
        s.width = sample.width;
        s.height = sample.height;
        if (sample.ascii) {
            s.cells = sample.glyphs.cells;
            s.symbolCount = int(sample.glyphs.glyphs.size());
        } else {
            std::map<int, int> symbolOf;
            for (int t : sample.tiles) {
                auto it = symbolOf.find(t);
                if (it == symbolOf.end()) {
                    it = symbolOf.emplace(t, int(symbolTile.size())).first;
                    symbolTile.push_back(t);
                }
                s.cells.push_back(it->second);
            }
            s.symbolCount = int(symbolTile.size());
        }
        wfc::OverlapOptions oo;
        oo.n = n;
        oo.symmetry = symmetry;
        oo.periodicInput = periodicInput;
        auto built = wfc::build_overlapping_model(s, oo);
        if (!built.ok()) throw_error(built.error());
        patternModel = *built;
    } else {
        Json rules = Json::array();
        std::string where;
        if (a.contains("terrains")) {
            rules = a["terrains"];
            where = "`terrains`";
        } else if (sample.present && !sample.ascii && sample.terrains.is_array() && !sample.terrains.empty()) {
            rules = sample.terrains;
            where = "the sample's Tilemap";
        } else if (into && into->terrains.is_array() && !into->terrains.empty()) {
            rules = into->terrains;
            where = "the `into` Tilemap";
        }
        if (!rules.is_array() || rules.empty())
            bad_arg(
                "The tiled model needs autotile rules (terrains) to know which tiles may touch, and none were found: " +
                    std::string(a.contains("terrains")
                                    ? "`terrains` is empty"
                                    : "the sample's Tilemap and the `into` Tilemap have no Tilemap.terrains"),
                "Add rules to the Tilemap: tilemap.set_terrains "
                "{\"id\":\"map\",\"path\":\"assets/art/ground.terrains.json\"} (image.tileset.build writes that file), "
                "or pass `terrains` here ([{\"name\":\"grass\",\"mode\":\"blob47\",\"first\":0}]). Or use \"model\": "
                "\"overlapping\", which needs only a sample.");
        auto parsed = parse_terrains(rules);
        if (!parsed.ok())
            bad_arg("The terrain rules of " + where + " are invalid: " + parsed.error().message, parsed.error().hint);
        terrains = *parsed;
        // The sample's tiles are counted by tile index: the rules list a tile once, the sample may hold it turned or flipped.
        std::map<int, std::uint32_t> counts;
        std::set<int> ruleTiles;
        std::set<int> ruleIndexes;
        for (const Terrain& t : terrains)
            for (const auto& slot : t.slots)
                for (int v : slot) {
                    ruleTiles.insert(v);
                    ruleIndexes.insert(tile_index(v));
                }
        if (sample.present) {
            std::set<int> ignored;
            for (int t : sample.tiles) {
                if (t < 0) continue;
                const int idx = tile_index(t);
                if (ruleIndexes.count(idx))
                    counts[idx] += 1;
                else
                    ignored.insert(idx);
            }
            if (!ignored.empty()) {
                std::string list;
                int shown = 0;
                for (int t : ignored) {
                    if (shown++ == 6) {
                        list += ", ...";
                        break;
                    }
                    list += (list.empty() ? "" : ", ") + std::to_string(t);
                }
                warnings.push_back("The sample holds tiles that belong to no terrain (" + list +
                                   "): the tiled model cannot place them, so they were ignored.");
            }
        }
        std::vector<std::pair<int, std::uint32_t>> weights;
        for (int v : ruleTiles) {
            auto c = counts.find(tile_index(v));
            weights.push_back({v, 1u + (c != counts.end() ? c->second : 0u)});
        }
        auto built = wfc::build_terrain_model(terrains, weights);
        if (!built.ok()) throw_error(built.error());
        patternModel = built->model;
        symbolTile = built->tileValues;
    }

    // ---- the size first: nothing below allocates per cell or per fixed cell before the memory estimate is known to fit.
    // The reachability check holds grids of its own, per cell: the tile (4 bytes) and the cost (4), the area number (4), the flood fill's
    // queue (4, up to twice that in a vector's spare capacity), the A* search's arrays (cost 8, parent 4, two stamps 8, which stay allocated
    // for the thread) and a share of its open list: 64 bytes, so the estimate has room for the capacity the vectors grow to.
    // constraints.place holds the tiles (4), the costs (4) and the distances (8) per cell, and the heap of the distance search (up to 8 entries of 16
    // bytes per cell, in the worst case): 4 + 4 + 8 + 128 = 144, rounded up to 160 for the vectors' spare capacity.
    constexpr std::uint64_t kReachBytesPerCell = 64, kPlaceBytesPerCell = 160;
    const std::uint64_t outCells = std::uint64_t(width) * std::uint64_t(height);
    const std::uint64_t reachBytes =
        (a.contains("reachability") ? outCells * kReachBytesPerCell : 0u) +
        (a.contains("constraints") && a["constraints"].is_object() && a["constraints"].contains("place")
             ? outCells * kPlaceBytesPerCell
             : 0u);
    if (auto fits = wfc::check_generator_memory(*patternModel, width, height, periodic, reachBytes + heldBytes);
        !fits.ok()) {
        // The hint blames the map; when other generations hold part of the budget, the same request may fit alone.
        if (heldBytes > 0 && wfc::check_generator_memory(*patternModel, width, height, periodic, reachBytes).ok())
            throw CommandError(
                "invalid_argument",
                "Generating " + std::to_string(width) + " x " + std::to_string(height) + " cells needs about " +
                    std::to_string(
                        (reachBytes + wfc::estimate_generator_memory(*patternModel, width, height, periodic)) /
                        (1024 * 1024)) +
                    " MB, but " + std::to_string(heldBytes / (1024 * 1024)) + " MB of the " +
                    std::to_string(wfc::kWfcMemoryBudget / (1024 * 1024)) + " MB limit are held by " +
                    std::to_string(I.wfcJobs.size()) + " other generation(s) still running",
                "The map is not too big: wait for one of them to finish (tilemap.generate_step until done), or drop "
                "one with tilemap.generate_cancel {job}, and ask again.");
        throw_error(fits.error());
    }

    // ---- constraints and reachability (checked against the model before anything is generated)
    view.tiled = tiled;
    view.sample = &sample;
    view.symbolTile = &symbolTile;
    view.terrains = &terrains;
    view.symbolCount = (!tiled && sample.ascii) ? int(sample.glyphs.glyphs.size()) : int(symbolTile.size());
    cons = parse_constraints(a, view, width, height);
    reach = parse_reachability(a, view, sample, into, cons, width, height);

    // ---- generate
    wfc::GenerateOptions go;
    go.width = width;
    go.height = height;
    go.periodic = periodic;
    go.seed = seed;
    go.maxAttempts = maxAttempts;
    go.forbidden = cons.forbidden;
    go.cellRules = cons.cellRules;
    go.counts = cons.counts;
    go.maxWork = maxWork;
    go.pinMissing = cons.repair;
    if (reach.enabled) {
        r.reachCheck = std::make_shared<ReachCheck>(
            reach, width, height, [self = run.get()](int symbol) { return self->tile_of_symbol(symbol); },
            run->tiled ? ReachCheck::Retile([self = run.get()](std::vector<int>& t) {
                retile_terrain_grid(self->terrains, self->width, self->height, t);
            })
                       : ReachCheck::Retile());
        go.check = r.reachCheck;
    }
    if (!cons.place.empty()) {
        r.placeFinish = std::make_shared<PlaceFinish>(
            cons.place, reach, cons.cellRules, width, height,
            [self = run.get()](int symbol) { return self->tile_of_symbol(symbol); },
            run->tiled ? PlaceFinish::Retile([self = run.get()](std::vector<int>& t) {
                retile_terrain_grid(self->terrains, self->width, self->height, t);
            })
                       : PlaceFinish::Retile());
        go.finish = r.placeFinish;
    }
    auto gen = wfc::Generator::create(patternModel, go);
    if (!gen.ok()) throw_error(gen.error());
    run->gen = std::move(*gen);
    run->memoryBytes = run->gen->stats().memoryBytes + reachBytes;

    return run;
}

CommandError budget_error(GenRun& r, bool overWork) {
    if (r.classic) {
        const ClassicRun& c = *r.classic;
        return CommandError(
            "budget_exceeded",
            "tilemap.generate (method " + c.method() + ") stopped after " + std::to_string(c.attempts()) +
                " attempt(s) (" + std::to_string(c.rejected()) + " refused): it used " +
                std::to_string(c.work_total()) + " units of work (`maxWork` " + std::to_string(r.maxWork) + ") and " +
                one_decimal(r.cpuSeconds) + " CPU seconds (`maxSeconds` " + one_decimal(r.maxSeconds) +
                ", counting every thread of the process) for a " + std::to_string(r.width) + " x " +
                std::to_string(r.height) + " level.",
            std::string(overWork ? "The work cap was hit. "
                                 : "The CPU time safety cap was hit (the machine is very slow or busy). ") +
                "Make the level smaller (`size`) or the constraints easier to meet; or raise `" +
                (overWork ? "maxWork" : "maxSeconds") + "` (up to " +
                (overWork ? std::to_string(kMaxWorkLimit) : std::to_string(int(kMaxSecondsLimit))) +
                ") if you accept the wait.");
    }
    const wfc::GenStats& so = r.gen->stats();
    const std::string size = std::to_string(r.width) + " x " + std::to_string(r.height) + " output, " +
                             std::to_string(so.cells) + " solver cells, " + std::to_string(so.patterns) + " patterns" +
                             (r.tiled ? "" : ", n " + std::to_string(r.n) + ", symmetry " + std::to_string(r.symmetry));
    return CommandError("budget_exceeded",
                        "tilemap.generate stopped after " + std::to_string(so.attempts) + " attempt(s) (" +
                            std::to_string(so.contradictions) + " dead ends, " + std::to_string(so.rejected) +
                            " refused): it used " + std::to_string(so.work) + " units of work (`maxWork` " +
                            std::to_string(r.maxWork) + ") and " + one_decimal(r.cpuSeconds) +
                            " CPU seconds (`maxSeconds` " + one_decimal(r.maxSeconds) +
                            ", counting every thread of the process) for a " + size + ".",
                        std::string(overWork ? "The work cap was hit. "
                                             : "The CPU time safety cap was hit (the machine is very slow or busy). ") +
                            "Make the level smaller (`size`), use a smaller `n` or `symmetry` 1 (fewer patterns), a "
                            "simpler sample, or fewer constraints; "
                            "or raise `" +
                            (overWork ? "maxWork" : "maxSeconds") + "` (up to " +
                            (overWork ? std::to_string(kMaxWorkLimit) : std::to_string(int(kMaxSecondsLimit))) +
                            ") if you accept the wait.");
}

// The classic methods' step_generation: the same pacing and caps, over ClassicRun.
bool step_classic(GenRun& r, std::int64_t workBudget, double budgetMs) {
    ClassicRun& c = *r.classic;
    const double cpuStart = process_cpu_seconds();
    const auto wallStart = std::chrono::steady_clock::now();
    bool done = false, overTime = false;
    try {
        while (true) {
            const std::int64_t piece = budgetMs > 0.0 ? std::min(workBudget, kStepWork) : workBudget;
            // At most one unit past the cap: the level a cap stops does not depend on how the calls are cut.
            const std::int64_t left = std::max<std::int64_t>(std::int64_t(r.maxWork) - c.work_total() + 1, 1);
            done = c.step(std::min(piece, left));
            if (done || c.over_work()) break;
            if (r.cpuSeconds + (process_cpu_seconds() - cpuStart) > r.maxSeconds) {
                overTime = true;
                break;
            }
            if (budgetMs <= 0.0) break;
            if (std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - wallStart).count() >=
                budgetMs)
                break;
        }
    } catch (...) {
        r.cpuSeconds += process_cpu_seconds() - cpuStart;
        throw;
    }
    r.cpuSeconds += process_cpu_seconds() - cpuStart;
    if (c.over_work()) throw budget_error(r, true);
    if (overTime) throw budget_error(r, false);
    return done;
}

// Advances the generator: one step() of at most `workBudget` units, or, when `budgetMs` > 0, steps of at most kStepWork units until that
// many milliseconds have passed (at least one step). The level never depends on how it is cut: the cap a result depends on is `maxWork` (inside the
// generator, deterministic units), while the CPU safety net and `budgetMs` only pace the call. True when the level is done; throws
// CommandError when it failed or hit a cap.
bool step_generation(GenRun& r, std::int64_t workBudget, double budgetMs) {
    if (r.classic) return step_classic(r, workBudget, budgetMs);
    wfc::Generator& g = *r.gen;
    const double cpuStart = process_cpu_seconds();
    const auto wallStart = std::chrono::steady_clock::now();
    wfc::GenStatus status = wfc::GenStatus::Running;
    bool overTime = false;
    while (true) {
        status = g.step(budgetMs > 0.0 ? std::min(workBudget, kStepWork)
                                       : workBudget);  // small pieces under a time budget, so it is checked often
        if (status != wfc::GenStatus::Running) break;
        if (r.cpuSeconds + (process_cpu_seconds() - cpuStart) > r.maxSeconds) {
            overTime = true;
            break;
        }
        if (budgetMs <= 0.0) break;
        if (std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - wallStart).count() >= budgetMs)
            break;
    }
    r.cpuSeconds += process_cpu_seconds() - cpuStart;
    if (overTime) throw budget_error(r, false);
    if (status == wfc::GenStatus::Failed && g.failure().workLimit) throw budget_error(r, true);
    if (status != wfc::GenStatus::Done && status != wfc::GenStatus::Running)
        throw CommandError("generation_failed", g.failure_message(), g.failure_hint());
    return status == wfc::GenStatus::Done;
}

// The result of a finished generation (and `into` written). The grid is the same whichever way the steps were cut.
Json finish_generation(Engine::Impl& I, GenRun& r) {
    wfc::Generator* g = r.gen.get();  // null for a classic method
    const int width = r.width, height = r.height;
    const bool tiled = r.tiled, hasInto = r.hasInto, wantRows = r.wantRows;
    const std::string& model = r.model;
    const long long seedValue = r.seedValue;
    SampleData& sample = r.sample;
    std::vector<std::string>& warnings = r.warnings;
    Constraints& cons = r.cons;
    ReachSpec& reach = r.reach;
    Tilemap* into = nullptr;
    if (hasInto) {
        if (!I.world.alive(r.intoEntity) || !(into = I.world.get<Tilemap>(r.intoEntity)))
            throw CommandError(
                "not_found",
                "The entity given as `into` is gone or has no Tilemap any more, so the level cannot be written into it",
                "Keep the Tilemap entity alive until the generation finishes, or leave `into` out and place the rows "
                "yourself.");
    }
    if (hasInto) I.world.bump_revision(r.intoEntity);  // the level is written into the Tilemap in place
    const std::vector<int>& cellsOut = r.classic ? r.classic->cells() : g->output();
    std::vector<int> tiles = r.tiles_of(cellsOut);
    std::vector<std::string> glyphOfCell(cellsOut.size());
    GlyphBook book(sample);
    Json legend = Json::object();
    int prefabCells = 0;
    if (!tiled && sample.ascii) {
        for (std::size_t i = 0; i < cellsOut.size(); ++i) {
            const AsciiSampleGlyph& sg = sample.glyphs.glyphs[std::size_t(cellsOut[i])];
            glyphOfCell[i] = sg.glyph;
            if (sg.hasPrefab) ++prefabCells;
            if (!sg.legendEntry.is_null()) legend[sg.glyph] = sg.legendEntry;
        }
    } else {
        for (std::size_t i = 0; i < tiles.size(); ++i) {
            glyphOfCell[i] = book.glyph_for_tile(tiles[i]);
            book.use(glyphOfCell[i], legend);
        }
    }
    if (prefabCells > 0)
        warnings.push_back(std::to_string(prefabCells) + " cell(s) hold glyphs that spawn objects: " +
                           std::string(hasInto ? "`into` wrote only their tiles; " : "") +
                           "call scene.place_ascii with the returned rows and legend to place the objects.");

    Json out = Json::object();
    if (r.classic)
        out["method"] = r.method;
    else
        out["model"] = model;
    out["width"] = width;
    out["height"] = height;
    out["seed"] = seedValue;
    std::map<std::string, int> glyphCounts;
    for (const std::string& gl : glyphOfCell) ++glyphCounts[gl];
    Json counts = Json::object();
    for (const auto& kv : glyphCounts) counts[kv.first] = kv.second;
    out["counts"] = counts;
    out["legend"] = legend;
    if (wantRows) {
        Json rows = Json::array();
        for (int y = 0; y < height; ++y) {
            std::string row;
            for (int x = 0; x < width; ++x) row += glyphOfCell[std::size_t(y) * std::size_t(width) + std::size_t(x)];
            rows.push_back(row);
        }
        out["rows"] = rows;
    }
    if (into) {
        set_tilemap_grid(*into, width, height, tiles);
        out["into"] = I.world.id_of(r.intoEntity);
    }
    if (sample.present)
        out["sample"] = Json::object({{"source", sample.source}, {"width", sample.width}, {"height", sample.height}});
    wfc::GenStats st;
    if (g) st = g->stats();
    if (r.classic) {
        // The deterministic counters of a classic run (no solver: no dead ends, patterns or propagations).
        out["stats"] = Json::object({{"attempts", r.classic->attempts()},
                                     {"rejected", r.classic->rejected()},
                                     {"cells", r.classic->cell_count()},
                                     {"work", r.classic->work_total()},
                                     {"memoryBytes", r.classic->memory_bytes()}});
        Json extra = r.classic->layout_json();
        for (auto it = extra.begin(); it != extra.end(); ++it) out[it.key()] = it.value();
    } else
        out["stats"] = Json::object({{"attempts", st.attempts},
                                     {"contradictions", st.contradictions},
                                     {"rejected", st.rejected},
                                     {"cutOff", st.cutOff},
                                     {"patterns", st.patterns},
                                     {"cells", st.cells},
                                     {"observations", st.observations},
                                     {"propagations", st.propagations},
                                     {"work", st.work},
                                     {"pinned", st.pinned},
                                     {"ms", std::round(st.ms * 10.0) / 10.0},
                                     {"memoryBytes", st.memoryBytes},
                                     {"peakBytes", st.peakBytes}});
    if (cons.any()) {
        Json counted = Json::array();
        for (std::size_t k = 0; k < cons.counts.size(); ++k) {
            const wfc::CountRule& rule = cons.counts[k];
            const std::set<int> symbols(rule.symbols.begin(), rule.symbols.end());
            int found = 0;
            for (int sym : cellsOut) found += symbols.count(sym) ? 1 : 0;
            Json entry = Json::object({{"tile", cons.countLabels[k]}, {"found", found}});
            if (rule.min > 0) entry["min"] = rule.min;
            if (rule.max >= 0) entry["max"] = rule.max;
            counted.push_back(entry);
        }
        out["constraints"] = Json::object({{"fixedCells", cons.fixedCells},
                                           {"forbiddenTiles", cons.forbidden.size()},
                                           {"counts", counted},
                                           {"pinnedCells", st.pinned}});
        if (!cons.place.empty() && r.classic)
            out["constraints"]["placed"] = r.classic->judgement().placeReport;
        else if (!cons.place.empty() && r.placeFinish)
            out["constraints"]["placed"] = r.placeFinish->report;
    }
    if (reach.enabled && r.classic)
        out["reachability"] = r.classic->judgement().reachReport;
    else if (reach.enabled && r.reachCheck)
        out["reachability"] = r.reachCheck->report;
    if (!warnings.empty()) out["warnings"] = warnings;
    return out;
}

// ---- tilemap.generate_start / generate_step / generate_cancel: the same generation, advanced by the caller

Json step_result(GenRun& r, bool done) {
    if (r.classic) {
        const ClassicRun& c = *r.classic;
        Json out = Json::object({{"done", done},
                                 {"progress", done ? 1.0 : std::round(c.progress() * 1000.0) / 1000.0},
                                 {"attempts", c.attempts()},
                                 {"work", c.work_total()},
                                 {"contradictions", 0},
                                 {"rejected", c.rejected()}});
        if (r.preview && !done) {
            Json rows = c.preview_rows();
            if (!rows.is_null()) out["rows"] = rows;
        }
        return out;
    }
    const wfc::GenStats& st = r.gen->stats();
    Json out = Json::object({{"done", done},
                             {"progress", done ? 1.0 : std::round(r.gen->progress() * 1000.0) / 1000.0},
                             {"attempts", st.attempts},
                             {"work", st.work},
                             {"contradictions", st.contradictions},
                             {"rejected", st.rejected}});
    return out;
}

int job_id_arg(const Json& a) {
    if (!a.contains("job"))
        bad_arg("Missing 'job'", "It is the number tilemap.generate_start returned. Example: {\"job\": 1}.");
    long long id = 0;
    if (!whole_number(a["job"], id) || id < 1 || id > std::numeric_limits<int>::max())
        bad_arg("'job' must be the whole number tilemap.generate_start returned, got " + describe_json_value(a["job"]),
                "Example: {\"job\": 1}.");
    return int(id);
}

}  // namespace

void register_wfc_commands(Engine&, Engine::Impl& I) {
    const Json generateSchema = parse_schema(R"json({"type":"object","required":["size"],"properties":{
               "sample":{"type":["string","array","object"],"description":"The example to learn from: the id of an entity with a Tilemap; ASCII rows (array of strings, or one string with line breaks) with `legend`; an object {rows, legend?, legendFrom?} (scene.place_ascii arguments); or a project-relative .json file with such an object. Required for model overlapping; for tiled it only sets the tile frequencies. With a classic `method` it is optional and must be ASCII rows: only its glyphs are used (a kind in `legend` or a `constraints` tile may name one).","items":{"type":"string"}},
               "legend":{"type":"object","description":"Glyph -> tile index or {tile?, rotate?, flipX?, flipY?, prefab?...}, as in scene.place_ascii; for ASCII rows given as an array or text. '.' and ' ' are empty unless defined here. With a classic `method` it also holds the four kinds of cell: wall (required), floor (required), corridor and door (default floor), each a tile number, an entry like {tile, prefab} or the name of another glyph of the legend; the other keys are glyphs `constraints` may name (a marker '@' for `place`)."},
               "legendFrom":{"type":"string","description":"Project-relative JSON file with a shared legend (see scene.place_ascii), merged under `legend`."},
               "size":{"type":["array","object","integer"],"description":"Output size in cells: [width, height], {width, height} or one number for a square. Each side 1..2048 (and at least n for overlapping; 5..2048 for a classic method, at most 4194304 cells, in practice about 1600 x 1600 before the memory limit).","items":{"type":"integer"}},
               "seed":{"type":"integer","default":0,"description":"Picks the level. The same sample, seed and arguments always give the same level. Each restart after a dead end uses the next derived seed."},
               "method":{"type":"string","enum":["wfc","rooms","caves","walk","maze"],"default":"wfc","description":"How the level is made. wfc (default): Wave Function Collapse from `sample` (model, n, symmetry, periodic, terrains). The classic generators need no sample, only a `legend` that says which tile a wall, floor, corridor and door cell is: rooms (binary space partition: rooms joined by corridors, optional doors and loops), caves (cellular automaton), walk (drunkard's walk with several walkers) and maze. Each has its options in the object named like it and returns rooms, doors, links and deadEnds. `constraints` and `reachability` work with every method; a level that breaks one is refused and the next derived seed is tried."},
               "rooms":{"type":"object","description":"method rooms only. Options: minRoomSize (2..64, default 4) and maxRoomSize (minRoomSize..128, default 10) are the sides of a room in cells; padding (1..8, default 1) is the wall kept around a room inside its partition; corridorWidth (1..3, default 1); loops (0..1, default 0) is the chance per partition of an extra link beyond the tree of rooms (up to 4 tries, so it is not an exact fraction of the rooms); doors (boolean, default false) makes the corridor cell where a corridor enters a room a `door` cell.","properties":{"minRoomSize":{"type":"integer","minimum":2,"maximum":64,"default":4},"maxRoomSize":{"type":"integer","minimum":2,"maximum":128,"description":"Default 10 (or minRoomSize when that is larger)."},"padding":{"type":"integer","minimum":1,"maximum":8,"default":1},"corridorWidth":{"type":"integer","minimum":1,"maximum":3,"default":1},"loops":{"type":"number","minimum":0,"maximum":1,"default":0},"doors":{"type":"boolean","default":false}}},
               "caves":{"type":"object","description":"method caves only. Options: fill (0..1, default 0.45) the fraction of the inside that starts as wall; steps (0..20, default 4) smoothing passes; birth (0..8, default 5) and survive (0..8, default 4) the wall-neighbour counts (of 8) at which a floor cell becomes wall and a wall cell stays wall; minRegion (default 16) fills smaller regions with wall; connect \"join\" (default: tunnels join every region) or \"largest\" (only the largest region stays).","properties":{"fill":{"type":"number","minimum":0,"maximum":1,"default":0.45},"steps":{"type":"integer","minimum":0,"maximum":20,"default":4},"birth":{"type":"integer","minimum":0,"maximum":8,"default":5},"survive":{"type":"integer","minimum":0,"maximum":8,"default":4},"minRegion":{"type":"integer","minimum":0,"default":16},"connect":{"type":"string","enum":["join","largest"],"default":"join"}}},
               "walk":{"type":"object","description":"method walk only. Options: walkers (1..64, default 3) take turns, one step each; coverage (0.01..0.9, default 0.4) the fraction of the inside that ends as floor; turnChance (0..1, default 0.25) per step; maxSteps (0 = 20 times the cells inside, default) ends the walk early; roomChance (0..1, default 0) per step to drop a room of roomMin..roomMax (2..15, defaults 3 and 5) cells per side.","properties":{"walkers":{"type":"integer","minimum":1,"maximum":64,"default":3},"coverage":{"type":"number","minimum":0.01,"maximum":0.9,"default":0.4},"turnChance":{"type":"number","minimum":0,"maximum":1,"default":0.25},"maxSteps":{"type":"integer","minimum":0,"default":0},"roomChance":{"type":"number","minimum":0,"maximum":1,"default":0},"roomMin":{"type":"integer","minimum":2,"maximum":15,"default":3},"roomMax":{"type":"integer","minimum":2,"maximum":15,"description":"Default 5 (or roomMin when that is larger)."}}},
               "maze":{"type":"object","description":"method maze only. Options: algorithm \"backtracker\" (default, long winding corridors) or \"growingTree\" (shorter, branchier); corridorWidth (1..3, default 1) and wallWidth (1..3, default 1) in cells (when the size is not a multiple of their sum the right and bottom walls are thicker); braid (0..1, default 0) the chance that a dead end is opened into a loop.","properties":{"algorithm":{"type":"string","enum":["backtracker","growingTree"],"default":"backtracker"},"corridorWidth":{"type":"integer","minimum":1,"maximum":3,"default":1},"wallWidth":{"type":"integer","minimum":1,"maximum":3,"default":1},"braid":{"type":"number","minimum":0,"maximum":1,"default":0}}},
               "preview":{"type":"boolean","default":false,"description":"Classic methods, tilemap.generate_start: every tilemap.generate_step result that is not done also carries `rows`, the level as the generator has it now (the same glyphs as the final rows; a step that ends between two attempts has none), so a loading screen or an editor can draw it growing. Costs one pass over the cells per step. Refused with the wfc method."},
               "model":{"type":"string","enum":["overlapping","tiled"],"default":"overlapping","description":"overlapping: learn the n x n patterns of the sample. tiled: tile adjacency from the autotile rules (Tilemap.terrains)."},
               "n":{"type":"integer","default":3,"description":"Overlapping model: side of the learned windows, 2..5 (checked only for the overlapping model). Bigger copies larger pieces of the sample; smaller mixes more. Ignored by tiled (not even checked)."},
               "symmetry":{"type":"integer","default":1,"description":"One of 1, 2, 4, 8 (checked only for the overlapping model). 1 = the sample as drawn, 2 = also mirrored left-right, 4 = also turned 90/180/270 degrees, 8 = turned and mirrored. Only for tiles that look the same turned (floor, wall); overlapping model; ignored by tiled."},
               "periodic":{"type":"boolean","default":false,"description":"The output wraps around its edges (a tileable level). Also lets the sample wrap unless periodicInput is given."},
               "periodicInput":{"type":"boolean","description":"The sample wraps around its edges (patterns cross them). Default: the value of `periodic`."},
               "maxAttempts":{"type":"integer","minimum":1,"maximum":1000,"description":"Attempts before giving up: a dead end (or a grid that breaks a constraint or is not reachable) restarts with the next derived seed. Default 10, or 50 when `constraints` or `reachability` is given and this is left out, because those refuse many grids."},
               "maxWork":{"type":"integer","default":600000000,"minimum":1,"maximum":100000000000,"description":"Cap on the work (stats.work of an earlier run shows what a level needs: pattern removals and the adjacency they touch, cells observed, the fixed cells and the reachability check) over all attempts. It counts the same on every machine, so a level either always fits or never does. Hit it and the call fails with how to shrink the level or raise the cap."},
               "maxSeconds":{"type":"number","default":1800,"exclusiveMinimum":0,"maximum":86400,"description":"Pure safety net on the CPU seconds the process may spend on this call (all threads count; the web build counts wall-clock seconds), about a hundred times what the default maxWork takes. The cap a result depends on is maxWork: this one only stops a machine that is stuck or far slower than any expected."},
               "constraints":{"type":"object","description":"Rules the level must follow. A tile is a glyph of an ASCII sample, a tile number (-1 = empty) or a terrain name (tiled); a list = any of them. Contradictions are reported before generating, with the JSON pointer.","properties":{"fixed":{"type":"array","items":{"type":"object","properties":{"at":{"type":"array","items":{"type":"integer"},"description":"One cell [x, y] to pin (x the column, y the row, from 0 at the top-left). Give `at` or `rect`."},"rect":{"type":"array","items":{"type":"integer"},"description":"A block of cells [x, y, width, height] to pin, all to the same tile. Give `rect` or `at`."},"tile":{"description":"The tile (or list of tiles, any of them) the pinned cells hold."}}},"description":"Cells that are pinned before generating (an entrance, an exit, a room), each an object {at | rect, tile}."},"border":{"type":"object","properties":{"tile":{"description":"The tile the edge of the level is made of."},"thickness":{"type":"integer","minimum":1,"description":"Cells deep from each edge (1 when left out)."}},"description":"Walls in the edge of the level: {tile, thickness?}. An explicit `fixed` cell on the edge replaces it."},"forbidden":{"type":"array","description":"Tiles that never appear (a list of tiles; each entry may itself be a list of alternatives): the patterns that hold one are removed before the solve."},"required":{"type":"array","description":"Tiles that appear at least once each (a list of tiles; each entry may itself be a list of alternatives). Shorthand for a count with min 1."},"counts":{"type":"array","items":{"type":"object","properties":{"tile":{"description":"The tile (or list of tiles, counted together)."},"min":{"type":"integer","minimum":0,"description":"At least this many cells hold it. A grid that misses it is refused, and unless `repair` is false the next attempt pins the missing cells."},"max":{"type":"integer","minimum":0,"description":"At most this many cells hold it. The solver keeps to it: once that many cells are decided to hold the tile it is taken out of every cell still open (a tile the sample draws once does not turn up four times). A grid that is over it anyway is refused, and the attempt ends early when the decided cells already pass it."}}},"description":"How many cells of some tiles the finished level holds: [{tile, min?, max?}]."},"place":{"type":"array","maxItems":16,"items":{"type":"object","required":["tile"],"properties":{"tile":{"description":"The tile to write: a glyph, a tile number (one tile, not a list). A glyph the `legend` defines but the sample rows never draw is fine here (and only here): the level gets it only through this entry."},"count":{"type":"integer","minimum":1,"maximum":1000,"default":1,"description":"How many cells to write."},"where":{"type":"string","enum":["farthest","nearest","random"],"default":"random","description":"farthest / nearest: the cells with the longest / shortest walking distance from `from` (or from reachability.from), the walk being the one `reachability` describes (its solidTiles, costs, diagonals); a tie is broken by the seed. random: any qualifying cell, drawn from the seed. Needs `reachability` for farthest / nearest."},"from":{"description":"farthest / nearest: the tile the distance starts at (every cell holding it, e.g. the entrance); when left out the start is reachability.from. With random it limits the cells to those that can be walked to from it. A glyph that only the legend defines is accepted when an EARLIER entry places it."},"on":{"description":"The tile (or list) this marker may replace, e.g. [\".\"] for floor. Left out: any walkable cell of the level (needs `reachability`) that is not the start, not a fixed cell and not a marker placed before. Fixed cells and the cells of earlier entries are never replaced."}}},"description":"Markers put in the FINISHED level, after the solver and before the counts and the reachability check judge it: [{tile, count?, where?, from?, on?}], in order (an entry may use the tile an earlier one placed as `from`, so \"entrance anywhere, exit farthest from it\" is two entries). Every choice comes from the seed. An entry that finds fewer qualifying cells than `count` refuses the attempt (another seed is tried), and the error names the entry. The result's constraints.placed lists what was written."},"repair":{"type":"boolean","default":true,"description":"A minimum the finished grid missed is repaired on the next attempt by pinning the missing cells at positions drawn from the seed. false: the grid is only refused and the next attempt starts from scratch (a rare tile then turns up only by chance). A maximum is never repaired."}}},
               "reachability":{"type":"object","description":"The level must be playable. Same walking rules as nav.find_tile_path (the rules are the same code): 4-way, or 8-way without cutting corners, entering a tile costs its cost. A grid that fails restarts with the next derived seed. The result's `reachability` reports unreachable cells and areas and the path lengths.","properties":{"from":{"type":"array","items":{"type":"integer"},"description":"The start cell [x, y]. Needed by `to` and `toTiles`."},"to":{"type":"array","description":"One goal cell [x, y] or a list of them [[x, y], ...]: each must be reachable from `from`."},"toTiles":{"type":["array","string","integer"],"description":"Tiles (a glyph, tile number, terrain name, or a list): every cell holding one is a goal, found by scanning the finished level."},"allConnected":{"type":"boolean","default":false,"description":"All walkable cells form one area (from `from`'s area, or the biggest one without `from`): no pocket is cut off."},"solidTiles":{"type":"array","items":{"type":"integer"},"description":"Tile numbers that block the way. Without it: Tilemap.solidTiles of `into`, then of the sample."},"costs":{"type":"object","description":"Per tile number: {\"<tile>\": cost | null}. A finite number of 0 or more is the cost of entering it (a plain tile costs 1), null blocks, key \"-1\" is the empty cell; either overrides `solidTiles`. Cost 0 or more only changes the path costs in the report; null (or a tile made walkable or solid here) changes what is reachable."},"diagonals":{"type":"boolean","default":false,"description":"8 neighbours instead of 4; a diagonal step never cuts a corner."}}},
               "into":{"type":"string","description":"Id of an entity with a Tilemap to write the result into (its tiles, width and height are replaced; tileset, tileSize and solidTiles stay). RUNNING world only."},
               "rows":{"type":"boolean","description":"Return the level as ASCII `rows`. Default: true without `into`, false with it."},
               "terrains":{"type":"array","items":{"type":"object"},"description":"Tiled model: autotile rules to use instead of the Tilemap's own (same objects as Tilemap.terrains)."}}})json");
    I.commands.add(
        {"tilemap.generate",
         "Generate a level from an example with Wave Function Collapse: a grid that only contains the patterns of the "
         "sample.",
         "Learns from a small example level and makes a new, bigger one that looks like it, the same on "
         "every machine for the same arguments. `sample` is the example: the id of an entity with a Tilemap, "
         "ASCII rows (an array of strings, or a string with line breaks) with a `legend` in the format of "
         "scene.place_ascii (glyph -> tile index or {tile?, prefab?...}; '.' and ' ' are empty), an object "
         "{rows, legend?, legendFrom?}, or the path of a JSON file holding one. `size` is the output in "
         "cells ([width, height], {width, height} or one number). MODELS: `overlapping` (default) learns "
         "every n x n window of the sample (n 2..5, default 3) and fills the output cell by cell, always the "
         "one with the fewest options left, so every n x n window of the result also exists in the sample "
         "(with `symmetry` also in its rotations and mirrors); a bigger n copies larger pieces, a smaller n "
         "mixes more freely. Example: tilemap.generate "
         "{\"sample\":[\"........\",\"..##....\",\"..##..#.\",\"......#.\",\"..#.....\",\"........\"],\"legend\":{\"#"
         "\":0},\"size\":[32,20],\"seed\":7,\"n\":3,\"symmetry\":8,\"constraints\":{\"border\":{\"tile\":\"#\"},"
         "\"fixed\":[{\"at\":[1,1],\"tile\":\".\"}]},\"reachability\":{\"from\":[1,1],\"allConnected\":true,"
         "\"solidTiles\":[0]}}" FA_COMMAND_DETAILS
         "`tiled` ignores n and symmetry (they are not even checked) and reads which tiles may touch from "
         "the autotile rules (Tilemap.terrains, tilemap.set_terrains, image.tileset.build) of the sample's "
         "Tilemap, of `into`, or from `terrains`; the sample only sets how often each tile is picked, and "
         "blob47 corners are fixed afterwards like tilemap.retile. Without rules it fails and says how to "
         "add them. `symmetry` 1 (default) uses the sample as drawn, 2 adds its mirror image, 4 its three "
         "turns, 8 turns and mirrors (use it for floors and walls, not for tiles that point somewhere). "
         "`periodic` true makes the output wrap around its edges (a tileable level) and, unless "
         "`periodicInput` says otherwise, also lets the sample wrap. `seed` (default 0) picks the level: "
         "same sample, seed and arguments, same level, on every platform. A dead end (a cell with no pattern "
         "left) restarts with the next derived seed, up to `maxAttempts` (default 10, 50 with `constraints` "
         "or `reachability`); when all fail the error says where, and what to try (a bigger or more varied "
         "sample, a smaller n, symmetry, periodic). Output: with `into` (the id of an entity with a Tilemap) "
         "the grid is written there (tileset, tileSize and solidTiles stay) in the RUNNING world; without it "
         "the grid comes back as `rows` + `legend`, ready for scene.place_ascii, and with `rows` true it "
         "comes back as well when `into` is given. Glyphs of an ASCII sample that spawn prefabs come back as "
         "the same glyph in `rows`; `into` writes only their tiles, so build objects with "
         "scene.place_ascii. A Tilemap sample is printed with generated glyphs ('.' = empty). CONSTRAINTS "
         "(`constraints`, checked before generating; each problem names its JSON pointer): `fixed` "
         "[{at:[x,y] | rect:[x,y,w,h], tile}] pins cells (an entrance, an exit), `border` {tile, thickness?} "
         "walls in the edge, `forbidden` [tile] never appear, `required` [tile] appear at least once, "
         "`counts` [{tile, min?, max?}], `place` [{tile, count?, where?, from?, on?}]. A `tile` is a glyph "
         "of an ASCII sample, a tile number (-1 = empty) or, for the tiled model, a terrain name; a list of "
         "them means any of them. A tile the sample never shows cannot be fixed, counted or forbidden. A "
         "missing minimum is repaired on the next attempt by pinning cells (positions drawn from the seed; "
         "`constraints.repair` false turns that off). A MAXIMUM STEERS THE SOLVER: once that many cells are "
         "decided to hold the tile, it is taken out of every cell still open, so a tile the sample draws "
         "once (an entrance '@', an exit '>') does not turn up two to four times and refuse attempt after "
         "attempt; a grid that is over a maximum anyway is refused and restarted, and so is any other miss. "
         "PLACE puts markers in the FINISHED level: {tile:'>', where:'farthest', from:'@', on:['.']} writes "
         "the exit on the floor cell with the longest WALKING distance from the entrance (`where`: farthest, "
         "nearest or random; `count` cells; the walk is the one `reachability` describes, so farthest / "
         "nearest need it). Entries run in order, so \"entrance anywhere, exit farthest from it\" is two "
         "entries (the second names the first's tile in `from`). The tile may be a legend glyph the sample "
         "rows never draw (then the solver never produces it and only `place` can: the usual way to get "
         "exactly one entrance and one exit); `on` says which tiles a marker may replace (left out: any "
         "walkable cell, never a fixed cell or an earlier marker). Every choice (random cells, ties) comes "
         "from the level's seed. An entry that finds too few cells refuses the attempt and the next seed is "
         "tried; the result's constraints.placed lists the cells (and distances). The counts and the "
         "reachability check judge the grid AFTER it is placed, so a marker that blocks the way is caught. "
         "(Not the script API's top-level `place`, which places the objects of the sample.) REACHABILITY "
         "(`reachability`): {from:[x,y], to:[x,y] | [[x,y]...], toTiles:[tile] (every cell holding one is a "
         "goal), allConnected:true (all walkable cells form one area), solidTiles:[tile numbers that block] "
         "(default: those of `into` or of the sample), costs:{tile: cost|null}, diagonals}. It uses the "
         "rules of nav.find_tile_path, on the finished level (`solidTiles` and `costs` are the final tile "
         "numbers, after the tiled model's blob47 corners are fixed; `counts` and `toTiles` look at the "
         "cells as the generator decided them, before that re-tiling); a grid that fails restarts with the "
         "next derived seed, so the level you get is playable. The report lists walkable cells, the cells "
         "and areas that were cut off (a few rects) and the path length to each goal. Everything derives "
         "from `seed`, never the clock. LIMITS: `maxWork` (default 600000000 units of work over all "
         "attempts, counted the same on every machine: it is what decides whether a level is too big) and "
         "`maxSeconds` (default 1800, a pure safety net far above the work cap: CPU seconds of the whole "
         "process counting every thread; on the web build wall-clock seconds) stop a level that cannot be "
         "solved with a teaching error. Returns {model, width, height, seed, rows?, legend, counts: {glyph: "
         "cells}, into?, warnings?, sample: {source, width, height}, constraints?: {fixedCells, "
         "forbiddenTiles, counts: [{tile, found, min?, max?}], pinnedCells, placed?: [{tile, where, count, "
         "at:[[x,y]...], distances?, from?}]}, reachability?, stats: {attempts, contradictions, rejected, "
         "cutOff (of the rejected, those refused for areas cut off by allConnected), patterns, cells, observations, "
         "propagations, work, pinned, ms, memoryBytes, peakBytes}}. The level "
         "and the counters (attempts, work...) are the same on every machine; stats.ms (the time it took), "
         "memoryBytes and peakBytes (bytes: they depend on the compiler and standard library) are not part "
         "of the determinism promise. Limits: output sides up to 2048, sample up to 262144 cells, 20000 "
         "patterns, about 256 MB of solver memory (checked first, before anything is built for the "
         "constraints; the error says what to shrink), 65536 fixed cells. An argument name that is not "
         "listed is refused with the valid ones (`place` belongs to the script API's tilemap.generate, which "
         "places the objects of the sample; with this command call scene.place_ascii on the returned rows "
         "and legend). CLASSIC METHODS: `method` \"rooms\", \"caves\", \"walk\" or \"maze\" (default \"wfc\", all of "
         "the above) makes the level with a classic generator instead of a sample: no `sample`, `model`, `n`, "
         "`symmetry`, `periodic` or `terrains` (refused with the pointer unless equal to their default), but a "
         "`legend` {wall, floor, corridor?, "
         "door?} that says which tile each kind of cell becomes (a tile number, an entry like {tile, prefab} or the "
         "name of another glyph of the legend; corridor and door default to floor). The options of the method are in "
         "the object named like it (`rooms`: minRoomSize, maxRoomSize, padding, corridorWidth, loops, doors; `caves`: "
         "fill, steps, birth, survive, minRegion, connect; `walk`: walkers, coverage, turnChance, maxSteps, "
         "roomChance, roomMin, roomMax; `maze`: algorithm, corridorWidth, wallWidth, braid; defaults and ranges in the "
         "schema, a wrong one is refused with its JSON pointer). Size 5..2048 per side, but memory limits it first "
         "(about 1600 x 1600 without checks, less with `reachability` or `constraints.place`). The same seed gives "
         "the same level on every machine; each attempt uses a seed derived from `seed` and its number. `constraints` "
         "and "
         "`reachability` are the ones above, judged on the finished level: a level that breaks one is refused and the "
         "next derived seed is tried, up to `maxAttempts` (10, or 50 with either), and the final error says why the "
         "last "
         "level was refused (`constraints.fixed` and `border` are checked, not pinned: the outer ring of every classic "
         "level is wall; rooms, caves and walk keep no particular floor cell, so a fixed `from` of `reachability` that "
         "lands on a wall refuses every attempt: use maze, whose cell (1, 1) is floor, or `constraints.place`). "
         "Besides everything above the result has method (instead of model), options (as applied), "
         "attempt (1-based: the attempt that made the level), rooms [{id, x, y, w, h, cells}], doors [{x, y, roomA, "
         "roomB}], links [{roomA, roomB, loop}] and deadEnds [{x, y}], in the cell coordinates of the level (column x, "
         "row y from the top-left: use tilemap.cell_to_world for world positions), and stats {attempts, rejected, "
         "cells, work, memoryBytes}. Example: tilemap.generate {\"method\":\"rooms\",\"size\":[48,32],\"seed\":5,"
         "\"legend\":{\"wall\":0,\"floor\":1,\"door\":2},\"rooms\":{\"doors\":true,\"loops\":0.3}}.",
         generateSchema, false, "scene"},
        [&I](const Json& a) {
            drop_stale_jobs(I);
            std::shared_ptr<GenRun> run = prepare_generation(I, a);
            // Stepped, not run(): the CPU safety cap is checked between steps (step_generation).
            while (!step_generation(*run, kStepWork, 0.0)) {
            }
            return finish_generation(I, *run);
        });

    // ---- the same generation in pieces: what the script API tilemap.generate runs on (docs/SCRIPTING.md, "Generating a level")
    I.commands.add({"tilemap.generate_start",
                    "Check the arguments of tilemap.generate and start a generation that you advance yourself with "
                    "tilemap.generate_step.",
                    "Takes exactly the arguments of tilemap.generate, checks them at once (the same errors, before "
                    "anything is generated) and returns "
                    "{job, width, height, seed, cells, patterns, memoryBytes} without generating. The sample is read "
                    "and its pattern model is BUILT in this call (the "
                    "cost of the sample, not of the level), so call it at a loading point "
                    "or from a tool, not in the middle of a busy frame; everything after it, the solve included, is "
                    "paced by tilemap.generate_step. Then call tilemap.generate_step {job} until it answers "
                    "done: its `result` is what tilemap.generate returns, and `into` is written at that moment, not "
                    "before. The level does not depend on "
                    "how the steps are cut: any `work` or `budgetMs` gives the same level and the same stats.work for "
                    "the same arguments. A job belongs to "
                    "the scene that started it (a scene load drops it) and holds its solver memory until it finishes, "
                    "fails or is cancelled; at most 8 "
                    "run at once and their memory adds up under the same 256 MB limit. Scripts do not need this: "
                    "`tilemap.generate(...)` in a Behaviour "
                    "starts the job, advances it every frame within a budget and places the objects of the sample. "
                    "Example: tilemap.generate_start "
                    "{\"sample\":[\"#####\",\"#...#\",\"#####\"],\"legend\":{\"#\":0},\"size\":[16,12],\"seed\":3}. A "
                    "classic `method` reads no sample; `preview` "
                    "adds `rows` to each step.",
                    generateSchema, false, "scene"},
                   [&I](const Json& a) {
                       drop_stale_jobs(I);
                       if (I.wfcJobs.size() >= kMaxWfcJobs)
                           bad_arg("There are already " + std::to_string(kMaxWfcJobs) + " generations running",
                                   "Wait for one to finish (tilemap.generate_step until done) or drop one with "
                                   "tilemap.generate_cancel {job}.");
                       std::shared_ptr<GenRun> run = prepare_generation(I, a);
                       const int id = I.nextWfcJob++;
                       I.wfcJobs[id] = run;
                       if (run->classic)
                           return Json::object({{"job", id},
                                                {"method", run->method},
                                                {"width", run->width},
                                                {"height", run->height},
                                                {"seed", run->seedValue},
                                                {"cells", run->classic->cell_count()},
                                                {"patterns", 0},
                                                {"memoryBytes", run->memoryBytes}});
                       const wfc::GenStats& st = run->gen->stats();
                       return Json::object({{"job", id},
                                            {"width", run->width},
                                            {"height", run->height},
                                            {"seed", run->seedValue},
                                            {"cells", st.cells},
                                            {"patterns", st.patterns},
                                            {"memoryBytes", run->memoryBytes}});
                   });
    I.commands.add(
        {"tilemap.generate_step",
         "Advance a generation started with tilemap.generate_start by a bounded amount of work.",
         "Does at most `work` units of work (default 500000, about 10 ms of a Debug build; the same unit as "
         "stats.work) or, with `budgetMs`, steps until that many milliseconds have passed (at least one "
         "step). Returns {done:false, progress, attempts, work, contradictions, rejected} while it runs "
         "(progress 0..1 follows the solver: inside an attempt it is the share of cells decided, scaled into "
         "that attempt's part of the bar (the first attempt covers 0 to 0.8, each retry a quarter of what is "
         "left), so it moves while the solver works and never goes down when an attempt restarts; it is 1 "
         "only when done; a classic method follows its generator the same way, `contradictions` is 0 and, "
         "when the job was started with `preview`, a step that is not done also returns `rows`) and {done:true, "
         "progress:1, result} when the level is finished, `result` being "
         "what tilemap.generate returns. A step can overshoot its budget by one unit of the algorithm: an "
         "attempt (its reset, the solve, the output, the counts and the reachability check) advances in "
         "chunks of about 16384 units, so a step stays near its budget. Example: tilemap.generate_step "
         "{\"job\":1,\"work\":200000}" FA_COMMAND_DETAILS
         "Three pieces are not cut and run to their end inside one step: the rebuild of the entropy heap "
         "when it is at its allowance (a pass over at most 4 entries per cell), the re-tiling of a terrain "
         "(Tiled) level by the reachability check (one pass over the grid) and each path search of the "
         "reachability check (one A* bounded by the grid, at most 16 per attempt). Errors (the generation "
         "failed, hit `maxWork`, the entity of `into` is gone) end the job. A job whose scene was unloaded "
         "no longer exists.",
         parse_schema(R"json({"type":"object","required":["job"],"properties":{
               "job":{"type":"integer","minimum":1,"description":"The job tilemap.generate_start returned."},
               "work":{"type":"integer","default":500000,"minimum":1,"maximum":100000000,"description":"Units of work to do in this call (stats.work counts the same units)."},
               "budgetMs":{"type":"number","exclusiveMinimum":0,"maximum":1000,"description":"Instead of `work`: step until this many milliseconds have passed (at least one step). How far a job gets in a call then depends on the machine, never the level."}}})json"),
         false, "scene"},
        [&I](const Json& a) {
            drop_stale_jobs(I);
            const int id = job_id_arg(a);
            std::shared_ptr<GenRun> run = job_of(I, id);
            if (!run)
                throw CommandError("not_found", "There is no generation with job " + std::to_string(id),
                                   "A job ends when it finishes, fails, is cancelled, or when its scene is unloaded. "
                                   "tilemap.generate_start returns the number to use.");
            long long work = kFrameWork;
            if (a.contains("work") && (!whole_number(a["work"], work) || work < 1 || work > 100'000'000))
                bad_arg("'work' must be a whole number between 1 and 100000000, got " + describe_json_value(a["work"]),
                        "Units of work for this call. Default " + std::to_string(kFrameWork) + ".");
            double budgetMs = 0.0;
            if (a.contains("budgetMs") && (!a["budgetMs"].is_number() || a["budgetMs"].get<double>() <= 0.0 ||
                                           a["budgetMs"].get<double>() > 1000.0))
                bad_arg("'budgetMs' must be a number of milliseconds above 0 and up to 1000, got " +
                            describe_json_value(a["budgetMs"]),
                        "Example: \"budgetMs\": 4.");
            if (a.contains("budgetMs")) budgetMs = a["budgetMs"].get<double>();
            try {
                const bool done = step_generation(*run, work, budgetMs);
                if (!done) return step_result(*run, false);
                Json out = step_result(*run, true);
                out["result"] = finish_generation(I, *run);
                I.wfcJobs.erase(id);
                return out;
            } catch (...) {
                I.wfcJobs.erase(id);  // a job that failed has nothing left to step
                throw;
            }
        });
    I.commands.add(
        {"tilemap.generate_cancel", "Drop a generation started with tilemap.generate_start and free its memory.",
         "Idempotent: an unknown job (finished, failed, already cancelled, or dropped by a scene load) answers "
         "{cancelled:false}. Example: tilemap.generate_cancel {\"job\":1}",
         parse_schema(
             R"json({"type":"object","required":["job"],"properties":{"job":{"type":"integer","minimum":1,"description":"The job tilemap.generate_start returned."}}})json"),
         false, "scene"},
        [&I](const Json& a) {
            const int id = job_id_arg(a);
            return Json::object({{"cancelled", I.wfcJobs.erase(id) > 0}});
        });

    // Capabilities (capability.h): what each command does outside the engine's memory.
    declare_command_capabilities(I.commands, {
                                                 {"tilemap.generate", capability_sets::changes_state()},
                                                 {"tilemap.generate_start", capability_sets::changes_state()},
                                                 {"tilemap.generate_step", capability_sets::changes_state()},
                                                 {"tilemap.generate_cancel", capability_sets::changes_state()},
                                             });
}

}  // namespace fa
