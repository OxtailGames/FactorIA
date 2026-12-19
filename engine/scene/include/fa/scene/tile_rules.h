// Rule layers and imported tileset data of a Tilemap (M102): the parsed form of the three JSON fields
//   Tilemap.rules          rules that dress cells from the integers of `Tilemap.logic` (the data the evaluator reads)
//   Tilemap.tileAnimations animated tiles (the renderer reads them)
//   Tilemap.tileShapes     collision shapes of single tiles (2D physics reads them)
// Each has a parse_* function that returns the parsed value or the FIRST problem as an Error (like parse_terrains) and a
// *_issues function that returns every problem as TilemapIssues whose JSON pointers are relative to the component
// ("/rules/rules/3/pattern/1"); check_tilemap() reports them when a scene loads. Unknown keys and unknown value names come
// with fa::did_you_mean. Nothing here reads a World, a clock or random state, and every list is capped before it is
// allocated (kMax* below), so hostile input costs bounded work.
//
// THE RULES. {"values": {"ground": 1, "wall": 2}, "seed": 0, "auto": true, "rules": [rule...]}; a rule has
//   name (required, unique), target ("" = this Tilemap, else the NAME of another Tilemap entity), pattern (N rows of N
//   space-separated tokens, N odd 1..7: a value name or number, "*" any, "!x" not x, "." empty, "!." not empty; the centre
//   token is the cell being dressed), tiles (+ optional weights) OR stamp {w, h, tiles} with anchor, chance, seed, mirrorX,
//   mirrorY, offset, every, everyOffset, stop. The component's field doc is the full reference.
//
// WHAT THE EVALUATOR MUST DO WITH A REGION (tile_rules_reach / tile_rules_region): evaluating the cells around an edit at
// (c, r) rewrites every cell of the OUTPUT layers inside the region; a cell no rule writes becomes empty.
#pragma once

#include <cstdint>
#include <map>
#include <span>
#include <string>
#include <vector>

#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/components.h"
#include "fa/scene/tilemap.h"

namespace fa {

// Caps that the parsers check BEFORE they read the entries (a user can reach every one; tests stay far below them).
constexpr int kMaxTileRules = 4096;                  // rules in one Tilemap
constexpr int kMaxPatternSize = 7;                   // N of an N x N pattern
constexpr int kMaxLogicValue = 65535;                // the largest logic value
constexpr int kMaxStampSize = 64;                    // w and h of a stamp
constexpr int kMaxRuleCells = 4096;                  // tiles of a rule (candidates, or stamp w * h)
constexpr int kMaxRuleOffset = 256;                  // |offset| and |anchor| of a rule, in cells
constexpr int kMaxRuleEvery = 65536;                 // `every` and |everyOffset|
constexpr int kMaxLogicValues = 4096;                // names in `values`
constexpr int kMaxTileAnimations = 65536;            // entries of tileAnimations
constexpr int kMaxAnimationFrames = 1024;            // frames of one animation
constexpr int kMaxTileAnimationFramesTotal = 65536;  // frames of all the animations of one Tilemap together
constexpr int kMaxTileShapeEntries = 65536;          // entries of tileShapes
constexpr int kMaxShapesPerTile = 64;                // shapes of one tile
constexpr int kMaxPolygonPoints = 64;                // points of one polygon
constexpr int kMaxTileRulesIssues =
    20;  // errors, and as many warnings, one *_issues call lists (then one line says how many more)

// What one cell of a pattern asks of the logic value there (a cell outside the map reads as 0).
enum class PatternTokenKind : std::uint8_t {
    Any,       // "*"
    Empty,     // "." or "0": the value is 0
    NotEmpty,  // "!.": the value is not 0
    Is,        // "wall" or "2": the value equals `value`
    IsNot,     // "!wall" or "!2": the value differs from `value`
};
struct PatternToken {
    PatternTokenKind kind = PatternTokenKind::Any;
    int value = 0;  // Is / IsNot: 1..65535 (0 is written as Empty / NotEmpty)
    bool operator==(const PatternToken&) const = default;
};

// A block of tiles written with one anchor cell on the matched cell: tiles[y * w + x], -1 = leave that cell as it is.
struct TileStamp {
    int w = 0;
    int h = 0;
    std::vector<int> tiles;
};

// One parsed rule. `pattern` is size x size tokens row-major (row 0 = the row above the centre); `tiles` / `weights` pick
// the tile written, or `stamp` is written when `hasStamp` (then `tiles` and `weights` are empty).
struct TileRule {
    std::string name;
    std::string target;  // "" = the Tilemap that holds the rules
    int size = 1;
    std::vector<PatternToken> pattern;
    std::vector<int> tiles;       // candidate tile values (index + flip bits), at least one unless hasStamp
    std::vector<double> weights;  // empty = equal weights, else one per tile (>= 0, sum > 0)
    bool hasStamp = false;
    TileStamp stamp;
    int anchorX = 0;  // the cell of the stamp put on the matched cell, 0 <= anchor < w / h
    int anchorY = 0;
    double chance = 1.0;  // 0..1
    std::int64_t seed = 0;
    bool mirrorX = false;  // also match the pattern mirrored; the written tile gets the flip bit
    bool mirrorY = false;
    int offsetX = 0;  // cells added to the matched cell where the rule writes
    int offsetY = 0;
    int everyX = 1;  // only cells where (col - everyOffsetX) % everyX == 0 and (row - everyOffsetY) % everyY == 0
    int everyY = 1;
    int everyOffsetX = 0;
    int everyOffsetY = 0;
    bool stop = true;  // the first matching rule wins for that target cell; false = keep looking
};

struct TileRules {
    std::map<std::string, int> values;  // logic value names -> 1..65535, ordered by name
    std::int64_t seed = 0;              // mixes with each rule's seed
    bool autoEvaluate = true;           // "auto": re-evaluate around logic edits at run time and in the editor
    std::vector<TileRule> rules;        // in file order: the order they are tried in
    bool empty() const { return rules.empty(); }
};

// One token of a pattern row, the ONE parser of them (tile rules and rewrite rules read the same tokens): "*" any cell, "!x" any
// cell but x, "." an empty cell (0), "!." a non-empty cell, x a value name of `values` or a number 0..65535. Returns "" when the token
// is fine (`out` is set), else what is wrong, with the fix in `hint` (a did-you-mean for a name that is not in `values`).
// `valuesHome` is where the hint tells to define value names ("rules.values" for a Tilemap, the document's "values" for others).
std::string parse_pattern_token(const std::string& text, const std::map<std::string, int>& values, PatternToken& out,
                                std::string& hint, const char* valuesHome = "rules.values");

// Parses Tilemap.rules. A null or empty object is "no rules". On a problem the Error message starts with the JSON pointer of
// the first one, relative to the component ("/rules/rules/3/pattern/1: ...") and says how many more there are.
Result<TileRules> parse_tile_rules(const Json& rules);
// Every problem parse_tile_rules() finds: at most kMaxTileRulesIssues errors and kMaxTileRulesIssues warnings (their own quotas, so
// warnings never hide an error), then one line with the count of the rest (an error when an error was left out).
std::vector<TilemapIssue> tile_rules_issues(const Json& rules);

// One frame of a tile animation: the tileset index drawn and how long it shows, in milliseconds.
struct TileAnimationFrame {
    int tile = 0;
    double ms = 0.0;
};
// A cell whose tile index (flip bits removed) is `tile` draws the frame the engine clock says, keeping its flip bits.
struct TileAnimation {
    int tile = 0;
    std::vector<TileAnimationFrame> frames;  // at least one
    double totalMs = 0.0;                    // the sum of the frames' ms: the loop length
};
Result<std::vector<TileAnimation>> parse_tile_animations(const Json& tileAnimations);
std::vector<TilemapIssue> tile_animations_issues(const Json& tileAnimations);
// The animations parse_tile_animations() would keep, without failing on the others: an entry with a problem (and the second
// entry of a tile) is skipped, the rest still animate. For the renderer, which never refuses to draw a map.
std::vector<TileAnimation> parse_tile_animations_lenient(const Json& tileAnimations);

// One collision shape of a tile, in tile pixels with the origin at the tile's top-left corner and +y down.
struct TileShapePart {
    bool polygon = false;              // false = rect
    float x = 0, y = 0, w = 0, h = 0;  // rect
    std::vector<Vec2> points;          // polygon, 3..kMaxPolygonPoints, as written
};
struct TileShape {
    int tile = 0;                       // plain tileset index
    std::vector<TileShapePart> shapes;  // at least one
};
// `tileSize` (the Tilemap's) is only used to WARN about a shape that reaches outside the tile; {0, 0} skips that check.
Result<std::vector<TileShape>> parse_tile_shapes(const Json& tileShapes, Vec2 tileSize = {0, 0});
std::vector<TilemapIssue> tile_shapes_issues(const Json& tileShapes, Vec2 tileSize = {0, 0});

// How far from an edited logic cell a rule set can change output cells, in cells (Chebyshev distance):
//   window  the largest N / 2 of the patterns: a cell is evaluated again when the edit lies in its pattern window;
//   offset  the largest |offsetX| or |offsetY|: the cell it writes is that far from the cell it matched;
//   stamp   how far a stamp reaches from its anchor (max over rules of the largest of anchor and w - 1 - anchor, h likewise).
// The output cells that may change are within window + offset + stamp of the edit (total()). A routine that recomputes an
// output cell from scratch also has to look at the cells that could WRITE it: offset + stamp further out
// (source_margin()). Mirroring and `every` never widen it.
struct TileRulesReach {
    int window = 0;
    int offset = 0;
    int stamp = 0;
    int total() const { return window + offset + stamp; }
    int source_margin() const { return offset + stamp; }
};
TileRulesReach tile_rules_reach(const TileRules& rules);

// An inclusive rectangle of cells.
struct TileRegion {
    int col0 = 0;
    int row0 = 0;
    int col1 = -1;  // col1 < col0: empty
    int row1 = -1;
    bool empty() const { return col1 < col0 || row1 < row0; }
};
// The cells within `margin` of (col, row), clipped to a map of width x height cells (empty when (col, row) is outside the
// map or the size is not positive). `margin` is tile_rules_reach(rules).total() for an edit.
TileRegion tile_rules_region(int margin, int col, int row, int width, int height);

// ---- THE EVALUATOR (pure functions over Tilemap values: no World, no clock, no random state) ----
//
// A Tilemap a rule writes to. `name` is what a rule's `target` says; "" is the Tilemap that holds the rules (list it with a
// pointer to the SAME map you pass as `source`: the evaluator reads its logic and writes its tiles). A target is another Tilemap
// entity of the same map; it should have the size of the source (cells are matched by column and row, and a write outside the
// target is dropped). `tileCount` (tileset_tile_count(); 0 = unknown) is only read by check_tile_rules.
struct TileRuleTarget {
    std::string name;
    Tilemap* map = nullptr;
    int tileCount = 0;
};

// One cell an evaluation changed.
struct TileRuleChange {
    int col = 0;
    int row = 0;
    int before = -1;
    int after = -1;
};
// What an evaluation changed in one output layer (a target some rule writes), row-major.
struct TileRuleOutput {
    std::string target;
    std::vector<TileRuleChange> changes;
};

// The region of the whole map (empty when the map has no size).
TileRegion tile_rules_whole_region(const Tilemap& source);
// The smallest rectangle that holds the region (tile_rules_region(reach.total(), ...)) of every edit of the logic layer
// (Tilemap::logicEdits, tilemap_logic_edits_since); `width` and `height` are the map's size. An edit outside the map is
// ignored; the result is empty when no edit counts. To re-evaluate after "everything changed", use tile_rules_whole_region().
TileRegion tile_rules_region_for_edits(std::span<const TileEdit> edits, const TileRulesReach& reach, int width,
                                       int height);

// Evaluates the rules over `region` (output cells, inclusive; clipped to the map): every cell of the region of every OUTPUT
// layer (a target some rule names) is rewritten, and a cell no rule writes becomes -1 (empty). Only cells whose tile changes are
// written, through set_tilemap_tile (so physics and navigation see them), and returned: one entry per output layer, in the order
// of `targets`, each row-major. A rule whose target is not in `targets` is skipped (check_tile_rules says so). A source whose
// width * height is over kMaxTypedArrayElements (tilemap_cells_ok(); a hostile or half-loaded map) is not evaluated: nothing is
// written and check_tile_rules reports it as an error.
//
// The result of a region is the result of the whole map restricted to that region: for the output cell c the evaluator looks at
// every cell that could write c (tile_rules_reach(rules).source_margin() around the region) in row-major order, rules in file
// order, and the last write wins. For a source cell, `stop` ends the rules of the SAME target only (a rule of another target
// still runs). A rule fires on a cell when `every` allows it, the pattern matches (as written, then mirrored in x, in y, in both,
// when mirrorX / mirrorY) and `chance` lets it through; a mirrored match is the whole rule mirrored: offset, stamp, anchor and
// the flip bit of every tile written. Chance and the choice among `tiles` come from autotile_hash of (rules.seed, rule.seed, col,
// row), so the same map gives the same tiles on every machine and every run. Memory is bounded: a big region is done in bands.
std::vector<TileRuleOutput> apply_tile_rules(const Tilemap& source, const TileRules& rules,
                                             std::span<const TileRuleTarget> targets, const TileRegion& region);

// Problems of a rule set that parse_tile_rules cannot see, for the logic layer and the targets as they are NOW. Pointers are
// relative to the component ("/rules/rules/3/pattern/1"); the message names the rule. Kinds, in this order per rule: a target
// that is not in `targets` (error, with did-you-mean); a tile outside the target's tileset (error, when tileCount is known); a
// stamp anchor outside the stamp (error); a pattern that asks for a value no cell of the logic holds (warning: it matches nothing
// on the current map); a rule an earlier `stop` rule hides (warning: same target, chance 1, every cell, and its pattern covers
// every cell the later one matches); a rule that matched no cell of the current map (warning, a hint: edit the logic and it
// may); a rule with target "" when `targets` has no "" entry (error); a map whose width * height is over kMaxTypedArrayElements
// (one error, nothing else is checked); more than kMaxNeverFiresWork rule x cell tests for the "matched no cell" hint (that hint
// is skipped, with one warning). At most kMaxTileRulesCheckIssues are listed, then one line says how many more. Deterministic: rule order.
constexpr int kMaxTileRulesCheckIssues = 100;
constexpr std::uint64_t kMaxNeverFiresWork =
    std::uint64_t(1) << 25;  // rules x cells the "matches no cell" hint may test (33.5 M, a fraction of a second)
std::vector<TilemapIssue> check_tile_rules(const Tilemap& source, const TileRules& rules,
                                           std::span<const TileRuleTarget> targets);

}  // namespace fa
