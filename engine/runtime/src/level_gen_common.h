// Shared pieces of the level generators. tilemap.generate (Wave Function Collapse, wfc_commands.cpp) is the first user; the
// classic methods (`method` of tilemap.generate), tilemap.rewrite, tilemap.fov / tilemap.line_of_sight,
// level.generate_progression / level.check_progression and level.assemble are the planned ones. Internal to engine/runtime:
// nothing here is public API, and nothing here changes behaviour of the commands (argument schema, doc strings and error texts live
// in the callers and in the parsers below, and are the ones tilemap.generate has always had).
//
//   bad_arg, whole_number, int_arg, bool_arg   argument checks that throw CommandError("invalid_argument") with a hint
//   SampleData, read_sample, ascii_args_from   the sample of a level: the Tilemap of an entity, or ASCII rows + `legend`
//   GlyphBook                                  the ASCII form of a level (tile -> glyph, with a legend scene.place_ascii accepts)
//   ModelView, TileRefs, resolve_refs          what a constraint's `tile` means in a model (glyphs, tile numbers, terrains)
//   glyph_model_view                           a ModelView over the glyphs of an ASCII SampleData (no solver model needed)
//   PlaceRule, Constraints, parse_constraints  the `constraints` argument: cell rules, forbidden symbols, counts, `place`
//   ReachSpec, parse_reachability, ReachCheck  the `reachability` argument and the check that follows nav.find_tile_path
//   PlaceFinish                                constraints.place: put markers where a rule says, on walking distances
//   judge_filled_grid                          run place, cell rules, counts and reachability on a grid that is already filled
//
// A generator that does not use WFC fills a grid of symbols itself (symbol = index of a glyph of the SampleData built from its
// `legend`), then calls judge_filled_grid; a failure is retried by the caller with the next derived seed.
#pragma once

#include <algorithm>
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
#include <utility>
#include <vector>

#include "engine_impl.h"
#include "fa/core/fs.h"
#include "fa/core/math.h"
#include "fa/core/perf.h"
#include "fa/core/strings.h"
#include "fa/core/utf8.h"
#include "fa/physics/nav.h"
#include "fa/scene/autotile.h"
#include "fa/scene/tilemap.h"
#include "fa/scene/wfc.h"

namespace fa::level_gen_detail {

constexpr std::size_t kReachPaths = 16;  // paths the reachability report lists
constexpr std::size_t kReachAreas = 5;   // unreachable areas the report lists

[[noreturn]] void bad_arg(const std::string& message, const std::string& hint = {});
bool whole_number(const Json& v, long long& out);
int int_arg(const Json& a, const char* key, int fallback, int lo, int hi, const std::string& hint);
bool bool_arg(const Json& a, const char* key, bool fallback);

// ------------------------------------------------------------------------------------------------------------ the sample
struct SampleData {
    bool present = false;
    bool ascii = false;
    std::string source;  // "the Tilemap of entity 'rooms'" / "the ASCII rows"
    int width = 0;
    int height = 0;
    std::vector<int> tiles;         // tile value of every cell (-1 = none); for ASCII the tile of the cell's glyph
    AsciiSample glyphs;             // ASCII samples: the cells are indexes into glyphs.glyphs
    Json terrains = Json::array();  // the Tilemap's autotile rules (entity samples)
    Json solidTiles = Json::
        array();  // the tiles that block: Tilemap.solidTiles of an entity sample, `tilemap.solidTiles` of ASCII arguments
};

Json ascii_args_from(const Json& a, const Json& sample);
SampleData read_sample(Engine::Impl& I, const Json& a);

// ------------------------------------------------------------------------------------------------------------ glyphs
// The ASCII form of a generated level: which character stands for which tile, with a legend scene.place_ascii accepts.
class GlyphBook {
public:
    explicit GlyphBook(const SampleData& sample) {
        if (!sample.ascii) return;
        for (const AsciiSampleGlyph& g : sample.glyphs.glyphs) {
            reserved_.insert(g.glyph);
            if (!g.hasPrefab && !tileGlyph_.count(g.tile)) {
                tileGlyph_[g.tile] = g.glyph;
                entry_[g.glyph] = g.legendEntry;
            }
        }
    }

    // The glyph for a tile value, and (in `legend`) its entry.
    const std::string& glyph_for_tile(int tile) {
        auto it = tileGlyph_.find(tile);
        if (it != tileGlyph_.end()) return it->second;
        std::string g;
        if (tile < 0 && !reserved_.count(".")) {
            g = ".";
        } else {
            g = next_palette();
        }
        reserved_.insert(g);
        entry_[g] = tile < 0 && g == "." ? Json() : Json(tile);
        return tileGlyph_.emplace(tile, g).first->second;
    }

    void use(const std::string& glyph, Json& legend) const {
        auto it = entry_.find(glyph);
        if (it != entry_.end() && !it->second.is_null()) legend[glyph] = it->second;
    }

private:
    std::string next_palette() {
        static const std::string kFirst =
            "#%=+*~^@&$:;-_|!?<>/\\ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";
        for (;;) {
            std::string g;
            if (paletteIndex_ < kFirst.size())
                g = std::string(1, kFirst[paletteIndex_]);
            else
                g = utf8_encode(char32_t(
                    0x100 + (paletteIndex_ - kFirst.size())));  // Latin Extended and beyond: one code point per glyph
            ++paletteIndex_;
            if (!reserved_.count(g)) return g;
        }
    }

    std::set<std::string> reserved_;
    std::map<int, std::string> tileGlyph_;
    std::map<std::string, Json> entry_;
    std::size_t paletteIndex_ = 0;
};

// ------------------------------------------------------------------------------------------------------------ tile references
// What a constraint's `tile` means in this model: the glyphs of an ASCII sample, the tile numbers of a Tilemap sample or of the
// tiled model (and the names of its terrains), -1 for an empty cell.
struct ModelView {
    bool tiled = false;
    const SampleData* sample = nullptr;
    const std::vector<int>* symbolTile = nullptr;  // symbol -> tile value (not for ASCII overlapping)
    const std::vector<Terrain>* terrains = nullptr;
    int symbolCount = 0;

    bool glyph_symbols() const { return !tiled && sample && sample->ascii; }
    // The tile value a symbol stands for (-1 = empty or a glyph without a tile).
    int tile_of(int symbol) const {
        if (glyph_symbols()) return sample->glyphs.glyphs[std::size_t(symbol)].tile;
        return (*symbolTile)[std::size_t(symbol)];
    }
    bool has_prefab(int symbol) const {
        return glyph_symbols() && sample->glyphs.glyphs[std::size_t(symbol)].hasPrefab;
    }
    // A glyph the legend defines but the sample rows never draw: no pattern holds it, only `constraints.place` can put it in the level.
    bool place_only(int symbol) const {
        return glyph_symbols() && sample->glyphs.glyphs[std::size_t(symbol)].placeOnly;
    }
};

struct TileRefs {
    std::vector<int> symbols;  // ascending, no duplicates
    std::string label;         // "'#'", "tile 3", "terrain 'grass'"
};

std::string options_list(const ModelView& mv);
// `allowPlaceOnly`: a glyph that only the legend defines is accepted (for `constraints.place`); everywhere else it is refused, because the
// solver never produces it.
TileRefs resolve_refs(const ModelView& mv, const Json& v, const std::string& pointer, bool allowPlaceOnly = false);

// A ModelView over the glyphs of an ASCII sample (`sample.ascii`): symbol i is glyph i of `sample.glyphs`. For a generator that
// has no solver model; `view.tiled` is false and no terrain is involved.
inline ModelView glyph_model_view(const SampleData& sample) {
    ModelView v;
    v.sample = &sample;
    v.symbolCount = int(sample.glyphs.glyphs.size());
    return v;
}

// The glyphs `constraints.place` of `a` names that the legend defines but the sample rows do not draw join the sample's glyphs (as symbols no
// pattern holds), so the generated level can hold them. Only the ones named in a place entry: nothing else of the legend becomes a symbol.
void adopt_place_glyphs(SampleData& sample, const Json& a);

// ------------------------------------------------------------------------------------------------------------ constraints
constexpr std::size_t kMaxPlaceRules = 16;  // entries of constraints.place
constexpr int kMaxPlaceCount = 1000;        // cells one entry places

// One entry of constraints.place: put `count` cells of `symbol` into the finished level, chosen by `where`.
struct PlaceRule {
    enum class Where { Farthest, Nearest, Random };
    std::string pointer;  // "/constraints/place/0"
    int symbol = 0;       // the symbol written
    std::string label;    // "'>'"
    int count = 1;
    Where where = Where::Random;
    bool hasFromTile =
        false;  // distances are measured from every cell holding one of fromSymbols (else from reachability.from)
    std::vector<int> fromSymbols;
    std::string fromLabel;
    bool hasOn = false;  // only cells holding one of onSymbols may be replaced (else: any walkable cell)
    std::vector<int> onSymbols;
    std::string onLabel;
};

const char* where_name(PlaceRule::Where w);

struct Constraints {
    std::vector<wfc::CellRule> cellRules;
    std::vector<PlaceRule> place;
    std::vector<int> forbidden;
    std::vector<wfc::CountRule> counts;
    std::vector<std::string> countLabels;
    int fixedCells = 0;
    bool repair =
        true;  // a missed minimum is repaired on the next attempt by pinning cells (wfc::GenerateOptions::pinMissing)
    bool any() const { return !cellRules.empty() || !forbidden.empty() || !counts.empty() || !place.empty(); }
};

void unknown_keys(const Json& obj, const std::set<std::string>& known, const std::string& pointer);
void parse_cell(const Json& v, const std::string& pointer, int width, int height, int& x, int& y);
Constraints parse_constraints(const Json& a, const ModelView& mv, int width, int height);

// ------------------------------------------------------------------------------------------------------------ reachability
struct ReachSpec {
    bool enabled = false;
    bool hasFrom = false;
    int fromX = 0, fromY = 0;
    std::vector<std::pair<int, int>> toCells;  // explicit cells that must be reachable
    std::vector<int> toSymbols;                // every cell holding one of these symbols must be reachable
    std::string toLabel;
    bool allConnected = false;
    bool diagonals = false;
    NavTileRules rules;  // which tile indexes block and what each costs: the rule nav.find_tile_path applies
};

ReachSpec parse_reachability(const Json& a, const ModelView& mv, const SampleData& sample, const Tilemap* into,
                             const Constraints& cons, int width, int height);
std::string cell_text(int x, int y);

// Is the level playable: the start reaches every goal, and (allConnected) all walkable cells form one area. The generator hands it
// each finished grid (`symbols`); `tilesOf` turns that into what the level will hold (after re-tiling). The walk follows
// nav.find_tile_path: each cell's cost comes from the same NavTileRules that nav_tile_grid_from_tiles uses (applied in chunks here), 4-way or
// 8-way without cutting corners, a cell with a negative cost blocks. A test compares the verdicts with nav.find_tile_path.
// It runs in pieces (wfc::GridCheck): the tiles, the cost grid, the flood fill, the areas, the goal scan and each path are separate
// steps, so a big grid does not make one frame long. The tiles, costs, flood fill, areas and goal scan advance in chunks of `chunk`
// units. Two pieces are NOT cut and run to their end inside one step: the re-tiling of a terrain (Tiled) level, one call of
// retile_terrain_grid over the whole grid, and each path search, one call of nav_find_tile_path (bounded by the grid; at most
// kReachPaths of them, one per step). `work` gets the deterministic cost: one unit per cell for the tiles and for the cost grid, one
// per cell scanned and one per cell flooded, one per area, one per cell for the goal scan and one per cell of the grid for each path.
class ReachCheck : public wfc::GridCheck {
public:
    using TileOfSymbol = std::function<int(int)>;  // the tile a solver symbol becomes (before re-tiling)
    using Retile =
        std::function<void(std::vector<int>&)>;  // a terrain level: the whole-grid re-tiling; empty otherwise
    ReachCheck(const ReachSpec& spec, int width, int height, TileOfSymbol tileOf, Retile retile)
        : spec_(spec), width_(width), height_(height), tileOf_(std::move(tileOf)), retile_(std::move(retile)) {}

    Json report;  // what the last verdict was based on (a refused grid's report too)

    void begin(const std::vector<int>& cells) override {
        symbols_ = &cells;
        phase_ = Phase::Tiles;
        tiles_.clear();
        grid_ = NavTileGrid();
        areaOf_.clear();
        areas_.clear();
        queue_.clear();
        goals_.clear();
        want_.clear();
        paths_ = Json::array();
        lost_ = Json::array();
        scan_ = 0;
        head_ = 0;
        flooding_ = false;
        walkable_ = 0;
        mainArea_ = -1;
        cutCells_ = 0;
        top_.clear();
        cutCount_ = 0;
        areaScan_ = 0;
        goalAt_ = 0;
        lostCount_ = 0;
        firstLost_.clear();
        report = Json::object();
    }

    Verdict step(std::int64_t chunk, std::string& why, std::int64_t& work) override {
        const std::int64_t cells = std::int64_t(width_) * height_;
        switch (phase_) {
            case Phase::Tiles: {
                if (scan_ == 0) tiles_.assign(symbols_->size(), -1);
                const std::size_t to = std::min(tiles_.size(), scan_ + std::size_t(chunk));
                for (std::size_t i = scan_; i < to; ++i) tiles_[i] = tileOf_((*symbols_)[i]);
                work += std::int64_t(to - scan_);
                scan_ = to;
                if (scan_ >= tiles_.size()) {
                    scan_ = 0;
                    phase_ = retile_ ? Phase::Retile : Phase::Costs;
                    grid_.width = width_;
                    grid_.height = height_;
                    grid_.cost.resize(tiles_.size());
                }
                return Verdict::More;
            }
            case Phase::Retile:
                retile_(tiles_);  // one call over the whole grid: see the comment of the class
                work += cells;
                phase_ = Phase::Costs;
                return Verdict::More;
            case Phase::Costs: {
                const std::size_t to = std::min(tiles_.size(), scan_ + std::size_t(chunk));
                for (std::size_t i = scan_; i < to; ++i) grid_.cost[i] = spec_.rules.cost(tile_index(tiles_[i]));
                work += std::int64_t(to - scan_);
                scan_ = to;
                if (scan_ >= tiles_.size()) {
                    areaOf_.assign(tiles_.size(), -1);
                    scan_ = 0;
                    phase_ = Phase::Flood;
                }
                return Verdict::More;
            }
            case Phase::Flood: flood(chunk, work); return Verdict::More;
            case Phase::Main: find_main(chunk, work); return Verdict::More;
            case Phase::Cut: count_cut(chunk, work); return Verdict::More;
            case Phase::Prepare: return prepare(why);
            case Phase::GoalScan: {
                const std::size_t to = std::min(tiles_.size(), scan_ + std::size_t(chunk));
                for (std::size_t i = scan_; i < to; ++i)
                    if (want_.count((*symbols_)[i]))
                        goals_.push_back({int(i % std::size_t(width_)), int(i / std::size_t(width_))});
                work += std::int64_t(to - scan_);
                scan_ = to;
                if (scan_ >= tiles_.size()) phase_ = Phase::Paths;
                return Verdict::More;
            }
            case Phase::Paths: return paths(chunk, why, work);
        }
        return Verdict::Refused;
    }

private:
    enum class Phase { Tiles, Retile, Costs, Flood, Main, Cut, Prepare, GoalScan, Paths };
    struct Area {
        int cells = 0;
        int minX = 0, minY = 0, maxX = 0, maxY = 0;
        int firstX = 0, firstY = 0;
    };

    ReachSpec spec_;
    int width_, height_;
    TileOfSymbol tileOf_;
    Retile retile_;
    const std::vector<int>* symbols_ = nullptr;
    Phase phase_ = Phase::Tiles;
    std::vector<int> tiles_;
    NavTileGrid grid_;
    std::vector<int> areaOf_;
    std::vector<Area> areas_;
    std::vector<std::int32_t> queue_;  // the cells of the area being flooded
    std::size_t head_ = 0, scan_ = 0;
    bool flooding_ = false;
    Area area_;
    std::size_t walkable_ = 0;
    int mainArea_ = -1;
    std::vector<std::size_t>
        top_;  // the (at most kReachAreas) biggest areas that are not the main one, biggest first, ties by number
    std::size_t cutCount_ = 0, areaScan_ = 0;  // areas that are not the main one; the area the Main / Cut passes are at
    long long cutCells_ = 0;
    std::vector<std::pair<int, int>> goals_;
    std::set<int> want_;
    std::size_t goalAt_ = 0, lostCount_ = 0;
    std::string firstLost_;
    Json paths_ = Json::array(), lost_ = Json::array();

    std::size_t at(int x, int y) const { return std::size_t(y) * std::size_t(width_) + std::size_t(x); }
    bool open(int x, int y) const {
        return x >= 0 && y >= 0 && x < width_ && y < height_ && grid_.cost[at(x, y)] >= 0.0f;
    }

    // Areas: flood fill every walkable cell, scanning rows top to bottom so the numbering never depends on anything but the grid.
    void flood(std::int64_t chunk, std::int64_t& work) {
        static constexpr int kStep[8][2] = {{1, 0}, {0, 1}, {-1, 0}, {0, -1}, {1, 1}, {-1, 1}, {-1, -1}, {1, -1}};
        const int dirs = spec_.diagonals ? 8 : 4;
        std::int64_t units = 0;
        while (units < chunk) {
            if (flooding_) {
                if (head_ >= queue_.size()) {
                    areas_.push_back(area_);
                    flooding_ = false;
                    continue;
                }
                const std::int32_t idx = queue_[head_++];
                ++units;
                const int cx = int(idx % width_), cy = int(idx / width_);
                ++area_.cells;
                area_.minX = std::min(area_.minX, cx);
                area_.maxX = std::max(area_.maxX, cx);
                area_.minY = std::min(area_.minY, cy);
                area_.maxY = std::max(area_.maxY, cy);
                const int id = int(areas_.size());
                for (int d = 0; d < dirs; ++d) {
                    const int nx = cx + kStep[d][0], ny = cy + kStep[d][1];
                    if (!open(nx, ny) || areaOf_[at(nx, ny)] >= 0) continue;
                    if (d >= 4 && !(open(cx + kStep[d][0], cy) && open(cx, cy + kStep[d][1])))
                        continue;  // no corner cutting
                    areaOf_[at(nx, ny)] = id;
                    queue_.push_back(std::int32_t(at(nx, ny)));
                }
                continue;
            }
            if (scan_ >= grid_.cost.size()) {
                phase_ = Phase::Main;
                areaScan_ = 0;
                break;
            }
            const std::size_t i = scan_++;
            ++units;
            const int x = int(i % std::size_t(width_)), y = int(i / std::size_t(width_));
            if (!open(x, y)) continue;
            ++walkable_;
            if (areaOf_[i] >= 0) continue;
            area_ = Area();
            area_.minX = area_.maxX = area_.firstX = x;
            area_.minY = area_.maxY = area_.firstY = y;
            queue_.assign(1, std::int32_t(i));
            head_ = 0;
            areaOf_[i] = int(areas_.size());
            flooding_ = true;
        }
        work += units;
    }

    // The area everything is measured from: the one holding the start, or the biggest (the first of equals). One pass over the areas.
    void find_main(std::int64_t chunk, std::int64_t& work) {
        if (spec_.hasFrom) {
            mainArea_ = open(spec_.fromX, spec_.fromY) ? areaOf_[at(spec_.fromX, spec_.fromY)] : -1;
            areaScan_ = 0;
            phase_ = Phase::Cut;
            return;
        }
        const std::size_t to = std::min(areas_.size(), areaScan_ + std::size_t(chunk));
        for (std::size_t i = areaScan_; i < to; ++i)
            if (mainArea_ < 0 || areas_[i].cells > areas_[std::size_t(mainArea_)].cells) mainArea_ = int(i);
        work += std::int64_t(to - areaScan_);
        areaScan_ = to;
        if (areaScan_ >= areas_.size()) {
            areaScan_ = 0;
            phase_ = Phase::Cut;
        }
    }

    // The areas that are not the main one: how many, how many cells, and the kReachAreas biggest (a stable order: the bigger first,
    // the lower number first among equals, as a stable sort by size would give). One pass over the areas.
    void count_cut(std::int64_t chunk, std::int64_t& work) {
        const std::size_t to = std::min(areas_.size(), areaScan_ + std::size_t(chunk));
        for (std::size_t i = areaScan_; i < to; ++i) {
            if (int(i) == mainArea_) continue;
            ++cutCount_;
            cutCells_ += areas_[i].cells;
            std::size_t pos = top_.size();
            while (pos > 0 && areas_[top_[pos - 1]].cells < areas_[i].cells) --pos;
            if (pos >= kReachAreas) continue;
            top_.insert(top_.begin() + std::ptrdiff_t(pos), i);
            if (top_.size() > kReachAreas) top_.pop_back();
        }
        work += std::int64_t(to - areaScan_);
        areaScan_ = to;
        if (areaScan_ >= areas_.size()) phase_ = Phase::Prepare;
    }

    // The report of what is cut off, and the goals.
    Verdict prepare(std::string& why) {
        if (spec_.hasFrom) report["from"] = Json::array({spec_.fromX, spec_.fromY});
        report["walkableCells"] = walkable_;
        report["reachableCells"] = mainArea_ >= 0 ? areas_[std::size_t(mainArea_)].cells : 0;
        Json cutList = Json::array();
        for (std::size_t k = 0; k < top_.size(); ++k) {
            const Area& ar = areas_[top_[k]];
            cutList.push_back(
                Json::object({{"cells", ar.cells},
                              {"rect", Json::array({ar.minX, ar.minY, ar.maxX - ar.minX + 1, ar.maxY - ar.minY + 1})},
                              {"at", Json::array({ar.firstX, ar.firstY})}}));
        }
        report["unreachable"] = Json::object({{"cells", cutCells_}, {"areas", cutCount_}, {"largest", cutList}});
        if (spec_.hasFrom && !open(spec_.fromX, spec_.fromY)) {
            why = "the start " + cell_text(spec_.fromX, spec_.fromY) + " is a blocked cell (tile " +
                  std::to_string(tile_index(tiles_[at(spec_.fromX, spec_.fromY)])) + ")";
            return Verdict::Refused;
        }
        // Goals: explicit cells first, then every cell holding a goal tile, top to bottom (the goal scan).
        goals_ = spec_.toCells;
        if (!spec_.toSymbols.empty()) {
            want_ = std::set<int>(spec_.toSymbols.begin(), spec_.toSymbols.end());
            scan_ = 0;
            phase_ = Phase::GoalScan;
        } else {
            phase_ = Phase::Paths;
        }
        return Verdict::More;
    }

    // Each goal: reachable or lost, and a path for the first kReachPaths of the reachable ones. One A* search is one unit of this step.
    Verdict paths(std::int64_t chunk, std::string& why, std::int64_t& work) {
        const std::int64_t cells = std::int64_t(width_) * height_;
        NavTileOptions nopt;
        nopt.diagonals = spec_.diagonals;
        nopt.maxNodes =
            int(std::min<std::size_t>(grid_.cost.size() * 2 + 16, std::size_t(std::numeric_limits<int>::max())));
        std::int64_t units = 0;
        while (goalAt_ < goals_.size() && units < chunk) {
            const auto [gx, gy] = goals_[goalAt_++];
            const bool reachable = open(gx, gy) && areaOf_[at(gx, gy)] == mainArea_;
            ++units;
            ++work;
            if (!reachable) {
                if (lostCount_++ < kReachAreas) lost_.push_back(Json::array({gx, gy}));
                if (firstLost_.empty()) firstLost_ = cell_text(gx, gy);
                continue;
            }
            if (paths_.size() < kReachPaths) {
                units += cells;
                work += cells;
                const NavTilePath path = nav_find_tile_path(grid_, spec_.fromX, spec_.fromY, gx, gy, nopt);
                // The cost is a sum in fixed point: rounded, so the report does not differ in the last digit between builds.
                if (path.found)
                    paths_.push_back(Json::object({{"to", Json::array({gx, gy})},
                                                   {"steps", path.cells.empty() ? 0 : path.cells.size() - 1},
                                                   {"cost", std::round(double(path.cost) * 1000.0) / 1000.0}}));
            }
        }
        if (goalAt_ < goals_.size()) return Verdict::More;
        report["goals"] = goals_.size();
        report["paths"] = paths_;
        if (lostCount_ > 0) report["unreachableGoals"] = lost_;
        if (lostCount_ > 0) {
            why = "no route from the start " + cell_text(spec_.fromX, spec_.fromY) + " to " +
                  std::to_string(lostCount_) + " of " + std::to_string(goals_.size()) + " goal cell(s), the first at " +
                  firstLost_ + "; " + std::to_string(cutCells_) + " walkable cells in " + std::to_string(cutCount_) +
                  " other area(s) are cut off";
            return Verdict::Refused;
        }
        if (spec_.allConnected && cutCount_ > 0) {
            const Area& ar = areas_[top_.front()];
            refusedCutOff = true;
            why = std::to_string(cutCount_) + " walkable area(s) are cut off from the main one (" +
                  std::to_string(cutCells_) + " cells), the biggest around " + cell_text(ar.firstX, ar.firstY);
            return Verdict::Refused;
        }
        return Verdict::Accepted;
    }
};

// ------------------------------------------------------------------------------------------------------------ place
// constraints.place: after the solver, put the markers (an entrance, an exit, a boss) where their rule says, on the walking distances of
// the level (the same blocking tiles and costs as `reachability`). It runs inside the generator (wfc::GridFinish), before the counts
// and the reachability check judge the grid, in pieces like the check: the tiles, the cost grid, the distances (Dijkstra, a chunk of cells
// per step) and the scan for candidates are separate steps, so a big grid does not make one frame long. Entries run in order, each on the
// grid the earlier ones changed. Memory is bounded: one distance per cell and the best `count` candidates, kept in a heap (no sort of all
// candidates). Every draw comes from an Rng seeded from the seed of the attempt, so the same seed gives the same level.
class PlaceFinish : public wfc::GridFinish {
public:
    using Verdict = wfc::GridCheck::Verdict;
    using TileOfSymbol = std::function<int(int)>;
    using Retile = std::function<void(std::vector<int>&)>;
    PlaceFinish(std::vector<PlaceRule> rules, const ReachSpec& reach, const std::vector<wfc::CellRule>& fixed,
                int width, int height, TileOfSymbol tileOf, Retile retile)
        : rules_(std::move(rules)), reach_(reach), width_(width), height_(height), tileOf_(std::move(tileOf)),
          retile_(std::move(retile)) {
        for (const wfc::CellRule& f : fixed) fixed_.push_back(std::size_t(f.y) * std::size_t(width) + std::size_t(f.x));
        std::sort(fixed_.begin(), fixed_.end());
    }

    Json report = Json::array();  // what the last grid it finished got: one entry per rule

    void begin(std::vector<int>& cells, std::uint64_t seed) override {
        grid_ = &cells;
        rng_.reseed(wfc::derive_attempt_seed(seed, 0x51ACE));
        rule_ = 0;
        phase_ = Phase::Start;
        placed_.clear();
        report = Json::array();
        free_arrays();
    }

    Verdict step(std::int64_t chunk, std::string& why, std::int64_t& work) override {
        const std::size_t cells = grid_->size();
        if (rule_ >= rules_.size()) return Verdict::Accepted;
        const PlaceRule& rule = rules_[rule_];
        switch (phase_) {
            case Phase::Start:
                scan_ = 0;
                best_.clear();
                seen_ = 0;
                needDist_ =
                    reach_.enabled && (rule.where != PlaceRule::Where::Random || rule.hasFromTile || reach_.hasFrom);
                if (reach_.enabled) {
                    tiles_.assign(cells, -1);
                    phase_ = Phase::Tiles;
                } else {
                    phase_ = Phase::Scan;
                }
                return Verdict::More;
            case Phase::Tiles: {
                const std::size_t to = std::min(cells, scan_ + std::size_t(chunk));
                for (std::size_t i = scan_; i < to; ++i) tiles_[i] = tileOf_((*grid_)[i]);
                work += std::int64_t(to - scan_);
                scan_ = to;
                if (scan_ < cells) return Verdict::More;
                if (retile_) {
                    retile_(tiles_);  // one call over the whole grid, as in the reachability check
                    work += std::int64_t(cells);
                }
                cost_.assign(cells, 0.0f);
                scan_ = 0;
                phase_ = Phase::Costs;
                return Verdict::More;
            }
            case Phase::Costs: {
                const std::size_t to = std::min(cells, scan_ + std::size_t(chunk));
                for (std::size_t i = scan_; i < to; ++i) cost_[i] = reach_.rules.cost(tile_index(tiles_[i]));
                work += std::int64_t(to - scan_);
                scan_ = to;
                if (scan_ < cells) return Verdict::More;
                scan_ = 0;
                if (!needDist_) {
                    phase_ = Phase::Scan;
                    return Verdict::More;
                }
                dist_.assign(cells, kUnreached);
                while (!heap_.empty()) heap_.pop();
                phase_ = Phase::Sources;
                return Verdict::More;
            }
            case Phase::Sources: {
                // Where the walk starts: every cell holding the `from` tile, else the cell of reachability.from.
                if (!rule.hasFromTile) {
                    const std::size_t at = std::size_t(reach_.fromY) * std::size_t(width_) + std::size_t(reach_.fromX);
                    dist_[at] = 0.0;
                    heap_.push({0.0, std::uint32_t(at)});
                    ++sources_;
                    work += 1;
                    phase_ = Phase::Dist;
                    return Verdict::More;
                }
                const std::size_t to = std::min(cells, scan_ + std::size_t(chunk));
                for (std::size_t i = scan_; i < to; ++i)
                    if (std::find(rule.fromSymbols.begin(), rule.fromSymbols.end(), (*grid_)[i]) !=
                        rule.fromSymbols.end()) {
                        dist_[i] = 0.0;
                        heap_.push({0.0, std::uint32_t(i)});
                        ++sources_;
                    }
                work += std::int64_t(to - scan_);
                scan_ = to;
                if (scan_ < cells) return Verdict::More;
                if (sources_ == 0) {
                    why = rule.pointer + ": no cell holds " + rule.fromLabel + ", so there is nothing to measure " +
                          where_name(rule.where) + " from";
                    return Verdict::Refused;
                }
                phase_ = Phase::Dist;
                return Verdict::More;
            }
            case Phase::Dist:
                dijkstra(chunk, work);
                if (heap_.empty()) {
                    scan_ = 0;
                    phase_ = Phase::Scan;
                }
                return Verdict::More;
            case Phase::Scan: return scan(rule, chunk, why, work);
        }
        return Verdict::Refused;
    }

private:
    enum class Phase { Start, Tiles, Costs, Sources, Dist, Scan };
    struct Entry {
        double dist = 0.0;
        std::uint32_t key = 0;  // a draw from the Rng: breaks ties between equal distances (and orders nothing else)
        std::uint32_t cell = 0;
    };
    struct Node {
        double dist;
        std::uint32_t cell;
        bool operator>(const Node& o) const { return dist != o.dist ? dist > o.dist : cell > o.cell; }
    };
    static constexpr double kUnreached = std::numeric_limits<double>::infinity();

    std::vector<PlaceRule> rules_;
    ReachSpec reach_;
    int width_, height_;
    TileOfSymbol tileOf_;
    Retile retile_;
    std::vector<std::size_t>
        fixed_;  // output cells a `fixed` constraint or `border` pinned (sorted): a marker never replaces them
    std::vector<int>* grid_ = nullptr;
    Rng rng_;
    std::size_t rule_ = 0;
    Phase phase_ = Phase::Start;
    std::size_t scan_ = 0;
    bool needDist_ = false;
    std::size_t sources_ = 0;
    std::vector<int> tiles_;
    std::vector<float> cost_;
    std::vector<double> dist_;
    std::priority_queue<Node, std::vector<Node>, std::greater<Node>> heap_;
    std::vector<Entry> best_;  // the best `count` candidates so far (a heap, the worst on top) / the reservoir (random)
    std::uint64_t seen_ = 0;
    std::set<std::size_t> placed_;  // cells earlier entries wrote: never replaced again

    void free_arrays() {
        std::vector<int>().swap(tiles_);
        std::vector<float>().swap(cost_);
        std::vector<double>().swap(dist_);
        heap_ = decltype(heap_)();
        best_.clear();
        sources_ = 0;
    }

    bool open(std::size_t i) const { return cost_[i] >= 0.0f; }

    // Walking distance: the cost of entering each cell, summed along the cheapest route (4 neighbours; with `diagonals` 8, a diagonal step
    // costing 1.41421356 times the cell's cost and never cutting a corner). A chunk of heap pops per call.
    void dijkstra(std::int64_t chunk, std::int64_t& work) {
        static constexpr int kStep[8][2] = {{1, 0}, {0, 1}, {-1, 0}, {0, -1}, {1, 1}, {-1, 1}, {-1, -1}, {1, -1}};
        const int dirs = reach_.diagonals ? 8 : 4;
        std::int64_t units = 0;
        while (!heap_.empty() && units < chunk) {
            const Node node = heap_.top();
            heap_.pop();
            ++units;
            if (node.dist > dist_[node.cell]) continue;  // a stale entry: the cell was reached cheaper since
            const int cx = int(node.cell % std::uint32_t(width_)), cy = int(node.cell / std::uint32_t(width_));
            units += dirs;
            for (int d = 0; d < dirs; ++d) {
                const int nx = cx + kStep[d][0], ny = cy + kStep[d][1];
                if (nx < 0 || ny < 0 || nx >= width_ || ny >= height_) continue;
                const std::size_t ni = std::size_t(ny) * std::size_t(width_) + std::size_t(nx);
                if (!open(ni)) continue;
                if (d >= 4) {
                    const std::size_t a = std::size_t(cy) * std::size_t(width_) + std::size_t(nx),
                                      b = std::size_t(ny) * std::size_t(width_) + std::size_t(cx);
                    if (!open(a) || !open(b)) continue;  // no corner cutting
                }
                const double nd = node.dist + double(cost_[ni]) * (d >= 4 ? 1.41421356237 : 1.0);
                if (nd < dist_[ni]) {
                    dist_[ni] = nd;
                    heap_.push({nd, std::uint32_t(ni)});
                }
            }
        }
        work += units;
    }

    // Is `a` a better pick than `b` for this rule (the best sorts first).
    static bool better(PlaceRule::Where where, const Entry& a, const Entry& b) {
        if (a.dist != b.dist) return where == PlaceRule::Where::Farthest ? a.dist > b.dist : a.dist < b.dist;
        return a.key != b.key ? a.key < b.key : a.cell < b.cell;
    }

    Verdict scan(const PlaceRule& rule, std::int64_t chunk, std::string& why, std::int64_t& work) {
        const std::size_t cells = grid_->size();
        const std::size_t to = std::min(cells, scan_ + std::size_t(chunk));
        const std::size_t want = std::size_t(rule.count);
        const std::size_t fromCell = std::size_t(reach_.fromY) * std::size_t(width_) + std::size_t(reach_.fromX);
        const auto worse_first = [&](const Entry& a, const Entry& b) {
            return better(rule.where, a, b);
        };  // heap order: the worst on top
        for (std::size_t i = scan_; i < to; ++i) {
            const int symbol = (*grid_)[i];
            if (symbol == rule.symbol) continue;
            if (rule.hasOn && std::find(rule.onSymbols.begin(), rule.onSymbols.end(), symbol) == rule.onSymbols.end())
                continue;
            if (reach_.enabled && !open(i)) continue;  // a blocked cell is not walkable: nothing stands there
            if (needDist_ && !(dist_[i] < kUnreached)) continue;
            if (needDist_ && (rule.hasFromTile ? std::find(rule.fromSymbols.begin(), rule.fromSymbols.end(), symbol) !=
                                                     rule.fromSymbols.end()
                                               : i == fromCell))
                continue;  // the start itself
            if (std::binary_search(fixed_.begin(), fixed_.end(), i) || placed_.count(i)) continue;
            Entry e;
            e.dist = needDist_ ? dist_[i] : 0.0;
            e.key = rng_.next_u32();
            e.cell = std::uint32_t(i);
            ++seen_;
            if (rule.where == PlaceRule::Where::Random) {
                // Reservoir sampling (algorithm R): every candidate ends up with the same chance, in O(count) memory.
                if (best_.size() < want)
                    best_.push_back(e);
                else {
                    const std::uint64_t j = std::uint64_t(rng_.next_u32()) % seen_;
                    if (j < want) best_[std::size_t(j)] = e;
                }
            } else if (best_.size() < want) {
                best_.push_back(e);
                std::push_heap(best_.begin(), best_.end(), worse_first);
            } else if (better(rule.where, e, best_.front())) {
                std::pop_heap(best_.begin(), best_.end(), worse_first);
                best_.back() = e;
                std::push_heap(best_.begin(), best_.end(), worse_first);
            }
        }
        work += std::int64_t(to - scan_);
        scan_ = to;
        if (scan_ < cells) return Verdict::More;
        if (best_.size() < want) {
            why = rule.pointer + ": only " + std::to_string(best_.size()) + " cell(s) can take " + rule.label + " (" +
                  std::to_string(rule.count) + " wanted)" +
                  (rule.hasOn ? " on " + rule.onLabel : std::string(" on a walkable cell")) +
                  (needDist_ ? " that can be walked to" : "");
            return Verdict::Refused;
        }
        if (rule.where == PlaceRule::Where::Random)
            std::sort(best_.begin(), best_.end(), [](const Entry& a, const Entry& b) { return a.cell < b.cell; });
        else
            std::sort(best_.begin(), best_.end(), worse_first);  // the best first
        Json at = Json::array(), distances = Json::array();
        for (const Entry& e : best_) {
            (*grid_)[e.cell] = rule.symbol;
            placed_.insert(e.cell);
            at.push_back(Json::array({int(e.cell % std::uint32_t(width_)), int(e.cell / std::uint32_t(width_))}));
            if (needDist_) distances.push_back(std::round(e.dist * 1000.0) / 1000.0);
        }
        Json entry = Json::object(
            {{"tile", rule.label}, {"where", where_name(rule.where)}, {"count", best_.size()}, {"at", at}});
        if (needDist_) entry["distances"] = distances;
        if (rule.hasFromTile)
            entry["from"] = rule.fromLabel;
        else if (needDist_)
            entry["from"] = Json::array({reach_.fromX, reach_.fromY});
        report.push_back(entry);
        ++rule_;
        phase_ = Phase::Start;
        sources_ = 0;
        return rule_ >= rules_.size() ? Verdict::Accepted : Verdict::More;
    }
};

// What judge_filled_grid found out.
struct GridJudgement {
    bool accepted = false;
    std::string
        why;  // set when refused: what the rule said. Count rules use the solver's words (wfc.cpp counts_chunk); the cell-rule,
    // forbidden-symbol and size texts are this function's own (the solver never judges a finished grid with them)
    Json placeReport =
        Json::array();      // constraints.place: one entry per rule (see PlaceFinish::report); empty without `place`
    Json reachReport;       // the reachability report (ReachCheck::report); null without `reachability`
    std::int64_t work = 0;  // units of work spent (the same unit as wfc::GenStats::work)
};

// Runs, on a grid of symbols that something other than the WFC solver has filled, what the solver runs on its own grids: first
// constraints.place (it writes into `cells`), then the cell rules, the forbidden symbols and the count rules of `cons`, then the
// reachability check. `seed` is the seed of the attempt (wfc::derive_attempt_seed(seed, attempt)), `tileOf` turns a symbol into its
// tile value and `retile` (may be empty) is the whole-grid re-tiling of a terrain level. Runs to the end in one call: the caller
// decides how often to call it. `nameOf` (may be empty) names a symbol in the messages (a glyph and its tile); without it they say
// "symbol 3". Every symbol of `cells` must be in 0..symbolCount-1 (asserted: the caller maps its cell kinds to symbols);
// a cell rule outside the grid is reported as a refusal, with its label. Deterministic; it reads no clock.
GridJudgement judge_filled_grid(std::vector<int>& cells, std::uint64_t seed, const Constraints& cons,
                                const ReachSpec& reach, int width, int height, int symbolCount,
                                std::function<int(int)> tileOf, std::function<void(std::vector<int>&)> retile = {},
                                std::function<std::string(int)> nameOf = {});

}  // namespace fa::level_gen_detail
