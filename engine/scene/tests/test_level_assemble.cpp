// The pure assembler of modular level pieces (fa/scene/level_assemble.h) and place_gates (fa/scene/level_progress.h).
#include <doctest.h>

#include <cmath>
#include <set>
#include <string>
#include <utility>
#include <vector>

#include "fa/scene/level_assemble.h"
#include "fa/scene/level_piece.h"
#include "fa/scene/level_progress.h"

using namespace fa;
using namespace fa::levelgen;

namespace {

PieceConnector conn(Vec3 pos, Vec3 facing, const char* type = "door", float size = 2.0f) {
    PieceConnector c;
    c.position = pos;
    c.facing = facing;
    c.type = type;
    c.size = size;
    return c;
}

PieceKind make_kind(const char* name, Vec3 lo, Vec3 hi, std::vector<PieceConnector> cs, bool is3D = false) {
    PieceKind k;
    k.name = name;
    k.bounds = PieceBounds{lo, hi, is3D};
    k.connectors = std::move(cs);
    return k;
}

constexpr Vec3 kW{-1, 0, 0}, kE{1, 0, 0}, kN{0, 1, 0}, kS{0, -1, 0};

// 2D (+Y up): a corridor, a corner, a T, a room and a one-connector cap.
std::vector<PieceKind> kit2d() {
    std::vector<PieceKind> k;
    k.push_back(make_kind("corridor", {0, -1, 0}, {4, 1, 0}, {conn({0, 0, 0}, kW), conn({4, 0, 0}, kE)}));
    k.push_back(make_kind("corner", {0, -1, 0}, {2, 3, 0}, {conn({0, 0, 0}, kW), conn({1, 3, 0}, kN)}));
    k.push_back(
        make_kind("tee", {0, -1, 0}, {4, 3, 0}, {conn({0, 0, 0}, kW), conn({4, 0, 0}, kE), conn({2, 3, 0}, kN)}));
    k.push_back(make_kind("room", {0, -4, 0}, {8, 4, 0},
                          {conn({0, 0, 0}, kW), conn({8, 0, 0}, kE), conn({4, 4, 0}, kN), conn({4, -4, 0}, kS)}));
    k.push_back(make_kind("cap", {0, -1, 0}, {1, 1, 0}, {conn({0, 0, 0}, kW)}));
    k.back().tags = {"cap"};
    k[3].start = true;
    k[3].goal = true;
    k[0].passage = true;
    return k;
}

// Rooms and corridors on a regular grid: rings of pieces close easily.
std::vector<PieceKind> grid_kit() {
    std::vector<PieceKind> k;
    k.push_back(make_kind("room", {0, -4, 0}, {8, 4, 0},
                          {conn({0, 0, 0}, kW), conn({8, 0, 0}, kE), conn({4, 4, 0}, kN), conn({4, -4, 0}, kS)}));
    k.push_back(make_kind("corridor", {0, -1, 0}, {4, 1, 0}, {conn({0, 0, 0}, kW), conn({4, 0, 0}, kE)}));
    k[0].start = true;
    k[0].goal = true;
    k[1].passage = true;
    k[1].weight = 2;
    return k;
}

std::vector<PieceKind> kit3d() {
    std::vector<PieceKind> k;
    const Vec3 fwd{0, 0, -1}, back{0, 0, 1};
    k.push_back(make_kind("room", {0, 0, -4}, {8, 4, 4},
                          {conn({0, 0, 0}, kW), conn({8, 0, 0}, kE), conn({4, 0, -4}, fwd), conn({4, 0, 4}, back)},
                          true));
    k.push_back(make_kind("corridor", {0, 0, -1}, {4, 3, 1}, {conn({0, 0, 0}, kW), conn({4, 0, 0}, kE)}, true));
    k.push_back(make_kind("cap", {0, 0, -1}, {1, 3, 1}, {conn({0, 0, 0}, kW)}, true));
    k[0].start = true;
    k[0].goal = true;
    k[1].passage = true;
    k[2].tags = {"cap"};
    return k;
}

// Everything a finished level promises, in one place.
void check_level(const AssembledLevel& lv, const std::vector<PieceKind>& kinds, const AssembleOptions& opt, bool is3D) {
    REQUIRE(!lv.pieces.empty());
    CHECK(lv.pieces[0].parent == -1);
    for (const AssembledPiece& p : lv.pieces) {
        const PieceKind& k = kinds[std::size_t(p.kind)];
        CHECK(p.kindName == k.name);
        const PieceBounds expect = transform_bounds(k.bounds, p.matrix);
        CHECK(std::fabs(expect.min.x - p.bounds.min.x) < 1e-3f);
        CHECK(std::fabs(expect.min.y - p.bounds.min.y) < 1e-3f);
        CHECK(std::fabs(expect.min.z - p.bounds.min.z) < 1e-3f);
        CHECK(std::fabs(expect.max.x - p.bounds.max.x) < 1e-3f);
        CHECK(std::fabs(expect.max.y - p.bounds.max.y) < 1e-3f);
        CHECK(std::fabs(expect.max.z - p.bounds.max.z) < 1e-3f);
        // the matrix is T * R of the angle: the engine's own rotation
        const Mat4 rot = is3D ? Mat4::rotate_y_deg(p.rotationDegrees) : Mat4::rotate_z_deg(p.rotationDegrees);
        for (int c = 0; c < 3; ++c)
            for (int r = 0; r < 3; ++r) CHECK(std::fabs(rot.at(c, r) - p.matrix.at(c, r)) < 1e-5f);
        CHECK(p.matrix.translation().x == p.position.x);
        CHECK(p.matrix.translation().y == p.position.y);
        CHECK(p.matrix.translation().z == p.position.z);
    }
    std::set<std::pair<int, int>> used;
    for (const AssembledConnection& c : lv.connections) {
        const AssembledPiece& pa = lv.pieces[std::size_t(c.pieceA)];
        const AssembledPiece& pb = lv.pieces[std::size_t(c.pieceB)];
        const PieceConnector wa =
            transform_connector(kinds[std::size_t(pa.kind)].connectors[std::size_t(c.connectorA)], pa.matrix);
        const PieceConnector wb =
            transform_connector(kinds[std::size_t(pb.kind)].connectors[std::size_t(c.connectorB)], pb.matrix);
        CHECK(length(wa.position - wb.position) < 0.06f);
        CHECK(connectors_match(wa, wb, opt.match));
        CHECK(used.insert({c.pieceA, c.connectorA}).second);
        CHECK(used.insert({c.pieceB, c.connectorB}).second);
    }
    // every connector is joined once or open
    std::size_t total = 0;
    for (const AssembledPiece& p : lv.pieces) total += kinds[std::size_t(p.kind)].connectors.size();
    CHECK(total == 2 * lv.connections.size() + lv.open.size());
    for (const OpenConnector& o : lv.open) CHECK(used.count({o.piece, o.connector}) == 0);
    // no two pieces overlap (the joined ones only touch)
    for (std::size_t i = 0; i < lv.pieces.size(); ++i)
        for (std::size_t j = i + 1; j < lv.pieces.size(); ++j)
            CHECK_FALSE(bounds_overlap(lv.pieces[i].bounds, lv.pieces[j].bounds, opt.overlapMargin + 0.001f, !is3D));
    // the graph
    CHECK(lv.graph.rooms.size() == lv.pieces.size());
    CHECK(lv.graph.edges.size() == lv.connections.size());
    for (std::size_t i = 0; i < lv.graph.edges.size(); ++i) {
        CHECK(lv.graph.edges[i].roomA == lv.connections[i].pieceA);
        CHECK(lv.graph.edges[i].roomB == lv.connections[i].pieceB);
    }
    for (std::size_t i = 0; i < lv.pieces.size(); ++i) {
        CHECK(lv.graph.rooms[i].id == int(i));
        CHECK(lv.graph.rooms[i].tag == lv.pieces[i].kindName);
        CHECK(lv.graph.rooms[i].junction == kinds[std::size_t(lv.pieces[i].kind)].passage);
    }
    CHECK(lv.graph.start == 0);
}

std::string signature(const AssembledLevel& lv) {
    std::string s;
    for (const AssembledPiece& p : lv.pieces)
        s += p.kindName + "@" + std::to_string(p.position.x) + "," + std::to_string(p.position.y) + "," +
             std::to_string(p.position.z) + "r" + std::to_string(p.rotationDegrees) + ";";
    for (const AssembledConnection& c : lv.connections)
        s += std::to_string(c.pieceA) + "." + std::to_string(c.connectorA) + "-" + std::to_string(c.pieceB) + "." +
             std::to_string(c.connectorB) + (c.loop ? "L" : "") + ";";
    return s;
}

AssembleOptions opts(int lo, int hi) {
    AssembleOptions o;
    o.minPieces = lo;
    o.maxPieces = hi;
    return o;
}

int count_kind(const AssembledLevel& lv, const char* name) {
    int n = 0;
    for (const AssembledPiece& p : lv.pieces) n += p.kindName == name ? 1 : 0;
    return n;
}

}  // namespace

// ================================================================================================= validation

TEST_CASE("assemble: bad input is refused with a JSON pointer and a hint") {
    AssembleOptions o = opts(3, 6);
    auto r = validate_assemble_input({}, o);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/kinds") != std::string::npos);
    CHECK_FALSE(r.error().hint.empty());

    std::vector<PieceKind> k = kit2d();
    o.startKind = "romo";
    r = validate_assemble_input(k, o);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/startKind") != std::string::npos);
    CHECK(r.error().message.find("room") != std::string::npos);  // did you mean

    o.startKind.clear();
    k[3].start = false;
    r = validate_assemble_input(k, o);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/startKind") != std::string::npos);
    k[3].start = true;

    AssembleOptions bad = opts(5, 3);
    r = validate_assemble_input(k, bad);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/maxPieces") != std::string::npos);

    std::vector<PieceKind> dup = k;
    dup[1].name = "corridor";
    r = validate_assemble_input(dup, o);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/kinds/1/name") != std::string::npos);

    std::vector<PieceKind> size0 = k;
    size0[0].connectors[1].size = 0.0f;
    r = validate_assemble_input(size0, o);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/kinds/0/connectors/1/size") != std::string::npos);

    std::vector<PieceKind> contradiction = k;
    contradiction[0].minCount = 3;
    contradiction[0].unique = true;
    r = validate_assemble_input(contradiction, o);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/kinds/0/unique") != std::string::npos);

    std::vector<PieceKind> many = k;
    many[0].minCount = 4;
    many[1].minCount = 4;
    r = validate_assemble_input(many, opts(3, 6));
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/maxPieces") != std::string::npos);

    // 3D level with a flat kind
    std::vector<PieceKind> three = kit3d();
    three[1].bounds.is3D = false;
    r = validate_assemble_input(three, o);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/kinds/1/bounds/is3D") != std::string::npos);

    AssembleOptions capNone = o;
    capNone.capOpen = true;
    capNone.capTag = "plug";
    r = validate_assemble_input(k, capNone);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/capTag") != std::string::npos);

    AssembleOptions lc = o;
    lc.loopChance = 2.0;
    r = validate_assemble_input(k, lc);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/loopChance") != std::string::npos);

    AssembleOptions keys = o;
    keys.minPieces = 1;
    keys.gates.keys = 1;
    r = validate_assemble_input(k, keys);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/minPieces") != std::string::npos);

    CHECK(validate_assemble_input(k, o).ok());
}

// ================================================================================================= growth in 2D

TEST_CASE("assemble 2D: pieces join at their connectors, never overlap, and the graph matches") {
    const std::vector<PieceKind> kinds = kit2d();
    for (std::uint64_t seed = 1; seed <= 12; ++seed) {
        AssembleOptions o = opts(6, 12);
        auto r = assemble(kinds, o, seed);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        const AssembledLevel& lv = r.value();
        CHECK(int(lv.pieces.size()) >= 6);
        CHECK(int(lv.pieces.size()) <= 12);
        CHECK(lv.stats.pieces == int(lv.pieces.size()));
        CHECK(lv.stats.attempts >= 1);
        CHECK(lv.stats.work > 0);
        check_level(lv, kinds, o, false);
        for (const AssembledPiece& p : lv.pieces) {  // the default turns are right angles
            const int q = int(std::lround(p.rotationDegrees));
            CHECK(q % 90 == 0);
        }
        // goal: a room (goal capable), not the start
        CHECK(lv.graph.goal != 0);
        CHECK(lv.pieces[std::size_t(lv.graph.goal)].kindName == "room");
    }
}

TEST_CASE("assemble 2D: the rotation set limits the turns, and a piece can be grown towards any side") {
    std::vector<PieceKind> kinds = kit2d();
    AssembleOptions o = opts(5, 8);
    o.rotations = {0, 180};
    bool anyOk = false;
    for (std::uint64_t seed = 1; seed <= 8; ++seed) {
        auto r = assemble(kinds, o, seed);
        if (!r.ok()) continue;
        anyOk = true;
        for (const AssembledPiece& p : r->pieces) CHECK((p.rotationDegrees == 0.0f || p.rotationDegrees == 180.0f));
        check_level(*r, kinds, o, false);
    }
    CHECK(anyOk);
    // the default set reaches all four
    std::set<int> turns;
    for (std::uint64_t seed = 1; seed <= 12; ++seed) {
        auto r = assemble(kinds, opts(8, 12), seed);
        REQUIRE(r.ok());
        for (const AssembledPiece& p : r->pieces) turns.insert(int(std::lround(p.rotationDegrees)));
    }
    CHECK(turns.size() == 4);
}

TEST_CASE("assemble: the same seed gives the same level, other seeds differ") {
    const std::vector<PieceKind> kinds = kit2d();
    AssembleOptions o = opts(6, 12);
    std::set<std::string> sigs;
    for (std::uint64_t seed = 1; seed <= 8; ++seed) {
        auto a = assemble(kinds, o, seed);
        auto b = assemble(kinds, o, seed);
        REQUIRE(a.ok());
        REQUIRE(b.ok());
        CHECK(signature(*a) == signature(*b));
        CHECK(a->attemptSeed == b->attemptSeed);
        sigs.insert(signature(*a));
    }
    CHECK(sigs.size() >= 4);
}

TEST_CASE("assemble: stepping in any chunk gives the one-shot level") {
    const std::vector<PieceKind> kinds = grid_kit();
    AssembleOptions o = opts(8, 14);
    o.loopChance = 1.0;
    auto whole = assemble(kinds, o, 5);
    REQUIRE(whole.ok());
    for (std::int64_t chunk : {std::int64_t(1), std::int64_t(7), std::int64_t(100), std::int64_t(100000)}) {
        auto a = PieceAssembler::create(kinds, o, 5);
        REQUIRE(a.ok());
        PieceAssembler& run = **a;
        double last = 0.0;
        std::int64_t lastWork = run.work();
        int calls = 0;
        bool sawPartial = false;
        while (!run.step(chunk)) {
            CHECK(run.progress() >= last);
            CHECK(run.progress() < 1.0);
            CHECK(run.work() > lastWork);
            last = run.progress();
            lastWork = run.work();
            if (!run.partial().pieces.empty()) sawPartial = true;
            REQUIRE(++calls < 1000000);
        }
        if (chunk <= 7) CHECK(sawPartial);
        CHECK(run.done());
        CHECK(run.progress() == 1.0);
        auto res = run.result();
        REQUIRE(res.ok());
        CHECK(signature(*res) == signature(*whole));
        CHECK(res->stats.work == whole->stats.work);
        CHECK(run.partial().graph.rooms.size() == res->graph.rooms.size());
    }
}

// ================================================================================================= counts

TEST_CASE("assemble: unique, required and counts") {
    std::vector<PieceKind> kinds = kit2d();
    // a vault: unique and required, joined by a corridor-sized door, can be the goal
    kinds.push_back(make_kind("vault", {0, -3, 0}, {6, 3, 0}, {conn({0, 0, 0}, kW), conn({6, 0, 0}, kE)}));
    kinds.back().unique = true;
    kinds.back().required = true;
    kinds.back().goal = true;
    kinds[3].goal = false;
    kinds[2].maxCount = 2;
    kinds[1].minCount = 1;
    int ok = 0;
    for (std::uint64_t seed = 1; seed <= 12; ++seed) {
        AssembleOptions o = opts(7, 12);
        auto r = assemble(kinds, o, seed);
        if (!r.ok()) continue;
        ++ok;
        CHECK(count_kind(*r, "vault") == 1);
        CHECK(count_kind(*r, "tee") <= 2);
        CHECK(count_kind(*r, "corner") >= 1);
        CHECK(r->pieces[std::size_t(r->graph.goal)].kindName == "vault");
        check_level(*r, kinds, o, false);
    }
    CHECK(ok >= 8);
}

TEST_CASE("assemble: a weight of 0 places a kind only to meet its minimum") {
    std::vector<PieceKind> kinds = kit2d();
    kinds[1].weight = 0;
    int withMin = 0, without = 0;
    for (std::uint64_t seed = 1; seed <= 8; ++seed) {
        auto a = assemble(kinds, opts(6, 10), seed);
        REQUIRE(a.ok());
        without += count_kind(*a, "corner");
    }
    kinds[1].minCount = 2;
    for (std::uint64_t seed = 1; seed <= 8; ++seed) {
        auto a = assemble(kinds, opts(6, 10), seed);
        REQUIRE(a.ok());
        withMin += count_kind(*a, "corner");
        CHECK(count_kind(*a, "corner") >= 2);
    }
    CHECK(without == 0);
    CHECK(withMin >= 16);
}

// ================================================================================================= connectors

TEST_CASE("assemble: types, compatibleTypes and the size tolerance decide what joins") {
    // room (type "door", size 2) and a pipe whose connectors are type "pipe" size 2.5
    std::vector<PieceKind> kinds;
    kinds.push_back(make_kind("room", {0, -4, 0}, {8, 4, 0}, {conn({0, 0, 0}, kW), conn({8, 0, 0}, kE)}));
    kinds.push_back(make_kind("pipe", {0, -1, 0}, {4, 1, 0},
                              {conn({0, 0, 0}, kW, "pipe", 2.5f), conn({4, 0, 0}, kE, "pipe", 2.5f)}));
    kinds[0].start = true;
    kinds[0].unique = true;  // a room cannot join another room
    AssembleOptions o = opts(2, 2);
    o.maxAttempts = 3;
    auto r = assemble(kinds, o, 1);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().hint.find("Connector.type") != std::string::npos);
    CHECK(r.error().message.find("no level in 3 attempts") != std::string::npos);

    o.match.compatibleTypes = {{"door", "pipe"}};  // the sizes still differ by 0.5
    r = assemble(kinds, o, 1);
    REQUIRE_FALSE(r.ok());
    o.match.sizeTolerance = 0.6f;
    r = assemble(kinds, o, 1);
    REQUIRE(r.ok());
    CHECK(r->pieces.size() == 2);
    CHECK(r->pieces[1].kindName == "pipe");
    check_level(*r, kinds, o, false);

    // the order of a compatible pair does not matter
    o.match.compatibleTypes = {{"pipe", "door"}};
    r = assemble(kinds, o, 1);
    REQUIRE(r.ok());
}

// ================================================================================================= overlaps

TEST_CASE("assemble: a placement that would overlap is refused (a dense kit, every pair is checked)") {
    // fat rooms with connectors in the middle of their sides, so many candidates collide
    std::vector<PieceKind> kinds;
    kinds.push_back(make_kind("hall", {0, -6, 0}, {12, 6, 0},
                              {conn({0, 0, 0}, kW), conn({12, 0, 0}, kE), conn({6, 6, 0}, kN), conn({6, -6, 0}, kS),
                               conn({0, 4, 0}, kW), conn({12, -4, 0}, kE)}));
    kinds[0].start = true;
    AssembleOptions o = opts(10, 20);
    o.maxAttempts = 64;
    o.loopChance = 0.0;
    int ok = 0;
    for (std::uint64_t seed = 1; seed <= 10; ++seed) {
        auto r = assemble(kinds, o, seed);
        if (!r.ok()) continue;
        ++ok;
        check_level(*r, kinds, o, false);
        CHECK(r->stats.overlapRejected + r->stats.matched > 0);
    }
    CHECK(ok >= 5);
}

// ================================================================================================= loops and caps

TEST_CASE("assemble: loops close where open connectors meet, and not without a chance") {
    const std::vector<PieceKind> kinds = grid_kit();
    int seedsWithLoops = 0;
    for (std::uint64_t seed = 1; seed <= 20; ++seed) {
        AssembleOptions o = opts(16, 30);
        o.loopChance = 1.0;
        o.maxLoops = 100;
        auto r = assemble(kinds, o, seed);
        if (!r.ok()) continue;
        check_level(*r, kinds, o, false);
        int loops = 0;
        for (const AssembledConnection& c : r->connections) loops += c.loop ? 1 : 0;
        CHECK(loops == r->stats.loops);
        seedsWithLoops += loops > 0 ? 1 : 0;

        AssembleOptions none = o;
        none.loopChance = 0.0;
        auto q = assemble(kinds, none, seed);
        REQUIRE(q.ok());
        for (const AssembledConnection& c : q->connections) CHECK_FALSE(c.loop);
        CHECK(q->connections.size() == q->pieces.size() - 1);  // a tree

        AssembleOptions limited = o;
        limited.maxLoops = 1;
        auto l = assemble(kinds, limited, seed);
        REQUIRE(l.ok());
        CHECK(l->stats.loops <= 1);
    }
    CHECK(seedsWithLoops >= 3);
}

TEST_CASE("assemble: capOpen puts caps on open connectors and maxOpenConnectors holds") {
    const std::vector<PieceKind> kinds = kit2d();
    int ok = 0;
    for (std::uint64_t seed = 1; seed <= 12; ++seed) {
        AssembleOptions o = opts(5, 9);
        o.capOpen = true;
        o.maxOpenConnectors = 0;
        o.maxAttempts = 64;
        auto r = assemble(kinds, o, seed);
        if (!r.ok()) continue;
        ++ok;
        CHECK(r->open.empty());
        CHECK(r->stats.caps > 0);
        CHECK(r->stats.uncapped == 0);
        int caps = 0;
        for (const AssembledPiece& p : r->pieces) caps += p.cap ? 1 : 0;
        CHECK(caps == r->stats.caps);
        CHECK(count_kind(*r, "cap") == caps);
        for (const AssembledPiece& p : r->pieces) {
            if (p.cap) CHECK(p.kindName == "cap");
            if (!p.cap) CHECK(p.kindName != "cap");  // caps are never grown
        }
        check_level(*r, kinds, o, false);
    }
    CHECK(ok >= 6);

    // without caps a level with open ends cannot meet maxOpenConnectors 0
    AssembleOptions o = opts(5, 9);
    o.maxOpenConnectors = 0;
    o.maxAttempts = 4;
    auto r = assemble(kinds, o, 1);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("maxOpenConnectors") != std::string::npos);
    CHECK(r.error().hint.find("capOpen") != std::string::npos);
}

// ================================================================================================= failures

TEST_CASE("assemble: failures say which requirement failed") {
    // a required kind that nothing can join
    std::vector<PieceKind> kinds = kit2d();
    kinds.push_back(make_kind("vault", {0, -3, 0}, {6, 3, 0}, {conn({0, 0, 0}, kW, "vault", 2.0f)}));
    kinds.back().required = true;
    AssembleOptions o = opts(4, 8);
    o.maxAttempts = 3;
    auto r = assemble(kinds, o, 1);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("vault") != std::string::npos);
    CHECK(r.error().message.find("no level in 3 attempts") != std::string::npos);
    CHECK_FALSE(r.error().hint.empty());

    // too few pieces: only a cap-like dead end can follow the start
    std::vector<PieceKind> dead;
    dead.push_back(make_kind("start", {0, -2, 0}, {4, 2, 0}, {conn({4, 0, 0}, kE)}));
    dead.push_back(make_kind("end", {0, -1, 0}, {2, 1, 0}, {conn({0, 0, 0}, kW)}));
    dead[0].start = true;
    AssembleOptions few = opts(3, 5);
    few.maxAttempts = 2;
    r = assemble(dead, few, 1);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("2 pieces") != std::string::npos);
    CHECK_FALSE(r.error().hint.empty());

    // the work cap
    AssembleOptions capped = opts(6, 12);
    capped.maxWork = 5;
    r = assemble(kit2d(), capped, 1);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/maxWork") != std::string::npos);
    CHECK(r.error().hint.find("maxWork") != std::string::npos);

    // the work of a normal level is far below the cap
    auto normal = assemble(kit2d(), opts(6, 12), 1);
    REQUIRE(normal.ok());
    CHECK(normal->stats.work * 10 < AssembleOptions{}.maxWork);
}

// ================================================================================================= 3D

TEST_CASE("assemble 3D: pieces turn about Y and join at their connectors") {
    const std::vector<PieceKind> kinds = kit3d();
    std::set<int> turns;
    for (std::uint64_t seed = 1; seed <= 10; ++seed) {
        AssembleOptions o = opts(6, 12);
        auto r = assemble(kinds, o, seed);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        check_level(*r, kinds, o, true);
        for (const AssembledPiece& p : r->pieces) {
            turns.insert(int(std::lround(p.rotationDegrees)));
            CHECK(p.position.y == 0.0f);  // everything stays on the floor
        }
        CHECK(r->pieces[std::size_t(r->graph.goal)].kindName == "room");
    }
    CHECK(turns.size() == 4);
    // a -Z facing room connector (forward) and a 90 degree turn: forward becomes -X
    PieceConnector c = conn({0, 0, 0}, {0, 0, -1});
    c = transform_connector(c, Mat4::rotate_y_deg(90.0f));
    CHECK(std::fabs(c.facing.x + 1.0f) < 1e-5f);
}

// ================================================================================================= any angle

TEST_CASE("assemble: anyAngle turns a piece by whatever aligns the connectors") {
    std::vector<PieceKind> kinds;
    const float h = 0.70710678f;
    kinds.push_back(make_kind("diag", {0, -1, 0}, {2, 1, 0}, {conn({0, 0, 0}, kW), conn({2, 0, 0}, {h, h, 0})}));
    kinds.push_back(make_kind("straight", {0, -1, 0}, {4, 1, 0}, {conn({0, 0, 0}, kW), conn({4, 0, 0}, kE)}));
    kinds[0].start = true;
    kinds[0].unique = true;
    kinds[1].weight = 1;
    AssembleOptions o = opts(3, 3);
    o.anyAngle = true;
    o.overlapMargin = 50.0f;  // the boxes around turned pieces are conservative: ignore them in this test
    o.maxAttempts = 8;
    bool turned = false;
    for (std::uint64_t seed = 1; seed <= 6; ++seed) {
        auto r = assemble(kinds, o, seed);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        REQUIRE(r->pieces.size() == 3);
        for (const AssembledConnection& c : r->connections) {
            const AssembledPiece& pa = r->pieces[std::size_t(c.pieceA)];
            const AssembledPiece& pb = r->pieces[std::size_t(c.pieceB)];
            const PieceConnector wa =
                transform_connector(kinds[std::size_t(pa.kind)].connectors[std::size_t(c.connectorA)], pa.matrix);
            const PieceConnector wb =
                transform_connector(kinds[std::size_t(pb.kind)].connectors[std::size_t(c.connectorB)], pb.matrix);
            CHECK(length(wa.position - wb.position) < 0.01f);
            CHECK(connectors_match(wa, wb, o.match));
        }
        for (const AssembledPiece& p : r->pieces)
            if (std::fabs(p.rotationDegrees - 45.0f) < 0.02f || std::fabs(p.rotationDegrees - 225.0f) < 0.02f)
                turned = true;
    }
    CHECK(turned);
    // the same result twice
    auto a = assemble(kinds, o, 3);
    auto b = assemble(kinds, o, 3);
    REQUIRE(a.ok());
    REQUIRE(b.ok());
    CHECK(signature(*a) == signature(*b));
}

// ================================================================================================= gates

TEST_CASE("place_gates: keys and abilities on a hand-made graph, same rules as the generator") {
    auto chain = [](int n) {
        ProgressGraph g;
        for (int i = 0; i < n; ++i) {
            ProgressRoom r;
            r.id = i;
            g.rooms.push_back(r);
        }
        for (int i = 0; i + 1 < n; ++i) {
            ProgressEdge e;
            e.roomA = i;
            e.roomB = i + 1;
            g.edges.push_back(e);
        }
        g.start = 0;
        g.goal = n - 1;
        return g;
    };
    GateOptions go;
    go.keys = 2;
    go.movement.jumpSpeed = 620;
    go.abilities = {ProgressAbility{"double", 1, std::nullopt, std::nullopt, false}};
    for (std::uint64_t seed = 1; seed <= 6; ++seed) {
        ProgressGraph g = chain(8);
        Rng rng(seed);
        auto placed = place_gates(g, go, rng);
        REQUIRE(placed.ok());
        REQUIRE(placed->outcome == GateOutcome::Placed);
        CHECK(placed->gates.size() == 3);
        CHECK(placed->mainPath.size() == 8);
        CHECK(placed->report.solvable);
        CHECK(placed->report.traps.empty());
        CHECK(g.items.size() == 3);
        auto report = prove_progression(g, go.movement, go.abilities);
        REQUIRE(report.ok());
        CHECK(report->solvable);
        auto spare = unneeded_items(g, go.movement, go.abilities);
        REQUIRE(spare.ok());
        CHECK(spare->empty());
        // determinism
        ProgressGraph g2 = chain(8);
        Rng rng2(seed);
        auto again = place_gates(g2, go, rng2);
        REQUIRE(again.ok());
        CHECK(again->gates.size() == placed->gates.size());
        for (std::size_t i = 0; i < g.items.size(); ++i) CHECK(g.items[i].room == g2.items[i].room);
        for (std::size_t i = 0; i < g.edges.size(); ++i) CHECK(g.edges[i].tag == g2.edges[i].tag);
    }
    // a failed placement leaves the graph as it was
    ProgressGraph g = chain(3);
    GateOptions many;
    many.keys = 5;
    Rng rng(1);
    auto fail = place_gates(g, many, rng);
    REQUIRE(fail.ok());
    CHECK(fail->outcome == GateOutcome::NotEnoughDoors);
    CHECK(fail->doorsAvailable == 2);
    CHECK(g.items.empty());
    for (const ProgressEdge& e : g.edges) CHECK(e.lock.kind == LockKind::None);
    // a bad option is an Error
    GateOptions badOpt;
    badOpt.keys = 99;
    auto bad = place_gates(g, badOpt, rng);
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("/keys") != std::string::npos);
}

TEST_CASE("assemble: keys and abilities on an assembled level are solvable with no unneeded item") {
    const std::vector<PieceKind> kinds = grid_kit();
    int ok = 0;
    for (std::uint64_t seed = 1; seed <= 10; ++seed) {
        AssembleOptions o = opts(8, 14);
        o.maxLoops = 0;
        o.maxAttempts = 32;
        o.gates.keys = 2;
        o.gates.abilities = {ProgressAbility{"double", 1, std::nullopt, std::nullopt, false}};
        auto r = assemble(kinds, o, seed);
        if (!r.ok()) continue;
        ++ok;
        const AssembledLevel& lv = r.value();
        check_level(lv, kinds, o, false);
        CHECK(lv.gates.size() == 3);
        CHECK(lv.graph.items.size() == 3);
        CHECK(lv.report.solvable);
        CHECK(lv.report.traps.empty());
        CHECK(lv.mainPath.front() == lv.graph.start);
        CHECK(lv.mainPath.back() == lv.graph.goal);
        auto proof = prove_progression(lv.graph, o.gates.movement, o.gates.abilities);
        REQUIRE(proof.ok());
        CHECK(proof->solvable);
        CHECK(proof->traps.empty());
        auto spare = unneeded_items(lv.graph, o.gates.movement, o.gates.abilities);
        REQUIRE(spare.ok());
        CHECK(spare->empty());
        for (const ProgressItem& it : lv.graph.items) CHECK_FALSE(lv.graph.rooms[std::size_t(it.room)].junction);
    }
    CHECK(ok >= 5);

    // more gates than the level has doors: an error that says so
    AssembleOptions o = opts(3, 3);
    o.gates.keys = 8;
    o.maxAttempts = 2;
    auto r = assemble(kinds, o, 1);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("gates") != std::string::npos);
    CHECK_FALSE(r.error().hint.empty());
}
