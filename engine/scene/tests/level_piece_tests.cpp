// M103.5a: the Connector and LevelPiece components and the piece measures of fa/scene/level_piece.h.
#include <doctest.h>

#include "fa/core/reflect.h"
#include "fa/scene/level_piece.h"
#include "fa/scene/serialize.h"
#include "fa/scene/world.h"

using namespace fa;

namespace {

Entity make(World& w, const char* id, Vec3 pos, Vec3 rotation = {0, 0, 0}, Vec3 scale = {1, 1, 1},
            Entity parent = kNullEntity) {
    Entity e = w.create(id, id);
    Transform* t = w.get<Transform>(e);
    t->position = pos;
    t->rotation = rotation;
    t->scale = scale;
    if (parent != kNullEntity) w.set_parent(e, parent);
    return e;
}

void sprite(World& w, Entity e, Vec2 size, Vec2 pivot = {0.5f, 0.5f}) {
    Sprite& s = w.add<Sprite>(e);
    s.size = size;
    s.pivot = pivot;
}

}  // namespace

TEST_CASE("level piece: Connector and LevelPiece have defaults and every field has a doc string") {
    ensure_builtin_components();
    for (const char* name : {"Connector", "LevelPiece"}) {
        const TypeInfo* t = TypeRegistry::global().find(name);
        REQUIRE(t != nullptr);
        CHECK(!t->doc.empty());
        for (const FieldInfo& f : t->fields) CHECK_MESSAGE(!f.doc.empty(), f.name);
    }
    const Connector c;
    CHECK(c.type == "door");
    CHECK(c.size == doctest::Approx(1.0f));
    CHECK(c.facing.x == doctest::Approx(1.0f));
    CHECK(c.facing.y == doctest::Approx(0.0f));
    const LevelPiece p;
    CHECK(p.autoBounds);
    CHECK(p.tags.is_array());
}

TEST_CASE("level piece: both components survive a scene save and load") {
    World w;
    const Json scene = Json::parse(R"({"format":"factoria.scene/1","entities":[
      {"id":"room","components":{"LevelPiece":{"boundsMin":[-2,-1,0],"boundsMax":[2,3,0],"autoBounds":false,"tags":["start"]}}},
      {"id":"door","components":{"Connector":{"type":"gate","size":2.5,"facing":[0,-1,0]}}}]})");
    REQUIRE(load_scene(w, scene, "pieces.scene.json").ok());
    World again;
    REQUIRE(load_scene(again, save_scene(w), "again.scene.json").ok());
    int pieces = 0, connectors = 0;
    again.each<LevelPiece>([&](Entity, LevelPiece& p) {
        ++pieces;
        CHECK(!p.autoBounds);
        CHECK(p.boundsMin.x == doctest::Approx(-2.0f));
        CHECK(p.boundsMax.y == doctest::Approx(3.0f));
        REQUIRE(p.tags.size() == 1);
        CHECK(p.tags[0].get<std::string>() == "start");
    });
    again.each<Connector>([&](Entity, Connector& c) {
        ++connectors;
        CHECK(c.type == "gate");
        CHECK(c.size == doctest::Approx(2.5f));
        CHECK(c.facing.y == doctest::Approx(-1.0f));
    });
    CHECK(pieces == 1);
    CHECK(connectors == 1);
}

TEST_CASE("level piece: piece_bounds of a 2D piece under a rotated, scaled parent") {
    World w;
    // The root turns 90 degrees and doubles: a 10 x 4 child sprite centred 3 units along the root's x becomes a 8 x 20 box
    // centred 6 units up.
    Entity root = make(w, "root", {100, 0, 0}, {0, 0, 90}, {2, 2, 1});
    Entity child = make(w, "wall", {3, 0, 0}, {0, 0, 0}, {1, 1, 1}, root);
    sprite(w, child, {10, 4});
    const std::optional<PieceBounds> b = piece_bounds(w, root);
    REQUIRE(b.has_value());
    CHECK(b->min.x == doctest::Approx(96.0f).epsilon(1e-4));
    CHECK(b->max.x == doctest::Approx(104.0f).epsilon(1e-4));
    CHECK(b->min.y == doctest::Approx(-4.0f).epsilon(1e-4));
    CHECK(b->max.y == doctest::Approx(16.0f).epsilon(1e-4));
    CHECK(b->min.z == doctest::Approx(0.0f));
    CHECK(b->max.z == doctest::Approx(0.0f));
}

TEST_CASE("level piece: an empty piece has no bounds, a manual box replaces the measure") {
    World w;
    Entity root = make(w, "root", {10, 0, 0});
    CHECK(!piece_bounds(w, root).has_value());
    sprite(w, root, {4, 4});
    REQUIRE(piece_bounds(w, root).has_value());
    CHECK(piece_bounds(w, root)->max.x == doctest::Approx(12.0f));
    LevelPiece& lp = w.add<LevelPiece>(root);
    lp.boundsMin = {-1, -1, 0};
    lp.boundsMax = {5, 1, 0};
    CHECK(piece_bounds(w, root)->max.x == doctest::Approx(12.0f));  // autoBounds still true: measured
    lp.autoBounds = false;
    const std::optional<PieceBounds> b = piece_bounds(w, root);
    REQUIRE(b.has_value());
    CHECK(b->min.x == doctest::Approx(9.0f));
    CHECK(b->max.x == doctest::Approx(15.0f));
    CHECK(b->min.y == doctest::Approx(-1.0f));
    CHECK(b->max.y == doctest::Approx(1.0f));
}

TEST_CASE("level piece: piece_bounds of a 3D piece uses the mesh boxes") {
    World w;
    Entity root = make(w, "root", {0, 0, 0}, {0, 90, 0});
    Entity floor = make(w, "floor", {4, 0, 0}, {0, 0, 0}, {6, 2, 2}, root);
    w.add<MeshRenderer>(floor).mesh = "cube";
    const std::optional<PieceBounds> b = piece_bounds(w, root);
    REQUIRE(b.has_value());
    // A 6 x 2 x 2 box 4 along the root's x; the root's 90 degree yaw swings that onto the z axis: 6 along z, 2 along x.
    CHECK(b->max.x - b->min.x == doctest::Approx(2.0f).epsilon(1e-4));
    CHECK(b->max.z - b->min.z == doctest::Approx(6.0f).epsilon(1e-4));
    CHECK(b->max.y - b->min.y == doctest::Approx(2.0f).epsilon(1e-4));
    CHECK(std::abs(b->min.z + b->max.z) * 0.5f == doctest::Approx(4.0f).epsilon(1e-4));
}

TEST_CASE("level piece: collect_connectors turns the facing with a 90 degree root, in 2D and 3D") {
    World w;
    Entity root2 = make(w, "r2", {10, 0, 0}, {0, 0, 90});
    Entity d2 = make(w, "d2", {2, 0, 0}, {0, 0, 0}, {1, 1, 1}, root2);
    Connector& c2 = w.add<Connector>(d2);
    c2.type = "gate";
    c2.size = 3.0f;
    const std::vector<PieceConnector> a = collect_connectors(w, root2);
    REQUIRE(a.size() == 1);
    CHECK(a[0].entity == d2);
    CHECK(a[0].type == "gate");
    CHECK(a[0].size == doctest::Approx(3.0f));
    CHECK(a[0].position.x == doctest::Approx(10.0f).epsilon(1e-4));
    CHECK(a[0].position.y == doctest::Approx(2.0f).epsilon(1e-4));
    CHECK(a[0].facing.x == doctest::Approx(0.0f).epsilon(1e-4));
    CHECK(a[0].facing.y == doctest::Approx(1.0f).epsilon(1e-4));  // +X turned counter-clockwise: +Y

    Entity root3 = make(w, "r3", {0, 0, 0}, {0, 90, 0});
    Entity d3 = make(w, "d3", {0, 0, 0}, {0, 0, 0}, {1, 1, 1}, root3);
    w.add<Connector>(d3).facing = {0, 0, -1};  // 3D forward
    const std::vector<PieceConnector> b = collect_connectors(w, root3);
    REQUIRE(b.size() == 1);
    CHECK(std::abs(b[0].facing.y) < 1e-4f);
    CHECK(std::abs(b[0].facing.x) == doctest::Approx(1.0f).epsilon(1e-4));  // forward swung onto the x axis
    CHECK(std::abs(b[0].facing.z) < 1e-4f);
}
