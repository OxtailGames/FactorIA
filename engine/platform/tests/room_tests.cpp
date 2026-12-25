// The room as a device reports it (fa/platform/room.h): what is kept of it, what counts as a change, and the JSON of
// `xr.simulate {room}` and of a recording.
#include <doctest.h>

#include <cmath>
#include <limits>
#include <string>

#include "fa/platform/room.h"

using namespace fa;
using namespace fa::real_room;

namespace {

Piece flat_piece(const char* id, Vec3 position, float width = 1.0f, float depth = 1.0f) {
    Piece p;
    p.id = id;
    p.label = Label::Table;
    p.position = position;
    p.size = {width, 0, depth};
    return p;
}

std::string error_of(const std::string& list) {
    auto r = pieces_from_json(Json::parse(list), "/room/pieces");
    return r ? std::string() : r.error().to_string();
}

}  // namespace

TEST_CASE("room: the rooms made by hand face into themselves") {
    for (const std::string& name : preset_names()) {
        CAPTURE(name);
        const RoomPtr r = preset(name);
        REQUIRE(r);
        REQUIRE(r->find("floor"));
        REQUIRE(r->find("ceiling"));
        CHECK(r->find("floor")->label == Label::Floor);
        int walls = 0;
        for (const PiecePtr& p : r->pieces) {
            CAPTURE(p->id);
            CHECK(p->version == 1);
            CHECK(p->polygon.size() == 4);
            const Vec3 normal = p->orientation.rotate({0, 1, 0});
            if (p->label == Label::Floor || p->label == Label::Table) CHECK(normal.y > 0.99f);
            if (p->label == Label::Ceiling) CHECK(normal.y < -0.99f);
            if (p->label == Label::Wall || p->label == Label::Door || p->label == Label::Window ||
                p->label == Label::Screen) {
                ++walls;
                CHECK(std::fabs(normal.y) < 0.01f);
                // Towards the middle of the room.
                CHECK(normal.x * -p->position.x + normal.z * -p->position.z > 0.0f);
            }
        }
        CHECK(walls >= 4);
    }
    CHECK_FALSE(preset("kitchen"));
}

TEST_CASE("room: what a device may not send is left out") {
    const float nan = std::numeric_limits<float>::quiet_NaN();
    std::vector<Piece> in = {flat_piece("good", {1, 0, 0}),        flat_piece("nan", {nan, 0, 0}),
                             flat_piece("far-away", {5000, 0, 0}), flat_piece("bad id", {0, 0, 0}),
                             flat_piece("flat", {0, 0, 0}, 0, 0),  flat_piece("vast", {0, 0, 0}, 500, 1),
                             flat_piece("good", {2, 0, 0})};
    Piece many = flat_piece("many", {0, 0, 0});
    for (std::size_t i = 0; i < kMaxPolygonPoints + 1; ++i) many.polygon.push_back({float(i % 3), float(i % 5)});
    in.push_back(many);
    Piece mesh = flat_piece("mesh", {0, 0, 0});
    mesh.vertices = {{0, 0, 0}, {1, 0, 0}, {0, 0, 1}};
    mesh.indices = {0, 1, 7};  // out of range: the piece stays, flat
    in.push_back(mesh);
    const std::vector<Piece> out = sanitize(in);
    REQUIRE(out.size() == 3);
    CHECK(out[0].id == "good");
    CHECK(out[0].position.x == 1.0f);  // the first of two with one id
    CHECK(out[1].id == "many");
    CHECK(out[1].polygon.size() == 4);  // its rectangle
    CHECK(out[2].id == "mesh");
    CHECK_FALSE(out[2].mesh());

    std::vector<Piece> crowd;
    for (std::size_t i = 0; i < kMaxPieces + 20; ++i)
        crowd.push_back(flat_piece(("p" + std::to_string(1000 + i)).c_str(), {0, 0, 0}));
    CHECK(sanitize(crowd).size() == kMaxPieces);
}

TEST_CASE("room: noise changes nothing and a change keeps the piece") {
    const RoomPtr first = update(nullptr, {flat_piece("table", {0, 0.7f, -1})});
    REQUIRE(first);
    CHECK(update(first, {flat_piece("table", {0.004f, 0.7f, -1})}) == first);
    CHECK(update(first, {flat_piece("table", {0, 0.7f, -1}, 1.01f, 1.0f)}) == first);

    const RoomPtr grown = update(first, {flat_piece("table", {0, 0.7f, -1}, 1.5f, 1.0f)});
    CHECK(grown != first);
    REQUIRE(grown->find("table"));
    CHECK(grown->find("table")->version == 2);
    std::vector<Change> seen = changes(first, grown);
    REQUIRE(seen.size() == 1);
    CHECK(seen[0].kind == Change::Kind::Changed);
    CHECK(seen[0].id == "table");

    const RoomPtr other = update(grown, {flat_piece("seat", {1, 0.4f, 0})});
    seen = changes(grown, other);
    REQUIRE(seen.size() == 2);
    CHECK(seen[0].kind == Change::Kind::Removed);
    CHECK(seen[1].kind == Change::Kind::Added);
    CHECK(changes(other, nullptr).size() == 1);
}

TEST_CASE("room: a delta written and read gives the same room") {
    const RoomPtr a = preset("livingRoom");
    std::vector<Piece> next;
    for (const PiecePtr& p : a->pieces)
        if (p->id != "sofa") next.push_back(*p);
    for (Piece& p : next)
        if (p.id == "table") p.position.x = 0.5f;
    Piece scanned;
    scanned.id = "scan";
    scanned.label = Label::Mesh;
    scanned.orientation = Quat::from_euler_deg({10, 20, 30});
    scanned.vertices = {{0, 0, 0}, {1, 0, 0}, {0, 0, 1}};
    scanned.indices = {0, 1, 2};
    next.push_back(scanned);
    const RoomPtr b = update(a, next);

    const Json whole = delta_to_json(nullptr, a);
    auto first = apply_delta(nullptr, Json::parse(whole.dump()), "/room");
    REQUIRE(first);
    CHECK(to_json(**first) == to_json(*a));
    auto second = apply_delta(*first, Json::parse(delta_to_json(a, b).dump()), "/room");
    REQUIRE(second);
    CHECK(to_json(**second) == to_json(*b));
    CHECK(delta_to_json(b, b).empty());
    auto gone = apply_delta(*second, delta_to_json(b, nullptr), "/room");
    REQUIRE(gone);
    CHECK_FALSE(*gone);

    // The points of the meshes are capped over the whole room, not for each change.
    const auto scans = [&](int from, int count) {
        Json set = Json::array();
        Piece big = scanned;
        big.vertices.resize(kMaxMeshVertices);
        for (int i = 0; i < count; ++i) {
            big.id = "scan" + std::to_string(from + i);
            set.push_back(to_json(big));
        }
        return Json{{"set", set}};
    };
    auto full = apply_delta(nullptr, scans(0, 4), "/room");
    REQUIRE(full);
    auto over = apply_delta(*full, scans(4, 1), "/room");
    REQUIRE_FALSE(over);
    CHECK(over.error().message.find("262144") != std::string::npos);
}

TEST_CASE("room: a room written by hand is refused with where and why") {
    CHECK(error_of(R"([{"id":"t","position":[0,1,0],"size":[1,0,1]}])").empty());
    CHECK(error_of(R"([{"id":"t","positon":[0,1,0],"size":[1,0,1]}])").find("Did you mean 'position'") !=
          std::string::npos);
    CHECK(error_of(R"([{"id":"t","label":"tabel","position":[0,1,0],"size":[1,0,1]}])").find("table") !=
          std::string::npos);
    CHECK(error_of(R"([{"id":"t","position":[0,1,0]}])").find("has no size") != std::string::npos);
    CHECK(error_of(R"([{"id":"t","position":[0,1],"size":[1,0,1]}])").find("/room/pieces/0/position") !=
          std::string::npos);
    CHECK(error_of(R"([{"id":"t","position":[0,1e9,0],"size":[1,0,1]}])").find("/room/pieces/0/position") !=
          std::string::npos);
    CHECK(error_of(R"([{"id":"t","position":[0,1,0],"size":[1,0,1]},{"id":"t","position":[0,1,0],"size":[1,0,1]}])")
              .find("twice") != std::string::npos);
    CHECK(error_of(R"([{"id":"a b","position":[0,1,0],"size":[1,0,1]}])").find("/id") != std::string::npos);
    CHECK(error_of(R"([{"id":"m","position":[0,0,0],"mesh":{"vertices":[0,0,0,1,0,0,0,0,1],"indices":[0,1,3]}}])")
              .find("/mesh") != std::string::npos);
    Json crowd = Json::array();
    for (std::size_t i = 0; i < kMaxPieces + 1; ++i)
        crowd.push_back({{"id", "p" + std::to_string(i)}, {"position", {0, 0, 0}}, {"size", {1, 0, 1}}});
    CHECK_FALSE(pieces_from_json(crowd, "/room/pieces"));
}
