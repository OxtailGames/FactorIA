// Rewrite rules over a grid of symbols (M103.2): a `*.rewrite.json` document holds named rules "find this block of cells, put
// that block instead" and a PROGRAM that says how to apply them (a number of times, until nothing matches, to every match once,
// in sequences, loops and weighted choices). A river that grows, a road that branches, rooms that split: each is a few rules
// and a program. This header is the PURE part: the parser, the checks and the engine. It reads no World, no clock and no
// global random state; the same document, grid and seed give the same grid on every machine. The command tilemap.rewrite
// (engine/runtime/src/rewrite_commands.cpp) reads a Tilemap, writes the result and records the filmstrip.
//
// A step is `apply` with `times`, OR `apply` with `until` and `max`; `times` never goes with `until` or `max` (the parser and
// schemas/rewrite.schema.json say the same).
//
// THE GRID is the logic layer of a Tilemap (fa/scene/components.h, Tilemap::logic): width * height integers, row-major, row 0
// the TOP row, 0 = empty, 1..65535 = a meaning. A token in a pattern is a value NAME (the `values` of the document, plus the
// ones the caller passes: the Tilemap's `rules.values`) or a number.
//
// THE DOCUMENT
//   { "values": {"water": 1},                       optional: names for the numbers (1..65535)
//     "rules": { "<name>": { "from": ["row", ...],  rows of space-separated tokens, all rows the same width
//                            "to":   ["row", ...],  the same size as `from`
//                            "weight": 1,           1..100000: the chance among the rules of one `apply` list
//                            "rotate": false,       also match the pattern turned 90, 180, 270 degrees
//                            "mirror": false } },   also match it flipped left-right and top-bottom
//     "program": [ <step>, ... ] }
//   `from` tokens: a value name or number, "*" any cell, "!x" any cell but x, "." an empty cell (0), "!." a non-empty cell.
//   `to` tokens: a value name or number (the cell becomes it), "." the cell becomes empty, "*" the cell is kept.
//   A pattern must lie entirely inside the grid to match (cells outside the grid are not "empty": there is no match there).
//   <step> is ONE of
//     {"apply": "<rule>" | ["<rule>", ...], "times": N}                  N rewrites, each one picks a match at random (with a
//                                                  list: first a rule that has a match, by weight, then one of its matches)
//     {"apply": ..., "until": "noMatch", "max": N}                       repeat until nothing matches; `max` is the safety bound
//     {"applyAll": "<rule>"}                                             every non-overlapping match once, in a seeded order
//     {"sequence": [<step>, ...]}                                        one after the other
//     {"loop": {"steps": [<step>, ...], "times": N}}                     the steps N times
//     {"choice": [{"weight": w, "step": <step>}, ...]}                   one of the steps, by weight
//   Optional top-level keys: "$schema", "format" ("factoria.rewrite/1"), "doc" (a comment).
//
// ERRORS and the JSON pointers: parse_rewrite() returns the FIRST problem as an Error whose message starts with the pointer
// ("/rules/road/from/1: ...") and says how many more there are; rewrite_issues() returns all of them (TilemapIssue, the same
// type tile_rules_issues() returns). Unknown keys, rule names and tokens come with fa::did_you_mean. Every list is capped
// before it is read (kMaxRewrite* below), so hostile input costs bounded work.
#pragma once

#include <cstdint>
#include <map>
#include <optional>
#include <span>
#include <string>
#include <vector>

#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/tile_rules.h"
#include "fa/scene/tilemap.h"

namespace fa {

// Caps the parser checks BEFORE it reads the entries (a user can reach every one; tests stay far below them).
constexpr int kMaxRewriteRules = 256;           // rules in one document
constexpr int kMaxRewritePatternSize = 16;      // width and height of a pattern, in cells
constexpr int kMaxRewriteSteps = 4096;          // steps in one program, counting the nested ones
constexpr int kMaxRewriteDepth = 16;            // nesting of sequence / loop / choice
constexpr int kMaxRewriteRepeat = 1000000;      // `times` and `max`
constexpr int kMaxRewriteWeight = 100000;       // `weight`
constexpr int kMaxRewriteList = 64;             // rules of one `apply` list, entries of one `choice`
constexpr int kMaxRewriteRowChars = 1024;       // characters of one pattern row
constexpr int kMaxRewriteValueNames = 4096;     // names in `values`
constexpr int kMaxRewriteIssues = 20;           // errors, and as many warnings, one *_issues call lists
constexpr int kMaxRewriteGridCells = 1 << 20;   // cells of the grid a run takes
constexpr int kMaxRewriteFrames = 256;          // snapshots run_all() may keep
constexpr int kMaxRewriteFrameCells = 1 << 24;  // cells of all the snapshots together (run_all() refuses more: memory)
constexpr int kMaxRewriteNotes = 100;           // notes a run keeps
// Work a run may do by default. One unit = one cell of a pattern tested against one cell of the grid (a scan of a rule over the whole
// grid costs positions x pattern cells, for each variant; an upper bound, since a test stops at its first cell that does not
// fit), and every step entered counts one. A deterministic work count, never a time: the same input stops at the same place on
// every machine. About a second of CPU in a release build.
constexpr std::uint64_t kDefaultRewriteWork = std::uint64_t(1) << 29;

// The grid a program rewrites: the layout of Tilemap::logic.
struct RewriteGrid {
    int width = 0;
    int height = 0;
    std::vector<int> cells;  // width * height values, row-major, row 0 on top
    bool operator==(const RewriteGrid&) const = default;
};

// One rule seen from one orientation: `from` (tokens) and `to` (values, -1 = keep the cell), both w x h, row-major.
struct RewriteVariant {
    int w = 0;
    int h = 0;
    std::vector<PatternToken> from;
    std::vector<int> to;
    bool operator==(const RewriteVariant&) const = default;
};

// A parsed rule. `variants[0]` is the pattern as written; with rotate / mirror the others follow (duplicates removed, so a
// symmetric pattern is not matched twice).
struct RewriteRule {
    std::string name;
    std::string pointer;  // "/rules/<name>"
    int weight = 1;
    bool rotate = false;
    bool mirror = false;
    std::vector<RewriteVariant> variants;  // at least one
};

enum class RewriteNodeKind : std::uint8_t { Apply, ApplyAll, Sequence, Loop, Choice };

// One step of the program, in a flat list (`RewriteProgram::nodes`, node 0 is the whole program as a Sequence).
struct RewriteNode {
    RewriteNodeKind kind = RewriteNodeKind::Sequence;
    std::string pointer;        // the step's JSON pointer: "/program/2", "/program/2/sequence/0"
    std::vector<int> rules;     // Apply, ApplyAll: indices into RewriteProgram::rules
    bool listForm = false;      // Apply: written as an array of rule names (pointers end in /apply/<j>)
    bool untilNoMatch = false;  // Apply: "until": "noMatch"
    int times = 1;              // Apply: `times` or `max`; Loop: `times`
    std::vector<int> children;  // Sequence, Loop, Choice: indices into nodes
    std::vector<int> weights;   // Choice: one per child
};

// A parsed document. Parse once, run many times (each RewriteRun reads it, never changes it).
struct RewriteProgram {
    std::map<std::string, int> values;  // the names of the document merged with the caller's
    std::vector<RewriteRule> rules;     // in file order
    std::vector<RewriteNode> nodes;     // nodes[0] is the program
    bool empty() const { return nodes.empty(); }
};

// Parses a document. `values` are the caller's names for the numbers (a Tilemap's `rules.values`); the document's own `values`
// join them (the same name with two different numbers is an error). On a problem the Error message starts with the JSON
// pointer of the first one and says how many more there are.
Result<RewriteProgram> parse_rewrite(const Json& doc, const std::map<std::string, int>& values = {});
// Every problem parse_rewrite() finds: at most kMaxRewriteIssues errors and as many warnings, then one line with the count of
// the rest. Pointers are relative to the document.
std::vector<TilemapIssue> rewrite_issues(const Json& doc, const std::map<std::string, int>& values = {});

// "A rule that can never match", for a program and the cells it will start from. The alphabet of values starts as the set of
// values in `startCells`; walking the program in order, a rule whose `from` asks for a value that is not in the alphabet
// (an empty cell, a non-empty cell, a value, or a cell other than a value) is reported as a WARNING at its pointer
// ("/program/2/apply" or ".../apply/1"), with a hint that names the missing token and the rules whose `to` could write it;
// after a step, the values written by the rules that can match join the alphabet. Inside a loop, an `until`, a list or a
// choice the rules that can run feed each other (a fixpoint), so a rule fed by a later rule of the same loop is fine. The check
// looks at tokens, not at where cells are: a rule it accepts may still find no match at run time (RewriteRun::notes() says so).
std::vector<TilemapIssue> rewrite_never_match_issues(const RewriteProgram& program, std::span<const int> startCells);

// Where one rewrite happened (RewriteRun::last()).
struct RewriteApplied {
    int rule = -1;    // index into RewriteProgram::rules
    int variant = 0;  // index into the rule's variants
    int x = 0;        // the top-left cell of the pattern
    int y = 0;
    int w = 0;
    int h = 0;
};

// Something a run noticed that is not an error: a step that found no match at all, or an `until` that stopped at `max` with
// matches left. `times` counts how often it happened (a step inside a loop repeats).
struct RewriteNote {
    std::string pointer;  // the step's pointer (".../apply" for an apply step)
    std::string message;
    std::uint64_t times = 0;
};

// The result of run_all(): the final grid and up to `maxFrames` snapshots.
struct RewriteResult {
    RewriteGrid grid;
    std::vector<RewriteGrid> frames;  // frames[0] is the start grid (when maxFrames >= 2); the LAST equals `grid`
    std::vector<std::uint64_t> frameRewrite;  // for each frame: how many rewrites had been done when it was taken
    std::uint64_t rewrites = 0;
    std::vector<std::uint64_t> ruleRewrites;  // per rule, in the order of RewriteProgram::rules
    std::uint64_t work = 0;
    std::vector<RewriteNote> notes;
};

// A run of a program over a grid. step() does ONE rewrite, so a caller can read grid() after each and record a frame. The
// program must outlive the run. Memory is bounded: the grid (<= kMaxRewriteGridCells), one frame per nesting level and, for an
// `applyAll`, one list of the grid's cells.
class RewriteRun {
public:
    // `maxWork` is the cap of work units (kDefaultRewriteWork); a grid that is not width * height cells, is empty or over
    // kMaxRewriteGridCells is an error() at once, and so is a value outside 0..65535.
    RewriteRun(const RewriteProgram& program, RewriteGrid grid, std::uint64_t seed,
               std::uint64_t maxWork = kDefaultRewriteWork);

    // Does the next rewrite. Returns true when it did one (grid() changed, last() says where). Returns false when the program is
    // finished (finished() is true) or failed (error() says why; the grid keeps what was done so far).
    bool step();
    // Runs the rest of the program. Keeps up to `maxFrames` (1..kMaxRewriteFrames; clamped) snapshots, evenly spaced in the
    // number of rewrites: with 2 or more, the first is the grid as the call found it and the last is the final grid; with 1
    // only the final one. When more rewrites happen than frames fit the spacing doubles (so which rewrites are kept does not
    // depend on a time). The snapshots are held in memory: (maxFrames + 1) x cells above kMaxRewriteFrameCells is an Error at
    // once, before anything runs, that says how many frames fit. On a run error it returns that Error (message starts with the
    // step's JSON pointer: ".../apply" or ".../applyAll" of the step that was running).
    Result<RewriteResult> run_all(int maxFrames);

    const RewriteGrid& grid() const { return grid_; }
    bool finished() const { return finished_; }  // the program ended (an error() is not "finished")
    const std::optional<Error>& error() const { return error_; }
    std::uint64_t rewrites() const { return rewrites_; }
    const std::vector<std::uint64_t>& rule_rewrites() const { return ruleRewrites_; }
    std::uint64_t work() const { return work_; }
    const std::vector<RewriteNote>& notes() const { return notes_; }
    const RewriteApplied& last() const { return last_; }  // rule == -1 before the first rewrite

private:
    struct Frame {
        int node = 0;
        std::size_t pos = 0;  // Sequence, Loop: the child to enter next; Choice: 0 = not chosen yet; ApplyAll: not used
        std::uint64_t count = 0;           // Loop: rounds done; Apply: iterations done; ApplyAll: cursor into `order`
        std::uint64_t done = 0;            // Apply, ApplyAll: rewrites this step has done
        bool started = false;              // ApplyAll: `order` is built
        std::vector<std::uint32_t> order;  // ApplyAll: the cells in a seeded random order
        std::vector<std::uint8_t> used;    // ApplyAll: cells already inside a rewritten block
    };
    static std::string
    step_pointer(const RewriteNode& node);  // ".../apply" for an apply step, ".../applyAll", else the step's own
    bool fail_work(const RewriteNode& node,
                   int rule);  // the step being run (and its rule, -1 = none): always the same pointer
    void note(const std::string& pointer, const std::string& message);
    bool matches_at(const RewriteVariant& v, int x, int y) const;
    template <class F>
    bool scan(int rule, F&& visit);  // false = the work cap was hit; visit(variant, x, y) returns true to stop
    void apply_at(int rule, int variant, int x, int y);
    enum class Outcome { Rewrote, Continue, Failed };
    Outcome step_apply(const RewriteNode& node);
    Outcome step_apply_all(const RewriteNode& node);

    const RewriteProgram* program_;
    RewriteGrid grid_;
    Rng rng_;
    std::uint64_t maxWork_;
    std::uint64_t work_ = 0;
    std::uint64_t rewrites_ = 0;
    std::vector<std::uint64_t> ruleRewrites_;
    std::vector<RewriteNote> notes_;
    std::vector<Frame> stack_;
    std::vector<std::uint64_t> counts_;  // scratch of step_apply
    RewriteApplied last_;
    std::optional<Error> error_;
    bool finished_ = false;
};

}  // namespace fa
