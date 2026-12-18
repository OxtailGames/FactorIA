// Assembling a level from modular pieces: rooms, corridors, corners, junctions and dead-end caps that join where their Connectors
// meet. PURE: nothing here touches a World, a file or a command; `level.assemble` (M103.5c) measures the prefabs
// (fa/scene/level_piece.h, in ROOT space), feeds this code the kinds, and instantiates the pieces it places.
//
// THE INPUT. A list of PieceKind: a name, the box and the connectors of the prefab in root space (as piece_bounds_local and
// collect_connectors_local measure them), tags, a weight, counts and flags. The options say how many pieces, which rotations are
// allowed, how much overlap is tolerated, when two connectors match, whether to close loops and cap open connectors, and whether
// to put keys, locks and abilities on the result.
//
// THE TRANSFORM CONVENTION. A placed piece is its kind's root-space data carried through T * R: R turns about the vertical axis by
// `rotationDegrees`, then the piece moves by `position`. 2D (x right, y up): R turns about Z, positive = counter-clockwise
// (x' = c x - s y, y' = s x + c y), the same as Mat4::rotate_z_deg. 3D (engine forward is -Z, kForward): R turns about Y
// (x' = c x + s z, z' = -s x + c z), the same as Mat4::rotate_y_deg (positive yaw turns -Z towards -X). `matrix` is T * R as a
// Mat4, so transform_bounds(kind.bounds, matrix) and transform_connector(c, matrix) give the world values (up to float rounding).
// The rotation steps are multiples of 90 degrees by default and then R is EXACT (entries 0, 1, -1).
//
// THE GROWTH. Deterministic graph growth from the start piece (index 0, at the origin, no rotation): pick an open connector, list
// every (kind, connector, rotation) that puts the new connector on it facing the opposite way (connectors_match: type, size and
// facing), choose a kind by weight (respecting max counts, unique and the requirements still missing) and one of its candidates,
// reject it when its world box overlaps a placed piece other than the one it joins (bounds_overlap with overlapMargin), place it,
// and repeat until the count is in range and every required kind is there. Then loops are closed (two open connectors of two
// placed pieces that coincide and match are joined, with a chance and a limit), open connectors are capped (pieces tagged capTag)
// and the goal piece is chosen. A level that cannot satisfy the requirements is thrown away and the next derived seed is tried
// (maxAttempts); the error then says which requirement failed most and how to fix it.
//
// DETERMINISM. Only fa::Rng seeded from `seed` (attempt seeds: wfc::derive_attempt_seed), integer decisions (weights, thousandths,
// indices), candidates enumerated in the order of the kinds, their connectors and the rotation list, no std distributions.
// Positions are computed in double and snapped to `positionSnap`, angles are whole hundredths of a degree, and the overlap test
// adds a fixed 1e-4 slack, so arm64 and x86 agree. `anyAngle` derives the angle from the facings with atan2 (rounded to a hundredth
// of a degree): the result can differ between platforms only when an angle lies exactly between two hundredths, which no
// multiple of 45 degrees does.
//
// STEPPING. PieceAssembler does the work in small units (one growth step, one loop pair, one cap, the finish of an attempt); the
// sequence of units never depends on the budget given to step(), so any chunking ends in the same level as assemble(). The work
// count is deterministic (candidates tested + placements); `maxWork` is a safety net on it, never a clock.
#pragma once

#include <cstdint>
#include <memory>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/level_piece.h"
#include "fa/scene/level_progress.h"

namespace fa::levelgen {

constexpr int kMaxPieceKinds = 128;
constexpr int kMaxKindConnectors = 32;
constexpr int kMaxAssemblePieces = kMaxProgressRooms;  // pieces of a level, caps included (they become the rooms of the graph)
constexpr int kMaxAssembleAttempts = 256;
constexpr std::int64_t kMaxAssembleWork = 200000000;

// One kind of piece: a prefab.
struct PieceKind {
    std::string name;  // unique; what the placements and messages call it
    fa::PieceBounds bounds;                     // root space (piece_bounds_local)
    std::vector<fa::PieceConnector> connectors; // root space (collect_connectors_local); at most kMaxKindConnectors
    std::vector<std::string> tags;              // LevelPiece.tags, for messages and the result
    int weight = 1;                             // 0..1000: chance among the kinds that fit; 0 = placed only to meet a minimum
    int minCount = 0;                           // 0..kMaxAssemblePieces
    int maxCount = 0;                           // 0 = no limit, else minCount..kMaxAssemblePieces
    bool unique = false;                        // at most one (maxCount 1)
    bool required = false;                      // at least one (minCount 1)
    bool start = false;                         // can be the start piece (options.startKind empty: the first such kind)
    bool goal = false;                          // can be the goal piece: when any kind is, the level has at least one of them
    bool passage = false;                       // a corridor or junction: a node of the graph that never holds the goal or an item
};

struct AssembleOptions {
    int minPieces = 6;   // 1..maxPieces: pieces grown from the start (the start included, caps not counted)
    int maxPieces = 12;  // minPieces..kMaxAssemblePieces
    std::string startKind;  // a kind name, or empty for the first kind with `start`
    int dimensions = 0;  // 0 = 3 when any kind's bounds is3D, else 2; or 2 / 3 (2: turns about Z, ignores z; 3: turns about Y)
    std::vector<int> rotations;  // allowed turns in whole degrees; empty = 0, 90, 180, 270
    bool anyAngle = false;       // ignore `rotations`: turn each piece by whatever aligns the two connectors' facings
    float overlapMargin = 0.01f;  // pieces may overlap by up to this much on every axis (see bounds_overlap); -1000..1000
    ConnectorMatchOptions match;  // how two connectors join
    double loopChance = 0.5;      // 0..1: chance to join each pair of coincident open connectors
    int maxLoops = 4;             // 0..256: at most this many loops are closed
    float loopTolerance = 0.05f;  // 0..1000: two open connectors coincide when closer than this
    bool capOpen = false;         // put a piece tagged `capTag` (one connector) on every open connector it fits
    std::string capTag = "cap";
    int maxOpenConnectors = -1;   // -1 = any; else the level is thrown away when more connectors stay open (after caps)
    float positionSnap = 0.001f;  // 0.00001..1: positions are rounded to a multiple of it
    int maxAttempts = 16;         // 1..kMaxAssembleAttempts: levels tried (derived seeds) before giving up
    std::int64_t maxWork = 4000000;  // 1..kMaxAssembleWork: candidates tested over all attempts, a safety net far above normal use
    GateOptions gates;            // keys + abilities > 0: place keys, locks and abilities on the graph (place_gates)
};

// Checks the options and the kinds with a JSON pointer in every message ("level assembly /kinds/2/connectors/0/size: ...").
// Contradictions (a required kind that cannot be placed, minimums that exceed maxPieces) are found here, before any work.
Result<void> validate_assemble_input(const std::vector<PieceKind>& kinds, const AssembleOptions& options);

struct AssembledPiece {
    int kind = 0;                // index in the kinds given
    std::string kindName;
    fa::Vec3 position{0, 0, 0};  // the translation of `matrix`
    float rotationDegrees = 0;   // about Z (2D) or Y (3D), in [0, 360)
    fa::Mat4 matrix;             // T * R
    fa::PieceBounds bounds;      // the kind's box in world space
    int parent = -1;             // the piece it was grown from (-1 for the start piece)
    bool cap = false;            // placed by the capping step
};

struct AssembledConnection {
    int pieceA = 0;
    int connectorA = 0;  // index in the kind's `connectors`
    int pieceB = 0;
    int connectorB = 0;
    bool loop = false;   // closed by the loop step, not grown
};

struct OpenConnector {
    int piece = 0;
    int connector = 0;
    fa::PieceConnector world;  // position and facing in world space
};

struct AssembleStats {
    int attempts = 0;            // levels tried, the accepted one included
    std::int64_t work = 0;       // candidates tested + placements, over all attempts
    int pieces = 0;              // of the accepted level
    int caps = 0;
    int loops = 0;
    int uncapped = 0;            // open connectors no cap fitted (capOpen only)
    std::int64_t matched = 0;    // candidates whose connectors matched (all attempts)
    std::int64_t overlapRejected = 0;  // matched candidates rejected for overlapping a piece (all attempts)
    int tooFewPieces = 0;        // attempts that ran out of room before minPieces
    int missingRequired = 0;     // attempts that ended without a required kind or the goal piece
    int tooManyOpen = 0;         // attempts thrown away by maxOpenConnectors
    int gatesFailed = 0;         // attempts thrown away by place_gates
};

struct AssembledLevel {
    std::vector<AssembledPiece> pieces;  // piece 0 is the start
    std::vector<AssembledConnection> connections;
    std::vector<OpenConnector> open;  // connectors that join nothing
    // The pieces as rooms (tag = kind name, x, y, w, h = the box in whole cells, junction = passage) and the connections as edges.
    // Present when the level is finished (partial(): empty). start = 0; goal = the farthest goal-capable piece.
    ProgressGraph graph;
    std::vector<ProgressGate> gates;  // keys + abilities > 0: the gates, in order along the main path
    std::vector<int> mainPath;        // the same: rooms from start to goal
    ProgressReport report;            // the same: the proof
    std::uint64_t attemptSeed = 0;    // the derived seed of the accepted attempt
    AssembleStats stats;
};

class PieceAssembler {
public:
    ~PieceAssembler();
    PieceAssembler(const PieceAssembler&) = delete;
    PieceAssembler& operator=(const PieceAssembler&) = delete;

    // validate_assemble_input(), then the first attempt (the start piece is placed).
    static Result<std::unique_ptr<PieceAssembler>> create(std::vector<PieceKind> kinds, const AssembleOptions& options,
                                                          std::uint64_t seed);

    // Does about `work` units of work (at least one unit per call when not done) and returns true when done (a level or an
    // error). May overshoot by one unit.
    bool step(std::int64_t work);
    bool done() const;
    // The level being grown now (the current attempt): pieces, connections and open connectors; graph, gates and report are empty
    // until done. After a successful end it is the finished level.
    const AssembledLevel& partial() const;
    // 0..1, never goes down, 1 only when done. Display only.
    double progress() const;
    // Work done so far: deterministic.
    std::int64_t work() const;
    // Valid when done(): the level, or the error that says which requirement failed and how to fix it.
    Result<AssembledLevel> result() const;

private:
    struct Impl;
    explicit PieceAssembler(std::unique_ptr<Impl> impl);
    std::unique_ptr<Impl> impl_;
};

// create() and step() to the end.
Result<AssembledLevel> assemble(std::vector<PieceKind> kinds, const AssembleOptions& options, std::uint64_t seed);

}  // namespace fa::levelgen
