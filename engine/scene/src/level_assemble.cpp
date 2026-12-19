// Assembling a level from modular pieces (fa/scene/level_assemble.h).
#include "fa/scene/level_assemble.h"

#include <algorithm>
#include <climits>
#include <cmath>
#include <cstdio>
#include <utility>

#include "fa/core/det_math.h"
#include "fa/core/strings.h"
#include "fa/scene/wfc.h"

namespace fa::levelgen {

namespace {

constexpr double kPi = 3.14159265358979323846;
constexpr double kOverlapSlack = 1e-4;  // added to overlapMargin: touching faces differ by float rounding

std::string str(int v) { return std::to_string(v); }
std::string num(double v) {
    char buf[40];
    std::snprintf(buf, sizeof buf, "%g", v);
    return buf;
}

Error bad(const std::string& pointer, const std::string& what, const std::string& hint) {
    return Error{"level assembly " + pointer + ": " + what, hint};
}

struct V3 {
    double x = 0, y = 0, z = 0;
};

struct Rot {
    double c = 1, s = 0;
};

int norm_angle(int centi) { return ((centi % 36000) + 36000) % 36000; }

// Whole hundredths of a degree; the right angles are exact.
Rot rot_of(int centi) {
    centi = norm_angle(centi);
    switch (centi) {
        case 0: return {1, 0};
        case 9000: return {0, 1};
        case 18000: return {-1, 0};
        case 27000: return {0, -1};
        default: break;
    }
    const double a = double(centi) * 0.01 * kPi / 180.0;
    return {det::f64::cos(a), det::f64::sin(a)};
}

// 2D: about Z (x' = c x - s y, y' = s x + c y); 3D: about Y (x' = c x + s z, z' = -s x + c z).
V3 turn(const Rot& r, bool is3D, V3 v) {
    if (!is3D) return {r.c * v.x - r.s * v.y, r.s * v.x + r.c * v.y, v.z};
    return {r.c * v.x + r.s * v.z, v.y, -r.s * v.x + r.c * v.z};
}

V3 to_v3(fa::Vec3 v) { return {double(v.x), double(v.y), double(v.z)}; }
fa::Vec3 to_vec3(V3 v) { return {float(v.x), float(v.y), float(v.z)}; }

double snap_to(double v, double grid) { return std::nearbyint(v / grid) * grid + 0.0; }  // + 0.0: no negative zero

int clamp_int(double v) { return int(std::max(-1.0e9, std::min(1.0e9, v))); }

struct KindInfo {
    PieceKind k;
    std::vector<V3> cpos;  // connector positions (root space)
    std::vector<V3> cfac;  // connector facings, unit length
    int minC = 0;          // effective minimum
    int maxC = INT_MAX;    // effective maximum
    bool isCap = false;
};

struct Slot {
    int piece = 0;
    int conn = 0;
    bool used = false;
    bool blocked = false;  // no kind fits it (overlaps): growth never tries it again
};

struct Cand {
    int conn = 0;
    int angle = 0;  // hundredths of a degree
};

enum class Failure : int { TooFew = 0, Missing, TooManyOpen, Gates, Count };

}  // namespace

// ============================================================================================================ validation

Result<void> validate_assemble_input(const std::vector<PieceKind>& kinds, const AssembleOptions& o) {
    if (kinds.empty())
        return bad("/kinds", "no piece kinds", "Give at least one prefab with a LevelPiece and Connectors.");
    if (kinds.size() > std::size_t(kMaxPieceKinds))
        return bad("/kinds",
                   std::to_string(kinds.size()) + " kinds but at most " + str(kMaxPieceKinds) + " are allowed",
                   "Use fewer kinds: variants of one shape can share a kind.");
    std::vector<std::string> names;
    bool any3D = false;
    for (std::size_t i = 0; i < kinds.size(); ++i) {
        const PieceKind& k = kinds[i];
        const std::string p = "/kinds/" + std::to_string(i);
        if (k.name.empty()) return bad(p + "/name", "is empty", "Name every kind (the prefab name).");
        if (std::find(names.begin(), names.end(), k.name) != names.end())
            return bad(p + "/name", "'" + k.name + "' is used by an earlier kind", "Kind names must be unique.");
        names.push_back(k.name);
        const fa::PieceBounds& b = k.bounds;
        const float vals[6] = {b.min.x, b.min.y, b.min.z, b.max.x, b.max.y, b.max.z};
        for (float v : vals)
            if (!std::isfinite(v))
                return bad(p + "/bounds", "'" + k.name + "' has a box that is not finite",
                           "Measure the piece again (piece_bounds_local) or set LevelPiece.boundsMin and boundsMax.");
        if (b.min.x > b.max.x || b.min.y > b.max.y || b.min.z > b.max.z)
            return bad(p + "/bounds", "'" + k.name + "' has min above max",
                       "Sort the corners of the box (piece_bounds_local does).");
        any3D = any3D || b.is3D;
        if (k.connectors.size() > std::size_t(kMaxKindConnectors))
            return bad(p + "/connectors",
                       "'" + k.name + "' has " + std::to_string(k.connectors.size()) + " connectors but at most " +
                           str(kMaxKindConnectors) + " are allowed",
                       "Split the piece or remove connectors that are never used.");
        for (std::size_t j = 0; j < k.connectors.size(); ++j) {
            const fa::PieceConnector& c = k.connectors[j];
            const std::string cp = p + "/connectors/" + std::to_string(j);
            const float len = fa::length(c.facing);
            if (!std::isfinite(c.position.x) || !std::isfinite(c.position.y) || !std::isfinite(c.position.z))
                return bad(cp + "/position", "'" + k.name + "' has a connector whose position is not finite",
                           "Measure the piece again (collect_connectors_local).");
            if (!(len > 1e-6f) || !std::isfinite(len))
                return bad(cp + "/facing", "'" + k.name + "' has a connector with no direction",
                           "Give Connector.facing a non-zero vector such as [1, 0, 0].");
            if (!(c.size > 0.0f) || !std::isfinite(c.size))
                return bad(cp + "/size", "'" + k.name + "' has a connector whose size is not above 0",
                           "Set Connector.size to the width of the opening.");
        }
        if (k.weight < 0 || k.weight > 1000)
            return bad(p + "/weight", str(k.weight) + " is not in 0 to 1000",
                       "0 places the kind only to meet a minimum count.");
        if (k.minCount < 0 || k.minCount > kMaxAssemblePieces)
            return bad(p + "/minCount", str(k.minCount) + " is not in 0 to " + str(kMaxAssemblePieces),
                       "A level has at most " + str(kMaxAssemblePieces) + " pieces.");
        if (k.maxCount < 0 || k.maxCount > kMaxAssemblePieces)
            return bad(p + "/maxCount", str(k.maxCount) + " is not in 0 to " + str(kMaxAssemblePieces),
                       "0 means no limit.");
        const int effMin = std::max(k.minCount, k.required ? 1 : 0);
        const int effMax =
            k.unique ? (k.maxCount > 0 ? std::min(k.maxCount, 1) : 1) : (k.maxCount > 0 ? k.maxCount : INT_MAX);
        if (effMin > effMax)
            return bad(p + (k.unique ? "/unique" : "/maxCount"),
                       "'" + k.name + "' needs at least " + str(effMin) + " but allows at most " + str(effMax),
                       "Raise maxCount (or clear unique), or lower minCount.");
        if (effMin > 0 && k.connectors.empty() && !(k.start && effMin == 1))
            return bad(p + "/connectors", "'" + k.name + "' is required but has no connector, so it can never join",
                       "Add a Connector to the prefab.");
    }

    auto range_f = [&](const char* name, double v, double lo, double hi, const char* hint) -> Result<void> {
        if (!(v >= lo && v <= hi))
            return bad(std::string("/") + name, num(v) + " is not in " + num(lo) + " to " + num(hi), hint);
        return {};
    };
    if (o.minPieces < 1 || o.minPieces > kMaxAssemblePieces)
        return bad("/minPieces", str(o.minPieces) + " is not in 1 to " + str(kMaxAssemblePieces),
                   "Count the start piece too.");
    if (o.maxPieces < o.minPieces || o.maxPieces > kMaxAssemblePieces)
        return bad("/maxPieces",
                   str(o.maxPieces) + " is not in minPieces (" + str(o.minPieces) + ") to " + str(kMaxAssemblePieces),
                   "Use the same number as minPieces for an exact count.");
    if (o.dimensions != 0 && o.dimensions != 2 && o.dimensions != 3)
        return bad("/dimensions", str(o.dimensions) + " is not 0, 2 or 3",
                   "0 picks 3 when a piece has a height, else 2.");
    const bool is3 = o.dimensions == 3 || (o.dimensions == 0 && any3D);
    if (is3)
        for (std::size_t i = 0; i < kinds.size(); ++i)
            if (!kinds[i].bounds.is3D)
                return bad(
                    "/kinds/" + std::to_string(i) + "/bounds/is3D",
                    "'" + kinds[i].name + "' has no height but the level is 3D (its pieces turn about Y)",
                    "Give the piece a MeshRenderer, or set LevelPiece.boundsMin / boundsMax with a z extent, or set "
                    "dimensions to 2.");
    if (o.rotations.size() > 360)
        return bad("/rotations", std::to_string(o.rotations.size()) + " turns but at most 360 are allowed",
                   "Use fewer.");
    for (std::size_t i = 0; i < o.rotations.size(); ++i)
        if (o.rotations[i] < -100000 || o.rotations[i] > 100000)
            return bad("/rotations/" + std::to_string(i), str(o.rotations[i]) + " is not a sensible angle",
                       "Use whole degrees such as 0, 90, 180, 270.");
    if (auto r = range_f("overlapMargin", double(o.overlapMargin), -1000.0, 1000.0,
                         "Use 0 for pieces that may only touch; a negative value demands a gap.");
        !r.ok())
        return r;
    if (auto r = range_f("match/sizeTolerance", double(o.match.sizeTolerance), 0.0, 1000.0,
                         "The sizes of two connectors may differ by this much.");
        !r.ok())
        return r;
    if (auto r = range_f("match/facingTolerance", double(o.match.facingTolerance), 0.0, 2.0,
                         "dot(facingA, facingB) must be at most -(1 - tolerance); 0.01 is about 8 degrees.");
        !r.ok())
        return r;
    if (auto r = range_f("loopChance", o.loopChance, 0.0, 1.0, "0 closes no loop, 1 closes every coincident pair.");
        !r.ok())
        return r;
    if (o.maxLoops < 0 || o.maxLoops > 256)
        return bad("/maxLoops", str(o.maxLoops) + " is not in 0 to 256", "0 closes no loop.");
    if (auto r = range_f("loopTolerance", double(o.loopTolerance), 0.0, 1000.0,
                         "Two open connectors coincide when they are closer than this.");
        !r.ok())
        return r;
    if (o.maxOpenConnectors < -1)
        return bad("/maxOpenConnectors", str(o.maxOpenConnectors) + " is below -1", "-1 allows any number, 0 none.");
    if (auto r = range_f("positionSnap", double(o.positionSnap), 0.00001, 1.0,
                         "Positions are rounded to a multiple of it: use the grid of your pieces or the default.");
        !r.ok())
        return r;
    if (o.maxAttempts < 1 || o.maxAttempts > kMaxAssembleAttempts)
        return bad("/maxAttempts", str(o.maxAttempts) + " is not in 1 to " + str(kMaxAssembleAttempts),
                   "Each attempt grows a whole level.");
    if (o.maxWork < 1 || o.maxWork > kMaxAssembleWork)
        return bad("/maxWork", std::to_string(o.maxWork) + " is not in 1 to " + std::to_string(kMaxAssembleWork),
                   "A safety net on the candidates tested; the default is far above normal use.");
    if (auto r = validate_gate_options(o.gates); !r.ok())
        return Error{"level assembly /gates: " + r.error().message, r.error().hint};
    const bool gated = o.gates.keys + int(o.gates.abilities.size()) > 0;
    if (gated && o.minPieces < 2)
        return bad("/minPieces", "1 but keys and abilities need a start and a goal piece",
                   "Use minPieces of 2 or more.");

    // the start kind
    int startIdx = -1;
    if (!o.startKind.empty()) {
        for (std::size_t i = 0; i < kinds.size(); ++i)
            if (kinds[i].name == o.startKind) startIdx = int(i);
        if (startIdx < 0)
            return bad("/startKind", "'" + o.startKind + "' is not a kind" + did_you_mean(o.startKind, names),
                       "Name one of the kinds given.");
    } else {
        for (std::size_t i = 0; i < kinds.size() && startIdx < 0; ++i)
            if (kinds[i].start) startIdx = int(i);
        if (startIdx < 0)
            return bad("/startKind", "empty and no kind is marked start",
                       "Name the start kind, or set LevelPiece.start on the prefab of the first piece.");
    }
    if (kinds[std::size_t(startIdx)].connectors.empty() && o.maxPieces > 1)
        return bad("/kinds/" + str(startIdx) + "/connectors",
                   "the start kind '" + kinds[std::size_t(startIdx)].name +
                       "' has no connector, so nothing can join it",
                   "Add a Connector to the start prefab, or use maxPieces 1.");
    if (kinds[std::size_t(startIdx)].passage && gated)
        return bad("/kinds/" + str(startIdx) + "/passage",
                   "the start kind is a passage but keys need a room to start in", "Start in a room kind.");

    // caps
    int mins = 0;
    bool anyCap = false;
    for (std::size_t i = 0; i < kinds.size(); ++i) {
        const PieceKind& k = kinds[i];
        const bool isCap = o.capOpen && std::find(k.tags.begin(), k.tags.end(), o.capTag) != k.tags.end();
        if (isCap) {
            anyCap = true;
            if (int(i) == startIdx)
                return bad("/kinds/" + std::to_string(i) + "/tags",
                           "the start kind carries the cap tag '" + o.capTag + "'",
                           "Start with a piece that is not a cap.");
            if (k.connectors.empty())
                return bad("/kinds/" + std::to_string(i) + "/connectors", "the cap '" + k.name + "' has no connector",
                           "A cap needs one Connector to join the open one.");
            continue;
        }
        int m = std::max(k.minCount, k.required ? 1 : 0);
        if (int(i) == startIdx && m > 0) --m;  // the start piece counts
        mins += m;
    }
    if (o.capOpen && !anyCap)
        return bad("/capTag", "capOpen is on but no kind has the tag '" + o.capTag + "'",
                   "Tag the dead-end prefab with it (LevelPiece.tags), or change capTag.");
    if (mins + 1 > o.maxPieces)
        return bad("/maxPieces",
                   "the required counts need " + str(mins + 1) + " pieces but maxPieces is " + str(o.maxPieces),
                   "Raise maxPieces or lower the minCount of a kind.");
    return {};
}

// ============================================================================================================ the run

struct PieceAssembler::Impl {
    std::vector<KindInfo> kinds;
    AssembleOptions opt;
    std::uint64_t seed = 0;
    bool is3 = false;
    std::vector<int> rots;  // hundredths of a degree
    int startIdx = 0;
    bool anyGoal = false;
    double snap = 0.001;

    // the run
    bool isDone = false;
    std::optional<Error> error;
    AssembledLevel cur;
    int attempt = 0;
    std::uint64_t aseed = 0;
    Rng rng;
    enum class Phase { Grow, Loops, Caps, Finish } phase = Phase::Grow;
    int target = 0;
    int grown = 0;      // non-cap pieces
    int goalCount = 0;  // placed non-start pieces of a goal kind
    std::vector<int> counts;
    std::vector<Slot> slots;
    std::vector<std::vector<fa::PieceConnector>> world;  // per piece, per connector
    std::vector<std::vector<V3>> wpos;
    std::vector<std::pair<int, int>> loopPairs;
    std::size_t loopPos = 0;
    int loops = 0;
    std::size_t capPos = 0;
    int uncapped = 0;
    std::int64_t work = 0;
    std::int64_t matched = 0, overlapRejected = 0;
    int failures[int(Failure::Count)] = {};
    std::string firstFailure[int(Failure::Count)];
    Failure lastFailure = Failure::TooFew;
    bool openDirty = true;
    double progressMax = 0;

    // ---- setup ----
    Result<void> init(std::vector<PieceKind> in, const AssembleOptions& options, std::uint64_t s) {
        if (auto r = validate_assemble_input(in, options); !r.ok()) return r;
        opt = options;
        seed = s;
        snap = double(opt.positionSnap);
        bool any3D = false;
        for (const PieceKind& k : in) any3D = any3D || k.bounds.is3D;
        is3 = opt.dimensions == 3 || (opt.dimensions == 0 && any3D);
        if (opt.anyAngle) {
            rots.clear();
        } else if (opt.rotations.empty()) {
            rots = {0, 9000, 18000, 27000};
        } else {
            for (int deg : opt.rotations) {
                const int c = norm_angle(deg * 100);
                if (std::find(rots.begin(), rots.end(), c) == rots.end()) rots.push_back(c);
            }
        }
        for (std::size_t i = 0; i < in.size(); ++i) {
            KindInfo ki;
            ki.k = std::move(in[i]);
            for (const fa::PieceConnector& c : ki.k.connectors) {
                ki.cpos.push_back(to_v3(c.position));
                const V3 f = to_v3(c.facing);
                const double len = std::sqrt(f.x * f.x + f.y * f.y + f.z * f.z);
                ki.cfac.push_back({f.x / len, f.y / len, f.z / len});
            }
            ki.minC = std::max(ki.k.minCount, ki.k.required ? 1 : 0);
            ki.maxC = ki.k.unique ? 1 : (ki.k.maxCount > 0 ? ki.k.maxCount : INT_MAX);
            if (ki.k.unique && ki.k.maxCount > 0) ki.maxC = std::min(ki.maxC, ki.k.maxCount);
            ki.isCap = opt.capOpen && std::find(ki.k.tags.begin(), ki.k.tags.end(), opt.capTag) != ki.k.tags.end();
            kinds.push_back(std::move(ki));
        }
        if (!opt.startKind.empty()) {
            for (std::size_t i = 0; i < kinds.size(); ++i)
                if (kinds[i].k.name == opt.startKind) startIdx = int(i);
        } else {
            for (std::size_t i = kinds.size(); i-- > 0;)
                if (kinds[i].k.start) startIdx = int(i);
        }
        for (const KindInfo& k : kinds) anyGoal = anyGoal || (k.k.goal && !k.isCap);
        counts.assign(kinds.size(), 0);
        begin_attempt(0);
        return {};
    }

    // ---- placing ----
    struct Pose {
        V3 t;
        int angle = 0;
    };

    // The pose that puts connector `conn` of kind `ki` at world point `at`, turned by `angle`.
    Pose pose_for(const KindInfo& K, int conn, int angle, V3 at) const {
        const V3 r = turn(rot_of(angle), is3, K.cpos[std::size_t(conn)]);
        return {{snap_to(at.x - r.x, snap), snap_to(at.y - r.y, snap), snap_to(at.z - r.z, snap)}, angle};
    }

    fa::PieceBounds world_bounds(const KindInfo& K, const Pose& pose) const {
        const Rot r = rot_of(pose.angle);
        V3 lo{}, hi{};
        for (int i = 0; i < 8; ++i) {
            const V3 c{(i & 1) ? double(K.k.bounds.max.x) : double(K.k.bounds.min.x),
                       (i & 2) ? double(K.k.bounds.max.y) : double(K.k.bounds.min.y),
                       (i & 4) ? double(K.k.bounds.max.z) : double(K.k.bounds.min.z)};
            const V3 t = turn(r, is3, c);
            const V3 w{t.x + pose.t.x, t.y + pose.t.y, t.z + pose.t.z};
            if (i == 0) {
                lo = hi = w;
            } else {
                lo = {std::min(lo.x, w.x), std::min(lo.y, w.y), std::min(lo.z, w.z)};
                hi = {std::max(hi.x, w.x), std::max(hi.y, w.y), std::max(hi.z, w.z)};
            }
        }
        return {to_vec3(lo), to_vec3(hi), K.k.bounds.is3D};
    }

    bool overlaps(const fa::PieceBounds& b, int except) const {
        const float margin = float(double(opt.overlapMargin) + kOverlapSlack);
        for (std::size_t q = 0; q < cur.pieces.size(); ++q) {
            if (int(q) == except) continue;
            if (fa::bounds_overlap(b, cur.pieces[q].bounds, margin, !is3)) return true;
        }
        return false;
    }

    // Puts a piece in the level (no connection) and opens a slot for each of its connectors.
    int place(int kind, const Pose& pose, int parent, bool cap) {
        const KindInfo& K = kinds[std::size_t(kind)];
        AssembledPiece p;
        p.kind = kind;
        p.kindName = K.k.name;
        p.position = to_vec3(pose.t);
        p.rotationDegrees = float(norm_angle(pose.angle)) / 100.0f;
        const Rot r = rot_of(pose.angle);
        fa::Mat4 m;
        if (!is3) {
            m.at(0, 0) = float(r.c);
            m.at(0, 1) = float(r.s);
            m.at(1, 0) = float(-r.s);
            m.at(1, 1) = float(r.c);
        } else {
            m.at(0, 0) = float(r.c);
            m.at(0, 2) = float(-r.s);
            m.at(2, 0) = float(r.s);
            m.at(2, 2) = float(r.c);
        }
        m.at(3, 0) = p.position.x;
        m.at(3, 1) = p.position.y;
        m.at(3, 2) = p.position.z;
        p.matrix = m;
        p.bounds = world_bounds(K, pose);
        p.parent = parent;
        p.cap = cap;
        const int idx = int(cur.pieces.size());
        cur.pieces.push_back(std::move(p));
        std::vector<fa::PieceConnector> wc;
        std::vector<V3> wp;
        for (std::size_t j = 0; j < K.k.connectors.size(); ++j) {
            const V3 t = turn(r, is3, K.cpos[j]);
            const V3 pos{t.x + pose.t.x, t.y + pose.t.y, t.z + pose.t.z};
            fa::PieceConnector c = K.k.connectors[j];
            c.position = to_vec3(pos);
            c.facing = to_vec3(turn(r, is3, K.cfac[j]));
            wc.push_back(std::move(c));
            wp.push_back(pos);
            slots.push_back({idx, int(j), false, false});
        }
        world.push_back(std::move(wc));
        wpos.push_back(std::move(wp));
        ++counts[std::size_t(kind)];
        if (!cap) ++grown;
        if (!cap && idx > 0 && K.k.goal) ++goalCount;
        openDirty = true;
        ++work;
        return idx;
    }

    std::size_t slot_of(int piece, int conn) const {
        for (std::size_t i = slots.size(); i-- > 0;)
            if (slots[i].piece == piece && slots[i].conn == conn) return i;
        return 0;
    }

    void connect(std::size_t slotA, std::size_t slotB, bool loop) {
        slots[slotA].used = slots[slotB].used = true;
        AssembledConnection c;
        c.pieceA = slots[slotA].piece;
        c.connectorA = slots[slotA].conn;
        c.pieceB = slots[slotB].piece;
        c.connectorB = slots[slotB].conn;
        c.loop = loop;
        cur.connections.push_back(c);
        openDirty = true;
    }

    bool connected(int a, int b) const {
        for (const AssembledConnection& c : cur.connections)
            if ((c.pieceA == a && c.pieceB == b) || (c.pieceA == b && c.pieceB == a)) return true;
        return false;
    }

    // ---- candidates ----
    void angles_for(const KindInfo& K, int conn, const fa::PieceConnector& open, std::vector<int>& out) const {
        out.clear();
        if (!opt.anyAngle) {
            out = rots;
            return;
        }
        const V3 lf = K.cfac[std::size_t(conn)];
        const V3 want{-double(open.facing.x), -double(open.facing.y), -double(open.facing.z)};
        const double lu = lf.x, lv = is3 ? lf.z : lf.y, wu = want.x, wv = is3 ? want.z : want.y;
        if (lu * lu + lv * lv < 1e-9 || wu * wu + wv * wv < 1e-9) {
            out.push_back(0);
            return;
        }
        const double phi = det::f64::atan2(lv, lu), phi2 = det::f64::atan2(wv, wu);
        const double deg = (is3 ? (phi - phi2) : (phi2 - phi)) * 180.0 / kPi;
        out.push_back(norm_angle(int(std::llround(deg * 100.0))));
    }

    // Every (connector, rotation) of kind `ki` that joins `open`.
    void enumerate(int ki, const fa::PieceConnector& open, std::vector<Cand>& out) {
        out.clear();
        const KindInfo& K = kinds[std::size_t(ki)];
        std::vector<int> angles;
        for (std::size_t j = 0; j < K.k.connectors.size(); ++j) {
            angles_for(K, int(j), open, angles);
            for (int a : angles) {
                ++work;
                fa::PieceConnector nc;
                nc.type = K.k.connectors[j].type;
                nc.size = K.k.connectors[j].size;
                nc.position = open.position;
                nc.facing = to_vec3(turn(rot_of(a), is3, K.cfac[j]));
                if (!fa::connectors_match(nc, open, opt.match)) continue;
                ++matched;
                out.push_back({int(j), a});
            }
        }
    }

    // Tries to place a piece of one of `allowed` kinds on slot `s`; the weights are `weightOf`. True when placed.
    bool place_on(std::size_t s, const std::vector<int>& allowed, const std::vector<int>& weightOf, bool cap) {
        struct Group {
            int kind;
            int weight;
            std::vector<Cand> cands;
        };
        const Slot slot = slots[s];
        const fa::PieceConnector open = world[std::size_t(slot.piece)][std::size_t(slot.conn)];
        const V3 at = wpos[std::size_t(slot.piece)][std::size_t(slot.conn)];
        std::vector<Group> groups;
        for (std::size_t g = 0; g < allowed.size(); ++g) {
            Group grp;
            grp.kind = allowed[g];
            grp.weight = weightOf[g];
            enumerate(grp.kind, open, grp.cands);
            if (!grp.cands.empty()) groups.push_back(std::move(grp));
        }
        while (!groups.empty()) {
            int total = 0;
            for (const Group& g : groups) total += g.weight;
            int pick = rng.range_int(0, total - 1);
            std::size_t gi = 0;
            while (gi + 1 < groups.size() && pick >= groups[gi].weight) pick -= groups[gi++].weight;
            Group& grp = groups[gi];
            const std::size_t ci = std::size_t(rng.range_int(0, int(grp.cands.size()) - 1));
            const Cand cand = grp.cands[ci];
            const KindInfo& K = kinds[std::size_t(grp.kind)];
            const Pose pose = pose_for(K, cand.conn, cand.angle, at);
            ++work;
            if (overlaps(world_bounds(K, pose), slot.piece)) {
                ++overlapRejected;
                grp.cands.erase(grp.cands.begin() + std::ptrdiff_t(ci));
                if (grp.cands.empty()) groups.erase(groups.begin() + std::ptrdiff_t(gi));
                continue;
            }
            const std::size_t base = slots.size();
            const int idx = place(grp.kind, pose, slot.piece, cap);
            (void)idx;
            connect(s, base + std::size_t(cand.conn), false);
            return true;
        }
        return false;
    }

    // ---- requirements ----
    int unmet_total() const {
        int t = 0;
        for (std::size_t i = 0; i < kinds.size(); ++i)
            if (!kinds[i].isCap && counts[i] < kinds[i].minC) t += kinds[i].minC - counts[i];
        if (anyGoal && goalCount == 0) ++t;
        return t;
    }

    // ---- attempts ----
    void begin_attempt(int n) {
        attempt = n;
        aseed = wfc::derive_attempt_seed(seed, n);
        rng.reseed(aseed);
        cur = AssembledLevel{};
        slots.clear();
        world.clear();
        wpos.clear();
        loopPairs.clear();
        loopPos = 0;
        loops = 0;
        capPos = 0;
        uncapped = 0;
        grown = 0;
        goalCount = 0;
        std::fill(counts.begin(), counts.end(), 0);
        phase = Phase::Grow;
        target = rng.range_int(opt.minPieces, opt.maxPieces);
        place(startIdx, Pose{{0, 0, 0}, 0}, -1, false);
        openDirty = true;
    }

    void fail_attempt(Failure why, const std::string& detail) {
        ++failures[int(why)];
        if (firstFailure[int(why)].empty()) firstFailure[int(why)] = detail;
        lastFailure = why;
        if (attempt + 1 >= opt.maxAttempts) {
            finish_with_error();
            return;
        }
        begin_attempt(attempt + 1);
    }

    std::string kind_counts_text() const {
        std::string s;
        for (std::size_t i = 0; i < kinds.size(); ++i)
            if (counts[i] > 0) s += (s.empty() ? "" : ", ") + kinds[i].k.name + " x" + str(counts[i]);
        return s;
    }

    void finish_with_error() {
        isDone = true;
        int worst = 0;
        for (int i = 1; i < int(Failure::Count); ++i)
            if (failures[i] > failures[worst]) worst = i;
        std::string msg = "level assembly: no level in " + str(opt.maxAttempts) + " attempts";
        std::string hint;
        switch (Failure(worst)) {
            case Failure::TooFew:
                msg += ": the level could not grow to " + str(opt.minPieces) + " pieces (" + firstFailure[worst] + ")";
                if (matched == 0)
                    hint = "No connector ever matched: check Connector.type (and compatibleTypes), that the sizes are "
                           "within "
                           "sizeTolerance and that the facings can be opposite with the allowed rotations (rotations, "
                           "anyAngle).";
                else if (overlapRejected * 2 > matched)
                    hint = "Most matching candidates overlapped a piece: raise overlapMargin (pieces may overlap by up "
                           "to it), lower minPieces, or add pieces that branch (T junctions, rooms with several "
                           "connectors) and caps to close the ends.";
                else
                    hint = "Add kinds with more connectors (T pieces, rooms), lower minPieces, allow more rotations or "
                           "connector types (compatibleTypes), or raise maxAttempts.";
                break;
            case Failure::Missing:
                msg += ": " + firstFailure[worst];
                hint =
                    "Raise maxPieces (required kinds need free connectors to join), give the kind a weight above 0 and "
                    "connectors that match the others, or raise maxAttempts.";
                break;
            case Failure::TooManyOpen:
                msg += ": " + firstFailure[worst];
                hint = "Turn capOpen on with a one-connector piece tagged '" + opt.capTag +
                       "', allow loops (loopChance, maxLoops), or raise maxOpenConnectors.";
                break;
            case Failure::Gates:
                msg += ": " + firstFailure[worst];
                hint =
                    "Use fewer keys or abilities, more pieces, or no loops (a loop gives a route around a door); raise "
                    "maxAttempts.";
                break;
            default: break;
        }
        error = Error{msg, hint};
    }

    void finish_work_cap() {
        isDone = true;
        error = Error{
            "level assembly /maxWork: the work cap of " + std::to_string(opt.maxWork) +
                " candidates was reached in attempt " + str(attempt + 1) + " of " + str(opt.maxAttempts) + " (" +
                str(int(cur.pieces.size())) + " pieces placed in it)",
            "Raise maxWork, or use fewer pieces, fewer rotations or fewer kinds so each step tests fewer candidates."};
    }

    // ---- units ----
    // Growth ends: the counts must hold before loops and caps.
    void end_growth() {
        if (grown < opt.minPieces) {
            fail_attempt(Failure::TooFew,
                         "growth stopped at " + str(grown) + " pieces with " + str(open_count()) +
                             " connectors open but none fits without overlapping, or none matches (placed: " +
                             kind_counts_text() + ")");
            return;
        }
        for (std::size_t i = 0; i < kinds.size(); ++i)
            if (!kinds[i].isCap && counts[i] < kinds[i].minC) {
                fail_attempt(Failure::Missing, "kind '" + kinds[i].k.name + "' needs " + str(kinds[i].minC) + " but " +
                                                   str(counts[i]) + " were placed (placed: " + kind_counts_text() +
                                                   ")");
                return;
            }
        if (anyGoal && goalCount == 0) {
            fail_attempt(Failure::Missing,
                         "no goal piece: no kind with goal was placed (placed: " + kind_counts_text() + ")");
            return;
        }
        phase = (opt.maxLoops > 0 && opt.loopChance > 0.0) ? Phase::Loops : (opt.capOpen ? Phase::Caps : Phase::Finish);
        if (phase == Phase::Loops) build_loop_pairs();
    }

    int open_count() const {
        int n = 0;
        for (const Slot& s : slots) n += s.used ? 0 : 1;
        return n;
    }

    void next_phase_after_loops() { phase = opt.capOpen ? Phase::Caps : Phase::Finish; }

    void grow_unit() {
        const bool need = unmet_total() > 0;
        if (grown >= opt.maxPieces || (grown >= target && !need)) {
            end_growth();
            return;
        }
        const int remaining = (grown < target ? target : opt.maxPieces) - grown;
        bool restricted = need && unmet_total() >= remaining;
        // A slot no weighted kind fits is blocked for the free growth, but a required kind of weight 0 may still fit it: the
        // restricted growth (only the kinds the level still needs) looks at every open slot. So does the free growth when
        // every slot is blocked and a requirement is still missing.
        std::vector<std::size_t> frontier;
        for (std::size_t i = 0; i < slots.size(); ++i)
            if (!slots[i].used && (restricted || !slots[i].blocked)) frontier.push_back(i);
        if (frontier.empty() && need && !restricted) {
            restricted = true;
            for (std::size_t i = 0; i < slots.size(); ++i)
                if (!slots[i].used) frontier.push_back(i);
        }
        if (frontier.empty()) {
            end_growth();
            return;
        }
        std::vector<int> allowed, weights;
        for (std::size_t i = 0; i < kinds.size(); ++i) {
            const KindInfo& K = kinds[i];
            if (K.isCap || counts[i] >= K.maxC || K.k.connectors.empty()) continue;
            if (restricted) {
                const bool wanted = counts[i] < K.minC || (anyGoal && goalCount == 0 && K.k.goal);
                if (!wanted) continue;
                allowed.push_back(int(i));
                weights.push_back(std::max(K.k.weight, 1));
            } else {
                if (K.k.weight <= 0) continue;
                allowed.push_back(int(i));
                weights.push_back(K.k.weight);
            }
        }
        const std::size_t first = std::size_t(rng.range_int(0, int(frontier.size()) - 1));
        for (std::size_t k = 0; k < frontier.size(); ++k) {
            // A unit may try every slot of a big frontier: the cap is checked between slots too (a deterministic count, so
            // any chunking of step() still ends in the same level or the same error).
            if (work >= opt.maxWork) {
                finish_work_cap();
                return;
            }
            const std::size_t s = frontier[(first + k) % frontier.size()];
            if (place_on(s, allowed, weights, false)) return;
            if (!restricted) slots[s].blocked = true;
        }
        if (restricted) {
            end_growth();  // nothing fits any connector: the requirement check reports it
            return;
        }
        // every connector is blocked: the next unit sees an empty frontier
    }

    void build_loop_pairs() {
        loopPairs.clear();
        loopPos = 0;
        std::vector<std::size_t> open;
        for (std::size_t i = 0; i < slots.size(); ++i)
            if (!slots[i].used) open.push_back(i);
        auto xs = [&](std::size_t s) { return wpos[std::size_t(slots[s].piece)][std::size_t(slots[s].conn)].x; };
        std::sort(open.begin(), open.end(), [&](std::size_t a, std::size_t b) {
            const double xa = xs(a), xb = xs(b);
            return xa != xb ? xa < xb : a < b;
        });
        const double tol = double(opt.loopTolerance);
        for (std::size_t i = 0; i < open.size(); ++i)
            for (std::size_t j = i + 1; j < open.size() && xs(open[j]) - xs(open[i]) <= tol; ++j) {
                ++work;
                const Slot& a = slots[open[i]];
                const Slot& b = slots[open[j]];
                if (a.piece == b.piece) continue;
                const V3 pa = wpos[std::size_t(a.piece)][std::size_t(a.conn)];
                const V3 pb = wpos[std::size_t(b.piece)][std::size_t(b.conn)];
                const double dx = pa.x - pb.x, dy = pa.y - pb.y, dz = pa.z - pb.z;
                if (dx * dx + dy * dy + dz * dz > tol * tol) continue;
                if (!fa::connectors_match(world[std::size_t(a.piece)][std::size_t(a.conn)],
                                          world[std::size_t(b.piece)][std::size_t(b.conn)], opt.match))
                    continue;
                loopPairs.push_back({int(std::min(open[i], open[j])), int(std::max(open[i], open[j]))});
            }
        std::sort(loopPairs.begin(), loopPairs.end());
    }

    void loop_unit() {
        if (loops >= opt.maxLoops || loopPos >= loopPairs.size()) {
            next_phase_after_loops();
            return;
        }
        const auto [a, b] = loopPairs[loopPos++];
        ++work;
        const std::size_t sa = std::size_t(a), sb = std::size_t(b);
        if (slots[sa].used || slots[sb].used || connected(slots[sa].piece, slots[sb].piece)) return;
        if (int(rng.next_u32() % 1000u) >= int(std::llround(opt.loopChance * 1000.0))) return;
        connect(sa, sb, true);
        ++loops;
    }

    void cap_unit() {
        while (capPos < slots.size() && slots[capPos].used) ++capPos;
        if (capPos >= slots.size()) {
            phase = Phase::Finish;
            return;
        }
        const std::size_t s = capPos++;
        std::vector<int> allowed, weights;
        for (std::size_t i = 0; i < kinds.size(); ++i) {
            const KindInfo& K = kinds[i];
            if (!K.isCap || counts[i] >= K.maxC || K.k.weight <= 0) continue;
            allowed.push_back(int(i));
            weights.push_back(K.k.weight);
        }
        if (int(cur.pieces.size()) >= kMaxAssemblePieces || !place_on(s, allowed, weights, true)) ++uncapped;
    }

    int choose_goal() const {
        const int n = int(cur.pieces.size());
        std::vector<std::vector<int>> adj;
        adj.resize(std::size_t(n));
        for (const AssembledConnection& c : cur.connections) {
            adj[std::size_t(c.pieceA)].push_back(c.pieceB);
            adj[std::size_t(c.pieceB)].push_back(c.pieceA);
        }
        std::vector<int> dist(std::size_t(n), -1), q { 0 };
        dist[0] = 0;
        for (std::size_t i = 0; i < q.size(); ++i)
            for (int to : adj[std::size_t(q[i])])
                if (dist[std::size_t(to)] < 0) {
                    dist[std::size_t(to)] = dist[std::size_t(q[i])] + 1;
                    q.push_back(to);
                }
        auto pick = [&](bool needGoal, bool needRoom) {
            int best = -1;
            for (int i = 1; i < n; ++i) {
                const KindInfo& K = kinds[std::size_t(cur.pieces[std::size_t(i)].kind)];
                if (dist[std::size_t(i)] < 0 || (needGoal && !K.k.goal) || (needRoom && K.k.passage) ||
                    cur.pieces[std::size_t(i)].cap)
                    continue;
                if (best < 0 || dist[std::size_t(i)] > dist[std::size_t(best)]) best = i;
            }
            return best;
        };
        int g = pick(anyGoal, true);
        if (g < 0) g = pick(false, true);
        if (g < 0) g = pick(false, false);
        return g < 0 ? 0 : g;
    }

    void finish_unit() {
        if (opt.capOpen)
            for (std::size_t i = 0; i < kinds.size(); ++i)
                if (kinds[i].isCap && counts[i] < kinds[i].minC) {
                    fail_attempt(Failure::Missing, "cap kind '" + kinds[i].k.name + "' needs " + str(kinds[i].minC) +
                                                       " but " + str(counts[i]) + " were placed");
                    return;
                }
        const int open = open_count();
        if (opt.maxOpenConnectors >= 0 && open > opt.maxOpenConnectors) {
            fail_attempt(Failure::TooManyOpen, str(open) + " connectors stay open but maxOpenConnectors is " +
                                                   str(opt.maxOpenConnectors) + " (" + str(uncapped) +
                                                   " caps did not fit)");
            return;
        }
        // the graph
        ProgressGraph g;
        for (std::size_t i = 0; i < cur.pieces.size(); ++i) {
            const AssembledPiece& p = cur.pieces[i];
            ProgressRoom r;
            r.id = int(i);
            r.tag = p.kindName;
            const double depthMin = is3 ? double(p.bounds.min.z) : double(p.bounds.min.y);
            const double depthMax = is3 ? double(p.bounds.max.z) : double(p.bounds.max.y);
            r.x = clamp_int(std::floor(double(p.bounds.min.x)));
            r.y = clamp_int(std::floor(depthMin));
            r.w = std::max(1, clamp_int(std::floor(double(p.bounds.max.x) - double(p.bounds.min.x) + 0.5)));
            r.h = std::max(1, clamp_int(std::floor(depthMax - depthMin + 0.5)));
            r.junction = kinds[std::size_t(p.kind)].k.passage || p.cap;  // a cap is a dead end: no key or goal there
            g.rooms.push_back(std::move(r));
        }
        for (const AssembledConnection& c : cur.connections) {
            ProgressEdge e;
            e.roomA = c.pieceA;
            e.roomB = c.pieceB;
            g.edges.push_back(e);
        }
        g.start = 0;
        g.goal = choose_goal();
        if (opt.gates.keys + int(opt.gates.abilities.size()) > 0) {
            if (g.start == g.goal) {
                fail_attempt(Failure::Gates, "the level has no piece other than the start to hold the goal");
                return;
            }
            Rng gateRng(wfc::derive_attempt_seed(aseed, 0x6B31));
            auto placed = place_gates(g, opt.gates, gateRng);
            if (!placed.ok()) {
                isDone = true;
                error = Error{"level assembly /gates: " + placed.error().message, placed.error().hint};
                return;
            }
            GatePlacement& gp = placed.value();
            if (gp.outcome != GateOutcome::Placed) {
                std::string why;
                switch (gp.outcome) {
                    case GateOutcome::NotConnected: why = "the goal cannot be reached from the start"; break;
                    case GateOutcome::NotEnoughDoors:
                        why = str(opt.gates.keys + int(opt.gates.abilities.size())) +
                              " gates need that many doors on the main path that no other route goes around, but the "
                              "level has " +
                              str(gp.doorsAvailable);
                        break;
                    case GateOutcome::NoRaise:
                        why = "a movement ability gave no new reach in its place in the order";
                        break;
                    case GateOutcome::Rejected:
                        why =
                            "the level was not solvable and trap free" +
                            (gp.firstRejection.empty() ? std::string() : " (first reason: " + gp.firstRejection + ")");
                        break;
                    case GateOutcome::Bypassed: why = "a gate could be passed without its item"; break;
                    default: why = "the gates were declined"; break;
                }
                fail_attempt(Failure::Gates, why);
                return;
            }
            cur.gates = std::move(gp.gates);
            cur.mainPath = std::move(gp.mainPath);
            cur.report = std::move(gp.report);
        }
        cur.graph = std::move(g);
        cur.attemptSeed = aseed;
        rebuild_open();
        cur.stats = stats_now();
        cur.stats.pieces = int(cur.pieces.size());
        isDone = true;
    }

    AssembleStats stats_now() const {
        AssembleStats s;
        s.attempts = attempt + 1;
        s.work = work;
        s.pieces = int(cur.pieces.size());
        int caps = 0;
        for (const AssembledPiece& p : cur.pieces) caps += p.cap ? 1 : 0;
        s.caps = caps;
        s.loops = loops;
        s.uncapped = uncapped;
        s.matched = matched;
        s.overlapRejected = overlapRejected;
        s.tooFewPieces = failures[int(Failure::TooFew)];
        s.missingRequired = failures[int(Failure::Missing)];
        s.tooManyOpen = failures[int(Failure::TooManyOpen)];
        s.gatesFailed = failures[int(Failure::Gates)];
        return s;
    }

    void rebuild_open() {
        cur.open.clear();
        for (const Slot& s : slots)
            if (!s.used) cur.open.push_back({s.piece, s.conn, world[std::size_t(s.piece)][std::size_t(s.conn)]});
        openDirty = false;
    }

    void unit() {
        if (work >= opt.maxWork) {
            finish_work_cap();
            return;
        }
        switch (phase) {
            case Phase::Grow: grow_unit(); break;
            case Phase::Loops: loop_unit(); break;
            case Phase::Caps: cap_unit(); break;
            case Phase::Finish: finish_unit(); break;
        }
        if (isDone && error) cur.stats = stats_now();
    }

    double progress_now() {
        if (isDone) return 1.0;
        const double denom = double(std::max(1, opt.maxPieces));
        const double inAttempt = std::min(0.99, double(grown) / denom);
        const double p = (double(attempt) + inAttempt) / double(std::max(1, opt.maxAttempts));
        progressMax = std::max(progressMax, std::min(0.999, p));
        return progressMax;
    }
};

PieceAssembler::PieceAssembler(std::unique_ptr<Impl> impl) : impl_(std::move(impl)) {}
PieceAssembler::~PieceAssembler() = default;

Result<std::unique_ptr<PieceAssembler>> PieceAssembler::create(std::vector<PieceKind> kinds,
                                                               const AssembleOptions& options, std::uint64_t seed) {
    auto impl = std::make_unique<Impl>();
    if (auto r = impl->init(std::move(kinds), options, seed); !r.ok()) return r.error();
    return std::unique_ptr<PieceAssembler>(new PieceAssembler(std::move(impl)));
}

bool PieceAssembler::step(std::int64_t work) {
    Impl& I = *impl_;
    const std::int64_t start = I.work;
    while (!I.isDone) {
        I.unit();
        if (I.work - start >= work) break;
    }
    return I.isDone;
}

bool PieceAssembler::done() const { return impl_->isDone; }

const AssembledLevel& PieceAssembler::partial() const {
    if (impl_->openDirty && impl_->cur.graph.rooms.empty()) impl_->rebuild_open();
    return impl_->cur;
}

double PieceAssembler::progress() const { return impl_->progress_now(); }

std::int64_t PieceAssembler::work() const { return impl_->work; }

Result<AssembledLevel> PieceAssembler::result() const {
    if (!impl_->isDone) return Error{"level assembly is not finished", "Call step() until done() is true."};
    if (impl_->error) return *impl_->error;
    return impl_->cur;
}

Result<AssembledLevel> assemble(std::vector<PieceKind> kinds, const AssembleOptions& options, std::uint64_t seed) {
    auto a = PieceAssembler::create(std::move(kinds), options, seed);
    if (!a.ok()) return a.error();
    while (!(*a)->step(1000000)) {
    }
    return (*a)->result();
}

}  // namespace fa::levelgen
